import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/core/notifications/notification_router.dart';
import 'package:latache/core/notifications/notification_target.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:provider/provider.dart';

/// Shows a notification as a banner over whatever is on screen, while the app
/// is open.
///
/// The socket delivers `notification:created` to every signed-in device, so
/// this is what the customer sees in the foreground; the system's own push is
/// for when the app is not. Two things are left out: an incoming call, which
/// opens the call screen instead, and a message in the chat that is already
/// open, which is already on screen.
class InAppNotificationWatcher {
  InAppNotificationWatcher({
    required this.navigatorKey,
    required this.router,
    this._realtime,
    this.duration = const Duration(seconds: 5),
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final NotificationRouter router;
  final RealtimeService? _realtime;

  /// How long a banner stays before sliding away.
  final Duration duration;

  RealtimeService get _live => _realtime ?? RealtimeService.shared;

  StreamSubscription<RealtimeEvent>? _subscription;
  OverlayEntry? _entry;
  Timer? _timer;

  void start() {
    _subscription ??= _live.events
        .where((event) => event.name == RealtimeServerEvent.notificationCreated)
        .listen(_onNotification);
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _dismiss();
  }

  /// Whether [notification] should interrupt what the customer is doing.
  @visibleForTesting
  bool shouldShow(AppNotification notification, {String? openChatBooking}) {
    // A ringing call takes over the screen on its own.
    if (notification.type.startsWith('incoming_') &&
        notification.type.endsWith('_call')) {
      return false;
    }
    final NotificationTarget target = NotificationTarget.of(notification);
    if (target is ChatTarget && target.bookingId == openChatBooking) {
      return false;
    }
    return notification.title.isNotEmpty || notification.body.isNotEmpty;
  }

  void _onNotification(RealtimeEvent event) {
    final AppNotification notification = AppNotification.fromJson(event.data);
    final BuildContext? context = navigatorKey.currentContext;
    final OverlayState? overlay = navigatorKey.currentState?.overlay;
    if (context == null || overlay == null) return;

    final ChatViewModel? chat = context.read<ChatViewModel?>();
    final String? openChat = chat?.active?.bookingId;
    if (!shouldShow(notification, openChatBooking: openChat)) return;

    _dismiss();
    final OverlayEntry entry = OverlayEntry(
      builder: (_) => _NotificationBanner(
        notification: notification,
        onTap: () {
          _dismiss();
          router.open(notification);
        },
        onDismiss: _dismiss,
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    _timer = Timer(duration, _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

/// The banner itself: the notification's icon, title and first line, sliding
/// down from the top.
class _NotificationBanner extends StatefulWidget {
  const _NotificationBanner({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  State<_NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<_NotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + 8,
    left: 12,
    right: 12,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)),
      child: Material(
        color: Colors.transparent,
        child: MaxWidthBox(
          child: Dismissible(
            key: ValueKey(widget.notification.id),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onDismiss(),
            child: GestureDetector(
              onTap: widget.onTap,
              behavior: HitTestBehavior.opaque,
              child: SoftCard(
                padding: const EdgeInsets.all(13),
                radius: 18,
                shadows: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 26,
                    offset: Offset(0, 10),
                  ),
                ],
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: widget.notification.kind.color.withValues(
                          alpha: 0.13,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.notification.kind.icon,
                        size: 19,
                        color: widget.notification.kind.color,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.notification.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColor.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
