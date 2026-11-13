// The dark theme's groundwork: the palette both themes are drawn from, the
// light / dark / system choice, and the themes the app is given. Screens are
// converted to the palette one by one; see docs/DARK_THEME.md.

import 'dart:math' as math;

import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Utils/app_theme.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/theme/app_palette.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/core/theme/appearance_sheet.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:latache/core/theme/palette_scope.dart';
import 'package:latache/core/theme/theme_reveal.dart';
import 'package:latache/core/theme/theme_toggle_button.dart';
import 'package:latache/core/theme/page_backdrop.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _luminance(Color c) {
  double channel(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final double la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the palette', () {
    test('light is exactly the old colours, so converted screens look the same', () {
      const AppPalette p = AppPalette.light;
      final Map<String, (Color, Color)> pairs = {
        'background': (p.background, AppColor.cream),
        'fieldFill': (p.fieldFill, AppColor.fieldFill),
        'border': (p.border, AppColor.fieldBorder),
        'textPrimary': (p.textPrimary, AppColor.textPrimary),
        'textSecondary': (p.textSecondary, AppColor.textSecondary),
        'primary': (p.primary, AppColor.primary),
        'primaryStrong': (p.primaryStrong, AppColor.primaryDark),
        'primaryLight': (p.primaryLight, AppColor.primaryLight),
        'gold': (p.gold, AppColor.sand),
        'goldSoft': (p.goldSoft, AppColor.sandLight),
        'success': (p.success, AppColor.success),
        'danger': (p.danger, AppColor.danger),
        'link': (p.link, AppColor.link),
      };
      pairs.forEach((name, pair) => expect(pair.$1, pair.$2, reason: name));
      expect(p.surface, Colors.white);
      expect(p.onBrand, Colors.white);
      expect(p.brandGradient.colors, AppColor.primaryGradient.colors, reason: 'brandGradient');
      expect(p.authGradient.colors, AppColor.authBackdrop.colors, reason: 'authGradient');
    });

    test('dark text passes WCAG AA on every surface it is used on', () {
      const AppPalette d = AppPalette.dark;
      for (final Color ground in [d.background, d.surface, d.surfaceRaised, d.fieldFill, d.tint]) {
        expect(_contrast(d.textPrimary, ground), greaterThanOrEqualTo(7), reason: 'textPrimary');
        expect(_contrast(d.textSecondary, ground), greaterThanOrEqualTo(4.5), reason: 'textSecondary');
        expect(_contrast(d.primary, ground), greaterThanOrEqualTo(4.5), reason: 'primary');
      }
      for (final Color accent in [d.success, d.danger, d.warning, d.link, d.gold, d.primaryStrong]) {
        expect(_contrast(accent, d.surface), greaterThanOrEqualTo(4.5), reason: '$accent');
      }
      expect(_contrast(d.success, d.successSoft), greaterThanOrEqualTo(4.5));
      expect(_contrast(d.danger, d.dangerSoft), greaterThanOrEqualTo(4.5));
      expect(_contrast(d.warning, d.warningSoft), greaterThanOrEqualTo(4.5));
      // White on the buttons and headers.
      expect(_contrast(d.onBrand, d.brand), greaterThanOrEqualTo(4.5));
      for (final Color stop in [...d.brandGradient.colors, ...d.headerGradient.colors]) {
        expect(_contrast(d.onBrand, stop), greaterThanOrEqualTo(4.5), reason: '$stop');
      }
    });

    test('the two palettes have the same tokens, and a theme change animates between them', () {
      final AppPalette half = AppPalette.light.lerp(AppPalette.dark, 0.5);
      expect(half.background, isNot(AppPalette.light.background));
      expect(half.background, isNot(AppPalette.dark.background));
      expect(AppPalette.light.lerp(AppPalette.dark, 1).textPrimary, AppPalette.dark.textPrimary);
      expect(AppPalette.light.copyWith(primary: Colors.red).primary, Colors.red);
    });
  });

  group('the themes', () {
    test('each carries its palette', () {
      expect(AppTheme.light.extension<AppPalette>(), AppPalette.light);
      expect(AppTheme.dark.extension<AppPalette>(), AppPalette.dark);
      expect(AppTheme.light.brightness, Brightness.light);
      expect(AppTheme.dark.brightness, Brightness.dark);
    });

    test('light keeps the brand colour Material builds from', () {
      expect(AppTheme.light.colorScheme.primary, AppColor.primary);
    });

    test('dark paints Material\'s own surfaces from the palette', () {
      final ThemeData dark = AppTheme.dark;
      // Clear: the terracotta gradient behind every page shows through.
      expect(dark.scaffoldBackgroundColor, Colors.transparent);
      expect(dark.colorScheme.surface, AppPalette.dark.surface);
      expect(dark.colorScheme.onSurface, AppPalette.dark.textPrimary);
      expect(dark.dialogTheme.backgroundColor, AppPalette.dark.surfaceRaised);
      expect(dark.bottomSheetTheme.backgroundColor, AppPalette.dark.surfaceRaised);
      expect(dark.textTheme.bodyMedium?.color, AppPalette.dark.textPrimary);
    });

    testWidgets('context.palette follows the theme in effect', (tester) async {
      late AppPalette seen;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: Builder(builder: (context) {
          seen = context.palette;
          return const SizedBox();
        }),
      ));
      expect(seen.isDark, isTrue);
      expect(seen, AppPalette.dark);
    });

    testWidgets('outside an app theme it falls back to light rather than failing', (tester) async {
      late AppPalette seen;
      await tester.pumpWidget(Builder(builder: (context) {
        seen = context.palette;
        return const SizedBox();
      }));
      expect(seen, AppPalette.light);
    });
  });

  group('the choice', () {
    test('follows the phone until the person picks, and is remembered', () async {
      final ThemeController first = ThemeController(darkModeReady: true);
      await first.load();
      expect(first.preference, AppThemePreference.system);
      expect(first.themeMode, ThemeMode.system);

      await first.setPreference(AppThemePreference.dark);
      expect(first.themeMode, ThemeMode.dark);

      final ThemeController later = ThemeController(darkModeReady: true);
      await later.load();
      expect(later.preference, AppThemePreference.dark);
    });

    test('while dark mode is not ready the app stays light, whatever was saved', () async {
      SharedPreferences.setMockInitialValues({'appThemePreference': 'dark'});
      final ThemeController controller = ThemeController(darkModeReady: false);
      await controller.load();
      expect(controller.preference, AppThemePreference.dark, reason: 'kept for later');
      expect(controller.themeMode, ThemeMode.light);
    });

    test('dark mode is offered', () {
      expect(kDarkModeReady, isTrue);
    });

    test('an unknown saved value falls back to following the phone', () {
      expect(AppThemePreference.parse('purple'), AppThemePreference.system);
      expect(AppThemePreference.parse(null), AppThemePreference.system);
    });
  });

  group('the Appearance sheet', () {
    Future<ThemeController> open(WidgetTester tester, {Size size = const Size(390, 844)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final ThemeController controller = ThemeController(darkModeReady: true);
      await tester.pumpWidget(ChangeNotifierProvider<ThemeController>.value(
        value: controller,
        child:         ListenableBuilder(
          listenable: controller,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => showAppearanceSheet(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return controller;
    }

    testWidgets('offers system, light and dark, and switches the app at once', (tester) async {
      final ThemeController controller = await open(tester);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(controller.preference, AppThemePreference.dark);
      expect(Theme.of(tester.element(find.text('System'))).brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits a small phone', (tester) async {
      await open(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  });

  group('the whole app follows the theme', () {
    Widget app(ThemeController controller, {bool reduceMotion = true}) => ListenableBuilder(
          listenable: controller,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: controller.themeMode,
            themeAnimationDuration: Duration.zero,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
              child: ThemeReveal(child: PaletteScope(child: child!)),
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => ColoredBox(
                  key: const ValueKey('page'),
                  color: AppColor.cream,
                  child: Center(child: ThemeToggleButton(controller: controller)),
                ),
              ),
            ),
          ),
        );

    Color page(WidgetTester tester) => tester.widget<ColoredBox>(find.byKey(const ValueKey('page'))).color;

    testWidgets('a screen built on AppColor repaints in the new theme', (tester) async {
      final ThemeController controller = ThemeController(darkModeReady: true);
      await controller.setPreference(AppThemePreference.light);
      await tester.pumpWidget(app(controller));
      expect(page(tester), AppPalette.light.background);

      await controller.setPreference(AppThemePreference.dark);
      await tester.pumpAndSettle();
      expect(page(tester), AppPalette.dark.background);
      expect(AppColor.surface, AppPalette.dark.surface);

      await controller.setPreference(AppThemePreference.light);
      await tester.pumpAndSettle();
      expect(page(tester), AppPalette.light.background);
    });

    testWidgets('with motion on, the new theme is revealed from the button', (tester) async {
      final ThemeController controller = ThemeController(darkModeReady: true);
      await controller.setPreference(AppThemePreference.light);
      await tester.pumpWidget(app(controller, reduceMotion: false));

      await tester.runAsync(() async {
        await tester.tap(find.byType(ThemeToggleButton));
        // The picture of the old screen is taken off the test clock.
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      expect(controller.preference, AppThemePreference.dark);
      // Halfway, the old picture still covers part of the screen.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(RawImage), findsOneWidget);
      await tester.pumpAndSettle();
      // The picture is dropped once the animation ends; the reveal started off
      // the test clock, so its last step runs off it too.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      expect(find.byType(RawImage), findsNothing);
      expect(page(tester), AppPalette.dark.background);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the sun and moon button flips between light and dark', (tester) async {
      final ThemeController controller = ThemeController(darkModeReady: true);
      await controller.setPreference(AppThemePreference.light);
      await tester.pumpWidget(app(controller));

      await tester.tap(find.byType(ThemeToggleButton));
      await tester.pumpAndSettle();
      expect(controller.preference, AppThemePreference.dark);
      expect(page(tester), AppPalette.dark.background);

      await tester.tap(find.byType(ThemeToggleButton));
      await tester.pumpAndSettle();
      expect(controller.preference, AppThemePreference.light);
      expect(tester.takeException(), isNull);
    });
  });

  group('the dark page gradient', () {
    bool hasBackdrop(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .any((paint) => paint.painter.runtimeType.toString() == '_PagePainter');

    Future<void> pump(WidgetTester tester, ThemeMode mode) async {
      tester.view.physicalSize = const Size(300, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        home: RepaintBoundary(
          key: const ValueKey('shot'),
          child: PageBackdrop(child: const SizedBox.expand()),
        ),
      ));
    }

    testWidgets('is painted in both: the gradient in dark, the cream with soft colour in light', (tester) async {
      await pump(tester, ThemeMode.dark);
      expect(hasBackdrop(tester), isTrue);
      await pump(tester, ThemeMode.light);
      // The same widgets in both, so a theme switch never remounts the app.
      expect(hasBackdrop(tester), isTrue);
    });

    testWidgets('runs from terracotta at the top to near-black at the bottom, never flat black', (tester) async {
      await pump(tester, ThemeMode.dark);
      final RenderRepaintBoundary boundary =
          tester.renderObject(find.byKey(const ValueKey('shot'))) as RenderRepaintBoundary;
      late ByteData bytes;
      late int width;
      late int height;
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        width = image.width;
        height = image.height;
        bytes = (await image.toByteData())!;
        image.dispose();
      });
      Color at(int x, int y) {
        final int i = (y * width + x) * 4;
        return Color.fromARGB(255, bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
      }

      final Color top = at(width ~/ 2, 4);
      final Color bottom = at(width ~/ 2, height - 4);
      expect(top.r, greaterThan(bottom.r), reason: 'warmer and lighter at the top');
      expect(top.r, greaterThan(top.b * 1.8), reason: 'terracotta, not grey');
      expect(bottom, isNot(const Color(0xFF000000)), reason: 'not black');
      expect(bottom.r + bottom.g + bottom.b, greaterThan(0));
      // The orange glow on the right edge is warmer than the same height at the left.
      expect(at(width - 4, height ~/ 3).r, greaterThan(at(4, height ~/ 3).r));
    });

    test('pages are clear in both themes, so the ground (and the glass on it) shows through', () {
      addTearDown(() => AppPalette.current = AppPalette.light);
      AppPalette.current = AppPalette.dark;
      expect(AppColor.page, Colors.transparent);
      AppPalette.current = AppPalette.light;
      expect(AppColor.page, Colors.transparent);
    });

    test('keeps the grey caption text readable where it sits straight on the gradient', () {
      // The lightest places: the top stop, and the stops with each glow laid on.
      Color over(Color base, Color glow, double strength) => Color.alphaBlend(glow.withValues(alpha: strength), base);
      final List<Color> lightest = [
        kPageWash.first,
        over(kPageWash[1], kPageGlowOrange, kPageGlowOrangeStrength),
        over(kPageWash[1], kPageGlowCream, kPageGlowCreamStrength),
      ];
      for (final Color ground in lightest) {
        expect(_contrast(AppPalette.dark.textSecondary, ground), greaterThanOrEqualTo(4.5), reason: '$ground');
        expect(_contrast(AppPalette.dark.textPrimary, ground), greaterThanOrEqualTo(7), reason: '$ground');
      }
    });
  });
}
