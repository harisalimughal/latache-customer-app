import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

/// The media half of a call: the camera and microphone, and the peer
/// connection that carries them to the other device.
///
/// Behind an interface so the signalling in `CallViewModel` — who offers,
/// when a call is over, what a refused permission means — can be tested
/// without a camera, a microphone or the WebRTC plugin.
abstract class CallMedia {
  /// Opens the microphone, and the camera for [video]. False when access was
  /// refused or there is no device to open.
  Future<bool> open({required bool video});

  /// Builds the peer connection with [configuration] — the ICE servers.
  Future<void> connect(Map<String, dynamic> configuration);

  /// The caller's side: the offer to relay.
  Future<Map<String, dynamic>> createOffer();

  /// The callee's side: takes the caller's offer, answers with its own.
  Future<Map<String, dynamic>> answer(Map<String, dynamic> offer);

  /// The caller's side: takes the callee's answer.
  Future<void> acceptAnswer(Map<String, dynamic> answer);

  /// A candidate from the other side. Queued until the remote description is
  /// in, since candidates can outrun it.
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate);

  /// Called for every local ICE candidate, to relay over the socket.
  set onLocalCandidate(void Function(Map<String, dynamic> candidate)? handler);

  /// Called once the other side's media is flowing.
  set onRemoteMedia(VoidCallback? handler);

  /// Called when the connection is lost for good.
  set onConnectionLost(VoidCallback? handler);

  void setMicrophone(bool enabled);
  void setCamera(bool enabled);
  Future<void> setSpeaker(bool on);
  Future<void> switchCamera();

  /// What the screen draws. Empty boxes until there is video to show.
  Widget localView();
  Widget remoteView();

  Future<void> close();
}

/// [CallMedia] on `flutter_webrtc`.
class WebRtcCallMedia implements CallMedia {
  final RTCVideoRenderer _local = RTCVideoRenderer();
  final RTCVideoRenderer _remote = RTCVideoRenderer();
  bool _renderersReady = false;

  MediaStream? _stream;
  RTCPeerConnection? _peer;
  bool _remoteDescriptionSet = false;
  final List<RTCIceCandidate> _pending = [];
  bool _closed = false;

  void Function(Map<String, dynamic>)? _onLocalCandidate;
  VoidCallback? _onRemoteMedia;
  VoidCallback? _onConnectionLost;

  @override
  set onLocalCandidate(void Function(Map<String, dynamic>)? handler) =>
      _onLocalCandidate = handler;

  @override
  set onRemoteMedia(VoidCallback? handler) => _onRemoteMedia = handler;

  @override
  set onConnectionLost(VoidCallback? handler) => _onConnectionLost = handler;

  @override
  Future<bool> open({required bool video}) async {
    try {
      await _local.initialize();
      await _remote.initialize();
      _renderersReady = true;
      // The plugin asks for microphone and camera access itself.
      _stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': video
            ? {
                'facingMode': 'user',
                'width': {'ideal': 1280},
                'height': {'ideal': 720},
              }
            : false,
      });
      _local.srcObject = _stream;
      return true;
    } catch (e) {
      log(e.toString(), name: 'open | WebRtcCallMedia');
      return false;
    }
  }

  @override
  Future<void> connect(Map<String, dynamic> configuration) async {
    if (_peer != null) return;
    final RTCPeerConnection peer = await createPeerConnection(configuration);
    final MediaStream? stream = _stream;
    if (stream != null) {
      for (final MediaStreamTrack track in stream.getTracks()) {
        await peer.addTrack(track, stream);
      }
    }
    peer.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null) return;
      _onLocalCandidate?.call({
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };
    peer.onTrack = (RTCTrackEvent event) {
      if (event.streams.isEmpty) return;
      _remote.srcObject = event.streams.first;
      _onRemoteMedia?.call();
    };
    peer.onConnectionState = (RTCPeerConnectionState state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        _onConnectionLost?.call();
      }
    };
    _peer = peer;
  }

  @override
  Future<Map<String, dynamic>> createOffer() async {
    final RTCSessionDescription offer = await _peer!.createOffer();
    await _peer!.setLocalDescription(offer);
    return {'type': offer.type, 'sdp': offer.sdp};
  }

  @override
  Future<Map<String, dynamic>> answer(Map<String, dynamic> offer) async {
    await _peer!.setRemoteDescription(
      RTCSessionDescription('${offer['sdp']}', '${offer['type']}'),
    );
    await _drain();
    final RTCSessionDescription answer = await _peer!.createAnswer();
    await _peer!.setLocalDescription(answer);
    return {'type': answer.type, 'sdp': answer.sdp};
  }

  @override
  Future<void> acceptAnswer(Map<String, dynamic> answer) async {
    await _peer?.setRemoteDescription(
      RTCSessionDescription('${answer['sdp']}', '${answer['type']}'),
    );
    await _drain();
  }

  Future<void> _drain() async {
    _remoteDescriptionSet = true;
    for (final RTCIceCandidate candidate in _pending) {
      await _peer?.addCandidate(candidate);
    }
    _pending.clear();
  }

  @override
  Future<void> addRemoteCandidate(Map<String, dynamic> json) async {
    final Object? index = json['sdpMLineIndex'];
    final RTCIceCandidate candidate = RTCIceCandidate(
      '${json['candidate'] ?? ''}',
      json['sdpMid'] as String?,
      index is num ? index.toInt() : int.tryParse('$index'),
    );
    if (!_remoteDescriptionSet || _peer == null) {
      _pending.add(candidate);
      return;
    }
    await _peer!.addCandidate(candidate);
  }

  @override
  void setMicrophone(bool enabled) {
    for (final MediaStreamTrack track
        in _stream?.getAudioTracks() ?? const []) {
      track.enabled = enabled;
    }
  }

  @override
  void setCamera(bool enabled) {
    for (final MediaStreamTrack track
        in _stream?.getVideoTracks() ?? const []) {
      track.enabled = enabled;
    }
  }

  @override
  Future<void> setSpeaker(bool on) async {
    try {
      await Helper.setSpeakerphoneOn(on);
    } catch (e) {
      log(e.toString(), name: 'setSpeaker | WebRtcCallMedia');
    }
  }

  @override
  Future<void> switchCamera() async {
    final List<MediaStreamTrack> video = _stream?.getVideoTracks() ?? const [];
    if (video.isEmpty) return;
    await Helper.switchCamera(video.first);
  }

  @override
  Widget localView() => _renderersReady
      ? RTCVideoView(
          _local,
          mirror: true,
          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
        )
      : const SizedBox.shrink();

  @override
  Widget remoteView() => _renderersReady
      ? RTCVideoView(
          _remote,
          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
        )
      : const SizedBox.shrink();

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _peer?.close();
      for (final MediaStreamTrack track in _stream?.getTracks() ?? const []) {
        await track.stop();
      }
      await _stream?.dispose();
      if (_renderersReady) {
        _local.srcObject = null;
        _remote.srcObject = null;
        await _local.dispose();
        await _remote.dispose();
      }
    } catch (e) {
      log(e.toString(), name: 'close | WebRtcCallMedia');
    }
    _peer = null;
    _stream = null;
  }
}
