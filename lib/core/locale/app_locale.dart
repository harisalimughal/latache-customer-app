import 'package:flutter/widgets.dart';

/// The languages Latache offers, and the one place that knows how each one is
/// spelled for the three parties that disagree about it:
///
/// * the **API**, which takes BCP-47 codes and accepts exactly these five;
/// * **Flutter**, whose Material and widget translations are keyed by [Locale]
///   and which has never heard of `ary`;
/// * the **customer**, who should see their language written in itself.
///
/// Moroccan Darija is the awkward one. The backend calls it `ary`, but neither
/// `flutter_localizations` nor `intl` carries data under that code, so a
/// `Locale('ary')` would resolve to nothing and render left to right — wrong
/// for a language written in Arabic script. It therefore travels as Arabic as
/// far as Flutter is concerned (`ar-MA`, Arabic as written in Morocco) while
/// still being sent to the API as `ary`.
enum AppLocale {
  english(code: 'en', nativeName: 'English', englishName: 'English'),
  arabic(
    code: 'ar',
    nativeName: 'العربية الفصحى',
    englishName: 'Al-Fuṣḥā (Modern Standard Arabic)',
    isRightToLeft: true,
  ),
  darija(
    code: 'ary',
    nativeName: 'الدارجة',
    englishName: 'Moroccan Darija',
    isRightToLeft: true,
    // Flutter and intl have no `ary`; Arabic as written in Morocco is the
    // closest thing they do have, and it carries the right direction.
    languageCode: 'ar',
    countryCode: 'MA',
  ),
  french(code: 'fr', nativeName: 'Français', englishName: 'French'),
  spanish(code: 'es', nativeName: 'Español', englishName: 'Spanish');

  const AppLocale({
    required this.code,
    required this.nativeName,
    required this.englishName,
    this.isRightToLeft = false,
    String? languageCode,
    this.countryCode,
  }) : _languageCode = languageCode;

  /// What the API takes: `preferredLanguage` on the profile, and the
  /// `Accept-Language` header on every request.
  final String code;

  /// The language written in itself, which is how a picker should list it.
  final String nativeName;
  final String englishName;
  final bool isRightToLeft;

  final String? _languageCode;
  final String? countryCode;

  /// What Flutter is told. Differs from [code] only for Darija.
  Locale get locale => Locale(_languageCode ?? code, countryCode);

  /// The default, and what an unknown value resolves to.
  static const AppLocale fallback = AppLocale.english;

  static List<Locale> get supportedLocales => [
    for (final AppLocale locale in AppLocale.values) locale.locale,
  ];

  /// Reads back an API code (`ary`), a stored choice, or a platform locale
  /// (`ar_MA`, `fr-CA`). Unknown values — including the `hi` and `ur` this app
  /// once offered, which the API rejects — come back as English.
  static AppLocale parse(String? value) {
    final String normalized = (value ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('_', '-');
    if (normalized.isEmpty) return fallback;
    for (final AppLocale locale in AppLocale.values) {
      if (locale.code == normalized) return locale;
    }
    // `ar-MA` is Darija's Flutter spelling; match it before plain Arabic, or
    // Darija would be read back as Arabic and silently lost.
    for (final AppLocale locale in AppLocale.values) {
      final String tag = locale.countryCode == null
          ? locale.locale.languageCode
          : '${locale.locale.languageCode}-${locale.countryCode!.toLowerCase()}';
      if (tag == normalized) return locale;
    }
    final String base = normalized.split('-').first;
    for (final AppLocale locale in AppLocale.values) {
      if (locale.code == base) return locale;
    }
    return fallback;
  }

  /// Resolves what the device asks for against what Latache offers — the
  /// callback `MaterialApp` uses before falling back to its first supported
  /// locale, which would otherwise hand a Moroccan phone English.
  static AppLocale resolve(Locale? deviceLocale) {
    if (deviceLocale == null) return fallback;
    final String country = deviceLocale.countryCode ?? '';
    return parse(
      country.isEmpty
          ? deviceLocale.languageCode
          : '${deviceLocale.languageCode}-$country',
    );
  }
}
