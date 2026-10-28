import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart';
import 'package:latache/Calls/call_kit_service.dart';
import 'package:latache/Calls/call_trace.dart';
import 'package:latache/Calls/call_media.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/conversations_service.dart';

/// How a call screen was opened: to place a call, or to answer one ringing.
@immutable
class CallArgs {
  const CallArgs.outgoing({
    required this.bookingId,
    required this.party,
    required this.type,
    this.serviceName = '',
  }) : incoming = null,
       autoAccept = false;

  /// [autoAccept]: the customer already pressed Accept on the ringing
  /// notification, so the call is answered as soon as the microphone (and
  /// camera) are open, without showing Accept and Decline again.
  CallArgs.incoming(
    Call call, {
    required String myUserId,
    this.autoAccept = false,
  }) : bookingId = call.bookingId,
       party = call.otherPartyFor(myUserId),
       type = call.type,
       serviceName = call.serviceName,
       incoming = call;

  final String bookingId;
  final CallParty party;
  final CallType type;
  final String serviceName;
  final Call? incoming;
  final bool autoAccept;

  bool get isIncoming => incoming != null;
}

/// Runs one voice or video call.
///
/// The lifecycle is the server's, over the socket: `call:initiate`, then
/// `call:accept` / `call:reject` / `call:cancel` / `call:end`, each confirmed
/// by a `call:state` push to both sides. The media goes peer to peer; the
/// socket only relays the offer, answer and ICE candidates — and only once the
/// call is **accepted**, which the server enforces. So:
///
/// * the **caller** creates the offer when `call:state` says accepted;
/// * the **callee** accepts, then answers the offer when it arrives.
class CallViewModel extends ChangeNotifier {
  CallViewModel({
    required this.args,
    RealtimeService? realtime,
    CallMedia? media,
    ConversationsService? conversations,
    DateTime Function()? clock,
  }) : _realtime = realtime ?? RealtimeService.shared,
       _media = media ?? WebRtcCallMedia(),
       _conversations = conversations ?? ConversationsService(FlutterDio()),
       _now = clock ?? DateTime.now {
    _call = args.incoming;
  }

  final CallArgs args;
  final RealtimeService _realtime;
  final CallMedia _media;
  final ConversationsService _conversations;
  final DateTime Function() _now;

  CallMedia get media => _media;

  StreamSubscription<RealtimeEvent>? _events;
  Timer? _ringTimer;
  bool _disposed = false;
  bool _offered = false;

  /// The peer connection's build, shared by everyone who needs it. Accepting
  /// and the caller's offer both ask for it, and the offer can arrive while
  /// the build is still running; a flag set before (or after) the await let
  /// one of them use a connection that was not there yet, or build another.
  Future<void>? _peerCreation;

  /// The microphone (and camera) are open. Auto-accept opens them before
  /// answering, so accepting does not ask a second time.
  bool _mediaOpen = false;

  Call? _call;
  Call? get call => _call;

  CallStatus _status = CallStatus.ringing;
  CallStatus get status => _status;

  /// Why the call ended badly, in words for the screen.
  String _error = '';
  String get error => _error;

  /// Set once the call is accepted — the start of the duration shown.
  DateTime? _connectedAt;
  DateTime? get connectedAt => _connectedAt;

  bool _microphoneOn = true;
  bool get microphoneOn => _microphoneOn;

  late bool _cameraOn = args.type == CallType.video;
  bool get cameraOn => _cameraOn;

  late bool _speakerOn = args.type == CallType.video;
  bool get speakerOn => _speakerOn;

  bool _remoteMediaFlowing = false;
  bool get remoteMediaFlowing => _remoteMediaFlowing;

  bool _remoteCameraOn = true;
  bool get remoteCameraOn => _remoteCameraOn;

  bool _remoteMicrophoneOn = true;
  bool get remoteMicrophoneOn => _remoteMicrophoneOn;

  bool _busy = false;
  bool get busy => _busy;

  /// Set as soon as this side has asked the server to end/cancel/reject the
  /// call, so a second trigger for the same thing — e.g. `dispose()` running
  /// while `hangUp()`'s own request is still in flight — does not send it
  /// again for a status that has not caught up yet.
  bool _endRequested = false;

  bool get isVideo => args.type == CallType.video;
  bool get isIncoming => args.isIncoming;

  /// Ringing on this phone, waiting for the user to pick up or decline. Not
  /// when it is being answered automatically: the choice was already made.
  bool get awaitingAnswer =>
      isIncoming && _status == CallStatus.ringing && !args.autoAccept;

