import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One device signed in to the account, from `GET /api/auth/sessions`.
///
/// The list does not say which of them is the device in your hand, so nothing
/// here pretends to know.
@immutable
class AccountSession {
  const AccountSession({
    required this.id,
    this.device = '',
    this.ipAddress = '',
    this.lastUsedAt,
    this.createdAt,
  });

  final String id;

  /// The label the app sent at login — "Latache app on iOS" — or whatever the
  /// browser or client called itself.
  final String device;
  final String ipAddress;
  final DateTime? lastUsedAt;
  final DateTime? createdAt;

  /// When it was last in use, falling back to when it was opened.
  DateTime? get lastActive => lastUsedAt ?? createdAt;

  factory AccountSession.fromJson(Map<String, dynamic> json) => AccountSession(
    id: asText(json['id']),
    device: asText(json['device']),
    ipAddress: asText(json['ipAddress']),
    lastUsedAt: DateTime.tryParse(asText(json['lastUsedAt']))?.toLocal(),
    createdAt: DateTime.tryParse(asText(json['createdAt']))?.toLocal(),
  );
}
