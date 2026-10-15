import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/core/shared_prefs.dart';

class StartViewModel extends ChangeNotifier {
  late HomeView homeView;
  late final SharedPrefs _sharedPrefs = SharedPrefs();

  init({required HomeView homeView}) {
    this.homeView = homeView;
  }

  Future<void> googleSignOut() async {
    try {
      await _googlesignin.signOut();
      log('User signed out');
    } catch (e) {
      log(e.toString(), name: "googleSignOut | catch | SignInViewModel");
      // Handle any errors during sign out
    }
  }

  final GoogleSignIn _googlesignin = GoogleSignIn.instance;

  void logOut() {
    _sharedPrefs.clearSharedPreData();
  }

  String _coursesContentType = '';
  String get getCoursesContentType => _coursesContentType;
  setCoursesContentType({required String type}) {
    _coursesContentType = type;
  }

  bool _status = false;
  bool get status => _status;
  setStatus(bool v) {
    _status = v;
    notifyListeners();
  }

  bool _docLoading = false;
  bool get getDocLoading => _docLoading;
  setDocLoading(bool load) {
    _docLoading = load;
    notifyListeners();
  }

  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  StartViewModel() {
    _checkMode();
  }

  _checkMode() async {
    bool? check = await _sharedPrefs.getMode();

    log("_checkMode.......................$check");
    if (check == null) {
      _mode = ThemeMode.light;
      return;
    }
    if (check == true) {
      _mode = ThemeMode.light;
    } else {
      _mode = ThemeMode.dark;
    }
  }

  void toggleMode() {
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    if (_mode == ThemeMode.light) {
      _sharedPrefs.saveMode(isOK: true);
    } else {
      _sharedPrefs.saveMode(isOK: false);
    }
    notifyListeners();
  }

  setMode({required ThemeMode mode}) {
    _mode = mode;
  }

  Locale _locale = const Locale('en', 'US');
  Locale get getLocal => _locale;
  setLocale({required Locale locale, String? route}) {
    _locale = locale;
    if (route == null) {
      notifyListeners();
      return;
    }
    notifyListeners();
  }

  String currentLangCode = 'en';

  Future<String> getLanguageName() async {
    String langCode = await getLanguageCode();

    switch (langCode) {
      case 'en':
        return 'English';
      case 'ur':
        return 'Urdu';
      case 'hi':
        return 'Hindi';
      case 'ar':
        return 'Arabic';
      default:
        return 'English'; // Default to English if code is not recognized
    }
  }

  Future<String> getLanguageCode() async {
    return currentLangCode = await _sharedPrefs.getLangCode() ?? 'en';
  }

  void setLanguageBasedOnIndex(int index) {
    switch (index) {
      case 0:
        // English
        setLocale(locale: const Locale("en", "US"));
        _sharedPrefs.saveLanguageCode("en");
        _sharedPrefs.saveCountryCode("US");
        break;
      case 1:
        // Urdu
        setLocale(locale: const Locale("ur", "PK"));
        _sharedPrefs.saveLanguageCode("ur");
        _sharedPrefs.saveCountryCode("PK");
        break;
      case 2:
        // Hindi
        setLocale(locale: const Locale("hi", "IN"));
        _sharedPrefs.saveLanguageCode("hi");
        _sharedPrefs.saveCountryCode("IN");
        break;
      case 3:
        // Arabic
        setLocale(locale: const Locale("ar", "SA"));
        _sharedPrefs.saveLanguageCode("ar");
        _sharedPrefs.saveCountryCode("SA");
        break;
      default:
        setLocale(locale: const Locale("en", "US"));
        _sharedPrefs.saveLanguageCode("en");
        _sharedPrefs.saveCountryCode("US");
        break;
    }
  }

  fetchLocale() async {
    log("fetchLocale............1");
    SharedPrefs prefs = SharedPrefs();

    String languageCode = await prefs.getLangCode() ?? 'en';
    String countryCode = await prefs.getCountryCode() ?? 'US';
    log("fetchLocale............$languageCode");
    setLocale(locale: Locale(languageCode, countryCode), route: "s");
  }
}
