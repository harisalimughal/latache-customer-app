import 'package:flutter/material.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';

/// Puts a label above an input, with optional helper text below it, as in the
/// sign-up designs.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppFonts.body(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: AppColor.textPrimary,
        ),
      ),
      const SizedBox(height: 8),
      child,
      if (helper != null) ...[
        const SizedBox(height: 6),
        Text(
          helper!,
          style: AppFonts.body(fontSize: 12, color: AppColor.textSecondary),
        ),
      ],
    ],
  );
}
