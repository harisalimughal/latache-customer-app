import 'package:latache/Messages/chat_policy.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Calls/call_launcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Disputes/view/dispute_screen.dart';
import 'package:latache/Disputes/view/report_problem_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Support/view/new_support_request_screen.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/core/active_timer_view_model.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Tasker/view_model/task_details_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Tasker/widgets/task_action_sheets.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Tasker/widgets/pay_step.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/reviews_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Calls/widgets/call_history_card.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view/payment_methods_screen.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/task_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:intl/intl.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:latache/core/review_prompt.dart';

/// Position of the Wallet tab in the dashboard's nav bar.
const int _walletTabIndex = 3;

/// One task, live: where it stands, what the customer can do about it right
/// now, and the job itself.
///
/// Opened from a task card, the reminder card's "Track", and anywhere else a
/// booking is named. The top of the screen changes with the job — a request
/// waiting on the tasker, the tasker on a map, the start code at the door, the
/// running clock, the completion code, the approval, the final charge — and it
/// moves on by itself as the tasker's app moves the booking forward.
class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({
    super.key,
    required this.bookingId,
    this.seed,
    this.proposalId = '',
    this.tasks,
    this.taskerApi,
    this.realtime,
    this.stripe,
    this.reviews,
    this.disputes,
    this.uploads,
    this.pickPhotos = pickTaskPhotos,
    this.showMapTiles = true,
  });

  final String bookingId;

  /// The booking as the caller already has it, so the screen paints at once
  /// and refreshes underneath.
  final Booking? seed;

  /// A reschedule proposal to show for answering — set when the screen is
  /// opened from the notification about it.
  final String proposalId;

  /// Injected by tests; built on [FlutterDio] in the app.
  final TaskService? tasks;
  final TaskerApiService? taskerApi;
  final RealtimeService? realtime;
  final StripeCheckout? stripe;
  final ReviewsService? reviews;
  final DisputesService? disputes;
  final UploadsService? uploads;
  final PhotosPicker pickPhotos;

  /// Off in tests, which cannot fetch map tiles.
  final bool showMapTiles;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<TaskDetailsViewModel>(
        create: (context) => TaskDetailsViewModel(
          bookingId: bookingId,
          seed: seed,
          tasks: tasks,
          realtime: realtime,
          stripe: stripe,
          reviews: reviews,
          disputes: disputes,
          onBookingChanged: () {
            // The lists behind this screen hold the booking too.
            context.read<TaskerViewModel?>()?.refresh();
            context.read<HomeViewModel?>()?.refreshOverview();
          },
        ),
        child: _TaskDetailsBody(
          taskerApi: taskerApi ?? TaskerApiService(FlutterDio()),
          showMapTiles: showMapTiles,
          disputes: disputes,
          uploads: uploads,
          pickPhotos: pickPhotos,
        ),
      );
}

class _TaskDetailsBody extends StatefulWidget {
  const _TaskDetailsBody({
    required this.taskerApi,
    required this.showMapTiles,
    required this.disputes,
    required this.uploads,
    required this.pickPhotos,
  });

  final TaskerApiService taskerApi;
  final bool showMapTiles;
  final DisputesService? disputes;
  final UploadsService? uploads;
  final PhotosPicker pickPhotos;

  @override
  State<_TaskDetailsBody> createState() => _TaskDetailsBodyState();
}

