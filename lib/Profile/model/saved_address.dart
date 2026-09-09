import 'package:flutter/material.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What kind of place an address is. Drives the icon on the row, which is how
/// the user picks "Home" out of the list without reading it.
///
/// The API has no such field — it stores a free-text `label` — so the kind is
/// inferred from that label rather than round-tripped. Nothing is lost: the
/// icon is decoration, and the label is what the server is authoritative on.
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

  /// Guesses the kind from what the place is called, so a place named "Office"
  /// gets the briefcase without the user picking an icon.
  static AddressKind forLabel(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('home') || lower.contains('house')) {
      return AddressKind.home;
    }
    if (lower.contains('office') || lower.contains('work')) {
      return AddressKind.office;
    }
    return AddressKind.other;
  }
}

/// One entry in "Saved Addresses" — a row of `GET /api/addresses`.
///
/// These are the places a booking can be sent to. The one marked [isDefault]
/// is also what seeds the app-wide service location, so choosing a default
/// here is the same act as setting where the tasker search happens.
@immutable
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.address,
    this.city = '',
    this.area = '',
    this.latitude,
    this.longitude,
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String label;

  /// The street line — "Al-Malqa District, Building 42".
  final String address;

  final String city;
  final String area;

  /// Null when the backend stored the address without a pin. The tasker search
  /// needs coordinates, so an address without them falls back to the app's
  /// default centre rather than searching nowhere.
  final double? latitude;
  final double? longitude;

  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The icon this row shows, inferred from the label.
  AddressKind get kind => AddressKindX.forLabel(label);

  /// Address and city on one line, for the summary rows that have no room for
  /// the two-line treatment the list uses.
  String get fullAddress => city.isEmpty ? address : '$address, $city';

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Whether [location] is this address — i.e. whether the app-wide service
  /// location is pointing here.
  ///
  /// Matched on the printed address rather than an id, because [UserLocation]
  /// carries none: it is the shape the picker and the device fix produce too,
  /// and neither knows anything about an address book.
  bool matches(UserLocation? location) {
    if (location == null) return false;
    final String theirs = location.displayAddress.trim().toLowerCase();
    if (theirs.isEmpty) return false;
    return theirs == fullAddress.trim().toLowerCase() ||
        theirs == address.trim().toLowerCase();
  }

  /// Hands this address to the booking flow and the tasker search, which both
  /// speak [UserLocation] rather than the profile's own shape.
  UserLocation toUserLocation() => UserLocation(
    label: label,
    address: fullAddress,
    latitude: latitude,
    longitude: longitude,
  );

  SavedAddress copyWith({
    String? label,
    String? address,
    String? city,
    String? area,
    double? latitude,
    double? longitude,
    bool? isDefault,
    DateTime? updatedAt,
  }) => SavedAddress(
    id: id,
    label: label ?? this.label,
    address: address ?? this.address,
    city: city ?? this.city,
    area: area ?? this.area,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    final String label = asText(json['label']);
    return SavedAddress(
      id: asText(json['id']),
      // A row saved without a label still has to name itself on the card, so
      // it borrows the kind's own word rather than rendering blank.
      label: label.isEmpty ? AddressKindX.forLabel(label).defaultLabel : label,
      address: asText(json['address']),
      city: asText(json['city']),
      area: asText(json['area']),
      latitude: _coordinate(json['latitude']),
      longitude: _coordinate(json['longitude']),
      isDefault: json['isDefault'] == true,
      createdAt: DateTime.tryParse(asText(json['createdAt']))?.toLocal(),
      updatedAt: DateTime.tryParse(asText(json['updatedAt']))?.toLocal(),
    );
  }

  /// Coordinates stay null when absent rather than collapsing to 0/0, which is
  /// a real place in the Atlantic and would send the search there.
  static double? _coordinate(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
