import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Utils/app_fonts.dart';

void main() {
  group('the app\'s typefaces', () {
    test('body text is Sarabun, backed by IBM Plex Sans Arabic', () {
      final TextStyle style = AppFonts.body(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      );
      expect(style.fontFamily, contains('Sarabun'));
      expect(style.fontSize, 14);
      // Arabic and Darija letters, which Sarabun does not have.
      expect(style.fontFamilyFallback!.single, contains('IBMPlexSansArabic'));
    });

    test('headings are DM Serif Display, in its one weight', () {
      final TextStyle style = AppFonts.heading(
        fontSize: 23,
        fontWeight: FontWeight.w700,
      );
      expect(style.fontFamily, contains('DMSerifDisplay'));
      // Asked for bold, but the face has none: a smeared fake is not wanted.
      expect(style.fontWeight, FontWeight.w400);
      expect(style.fontFamilyFallback!.single, contains('IBMPlexSansArabic'));
    });

    test('the fallback follows the weight of the text it backs up', () {
      final String regular =
          AppFonts.body(fontWeight: FontWeight.w400).fontFamilyFallback!.single;
      final String bold =
          AppFonts.body(fontWeight: FontWeight.w800).fontFamilyFallback!.single;
      expect(regular, isNot(bold));
    });

    test('the theme\'s default text uses the same faces', () {
      final TextTheme theme = AppFonts.textTheme();
      expect(theme.bodyMedium!.fontFamily, contains('Sarabun'));
      expect(theme.headlineMedium!.fontFamily, contains('DMSerifDisplay'));
      expect(theme.bodyMedium!.fontFamilyFallback, isNotEmpty);
    });

    test('colour, size and spacing pass straight through', () {
      final TextStyle style = AppFonts.body(
        color: Colors.red,
        fontSize: 12.5,
        height: 1.4,
        letterSpacing: 0.5,
      );
      expect(style.color, Colors.red);
      expect(style.fontSize, 12.5);
      expect(style.height, 1.4);
      expect(style.letterSpacing, 0.5);
    });
  });
}
