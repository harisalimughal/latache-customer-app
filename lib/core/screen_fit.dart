import 'package:flutter/widgets.dart';

/// Makes a narrow phone show the same layout a regular one does, only a
/// little smaller, instead of the same sizes crowded into less room.
///
/// The screens are laid out for phones about [designWidth] wide. On anything
/// narrower (a 360-wide phone, say) the whole app is laid out at that width
/// and scaled down to fit: text, icons, padding and cards keep their
/// proportions, so nothing wraps, truncates or overflows that would not on a
/// larger phone. The phone's own font-size setting still applies on top.
/// Regular phones and tablets are left exactly as they are.
class ScreenFit extends StatelessWidget {
  const ScreenFit({super.key, required this.child});

  final Widget child;

  /// The width the screens are designed at, in logical pixels.
  static const double designWidth = 400;

  /// Never shrink further than this, so text stays easy to read.
  static const double minScale = 0.8;

  /// How much a screen [width] wide is scaled by; 1 for regular phones.
  static double scaleFor(double width) =>
      width <= 0 || width >= designWidth ? 1 : (width / designWidth).clamp(minScale, 1.0);

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final double scale = scaleFor(media.size.width);
    if (scale == 1) return child;

    final Size size = media.size / scale;
    return MediaQuery(
      data: media.copyWith(
        size: size,
        devicePixelRatio: media.devicePixelRatio * scale,
        padding: media.padding / scale,
        viewPadding: media.viewPadding / scale,
        viewInsets: media.viewInsets / scale,
        systemGestureInsets: media.systemGestureInsets / scale,
      ),
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    );
  }
}
