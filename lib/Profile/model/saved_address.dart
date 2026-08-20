import 'package:flutter/material.dart';
import 'package:latache/Home/model/user_location.dart';

/// What kind of place an address is. Drives the icon on the row, which is how
/// the user picks "Home" out of the list without reading it.
enum AddressKind { home, office, other }

extension AddressKindX on AddressKind {
  IconData get icon => switch (this) {
    AddressKind.home => Icons.home_outlined,
    AddressKind.office => Icons.work_outline_rounded,
    AddressKind.other => Icons.place_outlined,
  };

  String get defaultLabel => switch (this) {
    AddressKind.home => 'Home',
    AddressKind.office => 'Office',
    AddressKind.other => 'Other',
  };
}

/// One entry in "Saved Addresses".
///
/// These are the places a booking can be sent to. The one marked [isDefault]
/// is also what seeds the app-wide service location, so choosing a default
/// here is the same act as setting where the tasker search happens.
@immutable
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.kind,
    required this.label,
    required this.address,
    this.city = '',
    this.isDefault = false,
  });

  final String id;
  final AddressKind kind;
  final String label;
  final String address;
  final String city;
  final bool isDefault;

  /// Address and city on one line, for the summary rows that have no room for
  /// the two-line treatment the list uses.
  String get fullAddress => city.isEmpty ? address : '$address, $city';

  /// Hands this address to the booking flow and the tasker search, which both
  /// speak [UserLocation] rather than the profile's own shape.
  UserLocation toUserLocation() =>
      UserLocation(label: label, address: fullAddress);

  SavedAddress copyWith({
    AddressKind? kind,
    String? label,
    String? address,
    String? city,
    bool? isDefault,
  }) => SavedAddress(
    id: id,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    address: address ?? this.address,
    city: city ?? this.city,
    isDefault: isDefault ?? this.isDefault,
  );

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
    id: (json['id'] ?? '').toString(),
    kind: AddressKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => AddressKind.other,
    ),
    label: (json['label'] ?? '').toString(),
    address: (json['address'] ?? '').toString(),
    city: (json['city'] ?? '').toString(),
    isDefault: json['is_default'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'label': label,
    'address': address,
    'city': city,
    'is_default': isDefault,
  };
}
