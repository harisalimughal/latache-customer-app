import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/realtime/realtime_transport.dart';
import 'package:latache/services/realtime_api_service.dart';

import 'fake_dio.dart';

/// `GET /api/realtime/session`, trimmed to what the app reads.
Map<String, dynamic> realtimeSessionBody({bool callsEnabled = true}) => {
  'enabled': true,
  'namespace': '/realtime',
  'path': '/socket.io',
  'transports': ['websocket'],
  'authentication': {'handshakeAuthKey': 'token'},
  'identity': {'userId': '12', 'role': 'customer'},
  'delivery': {
    'transientEvents': ['conversation:typing', 'call:offer'],
  },
  'calls': {
    'enabled': callsEnabled,
    'supportedTypes': ['voice', 'video'],
    'ringTimeoutSeconds': 45,
    'allowedBookingStatuses': ['confirmed', 'en_route', 'arrived', 'in_progress'],
    'iceConfiguration': {
      'iceServers': [
        {'urls': ['stun:stun.example.test:3478']},
      ],
    },
  },
};

/// A socket that records what was emitted and lets a test play the server.
class FakeTransport implements RealtimeTransport {
  final List<({String event, Object? data})> emitted = [];
  final Map<String, void Function(Object?)> _handlers = {};
  void Function()? _onConnect;
  void Function(String reason)? _onDisconnect;
  bool connected = false;
  bool disposed = false;

  /// What an `emitWithAck` answers with, per event. A missing entry never
  /// answers, the way a refused call does.
  final Map<String, Object? Function(Object? data)> acks = {};

  @override
  void onConnect(void Function() handler) => _onConnect = handler;

  @override
  void onDisconnect(void Function(String reason) handler) =>
      _onDisconnect = handler;

  @override
  void onConnectError(void Function(Object? error) handler) {}

  @override
  void on(String event, void Function(Object? payload) handler) =>
      _handlers[event] = handler;

  @override
  void connect() {}

  @override
  void emit(String event, Object? data) => emitted.add((event: event, data: data));

  @override
  Future<Object?> emitWithAck(String event, Object? data) async {
    emitted.add((event: event, data: data));
    final Object? Function(Object?)? ack = acks[event];
    if (ack == null) return Future<Object?>.delayed(const Duration(days: 1));
    return ack(data);
  }

  @override
  void dispose() => disposed = true;

  void serverConnects() {
    connected = true;
    _onConnect?.call();
  }

  /// The network went: Socket.IO retries this on its own.
  void serverDrops() {
    connected = false;
    _onDisconnect?.call('transport close');
  }

  /// The server closed the socket itself — a refused token, say. Socket.IO
  /// never retries this one.
  void serverKicks() {
    connected = false;
    _onDisconnect?.call('io server disconnect');
  }

  void push(String event, Object? payload) => _handlers[event]?.call(payload);

  List<Object?> emittedData(String event) => [
    for (final e in emitted)
      if (e.event == event) e.data,
  ];
}

/// A realtime service wired to [FakeTransport]s, signed in with a token.
class FakeRealtime {
  FakeRealtime({
    Map<String, dynamic>? session,
    Duration retryBase = const Duration(milliseconds: 5),
  }) {
    dio.stub('api/realtime/session', session ?? realtimeSessionBody());
    service = RealtimeService(
      api: RealtimeApiService(dio),
      retryBase: retryBase,
      accessToken: () async => 'member-token',
      transport: (RealtimeSession session, String token) {
        final FakeTransport transport = FakeTransport();
        transports.add(transport);
        return transport;
      },
    );
  }

  final FakeDio dio = FakeDio();
  final List<FakeTransport> transports = [];
  late final RealtimeService service;

  FakeTransport get transport => transports.last;

  /// Starts the service and completes the handshake.
  Future<FakeTransport> connect() async {
    await service.start();
    transport.serverConnects();
    return transport;
  }

  /// A persisted event, in the envelope the outbox sends.
  static Map<String, dynamic> envelope(
    Map<String, dynamic> data, {
    String eventId = 'evt-1',
  }) => {
    'eventId': eventId,
    'occurredAt': '2026-09-17T10:00:00.000Z',
    'data': data,
  };
}
