import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether dark mode is offered yet.
///
/// Off until every screen reads its colours from the palette
/// (`context.palette`) instead of the light-only `AppColor` constants. While it
/// is off the app is always light, whatever was saved, and the Appearance
/// option is hidden, so a half-converted screen can never reach a user.
///
/// Turn it on locally to see the dark theme while converting screens, and for
/// good once the checklist in `docs/DARK_THEME.md` is done.
const bool kDarkModeReady = true;

/// What the person chose: follow the phone, or always light or dark.
enum AppThemePreference {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark);

  const AppThemePreference(this.mode);

  final ThemeMode mode;

  /// Reads back what [name] stored, defaulting to following the phone.
  static AppThemePreference parse(String? value) =>
      AppThemePreference.values.where((p) => p.name == value).firstOrNull ?? AppThemePreference.system;
}

/// The light or dark choice: remembered on the device and handed to
/// `MaterialApp.themeMode`. One instance for the whole app.
class ThemeController extends ChangeNotifier {
  ThemeController({this.darkModeReady = kDarkModeReady});

  /// [kDarkModeReady], unless a test says otherwise.
  final bool darkModeReady;

  static const String _key = 'appThemePreference';

  AppThemePreference _preference = AppThemePreference.system;

  /// What was chosen, kept even while dark mode is not offered, so turning
  /// it on brings back the person's choice.
  AppThemePreference get preference => _preference;

  /// What the app is told: always light until dark mode is ready.
  ThemeMode get themeMode => darkModeReady ? _preference.mode : ThemeMode.light;

  /// Reads the saved choice. Call before the first frame, so the app does not
  /// open light and flash to dark.
  Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _preference = AppThemePreference.parse(prefs.getString(_key));
    } catch (e) {
      log(e.toString(), name: 'load | ThemeController');
      _preference = AppThemePreference.system;
    }
    notifyListeners();
  }

  /// Switches at once and remembers it.
  Future<void> setPreference(AppThemePreference preference) async {
    if (preference == _preference) return;
    _preference = preference;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, preference.name);
    } catch (e) {
      log(e.toString(), name: 'save | ThemeController');
    }
  }
}
