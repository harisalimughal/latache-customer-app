import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart' show ToastGravity;
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/booking_widgets.dart';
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
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => GlassAlertDialog(
            backgroundColor: AppColor.surface,
            title: Text(
              AppLocalizations.of(context).uiWithdrawRequestQ,
              style: AppFonts.body(fontWeight: FontWeight.w800),
            ),
            content: Text(
              text.uiWillNoLongerSeeIt(_firstName),
              style: AppFonts.body(
                fontSize: 13.5,
                color: AppColor.textSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppLocalizations.of(context).uiKeepIt,
                  style: AppFonts.body(color: AppColor.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  AppLocalizations.of(context).uiWithdraw,
                  style: AppFonts.body(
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
      setState(
        () => _booking = _booking.copyWith(status: BookingStatus.cancelled),
      );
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
    // In the middle of the screen: at the bottom it sat under the pinned
    // buttons and was easy to miss.
    gravity: ToastGravity.CENTER,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool pending = _booking.isPending;
    final bool cancelled = _booking.isCancelled;
    final bool awaitingPayment = _booking.isAwaitingPayment;

    final String headline = cancelled
        ? text.uiRequestWithdrawn
        : pending
        ? text.uiRequestSentBang
        : awaitingPayment
        ? text.uiAcceptedPaymentDue
        : text.uiBookingConfirmedBang;
    final String sentence = cancelled
        ? text.uiSlotBackToCalendar(_firstName)
        : pending
        ? text.uiHasYourRequest(_firstName)
        : awaitingPayment
        ? text.uiAcceptedChoosePay(_firstName)
        : text.uiAcceptedTaskBooked(_firstName);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          // The state is said once, in the banner — mark, headline and the one
          // sentence under it — so the page below is only the receipt, and
          // the buttons never have to be scrolled to.
          BookingHero(step: 4, title: headline),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
                    child: Column(
                      children: [
                        _StatusCard(status: _booking.status, message: sentence),
                        const SizedBox(height: 14),
                        if (_booking.detailsSentToChat && !cancelled) ...[
                          _SentToChatNote(
                            name: _firstName,
                            onTap: _messageTasker,
                          ),
                          const SizedBox(height: 14),
                        ],
                        _ReceiptCard(confirmation: _booking),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The actions are pinned under the receipt: messaging leads while the
          // request is pending (talking to the tasker is the only thing that
          // moves it along), tracking leads once it is booked.
          StickyActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (pending) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _ConfirmButton(
                          label: text.uiMessageName(_firstName),
                          filled: true,
                          onTap: _messageTasker,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ConfirmButton(
                          label: text.homeViewInTasks,
                          filled: false,
                          onTap: _trackTask,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _busy ? null : _withdraw,
                    child: Text(
                      text.uiWithdrawRequest,
                      style: AppFonts.body(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.danger,
                      ),
                    ),
                  ),
                ] else if (awaitingPayment) ...[
                  // Paying lives on the task's own screen, which also runs the
                  // bank's approval step and shows the booking turn confirmed.
                  Row(
                    children: [
                      Expanded(
                        child: _ConfirmButton(
                          label: text.homeChoosePayment,
                          filled: true,
                          onTap: _openTask,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ConfirmButton(
                          label: text.uiMessageName(_firstName),
                          filled: false,
                          onTap: _messageTasker,
                        ),
                      ),
                    ],
                  ),
                ] else if (cancelled) ...[
                  _ConfirmButton(
                    label: text.homeBackToTasks,
                    filled: true,
                    onTap: _trackTask,
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _ConfirmButton(
                          label: text.homeTrackTask,
                          filled: true,
                          onTap: _openTask,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ConfirmButton(
                          label: text.homeMessageTasker,
                          filled: false,
                          onTap: _messageTasker,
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
    );
  }
}

/// Where the request stands, in one slim card: a coloured disc that is the
/// fastest read — amber clock while the tasker has yet to answer, green tick
/// once they have, grey cross if it was withdrawn — and one plain sentence.
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, required this.message});

  final BookingStatus status;
  final String message;

  @override
  Widget build(BuildContext context) {
    final bool pending = status == BookingStatus.pending;
    final bool cancelled = status == BookingStatus.cancelled;
    final bool awaitingPayment = status == BookingStatus.awaitingPayment;
    final Color colour = cancelled
        ? AppColor.textSecondary
        : pending || awaitingPayment
        ? const Color(0xFFD08A2E)
        : const Color(0xFF2F9E5B);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colour.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colour,
              boxShadow: [
                BoxShadow(
                  color: colour.withValues(alpha: 0.30),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              cancelled
                  ? Icons.close_rounded
                  : pending
                  ? Icons.schedule_rounded
                  : awaitingPayment
                  ? Icons.payments_rounded
                  : Icons.check_rounded,
              size: 26,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              message,
              style: AppFonts.body(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.confirmation});

  final BookingConfirmation confirmation;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return GlassContainer(radius: 26,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: kCardBorder),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Column(
          children: [
            // The reference on a terracotta band at the head of the ticket.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
              decoration: BoxDecoration(
                gradient: AppColor.primaryGradient,
              ),
              child: Column(
                children: [
                  Text(
                    text.uiTaskId,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      confirmation.taskId,
                      maxLines: 1,
                      style: AppFonts.heading(
                        fontSize: 26,
                        height: 1.1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      TaskerAvatar.of(
                        confirmation.draft.tasker,
                        size: 52,
                        circle: true,
                      ),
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
                                  style: AppFonts.heading(
                                    fontSize: 20,
                                    height: 1.15,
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
                              style: AppFonts.body(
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
                  Divider(height: 20, color: kCardBorder),
                  _ReceiptRow(
                    icon: Icons.calendar_today_rounded,
                    label: text.homeDateTime,
                    value: confirmation.draft.formattedDateTime,
                  ),
                  _ReceiptRow(
                    icon: Icons.place_outlined,
                    label: text.homeLocation,
                    value: confirmation.draft.address,
                  ),
                  _ReceiptRow(
                    icon: Icons.person_outline_rounded,
                    label: text.homeService,
                    value: confirmation.draft.serviceName,
                  ),
                  _ReceiptRow(
                    icon: Icons.payments_outlined,
                    label: text.homeTotalCost,
                    // In the currency the tasker's page is priced in, not an
                    // assumed dollar.
                    value: confirmation.draft.tasker.currency.formatExact(
                      confirmation.totalPaid,
                    ),
                    last: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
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
    padding: EdgeInsets.only(bottom: last ? 0 : 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: softTint(AppColor.primary, radius: 17, alpha: 0.09),
          child: Icon(icon, size: 16, color: AppColor.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppFonts.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppFonts.body(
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
        gradient: filled ? AppColor.primaryGradient : null,
        color: filled ? null : AppColor.surface,
        borderRadius: BorderRadius.circular(27),
        border: filled
            ? null
            : Border.all(
                color: AppColor.primary.withValues(alpha: 0.4),
                width: 1.3,
              ),
        boxShadow: filled ? AppShadows.primary : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.body(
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
          Icon(
            Icons.mark_chat_read_outlined,
            size: 20,
            color: AppColor.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).uiBookingDetailsSentToChat(name),
              style: AppFonts.body(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: AppColor.primaryDark,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColor.primary,
          ),
        ],
      ),
    ),
  );
}