class _TaskDetailsBodyState extends State<_TaskDetailsBody>
    implements TaskDetailsView {
  late TaskDetailsViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<TaskDetailsViewModel>();
    _provider.addListener(_maybeOpenReview);
    _provider.init(view: this);
    // This job's own screen: the floating timer steps aside while it is open.
    _floatingTimer = context.read<ActiveTimerViewModel?>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _floatingTimer?.setViewing(_provider.bookingId));
    final String proposalId = context
        .findAncestorWidgetOfExactType<TaskDetailsScreen>()!
        .proposalId;
    if (proposalId.isNotEmpty) _provider.showProposal(proposalId);
  }

  ActiveTimerViewModel? _floatingTimer;

  @override
  void dispose() {
    _provider.removeListener(_maybeOpenReview);
    _provider.detach(this);
    // Leaving: the floating timer comes back, fresh. Not while the tree is
    // being torn down, so after the frame.
    final ActiveTimerViewModel? floating = _floatingTimer;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      floating?.setViewing(null);
      floating?.refresh();
    });
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Actions.

  void _message(Booking booking) {
    final ChatViewModel? chat = context.read<ChatViewModel?>();
    if (chat == null) return;
    final BookingCounterparty tasker = booking.counterparty;
    // Only while the booking is active, the same rule as calls.
    if (!ChatPolicy.guard(
      context,
      name: tasker.firstName,
      status: booking.status,
    )) {
      return;
    }
    chat.openWithTasker(
      ChatParticipant(
        id: tasker.id,
        name: tasker.name,
        avatar: tasker.photoUrl,
        role: 'tasker',
      ),
    );
    pushScreen(context, withNavBar: true, screen: const ChatScreen());
  }

  /// Calls are offered only in the stages the server allows them in —
  /// accepted and not yet finished.
  bool _callable(BookingStatus status) =>
      status == BookingStatus.confirmed ||
      status == BookingStatus.enRoute ||
      status == BookingStatus.arrived ||
      status == BookingStatus.inProgress;

  void _call(Booking booking, CallType type) => CallLauncher.start(
    context,
    bookingId: booking.id,
    status: booking.status,
    party: CallParty(
      id: booking.counterparty.id,
      name: booking.counterparty.name,
      avatar: booking.counterparty.photoUrl,
    ),
    type: type,
    serviceName: booking.serviceName,
  );

  bool _reviewPrompting = false;

  /// When the job ends, the review opens by itself, once per job.
  Future<void> _maybeOpenReview() async {
    final Booking? booking = _provider.booking;
    if (_reviewPrompting || booking == null || !_provider.reviewDue) return;
    _reviewPrompting = true;
    if (await ReviewPrompt.claim(booking.id) && mounted && _provider.reviewDue) {
      // Let the screen settle on its new state before the sheet rises.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (mounted && _provider.reviewDue) await _review(booking);
    }
    _reviewPrompting = false;
  }

  Future<void> _review(Booking booking) async {
    final TaskReview? existing = _provider.myReview;
    final ({int rating, String comment})? review = await ReviewSheet.show(
      context,
      taskerName: booking.counterparty.firstName,
      initialRating: existing?.rating.round() ?? 0,
      initialComment: existing?.comment ?? '',
    );
    if (review == null) return;
    if (await _provider.saveReview(
      rating: review.rating,
      comment: review.comment,
    )) {
      if (mounted) context.read<TaskerViewModel?>()?.refreshReviews();
    }
  }

  Future<void> _reportProblem(Booking booking) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportProblemScreen(
          bookingId: booking.id,
          taskerName: booking.counterparty.firstName,
          serviceName: booking.serviceName,
          disputes: widget.disputes,
          uploads: widget.uploads,
          pickPhotos: widget.pickPhotos,
        ),
      ),
    );
    await _provider.reloadDisputes();
  }

  Future<void> _openDispute(Dispute dispute) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DisputeScreen(
          disputeId: dispute.id,
          disputes: widget.disputes,
          uploads: widget.uploads,
          pickPhotos: widget.pickPhotos,
        ),
      ),
    );
    await _provider.reloadDisputes();
  }

  /// Reviews and disputes, under whatever stage card the job is on.
  List<Widget> _afterCareCards(TaskDetailsViewModel model, Booking booking) {
    final String name = booking.counterparty.firstName.isEmpty
        ? AppLocalizations.of(context).uiYourTaskerLower
        : booking.counterparty.firstName;
    final TaskReview? review = model.myReview;
    return [
      if (model.canReview)
        StageCard(
          icon: Icons.star_outline_rounded,
          color: AppColor.pending,
          title: review == null
              ? AppLocalizations.of(context).uiRateName(name)
              : AppLocalizations.of(context).uiYourReview,
          message: review == null
              ? AppLocalizations.of(context).uiHowWasTheJob
              : review.comment,
          trailing: review == null
              ? null
              : StarRatingInput(rating: review.rating.round(), size: 18),
          children: [
            OutlineAction(
              label: review == null
                  ? AppLocalizations.of(context).uiWriteAReview
                  : AppLocalizations.of(context).uiEditReview,
              icon: Icons.rate_review_outlined,
              loading: model.isBusy(TaskAction.review),
              onTap: review != null && !review.canEdit
                  ? null
                  : () => _review(booking),
            ),
          ],
        ),
      for (final Dispute dispute in model.disputes)
        GestureDetector(
          onTap: () => _openDispute(dispute),
          behavior: HitTestBehavior.opaque,
          child: StageCard(
            icon: Icons.flag_outlined,
            color: dispute.isActive ? AppColor.danger : AppColor.textSecondary,
            title: AppLocalizations.of(context)
                .uiDisputeLabel(dispute.category.localizedLabel(context)),
            message: dispute.isActive
                ? AppLocalizations.of(context).uiSupportLookingInto
                : AppLocalizations.of(context).uiTapToSeeResolved,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: softTint(AppColor.danger, radius: 20, alpha: 0.1),
              child: Text(
                localizedDisputeStatus(
                  AppLocalizations.of(context),
                  dispute.status,
                ),
                style: AppFonts.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColor.danger,
                ),
              ),
            ),
          ),
        ),
      if (model.canReportProblem)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Center(
            child: TextButton.icon(
              onPressed: () => _reportProblem(booking),
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: Text(
                AppLocalizations.of(context).disputeReportProblem,
                style: AppFonts.body(fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColor.danger),
            ),
          ),
        ),
      // While the work is under way the timer card is the whole screen: help is
      // there (the complaint button on it), so no extra support link below.
      if (booking.status != BookingStatus.inProgress)
        Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Center(
          child: TextButton.icon(
            onPressed: () => _contactSupport(booking),
            icon: const Icon(Icons.support_agent_rounded, size: 18),
            label: Text(
              AppLocalizations.of(context).uiContactSupportBooking,
              style: AppFonts.body(fontWeight: FontWeight.w800),
            ),
            style: TextButton.styleFrom(foregroundColor: AppColor.primary),
          ),
        ),
      ),
    ];
  }

  /// Help with anything about the job — not only a dispute over the work.
  Future<void> _contactSupport(Booking booking) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewSupportRequestScreen(
          bookingId: booking.id,
          bookingLabel: [
            booking.serviceName,
            booking.formattedDate,
          ].where((part) => part.isNotEmpty).join(' · '),
        ),
      ),
    );
  }

  Future<void> _addCard() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const PaymentMethodsScreen()));

  /// Back to the dashboard, on the Wallet tab, to add funds before paying.
  void _openWallet() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.read<HomeViewModel?>()?.goToTab(_walletTabIndex);
  }

  /// What the tasker wrote about the work, in a sheet.
  Future<void> _showNotes(String notes) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColor.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).uiTaskNotes,
              style: AppFonts.heading(fontSize: 22, color: AppColor.textPrimary),
            ),
            const SizedBox(height: 10),
            Text(
              notes,
              style: AppFonts.body(
                fontSize: 14.5,
                height: 1.5,
                color: AppColor.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _extend(Booking booking) async {
    final int? minutes = await ExtendTimeSheet.show(
      context,
      taskerName: booking.counterparty.firstName,
      hourlyRate: booking.hourlyRate > 0 ? booking.rateLabel : null,
    );
    if (minutes != null) await _provider.extend(minutes);
  }

  Future<void> _cancel(Booking booking) async {
    final String? reason = await CancelBookingSheet.show(
      context,
      taskerName: booking.counterparty.firstName,
      pending: booking.status == BookingStatus.pending,
    );
    if (reason != null) await _provider.cancel(reason);
  }

  Future<void> _reschedule(Booking booking) async {
    final ({String date, String time})? slot = await RescheduleSheet.show(
      context,
      taskerId: booking.counterparty.id,
      taskerName: booking.counterparty.firstName,
      api: widget.taskerApi,
      currentDate: booking.date,
      currentTime: booking.startTime,
      // No time fits: talk to the tasker.
      onMessage: () {
        if (mounted) _message(booking);
      },
    );
    if (slot != null) {
      await _provider.reschedule(date: slot.date, time: slot.time);
    }
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final TaskDetailsViewModel model = context.watch<TaskDetailsViewModel>();
    final Booking? booking = model.booking;

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(
            title:
                booking?.serviceName ??
                AppLocalizations.of(context).uiTaskDetailsTitle,
          ),
          Expanded(
            child: booking == null
                ? _LoadingOrError(model: model)
                : RefreshIndicator(
                    color: AppColor.primary,
                    onRefresh: model.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        MaxWidthBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // While the work is under way the timer card is the
                              // screen: the status banner above it adds nothing.
                              if (booking.status != BookingStatus.inProgress) ...[
                                _StatusHero(booking: booking),
                                const SizedBox(height: 16),
                              ],
                              ..._stageCards(model, booking),
                              ..._afterCareCards(model, booking),
                              _TaskerCard(
                                booking: booking,
                                onMessage: model.canMessage
                                    ? () => _message(booking)
                                    : null,
                                onCall: _callable(booking.status)
                                    ? (type) => _call(booking, type)
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _JobDetailsCard(booking: booking),
                              const SizedBox(height: 14),
                              _PriceCard(booking: booking),
                              CallHistoryCard(
                                bookingId: booking.id,
                                // A new status can mean a call just happened.
                                refreshKey: booking.status,
                              ),
                              if (model.canReschedule || model.canCancel) ...[
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    if (model.canReschedule)
                                      Expanded(
                                        child: OutlineAction(
                                          label: AppLocalizations.of(context)
                                              .taskReschedule,
                                          icon: Icons.event_repeat_rounded,
                                          loading: model.isBusy(
                                            TaskAction.reschedule,
                                          ),
                                          onTap: () => _reschedule(booking),
                                        ),
                                      ),
                                    if (model.canReschedule && model.canCancel)
                                      const SizedBox(width: 10),
                                    if (model.canCancel)
                                      Expanded(
                                        child: OutlineAction(
                                          label:
                                              booking.status ==
                                                  BookingStatus.pending
                                              ? AppLocalizations.of(context)
                                                    .uiWithdraw
                                              : AppLocalizations.of(context)
                                                    .actionCancel,
                                          icon: Icons.close_rounded,
                                          color: AppColor.danger,
                                          loading: model.isBusy(
                                            TaskAction.cancel,
                                          ),
                                          onTap: () => _cancel(booking),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// What the customer needs to see, or do, at this stage of the job.
  List<Widget> _stageCards(TaskDetailsViewModel model, Booking booking) {
    final String name = booking.counterparty.firstName.isEmpty
        ? AppLocalizations.of(context).uiYourTasker
        : booking.counterparty.firstName;
    final RescheduleProposal? proposal = model.proposal;

    return [
      if (proposal != null)
        StageCard(
          icon: Icons.event_repeat_rounded,
          color: AppColor.pending,
          title: AppLocalizations.of(context).uiSuggestedNewTime(name),
          message: [
            if (proposal.proposedAt != null)
              DateFormat("EEEE d MMM 'at' h:mm a").format(proposal.proposedAt!),
            if (proposal.note.isNotEmpty) '“${proposal.note}”',
          ].join('\n'),
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlineAction(
                    label: AppLocalizations.of(context).callDecline,
                    icon: Icons.close_rounded,
                    color: AppColor.textSecondary,
                    loading: model.isBusy(TaskAction.declineProposal),
                    onTap: () => model.respondToProposal(accept: false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: AppLocalizations.of(context).callAccept,
                    height: 46,
                    shadow: false,
                    loading: model.isBusy(TaskAction.acceptProposal),
                    onPressed: () => model.respondToProposal(accept: true),
                  ),
                ),
              ],
            ),
          ],
        ),
      if (model.extensionRequest != null)
        _ExtensionRequestCard(
          request: model.extensionRequest!,
          booking: booking,
          taskerName: name,
          model: model,
        ),
      ...switch (booking.status) {
        BookingStatus.pending => [
          StageCard(
            icon: Icons.hourglass_top_rounded,
            title: AppLocalizations.of(context).uiWaitingToAccept(name),
            message: AppLocalizations.of(context).uiNothingChargedNow(name),
          ),
        ],
        BookingStatus.awaitingPayment => [
          StageCard(
            icon: Icons.payments_outlined,
            color: AppColor.pending,
            title: AppLocalizations.of(context).uiAcceptedChooseHowToPay(name),
            message:
                AppLocalizations.of(context).uiPayOrCash(name) +
                (booking.timing.estimatedDurationMinutes > 0
                    ? ' ${AppLocalizations.of(context).uiEstimateCoversExtra(booking.timing.durationLabel)}'
                    : '') +
                (booking.paymentDueAt == null
                    ? ''
                    : '\n\n${AppLocalizations.of(context).uiChooseByOrCancelled(_dueLabel(booking.paymentDueAt!))}'),
            children: [
              PayStep(
                amountDueLabel: booking.payment.amountDueLabel,
                initialMethodId: booking.paymentSource == 'stripe'
                    ? ''
                    : booking.paymentSource,
                paying: model.isBusy(TaskAction.pay),
                onPay: model.payForBooking,
                onTopUp: _openWallet,
                onAddCard: _addCard,
              ),
            ],
          ),
        ],
        BookingStatus.confirmed || BookingStatus.unknown => [
          StageCard(
            icon: Icons.event_available_rounded,
            color: AppColor.success,
            title: AppLocalizations.of(context).uiNameIsBooked(name),
            message: AppLocalizations.of(context)
                .uiFollowOnMap(booking.weekday),
          ),
        ],
        BookingStatus.enRoute ||
        BookingStatus.arrived => _arrivalCards(model, booking, name),
        BookingStatus.inProgress => _workCards(model, booking, name),
        BookingStatus.awaitingApproval => [
          StageCard(
            icon: Icons.fact_check_outlined,
            title: AppLocalizations.of(context).uiNameFinishedJob(name),
            message: booking.timing.completionApprovalDueAt == null
                ? AppLocalizations.of(context).uiCheckAndApprove
                : AppLocalizations.of(context).uiCheckAndApproveBy(
                    DateFormat("d MMM 'at' h:mm a")
                        .format(booking.timing.completionApprovalDueAt!),
                  ),
            children: [
              if (model.timer != null) ...[
                TaskTimerPanel(timer: model.timer!),
                const SizedBox(height: 14),
              ],
              PrimaryButton(
                label: AppLocalizations.of(context).taskApproveComplete,
                icon: Icons.verified_rounded,
                height: 50,
                loading: model.isBusy(TaskAction.approveCompletion),
                onPressed: model.approveCompletion,
              ),
            ],
          ),
        ],
        BookingStatus.completed => _completedCards(model, booking),
        BookingStatus.cancelled => [
          StageCard(
            icon: Icons.event_busy_rounded,
            color: AppColor.danger,
            title: switch (booking.cancelledByRole) {
              'customer' => AppLocalizations.of(context).uiYouCancelledBooking,
              'tasker' => AppLocalizations.of(
                context,
              ).uiNameCancelledBooking(name),
              'system'
                  when booking.cancellationReason.toLowerCase().contains(
                    'payment',
                  ) =>
                AppLocalizations.of(context).uiCancelledPaymentLate,
              'system' => AppLocalizations.of(context).uiRequestExpired,
              _ => AppLocalizations.of(context).uiBookingWasCancelled,
            },
            message: booking.cancellationReason,
          ),
        ],
        BookingStatus.disputed => [
          StageCard(
            icon: Icons.gavel_rounded,
            color: AppColor.danger,
            title: AppLocalizations.of(context).taskUnderReview,
          ),
        ],
      },
    ];
  }

  List<Widget> _arrivalCards(
    TaskDetailsViewModel model,
    Booking booking,
    String name,
  ) {
    final bool arrived = booking.status == BookingStatus.arrived;
    final WorkVerificationState verification = model.verification;
    final BookingNavigation? navigation = model.navigation;
    final WorkCode? code = model.code?.purpose == WorkCodePurpose.start
        ? model.code
        : null;

    final StageCard mapCard = StageCard(
      icon: arrived
          ? Icons.door_front_door_outlined
          : Icons.directions_car_filled_outlined,
      title: arrived
          ? AppLocalizations.of(context).uiNameHasArrived(name)
          : AppLocalizations.of(context).uiNameIsOnTheWay(name),
      message: arrived
          ? null
          : navigation?.tasker?.capturedAt == null
          ? AppLocalizations.of(context).uiLivePositionSoon
          : null,
      children: [
        if (navigation != null &&
            (navigation.tasker != null || navigation.hasDestination))
          LiveTrackingMap(
            navigation: navigation,
            taskerInitials: booking.counterparty.initials,
            showTiles: widget.showMapTiles,
            // The photo of the door is in: the map folds down to a strip.
            autoMinimize: arrived && verification.frontDoor != null,
          ),
      ],
    );

    // The photo is in, so the thing to do is the code: it comes first, with the
    // photo as a small picture, and the map follows. Nothing to scroll for.
    final bool codeFirst =
        arrived && verification.required && verification.frontDoor != null;

    final Widget? codeCard = arrived && verification.required
        ? StageCard(
            icon: Icons.pin_rounded,
            title: verification.frontDoor == null
                ? AppLocalizations.of(context).uiWaitingArrivalPhoto(name)
                : AppLocalizations.of(context).uiShareStartCode,
            message: verification.frontDoor == null
                ? AppLocalizations.of(context).uiPhotographsFrontDoor(name)
                : AppLocalizations.of(context).uiCheckPhotoGiveCode(name),
            // The photo sits in the corner, small: it has been looked at, and the
            // code is what is needed now.
            trailing: verification.frontDoor == null
                ? null
                : ProofThumbnail(
                    proof: verification.frontDoor!,
                    caption: AppLocalizations.of(context)
                        .uiFrontDoorAt(_time(verification.frontDoor!.capturedAt)),
                  ),
            children: [
              if (code != null)
                WorkCodePanel(
                  code: code,
                  taskerName: name,
                  regenerating: model.isBusy(TaskAction.startCode),
                  onRegenerate: model.generateStartCode,
                )
              else if (verification.canIssueStartCode)
                PrimaryButton(
                  label: verification.startCodePending
                      ? AppLocalizations.of(context).uiShowNewStartCode
                      : AppLocalizations.of(context).uiGetStartCode,
                  icon: Icons.password_rounded,
                  height: 50,
                  loading: model.isBusy(TaskAction.startCode),
                  onPressed: model.generateStartCode,
                ),
            ],
          )
        : null;

    final Widget? aboutToStart = arrived && !verification.required
        ? StageCard(
            icon: Icons.timer_outlined,
            title: AppLocalizations.of(context).uiAboutToStart,
            message: AppLocalizations.of(context).uiStartsTimerWhenWork(name),
          )
        : null;

    return [
      if (codeFirst && codeCard != null) codeCard,
      mapCard,
      if (!codeFirst && codeCard != null) codeCard,
      ?aboutToStart,
    ];
  }

  List<Widget> _workCards(
    TaskDetailsViewModel model,
    Booking booking,
    String name,
  ) {
    final WorkVerificationState verification = model.verification;
    final WorkCode? code = model.code?.purpose == WorkCodePurpose.completion
        ? model.code
        : null;
    final bool proofIn = verification.completionProof != null;

    final TaskTimer? timer = model.timer;
    return [
      if (timer != null)
        // The same card as on the tasker's side: one design for the job under way.
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: WorkTimerHero(
            timer: timer,
            serviceName: booking.serviceName,
            address: booking.details.fullAddress.isEmpty
                ? booking.location.displayAddress
                : booking.details.fullAddress,
            onNotes: timer.notes.trim().isEmpty
                ? null
                : () => _showNotes(timer.notes),
            onComplaint: () => _reportProblem(booking),
            // Time can be added only once the booked time is used up.
            canAddTimeAt: model.canExtend && !timer.isStopped
                ? model.canExtendAt
                : null,
            addingTime: model.isBusy(TaskAction.extend),
            onAddTime: () => _extend(booking),
          ),
        )
      else
        StageCard(
          icon: Icons.handyman_outlined,
          title: proofIn ? '$name has finished' : '$name is working',
          children: [
            Text(
              AppLocalizations.of(context).uiTimerLoading,
              style: AppFonts.body(color: AppColor.textSecondary),
            ),
          ],
        ),
      if (verification.required && proofIn)
        StageCard(
          icon: Icons.fact_check_outlined,
          title: AppLocalizations.of(context).uiCheckWorkCode,
          message: AppLocalizations.of(context).uiTimerStoppedGiveCode(name),
          children: [
            ProofPhoto(
              proof: verification.completionProof!,
              caption: AppLocalizations.of(context).uiFinishedWorkAt(
                _time(verification.completionProof!.capturedAt),
              ),
            ),
            const SizedBox(height: 12),
            if (code != null)
              WorkCodePanel(
                code: code,
                taskerName: name,
                regenerating: model.isBusy(TaskAction.completionCode),
                onRegenerate: model.generateCompletionCode,
              )
            else if (verification.canIssueCompletionCode)
              PrimaryButton(
                label: AppLocalizations.of(context).taskGetCompletionCode,
                icon: Icons.password_rounded,
                height: 50,
                loading: model.isBusy(TaskAction.completionCode),
                onPressed: model.generateCompletionCode,
              ),
          ],
        )
      else if (model.canApproveCompletion)
        StageCard(
          icon: Icons.fact_check_outlined,
          title: AppLocalizations.of(context).uiApproveFinished,
          message: AppLocalizations.of(context).uiTimerStopped,
          children: [
            PrimaryButton(
              label: AppLocalizations.of(context).taskApproveComplete,
              icon: Icons.verified_rounded,
              height: 50,
              loading: model.isBusy(TaskAction.approveCompletion),
              onPressed: model.approveCompletion,
            ),
          ],
        ),
    ];
  }

  List<Widget> _completedCards(TaskDetailsViewModel model, Booking booking) {
    final BookingPaymentState? payment = model.payment;
    return [
      StageCard(
        icon: Icons.task_alt_rounded,
        color: AppColor.success,
        title: AppLocalizations.of(context).taskJobComplete,
        message: payment == null ? null : _paymentMessage(payment, booking),
        trailing: payment == null ? null : _PaymentChip(payment: payment),
        children: [
          if (payment != null && payment.needsDurationReview) ...[
            _OvertimeSummary(
              booking: booking,
              timer: model.timer,
              review: payment.durationReview,
            ),
            PrimaryButton(
              // Naming the amount on the button itself: this is the tap that
              // spends it.
              label: payment.durationReview == null
                  ? AppLocalizations.of(context).uiApproveExtraTime
                  : AppLocalizations.of(
                      context,
                    ).uiApproveAndPay(payment.durationReview!.remainingLabel),
              icon: Icons.more_time_rounded,
              height: 50,
              loading: model.isBusy(TaskAction.approveDuration),
              onPressed: model.approveExtraTime,
            ),
          ] else if (payment != null && payment.needsPaymentMethod) ...[
            // Nothing to charge with. The way out comes first — topping up or
            // adding a card — and the charge is then retried.
            PrimaryButton(
              label: payment.source == 'wallet'
                  ? AppLocalizations.of(context).uiTopUpWallet
                  : AppLocalizations.of(context).uiAddACard,
              icon: payment.source == 'wallet'
                  ? Icons.account_balance_wallet_rounded
                  : Icons.add_card_rounded,
              height: 50,
              onPressed: payment.source == 'wallet' ? _openWallet : _addCard,
            ),
            const SizedBox(height: 10),
            OutlineAction(
              label: AppLocalizations.of(context).taskTryPaymentAgain,
              icon: Icons.refresh_rounded,
              loading: model.isBusy(TaskAction.retryPayment),
              onTap: model.retryPayment,
            ),
          ] else if (payment != null && payment.canRetry) ...[
            PrimaryButton(
              label: payment.status == 'requires_action'
                  ? AppLocalizations.of(context).uiConfirmPayment
                  : AppLocalizations.of(context).uiRetryPayment,
              icon: Icons.refresh_rounded,
              height: 50,
              loading: model.isBusy(TaskAction.retryPayment),
              onPressed: model.retryPayment,
            ),
          ],
        ],
      ),
    ];
  }

  String _paymentMessage(BookingPaymentState payment, Booking booking) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String total = payment.totalChargedAmount == null
        ? booking.payment.totalLabel
        : payment.currency.formatExact(payment.totalChargedAmount!);
    return switch (payment.status) {
      'paid' => text.uiPaidThanks(total),
      'cash_confirmation_required' => text.uiPayInCash(
        booking.counterparty.firstName,
        total,
      ),
      'cash_confirmed' => text.uiPaidInCash(total),
      'processing' => text.uiPaymentProcessing(total),
      'requires_action' => text.uiBankNeedsConfirm,
      'failed' =>
        payment.failureReason.isEmpty
            ? text.uiPaymentDidNotGoThrough
            : payment.failureReason,
      'on_hold_dispute' => text.uiPaymentOnHoldDispute,
      // Owed, with nothing to take it with. The buttons below say what to do;
      // this says what happened, in the server's words when it has them.
      'payment_method_required' =>
        payment.failureReason.isNotEmpty
            ? text.uiReasonStillToPay(payment.failureReason, total)
            : payment.source == 'wallet'
            ? text.uiWalletDoesNotCover(total)
            : text.uiNoCardSaved(total),
      // The figures are said properly by the card under this, so this line
      // only has to explain why nothing has been charged.
      'review_required_duration_exceeded' => text.uiDurationReviewNote,
      'refunded' => text.uiRefunded,
      'partially_refunded' => text.uiPartlyRefunded,
      _ => text.uiFinalChargePreparing,
    };
  }

  String _time(DateTime? at) =>
      at == null ? '' : DateFormat('h:mm a').format(at);

  /// "3:45 PM" today, "Fri 3:45 PM" on another day.
  String _dueLabel(DateTime at) {
    final DateTime now = DateTime.now();
    final bool today =
        at.year == now.year && at.month == now.month && at.day == now.day;
    return DateFormat(today ? 'h:mm a' : 'EEE h:mm a').format(at);
  }

  @override
  setViewModel(t) => _provider = t;

  @override
  showError(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  showSuccess(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

// -----------------------------------------------------------------------------

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.model});

  final TaskDetailsViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.loadError.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: AppColor.primary),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyStateBox(
              icon: Icons.cloud_off_rounded,
              message: model.loadError,
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: AppLocalizations.of(context).actionRetry,
              height: 48,
              onPressed: model.load,
            ),
          ],
        ),
      ),
    );
  }
}

