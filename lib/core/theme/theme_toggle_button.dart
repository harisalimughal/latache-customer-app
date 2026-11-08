import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/core/theme/theme_reveal.dart';

/// The sun / moon switch in the header.
///
/// Shows a sun in light mode and a crescent moon with stars in dark. Tapping it
/// morphs one into the other (the rays draw in and turn, a shadow slides over
/// the sun to carve the crescent, the stars twinkle in) while the new theme
/// spreads across the screen from the button ([ThemeReveal]).
///
/// A tap always flips what is on screen; following the phone is chosen in
/// Profile, Appearance.
class ThemeToggleButton extends StatefulWidget {
  const ThemeToggleButton({
    super.key,
    required this.controller,
    this.size = 38,
    this.radius = 13,
    this.semanticLabelDark = 'Switch to dark mode',
    this.semanticLabelLight = 'Switch to light mode',
  });

  final ThemeController controller;
  final double size;
  final double radius;
  final String semanticLabelDark;
  final String semanticLabelLight;

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton> with SingleTickerProviderStateMixin {
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  bool? _dark;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    if (_dark == null) {
      _morph.value = dark ? 1 : 0;
    } else if (dark != _dark) {
      _morph.animateTo(dark ? 1 : 0, curve: Curves.easeInOutBack);
    }
    _dark = dark;
  }

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final Offset center =
        box == null ? Offset.zero : box.localToGlobal(box.size.center(Offset.zero));
    ThemeReveal.run(
      context,
      center: center,
      apply: () => widget.controller.setPreference(dark ? AppThemePreference.light : AppThemePreference.dark),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: dark ? widget.semanticLabelLight : widget.semanticLabelDark,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _morph,
          builder: (context, _) {
            final double t = _morph.value.clamp(0.0, 1.0);
            return Container(
              height: widget.size,
              width: widget.size,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                // A warm glow by day, a cool one by night.
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(const Color(0x55FFC86B), const Color(0x408AB0F7), t)!,
                    blurRadius: 14,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: CustomPaint(painter: _SunMoonPainter(_morph.value)),
            );
          },
        ),
      ),
    );
  }
}

/// Draws the sun at 0 and the crescent moon at 1, and everything between.
class _SunMoonPainter extends CustomPainter {
  _SunMoonPainter(this.raw);

  /// May overshoot 0..1 (the back-out curve), which gives the morph its bounce.
  final double raw;

  static const Color _sun = Color(0xFFFFD27A);
  static const Color _moon = Color(0xFFF6EFE6);

  @override
  void paint(Canvas canvas, Size size) {
    final double t = raw.clamp(0.0, 1.0);
    final Offset c = size.center(Offset.zero);
    final double unit = size.shortestSide;
    final Color body = Color.lerp(_sun, _moon, t)!;

    canvas.save();
    // The whole mark turns a quarter as it changes.
    canvas.translate(c.dx, c.dy);
    canvas.rotate(raw * math.pi / 2);
    canvas.translate(-c.dx, -c.dy);

    // The disc grows a little as it becomes the moon.
    final double r = unit * (0.17 + 0.07 * t);

    // Rays: drawn in towards the disc and faded as the moon arrives.
    final double rayAlpha = (1 - t * 1.6).clamp(0.0, 1.0);
    if (rayAlpha > 0) {
      final Paint ray = Paint()
        ..color = _sun.withValues(alpha: rayAlpha)
        ..strokeWidth = unit * 0.06
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final double a = i * math.pi / 4;
        final Offset dir = Offset(math.cos(a), math.sin(a));
        final double from = r + unit * 0.07;
        final double to = from + unit * 0.09 * (1 - t);
        canvas.drawLine(c + dir * from, c + dir * to, ray);
      }
    }

    // The disc, with a shadow sliding in from the top right to carve the crescent.
    final Path disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final double shift = r * (2.4 - 1.5 * t);
    final Path bite = Path()
      ..addOval(Rect.fromCircle(center: c + Offset(shift * 0.62, -shift * 0.62), radius: r * 0.92));
    final Path shape = t <= 0 ? disc : Path.combine(PathOperation.difference, disc, bite);
    canvas.drawPath(shape, Paint()..color = body);
    canvas.restore();

    // Stars twinkle in around the moon (not rotated, so they stay put).
    final double starAlpha = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    if (starAlpha > 0) {
      final Paint star = Paint()..color = _moon.withValues(alpha: starAlpha);
      void sparkle(Offset at, double s) {
        final Path p = Path()
          ..moveTo(at.dx, at.dy - s)
          ..quadraticBezierTo(at.dx, at.dy, at.dx + s, at.dy)
          ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + s)
          ..quadraticBezierTo(at.dx, at.dy, at.dx - s, at.dy)
          ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - s);
        canvas.drawPath(p, star);
      }

      sparkle(c + Offset(unit * 0.2, -unit * 0.2), unit * 0.07 * starAlpha);
      sparkle(c + Offset(unit * 0.27, unit * 0.04), unit * 0.045 * starAlpha);
    }
  }

  @override
  bool shouldRepaint(_SunMoonPainter old) => old.raw != raw;
}
