import 'package:latache/core/locale/app_text.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/services/geocoding/geocoder.dart';
import 'package:latache/services/geocoding/photon_geocoder.dart';

/// Thrown when the device fix cannot be taken, carrying a message that is
/// already fit to show the user.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything the location picker needs from the outside world: address
/// search, the device's own position, and the reverse lookup that turns that
/// position into a street address.
///
/// The device fix lives here; the address lookups belong to a [Geocoder]. The
/// default is [PhotonGeocoder], which is free and needs no key. To go back to
/// Google — once the Cloud project has billing enabled and both Places API
/// (New) and the Geocoding API turned on — construct the picker's view model
/// with `LocationService(geocoder: GoogleGeocoder())`.
class LocationService {
  LocationService({Geocoder? geocoder})
    : _geocoder = geocoder ?? PhotonGeocoder();

  final Geocoder _geocoder;

  bool get isConfigured => _geocoder.isConfigured;

  /// Address suggestions for what the user has typed.
  Future<List<UserLocation>> searchPlaces(String query) =>
      _geocoder.searchPlaces(query);

  /// Fills in whatever a tapped suggestion was missing, coordinates chiefly.
  Future<UserLocation> resolvePlace(UserLocation place) =>
      _geocoder.resolvePlace(place);

  /// The device's current position, already turned into an address.
  ///
  /// Throws [LocationUnavailable] with a user-facing message when the service
  /// is off or permission is refused, so the caller can show it as-is.
  Future<UserLocation> currentLocation() async {
    final Position position = await _devicePosition();
    final String address = await _addressFor(
      position.latitude,
      position.longitude,
    );
    return UserLocation(
      label: labelFor(address),
      address: address,
      latitude: position.latitude,
      longitude: position.longitude,
      fromDevice: true,
    );
  }

  Future<Position> _devicePosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationUnavailable(appText.errTurnOnLocation);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationUnavailable(appText.errLocationDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationUnavailable(appText.errLocationBlocked);
    }

    // Bounded so a device that never gets a fix cannot hold the picker in its
    // loading state indefinitely.
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// The place at [latitude], [longitude] — a spot the customer pinned on the
  /// map — turned into an address the same way as the device position.
  Future<UserLocation> locationAt(double latitude, double longitude) async {
    final String address = await _addressFor(latitude, longitude);
    return UserLocation(
      label: labelFor(address, fallback: appText.locationMapPinned),
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// The short name for a device location: the first part of the street
  /// address ("Dubai Marina" out of "Dubai Marina, Dubai, UAE").
  ///
  /// [_addressFor] falls back to bare coordinates when the reverse lookup
  /// cannot answer, and splitting *those* on the comma yields a lone
  /// latitude — "33.56543" — which is no kind of name for a place and reads as
  /// a bug once it is saved as an address. Anything without a letter in it is
  /// not a name, so it gets the generic one instead.
  @visibleForTesting
  static String labelFor(String address, {String? fallback}) {
    final String first = address.split(',').first.trim();
    return RegExp(r'[A-Za-z]').hasMatch(first)
        ? first
        : fallback ?? appText.uiCurrentLocation;
  }

  /// Coordinates to a street address. Falls back to the raw coordinates rather
  /// than failing — the user still gets a usable, if ugly, location.
  Future<String> _addressFor(double latitude, double longitude) async {
    final String? address = await _geocoder.reverseGeocode(latitude, longitude);
    if (address != null && address.isNotEmpty) return address;
    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
  }
}
