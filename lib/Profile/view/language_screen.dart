import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/core/session.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Picks the language the app, its notifications and its emails are in.
///
/// Each language is written in itself — someone looking for Darija is looking
/// for "الدارجة", not for "Moroccan Darija" — with the English name underneath
/// so the list is still navigable by someone who has landed in a language they
/// cannot read, which is exactly how people end up on this screen.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LocaleController? locales = context.watch<LocaleController?>();
    final AppLocalizations text = AppLocalizations.of(context);
    final bool signedIn = context.read<SessionViewModel?>()?.isMember ?? false;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: text.languageName),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageHeading(
                        title: text.languagePickerTitle,
                        subtitle: text.languagePickerSubtitle,
                      ),
                      const SizedBox(height: 18),
                      for (final AppLocale locale in AppLocale.values)
                        _LanguageRow(
                          locale: locale,
                          selected:
                              locale ==
                              (locales?.current ?? AppLocale.fallback),
                          onTap: () =>
                              locales?.change(locale, signedIn: signedIn),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  final AppLocale locale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        radius: 16,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.nativeName,
                    // The name is in its own script, so it reads in its own
                    // direction whichever way the rest of the screen runs.
                    textDirection: locale.isRightToLeft
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: AppFonts.body(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    locale.englishName,
                    textDirection: TextDirection.ltr,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 22,
              color: selected ? AppColor.primary : AppColor.fieldBorder,
            ),
          ],
        ),
      ),
    ),
  );
}