/// The terracotta panel at the top: the status in words, when, and the
/// stepper.
class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.booking});

  final Booking booking;

  String _headline(AppLocalizations text) {
    final String name = booking.counterparty.firstName.isEmpty
        ? text.uiYourTasker
        : booking.counterparty.firstName;
    return switch (booking.status) {
      BookingStatus.pending => text.uiRequestSentTo(name),
      BookingStatus.awaitingPayment => text.uiAcceptedPaymentDueName(name),
      BookingStatus.confirmed ||
      BookingStatus.unknown => text.uiNameIsBooked(name),
      BookingStatus.enRoute => text.uiNameIsOnTheWay(name),
      BookingStatus.arrived => text.uiNameHasArrived(name),
      BookingStatus.inProgress => text.uiNameIsWorking(name),
      BookingStatus.awaitingApproval => text.uiReadyForApproval,
      BookingStatus.completed => text.uiJobCompleteShort,
      BookingStatus.cancelled => text.bookingStatusCancelled,
      BookingStatus.disputed => text.uiUnderReviewShort,
    };
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
    decoration: BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.circular(22),
      boxShadow: AppShadows.primary,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            booking.status.localizedLabel(context).toUpperCase(),
            style: AppFonts.body(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _headline(AppLocalizations.of(context)),
          style: AppFonts.body(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.3,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${booking.weekday}, ${DateFormat('d MMM yyyy').format(booking.scheduledAt)} · ${booking.timeRangeLabel}',
          style: AppFonts.body(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
        if (booking.status != BookingStatus.cancelled) ...[
          const SizedBox(height: 16),
          TaskProgressSteps(status: booking.status),
        ],
      ],
    ),
  );
}

