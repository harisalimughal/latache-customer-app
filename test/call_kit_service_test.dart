import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Calls/call_kit_service.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/services/conversations_service.dart';

import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

Map<String, dynamic> _callBody({String status = 'ringing'}) => {
  'id': 'call-1',
  'bookingId': '234',
  'type': 'voice',
  'status': status,
  'initiatorId': '42',
  'recipientId': '12',
  'initiator': {'id': '42', 'name': 'Marcus Jensen', 'role': 'tasker'},
  'recipient': {'id': '12', 'name': 'Sarah', 'role': 'customer'},
  'expiresAt': DateTime.now()
      .add(const Duration(seconds: 45))
      .toUtc()
      .toIso8601String(),
  'createdAt': '2026-10-27T10:00:00.000Z',
};

/// What the ringing UI hands back for a call the customer accepted.
CallKitParams _accepted({bool isAccepted = true}) => CallKitParams(
  id: 'call-1',
  isAccepted: isAccepted,
  extra: const <String, dynamic>{'callId': 'call-1', 'bookingId': '234'},
);

/// Records what would be opened instead of pushing a screen.
class _RecordingWatcher extends IncomingCallWatcher {
  _RecordingWatcher(RealtimeService realtime)
    : super(realtime: realtime, navigatorKey: GlobalKey<NavigatorState>());

  final List<({Call call, bool autoAccept})> opened = [];

  @override
  void open(Call call, {bool autoAccept = false}) =>
      opened.add((call: call, autoAccept: autoAccept));
}

class _Setup {
  _Setup({
    Object? call,
    List<CallKitParams> active = const [],
    this.onScreen = true,
  }) {
    dio.stub('api/conversations/234/calls/call-1', call ?? _callBody());
    watcher = _RecordingWatcher(live.service);
    service = CallKitService(
      live.service,
      watcher,
      conversations: ConversationsService(dio),
      activeCalls: () async => active,
      endCall: (String id) async => ended.add(id),
      isForeground: () => onScreen,
      foregroundTimeout: const Duration(milliseconds: 50),
    );
  }

  /// Whether this copy of the app is the one on screen.
  bool onScreen;

  final FakeRealtime live = FakeRealtime();
  final FakeDio dio = FakeDio();
  final List<String> ended = [];
  late final _RecordingWatcher watcher;
  late final CallKitService service;
}

