import 'package:flutter/material.dart';

/// Widest the content column is allowed to get. Past this the cards stop
/// stretching and centre instead, so tablets and landscape phones read like a
/// wide phone rather than one very long line of text.
const double kMaxContentWidth = 560;

/// Centres [child] and caps how wide it may grow. Used inside the full-bleed
/// header as well as the scrolling body, so both stay in the same column.
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = kMaxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// How many category tiles fit across [width]. Three on a phone, more once
/// there is room, so the tiles keep a comfortable size instead of stretching.
int gridColumnsFor(double width, {double targetTileWidth = 112}) =>
    (width / targetTileWidth).floor().clamp(3, 5);

/// Text scale factor, clamped. Accessibility sizes above [max] would blow the
/// fixed-height tiles apart; capping keeps them legible and intact.
double clampedTextScale(BuildContext context, {double max = 1.3}) =>
    MediaQuery.textScalerOf(context).scale(1).clamp(1.0, max);
