import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/dio_instance.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/account_service.dart';

/// Which language the app is in, and the one place that changes it.
///
/// The choice lives in three places and this keeps them in step:
///
/// * **on the device**, so the app opens in the right language before any
///   network call — including for a guest, who has no account to store it on;
/// * **in the widget tree**, as the [Locale] `MaterialApp` is given;
/// * **on the account**, as `preferredLanguage`, which is what makes the
///   backend send notifications and emails in the same language.
class LocaleController extends ChangeNotifier {
  LocaleController({AccountService? account, SharedPrefs? prefs})
    : _account = account,
      _prefs = prefs ?? SharedPrefs();

  /// Null until a real one is needed: building it reaches for the shared Dio,
  /// which a plain unit test has no business starting.
  AccountService? _account;
  AccountService get _api => _account ??= AccountService(FlutterDio());

  final SharedPrefs _prefs;

  AppLocale _current = AppLocale.fallback;
  AppLocale get current => _current;

  final StreamController<void> _changed = StreamController<void>.broadcast();

  /// Fires when the customer picks a different language.
  ///
  /// Screens hold content the **server** translated — service names, booking
  /// summaries — which was fetched in the old language and does not change
  /// just because the widgets rebuilt. Whoever shows that content listens here
  /// and fetches it again; otherwise the catalogue stays in the old language
  /// until the app is restarted.
  Stream<void> get changed => _changed.stream;

  /// Keeps the outgoing `Accept-Language` in step with the screen. Set on
  /// every change rather than read from storage per request, so a call made
  /// moments after the switch already asks in the new language.
  set _locale(AppLocale value) {
    _current = value;
    setRequestLanguage(value.code);
    // Code with no widget tree — the view models — reads its words from here.
    useAppTextLocale(value);
  }

  Locale get locale => _current.locale;
  bool get isRightToLeft => _current.isRightToLeft;

  /// Reads the stored choice, falling back to the device's own language when
  /// the customer has never chosen one — a Moroccan phone should not have to
  /// ask for French.
  Future<void> load({Locale? deviceLocale}) async {
    try {
      final String? stored = (await _prefs.getLangCode())?.toString();
      _locale = stored == null || stored.isEmpty
          ? AppLocale.resolve(deviceLocale)
          : AppLocale.parse(stored);
    } catch (e) {
      log(e.toString(), name: 'load | LocaleController');
      _locale = AppLocale.fallback;
    }
    notifyListeners();
  }

  /// Changes the language. The device is updated first so the app switches at
  /// once; telling the account is a round trip and must not hold the screen.
  Future<void> change(AppLocale locale, {bool signedIn = true}) async {
    if (locale == _current) return;
    _locale = locale;
    notifyListeners();
    // After the header is set, so what the refetches ask for is the new
    // language rather than the one being replaced.
    if (!_changed.isClosed) _changed.add(null);
    try {
      await _prefs.saveLanguageCode(locale.code);
      await _prefs.saveCountryCode(locale.countryCode ?? '');
    } catch (e) {
      log(e.toString(), name: 'save | LocaleController');
    }
    if (signedIn) await _publish(locale);
  }

  /// Tells the account, so notifications and emails follow the app. A guest
  /// has nothing to tell; a failure costs the backend's copy of the choice,
  /// not the choice itself, and the next profile save carries it anyway.
  Future<void> _publish(AppLocale locale) async {
    try {
      await _api.updateMe(UpdateProfileRequest(preferredLanguage: locale.code));
    } catch (e) {
      log(e.toString(), name: 'publish | LocaleController');
    }
  }

  @override
  void dispose() {
    _changed.close();
    super.dispose();
  }

  /// Adopts the language already on the account — called once the customer is
  /// known, so a choice made on another device follows them here. The device's
  /// own stored choice wins, since it is the more recent deliberate act.
  Future<void> adoptAccountLanguage(String? preferredLanguage) async {
    if (preferredLanguage == null || preferredLanguage.isEmpty) return;
    try {
      final String? stored = (await _prefs.getLangCode())?.toString();
      if (stored != null && stored.isNotEmpty) return;
    } catch (e) {
      log(e.toString(), name: 'adopt | LocaleController');
    }
    final AppLocale account = AppLocale.parse(preferredLanguage);
    if (account == _current) return;
    _locale = account;
    notifyListeners();
    try {
      await _prefs.saveLanguageCode(account.code);
      await _prefs.saveCountryCode(account.countryCode ?? '');
    } catch (e) {
      log(e.toString(), name: 'adopt | LocaleController');
    }
  }
}