void main() {
  group('joining a call accepted from the ringing UI', () {
    test('waits for the socket, then opens the call answering it', () async {
      final _Setup s = _Setup(active: [_accepted()]);
      s.service.markReady();

      final Future<void> joining = s.service.resumeAcceptedCall();
      await pumpEventQueue();
      // Nothing opens while the socket is still connecting.
      expect(s.watcher.opened, isEmpty);
      s.live.transport.serverConnects();
      await joining;

      expect(s.watcher.opened.single.call.id, 'call-1');
      expect(s.watcher.opened.single.autoAccept, isTrue);
      expect(s.ended, isEmpty);
      s.live.service.stop();
    });

    test('waits for the app to be past the splash', () async {
      final _Setup s = _Setup(active: [_accepted()]);
      await s.live.connect();

      final Future<void> joining = s.service.resumeAcceptedCall();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(s.watcher.opened, isEmpty);
      s.service.markReady();
      await joining;

      expect(s.watcher.opened, hasLength(1));
      s.live.service.stop();
    });

    test('a call that is not accepted is left alone', () async {
      final _Setup s = _Setup(active: [_accepted(isAccepted: false)]);
      s.service.markReady();
      await s.live.connect();

      await s.service.resumeAcceptedCall();

      expect(s.watcher.opened, isEmpty);
      s.live.service.stop();
    });

    test('a call already over stops ringing and opens nothing', () async {
      final _Setup s = _Setup(call: _callBody(status: 'cancelled'));
      s.service.markReady();
      await s.live.connect();

      await s.service.join(_accepted());

      expect(s.watcher.opened, isEmpty);
      expect(s.ended, ['call-1']);
      s.live.service.stop();
    });

    test(
      'a call that cannot be read stops ringing and opens nothing',
      () async {
        final _Setup s = _Setup(
          call: FakeDio.notFound('api/conversations/234/calls/call-1'),
        );
        s.service.markReady();
        await s.live.connect();

        await s.service.join(_accepted());

        expect(s.watcher.opened, isEmpty);
        expect(s.ended, ['call-1']);
        s.live.service.stop();
      },
    );

    test('no connection stops ringing and opens nothing', () async {
      final _Setup s = _Setup();
      s.service.markReady();
      // A realtime service that never connects.
      final CallKitService offline = CallKitService(
        RealtimeService.inert(),
        s.watcher,
        conversations: ConversationsService(s.dio),
        endCall: (String id) async => s.ended.add(id),
        isForeground: () => true,
      )..markReady();

      await offline.join(_accepted());

      expect(s.watcher.opened, isEmpty);
      expect(s.ended, ['call-1']);
    });

    test('the same Accept delivered twice joins once', () async {
      final _Setup s = _Setup(active: [_accepted()]);
      s.service.markReady();
      await s.live.connect();

      await Future.wait([
        s.service.join(_accepted()),
        s.service.resumeAcceptedCall(),
      ]);

      expect(s.watcher.opened, hasLength(1));
      s.live.service.stop();
    });
  });

  group('a copy of the app that is not on screen', () {
    test('leaves the accepted call alone — no join, no end', () async {
      // Android kept an earlier copy alive in the background; it hears the
      // Accept too. Ending the call from there used to wipe it before the
      // copy on screen could join it.
      final _Setup s = _Setup(active: [_accepted()], onScreen: false);
      s.service.markReady();
      await s.live.connect();

      await s.service.join(_accepted());

      expect(s.watcher.opened, isEmpty);
      expect(s.ended, isEmpty);
      s.live.service.stop();
    });

    test('joins once it comes to the front', () async {
      final _Setup s = _Setup(active: [_accepted()], onScreen: false);
      s.service.markReady();
      await s.live.connect();

      final Future<void> joining = s.service.join(_accepted());
      await pumpEventQueue();
      s.onScreen = true;
      s.service.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await joining;

      expect(s.watcher.opened, hasLength(1));
      s.live.service.stop();
    });

    test('coming to the front looks for an accepted call again', () async {
      final _Setup s = _Setup(active: [_accepted()], onScreen: false);
      s.service.markReady();
      await s.live.connect();
      // Not on screen yet: nothing is joined.
      await s.service.resumeAcceptedCall();
      expect(s.watcher.opened, isEmpty);

      s.onScreen = true;
      s.service.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();

      expect(s.watcher.opened, hasLength(1));
      s.live.service.stop();
    });
  });

  group('declining', () {
    test('Decline on the ringing UI rejects the call on the server', () async {
      final _Setup s = _Setup();
      s.dio.postRoutes['api/conversations/234/calls/call-2/reject'] = const {
        'id': 'call-2',
        'status': 'rejected',
      };

      s.service.handleKitEvent(
        const CallEventActionCallDecline(
          CallKitParams(
            id: 'call-2',
            extra: <String, dynamic>{'callId': 'call-2', 'bookingId': '234'},
          ),
        ),
      );
      await pumpEventQueue();

      expect(
        s.dio.posts,
        contains('api/conversations/234/calls/call-2/reject'),
      );
    });

    test('the app taking the ringing down itself is not a Decline', () async {
      // Ending a call that is still ringing comes back from the plugin as a
      // Decline. Answered in-app, that used to reject the call.
      final _Setup s = _Setup();
      await CallKitService.end('call-3');

      s.service.handleKitEvent(
        const CallEventActionCallDecline(
          CallKitParams(
            id: 'call-3',
            extra: <String, dynamic>{'callId': 'call-3', 'bookingId': '234'},
          ),
        ),
      );
      await pumpEventQueue();

      expect(s.dio.posts, isEmpty);
    });
  });

  testWidgets(
    'an accepted call is claimed at launch, before the socket replays it',
    (tester) async {
      // The socket connects at sign-in, ahead of the dashboard looking for the
      // call; its replayed `call:incoming` must not open a ringing screen.
      final _Setup s = _Setup(active: [_accepted()]);
      addTearDown(() => IncomingCallWatcher.release('call-1'));

      s.service.start();
      await tester.pump();

      final IncomingCallWatcher watcher = IncomingCallWatcher(
        realtime: s.live.service,
        navigatorKey: GlobalKey<NavigatorState>(),
        isForeground: () => true,
      );
      expect(watcher.debugClaimed('call-1'), isTrue);
      s.service.stop();
    },
  );

  test('the call id is read from the push, old or new', () {
    expect(CallKitService.callIdOf({'callId': 'c1', 'entityId': 'e1'}), 'c1');
    expect(CallKitService.callIdOf({'entityId': 'e1'}), 'e1');
    expect(CallKitService.callIdOf({}), '');
  });
}
