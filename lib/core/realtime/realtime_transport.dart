import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// The few things [RealtimeService] needs from a Socket.IO connection.
///
/// Behind an interface so the service's own logic — rooms surviving a
/// reconnect, repeats being dropped, acks timing out — can be tested with a
/// fake instead of a server.
abstract class RealtimeTransport {
  void onConnect(void Function() handler);

  /// [reason] is Socket.IO's own: `io server disconnect` (the server closed
  /// it — Socket.IO will not retry), `transport close`, `ping timeout`…
  void onDisconnect(void Function(String reason) handler);
  void onConnectError(void Function(Object? error) handler);
  void on(String event, void Function(Object? payload) handler);
  void connect();
  void emit(String event, Object? data);

  /// Resolves with the server's acknowledgement.
  Future<Object?> emitWithAck(String event, Object? data);
  void dispose();
}

/// Opens a transport for [session], authenticated with [token].
typedef RealtimeTransportFactory = RealtimeTransport Function(
  RealtimeSession session,
  String token,
);

/// The real connection.
class SocketIoTransport implements RealtimeTransport {
  SocketIoTransport(this._socket);

  final io.Socket _socket;

  /// Connects to the namespace the session names, on the API's own host.
  factory SocketIoTransport.open(RealtimeSession session, String token) {
    final String origin = BASE_URL.endsWith('/')
        ? BASE_URL.substring(0, BASE_URL.length - 1)
        : BASE_URL;
    return SocketIoTransport(
      io.io(
        '$origin${session.namespace}',
        io.OptionBuilder()
            .setPath(session.path)
            .setTransports(session.transports)
            .setAuth({session.handshakeAuthKey: token})
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            // A new manager every time: the library caches one per host, and
            // a cached one would reconnect with the previous account's token.
            .enableForceNew()
            .enableReconnection()
            .setReconnectionDelay(2000)
            .setReconnectionDelayMax(15000)
            .disableAutoConnect()
            .build(),
      ),
    );
  }

  @override
  void onConnect(void Function() handler) =>
      _socket.onConnect((_) => handler());

  @override
  void onDisconnect(void Function(String reason) handler) =>
      _socket.onDisconnect((reason) => handler(reason?.toString() ?? ''));

  @override
  void onConnectError(void Function(Object? error) handler) =>
      _socket.onConnectError(handler);

  @override
  void on(String event, void Function(Object? payload) handler) =>
      _socket.on(event, handler);

  @override
  void connect() => _socket.connect();

  @override
  void emit(String event, Object? data) => _socket.emit(event, data);

  @override
  Future<Object?> emitWithAck(String event, Object? data) async =>
      await _socket.emitWithAckAsync(event, data);

  @override
  void dispose() => _socket.dispose();
}
