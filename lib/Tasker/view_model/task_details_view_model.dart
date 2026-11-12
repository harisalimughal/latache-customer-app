import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/work_code_store.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/reviews_service.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/task_service.dart';

/// The customer-side actions on a task, named so the screen can show a
/// spinner on exactly the button that was pressed.
enum TaskAction {
  pay,
  startCode,
  completionCode,
  approveCompletion,
  extend,
  approveDuration,
  approveExtension,
  declineExtension,
  retryPayment,
  cancel,
  reschedule,
  acceptProposal,
  declineProposal,
  review,
}

/// Backs one task's details screen: the booking, and whichever live pieces its
/// stage calls for.
///
/// | Stage                   | Also loaded                                  |
/// |-------------------------|----------------------------------------------|
/// | on the way / arrived    | navigation (the tasker on a map)             |
/// | arrived → in progress   | work verification (proofs, codes)            |
/// | in progress / awaiting  | the timer                                    |
/// | completed               | the final payment                            |
///
/// It joins the booking's realtime room for as long as the screen is open, so
/// each of those moves on its own: `booking:updated` re-reads the booking,
/// `booking:location` moves the pin, `booking:timer` re-reads the clock. REST
/// stays the source of truth — an event is a cue to fetch, never the state.
class TaskDetailsViewModel extends ChangeNotifier {
  TaskDetailsViewModel({
    required this.bookingId,
    Booking? seed,
    TaskService? tasks,
    RealtimeService? realtime,
    StripeCheckout? stripe,
    ReviewsService? reviews,
    DisputesService? disputes,
    this.onBookingChanged,
    this.refreshDelay = const Duration(milliseconds: 250),
  }) : _booking = seed,
       _tasks = tasks ?? TaskService(FlutterDio()),
       _reviews = reviews ?? ReviewsService(FlutterDio()),
       _disputes = disputes ?? DisputesService(FlutterDio()),
       _realtime = realtime ?? RealtimeService.shared,
       _stripe = stripe ?? const StripeCheckout();

  final String bookingId;
  final TaskService _tasks;
  final ReviewsService _reviews;
  final DisputesService _disputes;
  final RealtimeService _realtime;
  final StripeCheckout _stripe;

  /// Told when this screen changed the booking, so the lists behind it (the
  /// Tasks tab, the dashboard) can refresh without waiting for the socket.
  final VoidCallback? onBookingChanged;

  /// Events arrive in bursts — a status change and a timer start land
  /// together — so re-reads are coalesced over this long.
  final Duration refreshDelay;

  TaskDetailsView? _view;
  StreamSubscription<RealtimeEvent>? _events;
  StreamSubscription<void>? _reconnects;
  Timer? _refreshTimer;
  bool _disposed = false;

  void init({required TaskDetailsView view}) {
    view.setViewModel(this);
    _view = view;
    _realtime.subscribeToBooking(bookingId);
    _events = _realtime.bookingEvents(bookingId).listen(_onEvent);
    _reconnects = _realtime.reconnected.listen((_) => load());
    // After the first build: loading notifies, and the screen calling this is
    // still mounting.
    Future.microtask(load);
  }

  void detach(TaskDetailsView view) {
    if (identical(_view, view)) _view = null;
  }

  // ---------------------------------------------------------------------------
  // State.

  Booking? _booking;
  Booking? get booking => _booking;

  bool _loading = false;

  /// True only while there is nothing to show yet.
  bool get loading => _loading && _booking == null;
  bool get refreshing => _loading;

  String _loadError = '';
  String get loadError => _loadError;

  BookingNavigation? _navigation;
  BookingNavigation? get navigation => _navigation;

  TaskTimer? _timer;
  TaskTimer? get timer => _timer;

  WorkVerificationState _verification = WorkVerificationState.none;
  WorkVerificationState get verification => _verification;

  BookingPaymentState? _payment;
  BookingPaymentState? get payment => _payment;

  ExtensionRequest? _extensionRequest;

  /// The tasker's request for more time, while it is still waiting on the
  /// customer and the job is still running.
  ExtensionRequest? get extensionRequest =>
      status == BookingStatus.inProgress &&
          (_extensionRequest?.isPending ?? false)
      ? _extensionRequest
      : null;

