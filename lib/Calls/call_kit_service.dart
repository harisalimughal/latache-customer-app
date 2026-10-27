import 'dart:async';
import 'dart:developer';
import 'dart:math' show max;

import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/conversations_service.dart';

/// Only called from the call-kit background engine, which the plugin starts
/// when a Decline/Accept is tapped while no app UI is listening — i.e. the
/// app was killed when the call rang. It runs in its own isolate with
/// nothing set up, so it only declines over REST. Accept needs nothing here:
/// the plugin launches the app, and [CallKitService.resumeAcceptedCall] picks
/// the call up from there.
@pragma('vm:entry-point')
Future<void> callKitBackgroundHandler(CallEvent event) async {
  log('BACKGROUND call-kit event: $event', name: 'CallKit');
  if (event is! CallEventActionCallDecline) return;
  await CallKitService.declineOverRest(
    ConversationsService(FlutterDio()),
    event.callKitParams,
  );
}

/// The system incoming-call UI (full-screen ringing with Accept/Decline) for
/// calls that arrive while the app is in the background or killed — the same
/// one the tasker app rings with. While the app is open,
/// [IncomingCallWatcher] shows the in-app call screen instead.
class CallKitService {
  CallKitService(
    this._realtime,
    this._watcher, {
    ConversationsService? conversations,
    Future<List<CallKitParams>> Function()? activeCalls,
    Future<void> Function(String callId)? endCall,
  }) : _conversations = conversations ?? ConversationsService(FlutterDio()),
       _activeCalls = activeCalls ?? FlutterCallkitIncoming.activeCalls,
       _end = endCall ?? end;

  /// The app's instance, set once at launch.
  static CallKitService? shared;

  final RealtimeService _realtime;
  final IncomingCallWatcher _watcher;
  final ConversationsService _conversations;
  final Future<List<CallKitParams>> Function() _activeCalls;
  final Future<void> Function(String callId) _end;

  StreamSubscription<CallEvent?>? _kitEvents;
  StreamSubscription<RealtimeEvent>? _callStates;

  /// Call ids already being joined or declined, so an event delivered twice
  /// (the live listener and the start-up check) acts only once.
  final Set<String> _handled = <String>{};

  /// Set once the app has routed past the splash screen. Joining before then
  /// would put the call screen under the splash's route replacement.
  final Completer<void> _ready = Completer<void>();

  // Shown from the FCM background isolate, so everything here is static.

  /// The call id travels as `callId`, and as `entityId` on older pushes.
  static String callIdOf(Map<String, dynamic> data) =>
      '${data['callId'] ?? data['entityId'] ?? ''}';

  static String _callIdOfParams(CallKitParams params) {
    final String fromExtra = '${params.extra?['callId'] ?? ''}';
    return fromExtra.isNotEmpty ? fromExtra : params.id;
  }

  static String _bookingIdOf(CallKitParams params) =>
      '${params.extra?['bookingId'] ?? ''}';

  /// Rings with the system call UI, from the incoming-call push. Nothing
  /// happens when the ring window (`expiresAt`) has already passed.
  static Future<void> showIncoming(Map<String, dynamic> data) async {
    final String callId = callIdOf(data);
    if (callId.isEmpty) return;
    final String type = '${data['type'] ?? ''}';
    final bool isVideo =
        '${data['callType'] ?? ''}' == 'video' || type.contains('video');
    final DateTime? expiresAt = DateTime.tryParse('${data['expiresAt'] ?? ''}');
    final int ringMs = expiresAt == null
        ? 45000
        : max(expiresAt.difference(DateTime.now()).inMilliseconds, 0);
    if (ringMs <= 1000) {
      log('call $callId already rang out — not showing it', name: 'CallKit');
      return;
    }

    // This runs in the push's own isolate, which starts with no language
    // loaded: read the saved one so the buttons match the app.
    final AppLocalizations text = await CallNotifications.backgroundText();

    final String callerName = '${data['callerName'] ?? ''}';
    final String caller = callerName.isEmpty ? text.homeTasker : callerName;
    final String avatar = '${data['callerAvatar'] ?? ''}';
    log(
      'showing incoming ${isVideo ? 'video' : 'voice'} call $callId from '
      '$caller for ${ringMs}ms',
      name: 'CallKit',
    );
    await FlutterCallkitIncoming.showCallkitIncoming(
      CallKitParams(
        id: callId,
        nameCaller: caller,
        appName: 'Latache',
        avatar: avatar.isEmpty ? null : avatar,
        handle: isVideo ? text.uiVideoCall : text.uiVoiceCall,
        type: isVideo ? 1 : 0,
        duration: ringMs,
        extra: <String, dynamic>{
          'callId': callId,
          'bookingId': '${data['bookingId'] ?? ''}',
          'callType': isVideo ? 'video' : 'voice',
        },
        // The backend sends its own "missed call" push, which is shown as a
        // normal notification — a second one from here would duplicate it.
        missedCallNotification: const NotificationParams(
          showNotification: false,
        ),
        android: AndroidParams(
          isCustomNotification: true,
          isShowLogo: false,
          ringtonePath: 'system_ringtone_default',
          backgroundColor: '#14100E',
          actionColor: '#4CAF50',
          textColor: '#FFFFFF',
          incomingCallNotificationChannelName: text.uiIncomingCalls,
          missedCallNotificationChannelName: text.okMissedCall,
          isShowFullLockedScreen: true,
          isImportant: true,
          textAccept: text.callAccept,
          textDecline: text.callDecline,
        ),
      ),
    );
  }

