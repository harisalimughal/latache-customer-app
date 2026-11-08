import 'package:flutter/material.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';

/// The app's loading skeletons.
///
/// A spinner says "something is happening"; a skeleton says "*this* is
/// happening, and here is the shape of what is coming". Every list and card in
/// the app is a known shape, so the wait is spent drawing that shape in grey
/// rather than covering the page with [DataLoading]'s white sheet.
///
/// Use it in three pieces:
///
/// ```dart
/// Shimmer(                       // 1. one animation for the whole block
///   child: Column(children: [
///     ShimmerBox(height: 42, width: 42, shape: BoxShape.circle),
///     ShimmerLine(widthFactor: 0.6),   // 2. the placeholders
///   ]),
/// )
/// ```
///
/// and [SkeletonList] / [SkeletonGrid] (3.) when the same placeholder repeats.
///
/// The sweep is painted once by the [Shimmer] ancestor and masked over
/// everything beneath it, so a screenful of placeholders costs one animation
/// and they all move together instead of each shimmering on its own clock.

/// Base tone of a placeholder.
///
/// A warm taupe, not the page's own [AppColor.fieldFill]: most skeletons sit
/// inside a white [SoftCard], and a fill that light is barely distinguishable
/// from the card under it — the placeholders read as a faint smudge rather
/// than as the shape of what is coming. This is a step darker, so it shows on
/// white and on the cream page alike while staying inside the warm palette.
Color get kSkeletonBase => AppColor.shimmerBase;

/// The lighter band that travels across the base. Far enough above it that the
/// sweep is legible, and still warm rather than a grey-white flash.
Color get kSkeletonHighlight => AppColor.shimmerHighlight;

/// Wraps a subtree of [ShimmerBox]es and sweeps a highlight across them.
///
/// Set [enabled] to false to hold the placeholders still — a page that has
/// stopped loading but is still showing its skeleton (an error, say) should
/// not keep promising that something is on its way.
class Shimmer extends StatefulWidget {
  const Shimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 1400),
    this.baseColor,
    this.highlightColor,
  });

  final Widget child;
  final bool enabled;
  final Duration duration;
  /// The skeleton's colours; the theme's when not given.
  final Color? baseColor;
  final Color? highlightColor;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant Shimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled == oldWidget.enabled) return;
    // Stopping matters as much as starting: a repeating controller left
    // running keeps the whole tree rebuilding every frame for a page nobody is
    // waiting on any more.
    if (widget.enabled) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShimmerScope(
    baseColor: (widget.baseColor ?? kSkeletonBase),
    child: AnimatedBuilder(
      animation: _controller,
      // The subtree is built once and reused every frame — only the shader
      // moves, so a long list of placeholders is not rebuilt 60 times a second.
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (Rect bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [(widget.baseColor ?? kSkeletonBase), (widget.highlightColor ?? kSkeletonHighlight), (widget.baseColor ?? kSkeletonBase)],
          stops: const [0.25, 0.5, 0.75],
          // Slides a full width to either side, so the highlight enters and
          // leaves off-screen instead of appearing in the middle.
          transform: _SlideGradient(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    ),
  );
}

/// Moves the gradient from one edge of the painted area to the other.
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  /// 0 → 1 over one sweep.
  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (progress * 2 - 1), 0, 0);
}

/// Carries the base tone down to the placeholders, so a [Shimmer] with a
/// custom [Shimmer.baseColor] tints everything under it without every
/// placeholder having to be told.
class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.baseColor, required super.child});

  final Color baseColor;

  static Color baseOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>()?.baseColor ??
      kSkeletonBase;

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) =>
      baseColor != oldWidget.baseColor;
}

/// One grey placeholder. The building block everything else here is made of.
///
/// Works outside a [Shimmer] too — it just sits still, which is the right
/// thing for a single quiet placeholder such as an avatar waiting on its
/// image.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.height = 14,
    this.width,
    this.radius = 8,
    this.shape = BoxShape.rectangle,
    this.margin,
  });

  /// A round placeholder for avatars: pass the same value as [height] for the
  /// width, or leave the width null to make it square.
  const ShimmerBox.circle({super.key, required double size, this.margin})
    : height = size,
      width = size,
      radius = 0,
      shape = BoxShape.circle;

  final double height;
  final double? width;
  final double radius;
  final BoxShape shape;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: shape == BoxShape.circle ? (width ?? height) : width,
    margin: margin,
    decoration: BoxDecoration(
      color: _ShimmerScope.baseOf(context),
      shape: shape,
      borderRadius: shape == BoxShape.circle
          ? null
          : BorderRadius.circular(radius),
    ),
  );
}

/// A placeholder line of text. [widthFactor] is a share of the available
/// width, which is what lets a stack of lines look like a paragraph — full
/// lines with a short last one — instead of a grey block.
///
/// Being a fraction, it needs a bounded width: inside a [Row] it must be
/// wrapped in an [Expanded], or the row will have no width to take a share of.
/// For a label beside a [Spacer], reach for a fixed-width [ShimmerBox] instead.
class ShimmerLine extends StatelessWidget {
  const ShimmerLine({
    super.key,
    this.widthFactor = 1,
    this.height = 12,
    this.radius = 6,
  });

  final double widthFactor;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    alignment: Alignment.centerLeft,
    widthFactor: widthFactor.clamp(0.05, 1),
    child: ShimmerBox(height: height, radius: radius),
  );
}

/// A paragraph of [lines], the last one short so it reads as text.
class ShimmerParagraph extends StatelessWidget {
  const ShimmerParagraph({
    super.key,
    this.lines = 3,
    this.height = 11,
    this.spacing = 8,
    this.lastLineFactor = 0.55,
  });

  final int lines;
  final double height;
  final double spacing;
  final double lastLineFactor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (int i = 0; i < lines; i++) ...[
        if (i > 0) SizedBox(height: spacing),
        ShimmerLine(
          height: height,
          widthFactor: i == lines - 1 ? lastLineFactor : 1,
        ),
      ],
    ],
  );
}

/// [count] copies of one placeholder row, wrapped in a single [Shimmer].
///
/// The usual way to skeleton a list: hand it the card shape and how many rows
/// to promise.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    required this.itemBuilder,
    this.count = 3,
    this.spacing = 0,
    this.padding = EdgeInsets.zero,
    this.enabled = true,
  });

  /// One row. Given the index so a list can vary its placeholder widths and
  /// avoid looking like a printed pattern.
  final Widget Function(BuildContext context, int index) itemBuilder;

  final int count;
  final double spacing;
  final EdgeInsetsGeometry padding;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Shimmer(
    enabled: enabled,
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            itemBuilder(context, i),
          ],
        ],
      ),
    ),
  );
}

/// The grid counterpart of [SkeletonList], laid out on the same delegate as
/// the real grid so the placeholders land where the tiles will.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    super.key,
    required this.itemBuilder,
    required this.gridDelegate,
    this.count = 9,
    this.padding = EdgeInsets.zero,
    this.enabled = true,
  });

  final Widget Function(BuildContext context, int index) itemBuilder;
  final SliverGridDelegate gridDelegate;
  final int count;
  final EdgeInsetsGeometry padding;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Shimmer(
    enabled: enabled,
    child: GridView.builder(
      shrinkWrap: true,
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: gridDelegate,
      itemBuilder: itemBuilder,
    ),
  );
}

/// A placeholder inside the app's own card — same white fill, hairline and
/// warm shadow as the real thing, so the page does not visibly change shape
/// when the data lands.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      SoftCard(padding: padding, margin: margin, radius: radius, child: child);
}
