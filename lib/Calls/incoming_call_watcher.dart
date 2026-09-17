import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';

/// Puts a ringing call in front of the customer from wherever they are in the
/// app.
///
/// Started once, at launch. It rings only while the app is open and signed in:
/// the socket is the only delivery, and push notifications are not wired yet.
class IncomingCallWatcher {
  IncomingCallWatcher({
    required this._realtime,
    required this._navigatorKey,
  });

  final RealtimeService _realtime;
  final GlobalKey<NavigatorState> _navigatorKey;
  StreamSubscription<RealtimeEvent>? _subscription;

  /// Calls are one to one; a second ring while one is on screen is left to
  /// time out on the server.
  bool _onScreen = false;

  void start() {
    _subscription ??= _realtime.callEvents
        .where((event) => event.name == RealtimeServerEvent.callIncoming)
        .listen(_ring);
  }

  void _ring(RealtimeEvent event) {
    final Call call = Call.fromJson(event.data);
    final NavigatorState? navigator = _navigatorKey.currentState;
    if (_onScreen || navigator == null || call.id.isEmpty) return;
    if (call.status != CallStatus.ringing) return;
    if (call.ringTimeLeftAt(DateTime.now()) == Duration.zero &&
        call.expiresAt != null) {
      return;
    }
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
