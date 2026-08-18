import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Utils/colors.dart';

/// Four-segment strength readout shown under the password field.
///
/// It collapses to nothing while the field is empty so the form does not carry
/// a permanently half-empty widget.
class PasswordStrengthMeter extends StatelessWidget {
  final String password;

  const PasswordStrengthMeter({super.key, required this.password});

  /// 0 = empty, 4 = strong.
  static int scoreOf(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password) && RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score.clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    final score = scoreOf(password);

    const labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
    const colors = [
      AppColor.fieldBorder,
      AppColor.danger,
      Color(0xFFE0A15C),
      Color(0xFF8FA84B),
      AppColor.success,
    ];

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: password.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  for (var i = 1; i <= 4; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= score ? colors[score] : AppColor.fieldBorder,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    if (i < 4) const SizedBox(width: 6),
                  ],
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    child: Text(
                      labels[score],
                      textAlign: TextAlign.right,
                      style: GoogleFonts.manrope(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: colors[score],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
