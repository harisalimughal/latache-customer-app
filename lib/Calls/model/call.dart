import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Calls are one to one, voice or video, between the two people on a booking.
enum CallType {
  voice,
  video;

  String get apiValue => name;

  static CallType parse(String value) =>
      value == 'video' ? CallType.video : CallType.voice;
}

/// Where a call has got to. [failed] is the app's own — the server never
/// sends it — for a call that could not connect on this device.
enum CallStatus {
  ringing,
  accepted,
  rejected,
  cancelled,
  missed,
  ended,
  failed;

  bool get isOver => this != ringing && this != accepted;
  bool get isLive => this == accepted;

  static CallStatus parse(String value) => CallStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => CallStatus.ringing,
  );
}

/// The other person on a call.
@immutable
class CallParty {
  const CallParty({this.id = '', this.name = '', this.avatar = ''});

  final String id;
  final String name;
  final String avatar;

  String get firstName {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '' : trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static CallParty read(Object? value) {
    if (value is! Map) return const CallParty();
    return CallParty(
      id: asText(value['id']),
      name: asText(value['name']),
      avatar: asText(value['avatar']),
    );
  }
}

/// One call, from a socket acknowledgement, a `call:incoming` / `call:state`
/// push, or `GET /api/conversations/:bookingId/calls/:callId`.
///
/// The ack and REST shapes name the other party (`otherParty`,
/// `isInitiator`); the pushes name both (`initiator`, `recipient`), so
/// [otherPartyFor] picks the right one given who is looking.
@immutable
class Call {
  const Call({
    required this.id,
    this.bookingId = '',
    this.type = CallType.voice,
    this.status = CallStatus.ringing,
    this.initiatorId = '',
    this.recipientId = '',
    this.initiator = const CallParty(),
    this.recipient = const CallParty(),
    this.otherParty,
    this.serviceName = '',
    this.expiresAt,
    this.answeredAt,
    this.endReason = '',
  });

  final String id;
  final String bookingId;
  final CallType type;
  final CallStatus status;
  final String initiatorId;
  final String recipientId;
  final CallParty initiator;
  final CallParty recipient;

  /// Set on the ack and REST shapes.
  final CallParty? otherParty;
  final String serviceName;
  final DateTime? expiresAt;
  final DateTime? answeredAt;
  final String endReason;

  bool get isVideo => type == CallType.video;

  /// The person on the other end, for the user with [myUserId].
  CallParty otherPartyFor(String myUserId) {
    if (otherParty != null && otherParty!.name.isNotEmpty) return otherParty!;
    if (myUserId.isNotEmpty && initiatorId == myUserId) return recipient;
    return initiator;
  }

  /// How long an unanswered call keeps ringing.
  Duration ringTimeLeftAt(DateTime now) {
    final DateTime? expires = expiresAt;
    if (expires == null) return Duration.zero;
    final Duration left = expires.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  factory Call.fromJson(Map<String, dynamic> json) {
    final Object? service = json['service'];
    return Call(
      id: asText(json['id']),
      bookingId: asText(json['bookingId']),
      type: CallType.parse(asText(json['type'])),
      status: CallStatus.parse(asText(json['status'])),
      initiatorId: asText(json['initiatorId']),
      recipientId: asText(json['recipientId']),
      initiator: CallParty.read(json['initiator']),
      recipient: CallParty.read(json['recipient']),
      otherParty: json['otherParty'] is Map
          ? CallParty.read(json['otherParty'])
          : null,
      serviceName: service is Map ? asText(service['name']) : '',
      expiresAt: DateTime.tryParse(asText(json['expiresAt']))?.toLocal(),
      answeredAt: DateTime.tryParse(asText(json['answeredAt']))?.toLocal(),
      endReason: asText(json['endReason']),
    );
  }
}
