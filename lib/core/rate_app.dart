import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/core/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens this app's page in the store, where the customer can leave a rating.
///
/// A direct store link rather than a review pop-up: it needs nothing beyond
/// the listing's id, and it works the same on every platform version.
class RateApp {
  const RateApp._();

  /// The store page for this platform, or null when the build has no listing
  /// to point at — which is the case until the app is published.
  static Uri? get storeUri => storeUriFor(
    platform: defaultTargetPlatform,
    appStoreId: AppConfig.appStoreId,
    playPackage: AppConfig.playStorePackage,
  );

  @visibleForTesting
  static Uri? storeUriFor({
    required TargetPlatform platform,
    required String appStoreId,
    required String playPackage,
  }) {
    switch (platform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        if (appStoreId.isEmpty) return null;
        // `action=write-review` opens the review sheet rather than the page.
        return Uri.parse(
          'https://apps.apple.com/app/id$appStoreId?action=write-review',
        );
      case TargetPlatform.android:
        if (playPackage.isEmpty) return null;
        return Uri.parse(
          'https://play.google.com/store/apps/details?id=$playPackage',
        );
      default:
        return null;
    }
  }

  /// Whether there is anywhere to send the customer.
  static bool get isAvailable => storeUri != null;

  /// Opens the store. Returns false when there is no listing or the device
  /// could not open it, so the caller can say so.
  static Future<bool> open() async {
    final Uri? uri = storeUri;
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      log(e.toString(), name: 'open | RateApp');
      return false;
    }
  }
}