  RescheduleProposal? _proposal;

  /// A time the tasker proposed that is still waiting for an answer.
  RescheduleProposal? get proposal =>
      _proposal != null && _proposal!.isPending ? _proposal : null;

  WorkCode? _code;

  /// The last code generated on this screen, while it is still valid.
  WorkCode? get code => _code;

  TaskReview? _myReview;

  /// The review the customer wrote for this job, once they have.
  TaskReview? get myReview => _myReview;

  /// Whether the server has answered whether a review exists yet.
  bool _reviewChecked = false;

  /// The job is done and it is known that no review was written: the moment
  /// the review opens by itself.
  bool get reviewDue => canReview && _reviewChecked && _myReview == null;

  List<Dispute> _disputeList = const [];

  /// Disputes on this booking, newest first.
  List<Dispute> get disputes => _disputeList;

  Dispute? get activeDispute {
    for (final Dispute dispute in _disputeList) {
      if (dispute.isActive) return dispute;
    }
    return null;
  }

  /// A problem can be reported once the job has been submitted as done, and
  /// while no other dispute is open on it.
  bool get canReportProblem =>
      (status == BookingStatus.awaitingApproval ||
          status == BookingStatus.completed) &&
      activeDispute == null;

  bool get canReview => status == BookingStatus.completed;

  TaskAction? _busy;
  TaskAction? get busy => _busy;
  bool isBusy(TaskAction action) => _busy == action;

  BookingStatus get status => _booking?.status ?? BookingStatus.unknown;

  bool get canCancel =>
      status == BookingStatus.pending ||
      status == BookingStatus.awaitingPayment ||
      status == BookingStatus.confirmed ||
      status == BookingStatus.enRoute ||
      status == BookingStatus.arrived;

  bool get canReschedule =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool get showsMap =>
      status == BookingStatus.enRoute || status == BookingStatus.arrived;

  bool get canExtend => status == BookingStatus.inProgress;

  /// The time booked, plus any the customer has already added: what the clock is
  /// counted against. Zero when it is not known.
  Duration get authorizedDuration {
    final int minutes = _timer?.authorizedDurationMinutes ?? 0;
    return Duration(
      minutes: minutes > 0 ? minutes : (_booking?.timing.authorizedDurationMinutes ?? 0),
    );
  }

  /// Time can be added only once the booked time is used up, the same rule as
  /// for the tasker asking for it: before that, there is time left, and adding
  /// more would only be paid for without being needed. When the booked time is
  /// not known there is nothing to wait for.
  bool canExtendAt(DateTime now) {
    if (!canExtend || (_timer?.isStopped ?? false)) return false;
    final Duration booked = authorizedDuration;
    final TaskTimer? timer = _timer;
    if (booked <= Duration.zero || timer == null) return true;
    return timer.elapsedAt(now) >= booked;
  }

  /// A job the tasker submitted, or — without work verification — a stopped
  /// job, that the customer signs off themselves.
  bool get canApproveCompletion =>
      status == BookingStatus.awaitingApproval ||
      (status == BookingStatus.inProgress &&
          !_verification.required &&
          (_timer?.isStopped ?? false));

  bool get canMessage => !status.isClosed;

  // ---------------------------------------------------------------------------
  // Loading.