class _TaskerCard extends StatelessWidget {
  const _TaskerCard({
    required this.booking,
    required this.onMessage,
    required this.onCall,
  });

  final Booking booking;
  final VoidCallback? onMessage;
  final ValueChanged<CallType>? onCall;

  @override
  Widget build(BuildContext context) {
    final BookingCounterparty tasker = booking.counterparty;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      child: Row(
        children: [
          TaskerAvatar(
            photoUrl: tasker.photoUrl,
            initials: tasker.initials,
            size: 52,
            circle: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tasker.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (tasker.rating > 0)
                      MetaChip(
                        icon: Icons.star_rounded,
                        label: tasker.rating.toStringAsFixed(1),
                        color: AppColor.pending,
                        bold: true,
                      ),
                    MetaChip(
                      icon: Icons.work_outline_rounded,
                      label: booking.serviceName,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onCall != null) ...[
            _RoundAction(
              icon: Icons.call_outlined,
              label: AppLocalizations.of(context).uiCallName(tasker.firstName),
              onTap: () => onCall!(CallType.voice),
            ),
            //we dont need video call in out app.
            // _RoundAction(
            //   icon: Icons.videocam_outlined,
            //   label: 'Video call ${tasker.firstName}',
            //   onTap: () => onCall!(CallType.video),
            // ),
          ],
          if (onMessage != null)
            _RoundAction(
              icon: Icons.chat_bubble_outline_rounded,
              label: AppLocalizations.of(context)
                  .uiMessageName(tasker.firstName),
              onTap: onMessage!,
            ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8),
    child: Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: Container(
            height: 44,
            width: 44,
            decoration: softTint(AppColor.primary, radius: 22, alpha: 0.10),
            child: Icon(icon, size: 20, color: AppColor.primary),
          ),
        ),
      ),
    ),
  );
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
      child: loading
          ? SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColor.primary,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: AppColor.primary),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: AppFonts.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
              ],
            ),
    ),
  );
}

