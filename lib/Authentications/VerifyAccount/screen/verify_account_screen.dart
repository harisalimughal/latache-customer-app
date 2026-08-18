import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/otp_input.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;

class VerifyAccountScreen extends StatefulWidget {
  final String email;

  const VerifyAccountScreen({super.key, required this.email});

  @override
  State<VerifyAccountScreen> createState() => _VerifyAccountScreenState();
}

class _VerifyAccountScreenState extends State<VerifyAccountScreen> {
  static const int _resendCooldown = 45;

  late final NavigationService _navigationService;
  final GlobalKey<OtpInputState> _otpKey = GlobalKey<OtpInputState>();

  Timer? _timer;
  int _secondsLeft = _resendCooldown;
  bool _verifying = false;
  String _code = '';

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timerLabel {
    final m = _secondsLeft ~/ 60;
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _verify() async {
    if (_code.length < 6) {
      _otpKey.currentState?.shake();
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.danger,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        text: 'Please enter the full 6-digit code',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _verifying = true);

    // TODO: swap for the real verify-code endpoint once it exists.
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _verifying = false);

    HapticFeedback.lightImpact();
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: 'Account verified successfully',
    );
    _navigationService.navigatePushReplace(router.Login);
  }

  void _resend() {
    if (_secondsLeft > 0) return;
    _otpKey.currentState?.clear();
    _startTimer();
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.primary,
      icon: const Icon(Icons.mark_email_read_outlined, color: Colors.white),
      text: 'A new code is on its way',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColor.authBackdrop),
        child: Stack(
          children: [
            const _BackdropGlow(),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: IconButton(
                        onPressed: () => _navigationService.goBack(),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        tooltip: 'Back',
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                      child: FadeSlideIn(
                        offsetY: 26,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
                          decoration: BoxDecoration(
                            color: Colors.white,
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
                              const BrandLockup(height: 46),
                              const SizedBox(height: 26),
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: AppColor.primary.withValues(alpha: 0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.mark_email_unread_outlined,
                                    color: AppColor.primary, size: 27),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Verify Account',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "We've sent a 6-digit verification code to",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                    fontSize: 13.5, color: AppColor.textSecondary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.email.isEmpty ? 'your inbox' : widget.email,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.primary,
                                ),
                              ),
                              const SizedBox(height: 26),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'ENTER 6-DIGIT CODE',
                                  style: GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.textSecondary,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              OtpInput(
                                key: _otpKey,
                                enabled: !_verifying,
                                onChanged: (v) => setState(() => _code = v),
                                onCompleted: (_) => _verify(),
                              ),
                              const SizedBox(height: 26),
                              PrimaryButton(
                                label: 'Verify & Continue',
                                loading: _verifying,
                                onPressed: _code.length == 6 ? _verify : null,
                              ),
                              const SizedBox(height: 20),
                              _ResendRow(
                                secondsLeft: _secondsLeft,
                                timerLabel: _timerLabel,
                                onResend: _resend,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => _navigationService.goBack(),
                                child: Text(
                                  'Use a different email',
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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

class _ResendRow extends StatelessWidget {
  final int secondsLeft;
  final String timerLabel;
  final VoidCallback onResend;

  const _ResendRow({
    required this.secondsLeft,
    required this.timerLabel,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    if (secondsLeft > 0) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer_outlined, size: 15, color: AppColor.textSecondary),
          const SizedBox(width: 6),
          Text(
            'Resend code in $timerLabel',
            style: GoogleFonts.manrope(fontSize: 12.5, color: AppColor.textSecondary),
          ),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Didn't receive the code? ",
          style: GoogleFonts.manrope(fontSize: 12.5, color: AppColor.textSecondary),
        ),
        GestureDetector(
          onTap: onResend,
          child: Text(
            'Resend Code',
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Two soft light blooms that stop the flat terracotta wash from banding on
/// large screens.
class _BackdropGlow extends StatelessWidget {
  const _BackdropGlow();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _blob(240, AppColor.sandLight.withValues(alpha: 0.20)),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: _blob(280, AppColor.primaryDark.withValues(alpha: 0.35)),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