  Future<void> load() async {
    if (_disposed) return;
    _loading = true;
    _loadError = '';
    _notify();
    try {
      final Booking booking = await _tasks.booking(bookingId);
      if (_disposed) return;
      final BookingStatus previous = status;
      _booking = booking;
      if (previous != booking.status) _code = null;
      // The booking names a proposal waiting on the customer, so one made
      // while the app was closed is still found — not only one pushed live.
      // Read off the booking, so a request made while the app was closed is
      // found on open — not only one that arrived as a push.
      _extensionRequest = ExtensionRequest.read(
        booking.pendingExtensionRequest,
      );
      if (booking.pendingRescheduleProposal.isNotEmpty) {
        _proposal = RescheduleProposal.fromJson(
          booking.pendingRescheduleProposal,
        );
      } else if (_proposal?.isPending ?? false) {
        _proposal = null;
      }
      await _loadStagePieces(booking);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'load | TaskDetailsViewModel',
      );
      if (_booking == null) {
        _loadError = error.displayMessage.isEmpty
            ? appText.errTaskNotLoaded
            : error.displayMessage;
      }
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> _loadStagePieces(Booking booking) async {
    final BookingStatus s = booking.status;
    await Future.wait([
      if (s == BookingStatus.enRoute || s == BookingStatus.arrived)
        _quietly(
          'navigation',
          () async => _navigation = await _tasks.navigation(bookingId),
        )
      else
        Future(() => _navigation = null),
      if (s == BookingStatus.inProgress ||
          s == BookingStatus.awaitingApproval ||
          s == BookingStatus.completed)
        _quietly('timer', () async => _timer = await _tasks.timer(bookingId))
      else
        Future(() => _timer = null),
      if (booking.workVerification.required &&
          (s == BookingStatus.arrived || s == BookingStatus.inProgress))
        _quietly(
          'verification',
          () async => _verification = await _tasks.workVerification(bookingId),
        )
      else
        Future(
          () => _verification = WorkVerificationState(
            required: booking.workVerification.required,
            status: s.apiValue,
          ),
        ),
      if (s == BookingStatus.completed)
        _quietly(
          'payment',
          () async => _payment = await _tasks.payment(bookingId),
        )
      else
        Future(() => _payment = null),
      if (s == BookingStatus.completed)
        _quietly('review', () async {
          _myReview = await _reviews.forBooking(bookingId);
          _reviewChecked = true;
        }),
      if (s == BookingStatus.completed ||
          s == BookingStatus.awaitingApproval ||
          booking.counts.complaints > 0)
        _quietly('disputes', () async {
          _disputeList = (await _disputes.forBooking(bookingId))
            ..sort(
              (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
                a.createdAt ?? DateTime(0),
              ),
            );
        }),
    ]);
    _restoreCode(s);
  }

  /// A code issued earlier and still good is shown again, rather than the screen
  /// asking for a new one (which would cancel it). The server says whether one is
  /// still waiting to be used; if not, the kept copy is dropped.
  void _restoreCode(BookingStatus s) {
    if (_code != null) return;
    final WorkCodePurpose? purpose = switch (s) {
      BookingStatus.arrived => WorkCodePurpose.start,
      BookingStatus.inProgress => WorkCodePurpose.completion,
      _ => null,
    };
    if (purpose == null) return;
    final bool pending = purpose == WorkCodePurpose.start
        ? _verification.startCodePending
        : _verification.completionCodePending;
    if (!pending) {
      WorkCodeStore.shared.forget(bookingId, purpose);
      return;
    }
    _code = WorkCodeStore.shared.read(bookingId, purpose);
  }

  /// A piece that fails to load costs that piece, not the screen.
  Future<void> _quietly(String what, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '$what | TaskDetailsViewModel',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Realtime.

  void _onEvent(RealtimeEvent event) {
    switch (event.name) {
      case RealtimeServerEvent.bookingLocation:
        final TaskerPosition? position = TaskerPosition.read(event.data);
        if (position == null) return;
        final BookingLocation place =
            _booking?.location ?? BookingLocation.none;
        _navigation =
            (_navigation ??
                    BookingNavigation(
                      destinationLabel: place.label,
                      destinationLatitude: place.latitude,
                      destinationLongitude: place.longitude,
                    ))
                .withTasker(position);
        _notify();
      case RealtimeServerEvent.bookingTimer:
        _scheduleRefresh();
      case RealtimeServerEvent.bookingUpdated:
        final String proposalId = asText(event.data['proposalId']);
        // Every extension turn — asked, withdrawn, answered — changes what
        // the booking says, and the re-read below is what picks it up.
        if (event.reason == 'reschedule_proposed' && proposalId.isNotEmpty) {
          _loadProposal(proposalId);
        } else if (event.reason.startsWith('reschedule_proposal')) {
          _proposal = null;
        }
        _scheduleRefresh();
    }
  }

  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(refreshDelay, () {
      load();
      onBookingChanged?.call();
    });
  }

  Future<void> _loadProposal(String proposalId) async {
    try {
      _proposal = await _tasks.proposal(bookingId, proposalId);
      _notify();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_loadProposal | TaskDetailsViewModel',
      );
    }
  }

