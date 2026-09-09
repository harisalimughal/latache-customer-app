import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/core/app_config.dart';

/// Thrown when the device fix cannot be taken, carrying a message that is
/// already fit to show the user.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything the location picker needs from the outside world: Google's
/// address search, the device's own position, and the reverse lookup that
/// turns that position into a street address.
///
/// This uses the **Places API (New)** for search — Google no longer enables the
/// legacy `maps/api/place/*` endpoints on new projects — and the Geocoding API
/// for the reverse lookup. Both must be enabled on the key.
class LocationService {
  LocationService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _placesBase = 'https://places.googleapis.com/v1';
  static const String _geocodeUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';

  bool get isConfigured => AppConfig.hasGoogleMapsKey;

  /// Address suggestions for what the user has typed.
  ///
  /// [sessionToken] groups the keystrokes of one search with the detail lookup
  /// that follows, which is how Google bills a search as a single session
  /// instead of one request per character.
  Future<List<UserLocation>> searchPlaces(
    String query, {
    required String sessionToken,
  }) async {
    if (!isConfigured || query.trim().length < 3) return const [];

    final Response<dynamic> response = await _dio.post<dynamic>(
      '$_placesBase/places:autocomplete',
      data: {'input': query.trim(), 'sessionToken': sessionToken},
      options: Options(
        headers: {
          'X-Goog-Api-Key': AppConfig.googleMapsApiKey,
          'Content-Type': 'application/json',
        },
      ),
    );

    final Object? suggestions = (response.data is Map)
        ? (response.data as Map)['suggestions']
        : null;
    if (suggestions is! List) return const [];

    return suggestions
        .map(_suggestionToLocation)
        .whereType<UserLocation>()
        .toList(growable: false);
  }

  UserLocation? _suggestionToLocation(Object? suggestion) {
    if (suggestion is! Map) return null;
    final Object? prediction = suggestion['placePrediction'];
    if (prediction is! Map) return null;

    final String placeId = (prediction['placeId'] ?? '').toString();
    final String main = _text(prediction['structuredFormat'] is Map
        ? (prediction['structuredFormat'] as Map)['mainText']
        : null);
    final String secondary = _text(prediction['structuredFormat'] is Map
        ? (prediction['structuredFormat'] as Map)['secondaryText']
        : null);
    final String full = _text(prediction['text']);

    if (placeId.isEmpty && full.isEmpty) return null;
    return UserLocation(
      label: main.isEmpty ? full : main,
      // The secondary line is the city/country; joined here so the saved
      // address is the whole thing rather than just the building name.
      address: full.isEmpty
          ? [main, secondary].where((s) => s.isNotEmpty).join(', ')
          : full,
      placeId: placeId,
    );
  }

  String _text(Object? node) {
    if (node is Map) return (node['text'] ?? '').toString();
    return (node ?? '').toString();
  }

  /// Fills in the coordinates for a suggestion the user tapped. Returns the
  /// original [place] unchanged if the lookup fails — a location without a
  /// pin is still usable as an address.
  Future<UserLocation> resolvePlace(UserLocation place) async {
    if (!isConfigured || place.placeId.isEmpty) return place;
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '$_placesBase/places/${place.placeId}',
        options: Options(
          headers: {
            'X-Goog-Api-Key': AppConfig.googleMapsApiKey,
            'X-Goog-FieldMask': 'formattedAddress,location,displayName',
          },
        ),
      );
      final Object? data = response.data;
      if (data is! Map) return place;

      final Object? location = data['location'];
      return place.copyWith(
        address: (data['formattedAddress'] ?? place.address).toString(),
        latitude: location is Map
            ? double.tryParse('${location['latitude']}')
            : null,
        longitude: location is Map
            ? double.tryParse('${location['longitude']}')
            : null,
      );
    } catch (e) {
      log(e.toString(), name: 'resolvePlace | catch | LocationService');
      return place;
    }
  }

  /// The device's current position, already turned into an address.
  ///
  /// Throws [LocationUnavailable] with a user-facing message when the service
  /// is off or permission is refused, so the caller can show it as-is.
  Future<UserLocation> currentLocation() async {
    final Position position = await _devicePosition();
    final String address = await _reverseGeocode(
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
      throw const LocationUnavailable(
        'Turn on location services to use your current location',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationUnavailable('Location permission was denied');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable(
        'Location is blocked for Latache. Enable it in Settings to continue.',
      );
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

  /// The short name for a device location: the first part of the street
  /// address ("Dubai Marina" out of "Dubai Marina, Dubai, UAE").
  ///
  /// [_reverseGeocode] falls back to bare coordinates when there is no Maps
  /// key or the lookup fails, and splitting *those* on the comma yields a lone
  /// latitude — "33.56543" — which is no kind of name for a place and reads as
  /// a bug once it is saved as an address. Anything without a letter in it is
  /// not a name, so it gets the generic one instead.
  @visibleForTesting
  static String labelFor(String address) {
    final String first = address.split(',').first.trim();
    return RegExp(r'[A-Za-z]').hasMatch(first) ? first : 'Current location';
  }

  /// Coordinates to a street address. Falls back to the raw coordinates rather
  /// than failing — the user still gets a usable, if ugly, location.
  Future<String> _reverseGeocode(double latitude, double longitude) async {
    if (!isConfigured) {
      return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
    }
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        _geocodeUrl,
        queryParameters: {
          'latlng': '$latitude,$longitude',
          'key': AppConfig.googleMapsApiKey,
        },
      );
      final Object? data = response.data;
      final Object? results = data is Map ? data['results'] : null;
      if (results is List && results.isNotEmpty && results.first is Map) {
        final String address =
            ((results.first as Map)['formatted_address'] ?? '').toString();
        if (address.isNotEmpty) return address;
      }
    } catch (e) {
      log(e.toString(), name: '_reverseGeocode | catch | LocationService');
    }
    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
  }
}
