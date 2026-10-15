import 'dart:developer';
import 'dart:math' show Random;

import 'package:dio/dio.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/core/app_config.dart';
import 'package:latache/services/geocoding/geocoder.dart';

/// Address lookup through Google: the **Places API (New)** for search — the
/// legacy `maps/api/place/*` endpoints are not enabled on new projects — and
/// the Geocoding API for the reverse lookup.
///
/// Not the default. Both APIs must be enabled on the key *and* the Cloud
/// project must have billing turned on, or every call comes back 403; the app
/// ships with [PhotonGeocoder] instead so address search works out of the box.
/// To switch back, build [LocationService] with `GoogleGeocoder()` — see the
/// note there.
///
/// One trap when you do: a key restricted to *Android apps* (package + SHA-1)
/// rejects these calls, because a plain HTTP client sends none of the
/// `X-Android-Package` / `X-Android-Cert` headers that restriction checks for.
/// Restrict such a key by API instead, or put the calls behind your backend.
class GoogleGeocoder implements Geocoder {
  GoogleGeocoder({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _placesBase = 'https://places.googleapis.com/v1';
  static const String _geocodeUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';

  /// Google bills the keystrokes of one search plus the detail lookup that
  /// follows as a single session when they share a token, so the token lives
  /// here — where the billing does — and is renewed once a place is picked.
  String _sessionToken = _newSessionToken();

  @override
  bool get isConfigured => AppConfig.hasGoogleMapsKey;

  @override
  Future<List<UserLocation>> searchPlaces(String query) async {
    if (!isConfigured || query.trim().length < 3) return const [];

    final Response<dynamic> response = await _dio.post<dynamic>(
      '$_placesBase/places:autocomplete',
      data: {'input': query.trim(), 'sessionToken': _sessionToken},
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
    final String main = _text(
      prediction['structuredFormat'] is Map
          ? (prediction['structuredFormat'] as Map)['mainText']
          : null,
    );
    final String secondary = _text(
      prediction['structuredFormat'] is Map
          ? (prediction['structuredFormat'] as Map)['secondaryText']
          : null,
    );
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

  @override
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
      log(e.toString(), name: 'resolvePlace | catch | GoogleGeocoder');
      return place;
    } finally {
      // The session ends with the pick, billed or not.
      _sessionToken = _newSessionToken();
    }
  }

  @override
  Future<String?> reverseGeocode(double latitude, double longitude) async {
    if (!isConfigured) return null;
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
      log(e.toString(), name: 'reverseGeocode | catch | GoogleGeocoder');
    }
    return null;
  }

  static String _newSessionToken() {
    final Random random = Random();
    return List<String>.generate(
      4,
      (_) => random.nextInt(1 << 32).toRadixString(16),
    ).join();
  }
}
