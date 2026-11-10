import 'package:flutter/material.dart';
import 'package:latache/core/theme/app_palette.dart';

// =============================================================================
// THE DARK PAGE GRADIENT: change its colours here.
//
// Dark mode paints this behind every page; light mode keeps its flat cream.
// It is three layers, from back to front:
//   1. a straight top-to-bottom wash        -> kPageWash / kPageWashStops
//   2. an orange glow on the right edge     -> kPageGlowOrange
//   3. a soft cream glow low on the left    -> kPageGlowCream
//
// Text sits straight on this in places, so keep the glows soft: at the
// strengths below the grey caption text still passes WCAG AA (4.5:1). Making a
// glow stronger, or the wash lighter, will start to hurt readability.
// =============================================================================

/// Top to bottom. The top is a deep terracotta so it flows out of the
/// terracotta page headers; the bottom settles into a warm near-black.
const List<Color> kPageWash = [
  Color(0xFF52241A), // top: deep terracotta
  Color(0xFF34190F), // middle: rust brown
  Color(0xFF1A100C), // bottom: warm near-black
];

/// Where each colour of [kPageWash] sits, 0 = top of the screen, 1 = bottom.
const List<double> kPageWashStops = [0.0, 0.45, 1.0];

/// The orange glow, centred on the right edge about a third of the way down.
const Color kPageGlowOrange = Color(0xFFC2552E);
const double kPageGlowOrangeStrength = 0.28; // 0 = off, 1 = solid

/// The cream ("white") glow, low on the left.
const Color kPageGlowCream = Color(0xFFFFE3C4);
const double kPageGlowCreamStrength = 0.10; // 0 = off, 1 = solid

/// The ground every page stands on in dark mode: the gradient above, painted
/// the size of the *screen* and anchored to its top, so a page that sits above
/// the bottom bar lines up exactly with the tab page behind it and nothing
/// jumps when one is pushed over the other. Light mode returns [child] as is.
///
/// Pages ask for it by using `AppColor.page` as their scaffold colour (clear in
/// dark). It is painted once behind the whole app (`MaterialApp.builder`) and
/// again behind each page that slides in ([PageBackdropTransitions]), so a
/// see-through page never shows the page underneath it while it moves.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
    // The same widgets in light and dark, only the painter differs: returning the
    // bare child in light would change the tree on every theme switch and
    // remount the whole app, so each screen would load its data again.
    return CustomPaint(
      painter: palette.isDark ? _PagePainter(MediaQuery.sizeOf(context)) : null,
      child: child,
    );
  }
}

class _PagePainter extends CustomPainter {
  const _PagePainter(this.screen);

  final Size screen;

  @override
  void paint(Canvas canvas, Size size) {
    // The gradient is laid out on the whole screen, but only this box is painted.
    canvas.clipRect(Offset.zero & size);
    final Rect rect = Offset.zero & screen;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: kPageWash,
          stops: kPageWashStops,
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(1.0, -0.35),
          radius: 1.0,
          colors: [
            kPageGlowOrange.withValues(alpha: kPageGlowOrangeStrength),
            kPageGlowOrange.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-1.0, 0.7),
          radius: 0.85,
          colors: [
            kPageGlowCream.withValues(alpha: kPageGlowCreamStrength),
            kPageGlowCream.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_PagePainter old) => old.screen != screen;
}

/// The platform's usual page transition, with [PageBackdrop] painted behind
/// each page, so a page is never see-through while it slides in or out.
class PageBackdropTransitions extends PageTransitionsBuilder {
  const PageBackdropTransitions();

  static const PageTransitionsTheme _platform = PageTransitionsTheme();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _platform.buildTransitions(route, context, animation, secondaryAnimation, PageBackdrop(child: child));
}
