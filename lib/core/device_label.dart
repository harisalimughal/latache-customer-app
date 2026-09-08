import 'dart:io';

/// A short human readable name for the device, sent with signup and login so
/// the account's session list reads like "Latache app on Android 14" the same
/// way the web client reports "Chrome on Windows".
String deviceLabel() {
  try {
    final platform = Platform.isAndroid
        ? 'Android'
        : Platform.isIOS
            ? 'iOS'
            : Platform.isMacOS
                ? 'macOS'
                : Platform.isWindows
                    ? 'Windows'
                    : Platform.isLinux
                        ? 'Linux'
                        : Platform.operatingSystem;

    final version = _shortVersion(Platform.operatingSystemVersion);
    final label = version.isEmpty ? platform : '$platform $version';
    return 'Latache app on $label';
  } catch (_) {
    /// `Platform` throws on the web; the label is optional metadata, never a
    /// reason to fail a signup.
    return 'Latache app';
  }
}

/// `Version 18.1 (Build 22B83)` -> `18.1`, `Android 14 (SDK 34)` -> `14`.
String _shortVersion(String raw) {
  final match = RegExp(r'\d+(\.\d+)*').firstMatch(raw);
  return match?.group(0) ?? '';
}
