import 'package:flutter/material.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/core/session.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Opens the language list. Picking one switches the whole app at once and,
/// when signed in, saves it on the account.
Future<void> showLanguageSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: AppColor.surface,
  isScrollControlled: true,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
  ),
  builder: (_) => const LanguageSheet(),
);

class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final LocaleController? locales = context.watch<LocaleController?>();
    final AppLocalizations text = AppLocalizations.of(context);
    final bool signedIn = context.read<SessionViewModel?>()?.isMember ?? false;
    final AppLocale current = locales?.current ?? AppLocale.fallback;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text.languagePickerTitle,
              style: AppFonts.heading(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              text.languagePickerSubtitle,
              style: AppFonts.body(
                fontSize: 13.5,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            // Scrolls on a small screen, where the five rows do not all fit.
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final AppLocale locale in AppLocale.values)
                    _LanguageRow(
                      locale: locale,
                      selected: locale == current,
                      onTap: () async {
                        await locales?.change(locale, signedIn: signedIn);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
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
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: onTap,
    // Each language is written in its own script, in its own direction,
    // whatever the app is showing — someone who has landed in a language they
    // cannot read still finds theirs.
    title: Text(
      locale.nativeName,
      textDirection: locale.isRightToLeft ? TextDirection.rtl : TextDirection.ltr,
      textAlign: TextAlign.start,
      style: AppFonts.body(
        fontSize: 16,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        color: AppColor.textPrimary,
      ),
    ),
    subtitle: Text(
      locale.englishName,
      textDirection: TextDirection.ltr,
      style: AppFonts.body(fontSize: 12.5, color: AppColor.textSecondary),
    ),
    trailing: Icon(
      selected ? Icons.check_circle_rounded : Icons.circle_outlined,
      color: selected ? AppColor.primary : AppColor.fieldBorder,
    ),
  );
}
