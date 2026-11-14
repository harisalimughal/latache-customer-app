import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Authentications/VerifyAccount/screen/verify_account_screen.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';

/// Caps the form width so it stays readable on tablets and in landscape.
const double _kMaxContentWidth = 460;

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> implements LoginView {
  late NavigationService _navigationService;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();

  late SignInViewModel _provider;

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _provider = Provider.of(context, listen: false);
    _provider.init(loginView: this);
  }

  @override
  void dispose() {
    // Off the view model as it closes, so a login finishing later is told to a
    // screen that is still open rather than this one.
    _provider.detach(this);
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      HapticFeedback.selectionClick();
      _provider.doLogin(
        userEmail: _emailController.text.trim(),
        userPass: _passwordController.text,
        type: 'm',
      );
    }
  }

  void _goToRegister() => _navigationService.navigateTo(router.Signup);

  /// Carries whatever is already in the email field so the reset flow does not
  /// ask for the address a second time.
  void _forgotPassword() => _navigationService.navigateTo(
    router.ForgotPassword,
    arguments: _emailController.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final isTablet = size.shortestSide >= 600;

    // Every measure below is derived from the viewport so the screen keeps its
    // proportions from small phones up to tablets and landscape.
    final contentWidth = math.min(size.width, _kMaxContentWidth);
    final hPadding = (size.width * 0.055).clamp(20.0, 36.0);
    final headerHeight = (size.height * (isTablet ? 0.24 : 0.20)).clamp(
      130.0,
      280.0,
    );
    final camelSize = (contentWidth * 0.135).clamp(68.0, 118.0);
    final titleSize = (contentWidth * 0.077).clamp(24.0, 36.0);
    final buttonHeight = (size.height * 0.028).clamp(52.0, 62.0);
    const fieldRadius = 14.0;
    const fieldPadding = EdgeInsets.symmetric(vertical: 19, horizontal: 20);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // Hero photo, dissolved into the white page so there is no seam
              // between the image and the form below it.
              SizedBox(
                height: headerHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // The photo fades away into the page ground itself, rather
                    // than into a white colour, so the soft colour behind the
                    // form shows through with no seam.
                    ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ).createShader(bounds),
                      child: Image.asset(
                        'assets/images/login_logo.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _kMaxContentWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPadding, 0, hPadding, 24),
                    child: AutofillGroup(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FadeSlideIn(
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CamelMark(size: camelSize),
                                    SizedBox(width: camelSize * 0.20),
                                    Flexible(
                                      child: TextLogo(height: camelSize * 0.86),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: camelSize * 0.10),
                            FadeSlideIn.staggered(
                              index: 1,
                              child: Text(
                                AppLocalizations.of(context).uiWelcome,
                                style: AppFonts.heading(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            FadeSlideIn.staggered(
                              index: 2,
                              child: AppTextField(
                                controller: _emailController,
                                hintText: AppLocalizations.of(context)
                                    .authEmail,
                                borderRadius: fieldRadius,
                                fillColor: AppColor.surface.withValues(
                                  alpha: 0.62,
                                ),
                                fontSize: 16,
                                contentPadding: fieldPadding,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                onFieldSubmitted: (_) =>
                                    _passwordFocus.requestFocus(),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return AppLocalizations.of(context)
                                        .valEnterEmail;
                                  }
                                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(value.trim())) {
                                    return AppLocalizations.of(context)
                                        .valValidEmail;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            FadeSlideIn.staggered(
                              index: 3,
                              child: AppTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                hintText: AppLocalizations.of(context)
                                    .authPassword,
                                borderRadius: fieldRadius,
                                fillColor: AppColor.surface.withValues(
                                  alpha: 0.62,
                                ),
                                fontSize: 16,
                                contentPadding: fieldPadding,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _onLoginPressed(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return AppLocalizations.of(context)
                                        .valEnterPassword;
                                  }
                                  if (value.length < 8) {
                                    return AppLocalizations.of(context)
                                        .valPasswordMin8;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeSlideIn.staggered(
                              index: 4,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _forgotPassword,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .uiForgotPasswordLower,
                                      style: AppFonts.body(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColor.link,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            FadeSlideIn.staggered(
                              index: 5,
                              child: Consumer<SignInViewModel>(
                                builder: (context, provider, _) =>
                                    PrimaryButton(
                                      label: AppLocalizations.of(context)
                                          .authLogin,
                                      height: buttonHeight,
                                      borderRadius: fieldRadius,
                                      color: AppColor.brand,
                                      shadow: false,
                                      loading: provider.getLoadingLogin,
                                      onPressed: _onLoginPressed,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            FadeSlideIn.staggered(
                              index: 6,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)
                                            .uiNotAMember,
                                        style: AppFonts.body(
                                          fontSize: 13.5,
                                          color: AppColor.textSecondary,
                                        ),
                                      ),
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: _goToRegister,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                            horizontal: 6,
                                          ),
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .uiRegisterNow,
                                            style: AppFonts.body(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColor.link,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // The catalogue is public, so this screen is
                                  // never a dead end — someone who signed out,
                                  // or who is not ready to commit, can still
                                  // look around.
                                  TextButton(
                                    onPressed: _browseAsGuest,
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .uiContinueAsGuest,
                                      style: AppFonts.body(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            FadeSlideIn.staggered(
                              index: 7,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppColor.fieldBorder,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .uiOrContinueWith,
                                      textAlign: TextAlign.center,
                                      style: AppFonts.body(
                                        fontSize: 13,
                                        color: AppColor.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: AppColor.fieldBorder,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            FadeSlideIn.staggered(
                              index: 8,
                              child: SocialButton(
                                onTap: () => _provider.googleSignIn(),
                                label: AppLocalizations.of(context)
                                    .authContinueGoogle,
                                height: buttonHeight,
                                borderRadius: fieldRadius,
                                labelSize: 16,
                                labelWeight: FontWeight.w700,
                                gap: 14,
                                leading: SocialButton.googleMark(size: 24),
                              ),
                            ),
                            const SizedBox(height: 14),
                            FadeSlideIn.staggered(
                              index: 9,
                              child: SocialButton(
                                onTap: () => _provider.appleSignIn(),
                                // Apple's own rule: black on a light page,
                                // white on a dark one.
                                backgroundColor: AppColor.isDark
                                    ? Colors.white
                                    : Colors.black,
                                textColor: AppColor.isDark
                                    ? Colors.black
                                    : Colors.white,
                                borderColor: AppColor.isDark
                                    ? Colors.white
                                    : Colors.black,
                                label: AppLocalizations.of(context)
                                    .authContinueApple,
                                height: buttonHeight,
                                borderRadius: fieldRadius,
                                labelSize: 16,
                                labelWeight: FontWeight.w700,
                                gap: 14,
                                leading: SocialButton.appleMark(
                                  size: 24,
                                  color: AppColor.isDark
                                      ? Colors.black
                                      : Colors.white,
                                ),
                              ),
                            ),
                            SizedBox(height: media.padding.bottom + 8),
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
      ),
    );
  }

  /// Into the app without an account. A guest token is minted if there is not
  /// already a live one, so the dashboard's calls authenticate the same way a
  /// member's do — the difference is only what [SignInGate] allows.
  Future<void> _browseAsGuest() async {
    final SessionViewModel session = context.read<SessionViewModel>();
    if (await session.startAsGuest()) {
      if (mounted) _goHome();
      return;
    }
    showError(AppLocalizations.of(context).uiCouldNotStartBrowsing);
  }

  @override
  gotoScreen(String goto, String routeType) {
    // Auth is done, so the destination replaces login instead of stacking on
    // it — an account that still owes an OTP goes to verification first.
    if (goto == router.VerifyAccount) {
      final String email = _provider.emailToVerify.isNotEmpty
          ? _provider.emailToVerify
          : (_provider.loginResponse?.user?.email ??
                _emailController.text.trim());
      // Login never sent a code, so the screen asks for one on arrival.
      _navigationService.navigatePushReplace(
        router.VerifyAccount,
        arguments: VerifyAccountArgs(email: email, sendCode: true),
      );
      return;
    }
    // A real account now owns the session, so the guest record goes and the
    // gates come down — and the dashboard is only opened once that is done.
    // Opening it while the switch was still in flight built it as a guest
    // dashboard: it skipped the account's saved addresses, found no location
    // (sign-out had cleared it) and asked for one again on every login.
    _finishSignIn();
  }

  Future<void> _finishSignIn() async {
    await context.read<SessionViewModel>().signedIn();
    if (!mounted) return;
    _goHome();
  }

  /// Into the dashboard, without ever building a second one.
  ///
  /// A guest who hits a gate already has a dashboard underneath this screen.
  /// Pushing another — even with the old routes removed — has both alive
  /// during the transition, and the nav bar package hangs a
  /// `GlobalKey<ScaffoldState>` off each, which Flutter rejects. Popping back
  /// to the one that is already there is also simply what should happen: it
  /// listens to the session and re-reads the account the moment it changes.
  ///
  /// Back past *every* screen above the dashboard, not just this one: sign-up
  /// and email verification can leave a second Login on top of the first, and
  /// popping once only uncovered the other Login — a successful sign-in that
  /// looked like it had not happened.
  void _goHome() {
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    if (NavigationService.popBackTo(navigator, router.Homescreen)) return;
    // No dashboard underneath — Login was reached from the splash, or after
    // logging out — so one is opened in its place.
    _navigationService.navigateAndClearStack(router.Homescreen);
  }

  @override
  setViewModel(t) {
    _provider.baseLoginViewModel = t;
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
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}
