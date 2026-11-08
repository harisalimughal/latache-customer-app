import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Switches the theme with a circular reveal: the new look spreads out from
/// the point that was tapped, over a still picture of the old one.
///
/// Sits directly under `MaterialApp`, through `MaterialApp.builder`. Anything
/// below starts a switch with [ThemeReveal.run].
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({super.key, required this.child});

  final Widget child;

  /// Takes a picture of the screen, calls [apply] to switch the theme, then
  /// uncovers the new theme from [center] (global coordinates). Without a
  /// [ThemeReveal] above, or when motion is reduced, it just calls [apply].
  static Future<void> run(BuildContext context, {required Offset center, required VoidCallback apply}) async {
    final _ThemeRevealState? state = context.findAncestorStateOfType<_ThemeRevealState>();
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (state == null || reduceMotion) {
      apply();
      return;
    }
    await state._run(center, apply);
  }

  @override
  State<ThemeReveal> createState() => _ThemeRevealState();
}

class _ThemeRevealState extends State<ThemeReveal> with SingleTickerProviderStateMixin {
  final GlobalKey _boundary = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final Animation<double> _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

  ui.Image? _before;
  Offset _center = Offset.zero;

  Future<void> _run(Offset center, VoidCallback apply) async {
    if (_controller.isAnimating) return;
    final RenderRepaintBoundary? boundary = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (boundary == null || box == null || !boundary.hasSize) {
      apply();
      return;
    }
    ui.Image picture;
    try {
      picture = await boundary.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    } catch (_) {
      apply();
      return;
    }
    if (!mounted) {
      picture.dispose();
      return;
    }
    setState(() {
      _before = picture;
      _center = box.globalToLocal(center);
    });
    apply();
    await _controller.forward(from: 0);
    if (!mounted) return;
    setState(() => _before = null);
    picture.dispose();
  }

  @override
  void dispose() {
    _controller.dispose();
    _before?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.passthrough,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (_before != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => ClipPath(
                    clipper: _HoleClipper(center: _center, progress: _progress.value),
                    child: RawImage(image: _before, fit: BoxFit.fill),
                  ),
                ),
              ),
            ),
        ],
      );
}

/// The old picture with a growing round hole in it, centred on the tap.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper({required this.center, required this.progress});

  final Offset center;
  final double progress;

  @override
  Path getClip(Size size) {
    // Far enough to clear the furthest corner.
    final double reach = [
      center,
      center - Offset(size.width, 0),
      center - Offset(0, size.height),
      center - Offset(size.width, size.height),
    ].map((offset) => offset.distance).reduce(math.max);
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(Rect.fromCircle(center: center, radius: reach * progress)),
    );
  }

  @override
  bool shouldReclip(_HoleClipper old) => old.progress != progress || old.center != center;
}
