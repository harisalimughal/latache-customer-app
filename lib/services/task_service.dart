import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// Everything the customer does with a booking once it exists, from the
/// tasker setting off to the final charge:
///
/// * `GET /api/bookings/:id` — the booking
/// * `GET /api/bookings/:id/navigation` — where the tasker is
/// * `GET /api/bookings/:id/timer` — the billable clock
/// * `GET /api/bookings/:id/work-verification` — proofs and codes
/// * `POST /api/bookings/:id/work/start-code` and `/work/completion-code`
/// * `POST /api/bookings/:id/complete-payment` — pay once the tasker accepts
/// * `POST /api/bookings/:id/complete` — approve a submitted job
/// * `POST /api/bookings/:id/extend` — authorise more time
/// * `POST …/extension-requests/:id/respond` — answer the tasker's request
/// * `POST /api/bookings/:id/duration-review/approve` — accept overtime
/// * `PATCH /api/bookings/:id/billing` — tip
/// * `POST /api/bookings/:id/reschedule` — move it to another open slot
/// * `GET` / `POST …/reschedule-proposals/:proposalId(/respond)`
/// * `GET /api/payments/bookings/:id` and `POST …/retry`
///
/// The tasker's side of each step — setting off, arriving, entering a code —
/// is the tasker app's, which is why nothing here moves a job forward on the
/// tasker's behalf.
class TaskService {
  TaskService(this._dio);

  final IDio _dio;

  Future<Booking> booking(String bookingId) async {
    final Map<String, dynamic> body = _unwrap(
      await _get(bookingById(bookingId), 'booking'),
      'booking',
    );
    if (asText(body['id']).isEmpty) {
      throw ApiError(message: appText.errBookingNotFound);
    }
    return Booking.fromJson(body);
  }

  Future<BookingNavigation> navigation(String bookingId) async =>
      BookingNavigation.fromJson(
        await _get(bookingNavigation(bookingId), 'navigation'),
      );

  Future<TaskTimer> timer(String bookingId) async =>
      TaskTimer.fromJson(await _get(bookingTimer(bookingId), 'timer'));

  Future<WorkVerificationState> workVerification(String bookingId) async =>
      WorkVerificationState.fromJson(
        await _get(bookingWorkVerification(bookingId), 'workVerification'),
      );

  /// Generates the code the customer reads out so the tasker can start the
  /// timer. A new one replaces any code generated before it.
  Future<WorkCode> startCode(String bookingId) async => WorkCode.fromJson(
    await _post(bookingStartCode(bookingId), 'startCode'),
    purpose: WorkCodePurpose.start,
  );

  /// Generates the code the customer reads out, once they have checked the
  /// finished work, so the tasker can complete the job.
  Future<WorkCode> completionCode(String bookingId) async => WorkCode.fromJson(
    await _post(bookingCompletionCode(bookingId), 'completionCode'),
    purpose: WorkCodePurpose.completion,
  );

  /// Pays for a booking the tasker accepted (`awaiting_payment`) with what the
  /// customer chooses now: `stripe` (with [paymentMethodId], a saved `pm_…`),
  /// `wallet`, or `cash` — which confirms the booking with nothing charged.
  /// Safe to call again: after a 3-D Secure approval, calling it again with
  /// the same choice is what confirms the booking.
  Future<AcceptancePayment> payForAcceptance(
    String bookingId, {
    required String source,
    String paymentMethodId = '',
  }) async => AcceptancePayment.read(
    await _post(
      bookingCompletePayment(bookingId),
      'payForAcceptance',
      data: {
        'source': source,
        if (source == 'stripe' && paymentMethodId.isNotEmpty)
          'paymentMethodId': paymentMethodId,
      },
    ),
  );

  /// Approves a job the tasker submitted as done. This is what starts the
  /// final charge, so the answer carries where that got to.
  Future<({Booking? booking, PaymentAttempt payment})> approveCompletion(
    String bookingId,
  ) async {
    final Map<String, dynamic> body = await _post(
      bookingComplete(bookingId),
      'approveCompletion',
    );
    return (
      booking: _bookingIn(body),
      payment: PaymentAttempt.read(body['payment']),
    );
  }

  /// Adds [minutes] to the time the customer authorises. Nothing is charged
  /// now; it raises the ceiling the final charge may reach.
  Future<int> extend(String bookingId, {required int minutes}) async {
    final Map<String, dynamic> body = await _post(
      bookingExtend(bookingId),
      'extend',
      data: {'minutes': minutes},
    );
    return asInt(body['authorizedDurationMinutes']);
  }

