import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Calls/call_media.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';

import 'support/fake_realtime.dart';

class FakeCallMedia implements CallMedia {
  FakeCallMedia({this.granted = true});

  final bool granted;
  final List<String> calls = [];
  Map<String, dynamic>? answeredOffer;
  Map<String, dynamic>? acceptedAnswer;
  final List<Map<String, dynamic>> remoteCandidates = [];
  bool microphone = true;
  bool closed = false;

  void Function(Map<String, dynamic>)? localCandidate;
  VoidCallback? remoteMedia;

  @override
  set onLocalCandidate(void Function(Map<String, dynamic>)? handler) =>
      localCandidate = handler;
  @override
  set onRemoteMedia(VoidCallback? handler) => remoteMedia = handler;
  @override
  set onConnectionLost(VoidCallback? handler) {}

  @override
  Future<bool> open({required bool video}) async {
    calls.add('open:$video');
    return granted;
  }

  @override
  Future<void> connect(Map<String, dynamic> configuration) async =>
      calls.add('connect');

  @override
  Future<Map<String, dynamic>> createOffer() async {
    calls.add('offer');
    return {'type': 'offer', 'sdp': 'v=0 offer'};
  }

  @override
  Future<Map<String, dynamic>> answer(Map<String, dynamic> offer) async {
    answeredOffer = offer;
    return {'type': 'answer', 'sdp': 'v=0 answer'};
  }

  @override
  Future<void> acceptAnswer(Map<String, dynamic> answer) async =>
      acceptedAnswer = answer;

  @override
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate) async =>
      remoteCandidates.add(candidate);

  @override
  void setMicrophone(bool enabled) => microphone = enabled;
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
  Future<void> close() async => closed = true;
}

Map<String, dynamic> callBody({
  String status = 'ringing',
  String type = 'voice',
  bool customerCalls = true,
}) => {
  'id': 'call-1',
  'bookingId': '234',
  'type': type,
  'status': status,
  'initiatorId': customerCalls ? '12' : '42',
  'recipientId': customerCalls ? '42' : '12',
  'initiator': customerCalls
      ? {'id': '12', 'name': 'Sarah Al-Mansouri', 'avatar': '', 'role': 'customer'}
      : {'id': '42', 'name': 'Marcus Jensen', 'avatar': '', 'role': 'tasker'},
  'recipient': customerCalls
      ? {'id': '42', 'name': 'Marcus Jensen', 'avatar': '', 'role': 'tasker'}
      : {'id': '12', 'name': 'Sarah Al-Mansouri', 'avatar': '', 'role': 'customer'},
  'service': {'id': '7', 'name': 'Electrician'},
  'expiresAt': DateTime.now()
      .add(const Duration(seconds: 45))
      .toUtc()
      .toIso8601String(),
  'answeredAt': status == 'accepted' ? DateTime.now().toUtc().toIso8601String() : null,
  'endedAt': null,
  'endReason': null,
  'createdAt': '2026-09-17T10:00:00.000Z',
  'updatedAt': '2026-09-17T10:00:00.000Z',
};

