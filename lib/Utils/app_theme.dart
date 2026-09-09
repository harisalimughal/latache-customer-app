import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Utils/colors.dart';

/// The app-wide [ThemeData].
///
/// Every screen paints its own colours and type from [AppColor] and Manrope,
/// so this is not where the app gets its look — it is where the *Material
/// defaults* stop contradicting it. Without a theme, `MaterialApp` falls back
/// to stock Material, whose seed colour is purple: the text cursor, the
/// selection handles and the highlight behind selected text all came up violet
/// inside the terracotta UI, which is what "the dialog doesn't match the app"
/// looks like from the outside.
///
/// Only defaults live here. A widget that already styles itself is unaffected.
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColor.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColor.primary,
          onPrimary: Colors.white,
          secondary: AppColor.sand,
          error: AppColor.danger,
          surface: Colors.white,
          onSurface: AppColor.textPrimary,
        );

    return ThemeData(
      colorScheme: scheme,
      // Manrope is what the screens ask for by name; setting it here covers
      // the text the framework builds itself, dialog buttons included.
      textTheme: GoogleFonts.manropeTextTheme(),

      // The purple in the screenshot: the caret and the teardrop handle either
      // side of a selection.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColor.primary,
        selectionColor: AppColor.primary.withValues(alpha: 0.22),
        selectionHandleColor: AppColor.primary,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        // Material 3 tints an elevated surface with the primary colour, which
        // reads as a dirty wash over the app's cream and white cards.
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColor.primary),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColor.primary,
      ),

      splashColor: AppColor.primary.withValues(alpha: 0.08),
      highlightColor: AppColor.primary.withValues(alpha: 0.05),
    );
  }
}
