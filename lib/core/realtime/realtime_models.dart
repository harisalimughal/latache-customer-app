import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Events the app emits on the `/realtime` namespace.
///
/// Writes still go through REST — these only join rooms, report typing and
/// run the call signalling, which is all the socket accepts.
class RealtimeClientEvent {
  RealtimeClientEvent._();

  static const String bookingSubscribe = 'booking:subscribe';
  static const String bookingUnsubscribe = 'booking:unsubscribe';
  static const String conversationSubscribe = 'conversation:subscribe';
  static const String conversationUnsubscribe = 'conversation:unsubscribe';
  static const String conversationTyping = 'conversation:typing';
  static const String callInitiate = 'call:initiate';
  static const String callAccept = 'call:accept';
  static const String callReject = 'call:reject';
  static const String callCancel = 'call:cancel';
  static const String callEnd = 'call:end';
  static const String callOffer = 'call:offer';
  static const String callAnswer = 'call:answer';
  static const String callIceCandidate = 'call:ice_candidate';
  static const String callMediaState = 'call:media_state';
  static const String supportSubscribe = 'support:subscribe';
  static const String supportUnsubscribe = 'support:unsubscribe';
  static const String supportTyping = 'support:typing';
}

/// Events the server pushes that the customer app acts on.
class RealtimeServerEvent {
  RealtimeServerEvent._();

  static const String notificationCreated = 'notification:created';
  static const String notificationRead = 'notification:read';
  static const String notificationsReadAll = 'notifications:read_all';
  static const String conversationMessage = 'conversation:message';
  static const String conversationRead = 'conversation:read';
  static const String conversationTyping = 'conversation:typing';
  static const String bookingUpdated = 'booking:updated';
  static const String bookingLocation = 'booking:location';
  static const String bookingTimer = 'booking:timer';
  static const String callIncoming = 'call:incoming';
  static const String callState = 'call:state';
  static const String callOffer = 'call:offer';
  static const String callAnswer = 'call:answer';
  static const String callIceCandidate = 'call:ice_candidate';
  static const String callMediaState = 'call:media_state';
  static const String callError = 'call:error';
  static const String presenceOnline = 'presence:online';
  static const String presenceOffline = 'presence:offline';
  static const String supportMessage = 'support:message';
  static const String supportTicketUpdated = 'support:ticket_updated';
  static const String supportRead = 'support:read';
  static const String supportTyping = 'support:typing';
  static const String authSessionInvalid = 'auth:session_invalid';
  static const String realtimeError = 'realtime:error';

  /// Listened for on every connection.
  static const List<String> all = [
    notificationCreated,
    notificationRead,
    notificationsReadAll,
    conversationMessage,
    conversationRead,
    conversationTyping,
    bookingUpdated,
    bookingLocation,
    bookingTimer,
    callIncoming,
    callState,
    callOffer,
    callAnswer,
    callIceCandidate,
    callMediaState,
    callError,
    presenceOnline,
    presenceOffline,
    supportMessage,
    supportTicketUpdated,
    supportRead,
    supportTyping,
    authSessionInvalid,
    realtimeError,
  ];

  /// Never persisted, so never carry an `eventId` and are never de-duplicated.
  static const List<String> transient = [
    conversationTyping,
    supportTyping,
    callOffer,
    callAnswer,
    callIceCandidate,
    callMediaState,
    callError,
    presenceOnline,
    presenceOffline,
    realtimeError,
  ];
}

/// One push from the server.
///
/// Persisted events arrive in an envelope — `{eventId, occurredAt, data}` —
/// and transient ones flat; [RealtimeEvent.fromPayload] reads both into the
/// same shape, so a listener never has to know which kind it got.
@immutable
class RealtimeEvent {
  const RealtimeEvent({
    required this.name,
    this.data = const {},
    this.eventId = '',
    this.occurredAt,
  });

  final String name;
  final Map<String, dynamic> data;

  /// Empty for a transient event. Delivery of the persisted ones is
  /// at-least-once, and this is what repeats are recognised by.
  final String eventId;
  final DateTime? occurredAt;

  factory RealtimeEvent.fromPayload(String name, Object? payload) {
    final Map<String, dynamic> body = payload is Map
        ? Map<String, dynamic>.from(payload)
        : const {};
    final Object? inner = body['data'];
    final bool enveloped = body.containsKey('eventId') && inner is Map;
    return RealtimeEvent(
      name: name,
      data: enveloped ? Map<String, dynamic>.from(inner) : body,
      eventId: enveloped ? asText(body['eventId']) : '',
      occurredAt: enveloped
          ? DateTime.tryParse(asText(body['occurredAt']))?.toLocal()
          : null,
    );
  }

