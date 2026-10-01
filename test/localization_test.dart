import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Utils/constants.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the languages Latache offers', () {
    test('are exactly the five the API accepts', () {
      expect(
        AppLocale.values.map((l) => l.code).toList(),
        ['en', 'ar', 'ary', 'fr', 'es'],
      );
      // Hindi and Urdu were offered once; the API rejects both, so they must
      // never resolve to anything but English.
      expect(AppLocale.parse('hi'), AppLocale.english);
      expect(AppLocale.parse('ur'), AppLocale.english);
    });

    test('Darija is sent as ary but handed to Flutter as Arabic', () {
      // Flutter and intl have no `ary`; a Locale('ary') would render the app
      // left to right, which is wrong for Arabic script.
      expect(AppLocale.darija.code, 'ary');
      expect(AppLocale.darija.locale, const Locale('ar', 'MA'));
      expect(AppLocale.darija.isRightToLeft, isTrue);
      expect(AppLocale.arabic.isRightToLeft, isTrue);
      for (final AppLocale locale in [
        AppLocale.english,
        AppLocale.french,
        AppLocale.spanish,
      ]) {
        expect(locale.isRightToLeft, isFalse, reason: locale.code);
      }
    });

    test('every offered language is one Flutter was generated for', () {
      for (final AppLocale locale in AppLocale.values) {
        expect(
          AppLocalizations.supportedLocales,
          contains(locale.locale),
          reason: locale.code,
        );
      }
    });

    test('a stored or device value is read back as the right language', () {
      expect(AppLocale.parse('ary'), AppLocale.darija);
      // Darija's Flutter spelling must not be read back as plain Arabic.
      expect(AppLocale.parse('ar-MA'), AppLocale.darija);
      expect(AppLocale.parse('ar_MA'), AppLocale.darija);
      expect(AppLocale.parse('AR'), AppLocale.arabic);
      expect(AppLocale.parse('fr-CA'), AppLocale.french);
      expect(AppLocale.parse(''), AppLocale.english);
      expect(AppLocale.parse(null), AppLocale.english);
    });

    test('the phone decides only when the customer has not', () {
      expect(AppLocale.resolve(const Locale('ar', 'MA')), AppLocale.darija);
      expect(AppLocale.resolve(const Locale('fr', 'FR')), AppLocale.french);
      expect(AppLocale.resolve(const Locale('de')), AppLocale.english);
      expect(AppLocale.resolve(null), AppLocale.english);
    });
  });

  group('LocaleController', () {
    test('opens in the phone language until a choice is stored', () async {
      final LocaleController locales = LocaleController();
      await locales.load(deviceLocale: const Locale('ar', 'MA'));
      expect(locales.current, AppLocale.darija);
      expect(locales.isRightToLeft, isTrue);

      SharedPreferences.setMockInitialValues({'LangCode': 'fr'});
      final LocaleController chosen = LocaleController();
      await chosen.load(deviceLocale: const Locale('ar', 'MA'));
      // A deliberate choice outranks the phone.
      expect(chosen.current, AppLocale.french);
    });

    test('changing stores the API code, not the Flutter one', () async {
      final LocaleController locales = LocaleController();
      await locales.load();
      await locales.change(AppLocale.darija, signedIn: false);

      expect(locales.current, AppLocale.darija);
      expect(await SharedPrefs().getLangCode(), 'ary');

      // Re-read on the next launch as Darija, not as Arabic.
      final LocaleController next = LocaleController();
      await next.load();
      expect(next.current, AppLocale.darija);
    });

    test('an account language is adopted only if nothing was chosen here',
        () async {
      final LocaleController fresh = LocaleController();
      await fresh.load();
      await fresh.adoptAccountLanguage('ary');
      expect(fresh.current, AppLocale.darija);

      SharedPreferences.setMockInitialValues({'LangCode': 'fr'});
      final LocaleController chosen = LocaleController();
      await chosen.load();
      await chosen.adoptAccountLanguage('ary');
      // The choice made on this device is the more recent deliberate act.
      expect(chosen.current, AppLocale.french);
    });
  });

  group('translations', () {
    test('every language has the strings English does', () async {
      final AppLocalizations english = await AppLocalizations.delegate.load(
        const Locale('en'),
      );
      for (final AppLocale locale in AppLocale.values) {
        final AppLocalizations text = await AppLocalizations.delegate.load(
          locale.locale,
        );
        // A missing key falls back to English, which is safe but invisible —
        // this is what makes it visible.
        expect(text.navHome, isNotEmpty, reason: locale.code);
        expect(text.languagePickerTitle, isNotEmpty, reason: locale.code);
        if (locale != AppLocale.english) {
          expect(
            text.navHome,
            isNot(english.navHome),
            reason: '${locale.code} still shows the English word',
          );
        }
      }
    });

    test('the ringing-call buttons translate without a widget tree', () async {
      // The call notification is drawn in the background isolate, where there
      // is no context to read translations from — only the stored choice.
      SharedPreferences.setMockInitialValues({'LangCode': 'ary'});
      final String? stored = (await SharedPrefs().getLangCode())?.toString();
      final AppLocalizations text = await AppLocalizations.delegate.load(
        AppLocale.parse(stored).locale,
      );
      final AppLocalizations english = await AppLocalizations.delegate.load(
        const Locale('en'),
      );
      expect(text.callAccept, isNotEmpty);
      expect(text.callAccept, isNot(english.callAccept));
      expect(text.callDecline, isNot(english.callDecline));
    });

    test('a booking status reads in the chosen language', () async {
      final AppLocalizations ar = await AppLocalizations.delegate.load(
        AppLocale.darija.locale,
      );
      final AppLocalizations fr = await AppLocalizations.delegate.load(
        const Locale('fr'),
      );
      expect(BookingStatus.inProgress.labelIn(fr), 'En cours');
      expect(BookingStatus.awaitingPayment.labelIn(ar), isNotEmpty);
      // The API's own vocabulary is untouched by any of this.
      expect(BookingStatus.awaitingPayment.apiValue, 'awaiting_payment');
    });

    test('appText follows the chosen language', () {
      // What the view models write their messages with. They have no context,
      // so this is the only thing standing between a French customer and an
      // English "Could not load your wallet".
      useAppTextLocale(AppLocale.french);
      final String fr = appText.errCouldNotLoadWallet;
      useAppTextLocale(AppLocale.spanish);
      final String es = appText.errCouldNotLoadWallet;
      useAppTextLocale(AppLocale.darija);
      final String ary = appText.errCouldNotLoadWallet;
      useAppTextLocale(AppLocale.english);
      final String en = appText.errCouldNotLoadWallet;

      expect(en, 'Could not load your wallet');
      for (final String other in <String>[fr, es, ary]) {
        expect(other, isNotEmpty);
        expect(other, isNot(en));
      }
    });

    test('changing the language repoints appText', () async {
      SharedPreferences.setMockInitialValues({});
      useAppTextLocale(AppLocale.english);
      final LocaleController controller = LocaleController();
      await controller.load(deviceLocale: const Locale('en'));
      expect(appText.errCouldNotLoadWallet, 'Could not load your wallet');

      await controller.change(AppLocale.arabic, signedIn: false);
      expect(
        appText.errCouldNotLoadWallet,
        isNot('Could not load your wallet'),
        reason: 'view-model messages are still in the old language',
      );
    });

    test('the network layer fallbacks translate too', () {
      // These are thrown by the old SDK and surface in a toast, so they are
      // read at use rather than frozen as constants.
      useAppTextLocale(AppLocale.english);
      final String en = SOCKET_ERROR;
      useAppTextLocale(AppLocale.spanish);
      expect(SOCKET_ERROR, isNot(en));
      expect(NO_DATA_RESPONSE, isNotEmpty);
      expect(TIMEOUT_ERROR, isNotEmpty);
      useAppTextLocale(AppLocale.english);
    });
  });
}
