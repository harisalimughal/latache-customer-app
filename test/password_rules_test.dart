import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Utils/password_rules.dart';
import 'package:latache/Utils/password_strength_meter.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';

void main() {
  group('PasswordRules mirrors the backend pattern', () {
    // /^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z\d\s]).{8,128}$/
    const Map<String, bool> cases = {
      '12345678': false, // no letter, no special
      'abcdefgh': false, // no digit, no special
      '!!!!!!!!': false, // no letter, no digit
      'abc12345': false, // no special
      'Abcdef1': false, // seven characters
      'abc123!@': true, // the shortest kind it takes
      'Pass word1': false, // a space is not a special character
      'Pass word1!': true, // spaces are allowed once there is a real one
      'abc123!@x': true,
      'ABC123!@': true, // no lower-case rule
      'كلمةسر١٢٣!': false, // Arabic letters and digits are not A–Z / 0–9
    };

    cases.forEach((String password, bool accepted) {
      test('"$password" is ${accepted ? 'accepted' : 'refused'}', () {
        expect(PasswordRules.valid(password), accepted);
      });
    });

    test('a password over 128 characters is refused', () {
      expect(PasswordRules.valid('a1!${'x' * 126}'), isFalse);
      expect(PasswordRules.valid('a1!${'x' * 125}'), isTrue);
    });

    test('strength is how close it is to being accepted', () {
      expect(PasswordRules.of('abc').strength, PasswordStrength.weak);
      expect(PasswordRules.of('abc12345').strength, PasswordStrength.medium);
      expect(PasswordRules.of('abc123!@').strength, PasswordStrength.strong);
    });
  });

  group('PasswordStrengthMeter', () {
    Widget host(
      TextEditingController controller,
      FocusNode focusNode,
      FocusNode otherNode,
    ) => MaterialApp(
      supportedLocales: AppLocale.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Column(
          children: [
            TextField(
              key: const ValueKey('password'),
              controller: controller,
              focusNode: focusNode,
            ),
            PasswordStrengthMeter(controller: controller, focusNode: focusNode),
            TextField(key: const ValueKey('other'), focusNode: otherNode),
          ],
        ),
      ),
    );

    testWidgets('shows only while the password is being written', (
      tester,
    ) async {
      final TextEditingController controller = TextEditingController();
      final FocusNode focusNode = FocusNode();
      final FocusNode otherNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      addTearDown(otherNode.dispose);
      await tester.pumpWidget(host(controller, focusNode, otherNode));
      await tester.pumpAndSettle();

      // Out of the way until there is something to judge.
      expect(find.text('Password strength'), findsNothing);

      // Focused but still empty: nothing to judge yet.
      await tester.tap(find.byKey(const ValueKey('password')));
      await tester.pumpAndSettle();
      expect(find.text('Password strength'), findsNothing);

      await tester.enterText(find.byKey(const ValueKey('password')), 'abc');
      await tester.pumpAndSettle();
      expect(find.text('Password strength'), findsOneWidget);
      expect(find.text('8 Chars'), findsOneWidget);
      expect(find.text('Aa'), findsOneWidget);
      expect(find.text('123'), findsOneWidget);
      expect(find.text('@#\$'), findsOneWidget);
      expect(find.text('Weak'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('password')),
        'abc12345',
      );
      await tester.pumpAndSettle();
      expect(find.text('Medium'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));

      await tester.enterText(
        find.byKey(const ValueKey('password')),
        'abc123!@',
      );
      await tester.pumpAndSettle();
      expect(find.text('Strong'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));

      // Tapping another field closes it, though the password is still typed.
      await tester.tap(find.byKey(const ValueKey('other')));
      await tester.pumpAndSettle();
      expect(controller.text, 'abc123!@');
      expect(find.text('Password strength'), findsNothing);

      // Back in the field it returns.
      await tester.tap(find.byKey(const ValueKey('password')));
      await tester.pumpAndSettle();
      expect(find.text('Password strength'), findsOneWidget);

      // Cleared, it closes again.
      controller.clear();
      await tester.pumpAndSettle();
      expect(find.text('Password strength'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