  /// Answers the tasker's request for more time while the job is in progress.
  /// Approving adds the minutes to what the customer is billed for; declining
  /// leaves the job as it is. Answers with the booking as it now stands.
  Future<Booking?> respondToExtensionRequest(
    String bookingId,
    String requestId, {
    required bool approve,
  }) async => _bookingIn(
    await _post(
      extensionRequestRespond(bookingId, requestId),
      'respondToExtensionRequest',
      data: {'approve': approve},
    ),
  );

  /// Accepts the extra time a job ran over by, which lets the held charge go
  /// through.
  Future<({Booking? booking, PaymentAttempt payment})> approveDurationReview(
    String bookingId,
  ) async {
    final Map<String, dynamic> body = await _post(
      bookingDurationReviewApprove(bookingId),
      'approveDurationReview',
    );
    return (
      booking: _bookingIn(body),
      payment: PaymentAttempt.read(body['payment']),
    );
  }

  /// Sets the tip. Refused once the booking is paid.
  Future<void> updateTip(String bookingId, {required double tipAmount}) async {
    try {
      await _dio.iPatch(
        bookingBilling(bookingId),
        data: {'tipAmount': double.parse(tipAmount.toStringAsFixed(2))},
      );
    } catch (e) {
      throw _failed(e, 'updateTip');
    }
  }

  /// Calls the booking off. Refused once work has started.
  Future<void> cancel(String bookingId, {required String reason}) async {
    await _post(
      bookingCancel(bookingId),
      'cancel',
      data: {
        'reason': reason.trim().length < 3 ? 'Changed my mind.' : reason.trim(),
      },
    );
  }

  /// Moves a pending or confirmed booking to another open slot. It goes back
  /// to pending, for the tasker to confirm the new time.
  Future<Booking?> reschedule(
    String bookingId, {
    required String date,
    required String time,
  }) async => _bookingIn(
    await _post(
      bookingReschedule(bookingId),
      'reschedule',
      data: {'date': date, 'time': time},
    ),
  );

  Future<RescheduleProposal> proposal(
    String bookingId,
    String proposalId,
  ) async => RescheduleProposal.fromJson(
    await _get(rescheduleProposal(bookingId, proposalId), 'proposal'),
  );

  /// Accepts or declines a time the tasker proposed.
  Future<RescheduleProposal> respondToProposal(
    String bookingId,
    String proposalId, {
    required bool accept,
  }) async => RescheduleProposal.fromJson(
    await _post(
      rescheduleProposalRespond(bookingId, proposalId),
      'respondToProposal',
      data: {'accept': accept},
    ),
  );

  Future<BookingPaymentState> payment(String bookingId) async =>
      BookingPaymentState.fromJson(
        await _get(bookingPayment(bookingId), 'payment'),
      );

  /// Tries the final charge again — with another saved card when
  /// [paymentMethodId] is given.
  Future<PaymentAttempt> retryPayment(
    String bookingId, {
    String? paymentMethodId,
  }) async => PaymentAttempt.read(
    await _post(
      bookingPaymentRetry(bookingId),
      'retryPayment',
      data: {
        if (paymentMethodId != null && paymentMethodId.isNotEmpty)
          'paymentMethodId': paymentMethodId,
      },
    ),
  );

  Booking? _bookingIn(Map<String, dynamic> body) {
    final Object? nested = body['booking'];
    if (nested is Map && asText(nested['id']).isNotEmpty) {
      return Booking.fromJson(Map<String, dynamic>.from(nested));
    }
    if (asText(body['id']).isNotEmpty && body.containsKey('status')) {
      return Booking.fromJson(body);
    }
    return null;
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> body, String key) {
    final Object? nested = body[key] ?? body['data'];
    return nested is Map ? Map<String, dynamic>.from(nested) : body;
  }

  Future<Map<String, dynamic>> _get(String url, String tag) async {
    dynamic result;
    try {
      result = await _dio.iGet(url);
    } catch (e) {
      throw _failed(e, tag);
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> _post(
    String url,
    String tag, {
    Map<String, dynamic>? data,
  }) async {
    dynamic result;
    try {
      result = await _dio.iPost(url, data: data ?? const {});
    } catch (e) {
      throw _failed(e, tag);
    }
    return result is Map ? Map<String, dynamic>.from(result) : const {};
  }

  ApiError _failed(Object e, String tag) {
    final ApiError error = ApiError.from(e);
    log(
      'failed....${error.statusCode} ${error.displayMessage}',
      name: '$tag | catch | TaskService',
    );
    return error;
  }
}