class _PaymentChip extends StatelessWidget {
  const _PaymentChip({required this.payment});

  final BookingPaymentState payment;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, Color color) = payment.isPaid
        ? (text.uiPaidWord, AppColor.success)
        : payment.needsCustomer
        ? (text.uiActionNeeded, AppColor.danger)
        : (text.uiPendingWord, AppColor.pending);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: softTint(color, radius: 20, alpha: 0.12),
      child: Text(
        label,
        style: AppFonts.body(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _JobDetailsCard extends StatelessWidget {
  const _JobDetailsCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final BookingDetails details = booking.details;
    final String address = details.fullAddress.isEmpty
        ? booking.location.displayAddress
        : details.fullAddress;
    final List<BookingAttachment> photos = [
      for (final BookingAttachment file in details.attachments)
        if (file.isImage && file.url.isNotEmpty) file,
    ];
    return SoftCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(title: AppLocalizations.of(context).taskJobDetails),
          const SizedBox(height: 12),
          if (booking.serviceOptionName.isNotEmpty)
            _DetailRow(
              icon: Icons.tune_rounded,
              text: booking.serviceOptionName,
            ),
          if (address.isNotEmpty)
            _DetailRow(icon: Icons.location_on_outlined, text: address),
          if (booking.timing.durationLabel.isNotEmpty)
            _DetailRow(
              icon: Icons.schedule_rounded,
              text:
                  AppLocalizations.of(context)
                      .uiDurationBooked(booking.timing.durationLabel) +
                  (booking.timing.extensionMinutes > 0
                      ? ' ${AppLocalizations.of(context).uiMinAdded(booking.timing.extensionMinutes)}'
                      : ''),
            ),
          // What the customer wrote about the job, with room to read it.
          if (details.description.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              AppLocalizations.of(context).homeTaskDetails,
              style: AppFonts.body(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              details.description,
              style: AppFonts.body(
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (photos.isNotEmpty) ...[
            Text(
              AppLocalizations.of(context).disputePhotos,
              style: AppFonts.body(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => ChatPhotoViewer.show(context, [
                    for (final BookingAttachment photo in photos)
                      ChatPhoto(url: photo.url),
                  ], index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 84,
                      child: ChatPhoto(url: photos[index].url).build(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColor.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppFonts.body(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final BookingPayment payment = booking.payment;
    String money(double value) => payment.currency.formatExact(value);
    return SoftCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(title: AppLocalizations.of(context).taskPayment),
          const SizedBox(height: 12),
          if (booking.hourlyRate > 0)
            _PriceRow(
              label: AppLocalizations.of(context).taskRate,
              value: '${booking.rateLabel}/hr',
            ),
          if (payment.lineServiceAmount > 0)
            _PriceRow(
              label: AppLocalizations.of(context).homeService,
              value: money(payment.lineServiceAmount),
            ),
          if (payment.linePlatformFeeAmount > 0)
            _PriceRow(
              label: AppLocalizations.of(context).taskPlatformFee,
              value: money(payment.linePlatformFeeAmount),
            ),
          if (payment.lineSurchargeAmount > 0)
            _PriceRow(
              label: AppLocalizations.of(context).taskServiceCharge,
              value: money(payment.lineSurchargeAmount),
            ),
          if (payment.lineTaxAmount > 0)
            _PriceRow(
              label: payment.lineTaxInclusive
                  ? AppLocalizations.of(context).uiTaxIncluded
                  : AppLocalizations.of(context).uiTax,
              value: money(payment.lineTaxAmount),
            ),
          if (payment.tipAmount > 0)
            _PriceRow(
              label: AppLocalizations.of(context).homeTip,
              value: money(payment.tipAmount),
            ),
          if (payment.referralDiscountAmount > 0)
            _PriceRow(
              label: AppLocalizations.of(context).taskDiscount,
              value: '−${money(payment.referralDiscountAmount)}',
            ),
          Divider(height: 18, color: kCardBorder),
          _PriceRow(
            label: payment.hasTotal
                ? AppLocalizations.of(context).uiTotalCharged
                : AppLocalizations.of(context).uiEstimatedTotal,
            value: payment.totalLabel,
            bold: true,
          ),
          const SizedBox(height: 4),
          Text(
            switch (payment.source) {
              'cash' => AppLocalizations.of(context).uiPaidInCashToTasker,
              'wallet' => AppLocalizations.of(context).uiPaidFromWalletNote,
              'stripe' => AppLocalizations.of(context).uiChargedToCardNote,
              _ => AppLocalizations.of(context).uiChoosePayOnAccept,
            },
            style: AppFonts.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppFonts.body(
      fontSize: bold ? 15 : 13.5,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      color: bold ? AppColor.textPrimary : AppColor.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// How far a finished job ran over, and what approving it charges.
///
/// Approving is the customer agreeing to a charge, so its size belongs on
/// screen. [review] is the server's own pricing of the time actually worked —
/// approving takes exactly its remaining amount — so it is stated plainly.
/// Without it the timer gives an approximation instead, introduced as one.
class _OvertimeSummary extends StatelessWidget {
  const _OvertimeSummary({
    required this.booking,
    required this.timer,
    this.review,
  });

  final Booking booking;
  final TaskTimer? timer;
  final DurationReview? review;

  /// Worked minutes beyond what was authorised, from the timer the server
  /// bills on. Zero when the timer has not landed, which hides the figure
  /// rather than showing a made-up one.
  int get _overMinutes {
    final TaskTimer? clock = timer;
    if (clock == null) return 0;
    final int authorised = booking.timing.authorizedDurationMinutes;
    if (authorised <= 0) return 0;
    final int worked = (clock.elapsedSeconds / 60).ceil();
    return worked > authorised ? worked - authorised : 0;
  }

  /// "25 minutes" / "1 hour" — this is read as a sentence, where the "25m" the
  /// timer chip uses would not be.
  String _overLabel(AppLocalizations text) {
    final int minutes = _overMinutes;
    if (minutes % 60 != 0) return text.uiMinutesWord(minutes);
    return text.uiHoursWord(minutes ~/ 60);
  }

  String _message(AppLocalizations text) {
    final DurationReview? priced = review;
    if (priced != null && priced.additionalMinutes > 0) {
      return text.uiOverAuthorisedApproving(
        priced.additionalMinutesLabel,
        minutesLabel(priced.authorizedMinutes),
        priced.remainingLabel,
      );
    }
    if (_overMinutes <= 0) return '';
    // No server figure yet: say roughly, and say that it is roughly.
    final String cost = booking.hourlyRate > 0
        ? booking.currency.formatExact(
            (booking.hourlyRate * _overMinutes / 60 * 100).round() / 100,
          )
        : '';
    return cost.isEmpty
        ? text.uiOverAuthorised(_overLabel(text))
        : text.uiOverAuthorisedAbout(_overLabel(text), cost);
  }

  @override
  Widget build(BuildContext context) {
    final String message = _message(AppLocalizations.of(context));
    if (message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: softTint(AppColor.danger, radius: 12, alpha: 0.08),
        child: Text(
          message,
          style: AppFonts.body(
            fontSize: 12.5,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: AppColor.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// The tasker is asking for more time on a job that is running.
///
/// Approving is a spending decision — the extra minutes are billed at the end
/// — so the rough cost is on screen next to the answer, not buried.
class _ExtensionRequestCard extends StatelessWidget {
  const _ExtensionRequestCard({
    required this.request,
    required this.booking,
    required this.taskerName,
    required this.model,
  });

  final ExtensionRequest request;
  final Booking booking;
  final String taskerName;
  final TaskDetailsViewModel model;

  /// The rate over the minutes asked for. The real bill is the backend's, on
  /// the time actually worked, so this is introduced as roughly.
  String get _cost {
    if (booking.hourlyRate <= 0 || request.minutes <= 0) return '';
    return booking.currency.formatExact(
      (booking.hourlyRate * request.minutes / 60 * 100).round() / 100,
    );
  }

  @override
  Widget build(BuildContext context) => StageCard(
    icon: Icons.more_time_rounded,
    color: AppColor.pending,
    title: AppLocalizations.of(context)
        .uiNeedsMoreTime(taskerName, request.minutesLabel),
    message: [
      if (request.note.isNotEmpty) '“${request.note}”',
      if (_cost.isEmpty)
        AppLocalizations.of(context).uiApprovingAddsTime
      else
        AppLocalizations.of(context).uiApprovingAboutCost(_cost),
    ].join('\n\n'),
    children: [
      Row(
        children: [
          Expanded(
            child: OutlineAction(
              label: AppLocalizations.of(context).callDecline,
              icon: Icons.close_rounded,
              color: AppColor.textSecondary,
              loading: model.isBusy(TaskAction.declineExtension),
              onTap: () => model.respondToExtensionRequest(approve: false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PrimaryButton(
              label: AppLocalizations.of(context).actionApprove,
              height: 46,
              shadow: false,
              loading: model.isBusy(TaskAction.approveExtension),
              onPressed: () => model.respondToExtensionRequest(approve: true),
            ),
          ),
        ],
      ),
    ],
  );
}
