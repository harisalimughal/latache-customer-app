import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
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
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:provider/provider.dart';

/// Step one of the reset: take the address and ask the backend to email a code.
class ForgotPasswordScreen extends StatefulWidget {
  /// Whatever the user had already typed on the login screen, so the address
  /// does not have to be entered twice.
  final String email;

  const ForgotPasswordScreen({super.key, this.email = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    implements ForgotPasswordView {
  late final NavigationService _navigationService;
  late final ForgotPasswordViewModel _provider;

  late final TextEditingController _emailController = TextEditingController(
    text: widget.email,
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
  }

  @override
  void dispose() {
    _provider.detach(this);
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();

    final sent = await _provider.sendResetOtp(_emailController.text.trim());
    if (!mounted || !sent) return;

    _navigationService.navigateTo(
      router.ResetPassword,
      arguments: _emailController.text.trim(),
    );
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
                          child: Form(
                            key: _formKey,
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
                                    Icons.lock_reset_rounded,
                                    color: AppColor.primary,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  AppLocalizations.of(context).uiForgotPassword,
                                  style: AppFonts.heading(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppLocalizations.of(context).uiResetEmailHint,
                                  textAlign: TextAlign.center,
                                  style: AppFonts.body(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: AppColor.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 26),
                                AppTextField(
                                  controller: _emailController,
                                  hintText: AppLocalizations.of(context)
                                      .authEmail,
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.email],
                                  onFieldSubmitted: (_) => _sendCode(),
                                  validator: (value) {
                                    final email = value?.trim() ?? '';
                                    if (email.isEmpty) {
                                      return AppLocalizations.of(context)
                                          .valEnterEmail;
                                    }
                                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                        .hasMatch(email)) {
                                      return AppLocalizations.of(context)
                                          .valValidEmail;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                Consumer<ForgotPasswordViewModel>(
                                  builder: (context, provider, _) =>
                                      PrimaryButton(
                                        label: AppLocalizations.of(context)
                                            .authSendResetCode,
                                        loading: provider.sendingOtp,
                                        onPressed: _sendCode,
                                      ),
                                ),
                                const SizedBox(height: 14),
                                TextButton(
                                  onPressed: () => _navigationService.goBack(),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  showError(String msg) {
    if (!mounted) return;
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
      icon: const Icon(Icons.mark_email_read_outlined, color: Colors.white),
      text: msg,
    );
  }

  @override
  setViewModel(t) {}
}
