import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/tasker_chat_sheet.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'dart:async';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:provider/provider.dart';

/// Position of the Tasks tab in the dashboard's nav bar.
const int _tasksTabIndex = 1;

/// The end of the booking flow — which is no longer a receipt.
///
/// `POST /api/bookings` reserves the tasker's slot and takes no money; the
/// tasker then accepts it with their own `POST /api/bookings/:id/confirm`. So
/// this screen has three faces:
///
/// * **Pending** — the request is with the tasker. The customer can message
///   them and can withdraw the request. There is nothing to track yet.
/// * **Payment due** — the tasker accepted. The customer chooses card, wallet
///   or cash on the task's screen; that confirms the booking.
/// * **Confirmed** — accepted and paid (or cash chosen). Tracking opens up.
///
/// It re-reads `GET /api/bookings/:id` on open and on pull-to-refresh, which
/// is how the change from one face to the other arrives; there is no push
/// channel for it in this app yet.
class BookingConfirmedScreen extends StatefulWidget {
  const BookingConfirmedScreen({
    super.key,
    required this.confirmation,
    this.bookingApi,
  });

  final BookingConfirmation confirmation;

  /// Injected by tests so the status poll and the withdrawal can be answered
  /// without a network. Null in the app, where the screen builds its own on
  /// [FlutterDio].
  ///
  /// The booking flow's view model is deliberately *not* passed in: the whole
  /// booking stack is popped before this screen is pushed, so that view model
  /// is disposed by the time this one is on screen.
  final BookingApiService? bookingApi;

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen> {
  late final BookingApiService _api =
      widget.bookingApi ?? BookingApiService(FlutterDio());

  late BookingConfirmation _booking = widget.confirmation;
  bool _busy = false;

  /// The tasker accepting, declining or moving the request arrives as a
  /// `booking:updated` push, so the screen changes face without being pulled
  /// down.
  final RealtimeService _realtime = RealtimeService.shared;
  StreamSubscription<void>? _live;

  @override
  void dispose() {
    _live?.cancel();
    if (_booking.bookingId.isNotEmpty) {
      _realtime.unsubscribeFromBooking(_booking.bookingId);
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (_booking.bookingId.isNotEmpty) {
      _realtime.subscribeToBooking(_booking.bookingId);
      _live = _realtime
          .bookingEvents(_booking.bookingId)
          .where((event) => event.name == 'booking:updated')
          .listen((_) => _refresh());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Every booking made in the app ends on this screen, so this is where
      // the Tasks tab hears that there is a new one.
      _refreshTasks();
      // The tasker may have accepted between the request landing and this
      // screen being looked at, so the first thing it does is ask.
      _refresh();
    });
  }

  /// Tells the Tasks tab — the reminder card, the Booked Tasks list and the
  /// stat tiles — that its bookings have changed.
  ///
  /// The shell loads that tab once and keeps it alive, so it does not notice
  /// a booking made elsewhere on its own. "View in Tasks" used to open it on
  /// the list from before this booking existed, and the new request only
  /// appeared after the app was restarted.
  void _refreshTasks() {
    context.read<TaskerViewModel>().refresh();
    context.read<HomeViewModel>().refreshOverview();
    // The request opened a thread — with the summary in it — which the
    // Messages tab would otherwise not list until it was pulled down.
    context.read<ChatViewModel>().refresh();
  }

  /// Silent on failure: this screen is already showing the last thing it knew
  /// to be true, and a red toast over a request that is fine reads as a
  /// problem with the request.
  Future<void> _refresh() async {
    if (_booking.bookingId.isEmpty) return;
    try {
      final BookingStatus status = await _api.status(_booking.bookingId);
      if (!mounted || status == _booking.status) return;
      setState(() => _booking = _booking.copyWith(status: status));
      // Accepted since the Tasks tab last looked: its card changes from
      // "waiting" to the booking, and tracking opens up.
      _refreshTasks();
      final AppLocalizations text = AppLocalizations.of(context);
      if (_booking.isAwaitingPayment) {
        _toast(text.uiAcceptedPayToConfirm(_firstName), AppColor.toastSuccess);
      } else if (_booking.isConfirmed) {
        _toast(text.uiAcceptedYourRequest(_firstName), AppColor.toastSuccess);
      }
    } catch (_) {
      // Left as it was.
    }
  }

  String get _firstName => _booking.draft.tasker.name.split(' ').first;

  /// The task, live: where the tasker is, and what to do next.
  void _openTask() => pushScreen(
    context,
    withNavBar: true,
    screen: TaskDetailsScreen(bookingId: _booking.bookingId),
  );

  /// Hands off to the Tasks tab, where the booking sits among the rest.
  void _trackTask() {
    Navigator.of(context).maybePop();
    context.read<HomeViewModel>().goToTab(_tasksTabIndex);
  }

  /// The booking exists from the moment the request is sent — pending counts —
  /// so the chat has a thread to open well before anything is confirmed. This
  /// is the point of sending the request before paying: the two of them can
  /// settle the details first.
  void _messageTasker() =>
      TaskerChatSheet.show(context, tasker: _booking.draft.tasker);

  /// `POST /api/bookings/:id/cancel`. Asks first — the slot is really held, and
  /// withdrawing gives it back.
  Future<void> _withdraw() async {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              AppLocalizations.of(context).uiWithdrawRequestQ,
              style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
            ),
            content: Text(
              text.uiWillNoLongerSeeIt(_firstName),
              style: GoogleFonts.manrope(
                fontSize: 13.5,
                color: AppColor.textSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppLocalizations.of(context).uiKeepIt,
                  style: GoogleFonts.manrope(color: AppColor.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  AppLocalizations.of(context).uiWithdraw,
                  style: GoogleFonts.manrope(
                    color: AppColor.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await _api.cancel(_booking.bookingId, reason: 'Changed my mind.');
      if (!mounted) return;
      setState(() => _booking = _booking.copyWith(
            status: BookingStatus.cancelled,
          ));
      // Gone from Booked Tasks, and off the reminder card.
      _refreshTasks();
      _toast(text.uiRequestWithdrawnToast, AppColor.textPrimary);
    } catch (e) {
      if (!mounted) return;
      final ApiError error = ApiError.from(e);
      _toast(
        error.displayMessage.isEmpty
            ? text.uiCouldNotWithdrawRequest
            : error.displayMessage,
        AppColor.danger,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String message, Color colour) => ToastMessages.showToast(
    context: context,
    bgColor: colour,
    icon: const Icon(Icons.info_outline, color: Colors.white),
    text: message,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool pending = _booking.isPending;
    final bool cancelled = _booking.isCancelled;
    final bool awaitingPayment = _booking.isAwaitingPayment;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          // No count passed: the bell reads the live unread total itself.
          BrandTopBar(
            title: cancelled
                ? text.uiRequestWithdrawn
                : pending
                ? text.uiRequestSent
                : awaitingPayment
                ? text.uiPaymentDue
                : text.uiBookingConfirmedTitle,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                children: [
                  MaxWidthBox(
                    child: Column(
                      children: [
                        _StatusMark(status: _booking.status),
                        const SizedBox(height: 22),
                        Text(
                          cancelled
                              ? text.uiRequestWithdrawn
                              : pending
                              ? text.uiRequestSentBang
                              : awaitingPayment
                              ? text.uiAcceptedPaymentDue
                              : text.uiBookingConfirmedBang,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: cancelled
                                ? AppColor.textSecondary
                                : AppColor.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cancelled
                              ? text.uiSlotBackToCalendar(_firstName)
                              : pending
                              ? text.uiHasYourRequest(_firstName)
                              : awaitingPayment
                              ? text.uiAcceptedChoosePay(_firstName)
                              : text.uiAcceptedTaskBooked(_firstName),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textSecondary,
                          ),
                        ),
                        if (_booking.detailsSentToChat && !cancelled) ...[
                          const SizedBox(height: 16),
                          _SentToChatNote(
                            name: _firstName,
                            onTap: _messageTasker,
                          ),
                        ],
                        const SizedBox(height: 24),
                        _ReceiptCard(confirmation: _booking),
                        const SizedBox(height: 24),
                        // Messaging leads while the request is pending: talking
                        // to the tasker is the only thing that moves it along.
                        // Tracking leads once it is booked, because then there
                        // is something to follow.
                        if (pending) ...[
                          _ConfirmButton(
                            label: text.uiMessageName(_firstName),
                            filled: true,
                            onTap: _messageTasker,
                          ),
                          const SizedBox(height: 12),
                          _ConfirmButton(
                            label: AppLocalizations.of(context).homeViewInTasks,
                            filled: false,
                            onTap: _trackTask,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _busy ? null : _withdraw,
                            child: Text(
                              AppLocalizations.of(context).uiWithdrawRequest,
                              style: GoogleFonts.manrope(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.danger,
                              ),
                            ),
                          ),
                        ] else if (awaitingPayment) ...[
                          // Paying lives on the task's own screen, which also
                          // runs the bank's approval step and shows the
                          // booking turn confirmed.
                          _ConfirmButton(
                            label: AppLocalizations.of(context).homeChoosePayment,
                            filled: true,
                            onTap: _openTask,
                          ),
                          const SizedBox(height: 12),
                          _ConfirmButton(
                            label: text.uiMessageName(_firstName),
                            filled: false,
                            onTap: _messageTasker,
                          ),
                        ] else if (cancelled) ...[
                          _ConfirmButton(
                            label: AppLocalizations.of(context).homeBackToTasks,
                            filled: true,
                            onTap: _trackTask,
                          ),
                        ] else ...[
                          _ConfirmButton(
                            label: AppLocalizations.of(context).homeTrackTask,
                            filled: true,
                            onTap: _openTask,
                          ),
                          const SizedBox(height: 12),
                          _ConfirmButton(
                            label: AppLocalizations.of(context).homeMessageTasker,
                            filled: false,
                            onTap: _messageTasker,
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
}

/// The mark at the top of the page, which is the fastest read of where the
/// request stands: an amber clock while the tasker has yet to answer, the
/// green tick once they have.
class _StatusMark extends StatelessWidget {
  const _StatusMark({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final bool pending = status == BookingStatus.pending;
    final bool cancelled = status == BookingStatus.cancelled;
    final bool awaitingPayment = status == BookingStatus.awaitingPayment;
    final Color colour = cancelled
        ? AppColor.textSecondary
        : pending || awaitingPayment
        ? AppColor.sand
        : const Color(0xFF3BB54A);

    return Center(
      child: Container(
        height: 118,
        width: 118,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colour.withValues(alpha: 0.22),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          cancelled
              ? Icons.cancel_outlined
              : pending
              ? Icons.schedule_rounded
              : awaitingPayment
              ? Icons.payments_outlined
              : Icons.check_circle_outline_rounded,
          size: 78,
          color: colour,
        ),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.confirmation});

  final BookingConfirmation confirmation;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(18),
    radius: 20,
    child: Column(
      children: [
        Text(
          AppLocalizations.of(context).uiTaskId,
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            confirmation.taskId,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppColor.primary,
            ),
          ),
        ),
        const Divider(height: 26, color: kCardBorder),
        Row(
          children: [
            TaskerAvatar.of(confirmation.draft.tasker, size: 50, circle: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        confirmation.draft.tasker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      if (confirmation.draft.tasker.isElite)
                        const EliteBadge(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    confirmation.draft.tasker.profession,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 26, color: kCardBorder),
        _ReceiptRow(
          icon: Icons.calendar_today_rounded,
          label: AppLocalizations.of(context).homeDateTime,
          value: confirmation.draft.formattedDateTime,
        ),
        _ReceiptRow(
          icon: Icons.place_outlined,
          label: AppLocalizations.of(context).homeLocation,
          value: confirmation.draft.address,
        ),
        _ReceiptRow(
          icon: Icons.person_outline_rounded,
          label: AppLocalizations.of(context).homeService,
          value: confirmation.draft.serviceName,
        ),
        _ReceiptRow(
          icon: Icons.attach_money_rounded,
          label: AppLocalizations.of(context).homeTotalCost,
          value: '\$${confirmation.totalPaid.toStringAsFixed(2)}',
          last: true,
        ),
      ],
    ),
  );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: AppColor.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 54,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: filled ? AppColor.primary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.primary, width: 1.3),
        boxShadow: filled ? AppShadows.primary : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          color: filled ? Colors.white : AppColor.primary,
        ),
      ),
    ),
  );
}

/// Says the request's details are already in the chat with the tasker — only
/// shown when they are — and opens it.
class _SentToChatNote extends StatelessWidget {
  const _SentToChatNote({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.mark_chat_read_outlined,
            size: 20,
            color: AppColor.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).uiBookingDetailsSentToChat(name),
              style: GoogleFonts.manrope(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: AppColor.primaryDark,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColor.primary,
          ),
        ],
      ),
    ),
  );
}
