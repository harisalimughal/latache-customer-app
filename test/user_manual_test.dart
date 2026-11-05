import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Profile/view/user_manual_screen.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';

Widget _host(Locale locale) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocale.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: const UserManualScreen(),
);

void main() {
  group('the user guide', () {
    testWidgets('opens with its first topic showing, in English', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('User Guide'), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);
      // The first topic is open: its steps and tip are on the page.
      expect(find.textContaining('6-digit code'), findsOneWidget);
      expect(find.textContaining('Cannot find the code'), findsOneWidget);
      // A later topic is closed until it is tapped.
      expect(find.textContaining('Elite taskers carry'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap opens a topic and a second tap closes it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(const Locale('en')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Find the right tasker'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find the right tasker'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Elite taskers carry'), findsOneWidget);

      await tester.ensureVisible(find.text('Find the right tasker'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find the right tasker'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Elite taskers carry'), findsNothing);
    });

    for (final AppLocale language in AppLocale.values) {
      testWidgets('every topic opens without overflow in ${language.code}', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_host(language.locale));
        await tester.pumpAndSettle();

        // Open every topic, scrolling each into view first.
        final Finder chevrons = find.byIcon(Icons.keyboard_arrow_down_rounded);
        final int count = tester.widgetList(chevrons).length;
        expect(count, 13);
        for (int i = 0; i < count; i++) {
          final Finder one = chevrons.at(i);
          await tester.ensureVisible(one);
          await tester.pumpAndSettle();
          await tester.tap(one, warnIfMissed: false);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the question-and-answer topic splits on the double bar', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(const Locale('en')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Quick answers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quick answers'));
      await tester.pumpAndSettle();

      expect(find.text('Am I charged when I send a request?'), findsOneWidget);
      expect(
        find.textContaining('No. You only pay after the tasker accepts'),
        findsOneWidget,
      );
      // The delimiter is a separator, never text on screen.
      expect(find.textContaining('||'), findsNothing);
    });

    test('the booking steps never mention urgency, in any language', () {
      const List<String> urgencyWords = [
        'urgen',
        'same day',
        'emergenc',
        'mismo día',
        'le jour même',
        'الاستعجال',
        'طارئ',
        'مستعجل',
        'نفس النهار',
        'اليوم نفسه',
      ];

      for (final Locale locale in AppLocale.supportedLocales) {
        final String steps = lookupAppLocalizations(
          locale,
        ).manualS4Steps.toLowerCase();
        for (final String word in urgencyWords) {
          expect(steps, isNot(contains(word)), reason: '$locale: $word');
        }
      }
    });
  });
}
