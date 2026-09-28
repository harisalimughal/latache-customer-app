import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';

import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RealtimeEvent', () {
    test('unwraps a persisted envelope', () {
      final RealtimeEvent event = RealtimeEvent.fromPayload(
        'booking:updated',
        FakeRealtime.envelope({'bookingId': '42', 'status': 'en_route'}),
      );
      expect(event.eventId, 'evt-1');
      expect(event.bookingId, '42');
      expect(event.data['status'], 'en_route');
    });

    test('reads a flat transient event as it came', () {
      final RealtimeEvent event = RealtimeEvent.fromPayload(
        'conversation:typing',
        {'bookingId': 42, 'userId': 7, 'isTyping': true},
      );
      expect(event.eventId, isEmpty);
      expect(event.bookingId, '42');
      expect(event.data['isTyping'], isTrue);
    });
  });

  test('the session contract carries the call policy and ICE servers', () {
    final RealtimeSession session = RealtimeSession.fromJson(
      realtimeSessionBody(),
    );
    expect(session.handshakeAuthKey, 'token');
    expect(session.calls.enabled, isTrue);
    expect(session.calls.allowsCallDuring('en_route'), isTrue);
    expect(session.calls.allowsCallDuring('pending'), isFalse);
    expect(session.calls.rtcConfiguration['iceServers'], [
      {
        'urls': ['stun:stun.example.test:3478'],
      },
    ]);
  });

  group('RealtimeService', () {
    test('connects with the session and joins booking rooms', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();

      expect(realtime.service.isConnected, isTrue);
      expect(realtime.dio.gets.single.url, 'api/realtime/session');

      realtime.service.subscribeToBooking('42');
      expect(transport.emittedData('booking:subscribe'), [
        {'bookingId': 42},
      ]);
      realtime.service.stop();
    });

    test('a room stays joined until its last watcher leaves', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();

      realtime.service.subscribeToBooking('42');
      realtime.service.subscribeToBooking('42');
      expect(transport.emittedData('booking:subscribe'), hasLength(1));

      realtime.service.unsubscribeFromBooking('42');
      expect(transport.emittedData('booking:unsubscribe'), isEmpty);
      realtime.service.unsubscribeFromBooking('42');
      expect(transport.emittedData('booking:unsubscribe'), hasLength(1));
      realtime.service.stop();
    });

    test('rooms are rejoined after a reconnect, which is announced', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();
      realtime.service.subscribeToBooking('42');

      int reconnects = 0;
      realtime.service.reconnected.listen((_) => reconnects++);

      transport.serverDrops();
      expect(realtime.service.isConnected, isFalse);
      transport.serverConnects();
      await Future<void>.delayed(Duration.zero);

      expect(transport.emittedData('booking:subscribe'), hasLength(2));
      expect(reconnects, 1);
      realtime.service.stop();
    });

    test('a repeated persisted event is delivered once', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();
      final List<RealtimeEvent> received = [];
      realtime.service.events.listen(received.add);

      final Map<String, dynamic> payload = FakeRealtime.envelope({
        'bookingId': '42',
        'status': 'arrived',
      });
      transport.push('booking:updated', payload);
      transport.push('booking:updated', payload);
      transport.push('conversation:typing', {'bookingId': 42, 'isTyping': true});
      transport.push('conversation:typing', {'bookingId': 42, 'isTyping': true});
      await Future<void>.delayed(Duration.zero);

      expect(received.where((e) => e.name == 'booking:updated'), hasLength(1));
      // Transient events carry no id and are never dropped as repeats.
      expect(received.where((e) => e.name == 'conversation:typing'), hasLength(2));
      realtime.service.stop();
    });

    test('a revoked session stops the connection', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();

      transport.push('auth:session_invalid', {'reason': 'revoked'});

      expect(transport.disposed, isTrue);
      expect(realtime.service.status.value, RealtimeStatus.disconnected);
    });

    test('signing in again opens a new connection and keeps the rooms', () async {
      final FakeRealtime realtime = FakeRealtime();
      await realtime.connect();
      realtime.service.subscribeToBooking('42');
      final FakeTransport first = realtime.transport;

      await realtime.service.restart();
      realtime.transport.serverConnects();

      expect(first.disposed, isTrue);
      expect(realtime.transports, hasLength(2));
      expect(realtime.transport.emittedData('booking:subscribe'), [
        {'bookingId': 42},
      ]);
      realtime.service.stop();
    });

    test('a call action resolves with the ack, or null when refused', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();
      transport.acks['call:accept'] = (_) => {'id': 'call-1', 'status': 'accepted'};

      expect(await realtime.service.acceptCall('call-1'), {
        'id': 'call-1',
        'status': 'accepted',
      });

      realtime.service.stop();
      expect(await realtime.service.acceptCall('call-1'), isNull);
    });

    test('conversation rooms are joined by id and rejoined on reconnect',
        () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();

      realtime.service.subscribeToConversation('conv_42');
      realtime.service.subscribeToConversation('conv_42');
      expect(transport.emittedData('conversation:subscribe'), [
        {'conversationId': 'conv_42'},
      ]);

      realtime.service.sendTyping(conversationId: 'conv_42', isTyping: true);
      expect(transport.emittedData('conversation:typing').single, {
        'conversationId': 'conv_42',
        'isTyping': true,
      });

      transport.serverDrops();
      transport.serverConnects();
      expect(transport.emittedData('conversation:subscribe'), hasLength(2));

      realtime.service.unsubscribeFromConversation('conv_42');
      expect(transport.emittedData('conversation:unsubscribe'), isEmpty);
      realtime.service.unsubscribeFromConversation('conv_42');
      expect(transport.emittedData('conversation:unsubscribe'), hasLength(1));
      realtime.service.stop();
    });

    test('a refused action comes back at once, with the reason', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();
      transport.acks['call:initiate'] = (_) => {
        'error': {
          'statusCode': 409,
          'message': 'One of the participants is already in another call',
        },
      };
      transport.acks['call:accept'] = (_) => {
        'statusCode': 410,
        'message': 'Call invitation has expired',
      };

      expect(
        await realtime.service.initiateCall(
          bookingId: '234',
          type: 'voice',
          clientRequestId: 'req-12345',
        ),
        isNull,
      );
      expect(
        realtime.service.lastActionError,
        'One of the participants is already in another call',
      );
      expect(await realtime.service.acceptCall('call-1'), isNull);
      expect(realtime.service.lastActionError, 'Call invitation has expired');
      realtime.service.stop();
    });

    test('an inert service never connects', () async {
      final RealtimeService inert = RealtimeService.inert();
      await inert.start();
      expect(inert.isConnected, isFalse);
    });

    test(
      'resuming reconnects even when the cached status still says connected',
      () async {
        // The exact bug this guards: the OS can suspend the app and kill the
        // socket without this isolate ever running to see `onDisconnect`, so
        // `isConnected` is left reading true for a connection that is really
        // dead. Resume must not trust that flag.
        final FakeRealtime realtime = FakeRealtime();
        final FakeTransport first = await realtime.connect();
        realtime.service.subscribeToBooking('42');
        expect(realtime.service.isConnected, isTrue);

        int reconnects = 0;
        realtime.service.reconnected.listen((_) => reconnects++);

        // No serverDrops() here — the old transport never fires onDisconnect,
        // exactly as it would not while the isolate is suspended.
        realtime.service.debugResume();
        expect(realtime.service.isConnected, isFalse);
        // Opening the fresh transport awaits the access token and the session
        // contract before it exists.
        await Future<void>.delayed(Duration.zero);

        // A fresh transport is opened and rooms are rejoined on it, not the
        // stale one.
        expect(realtime.transports, hasLength(2));
        final FakeTransport second = realtime.transport;
        expect(second, isNot(same(first)));
        expect(first.disposed, isTrue);

        second.serverConnects();
        await Future<void>.delayed(Duration.zero);
        expect(realtime.service.isConnected, isTrue);
        expect(second.emittedData('booking:subscribe'), [
          {'bookingId': 42},
        ]);
        // Screens are told to refetch once the replacement is actually up.
        expect(reconnects, 1);

        realtime.service.stop();
      },
    );

    test('a socket the server closed is reopened by the app itself', () async {
      // Socket.IO never retries an `io server disconnect`, which is how the
      // backend refuses a token or kicks a connection.
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport first = await realtime.connect();
      realtime.service.subscribeToBooking('42');
      realtime.service.subscribeToSupportTicket('7');
      int reconnects = 0;
      realtime.service.reconnected.listen((_) => reconnects++);

      first.serverKicks();
      expect(realtime.service.isConnected, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(realtime.transports, hasLength(2));
      expect(first.disposed, isTrue);
      realtime.transport.serverConnects();
      await Future<void>.delayed(Duration.zero);
      expect(realtime.service.isConnected, isTrue);
      expect(realtime.transport.emittedData('booking:subscribe'), [
        {'bookingId': 42},
      ]);
      expect(realtime.transport.emittedData('support:subscribe'), [
        {'ticketId': 7},
      ]);
      expect(reconnects, 1);
      realtime.service.stop();
    });

    test('a kick straight after connecting keeps retrying', () async {
      final FakeRealtime realtime = FakeRealtime();
      await realtime.connect();
      for (int i = 0; i < 3; i++) {
        realtime.transport.serverKicks();
        await Future<void>.delayed(const Duration(milliseconds: 80));
        realtime.transport.serverConnects();
      }
      expect(realtime.transports, hasLength(4));
      realtime.service.stop();
    });

    test('a network drop is left to Socket.IO to retry', () async {
      final FakeRealtime realtime = FakeRealtime();
      await realtime.connect();
      realtime.transport.serverDrops();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      // Same socket: the library reconnects it, with the rooms rejoined on
      // its connect (covered above).
      expect(realtime.transports, hasLength(1));
      realtime.service.stop();
    });

    test('offline at launch, it keeps trying until the API answers', () async {
      final FakeRealtime realtime = FakeRealtime();
      realtime.dio.stub(
        'api/realtime/session',
        FakeDio.notFound('api/realtime/session', status: 503),
      );
      await realtime.service.start();
      expect(realtime.transports, isEmpty);

      realtime.dio.stub('api/realtime/session', realtimeSessionBody());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(realtime.transports, hasLength(1));
      realtime.transport.serverConnects();
      expect(realtime.service.isConnected, isTrue);
      realtime.service.stop();
    });

    test('a revoked session is not reconnected', () async {
      final FakeRealtime realtime = FakeRealtime();
      final FakeTransport transport = await realtime.connect();
      transport.push('auth:session_invalid', {'reason': 'revoked'});
      transport.serverKicks();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(realtime.transports, hasLength(1));
    });

    test('signing out cancels a pending reconnect', () async {
      final FakeRealtime realtime = FakeRealtime(
        retryBase: const Duration(milliseconds: 20),
      );
      await realtime.connect();
      realtime.transport.serverKicks();
      realtime.service.stop();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(realtime.transports, hasLength(1));
    });

    test('resuming while signed out (guest) does nothing', () async {
      final FakeRealtime realtime = FakeRealtime();
      // Never connected: never signed in.
      realtime.service.debugResume();
      expect(realtime.transports, isEmpty);
    });

    test('a real reconnect the socket already handled is left alone', () async {
      // If `onDisconnect`/`onConnect` fired normally (app stayed alive
      // through a brief network blip), the status is trustworthy and a
      // resume that follows should not need to be told anything went wrong
      // — but it still safely forces a fresh connection either way.
      final FakeRealtime realtime = FakeRealtime();
      await realtime.connect();
      expect(realtime.service.isConnected, isTrue);

      realtime.service.debugResume();
      await Future<void>.delayed(Duration.zero);
      realtime.transport.serverConnects();
      await Future<void>.delayed(Duration.zero);

      expect(realtime.service.isConnected, isTrue);
      realtime.service.stop();
    });
  });
}