const CallParty marcus = CallParty(id: '42', name: 'Marcus Jensen');

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the caller offers only once the tasker has accepted', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:initiate'] = (_) => callBody();
    final FakeCallMedia media = FakeCallMedia();
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.voice,
      ),
      realtime: live.service,
      media: media,
    );

    await call.start();
    expect(call.status, CallStatus.ringing);
    expect(call.statusLabel, 'Ringing…');
    final Map initiate = transport.emittedData('call:initiate').single as Map;
    expect(initiate['bookingId'], 234);
    expect(initiate['type'], 'voice');
    // The server refuses signalling before acceptance, so nothing is offered.
    expect(transport.emittedData('call:offer'), isEmpty);

    transport.push(
      'call:state',
      FakeRealtime.envelope(callBody(status: 'accepted'), eventId: 'e1'),
    );
    await _flush();
    expect(call.status, CallStatus.accepted);
    expect(media.calls, containsAllInOrder(['open:false', 'connect', 'offer']));
    expect(transport.emittedData('call:offer').single, {
      'callId': 'call-1',
      'description': {'type': 'offer', 'sdp': 'v=0 offer'},
    });

    transport.push('call:answer', {
      'callId': 'call-1',
      'description': {'type': 'answer', 'sdp': 'v=0 answer'},
    });
    transport.push('call:ice_candidate', {
      'callId': 'call-1',
      'candidate': {'candidate': 'candidate:1', 'sdpMid': '0', 'sdpMLineIndex': 0},
    });
    await _flush();
    expect(media.acceptedAnswer?['sdp'], 'v=0 answer');
    expect(media.remoteCandidates, hasLength(1));

    // Local candidates are relayed.
    media.localCandidate!({'candidate': 'candidate:2'});
    expect(transport.emittedData('call:ice_candidate').single, {
      'callId': 'call-1',
      'candidate': {'candidate': 'candidate:2'},
    });

    // Muting tells the other side.
    call.toggleMicrophone();
    expect(media.microphone, isFalse);
    expect(transport.emittedData('call:media_state').single, {
      'callId': 'call-1',
      'microphoneEnabled': false,
    });

    // The tasker hangs up.
    transport.push(
      'call:state',
      FakeRealtime.envelope(callBody(status: 'ended'), eventId: 'e2'),
    );
    await _flush();
    expect(call.status, CallStatus.ended);
    expect(media.closed, isTrue);
    call.dispose();
    live.service.stop();
  });

  test('an incoming call is accepted, then answers the offer', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:accept'] = (_) => callBody(
      status: 'accepted',
      customerCalls: false,
    );
    final FakeCallMedia media = FakeCallMedia();
    final Call incoming = Call.fromJson(callBody(customerCalls: false));
    final CallViewModel call = CallViewModel(
      args: CallArgs.incoming(incoming, myUserId: '12'),
      realtime: live.service,
      media: media,
    );
    expect(call.args.party.name, 'Marcus Jensen');

    await call.start();
    expect(call.awaitingAnswer, isTrue);
    expect(call.statusLabel, 'Incoming voice call');

    await call.accept();
    expect(call.status, CallStatus.accepted);
    expect(media.calls, ['open:false', 'connect']);

    transport.push('call:offer', {
      'callId': 'call-1',
      'description': {'type': 'offer', 'sdp': 'v=0 offer'},
    });
    await _flush();
    expect(media.answeredOffer?['sdp'], 'v=0 offer');
    expect(transport.emittedData('call:answer').single, {
      'callId': 'call-1',
      'description': {'type': 'answer', 'sdp': 'v=0 answer'},
    });

    await call.hangUp();
    expect(transport.emittedData('call:end'), hasLength(1));
    expect(call.status, CallStatus.ended);
    call.dispose();
    live.service.stop();
  });

  test('a refused microphone ends the call before it rings', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.voice,
      ),
      realtime: live.service,
      media: FakeCallMedia(granted: false),
    );
    await call.start();
    expect(call.status, CallStatus.failed);
    expect(call.error, contains('microphone'));
    expect(transport.emittedData('call:initiate'), isEmpty);
    call.dispose();
    live.service.stop();
  });

  test("the server's refusal is shown in its own words", () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:initiate'] = (_) {
      transport.push('call:error', {
        'action': 'call:initiate',
        'statusCode': 409,
        'message': 'One of the participants is already in another call',
      });
      return null;
    };
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.video,
      ),
      realtime: live.service,
      media: FakeCallMedia(),
    );
    await call.start();
    await _flush();
    expect(call.status, CallStatus.failed);
    expect(call.statusLabel, 'One of the participants is already in another call');
    call.dispose();
    live.service.stop();
  });

  test('an error about another call is not this call\'s', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:initiate'] = (_) => callBody();
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.voice,
      ),
      realtime: live.service,
      media: FakeCallMedia(),
    );
    await call.start();

    transport.push('call:error', {
      'action': 'call:signal',
      'callId': 'someone-elses-call',
      'message': 'Call has already ended',
    });
    await _flush();
    expect(call.status, CallStatus.ringing);
    call.dispose();
    live.service.stop();
  });

  test('hanging up while it rings cancels the call', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:initiate'] = (_) => callBody();
    transport.acks['call:cancel'] = (_) => callBody(status: 'cancelled');
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.voice,
      ),
      realtime: live.service,
      media: FakeCallMedia(),
    );
    await call.start();
    await call.hangUp();
    expect(transport.emittedData('call:cancel').single, {'callId': 'call-1'});
    expect(call.status, CallStatus.cancelled);
    call.dispose();
    live.service.stop();
  });

  test(
    'backing out before the invite comes back still cancels it on the server',
    () async {
      // The exact bug this guards: the server has already created the call
      // and rung the other side by the time this reply lands, whether or not
      // this side is still around to hear about it. Dropping that reply
      // silently would leave that call "ringing" server-side — busy-blocking
      // this same caller's next attempt — until it naturally expires.
      final FakeRealtime live = FakeRealtime();
      final FakeTransport transport = await live.connect();
      final Completer<Object?> initiateReply = Completer<Object?>();
      transport.acks['call:initiate'] = (_) => initiateReply.future;
      transport.acks['call:cancel'] = (_) => callBody(status: 'cancelled');
      final CallViewModel call = CallViewModel(
        args: const CallArgs.outgoing(
          bookingId: '234',
          party: marcus,
          type: CallType.voice,
        ),
        realtime: live.service,
        media: FakeCallMedia(),
      );

      final Future<void> starting = call.start();
      await _flush();
      // Backs out (e.g. the back button) before call:initiate's ack is back,
      // so there is no call id yet to cancel.
      await call.hangUp();
      expect(call.status, CallStatus.cancelled);
      expect(transport.emittedData('call:cancel'), isEmpty);

      // The server's reply now arrives, naming the call it already created.
      initiateReply.complete(callBody());
      await starting;
      await _flush();

      expect(transport.emittedData('call:cancel').single, {'callId': 'call-1'});
      call.dispose();
      live.service.stop();
    },
  );

  test('dispose does not repeat a hangup already sent', () async {
    // The exact bug this guards: PopScope's callback calls hangUp(), whose
    // own call:end has not come back yet, when the route finishes closing
    // and disposes this model right behind it — `_status` has not caught up
    // to "ended" at that point, so a naive dispose() would send a second,
    // redundant call:end for the same call.
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    transport.acks['call:initiate'] = (_) => callBody(status: 'accepted');
    final Completer<Object?> endReply = Completer<Object?>();
    transport.acks['call:end'] = (_) => endReply.future;
    final CallViewModel call = CallViewModel(
      args: const CallArgs.outgoing(
        bookingId: '234',
        party: marcus,
        type: CallType.voice,
      ),
      realtime: live.service,
      media: FakeCallMedia(),
    );
    await call.start();
    expect(call.status, CallStatus.accepted);

    final Future<void> hangingUp = call.hangUp();
    call.dispose();
    endReply.complete(callBody(status: 'ended'));
    await hangingUp;

    expect(transport.emittedData('call:end'), hasLength(1));
    live.service.stop();
  });

  testWidgets('a tasker calling rings from anywhere, and can be declined', (
    tester,
  ) async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await tester.runAsync(live.connect) as FakeTransport;
    transport.acks['call:reject'] = (_) => callBody(status: 'rejected', customerCalls: false);
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
    final IncomingCallWatcher watcher = IncomingCallWatcher(
      realtime: live.service,
      navigatorKey: navigatorKey,
    )..start();

    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('Home')),
      ),
    );

    transport.push(
      'call:incoming',
      FakeRealtime.envelope(callBody(customerCalls: false), eventId: 'ring-1'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CallScreen), findsOneWidget);
    expect(find.text('Marcus Jensen'), findsOneWidget);
    expect(find.text('Incoming voice call'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);

    await tester.tap(find.text('Decline'));
    await tester.pump();
    await tester.pump();
    expect(transport.emittedData('call:reject').single, {
      'callId': 'call-1',
      'reason': 'declined',
    });
    expect(find.text('Call declined'), findsOneWidget);

    // It closes itself.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CallScreen), findsNothing);
    watcher.stop();
    live.service.stop();
  });

  testWidgets('a call screen shows the controls once connected', (tester) async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await tester.runAsync(live.connect) as FakeTransport;
    transport.acks['call:initiate'] = (_) => callBody(type: 'video');
    transport.acks['call:end'] = (_) => callBody(status: 'ended', type: 'video');

    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        home: CallScreen(
          args: const CallArgs.outgoing(
            bookingId: '234',
            party: marcus,
            type: CallType.video,
          ),
          realtime: live.service,
          media: FakeCallMedia(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Ringing…'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    transport.push(
      'call:state',
      FakeRealtime.envelope(callBody(status: 'accepted', type: 'video'), eventId: 'e3'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Mute'), findsOneWidget);
    expect(find.text('Flip'), findsOneWidget);
    expect(find.text('End'), findsOneWidget);

    await tester.tap(find.text('End'));
    await tester.pump();
    await tester.pump();
    expect(transport.emittedData('call:end'), hasLength(1));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    live.service.stop();
  });
}
