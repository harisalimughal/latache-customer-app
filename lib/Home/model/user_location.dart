import 'dart:convert';

/// A place the user has chosen to get help at.
///
/// Kept deliberately small: what to print ([label] / [address]) and where it is
/// ([latitude] / [longitude]), which is everything the tasker search and the
/// booking address need.
class UserLocation {
  const UserLocation({
    required this.label,
    required this.address,
    this.placeId = '',
    this.latitude,
    this.longitude,
    this.fromDevice = false,
  });

  /// Short name for the chip in the header ("Dubai Marina").
  final String label;

  /// Full formatted address, used on the booking summary and receipt.
  final String address;

  /// Google place id, empty for a device-derived location.
  final String placeId;

  /// Null until the place has been resolved — a search suggestion carries only
  /// its id and text until the user picks it.
  final double? latitude;
  final double? longitude;

  /// True when this came from "use my current location" rather than search.
  final bool fromDevice;

  bool get hasCoordinates => latitude != null && longitude != null;

  /// What the address fields show. Falls back to the label so a location is
  /// never rendered as an empty line.
  String get displayAddress => address.isEmpty ? label : address;

  UserLocation copyWith({
    String? label,
    String? address,
    double? latitude,
    double? longitude,
  }) => UserLocation(
    label: label ?? this.label,
    address: address ?? this.address,
    placeId: placeId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    fromDevice: fromDevice,
  );

  Map<String, dynamic> toJson() => {
    'label': label,
    'address': address,
    'place_id': placeId,
    'latitude': latitude,
    'longitude': longitude,
    'from_device': fromDevice,
  };

  factory UserLocation.fromJson(Map<String, dynamic> json) => UserLocation(
    label: (json['label'] ?? '').toString(),
    address: (json['address'] ?? '').toString(),
    placeId: (json['place_id'] ?? '').toString(),
    latitude: double.tryParse('${json['latitude']}'),
    longitude: double.tryParse('${json['longitude']}'),
    fromDevice: json['from_device'] == true,
  );

  String encode() => jsonEncode(toJson());

  /// Returns null rather than throwing on a corrupt or outdated stored value —
  /// a bad record just means the picker opens again.
  static UserLocation? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final UserLocation location = UserLocation.fromJson(decoded);
      return location.label.isEmpty && location.address.isEmpty
          ? null
          : location;
    } catch (_) {
      return null;
    }
  }
}
