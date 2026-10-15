import 'package:flutter/material.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/password_rules.dart';
import 'package:latache/l10n/app_localizations.dart';

/// A live read-out under a new-password field: a four-part strength bar that
/// fills as the password gets closer to what the backend accepts, and the four
/// rules as pills that turn green once met.
///
/// It listens to [controller] and [focusNode] itself, so a screen only places
/// it under the field. It is there while the user is *writing* the password —
/// the field has focus and something is typed — and gone otherwise: not before
/// the first character, and not once they tap another field or leave.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  final TextEditingController controller;

  /// The password field's focus; the meter closes when it is lost.
  final FocusNode focusNode;

  static const Color _weak = Color(0xFFD2523F);
  static const Color _medium = Color(0xFFE0A15C);
  static const Color _strong = Color(0xFF2E9E6B);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, focusNode]),
    builder: (context, _) {
      final bool show = focusNode.hasFocus && controller.text.isNotEmpty;
      return AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: show
            ? Padding(
                padding: const EdgeInsets.fromLTRB(2, 14, 2, 2),
                child: _Panel(rules: PasswordRules.of(controller.text)),
              )
            : const SizedBox(width: double.infinity),
      );
    },
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.rules});

  final PasswordRules rules;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final Color color = switch (rules.strength) {
      PasswordStrength.weak => PasswordStrengthMeter._weak,
      PasswordStrength.medium => PasswordStrengthMeter._medium,
      PasswordStrength.strong => PasswordStrengthMeter._strong,
    };
    final String label = switch (rules.strength) {
      PasswordStrength.weak => text.pwdStrengthWeak,
      PasswordStrength.medium => text.pwdStrengthMedium,
      PasswordStrength.strong => text.pwdStrengthStrong,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                text.pwdStrengthTitle,
                style: AppFonts.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppFonts.body(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              child: Text(label),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // One bar that fills a quarter for each rule met.
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            children: [
              Container(height: 6, color: AppColor.fieldBorder),
              AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                widthFactor: rules.met / 4,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  height: 6,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Short on purpose, so all four sit on one line; they wrap only at very
        // large text sizes.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 14,
          runSpacing: 8,
          children: [
            _Rule(label: text.pwdRuleLength, met: rules.hasLength),
            _Rule(label: text.pwdRuleLetter, met: rules.hasLetter),
            _Rule(label: text.pwdRuleNumber, met: rules.hasDigit),
            _Rule(label: text.pwdRuleSpecial, met: rules.hasSpecial),
          ],
        ),
      ],
    );
  }
}

/// One rule: a green tick in a disc once met, an open grey circle until then.
class _Rule extends StatelessWidget {
  const _Rule({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    const Color green = PasswordStrengthMeter._strong;
    final Color muted = AppColor.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          child: met
              ? const Icon(
                  Icons.check_circle_rounded,
                  key: ValueKey('met'),
                  size: 20,
                  color: green,
                )
              : Icon(
                  Icons.radio_button_unchecked_rounded,
                  key: const ValueKey('open'),
                  size: 20,
                  color: muted.withValues(alpha: 0.55),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppFonts.body(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: met ? green : muted,
          ),
        ),
      ],
    );
  }
}
