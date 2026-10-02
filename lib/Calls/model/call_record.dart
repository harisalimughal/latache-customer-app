import 'package:flutter/foundation.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One past call on a booking, from `GET /api/conversations/:bookingId/calls`.
///
/// Slimmer than [Call]: the history only says what happened, not who to ring
/// back, so it carries no party details.
@immutable
class CallRecord {
  const CallRecord({
    required this.id,
    required this.type,
    required this.status,
    required this.isInitiator,
    required this.createdAt,
    this.durationSeconds = 0,
  });

  final String id;
  final CallType type;
  final CallStatus status;

  /// Whether this customer placed the call, rather than received it.
  final bool isInitiator;
  final DateTime createdAt;

  /// Talking time; zero for a call nobody answered.
  final int durationSeconds;

  bool get isVideo => type == CallType.video;

  Duration get duration => Duration(seconds: durationSeconds);

  /// "8:06" — minutes and seconds, which reads the same in every language.
  String get durationLabel {
    final int minutes = durationSeconds ~/ 60;
    final String seconds = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  factory CallRecord.fromJson(Map<String, dynamic> json) => CallRecord(
    id: asText(json['id']),
    type: CallType.parse(asText(json['type'])),
    status: CallStatus.parse(asText(json['status'])),
    isInitiator: json['isInitiator'] == true,
    durationSeconds: asInt(json['durationSeconds']),
    createdAt:
        DateTime.tryParse(asText(json['createdAt']))?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}
