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
    this.deviceName = '',
    this.isCurrent = false,
    this.ipAddress = '',
    this.city = '',
    this.country = '',
    this.lastUsedAt,
    this.createdAt,
  });

  final String id;

  /// The label the app sent at login — "Latache app on iOS" — or whatever the
  /// browser or client called itself.
  final String device;

  /// The phone's model and OS ("Samsung SM-A546E · Android 14") from newer
  /// servers; empty from older ones.
  final String deviceName;

  /// This is the device that asked for the list.
  final bool isCurrent;
  final String ipAddress;

  /// Where the sign-in came from, worked out by the server from the IP.
  final String city;
  final String country;
  final DateTime? lastUsedAt;
  final DateTime? createdAt;

  /// "Casablanca, Morocco"; whichever part is known; empty when neither is.
  String get location =>
      [city, country].where((String p) => p.trim().isNotEmpty).join(', ');

  /// What to call the device: its model when known, else the login label.
  String get title => deviceName.isNotEmpty ? deviceName : device;

  /// When it was last in use, falling back to when it was opened.
  DateTime? get lastActive => lastUsedAt ?? createdAt;

  factory AccountSession.fromJson(Map<String, dynamic> json) => AccountSession(
    id: asText(json['id']),
    device: asText(json['device']),
    deviceName: asText(json['deviceName']),
    isCurrent: json['isCurrent'] == true,
    ipAddress: asText(json['ipAddress']),
    city: asText(json['city']),
    country: asText(json['country']),
    lastUsedAt: DateTime.tryParse(asText(json['lastUsedAt']))?.toLocal(),
    createdAt: DateTime.tryParse(asText(json['createdAt']))?.toLocal(),
  );
}
