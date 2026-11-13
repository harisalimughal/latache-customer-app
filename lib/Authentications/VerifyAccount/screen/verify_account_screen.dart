import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/auth_backdrop.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/otp_input.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/email_verification_service.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;

/// What the verification screen is opened with.
///
/// [sendCode] is true when nothing has emailed a code yet — a login the server
/// refused for an unverified address — so the screen asks for one itself. After
/// signup the code is already on its way, so it does not send a second.
class VerifyAccountArgs {
  const VerifyAccountArgs({required this.email, this.sendCode = false});

  final String email;
  final bool sendCode;
}

class VerifyAccountScreen extends StatefulWidget {
  final String email;
  final bool sendCodeOnOpen;

  const VerifyAccountScreen({
    super.key,
    required this.email,
    this.sendCodeOnOpen = false,
  });

  @override
  State<VerifyAccountScreen> createState() => _VerifyAccountScreenState();
}

class _VerifyAccountScreenState extends State<VerifyAccountScreen> {
  static const int _resendCooldown = 45;

  late final NavigationService _navigationService;
  final GlobalKey<OtpInputState> _otpKey = GlobalKey<OtpInputState>();

  Timer? _timer;
  int _secondsLeft = _resendCooldown;
  late final EmailVerificationService _service = EmailVerificationService(
    FlutterDio(),
  );
  bool _verifying = false;
  bool _resending = false;
  String _code = '';

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _startTimer();
    if (widget.sendCodeOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _sendCode(initial: true),
      );
    }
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
        text: AppLocalizations.of(context).valFullCode,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _verifying = true);

    try {
      await _service.verifyEmail(email: widget.email, otp: _code);
    } catch (e) {
      if (!mounted) return;
      setState(() => _verifying = false);
      _otpKey.currentState?.shake();
      _toastError(ApiError.from(e).displayMessage);
      return;
    }
    if (!mounted) return;
    setState(() => _verifying = false);

    HapticFeedback.lightImpact();
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: AppLocalizations.of(context).uiAccountVerified,
    );
    _backToLogin();
  }

  /// Back to the Login the user came from, instead of a new one on top of it.
  ///
  /// Sign-up is opened from Login, so after verification that Login is usually
  /// still underneath, and pushing another left two of them in the stack — the
  /// back button then showed the same login screen again. When there is none
  /// (verification reached straight from a refused login, or as the first
  /// screen), one is opened: in this screen's place if it is the only route,
  /// otherwise on top of whatever is left, such as a guest's dashboard.
  void _backToLogin() {
    final NavigatorState navigator =
        _navigationService.navigatorKey.currentState!;
    final bool alone = ModalRoute.of(context)?.isFirst ?? false;
    if (NavigationService.popBackTo(navigator, router.Login)) return;
    if (alone) {
      _navigationService.navigatePushReplace(router.Login);
    } else {
      _navigationService.navigateTo(router.Login);
    }
  }

  void _resend() => _sendCode();

  void _toastError(String message) => ToastMessages.showToast(
    context: context,
    bgColor: AppColor.danger,
    icon: const Icon(Icons.error_outline, color: Colors.white),
    text: message,
  );

  /// Asks the server to email a fresh code. [initial] is the automatic send on
  /// arrival, which has no cooldown to respect and is quieter about success.
  Future<void> _sendCode({bool initial = false}) async {
    if (_resending || (!initial && _secondsLeft > 0)) return;
    setState(() => _resending = true);
    try {
      await _service.resendVerification(email: widget.email);
      if (!mounted) return;
      _otpKey.currentState?.clear();
      _startTimer();
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.brand,
        icon: const Icon(Icons.mark_email_read_outlined, color: Colors.white),
        text: AppLocalizations.of(context).uiNewCodeOnWay,
      );
    } catch (e) {
      if (!mounted) return;
      _toastError(ApiError.from(e).displayMessage);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(gradient: AppColor.authBackdrop),
        child: Stack(
          children: [
            const AuthBackdropGlow(),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: IconButton(
                        onPressed: () => _navigationService.goBack(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        tooltip: AppLocalizations.of(context).uiBack,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                      child: FadeSlideIn(
                        offsetY: 26,
                        child: GlassContainer(radius: 28,
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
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
                              const BrandLockup(height: 46),
                              const SizedBox(height: 26),
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: AppColor.primary.withValues(
                                    alpha: 0.08,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.mark_email_unread_outlined,
                                  color: AppColor.primary,
                                  size: 27,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                AppLocalizations.of(context).uiVerifyAccount,
                                style: AppFonts.heading(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "We've sent a 6-digit verification code to",
                                textAlign: TextAlign.center,
                                style: AppFonts.body(
                                  fontSize: 13.5,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.email.isEmpty
                                    ? AppLocalizations.of(context).uiYourInbox
                                    : widget.email,
                                textAlign: TextAlign.center,
                                style: AppFonts.body(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.primary,
                                ),
                              ),
                              const SizedBox(height: 26),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  AppLocalizations.of(context).uiEnterCode,
                                  style: AppFonts.body(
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
                                label: AppLocalizations.of(context)
                                    .authVerifyContinue,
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
                                  AppLocalizations.of(context)
                                      .uiUseDifferentEmail,
                                  style: AppFonts.body(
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
          Icon(
            Icons.timer_outlined,
            size: 15,
            color: AppColor.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).uiResendCodeIn(timerLabel),
            style: AppFonts.body(fontSize: 12.5, color: AppColor.textSecondary),
          ),
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Didn't receive the code? ",
          style: AppFonts.body(fontSize: 12.5, color: AppColor.textSecondary),
        ),
        GestureDetector(
          onTap: onResend,
          child: Text(
            AppLocalizations.of(context).uiResendCode,
            style: AppFonts.body(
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