  /// Booking, timer, location and call events all name the booking they
  /// belong to — as a string or a number depending on the event.
  String get bookingId => asText(data['bookingId']);

  /// Chat events name the conversation instead: chat is scoped to the pair,
  /// not to a booking.
  String get conversationId => asText(data['conversationId']);

  /// The support ticket a `support:*` push is about — its numeric id.
  String get ticketId => asText(data['ticketId']);

  /// `booking:updated`'s own word for what changed: `tasker_confirmed`,
  /// `navigation_started`, `reschedule_proposed`…
  String get reason => asText(data['reason']);

  bool get isCall => name.startsWith('call:');
}

/// `GET /api/realtime/session` — how to connect, and what calls may do.
@immutable
class RealtimeSession {
  const RealtimeSession({
    this.enabled = true,
    this.namespace = '/realtime',
    this.path = '/socket.io',
    this.transports = const ['websocket'],
    this.handshakeAuthKey = 'token',
    this.userId = '',
    this.role = '',
    this.calls = const RealtimeCallPolicy(),
  });

  final bool enabled;
  final String namespace;
  final String path;
  final List<String> transports;

  /// The key the access token travels under in the handshake `auth` map.
  final String handshakeAuthKey;
  final String userId;
  final String role;
  final RealtimeCallPolicy calls;

  factory RealtimeSession.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> auth = _map(json['authentication']);
    final Map<String, dynamic> identity = _map(json['identity']);
    final List<String> transports = asStringList(json['transports']);
    return RealtimeSession(
      enabled: json['enabled'] != false,
      namespace: _text(json['namespace'], '/realtime'),
      path: _text(json['path'], '/socket.io'),
      transports: transports.isEmpty ? const ['websocket'] : transports,
      handshakeAuthKey: _text(auth['handshakeAuthKey'], 'token'),
      userId: asText(identity['userId']),
      role: asText(identity['role']),
      calls: RealtimeCallPolicy.fromJson(_map(json['calls'])),
    );
  }
}

/// The session's `calls` block.
@immutable
class RealtimeCallPolicy {
  const RealtimeCallPolicy({
    this.enabled = false,
    this.supportedTypes = const [],
    this.ringTimeoutSeconds = 45,
    this.allowedBookingStatuses = const [
      'confirmed',
      'en_route',
      'arrived',
      'in_progress',
    ],
    this.iceServers = const [],
  });

  final bool enabled;
  final List<String> supportedTypes;
  final int ringTimeoutSeconds;

  /// Calls are only possible while the booking is in one of these states —
  /// a request nobody has accepted, or a finished job, cannot be called about.
  final List<String> allowedBookingStatuses;

  /// STUN/TURN servers, already in the shape a peer connection takes.
  final List<Map<String, dynamic>> iceServers;

  factory RealtimeCallPolicy.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> ice = _map(json['iceConfiguration']);
    final Object? servers = ice['iceServers'];
    final List<String> allowed = asStringList(json['allowedBookingStatuses']);
    return RealtimeCallPolicy(
      enabled: json['enabled'] == true,
      supportedTypes: asStringList(json['supportedTypes']),
      ringTimeoutSeconds: asInt(json['ringTimeoutSeconds'], fallback: 45),
      allowedBookingStatuses: allowed.isEmpty
          ? const ['confirmed', 'en_route', 'arrived', 'in_progress']
          : allowed,
      iceServers: [
        if (servers is List)
          for (final Object? server in servers)
            if (server is Map) Map<String, dynamic>.from(server),
      ],
    );
  }

  bool allowsCallDuring(String bookingStatus) =>
      enabled && allowedBookingStatuses.contains(bookingStatus);

  bool supports(String type) =>
      supportedTypes.isEmpty || supportedTypes.contains(type);

  /// What `createPeerConnection` is given. A public STUN server stands in when
  /// the API configured none, so two phones on open networks still connect.
  Map<String, dynamic> get rtcConfiguration => {
    'iceServers': iceServers.isEmpty
        ? [
            {'urls': 'stun:stun.l.google.com:19302'},
          ]
        : iceServers,
    'sdpSemantics': 'unified-plan',
  };
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String _text(Object? value, String fallback) {
  final String text = asText(value);
  return text.isEmpty ? fallback : text;
}
