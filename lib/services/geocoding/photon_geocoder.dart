import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/services/geocoding/geocoder.dart';

/// Address search and reverse lookup through [Photon](https://photon.komoot.io),
/// komoot's open search index over OpenStreetMap data.
///
/// Free, keyless and unbilled, which is why it is the default: the Google path
/// needs a Cloud project with billing enabled before it answers anything at
/// all. The trade-offs to know about:
///
///   * OSM coverage is excellent for streets and well-known places and thinner
///     for small businesses, so a search for a shop name may find the street
///     but not the unit.
///   * There is no place id and no billing session — a suggestion already
///     carries its coordinates, so [resolvePlace] has nothing left to do.
///   * The public instance is a shared courtesy service with no SLA. The
///     picker's debounce keeps traffic to roughly one request per settled
///     search, which is the usage it asks for. A busy app should run its own
///     instance and point [host] at it.
class PhotonGeocoder implements Geocoder {
  PhotonGeocoder({Dio? dio, this.host = 'https://photon.komoot.io'})
    : _dio = dio ?? Dio();

  final Dio _dio;

  /// Where to send lookups. Swap for a self-hosted Photon instance to take the
  /// public one out of the path.
  final String host;

  /// Photon returns names in the language it is asked for where OSM has a
  /// translation, and the app's copy is English.
  static const String _language = 'en';

  /// Enough rows to fill the sheet without scrolling into results that are
  /// only loosely related to the query.
  static const int _limit = 8;

  @override
  bool get isConfigured => true;

  /// Identifies the app to the shared instance, which is what its usage policy
  /// asks of clients. Browsers forbid setting this header, so on web the
  /// request goes out with the browser's own.
  Options get _options => Options(
    headers: kIsWeb ? null : const {'User-Agent': 'Latache/1.0 (Flutter app)'},
    // A search the user is still typing over is not worth a long wait; the
    // next keystroke will start a better one.
    sendTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  );

  @override
  Future<List<UserLocation>> searchPlaces(String query) async {
    final String trimmed = query.trim();
    if (trimmed.length < 3) return const [];

    final Response<dynamic> response = await _dio.get<dynamic>(
      '$host/api/',
      queryParameters: {'q': trimmed, 'limit': _limit, 'lang': _language},
      options: _options,
    );

    return _deduplicated(
      _featuresOf(response.data)
          .map((feature) => featureToLocation(feature, withName: true))
          .whereType<UserLocation>(),
    );
  }

  /// Nothing to resolve: a Photon suggestion is already complete, coordinates
  /// included. Kept so the picker's "resolving" step works the same whichever
  /// provider is behind it.
  @override
  Future<UserLocation> resolvePlace(UserLocation place) async => place;

  @override
  Future<String?> reverseGeocode(double latitude, double longitude) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '$host/reverse',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'lang': _language,
        },
        options: _options,
      );

      final List<Map> features = _featuresOf(response.data);
      if (features.isEmpty) return null;
      // The nearest feature is often a shop rather than the address itself —
      // "Wmart" for a supermarket on the corner — so the name is dropped here
      // and the street line leads instead.
      final UserLocation? location = featureToLocation(
        features.first,
        withName: false,
      );
      final String address = location?.address ?? '';
      return address.isEmpty ? null : address;
    } catch (e) {
      log(e.toString(), name: 'reverseGeocode | catch | PhotonGeocoder');
      return null;
    }
  }

  /// Drops suggestions that print the same address as one already in the list.
  ///
  /// OSM often holds one real place as several features — Dubai Marina Mall is
  /// three separate ways — and each comes back as its own row a few metres from
  /// the last. To the user that is the same shop listed three times, and which
  /// copy they tap makes no difference, so only the first is kept.
  List<UserLocation> _deduplicated(Iterable<UserLocation> places) {
    final Set<String> seen = <String>{};
    return places
        .where((place) => seen.add(place.address.toLowerCase()))
        .toList(growable: false);
  }

  List<Map> _featuresOf(Object? data) {
    final Object? features = data is Map ? data['features'] : null;
    return features is List ? features.whereType<Map>().toList() : const [];
  }

  /// One GeoJSON feature turned into the app's own shape.
  ///
  /// [withName] keeps the place's own name in the address, which is what a
  /// search result wants ("Dubai Marina Mall, Al Marsa Street, …") and what a
  /// reverse lookup does not.
  @visibleForTesting
  UserLocation? featureToLocation(Map feature, {required bool withName}) {
    final Object? rawProperties = feature['properties'];
    if (rawProperties is! Map) return null;
    final Map properties = rawProperties;

    final String name = _text(properties['name']);
    final String streetLine = _streetLine(properties);

    final String address = _joined([
      if (withName) name,
      streetLine.isEmpty && !withName ? name : streetLine,
      _text(properties['locality']),
      _text(properties['district']),
      _text(properties['city']),
      _text(properties['state']),
      _text(properties['postcode']),
      _text(properties['country']),
    ]);

    // A row that can print neither a name nor a place is no use to the user
    // and would render as a blank card.
    final String label = _firstNonEmpty([
      if (withName) name,
      streetLine,
      name,
      _text(properties['city']),
      _text(properties['state']),
    ]);
    if (label.isEmpty && address.isEmpty) return null;

    final ({double? latitude, double? longitude}) point = _pointOf(
      feature['geometry'],
    );

    return UserLocation(
      label: label.isEmpty ? address : label,
      address: address.isEmpty ? label : address,
      latitude: point.latitude,
      longitude: point.longitude,
    );
  }

  /// "42 Al Marsa Street" out of the two fields OSM keeps it in. Empty when
  /// there is no street, which is normal for a district or a city.
  String _streetLine(Map properties) {
    final String street = _text(properties['street']);
    if (street.isEmpty) return '';
    final String houseNumber = _text(properties['housenumber']);
    return houseNumber.isEmpty ? street : '$houseNumber $street';
  }

  /// GeoJSON orders coordinates longitude-first, which is the reverse of every
  /// other place this app handles a pair — hence reading them by index here
  /// once rather than at each call site.
  ({double? latitude, double? longitude}) _pointOf(Object? geometry) {
    final Object? coordinates = geometry is Map ? geometry['coordinates'] : null;
    if (coordinates is! List || coordinates.length < 2) {
      return (latitude: null, longitude: null);
    }
    return (
      latitude: double.tryParse('${coordinates[1]}'),
      longitude: double.tryParse('${coordinates[0]}'),
    );
  }

  /// Joins the parts of an address, dropping blanks and repeats.
  ///
  /// OSM routinely files the same word under several keys — a mall in Dubai
  /// Marina carries "Dubai Marina" as both its locality and its district —
  /// which would otherwise print as "…, Dubai Marina, Dubai Marina, Dubai".
  String _joined(List<String> parts) {
    final Set<String> seen = <String>{};
    return parts
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty && seen.add(part.toLowerCase()))
        .join(', ');
  }

  String _firstNonEmpty(List<String> candidates) => candidates.firstWhere(
    (candidate) => candidate.trim().isNotEmpty,
    orElse: () => '',
  );

  String _text(Object? value) => (value ?? '').toString().trim();
}
