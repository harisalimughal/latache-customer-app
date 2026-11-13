import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';

/// The app's confirmation dialog: the same white card, terracotta accents and
/// DM Serif Display / Sarabun pairing the auth screens use, so a decision looks like it
/// belongs to Latache rather than to the platform.
///
/// [destructive] swaps the accent to danger red and is what a log out or a
/// delete should pass.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.icon = Icons.help_outline_rounded,
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final Color accent = destructive ? AppColor.danger : AppColor.primary;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: GlassContainer(
          radius: 28,
          solidity: 0.88,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.09),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 29),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppFonts.heading(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primaryDark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppFonts.body(
                  fontSize: 13.5,
                  height: 1.5,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: confirmLabel,
                height: 50,
                color: accent,
                shadow: false,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: AppColor.fieldBorder),
                    ),
                  ),
                  child: Text(
                    cancelLabel,
                    style: AppFonts.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.textSecondary,
                    ),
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

/// Shows a [ConfirmDialog] and resolves to true only when the user confirms —
/// a tap outside or a back gesture counts as "no".
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
}) async {
  final bool? answer = await showDialog<bool>(
    context: context,
    barrierColor: AppColor.textPrimary.withValues(alpha: 0.45),
    builder: (_) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      icon: icon,
      destructive: destructive,
    ),
  );
  return answer ?? false;
}