  /// Read from [appText] rather than a context: the label is rebuilt by the
  /// view model as the call moves, and there is no widget tree down here.
  String get statusLabel => switch (_status) {
    CallStatus.ringing =>
      !isIncoming
          ? appText.callRinging
          : args.autoAccept
          ? appText.callConnecting
          : (isVideo ? appText.callIncomingVideo : appText.callIncomingVoice),
    CallStatus.accepted =>
      _remoteMediaFlowing ? appText.callConnected : appText.callConnecting,
    CallStatus.rejected => appText.okCallDeclined,
    CallStatus.cancelled =>
      isIncoming ? appText.okMissedCall : appText.okCallCancelled,
    CallStatus.missed =>
      isIncoming ? appText.okMissedCall : appText.callNoAnswer,
    CallStatus.ended => appText.okCallEnded,
    CallStatus.failed => _error.isEmpty ? appText.errCallFailed : _error,
  };

  // ---------------------------------------------------------------------------

  Future<void> start() async {
    _events = _realtime.callEvents.listen(_onEvent);
    _media.onLocalCandidate = (candidate) {
      // The server refuses signalling once the call is over, and the
      // connection keeps gathering candidates for a moment after — those are
      // not sent. (Not "only when accepted here": the callee can be answering
      // the offer a moment before its own accept reply lands.)
      final String? id = _call?.id;
      if (id != null && !_status.isOver) {
        _realtime.sendIceCandidate(id, candidate);
      }
    };
    _media.onRemoteMedia = () {
      _remoteMediaFlowing = true;
      _notify();
    };
    _media.onConnectionLost = () {
      callTrace('peer connection failed (status ${_status.name})');
      if (_status.isLive)
        hangUp(
          reason: 'connection_lost',
          failure: appText.errConnectionDropped,
        );
    };

    callTrace(
      'call screen ${_call?.id} incoming=$isIncoming autoAccept=${args.autoAccept} '
      'socket=${_realtime.isConnected}',
    );
    if (isIncoming) {
      // Ring until the invitation lapses; the server marks it missed too.
      _startRingTimer(_call?.ringTimeLeftAt(_now()));
      _notify();
      if (args.autoAccept) await _autoAccept();
      return;
    }

    if (!_realtime.isConnected) {
      return _fail(appText.errCallsNeedConnection);
    }
    if (!await _openMedia()) return;
    final Map<String, dynamic>? reply = await _realtime.initiateCall(
      bookingId: args.bookingId,
      type: args.type.apiValue,
      clientRequestId: _clientRequestId(),
    );
    if (_disposed || _status.isOver) {
      // The user backed out while this was still in flight. The server does
      // not know that — it already created the call and rang the other side
      // — so without this it sits there as "ringing" until it naturally
      // expires, and the busy check on the next call this person places
      // ("already in another call") wrongly trips on it in the meantime.
      final String id = reply == null ? '' : asText(reply['id']);
      if (id.isNotEmpty) unawaited(_realtime.cancelCall(id));
      return;
    }
    if (reply == null) {
      return _fail(_refusal.isEmpty ? appText.errCallNotStarted : _refusal);
    }
    _apply(Call.fromJson(reply));
    _startRingTimer(_call?.ringTimeLeftAt(_now()));
  }

  Future<bool> _openMedia() async {
    if (_mediaOpen) return true;
    await _media.setSpeaker(_speakerOn);
    final bool opened = await _media.open(video: isVideo);
    callTrace('microphone${isVideo ? '/camera' : ''} open=$opened');
    if (opened) return _mediaOpen = true;
    // Refused: an incoming call is declined rather than left ringing on the
    // caller's phone with nobody able to answer it.
    final Call? current = _call;
    if (isIncoming && current != null && _status == CallStatus.ringing) {
      _endRequested = true;
      unawaited(_realtime.rejectCall(current.id));
    }
    _fail(isVideo ? appText.errAllowCameraMic : appText.errAllowMic);
    return false;
  }

  /// Accept was already pressed on the ringing notification: once the
  /// microphone (and camera) are open, answer — if the call is still ringing.
  /// The caller may have given up while the permission prompt was up.
  Future<void> _autoAccept() async {
    if (!await _openMedia()) return;
    callTrace('auto-accept: status ${_status.name} disposed=$_disposed');
    if (_disposed || _status != CallStatus.ringing) return;
    await accept();
  }

