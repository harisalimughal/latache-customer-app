import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/core/theme/app_palette.dart';
import 'package:latache/core/theme/page_backdrop.dart';

/// The app-wide [ThemeData].
///
/// Every screen paints its own colours and type, so this is not where the app
/// gets its look — it is where the *Material defaults* stop contradicting it.
/// Without a theme, `MaterialApp` falls back to stock Material, whose seed
/// colour is purple: the text cursor, the selection handles and the highlight
/// behind selected text all came up violet inside the terracotta UI, which is
/// what "the dialog doesn't match the app" looks like from the outside.
///
/// [light] and [dark] are built by the same code from an [AppPalette], so the
/// two always style the same widgets the same way; only the colours differ.
/// Each also carries its palette, which screens read as `context.palette`.
///
/// Only defaults live here. A widget that already styles itself is unaffected.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(AppPalette.light);

  static ThemeData get dark => _build(AppPalette.dark);

  /// Light or dark system-bar icons, for whatever ground is behind them.
  static SystemUiOverlayStyle overlayFor(AppPalette palette) =>
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: palette.isDark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: palette.isDark
            ? Brightness.dark
            : Brightness.light,
        systemNavigationBarColor: palette.surface,
        systemNavigationBarIconBrightness: palette.isDark
            ? Brightness.light
            : Brightness.dark,
      );

  static ThemeData _build(AppPalette p) {
    final Brightness brightness = p.isDark
        ? Brightness.dark
        : Brightness.light;
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: p.isDark ? p.brand : p.primary,
      brightness: brightness,
    );
    final ColorScheme seeded = p.isDark
        ? base.copyWith(
            primary: p.primary,
            // Dark text on the lifted terracotta, for Material's own filled
            // controls; the app's buttons use [AppPalette.brand] with white.
            onPrimary: const Color(0xFF2A1208),
            secondary: p.gold,
            error: p.danger,
            surface: p.surface,
            onSurface: p.textPrimary,
            onSurfaceVariant: p.textSecondary,
            surfaceContainerLowest: p.background,
            surfaceContainerLow: p.surface,
            surfaceContainer: p.surface,
            surfaceContainerHigh: p.surfaceRaised,
            surfaceContainerHighest: p.fieldFill,
            outline: p.border,
            outlineVariant: p.border,
            shadow: Colors.black,
            scrim: Colors.black,
          )
        : base.copyWith(
            primary: p.primary,
            onPrimary: p.onBrand,
            secondary: p.gold,
            error: p.danger,
            surface: p.surface,
            onSurface: p.textPrimary,
          );

    // Material derives a teal "tertiary" from the seed colour, and the clock's
    // AM/PM toggle and a few other controls are painted with it. Keep every one
    // of them in the app's orange.
    final ColorScheme scheme = seeded.copyWith(
      tertiary: p.primary,
      onTertiary: seeded.onPrimary,
      tertiaryContainer: p.primary.withValues(alpha: p.isDark ? 0.28 : 0.16),
      onTertiaryContainer: p.primary,
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      // Sarabun and DM Serif Display are what screens ask for; setting them covers
      // the text the framework builds itself, dialog buttons included.
      textTheme: p.isDark
          ? AppFonts.textTheme(
              ThemeData(brightness: Brightness.dark).textTheme,
            ).apply(bodyColor: p.textPrimary, displayColor: p.textPrimary)
          : AppFonts.textTheme(),
      extensions: <ThemeExtension<dynamic>>[p],

      // Dark-only defaults: in light these are already what Material picks.
      // Clear in dark, so the gradient behind every page (page_backdrop.dart)
      // shows through; light keeps Material's default.
      scaffoldBackgroundColor: p.isDark ? Colors.transparent : null,
      // Each page that slides in brings the gradient with it.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PageBackdropTransitions(),
          TargetPlatform.iOS: PageBackdropTransitions(),
        },
      ),
      dividerColor: p.isDark ? p.border : null,
      cardColor: p.isDark ? p.surface : null,
      canvasColor: p.isDark ? p.surfaceRaised : null,
      iconTheme: p.isDark ? IconThemeData(color: p.textPrimary) : null,
      snackBarTheme: p.isDark
          ? SnackBarThemeData(
              backgroundColor: p.surfaceRaised,
              contentTextStyle: AppFonts.body(
                fontSize: 14,
                color: p.textPrimary,
              ),
              actionTextColor: p.primary,
            )
          : null,

      // The purple in the screenshot: the caret and the teardrop handle either
      // side of a selection.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.22),
        selectionHandleColor: p.primary,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceRaised,
        // Material 3 tints an elevated surface with the primary colour, which
        // reads as a dirty wash over the app's cream and white cards.
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: p.isDark ? p.scrim : null,
        dragHandleColor: p.isDark ? p.border : null,
      ),

      popupMenuTheme: p.isDark
          ? PopupMenuThemeData(
              color: p.surfaceRaised,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: p.border),
              ),
            )
          : null,

      datePickerTheme: p.isDark
          ? DatePickerThemeData(
              backgroundColor: p.surfaceRaised,
              surfaceTintColor: Colors.transparent,
              headerBackgroundColor: p.brand,
              headerForegroundColor: p.onBrand,
            )
          : null,

      timePickerTheme: p.isDark
          ? TimePickerThemeData(
              backgroundColor: p.surfaceRaised,
              dialHandColor: p.brand,
              dialBackgroundColor: p.fieldFill,
            )
          : null,

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),

      splashColor: p.primary.withValues(alpha: 0.08),
      highlightColor: p.primary.withValues(alpha: 0.05),
    );
  }
}
