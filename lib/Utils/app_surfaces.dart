import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';

/// The surface language shared by the dashboard tabs.
///
/// Home and Tasks are the two busiest screens in the app, and they only read
/// as one product if their cards, badges and section headings are cut from the
/// same cloth. Everything visual that both tabs need lives here so a tweak
/// lands on both at once.

/// Hairline around a card. A hair warmer and lighter than [AppColor.fieldBorder]
/// so it defines the edge without competing with the shadow underneath.
Color get kCardBorder => AppColor.cardBorder;

/// Stands for "the theme's card border" as [SoftCard]'s default, which has to
/// be a constant; `null` still means no border.
const Color _themeBorder = Color(0x00C0FFEE);

/// Warm elevation. The shadows are tinted with the brand brown rather than
/// black — on a cream page a neutral grey shadow reads as dirt.
class AppShadows {
  const AppShadows._();

  /// Cards resting on the cream page.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F7A331F), blurRadius: 18, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// Cards floating on the terracotta header, where a light shadow would be
  /// invisible — this one is deeper so they lift off the gradient.
  static const List<BoxShadow> onHeader = [
    BoxShadow(color: Color(0x2E4A1D0F), blurRadius: 20, offset: Offset(0, 10)),
  ];

  /// Terracotta-tinted glow under filled pills and the header panel itself.
  static const List<BoxShadow> primary = [
    BoxShadow(color: Color(0x33994328), blurRadius: 16, offset: Offset(0, 8)),
  ];
}

/// Soft tint used behind icons and chips, keyed off a brand colour.
BoxDecoration softTint(
  Color color, {
  double radius = 14,
  double alpha = 0.10,
}) => BoxDecoration(
  color: color.withValues(alpha: alpha),
  borderRadius: BorderRadius.circular(radius),
);

/// White card with the standard radius, hairline and warm shadow. Every block
/// on both tabs is one of these, which is what keeps the rhythm even.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.radius = 18,
    this.color,
    this.gradient,
    this.borderColor = _themeBorder,
    this.shadows = AppShadows.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    // On a glass page, a card with no colour or gradient of its own is glass.
    if ((this.color == null || this.color == AppColor.surface) && gradient == null && GlassScope.of(context)) {
      return GlassSurface(radius: radius, margin: margin, padding: padding, child: child);
    }
    final Color color = this.color ?? AppColor.surface;
    return Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: borderColor == null
          ? null
          : Border.all(
              color: borderColor == _themeBorder
                  ? kCardBorder
                  : borderColor!,
            ),
      boxShadow: shadows,
    ),
    child: child,
  );
  }
}

/// Rounded-square icon holder. [solid] fills it with the brand gradient for
/// the one badge per card that should carry weight; the rest stay tinted.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 46,
    this.iconSize = 22,
    this.radius = 14,
    this.color,
    this.solid = false,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final double radius;
  final Color? color;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final Color color = this.color ?? AppColor.primary;
    return Container(
    height: size,
    width: size,
    decoration: BoxDecoration(
      color: solid ? null : color.withValues(alpha: 0.10),
      gradient: solid
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColor.primaryLight, color],
            )
          : null,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: solid ? AppShadows.primary : null,
    ),
    child: Icon(icon, size: iconSize, color: solid ? Colors.white : color),
  );
  }
}

/// The question that opens a step of a flow, with the line of guidance under
/// it. Set in the brand's display serif — that is what separates "the page is
/// asking you something" from the [SectionHeading]s further down it.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: AppFonts.heading(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: AppColor.primary,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(
          subtitle!,
          style: AppFonts.body(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w500,
            color: AppColor.textSecondary,
          ),
        ),
      ],
    ],
  );
}

/// Section label with a short gradient rule in front of it. The rule is what
/// separates one block of the page from the next without a divider line.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.serif = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Sets the title in the display serif with no rule in front of it — the
  /// Home tab's editorial look. Every other screen keeps the rule.
  final bool serif;

  @override
  Widget build(BuildContext context) =>
      serif ? _serifHeading() : _ruledHeading();

  Widget _serifHeading() => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppFonts.heading(
                fontSize: 24,
                height: 1.15,
                color: AppColor.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                style: AppFonts.body(
                  fontSize: 12.5,
                  height: 1.25,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 8), trailing!],
    ],
  );

  Widget _ruledHeading() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 4,
        height: subtitle == null ? 20 : 34,
        margin: const EdgeInsetsDirectional.only(top: 2, end: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.brand, AppColor.sand],
          ),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppFonts.body(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                height: 1.15,
                letterSpacing: -0.2,
                color: AppColor.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                style: AppFonts.body(
                  fontSize: 12.5,
                  height: 1.25,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 8), trailing!],
    ],
  );
}

/// The quiet "View All" affordance next to a [SectionHeading].
class GhostPill extends StatelessWidget {
  const GhostPill({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
    decoration: softTint(AppColor.primary, radius: 20, alpha: 0.08),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
        Icon(
          icon ?? Icons.arrow_forward_rounded,
          size: 15,
          color: AppColor.primary,
        ),
      ],
    ),
  );
}

/// Small icon + label chip used for metadata (ratings, dates, distances).
class MetaChip extends StatelessWidget {
  const MetaChip({
    super.key,
    required this.icon,
    required this.label,
    this.color,
    this.background,
    this.bold = false,
    this.iconSize = 13,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? background;
  final bool bold;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Color color = this.color ?? AppColor.textSecondary;
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
              fontSize: 11.5,
              height: 1.2,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );

    if (background == null) return row;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: row,
    );
  }
}

/// Blurred colour wash used as decoration inside the header panel. A plain
/// gradient is flat; two of these behind it give the panel some depth.
class SoftGlow extends StatelessWidget {
  const SoftGlow({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    ),
  );
}

/// The bar a form's call-to-action sits in, pinned under the scrolling content
/// so the next step is always reachable — however far down the page the user
/// is, and whether or not the keyboard is up.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlassBar(
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: MaxWidthBox(child: child),
      ),
    ),
  );
}

/// Centred icon + message shown where a list has nothing in it yet.
class EmptyStateBox extends StatelessWidget {
  const EmptyStateBox({super.key, required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 34),
    // Full width on purpose. A Column takes its children's width, and almost
    // every page here puts this inside a `Column(crossAxisAlignment: start)` —
    // which would leave the icon and the message hugging the left edge instead
    // of centred under the list they are standing in for.
    child: SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            height: 62,
            width: 62,
            decoration: softTint(AppColor.primary, radius: 31, alpha: 0.07),
            child: Icon(icon, size: 26, color: AppColor.primaryLight),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
