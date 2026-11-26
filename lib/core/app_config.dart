/// Build-time configuration.
///
/// Maps and address search use Google (the key below). A different key can be
/// supplied at build time with `--dart-define`:
///
/// ```
/// flutter run --dart-define-from-file=dart_defines.json
/// ```
///
/// `dart_defines.json` is git-ignored and holds `{"GOOGLE_MAPS_API_KEY": "..."}`.
/// In Android Studio the same file goes in
/// *Run > Edit Configurations > Additional run args*.
///
/// The Cloud project must have **billing enabled** and these APIs turned on,
/// and the key should be restricted by API rather than by Android package —
/// an app-restricted key rejects the plain HTTP calls the geocoder makes:
///   * Places API (New) — address search
///   * Geocoding API    — turning the device's coordinates into an address
class AppConfig {
  const AppConfig._();

  /// The Android key from Google Cloud project latache-506910 (Maps SDK,
  /// Places API (New), Geocoding). The map reads the same key from
  /// `android/app/src/main/AndroidManifest.xml`, so change both together. A
  /// `--dart-define` still overrides it here.
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyDe5B3r_o1A8U9DmmHDPKogG7HRDVoGtVk',
  );

  /// The App Store id (the digits in `apps.apple.com/app/id1234567890`) that
  /// "Rate the App" opens on iOS. Empty until the app has a listing.
  static const String appStoreId = String.fromEnvironment('APP_STORE_ID');

  /// The Play Store package that "Rate the App" opens on Android. Empty until
  /// the app has a listing: the build's own id is `com.latache.customer`,
  /// which is not a store page.
  static const String playStorePackage = String.fromEnvironment(
    'PLAY_STORE_PACKAGE',
  );

  /// Google lookups degrade to a clear message instead of failing silently
  /// when the app was built without the key.
  static bool get hasGoogleMapsKey => googleMapsApiKey.isNotEmpty;
}
