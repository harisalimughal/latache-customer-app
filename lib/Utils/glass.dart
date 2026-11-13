import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/theme/app_palette.dart';

/// Frosted glass for the five tab screens: translucent panels that blur the soft
/// colour behind them, a thin bright edge, and a gentle shadow.
///
/// A screen opts in by building its body inside [GlassPage]. Anything beneath
/// it that draws a card ([SoftCard], [GlassSurface]) then draws it as glass;
/// outside a [GlassPage] every card stays the solid surface it always was, so
/// the pages pushed over a tab are unchanged.
class GlassScope extends InheritedWidget {
  const GlassScope({super.key, required super.child});

  /// Whether [context] sits inside a glass page.
  static bool of(BuildContext context) => context.getInheritedWidgetOfExactType<GlassScope>() != null;

  @override
  bool updateShouldNotify(GlassScope oldWidget) => false;
}

/// A tab's body. The glass and its coloured light now come from the app's
/// page ground ([PageBackdrop]) on every screen, so this only keeps the tabs
/// explicit about being glass pages.
class GlassPage extends StatelessWidget {
  const GlassPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlassScope(child: child);
}

/// What a glass panel that must carry text is tinted with by day: a warm cream,
/// so it still reads as the page's colour showing through rather than as grey.
const Color _warmGlass = Color(0xFFFBE4D4);

bool _isDark(BuildContext context) => (Theme.of(context).extension<AppPalette>() ?? AppPalette.light).isDark;

/// One panel of frosted glass.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding,
    this.margin,
    this.blur = 16,
    this.tint,
    this.edgeColor,
    this.edgeWidth = 1.1,
    this.solidity = 0,
  });

  /// 0 is clear glass; towards 1 it fills in, for a panel that carries a lot
  /// of text (a dialog, a sheet) and must stay easy to read.
  final double solidity;

  /// Replaces the bright edge, e.g. to mark a chosen card.
  final Color? edgeColor;
  final double edgeWidth;

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  /// How strongly what is behind is blurred.
  final double blur;

  /// A colour washed into the glass (a status, an accent), or null for clear.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(context);
    final BorderRadius shape = BorderRadius.circular(radius);
    final Color base = solidity > 0 ? (dark ? AppColor.surface : _warmGlass) : Colors.white;
    final double top = (dark ? 0.12 : 0.66) + ((solidity > 0 ? 0.94 : 0) - (dark ? 0.12 : 0.66)) * solidity;
    final double bottom = (dark ? 0.05 : 0.36) + ((solidity > 0 ? 0.90 : 0) - (dark ? 0.05 : 0.36)) * solidity;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: (dark ? Colors.black : AppColor.primaryDark).withValues(alpha: dark ? 0.28 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: shape,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend((tint ?? Colors.transparent).withValues(alpha: tint == null ? 0 : 0.16), base.withValues(alpha: top)),
                  Color.alphaBlend((tint ?? Colors.transparent).withValues(alpha: tint == null ? 0 : 0.10), base.withValues(alpha: bottom)),
                ],
              ),
              // The bright edge that makes it read as glass.
              border: Border.all(
                color: edgeColor ?? Colors.white.withValues(alpha: dark ? 0.18 : 0.85),
                width: edgeColor == null ? 1.1 : edgeWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The surface of a card that is not an [SoftCard]: frosted glass on a glass
/// page, the solid surface with its shadow anywhere else.
class SolidOrGlass extends StatelessWidget {
  const SolidOrGlass({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding,
    this.shadow = const [],
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// The solid card's shadow; glass draws its own.
  final List<BoxShadow> shadow;

  @override
  Widget build(BuildContext context) => GlassScope.of(context)
      ? GlassSurface(radius: radius, padding: padding, child: child)
      : Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: shadow,
          ),
          child: child,
        );
}

/// A container that is frosted glass on a glass page and the given solid
/// [decoration] anywhere else: for cards that are not a [SoftCard].
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.decoration,
    required this.child,
    this.radius = 22,
    this.margin,
    this.padding,
    this.width,
    this.height,
    this.constraints,
    this.alignment,
    this.clipBehavior = Clip.none,
    this.edgeColor,
    this.edgeWidth = 1.1,
    this.solidity = 0,
  });

  /// 0 is clear glass; towards 1 it fills in (a card full of text).
  final double solidity;

  /// A coloured edge to keep on the glass (a chosen card), or null.
  final Color? edgeColor;
  final double edgeWidth;

  final BoxDecoration decoration;
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final AlignmentGeometry? alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    if (!GlassScope.of(context)) {
      return Container(
        margin: margin,
        padding: padding,
        width: width,
        height: height,
        constraints: constraints,
        alignment: alignment,
        clipBehavior: clipBehavior,
        decoration: decoration,
        child: child,
      );
    }
    Widget glass = GlassSurface(
      radius: radius,
      margin: margin,
      padding: padding,
      edgeColor: edgeColor,
      edgeWidth: edgeWidth,
      solidity: solidity,
      child: alignment == null ? child : Align(alignment: alignment!, child: child),
    );
    if (constraints != null) glass = ConstrainedBox(constraints: constraints!, child: glass);
    if (width != null || height != null) glass = SizedBox(width: width, height: height, child: glass);
    return glass;
  }
}

