import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/password_rules.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Authentications/ForgotPassword/view_model/forgot_password_view_model.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/auth_backdrop.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/otp_input.dart';
import 'package:latache/Utils/password_strength_meter.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:provider/provider.dart';

/// Step two of the reset: redeem the emailed code and set a new password.
class ResetPasswordScreen extends StatefulWidget {
  /// The address the code went to. Shown on the card so the user can tell at a
  /// glance which inbox to check.
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    implements ForgotPasswordView {
  static const int _resendCooldown = 45;

  late final NavigationService _navigationService;
  late final ForgotPasswordViewModel _provider;

  final GlobalKey<OtpInputState> _otpKey = GlobalKey<OtpInputState>();
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  Timer? _timer;
  int _secondsLeft = _resendCooldown;
  String _code = '';

  /// The server's complaint about a field, paired with the value that earned
  /// it, so the message clears the moment the user edits that field.
  Map<String, String> _serverErrors = {};
  Map<String, String> _rejectedValues = {};

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _provider.detach(this);
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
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

  String get _timerLabel {
    final m = _secondsLeft ~/ 60;
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// A server message survives only until the user changes the value it was
  /// about — after that the field is theirs again.
  String? _serverError(String field, String? current) {
    final message = _serverErrors[field];
    if (message == null) return null;
    return (current ?? '') == (_rejectedValues[field] ?? '') ? message : null;
  }

  Future<void> _submit() async {
    if (_code.length < 6) {
      _otpKey.currentState?.shake();
      showError(AppLocalizations.of(context).valFullCode);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();

    final done = await _provider.resetPassword(
      otp: _code,
      newPassword: _passwordController.text,
    );
    if (!mounted) return;

    if (!done) {
      // A rejected code is the common case here, so shake the boxes rather
      // than leaving the toast as the only signal.
      if (_provider.fieldErrors.containsKey('otp') || _serverErrors.isEmpty) {
        _otpKey.currentState?.shake();
      }
      return;
    }

    _provider.reset();
    // The password is changed, so the old route stack is meaningless — drop
    // the whole reset flow and land on a clean login. It has to clear the
    // stack: a plain replace only swaps this screen, leaving Forgot Password
    // underneath, and a successful login then pops back onto that instead of
    // opening the dashboard.
    _navigationService.navigateAndClearStack(router.Login);
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _provider.sendingOtp) return;

    _otpKey.currentState?.clear();
    final sent = await _provider.sendResetOtp(widget.email, silent: true);
    if (!mounted || !sent) return;

    _startTimer();
    showSuccess(AppLocalizations.of(context).uiNewCodeOnWay);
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
                                  Icons.password_rounded,
                                  color: AppColor.primary,
                                  size: 27,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                AppLocalizations.of(context).authResetPassword,
                                style: AppFonts.heading(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppLocalizations.of(context).uiCodeSentTo,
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
                              const SizedBox(height: 24),
                              _FieldLabel(
                                AppLocalizations.of(context)
                                    .uiEnterSixDigitCode,
                              ),
                              const SizedBox(height: 12),
                              Consumer<ForgotPasswordViewModel>(
                                builder: (context, provider, _) => OtpInput(
                                  key: _otpKey,
                                  enabled: !provider.resetting,
                                  onChanged: (v) => setState(() => _code = v),
                                  // The code is only half the form, so send
                                  // the user straight to the password rather
                                  // than dropping focus altogether.
                                  onCompleted: (_) =>
                                      _passwordFocus.requestFocus(),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    _FieldLabel(
                                      AppLocalizations.of(context)
                                          .uiNewPasswordLabel,
                                    ),
                                    const SizedBox(height: 12),
                                    AppTextField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      hintText: AppLocalizations.of(context)
                                          .authNewPassword,
                                      icon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      autofillHints: const [
                                        AutofillHints.newPassword,
                                      ],
                                      onFieldSubmitted: (_) =>
                                          _confirmFocus.requestFocus(),
                                      validator: (value) =>
                                          _serverError('newPassword', value) ??
                                          _validatePassword(value),
                                    ),
                                    PasswordStrengthMeter(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                    ),
                                    const SizedBox(height: 12),
                                    AppTextField(
                                      controller: _confirmController,
                                      focusNode: _confirmFocus,
                                      hintText: AppLocalizations.of(context)
                                          .authConfirmNewPassword,
                                      icon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return AppLocalizations.of(context)
                                              .valConfirmPassword;
                                        }
                                        if (value != _passwordController.text) {
                                          return AppLocalizations.of(context)
                                              .valPasswordsMismatch;
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Consumer<ForgotPasswordViewModel>(
                                builder: (context, provider, _) =>
                                    PrimaryButton(
                                      label: AppLocalizations.of(context)
                                          .authResetPassword,
                                      loading: provider.resetting,
                                      onPressed: _code.length == 6
                                          ? _submit
                                          : null,
                                    ),
                              ),
                              const SizedBox(height: 20),
                              _ResendRow(
                                secondsLeft: _secondsLeft,
                                timerLabel: _timerLabel,
                                onResend: _resend,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => _navigationService
                                    .navigateAndClearStack(router.Login),
                                child: Text(
                                  AppLocalizations.of(context).uiBackToLogin,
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

  /// Mirrors what the endpoint enforces, so a weak password is caught here
  /// rather than after a round trip.
  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty)
      return AppLocalizations.of(context).valEnterNewPassword;
    if (password.length < 8) return AppLocalizations.of(context).valUseAtLeast8;
    // The server's own rule — a space is not a special character to it.
    if (!PasswordRules.valid(password)) {
      return AppLocalizations.of(context).valIncludeLetterNumberSpecial;
    }
    return null;
  }

  @override
  showError(String msg) {
    if (!mounted) return;

    /// A 400 names the field it did not like — pin that message to the input
    /// itself so the toast is not the only place it shows up.
    final fieldErrors = _provider.fieldErrors;
    if (fieldErrors.isNotEmpty) {
      setState(() {
        _serverErrors = Map.of(fieldErrors);
        _rejectedValues = {
          'newPassword': _passwordController.text,
          'otp': _code,
        };
      });
      _formKey.currentState?.validate();
    }

    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  showSuccess(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  setViewModel(t) {}
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppFonts.body(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColor.textSecondary,
          letterSpacing: 1.0,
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
