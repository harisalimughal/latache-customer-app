import 'dart:async';
import 'dart:developer';
import 'dart:math' show max;

import 'package:flutter/widgets.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:latache/Calls/call_trace.dart';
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
class CallKitService with WidgetsBindingObserver {
  CallKitService(
    this._realtime,
    this._watcher, {
    ConversationsService? conversations,
    Future<List<CallKitParams>> Function()? activeCalls,
    Future<void> Function(String callId)? endCall,
    bool Function()? isForeground,
    this.foregroundTimeout = const Duration(seconds: 10),
  }) : _conversations = conversations ?? ConversationsService(FlutterDio()),
       _activeCalls = activeCalls ?? FlutterCallkitIncoming.activeCalls,
       _end = endCall ?? end,
       _isForeground = isForeground ?? _appInForeground;

  /// The app's instance, set once at launch.
  static CallKitService? shared;

  final RealtimeService _realtime;
  final IncomingCallWatcher _watcher;
  final ConversationsService _conversations;
  final Future<List<CallKitParams>> Function() _activeCalls;
  final Future<void> Function(String callId) _end;
  final bool Function() _isForeground;

  /// How long an accepted call waits for this app to be on screen.
  final Duration foregroundTimeout;

  /// Waiting for the app to come to the front.
  final List<Completer<void>> _foregroundWaiters = [];

  /// Set by the first [resumeAcceptedCall] — once someone is signed in —
  /// so the app coming back to the front looks for accepted calls too.
  bool _resumeOnForeground = false;

  /// Calls this app took off the system call UI itself. The plugin reports
  /// ending one that was still ringing as a Decline; that one is not the
  /// person refusing the call, and must not reject it on the server.
  static final Set<String> _endedByApp = <String>{};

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
    _endedByApp.add(callId);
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
    WidgetsBinding.instance.addObserver(this);
    _claimAccepted();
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

  /// A call already accepted on the ringing screen is claimed straight away,
  /// at launch. The socket connects as soon as the splash signs in — before
  /// the dashboard looks for this call — and its replayed `call:incoming`
  /// would otherwise open a second, still-ringing screen and take the call
  /// off the system UI, losing the Accept.
  Future<void> _claimAccepted() async {
    try {
      for (final CallKitParams params in await _activeCalls()) {
        if (params.isAccepted)
          IncomingCallWatcher.claim(_callIdOfParams(params));
      }
    } catch (e) {
      log('activeCalls check failed: $e', name: 'CallKit');
    }
  }

  /// The splash has handed over to the real app; queued joins may proceed.
  void markReady() {
    if (!_ready.isCompleted) _ready.complete();
  }

  static bool _appInForeground() {
    final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    for (final Completer<void> waiter in _foregroundWaiters) {
      if (!waiter.isCompleted) waiter.complete();
    }
    _foregroundWaiters.clear();
    // An Accept tapped while this app was in the background may have gone to
    // the plugin's background engine rather than here.
    if (_resumeOnForeground) resumeAcceptedCall();
  }

  /// True once this app is on screen, false if it is not within
  /// [foregroundTimeout].
  Future<bool> _untilForeground() async {
    if (_isForeground()) return true;
    final Completer<void> waiter = Completer<void>();
    _foregroundWaiters.add(waiter);
    try {
      await waiter.future.timeout(foregroundTimeout);
      return true;
    } on TimeoutException {
      _foregroundWaiters.remove(waiter);
      return _isForeground();
    }
  }

  @visibleForTesting
  void handleKitEvent(CallEvent? event) => _onKitEvent(event);

  void _onKitEvent(CallEvent? event) {
    if (event == null) return;
    callTrace('call-kit ${event.runtimeType}');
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
    _resumeOnForeground = true;
    try {
      final List<CallKitParams> calls = await _activeCalls();
      callTrace(
        'call-kit calls: '
        '${calls.map((c) => '${_callIdOfParams(c)} accepted=${c.isAccepted}').join(', ')}',
      );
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
    callTrace('joining $callId from the ringing screen');

    // Keeps a `call:incoming` redelivered on connect from opening a second,
    // still-ringing screen for this same call.
    IncomingCallWatcher.claim(callId);
    try {
      await _ready.future;
      // Android can keep an earlier copy of the app alive, hidden, beside the
      // one the Accept brings up, and both hear the Accept. The hidden one
      // must leave the call alone: joining it there opens a screen nobody
      // sees, and ending the system call wipes the accepted call before the
      // visible copy can find it — which opened the app on nothing.
      if (!await _untilForeground()) {
        callTrace('join $callId: not on screen, left to the copy that is');
        log(
          'not on screen — leaving call $callId to the app that is',
          name: 'CallKit',
        );
        _handled.remove(callId);
        return;
      }
      // Call actions only go over the socket.
      if (!await _realtime.waitForConnection()) {
        callTrace('join $callId: no connection');
        log('no connection — cannot join call $callId', name: 'CallKit');
        await _end(callId);
        return;
      }
      final Call call = await _conversations.call(bookingId, callId);
      callTrace('join $callId: server says ${call.status.name}');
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
      callTrace('join $callId failed: $e');
      log('joining call $callId failed: $e', name: 'CallKit');
      await _end(callId);
    } finally {
      IncomingCallWatcher.release(callId);
    }
  }

  Future<void> _decline(CallKitParams params) async {
    final String callId = _callIdOfParams(params);
    // This app took the ringing down itself — answered in-app, or the call
    // is over — so the person did not refuse anything.
    if (_endedByApp.contains(callId)) return;
    if (!_handled.add(callId)) return;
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
    WidgetsBinding.instance.removeObserver(this);
    _kitEvents?.cancel();
    _kitEvents = null;
    _callStates?.cancel();
    _callStates = null;
  }
}
