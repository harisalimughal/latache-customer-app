import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';

/// The app's loading mark: three dots rising and falling in turn. It fills the
/// box it is given (a SizedBox, a button's slot) and defaults to 24 when it
/// has none, so it drops in wherever a circular spinner used to be. Holds
/// still when the phone asks for reduced motion.
class AppSpinner extends StatefulWidget {
  const AppSpinner({super.key, this.color});

  final Color? color;

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 0.35;
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.color ?? AppColor.primary;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.hasBoundedWidth ? constraints.maxWidth : 24;
        final double height = constraints.hasBoundedHeight ? constraints.maxHeight : 24;
        final double size = width < height ? width : height;
        final double dot = size * 0.24;
        return SizedBox(
          width: width,
          height: height,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(width: dot * 0.35),
                    _Dot(size: dot, color: color, lift: _lift(i), travel: size * 0.22),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 0..1: how far dot [i] is through its rise, each a third of a cycle behind
  /// the one before.
  double _lift(int i) {
    final double t = (_controller.value - i * 0.16) % 1.0;
    // One smooth bump in the first half of its cycle, rest for the other half.
    return t < 0.5 ? Curves.easeInOut.transform(t < 0.25 ? t * 4 : (0.5 - t) * 4) : 0;
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color, required this.lift, required this.travel});

  final double size;
  final Color color;
  final double lift;
  final double travel;

  @override
  Widget build(BuildContext context) => Transform.translate(
        offset: Offset(0, -travel * lift),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.45 + 0.55 * lift),
          ),
        ),
      );
}