  /// Opens a proposal the customer reached from elsewhere — a notification
  /// naming it, say.
  Future<void> showProposal(String proposalId) => _loadProposal(proposalId);

  // ---------------------------------------------------------------------------
  // Actions.

  /// Runs [action], with its button busy, and reports the failure in the
  /// API's own words. True when it succeeded.
  Future<bool> _run(
    TaskAction action,
    Future<void> Function() body, {
    required String fallback,
    bool reload = true,
  }) async {
    if (_busy != null) return false;
    _busy = action;
    _notify();
    try {
      await body();
      if (reload) await load();
      onBookingChanged?.call();
      return true;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _view?.showError(
        error.displayMessage.isEmpty ? fallback : error.displayMessage,
      );
      return false;
    } finally {
      _busy = null;
      _notify();
    }
  }

  /// Pays for a booking the tasker accepted with what the customer picked:
  /// `wallet`, `cash`, or a saved card's `pm_…` id. Paying — or choosing cash,
  /// which takes nothing now — confirms the booking and lets the tasker set
  /// off. A card the bank wants approved goes through Stripe's 3-D Secure step
  /// and is then completed again with the same choice; closing that step
  /// leaves the booking waiting, with the choice still there to retry.
  Future<void> payForBooking(String methodId) async {
    final Booking? current = _booking;
    if (current == null ||
        current.status != BookingStatus.awaitingPayment ||
        methodId.isEmpty) {
      return;
    }
    final String source = switch (methodId) {
      'wallet' => 'wallet',
      'cash' => 'cash',
      _ => 'stripe',
    };
    final String card = source == 'stripe' ? methodId : '';
    bool confirmed = false;
    final bool done = await _run(TaskAction.pay, () async {
      Future<AcceptancePayment> pay() => _tasks.payForAcceptance(
        bookingId,
        source: source,
        paymentMethodId: card,
      );
      AcceptancePayment result;
      try {
        result = await pay();
      } on ApiError catch (e) {
        if (source == 'wallet' && e.statusCode == 402) {
          throw ApiError(message: appText.errWalletBalanceTooLow);
        }
        rethrow;
      }
      if (result.needsCustomerAction) {
        final PaymentOutcome outcome = await _stripe.handleNextAction(
          result.clientSecret,
        );
        if (outcome == PaymentOutcome.cancelled) return;
        result = await pay();
      }
      confirmed = result.confirmed;
    }, fallback: appText.errPaymentNotCompleted);
    if (done && confirmed) {
      final String name = current.counterparty.firstName.isEmpty
          ? appText.uiYourTaskerLower
          : current.counterparty.firstName;
      _view?.showSuccess(
        source == 'cash'
            ? 'Booked — pay $name in cash when the job is done'
            : 'Paid — $name is confirmed',
      );
    }
  }

  Future<void> generateStartCode() => _run(
    TaskAction.startCode,
    () async {
      _code = await _tasks.startCode(bookingId);
      // Kept, so coming back to this screen shows it and does not ask again.
      WorkCodeStore.shared.save(bookingId, _code!);
    },
    fallback: appText.errCouldNotCreateStartCode,
    reload: false,
  );

  Future<void> generateCompletionCode() => _run(
    TaskAction.completionCode,
    () async {
      _code = await _tasks.completionCode(bookingId);
      WorkCodeStore.shared.save(bookingId, _code!);
    },
    fallback: appText.errCouldNotCreateCompletionCode,
    reload: false,
  );

  void clearCode() {
    _code = null;
    _notify();
  }

  Future<void> approveCompletion() async {
    final bool done = await _run(TaskAction.approveCompletion, () async {
      final result = await _tasks.approveCompletion(bookingId);
      await _confirmPaymentIfNeeded(result.payment);
    }, fallback: appText.errCouldNotApproveTask);
    if (done) _view?.showSuccess(appText.okTaskApproved);
  }

  Future<void> extend(int minutes) async {
    if (!canExtendAt(DateTime.now())) {
      _view?.showError(appText.taskAddTimeWhenUp);
      return;
    }
    final bool done = await _run(
      TaskAction.extend,
      () => _tasks.extend(bookingId, minutes: minutes),
      fallback: appText.errCouldNotAddTime,
    );
    if (done) _view?.showSuccess('$minutes minutes added');
  }