  /// Stops the ringing UI (and any "ongoing call" notification) for a call.
  static Future<void> end(String callId) async {
    if (callId.isEmpty) return;
    try {
      await FlutterCallkitIncoming.endCall(callId);
    } catch (e) {
      // No plugin (tests) or nothing showing — either way nothing to end.
      log('endCall($callId) skipped: $e', name: 'CallKit');
    }
  }

  /// Main isolate: listen for Accept/Decline taps, and stop the ringing as
  /// soon as the socket says the call is over (the caller cancelled, it was
  /// answered elsewhere, or it expired).
  void start() {
    _kitEvents ??= FlutterCallkitIncoming.onEvent.listen(
      _onKitEvent,
      onError: (Object e) {
        log('call-kit event stream error: $e', name: 'CallKit');
      },
    );
    _callStates ??= _realtime.callEvents
        .where((RealtimeEvent e) => e.name == RealtimeServerEvent.callState)
        .listen((RealtimeEvent e) {
          final Call call = Call.fromJson(e.data);
          if (call.status.isOver) _end(call.id);
        });
  }

  /// The splash has handed over to the real app; queued joins may proceed.
  void markReady() {
    if (!_ready.isCompleted) _ready.complete();
  }

  void _onKitEvent(CallEvent? event) {
    if (event == null) return;
    log('call-kit event: $event', name: 'CallKit');
    switch (event) {
      case CallEventActionCallAccept(:final CallKitParams callKitParams):
        join(callKitParams);
      case CallEventActionCallDecline(:final CallKitParams callKitParams):
        _decline(callKitParams);
      default:
        break;
    }
  }

  /// A call accepted from the ringing UI while the app was killed launches
  /// the app, but that Accept event went to the background engine before
  /// anything here was listening. The plugin remembers it, though, so this
  /// asks on every launch.
  Future<void> resumeAcceptedCall() async {
    try {
      final List<CallKitParams> calls = await _activeCalls();
      for (final CallKitParams params in calls) {
        if (params.isAccepted) await join(params);
      }
    } catch (e) {
      log('activeCalls check failed: $e', name: 'CallKit');
    }
  }

  /// Opens the call accepted from the ringing UI, answering it.
  Future<void> join(CallKitParams params) async {
    final String callId = _callIdOfParams(params);
    final String bookingId = _bookingIdOf(params);
    if (callId.isEmpty || !_handled.add(callId)) return;

    // Keeps a `call:incoming` redelivered on connect from opening a second,
    // still-ringing screen for this same call.
    IncomingCallWatcher.claim(callId);
    try {
      await _ready.future;
      // Call actions only go over the socket.
      if (!await _realtime.waitForConnection()) {
        log('no connection — cannot join call $callId', name: 'CallKit');
        await _end(callId);
        return;
      }
      final Call call = await _conversations.call(bookingId, callId);
      if (call.status.isOver) {
        log(
          'call $callId is already ${call.status.name} — nothing to join',
          name: 'CallKit',
        );
        await _end(callId);
        return;
      }
      log('joining call $callId accepted from the ringing UI', name: 'CallKit');
      _watcher.open(call, autoAccept: true);
    } catch (e) {
      log('joining call $callId failed: $e', name: 'CallKit');
      await _end(callId);
    } finally {
      IncomingCallWatcher.release(callId);
    }
  }

  Future<void> _decline(CallKitParams params) async {
    if (!_handled.add(_callIdOfParams(params))) return;
    await declineOverRest(_conversations, params);
  }

  /// `POST .../calls/:callId/reject` — needs no socket, so it works the same
  /// from a killed app. The caller hears it through `call:state`.
  static Future<void> declineOverRest(
    ConversationsService conversations,
    CallKitParams params,
  ) async {
    final String callId = _callIdOfParams(params);
    final String bookingId = _bookingIdOf(params);
    if (callId.isEmpty || bookingId.isEmpty) return;
    await declineCallInBackground(
      bookingId,
      callId,
      conversations: conversations,
    );
  }

  void stop() {
    _kitEvents?.cancel();
    _kitEvents = null;
    _callStates?.cancel();
    _callStates = null;
  }
}