/// A bar pinned under a screen's content (its main actions): frosted glass
/// with a bright top edge, instead of a solid white strip.
class GlassBar extends StatelessWidget {
  const GlassBar({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.edgeAtBottom = false,
    this.solidity = 0,
  });

  /// 0 is clear glass; towards 1 it fills in (a sheet full of text).
  final double solidity;

  final Widget child;
  final BorderRadius borderRadius;

  /// The bright edge goes under the bar (a header) rather than over it.
  final bool edgeAtBottom;

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(context);
    final BorderSide edge = BorderSide(color: Colors.white.withValues(alpha: dark ? 0.2 : 0.9), width: 1.1);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                (solidity > 0 ? (dark ? AppColor.surface : _warmGlass) : Colors.white)
                    .withValues(alpha: (dark ? 0.12 : 0.70) + ((solidity > 0 ? 0.94 : 0) - (dark ? 0.12 : 0.70)) * solidity),
                (solidity > 0 ? (dark ? AppColor.surface : _warmGlass) : Colors.white)
                    .withValues(alpha: (dark ? 0.07 : 0.52) + ((solidity > 0 ? 0.90 : 0) - (dark ? 0.07 : 0.52)) * solidity),
              ],
            ),
            border: edgeAtBottom ? Border(bottom: edge) : Border(top: edge),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A tappable card made with a [Material]: frosted glass on a glass page, the
/// solid surface anywhere else. The ink of an [InkWell] inside still shows.
class GlassMaterial extends StatelessWidget {
  const GlassMaterial({super.key, required this.child, this.radius = 18});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius shape = BorderRadius.circular(radius);
    if (!GlassScope.of(context)) {
      return Material(color: AppColor.surface, borderRadius: shape, child: child);
    }
    return GlassSurface(
      radius: radius,
      child: Material(type: MaterialType.transparency, borderRadius: shape, child: child),
    );
  }
}

/// The inside of a bottom sheet: frosted glass, filled in enough to read text
/// on. Sheets are opened with a transparent background so this shows.
class GlassSheet extends StatelessWidget {
  const GlassSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlassBar(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        solidity: 0.58,
        child: child,
      );
}

/// A drop-in for [AlertDialog]: a floating panel of frosted glass. The
/// background, shape and tint arguments are accepted and ignored, so existing
/// dialogs convert by changing the name.
class GlassAlertDialog extends StatelessWidget {
  const GlassAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.icon,
    this.titlePadding,
    this.contentPadding,
    this.actionsPadding,
    this.insetPadding = const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
    this.backgroundColor,
    this.surfaceTintColor,
    this.shape,
    this.scrollable = false,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final Widget? icon;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final EdgeInsets insetPadding;
  final Color? backgroundColor;
  final Color? surfaceTintColor;
  final ShapeBorder? shape;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: GlassSurface(
          radius: 26,
          solidity: 0.6,
          child: Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (icon != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Center(child: icon)),
                if (title != null)
                  Padding(
                    padding: titlePadding ?? const EdgeInsets.symmetric(horizontal: 24),
                    child: DefaultTextStyle(style: text.titleLarge ?? const TextStyle(), child: title!),
                  ),
                if (content != null)
                  Flexible(
                    child: SingleChildScrollView(
                      padding: contentPadding ?? EdgeInsets.fromLTRB(24, title == null ? 0 : 12, 24, 0),
                      child: DefaultTextStyle(style: text.bodyMedium ?? const TextStyle(), child: content!),
                    ),
                  ),
                if (actions != null && actions!.isNotEmpty)
                  Padding(
                    padding: actionsPadding ?? const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 4,
                      runSpacing: 4,
                      children: actions!,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
