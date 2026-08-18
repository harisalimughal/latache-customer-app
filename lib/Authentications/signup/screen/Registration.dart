import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/password_strength_meter.dart';
import 'package:latache/Utils/phone_field.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/signupapi_service.dart';
import 'package:provider/provider.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> implements HomeView {
  late SignUpViewModel _provider;
  late SignupApiService _signupApiService;
  late NavigationService _navigationService;

  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _zipController = TextEditingController();

  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _zipFocus = FocusNode();

  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  Country _country = kCountries.first;
  bool _acceptedTerms = false;
  bool _termsError = false;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _signupApiService = SignupApiService(FlutterDio());
    _provider = Provider.of(context, listen: false);
    _provider.initialize(homeView: this);

    _termsTap = TapGestureRecognizer()..onTap = () => _openPolicy('Terms and Conditions');
    _privacyTap = TapGestureRecognizer()..onTap = () => _openPolicy('Privacy Policy');
  }

  @override
  void dispose() {
    for (final c in [
      _firstNameController,
      _lastNameController,
      _emailController,
      _phoneController,
      _passwordController,
      _zipController,
    ]) {
      c.dispose();
    }
    for (final f in [_lastNameFocus, _emailFocus, _phoneFocus, _passwordFocus, _zipFocus]) {
      f.dispose();
    }
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  // Login is already sitting below this route (it pushed us here), so pop back
  // to it instead of pushing a second copy on top.
  void _goToLogin() {
    if (_navigationService.canGoBack()) {
      _navigationService.goBack();
    } else {
      _navigationService.navigatePushReplace(router.Login);
    }
  }

  void _openPolicy(String which) {
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.primary,
      icon: const Icon(Icons.description_outlined, color: Colors.white),
      text: '$which will open here',
    );
  }

  String? _required(String? value, String field) {
    if (value == null || value.trim().isEmpty) return 'Please enter your $field';
    return null;
  }

  void _onCreateAccount() {
    final formValid = _formKey.currentState!.validate();
    setState(() => _termsError = !_acceptedTerms);

    if (!_acceptedTerms) {
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.danger,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        text: 'Please accept the Terms and Conditions',
      );
    }
    if (!formValid || !_acceptedTerms) return;

    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();

    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    final payload = {
      'name': '$first $last'.trim(),
      'first_name': first,
      'last_name': last,
      'email': _emailController.text.trim(),
      'phone': '${_country.dialCode}${_phoneController.text.replaceAll(' ', '')}',
      'zip_code': _zipController.text.trim(),
      'password': _passwordController.text,
    };
    log(
      'signup payload: ${Map.of(payload)..remove('password')}',
      name: 'Signup',
    );

    _signupApiService.signup(
      signUpRequest: FormData.fromMap(payload),
      provider: _provider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColor.authBackdrop),
        child: SafeArea(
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
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 26),
                  child: FadeSlideIn(
                    offsetY: 26,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.20),
                            blurRadius: 38,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: BrandLockup(height: 46)),
                              const SizedBox(height: 22),
                              Text(
                                'Create an Account',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Enter your details to get started',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                    fontSize: 13.5, color: AppColor.textSecondary),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _firstNameController,
                                      hintText: 'First Name',
                                      icon: Icons.person_outline_rounded,
                                      textCapitalization: TextCapitalization.words,
                                      autofillHints: const [AutofillHints.givenName],
                                      onFieldSubmitted: (_) => _lastNameFocus.requestFocus(),
                                      validator: (v) => _required(v, 'first name'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _lastNameController,
                                      focusNode: _lastNameFocus,
                                      hintText: 'Last Name',
                                      textCapitalization: TextCapitalization.words,
                                      autofillHints: const [AutofillHints.familyName],
                                      onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                                      validator: (v) => _required(v, 'last name'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _emailController,
                                focusNode: _emailFocus,
                                hintText: 'Email Address',
                                icon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(value.trim())) {
                                    return 'Please enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              PhoneField(
                                controller: _phoneController,
                                initialCountry: _country,
                                onCountryChanged: (c) => setState(() => _country = c),
                                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                                validator: (value) {
                                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                                  if (digits.isEmpty) return 'Please enter your phone number';
                                  if (digits.length < 6) return 'Phone number looks too short';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                hintText: 'Password',
                                icon: Icons.lock_outline_rounded,
                                isPassword: true,
                                autofillHints: const [AutofillHints.newPassword],
                                onChanged: (v) => setState(() => _password = v),
                                onFieldSubmitted: (_) => _zipFocus.requestFocus(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter a password';
                                  }
                                  if (value.length < 8) {
                                    return 'Use at least 8 characters';
                                  }
                                  return null;
                                },
                              ),
                              PasswordStrengthMeter(password: _password),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _zipController,
                                focusNode: _zipFocus,
                                hintText: 'Zip Code',
                                icon: Icons.location_on_outlined,
                                keyboardType: TextInputType.streetAddress,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.postalCode],
                                inputFormatters: [LengthLimitingTextInputFormatter(10)],
                                onFieldSubmitted: (_) => _onCreateAccount(),
                                validator: (v) => _required(v, 'zip code'),
                              ),
                              const SizedBox(height: 18),
                              _TermsCheckbox(
                                value: _acceptedTerms,
                                showError: _termsError,
                                termsTap: _termsTap,
                                privacyTap: _privacyTap,
                                onChanged: (v) => setState(() {
                                  _acceptedTerms = v;
                                  if (v) _termsError = false;
                                }),
                              ),
                              const SizedBox(height: 22),
                              Consumer<SignUpViewModel>(
                                builder: (context, provider, _) => PrimaryButton(
                           height: 50,
                                  label: 'Create Account',
                                  icon: Icons.arrow_forward_rounded,
                                  loading: provider.getLoadingSignup,
                                  onPressed: _onCreateAccount,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Already have an account? ',
                                    style: GoogleFonts.manrope(
                                        fontSize: 13.5, color: AppColor.textSecondary),
                                  ),
                                  GestureDetector(
                                    onTap: _goToLogin,
                                    child: Text(
                                      'Sign in',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

  @override
  onError({required String errorMsg}) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: errorMsg,
    );
  }

  @override
  onSuccess({required String msg}) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }

  /// The view model calls this straight after [onSuccess]. A fresh account
  /// always goes to email verification, whatever screen the API suggests.
  @override
  goto({required String screen}) {
    // _navigationService.navigatePushReplace(
      // router.VerifyAccount,
      // arguments: _emailController.text.trim(),
    // );
  }

  setViewModel(t) => _provider.homeView = t;
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final bool showError;
  final ValueChanged<bool> onChanged;
  final TapGestureRecognizer termsTap;
  final TapGestureRecognizer privacyTap;

  const _TermsCheckbox({
    required this.value,
    required this.showError,
    required this.onChanged,
    required this.termsTap,
    required this.privacyTap,
  });

  @override
  Widget build(BuildContext context) {
    final linkStyle = GoogleFonts.manrope(
      fontSize: 12.5,
      height: 1.45,
      fontWeight: FontWeight.w800,
      color: AppColor.primary,
    );
    final bodyStyle = GoogleFonts.manrope(
      fontSize: 12.5,
      height: 1.45,
      color: AppColor.textSecondary,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => onChanged(!value),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(top: 2, right: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                color: value ? AppColor.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value
                      ? AppColor.primary
                      : showError
                          ? AppColor.danger
                          : AppColor.fieldBorder,
                  width: 1.6,
                ),
              ),
              child: value
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'I agree to the ', style: bodyStyle),
                TextSpan(text: 'Terms and Conditions', style: linkStyle, recognizer: termsTap),
                TextSpan(text: ' and have reviewed the ', style: bodyStyle),
                TextSpan(text: 'Privacy Policy', style: linkStyle, recognizer: privacyTap),
                TextSpan(text: '.', style: bodyStyle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
