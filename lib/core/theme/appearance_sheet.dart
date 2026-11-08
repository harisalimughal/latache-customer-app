import 'package:flutter/material.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/core/theme/app_palette.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// The label of each choice, for the Profile row's subtitle too.
String appearanceLabel(AppLocalizations text, AppThemePreference preference) =>
    switch (preference) {
      AppThemePreference.system => text.appearanceSystem,
      AppThemePreference.light => text.appearanceLight,
      AppThemePreference.dark => text.appearanceDark,
    };

/// Opens the Appearance choice: follow the phone, or always light or dark.
Future<void> showAppearanceSheet(BuildContext context) {
  final ThemeController controller = context.read<ThemeController>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => AppearanceSheet(controller: controller),
  );
}

class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations text = AppLocalizations.of(context);
    return SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                text.appearanceTitle,
                style: AppFonts.heading(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text.appearanceSubtitle,
                style: AppFonts.body(
                  fontSize: 13.5,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (final AppThemePreference choice
                      in AppThemePreference.values) ...[
                    if (choice != AppThemePreference.values.first)
                      const SizedBox(width: 10),
                    Expanded(
                      child: _Choice(
                        label: appearanceLabel(text, choice),
                        preference: choice,
                        selected: controller.preference == choice,
                        onTap: () => controller.setPreference(choice),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                controller.preference == AppThemePreference.system
                    ? text.appearanceFollowsPhone
                    : text.appearanceStays,
                textAlign: TextAlign.center,
                style: AppFonts.body(
                  fontSize: 12.5,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.preference,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppThemePreference preference;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? palette.primary : palette.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: AspectRatio(
                aspectRatio: 0.72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: switch (preference) {
                    AppThemePreference.light => const _MiniScreen(
                      AppPalette.light,
                    ),
                    AppThemePreference.dark => const _MiniScreen(
                      AppPalette.dark,
                    ),
                    AppThemePreference.system => const Row(
                      children: [
                        Expanded(
                          child: _MiniScreen(AppPalette.light, split: true),
                        ),
                        Expanded(
                          child: _MiniScreen(AppPalette.dark, split: true),
                        ),
                      ],
                    ),
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 18,
                  color: selected ? palette.primary : palette.border,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected
                          ? palette.textPrimary
                          : palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A tiny drawing of an app screen in [palette]: header, a card, a button.
/// The System choice shows half of each, cut down the middle.
class _MiniScreen extends StatelessWidget {
  const _MiniScreen(this.palette, {this.split = false});

  final AppPalette palette;
  final bool split;

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, Color color) => FractionallySizedBox(
      widthFactor: width,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
    // Drawn at a fixed size and scaled to the space it gets, so the little
    // screen keeps its proportions and can never overflow on a small phone.
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: split ? 45 : 90,
        height: 125,
        child: ColoredBox(
          color: palette.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 34,
                decoration: BoxDecoration(gradient: palette.brandGradient),
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 7),
                alignment: Alignment.bottomLeft,
                child: bar(
                  split ? 0.9 : 0.55,
                  palette.onBrand.withValues(alpha: 0.85),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(split ? 4 : 7),
                child: Container(
                  padding: EdgeInsets.all(split ? 4 : 6),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      bar(0.8, palette.textPrimary.withValues(alpha: 0.8)),
                      const SizedBox(height: 4),
                      bar(0.55, palette.textSecondary.withValues(alpha: 0.7)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (!(split)) ...[
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: palette.tint,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(child: bar(0.7, palette.primary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 0, 7, 8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: palette.brandGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
