import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:latache/Calls/call_media.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/conversations_service.dart';

import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

// -----------------------------------------------------------------------------
// Fakes

/// A peer connection that records what was done to it.
class _FakePeer extends RTCPeerConnection {
  _FakePeer(this.number);

  final int number;
  final List<String> calls = [];
  bool closed = false;

  @override
  Future<RTCSessionDescription> createOffer([
    Map<String, dynamic>? constraints,
  ]) async {
    calls.add('createOffer');
    return RTCSessionDescription('v=0 offer', 'offer');
  }

  @override
  Future<RTCSessionDescription> createAnswer([
    Map<String, dynamic>? constraints,
  ]) async {
    calls.add('createAnswer');
    return RTCSessionDescription('v=0 answer', 'answer');
  }

  @override
  Future<void> setLocalDescription(RTCSessionDescription description) async =>
      calls.add('setLocal:${description.type}');

  @override
  Future<void> setRemoteDescription(RTCSessionDescription description) async =>
      calls.add('setRemote:${description.type}');

  @override
  Future<void> addCandidate(RTCIceCandidate candidate) async =>
      calls.add('candidate');

  @override
  Future<void> close() async => closed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Hands out [_FakePeer]s, each build held until [release] — a slow build,
/// as on a phone busy with a cold launch.
class _SlowPeerFactory {
  final List<_FakePeer> built = [];
  final List<Completer<void>> _pending = [];

  Future<RTCPeerConnection> call(Map<String, dynamic> configuration) async {
    final _FakePeer peer = _FakePeer(built.length + 1);
    built.add(peer);
    final Completer<void> gate = Completer<void>();
    _pending.add(gate);
    await gate.future;
    return peer;
  }

  void release() {
    for (final Completer<void> gate in _pending) {
      if (!gate.isCompleted) gate.complete();
    }
  }
}

/// The view model's media, with a connect that takes as long as the test says.
class _SlowMedia implements CallMedia {
  _SlowMedia({this.granted = true});

  final bool granted;
  final List<String> calls = [];
  int connects = 0;
  final Completer<void> _connected = Completer<void>();
  void Function(Map<String, dynamic>)? localCandidate;
  VoidCallback? connectionLost;
  Map<String, dynamic>? answeredOffer;

  void finishConnecting() {
    if (!_connected.isCompleted) _connected.complete();
  }

  @override
  set onLocalCandidate(void Function(Map<String, dynamic>)? handler) =>
      localCandidate = handler;
  @override
  set onRemoteMedia(VoidCallback? handler) {}
  @override
  set onConnectionLost(VoidCallback? handler) => connectionLost = handler;

  @override
  Future<bool> open({required bool video}) async {
    calls.add('open');
    return granted;
  }

  @override
  Future<void> connect(Map<String, dynamic> configuration) async {
    connects++;
    calls.add('connect');
    await _connected.future;
  }

  @override
  Future<Map<String, dynamic>> createOffer() async => {
    'type': 'offer',
    'sdp': 'v=0 offer',
  };

  @override
  Future<Map<String, dynamic>> answer(Map<String, dynamic> offer) async {
    answeredOffer = offer;
    calls.add('answer');
    return {'type': 'answer', 'sdp': 'v=0 answer'};
  }

  @override
  Future<void> acceptAnswer(Map<String, dynamic> answer) async {}
  @override
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate) async {}
  @override
  void setMicrophone(bool enabled) {}
  @override
  void setCamera(bool enabled) {}
  @override
  Future<void> setSpeaker(bool on) async {}
  @override
  Future<void> switchCamera() async {}
  @override
  Widget localView() => const SizedBox();
  @override
  Widget remoteView() => const SizedBox();
  @override
  Future<void> close() async => calls.add('close');
}

Map<String, dynamic> _callBody({String status = 'ringing'}) => {
  'id': 'call-1',
  'bookingId': '234',
  'type': 'voice',
  'status': status,
  // The tasker calls the customer (id 12).
  'initiatorId': '42',
  'recipientId': '12',
  'initiator': {
    'id': '42',
    'name': 'Marcus Jensen',
    'avatar': '',
    'role': 'tasker',
  },
  'recipient': {'id': '12', 'name': 'Sarah', 'avatar': '', 'role': 'customer'},
  'service': {'id': '7', 'name': 'Electrician'},
  'expiresAt': DateTime.now()
      .add(const Duration(seconds: 45))
      .toUtc()
      .toIso8601String(),
  'answeredAt': status == 'accepted'
      ? DateTime.now().toUtc().toIso8601String()
      : null,
  'endedAt': null,
  'endReason': null,
  'createdAt': '2026-10-27T10:00:00.000Z',
  'updatedAt': '2026-10-27T10:00:00.000Z',
};

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 5));