  /// Approves or declines the tasker's request for more time. Approving is
  /// what adds the minutes — and what the customer is billed for at the end.
  Future<void> respondToExtensionRequest({required bool approve}) async {
    final ExtensionRequest? request = extensionRequest;
    if (request == null) return;
    final bool done = await _run(
      approve ? TaskAction.approveExtension : TaskAction.declineExtension,
      () async {
        await _tasks.respondToExtensionRequest(
          bookingId,
          request.id,
          approve: approve,
        );
        _extensionRequest = null;
      },
      fallback: appText.errCouldNotAnswerRequest,
    );
    if (done) {
      _view?.showSuccess(
        approve ? '${request.minutesLabel} added' : appText.okExtraTimeDeclined,
      );
    }
  }

  Future<void> approveExtraTime() async {
    final bool done = await _run(TaskAction.approveDuration, () async {
      final result = await _tasks.approveDurationReview(bookingId);
      await _confirmPaymentIfNeeded(result.payment);
    }, fallback: appText.errCouldNotApproveExtraTime);
    if (done) _view?.showSuccess(appText.okExtraTimeApproved);
  }

  Future<void> retryPayment({String? paymentMethodId}) async {
    final bool done = await _run(TaskAction.retryPayment, () async {
      final PaymentAttempt attempt = await _tasks.retryPayment(
        bookingId,
        paymentMethodId: paymentMethodId,
      );
      await _confirmPaymentIfNeeded(attempt);
    }, fallback: appText.errPaymentNotRetried);
    if (done && (_payment?.isPaid ?? false))
      _view?.showSuccess(appText.okPaymentComplete);
  }

  Future<bool> cancel(String reason) async {
    final bool done = await _run(
      TaskAction.cancel,
      () => _tasks.cancel(bookingId, reason: reason),
      fallback: appText.errCouldNotCancelBooking,
    );
    if (done) _view?.showSuccess(appText.okBookingCancelled);
    return done;
  }

  Future<bool> reschedule({required String date, required String time}) async {
    final bool done = await _run(
      TaskAction.reschedule,
      () => _tasks.reschedule(bookingId, date: date, time: time),
      fallback: appText.errCouldNotMoveBooking,
    );
    if (done) _view?.showSuccess(appText.okNewTimeSent);
    return done;
  }

  Future<void> respondToProposal({required bool accept}) async {
    final RescheduleProposal? current = proposal;
    if (current == null) return;
    final bool done = await _run(
      accept ? TaskAction.acceptProposal : TaskAction.declineProposal,
      () async => _proposal = await _tasks.respondToProposal(
        bookingId,
        current.id,
        accept: accept,
      ),
      fallback: appText.errCouldNotAnswerProposal,
    );
    if (done) {
      _view?.showSuccess(
        accept ? appText.okNewTimeAccepted : appText.okProposalDeclined,
      );
    }
  }

  /// Writes the review for this job, or changes the one already written.
  Future<bool> saveReview({required int rating, String comment = ''}) async {
    final TaskReview? existing = _myReview;
    final bool done = await _run(
      TaskAction.review,
      () async {
        _myReview = existing == null
            ? await _reviews.create(bookingId, rating: rating, comment: comment)
            : await _reviews.update(
                existing.id,
                rating: rating,
                comment: comment,
              );
      },
      fallback: appText.errCouldNotSaveReview,
      reload: false,
    );
    if (done) {
      _view?.showSuccess(
        existing == null ? appText.okThanksForReview : appText.okReviewUpdated,
      );
    }
    return done;
  }

  /// A dispute was opened or changed on another screen.
  Future<void> reloadDisputes() => load();

  /// A charge the bank wants the customer to approve goes through Stripe's own
  /// confirmation step. Closing it is not an error — the payment card on the
  /// screen still offers the retry.
  Future<void> _confirmPaymentIfNeeded(PaymentAttempt attempt) async {
    if (!attempt.needsCustomerAction) return;
    await _stripe.handleNextAction(attempt.clientSecret);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    _events?.cancel();
    _reconnects?.cancel();
    _realtime.unsubscribeFromBooking(bookingId);
    super.dispose();
  }
}
