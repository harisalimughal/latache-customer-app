import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';

/// Puts a ringing call in front of the customer from wherever they are in the
/// app — while the app is on screen.
///
/// In the background or closed, the ringing is the incoming-call push's
/// full-screen notification instead, and its Accept opens the call through the
/// notification router. So this stays out of the way of both:
///
/// * a `call:incoming` that arrives while the app is in the background is left
///   to the notification, rather than pushing a screen nobody sees that is
///   still ringing when they come back;
/// * a call **claimed** by the notification router — being opened from its
///   notification — is not opened a second time when the socket replays
///   `call:incoming` as it connects after a cold start.
class IncomingCallWatcher {
  IncomingCallWatcher({
    required this._realtime,
    required this._navigatorKey,
    bool Function()? isForeground,
  }) : _isForeground = isForeground ?? _appInForeground;

  final RealtimeService _realtime;
  final GlobalKey<NavigatorState> _navigatorKey;
  final bool Function() _isForeground;
  StreamSubscription<RealtimeEvent>? _subscription;

  /// Calls are one to one; a second ring while one is on screen is left to
  /// time out on the server.
  bool _onScreen = false;

  /// Calls being opened from their notification. Static because the
  /// notification router claims them, and it has no handle on this watcher.
  static final Set<String> _claimed = <String>{};

  /// The call [callId] is being opened elsewhere; its `call:incoming` is not
  /// this watcher's to show.
  static void claim(String callId) {
    if (callId.isNotEmpty) _claimed.add(callId);
  }

  static void release(String callId) => _claimed.remove(callId);

  static bool _appInForeground() {
    final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  void start() {
    _subscription ??= _realtime.callEvents
        .where((event) => event.name == RealtimeServerEvent.callIncoming)
        .listen(_ring);
  }

  void _ring(RealtimeEvent event) {
    final Call call = Call.fromJson(event.data);
    final NavigatorState? navigator = _navigatorKey.currentState;
    if (_onScreen || navigator == null || call.id.isEmpty) return;
    if (call.status != CallStatus.ringing || _claimed.contains(call.id)) return;
    if (!_isForeground()) return;
    if (call.ringTimeLeftAt(DateTime.now()) == Duration.zero &&
        call.expiresAt != null) {
      return;
    }
    // The ringing notification drawn for the same call, if the push got here
    // first, is answered by this screen now.
    CallNotifications.dismissRinging();
    _onScreen = true;
    navigator
        .push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => CallScreen(
              args: CallArgs.incoming(
                call,
                myUserId: _realtime.session?.userId ?? '',
              ),
              realtime: _realtime,
            ),
          ),
        )
        .whenComplete(() => _onScreen = false);
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }
}