  /// Picks up a ringing call.
  Future<void> accept() async {
    final Call? current = _call;
    if (current == null ||
        !isIncoming ||
        _status != CallStatus.ringing ||
        _busy) {
      return;
    }
    _busy = true;
    _notify();
    try {
      if (!await _openMedia()) return;
      // An accept sent before the socket is up is dropped, not queued, and
      // would read back as "this call has ended". Opened from the ringing
      // notification after a cold start, it may still be connecting.
      final bool connected = await _realtime.waitForConnection();
      callTrace('accept: socket connected=$connected');
      if (!connected) {
        return _fail(appText.errCallsNeedConnection);
      }
      if (_disposed || _status != CallStatus.ringing) return;
      Map<String, dynamic>? reply = await _realtime.acceptCall(current.id);
      Call? accepted = reply == null ? null : Call.fromJson(reply);
      // A lost reply does not mean the accept was lost; the server knows.
      callTrace('accept: reply ${accepted?.status.name ?? 'none'}');
      accepted ??= await _fetch(current.id);
      if (accepted == null || accepted.status != CallStatus.accepted) {
        return _fail(_refusal.isEmpty ? appText.errCallEnded : _refusal);
      }
      await _preparePeer();
      _apply(accepted);
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> decline() async {
    final Call? current = _call;
    if (current == null || _endRequested) return;
    _endRequested = true;
    await _realtime.rejectCall(current.id);
    await _finish(CallStatus.rejected);
  }

  /// Ends the call from this side, whatever stage it is at.
  Future<void> hangUp({String? reason, String? failure}) async {
    final Call? current = _call;
    if (_status.isOver || _endRequested) return;
    if (current == null) return _finish(CallStatus.cancelled);
    if (_status == CallStatus.ringing) {
      if (isIncoming) return decline();
      _endRequested = true;
      await _realtime.cancelCall(current.id);
      return _finish(CallStatus.cancelled);
    }
    _endRequested = true;
    await _realtime.endCall(current.id);
    if (failure != null) {
      _error = failure;
      return _finish(CallStatus.failed);
    }
    await _finish(CallStatus.ended);
  }

  // ---------------------------------------------------------------------------
  // The server's side.

  String _lastServerError = '';

  /// Why the server refused the last action: its acknowledgement, or the
  /// `call:error` that came with it.
  String get _refusal => _realtime.lastActionError.isNotEmpty
      ? _realtime.lastActionError
      : _lastServerError;

  void _onEvent(RealtimeEvent event) {
    if (event.name == RealtimeServerEvent.callError) {
      // Named by call where the server knows which; an error about another
      // call is none of this screen's business.
      final String about = asText(event.data['callId']);
      if (about.isNotEmpty && _call != null && about != _call!.id) return;
      _lastServerError = asText(event.data['message']);
      log('call:error ${event.data}', name: 'CallViewModel');
      // While ringing, an error is the refusal of an accept or a place, read
      // through [_refusal] by whoever made the request. Once the call has
      // connected, it is about signalling.
      if (_status == CallStatus.accepted) _onSignallingError();
      return;
    }
    final String id = asText(event.data['callId']).isNotEmpty
        ? asText(event.data['callId'])
        : asText(event.data['id']);
    final Call? current = _call;
    if (current == null || id != current.id) return;

    switch (event.name) {
      case RealtimeServerEvent.callState:
        _onState(Call.fromJson(event.data));
      case RealtimeServerEvent.callOffer:
        _onOffer(_map(event.data['description']));
      case RealtimeServerEvent.callAnswer:
        _media.acceptAnswer(_map(event.data['description']));
      case RealtimeServerEvent.callIceCandidate:
        _media.addRemoteCandidate(_map(event.data['candidate']));
      case RealtimeServerEvent.callMediaState:
        if (event.data['microphoneEnabled'] is bool) {
          _remoteMicrophoneOn = event.data['microphoneEnabled'] as bool;
        }
        if (event.data['cameraEnabled'] is bool) {
          _remoteCameraOn = event.data['cameraEnabled'] as bool;
        }
        _notify();
    }
  }

  Future<void> _onState(Call update) async {
    if (update.status.isOver) {
      callTrace('server says ${update.status.name} (${update.endReason})');
      // The other side hung up, declined, or it rang out.
      return _finish(update.status);
    }
    final bool nowAccepted =
        update.status == CallStatus.accepted && _status == CallStatus.ringing;
    _apply(update);
    // The caller's cue: only now will the server relay an offer.
    if (nowAccepted && !isIncoming && !_offered) {
      _offered = true;
      try {
        await _preparePeer();
        final Map<String, dynamic> offer = await _media.createOffer();
        _realtime.sendOffer(update.id, offer);
      } catch (e) {
        log(e.toString(), name: 'offer | CallViewModel');
        await hangUp(failure: appText.errCallNotConnect);
      }
    }
  }

  Future<void> _onOffer(Map<String, dynamic> offer) async {
    final String? id = _call?.id;
    if (id == null || !isIncoming) return;
    try {
      await _preparePeer();
      final Map<String, dynamic> answer = await _media.answer(offer);
      _realtime.sendAnswer(id, answer);
    } catch (e) {
      log(e.toString(), name: 'answer | CallViewModel');
      await hangUp(failure: appText.errCallNotConnect);
    }
  }

  /// The server refused something this phone sent mid-call. Usually it is an
  /// ICE candidate still in flight as the call ended, refused with "WebRTC
  /// signaling is allowed only for an accepted call" — harmless, and no
  /// reason to show an error. So the call's real state is read: one that is
  /// over closes quietly as ended, one still going carries on, and only a
  /// state that cannot be read is a failure.
  Future<void> _onSignallingError() async {
    final Call? current = _call;
    if (current == null || _status.isOver) return;
    final Call? latest = await _fetch(current.id);
    if (_status.isOver) return;
    if (latest == null) {
      return _fail(
        _lastServerError.isEmpty ? appText.errCallFailed : _lastServerError,
      );
    }
    if (latest.status.isOver) return _finish(CallStatus.ended);
    log(
      'ignored call:error while the call is ${latest.status.name}',
      name: 'CallViewModel',
    );
  }

  /// Builds the peer connection once, however many ask for it at once.
  Future<void> _preparePeer() =>
      _peerCreation ??= _media.connect(_realtime.callPolicy.rtcConfiguration);

  void _apply(Call update) {
    // A late or redelivered "ringing" snapshot must not take a call that is
    // already connected back to ringing.
    if (_status == CallStatus.accepted && update.status == CallStatus.ringing) {
      return;
    }
    _call = update;
    if (update.status == CallStatus.accepted &&
        _status != CallStatus.accepted) {
      _ringTimer?.cancel();
      _connectedAt ??= update.answeredAt ?? _now();
    }
    _status = update.status;
    _notify();
  }

  Future<Call?> _fetch(String callId) async {
    try {
      return await _conversations.call(args.bookingId, callId);
    } catch (e) {
      log(e.toString(), name: '_fetch | CallViewModel');
      return null;
    }
  }

  void _startRingTimer(Duration? left) {
    _ringTimer?.cancel();
    final Duration timeout = left != null && left > Duration.zero
        ? left
        : Duration(seconds: _realtime.callPolicy.ringTimeoutSeconds);
    _ringTimer = Timer(timeout, () async {
      if (_status != CallStatus.ringing) return;
      if (!isIncoming && _call != null) await _realtime.cancelCall(_call!.id);
      await _finish(CallStatus.missed);
    });
  }

  // ---------------------------------------------------------------------------
  // Controls.

  void toggleMicrophone() {
    _microphoneOn = !_microphoneOn;
    _media.setMicrophone(_microphoneOn);
    final String? id = _call?.id;
    if (id != null && _status.isLive) {
      _realtime.sendMediaState(id, microphoneEnabled: _microphoneOn);
    }
    _notify();
  }

  void toggleCamera() {
    if (!isVideo) return;
    _cameraOn = !_cameraOn;
    _media.setCamera(_cameraOn);
    final String? id = _call?.id;
    if (id != null && _status.isLive) {
      _realtime.sendMediaState(id, cameraEnabled: _cameraOn);
    }
    _notify();
  }

  Future<void> toggleSpeaker() async {
    _speakerOn = !_speakerOn;
    await _media.setSpeaker(_speakerOn);
    _notify();
  }

  Future<void> switchCamera() => _media.switchCamera();

  // ---------------------------------------------------------------------------

  void _fail(String message) {
    _error = message;
    _finish(CallStatus.failed);
  }

  Future<void> _finish(CallStatus status) async {
    if (_status.isOver) return;
    callTrace(
      'call ${_call?.id} finished as ${status.name} '
      '${_error.isEmpty ? '' : '("$_error") '}<- ${callers()}',
    );
    // Clears the system call UI's "ongoing call" entry, if it started there.
    final String? id = _call?.id;
    if (id != null) CallKitService.end(id);
    _ringTimer?.cancel();
    _status = status;
    _notify();
    await _media.close();
  }

  final Random _random = Random.secure();

  String _clientRequestId() =>
      'call-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 32).toRadixString(36)}';

  Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    callTrace('call screen ${_call?.id} disposed while ${_status.name}');
    _disposed = true;
    _ringTimer?.cancel();
    _events?.cancel();
    // Leaving the screen mid-call hangs up rather than leaving the other side
    // talking to nobody.
    final Call? current = _call;
    if (current != null && !_status.isOver && !_endRequested) {
      _endRequested = true;
      if (_status == CallStatus.ringing) {
        isIncoming
            ? _realtime.rejectCall(current.id)
            : _realtime.cancelCall(current.id);
      } else {
        _realtime.endCall(current.id);
      }
    }
    _media.close();
    super.dispose();
  }
}
