/// Build-time configuration.
///
/// The Google key is supplied with `--dart-define` rather than being written
/// into the source, so it never lands in the repository:
///
/// ```
/// flutter run --dart-define-from-file=dart_defines.json
/// ```
///
/// `dart_defines.json` is git-ignored and holds `{"GOOGLE_MAPS_API_KEY": "..."}`.
/// In Android Studio the same file goes in
/// *Run > Edit Configurations > Additional run args*.
///
/// The key must have these APIs enabled in Google Cloud Console, and should be
/// restricted to the app's Android package + SHA-1 and iOS bundle id:
///   * Places API (New) — address search
///   * Geocoding API    — turning the device's coordinates into an address
class AppConfig {
  const AppConfig._();

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  /// Location search degrades to a clear message instead of failing silently
  /// when the app was built without the key.
  static bool get hasGoogleMapsKey => googleMapsApiKey.isNotEmpty;
}
