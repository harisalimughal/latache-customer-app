import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The app's typefaces, in one place.
///
/// * **Body, buttons, labels — Sarabun.** Every ordinary piece of text.
/// * **Headings and display text — DM Serif Display.** The big page titles.
/// * **Arabic and Darija — IBM Plex Sans Arabic.** Neither Sarabun nor DM Serif
///   Display has Arabic letters, so each style names IBM Plex Sans Arabic as its
///   fallback. Flutter then draws Latin text in the style's own font and Arabic
///   text in IBM Plex Sans Arabic *by character*, with no need to know which
///   language is on — a customer in Arabic still sees their name or an email
///   address in Latin letters, and a screen needs no rebuild when the language
///   changes.
///
/// Screens ask for [body] or [heading] and never name a font themselves, so
/// changing a typeface is a change to this file alone.
class AppFonts {
  const AppFonts._();

  /// Sarabun, for everything that is not a heading.
  static TextStyle body({
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    // A weight already on [textStyle] is kept; asking for a different one here
    // switches to that weight's own font file. That is the way to change the
    // weight of an existing style — `copyWith(fontWeight:)` keeps the old
    // weight's file and has the engine fake the new one.
    final FontWeight weight =
        fontWeight ?? textStyle?.fontWeight ?? FontWeight.w400;
    return GoogleFonts.sarabun(
      textStyle: textStyle,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: weight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    ).copyWith(fontFamilyFallback: _arabicFallback(weight, fontStyle));
  }

  /// DM Serif Display, for page titles and display text.
  ///
  /// The typeface has a single weight, so any weight asked for is dropped:
  /// asking a one-weight font for bold only makes the engine smear it.
  /// Arabic headings are the exception, set in a bold IBM Plex Sans Arabic —
  /// they have no serif to be set in, and a heading should still read as one.
  static TextStyle heading({
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    return GoogleFonts.dmSerifDisplay(
      textStyle: textStyle,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    ).copyWith(
      fontFamilyFallback: _arabicFallback(FontWeight.w700, fontStyle),
    );
  }

  /// The theme's text styles — what Material widgets draw with when a screen
  /// does not style the text itself (dialogs, pickers, text fields).
  static TextTheme textTheme([TextTheme? base]) {
    final TextTheme body = GoogleFonts.sarabunTextTheme(base);
    final String arabic = GoogleFonts.ibmPlexSansArabic().fontFamily!;
    TextStyle? display(TextStyle? style) => style == null
        ? null
        : GoogleFonts.dmSerifDisplay(textStyle: style).copyWith(
            fontWeight: FontWeight.w400,
            fontFamilyFallback: [arabic],
          );
    return body
        .copyWith(
          displayLarge: display(body.displayLarge),
          displayMedium: display(body.displayMedium),
          displaySmall: display(body.displaySmall),
          headlineLarge: display(body.headlineLarge),
          headlineMedium: display(body.headlineMedium),
          headlineSmall: display(body.headlineSmall),
        )
        .apply(fontFamilyFallback: [arabic]);
  }

  /// IBM Plex Sans Arabic in the same weight as the text it backs up, so
  /// Arabic letters match the weight of the Latin ones beside them. Each weight
  /// is its own family in `google_fonts`, hence naming it per call.
  static List<String> _arabicFallback(FontWeight weight, FontStyle? style) => [
    GoogleFonts.ibmPlexSansArabic(
      fontWeight: _plexWeight(weight),
      fontStyle: style,
    ).fontFamily!,
  ];

  /// IBM Plex Sans Arabic comes in 100–700; the heaviest weights Sarabun and
  /// the app ask for (800) map to its bold.
  static FontWeight _plexWeight(FontWeight weight) =>
      weight.value > 700 ? FontWeight.w700 : weight;
}