const String _callUrl = 'api/conversations/234/calls/call-1';

/// An incoming call, accepted and connected, ready for the signalling tests.
Future<({CallViewModel call, FakeTransport transport, _SlowMedia media})>
_connectedIncoming(FakeRealtime live, FakeDio dio) async {
  final FakeTransport transport = await live.connect();
  transport.acks['call:accept'] = (_) => _callBody(status: 'accepted');
  final _SlowMedia media = _SlowMedia()..finishConnecting();
  final CallViewModel call = CallViewModel(
    args: CallArgs.incoming(Call.fromJson(_callBody()), myUserId: '12'),
    realtime: live.service,
    media: media,
    conversations: ConversationsService(dio),
  );
  await call.start();
  await call.accept();
  expect(call.status, CallStatus.accepted);
  return (call: call, transport: transport, media: media);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('one peer connection', () {
    test('two requests during a slow build share one connection', () async {
      final _SlowPeerFactory factory = _SlowPeerFactory();
      final WebRtcCallMedia media = WebRtcCallMedia(createPeer: factory.call);

      // Accepting and the caller's offer both ask for the connection while
      // the first build is still running.
      final Future<void> accepting = media.connect(const {});
      final Future<Map<String, dynamic>> answering = media.answer({
        'type': 'offer',
        'sdp': 'v=0 offer',
      });
      final Future<void> again = media.connect(const {});
      await _flush();
      factory.release();
      await Future.wait([accepting, again]);
      final Map<String, dynamic> answer = await answering;

      expect(factory.built, hasLength(1));
      // The offer and the answer went onto that one connection.
      expect(factory.built.single.calls, [
        'setRemote:offer',
        'createAnswer',
        'setLocal:answer',
      ]);
      expect(answer['type'], 'answer');

      await media.close();
      expect(factory.built.single.closed, isTrue);
    });

    test(
      'a remote candidate before the offer waits for that connection',
      () async {
        final _SlowPeerFactory factory = _SlowPeerFactory();
        final WebRtcCallMedia media = WebRtcCallMedia(createPeer: factory.call);
        final Future<void> connecting = media.connect(const {});
        await media.addRemoteCandidate({
          'candidate': 'candidate:1',
          'sdpMid': '0',
          'sdpMLineIndex': 0,
        });
        factory.release();
        await connecting;
        await media.answer({'type': 'offer', 'sdp': 'v=0 offer'});

        expect(factory.built, hasLength(1));
        expect(factory.built.single.calls, contains('candidate'));
        expect(
          factory.built.single.calls.indexOf('candidate'),
          greaterThan(factory.built.single.calls.indexOf('setRemote:offer')),
        );
      },
    );

    test(
      'the view model connects once while accept and the offer race',
      () async {
        final FakeRealtime live = FakeRealtime();
        final FakeTransport transport = await live.connect();
        transport.acks['call:accept'] = (_) => _callBody(status: 'accepted');
        final _SlowMedia media = _SlowMedia();
        final CallViewModel call = CallViewModel(
          args: CallArgs.incoming(Call.fromJson(_callBody()), myUserId: '12'),
          realtime: live.service,
          media: media,
        );
        await call.start();

        final Future<void> accepting = call.accept();
        await _flush();
        // The caller's offer lands while the connection is still being built.
        transport.push('call:offer', {
          'callId': 'call-1',
          'description': {'type': 'offer', 'sdp': 'v=0 offer'},
        });
        await _flush();
        media.finishConnecting();
        await accepting;
        await _flush();

        expect(media.connects, 1);
        expect(media.answeredOffer?['sdp'], 'v=0 offer');
        expect(transport.emittedData('call:answer'), hasLength(1));
        call.dispose();
        live.service.stop();
      },
    );
  });

  group('signalling at the edges of a call', () {
    test(
      'a signalling refusal for a call that is over closes it quietly',
      () async {
        final FakeRealtime live = FakeRealtime();
        final FakeDio dio = FakeDio(
          routes: {_callUrl: _callBody(status: 'ended')},
        );
        final c = await _connectedIncoming(live, dio);

        c.transport.push('call:error', {
          'action': 'call:ice_candidate',
          'callId': 'call-1',
          'message': 'WebRTC signaling is allowed only for an accepted call',
        });
        await _flush();

        expect(c.call.status, CallStatus.ended);
        expect(c.call.error, isEmpty);
        c.call.dispose();
        live.service.stop();
      },
    );

    test('the same refusal while the call is still live is ignored', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeDio dio = FakeDio(
        routes: {_callUrl: _callBody(status: 'accepted')},
      );
      final c = await _connectedIncoming(live, dio);

      c.transport.push('call:error', {
        'callId': 'call-1',
        'message': 'WebRTC signaling is allowed only for an accepted call',
      });
      await _flush();

      expect(c.call.status, CallStatus.accepted);
      c.call.dispose();
      live.service.stop();
    });

    test('a refusal whose call state cannot be read fails the call', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeDio dio = FakeDio(
        routes: {_callUrl: FakeDio.notFound(_callUrl, status: 500)},
      );
      final c = await _connectedIncoming(live, dio);

      c.transport.push('call:error', {
        'callId': 'call-1',
        'message': 'WebRTC signaling is allowed only for an accepted call',
      });
      await _flush();

      expect(c.call.status, CallStatus.failed);
      c.call.dispose();
      live.service.stop();
    });

    test('no ICE candidate is sent once the call is over', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeDio dio = FakeDio();
      final c = await _connectedIncoming(live, dio);
      c.transport.acks['call:end'] = (_) => _callBody(status: 'ended');

      c.media.localCandidate!({'candidate': 'candidate:1'});
      expect(c.transport.emittedData('call:ice_candidate'), hasLength(1));

      await c.call.hangUp();
      // The connection keeps gathering for a moment after.
      c.media.localCandidate!({'candidate': 'candidate:2'});
      expect(c.transport.emittedData('call:ice_candidate'), hasLength(1));
      c.call.dispose();
      live.service.stop();
    });

    test('a lost connection tells the server to end, then closes', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeDio dio = FakeDio();
      final c = await _connectedIncoming(live, dio);
      c.transport.acks['call:end'] = (_) => _callBody(status: 'ended');

      c.media.connectionLost!();
      await _flush();

      expect(c.transport.emittedData('call:end'), hasLength(1));
      expect(c.call.status.isOver, isTrue);
      expect(c.media.calls.last, 'close');
      c.call.dispose();
      live.service.stop();
    });

    test('a late ringing snapshot does not un-accept the call', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeDio dio = FakeDio();
      final c = await _connectedIncoming(live, dio);

      c.transport.push(
        'call:state',
        FakeRealtime.envelope(_callBody(), eventId: 'late-ringing'),
      );
      await _flush();

      expect(c.call.status, CallStatus.accepted);
      // Connecting until the other side's audio actually flows.
      expect(c.call.statusLabel, 'Connecting…');
      c.call.dispose();
      live.service.stop();
    });
  });

  group('auto-accept from the notification', () {
    test('opens the microphone, then accepts, without asking again', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeTransport transport = await live.connect();
      transport.acks['call:accept'] = (_) => _callBody(status: 'accepted');
      final _SlowMedia media = _SlowMedia()..finishConnecting();
      final CallViewModel call = CallViewModel(
        args: CallArgs.incoming(
          Call.fromJson(_callBody()),
          myUserId: '12',
          autoAccept: true,
        ),
        realtime: live.service,
        media: media,
      );
      // No Accept/Decline to choose from, even before it has accepted.
      expect(call.awaitingAnswer, isFalse);
      expect(call.statusLabel, 'Connecting…');

      await call.start();

      expect(media.calls.where((c) => c == 'open'), hasLength(1));
      expect(transport.emittedData('call:accept'), hasLength(1));
      expect(call.status, CallStatus.accepted);
      call.dispose();
      live.service.stop();
    });

    test('waits for the socket after a cold start, then accepts', () async {
      // Opened from the notification while the app was closed: the socket is
      // still connecting. An accept sent now used to be dropped, and the call
      // reported as "This call has ended."
      final FakeRealtime live = FakeRealtime();
      final _SlowMedia media = _SlowMedia()..finishConnecting();
      final CallViewModel call = CallViewModel(
        args: CallArgs.incoming(
          Call.fromJson(_callBody()),
          myUserId: '12',
          autoAccept: true,
        ),
        realtime: live.service,
        media: media,
      );

      final Future<void> starting = call.start();
      await _flush();
      expect(call.status, CallStatus.ringing);
      // The connection comes up.
      final FakeTransport transport = live.transport;
      transport.acks['call:accept'] = (_) => _callBody(status: 'accepted');
      transport.serverConnects();
      await starting;
      await _flush();

      expect(transport.emittedData('call:accept'), hasLength(1));
      expect(call.status, CallStatus.accepted);
      expect(call.error, isEmpty);
      call.dispose();
      live.service.stop();
    });

    test(
      'a refused microphone declines the call instead of leaving it ringing',
      () async {
        final FakeRealtime live = FakeRealtime();
        final FakeTransport transport = await live.connect();
        final CallViewModel call = CallViewModel(
          args: CallArgs.incoming(
            Call.fromJson(_callBody()),
            myUserId: '12',
            autoAccept: true,
          ),
          realtime: live.service,
          media: _SlowMedia(granted: false),
        );

        await call.start();
        await _flush();

        expect(transport.emittedData('call:accept'), isEmpty);
        expect(transport.emittedData('call:reject'), hasLength(1));
        expect(call.status, CallStatus.failed);
        call.dispose();
        live.service.stop();
      },
    );

    test('a call the caller gave up on meanwhile is not accepted', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeTransport transport = await live.connect();
      final Completer<void> permission = Completer<void>();
      final _SlowMedia media = _SlowMedia()..finishConnecting();
      final CallViewModel call = CallViewModel(
        args: CallArgs.incoming(
          Call.fromJson(_callBody()),
          myUserId: '12',
          autoAccept: true,
        ),
        realtime: live.service,
        media: _PromptedMedia(media, permission.future),
      );

      final Future<void> starting = call.start();
      await _flush();
      // The caller cancels while the permission prompt is up.
      transport.push(
        'call:state',
        FakeRealtime.envelope(_callBody(status: 'cancelled'), eventId: 'c1'),
      );
      await _flush();
      permission.complete();
      await starting;

      expect(transport.emittedData('call:accept'), isEmpty);
      expect(call.status, CallStatus.cancelled);
      call.dispose();
      live.service.stop();
    });
  });

  group('the in-app ringing stays out of the way', () {
    Future<
      ({
        FakeRealtime live,
        FakeTransport transport,
        IncomingCallWatcher watcher,
      })
    >
    pump(WidgetTester tester, {required bool foreground}) async {
      final FakeRealtime live = FakeRealtime();
      final FakeTransport transport =
          await tester.runAsync(live.connect) as FakeTransport;
      final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
      final IncomingCallWatcher watcher = IncomingCallWatcher(
        realtime: live.service,
        navigatorKey: key,
        isForeground: () => foreground,
      )..start();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          navigatorKey: key,
          home: const Scaffold(body: Text('Home')),
        ),
      );
      return (live: live, transport: transport, watcher: watcher);
    }

    testWidgets('a call ringing while the app is in the background', (
      tester,
    ) async {
      final s = await pump(tester, foreground: false);
      s.transport.push(
        'call:incoming',
        FakeRealtime.envelope(_callBody(), eventId: 'ring-bg'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // The notification rings it; no stale screen behind it.
      expect(find.byType(CallScreen), findsNothing);
      s.watcher.stop();
      s.live.service.stop();
    });

    testWidgets('a call being opened from its notification', (tester) async {
      final s = await pump(tester, foreground: true);
      IncomingCallWatcher.claim('call-1');
      addTearDown(() => IncomingCallWatcher.release('call-1'));
      s.transport.push(
        'call:incoming',
        FakeRealtime.envelope(_callBody(), eventId: 'ring-replayed'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CallScreen), findsNothing);
      s.watcher.stop();
      s.live.service.stop();
    });
  });
}

/// [_SlowMedia] whose permission prompt stays up until [prompt] completes.
class _PromptedMedia extends _SlowMedia {
  _PromptedMedia(this._inner, this._prompt);

  final _SlowMedia _inner;
  final Future<void> _prompt;

  @override
  Future<bool> open({required bool video}) async {
    await _prompt;
    return _inner.open(video: video);
  }
}
