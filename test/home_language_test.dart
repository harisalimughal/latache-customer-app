// The language button on the Home header, the first screen anyone sees: a
// customer can switch the whole app to their language before anything else.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/language_sheet.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LocaleController> _pump(WidgetTester tester, {Size size = const Size(390, 844)}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final LocaleController locales = LocaleController();
  await tester.pumpWidget(
    ChangeNotifierProvider<LocaleController>.value(
      value: locales,
      child: Consumer<LocaleController>(
        builder: (_, model, _) => MaterialApp(
          locale: model.locale,
          supportedLocales: AppLocale.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: ColoredBox(
              color: Color(0xFF994328),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 40, 20, 12),
                child: BrandBarRow(showLanguage: true, notificationCount: 3),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return locales;
}

void main() {
  testWidgets('shows the current language, and opens the list of all five', (tester) async {
    await _pump(tester);
    expect(find.byType(LanguageChip), findsOneWidget);

    await tester.tap(find.byType(LanguageChip));
    await tester.pumpAndSettle();

    expect(find.text('Choose your language'), findsOneWidget);
    for (final AppLocale locale in AppLocale.values) {
      expect(find.text(locale.nativeName), findsWidgets, reason: locale.code);
    }
  });

  testWidgets('picking one switches the app and closes the list', (tester) async {
    final LocaleController locales = await _pump(tester);
    await tester.tap(find.byType(LanguageChip));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(locales.current, AppLocale.french);
    expect(find.byType(LanguageSheet), findsNothing);
    expect(find.text('Français'), findsNothing, reason: 'the list has closed');
  });

  testWidgets('switching to Arabic turns the app right to left', (tester) async {
    final LocaleController locales = await _pump(tester);
    await tester.tap(find.byType(LanguageChip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLocale.arabic.nativeName));
    await tester.pumpAndSettle();

    expect(locales.isRightToLeft, isTrue);
    expect(Directionality.of(tester.element(find.byType(LanguageChip))), TextDirection.rtl);
  });

  testWidgets('only the Home header carries it', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BrandBarRow())));
    expect(find.byType(LanguageChip), findsNothing);
  });

  testWidgets('the header and the list fit a small phone', (tester) async {
    await _pump(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(LanguageChip));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
