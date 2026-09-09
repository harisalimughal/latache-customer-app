import 'package:latache/Home/model/user_location.dart';

/// Address lookup, independent of who provides it.
///
/// Two implementations ship: [PhotonGeocoder], which is free and keyless, and
/// `GoogleGeocoder`, which needs a billed Cloud project. Everything above this
/// line — the picker sheet, its view model, [LocationService] — speaks only to
/// this interface, so swapping providers is a one-line change at the
/// construction site.
abstract class Geocoder {
  /// False when the provider cannot run at all in this build (a missing key,
  /// say), which the picker shows as a message rather than an empty list.
  bool get isConfigured;

  /// Suggestions for what the user has typed so far. Called on every settled
  /// keystroke, so implementations should stay cheap and must tolerate being
  /// abandoned mid-flight.
  Future<List<UserLocation>> searchPlaces(String query);

  /// Fills in whatever a suggestion was missing once the user picks it —
  /// coordinates, chiefly. Returns [place] unchanged when there is nothing to
  /// add or the lookup fails: a location without a pin is still a usable
  /// address.
  Future<UserLocation> resolvePlace(UserLocation place);

  /// Coordinates to a printable address, or null when the provider cannot say.
  /// The caller decides what to show instead, so an outage never surfaces as a
  /// half-built address string.
  Future<String?> reverseGeocode(double latitude, double longitude);
}
