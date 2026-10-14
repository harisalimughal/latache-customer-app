import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// Custom nav bar for [PersistentTabView].
///
/// The selected tab lifts into a warm terracotta-tinted pill, swaps its
/// outlined icon for the filled one and bolds its label; everything else stays
/// quiet. Colors, icons and label styles come from each tab's [ItemConfig], so
/// the theme lives with the tab definitions in `DashboardScreen`.
class LatacheNavBar extends StatelessWidget {
  const LatacheNavBar({
    super.key,
    required this.navBarConfig,
    this.navBarDecoration = const NavBarDecoration(),
    this.height,
  });

  final NavBarConfig navBarConfig;
  final NavBarDecoration navBarDecoration;
  final double? height;

  @override
  Widget build(BuildContext context) => DecoratedNavBar(
    decoration: navBarDecoration,
    height: height,
    child: Row(
      children: [
        for (int index = 0; index < navBarConfig.items.length; index++)
          Expanded(
            child: _NavBarItem(
              item: navBarConfig.items[index],
              selected: navBarConfig.selectedIndex == index,
              onTap: () {
                HapticFeedback.selectionClick();
                navBarConfig.onItemSelected(index);
              },
            ),
          ),
      ],
    ),
  );
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ItemConfig item;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 260);
  static const Curve _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final Color contentColor = selected
        ? item.activeForegroundColor
        : item.inactiveForegroundColor;

    return Semantics(
      button: true,
      selected: selected,
      label: item.title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: item.activeForegroundColor.withValues(alpha: 0.06),
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: _duration,
          curve: _curve,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? item.activeBackgroundColor
                : item.inactiveBackgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // A hair of lift on the selected icon keeps the row from
              // reading as five identical blocks.
              AnimatedSlide(
                duration: _duration,
                curve: _curve,
                offset: selected ? const Offset(0, -0.06) : Offset.zero,
                child: AnimatedScale(
                  duration: _duration,
                  curve: _curve,
                  scale: selected ? 1.06 : 1,
                  child: IconTheme(
                    data: IconThemeData(
                      size: item.iconSize,
                      color: contentColor,
                    ),
                    child: selected ? item.icon : item.inactiveIcon,
                  ),
                ),
              ),
              if (item.title != null) ...[
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: _duration,
                  curve: _curve,
                  // Through the font helper rather than `copyWith`: the
                  // selected and resting weights are different font files.
                  style: AppFonts.body(
                    textStyle: item.textStyle,
                    color: contentColor,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                  child: Text(
                    item.title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
