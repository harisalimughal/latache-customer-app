import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/password_rules.dart';
import 'package:latache/Utils/password_strength_meter.dart';
import 'package:latache/Authentications/VerifyAccount/screen/verify_account_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/signup/model/signup_request.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/phone_field.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/device_label.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:latache/sdk/network/utils/config.dart';
import 'package:provider/provider.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> implements HomeView {
  late SignUpViewModel _provider;
  late NavigationService _navigationService;
  final SharedPrefs _sharedPrefs = SharedPrefs();

  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _zipController = TextEditingController();

  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _zipFocus = FocusNode();

  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  Country _country = kCountries.first;
  bool _acceptedTerms = false;
  bool _termsError = false;

  /// Per-field complaints from the last rejected signup, keyed by the API's
  /// field name, alongside the value that earned each one. Pairing them means
  /// the message disappears as soon as the user edits that field, instead of
  /// sticking around over text the server never saw.
  Map<String, String> _serverErrors = {};
  Map<String, String> _rejectedValues = {};

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _provider = Provider.of(context, listen: false);
    _provider.initialize(homeView: this);

    _termsTap = TapGestureRecognizer()..onTap = () => _openPolicy(terms: true);
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => _openPolicy(terms: false);
  }

  @override
  void dispose() {
    for (final c in [
      _firstNameController,
      _lastNameController,
      _emailController,
      _phoneController,
      _passwordController,
      _confirmController,
      _zipController,
    ]) {
      c.dispose();
    }
    for (final f in [
      _lastNameFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
      _confirmFocus,
      _zipFocus,
    ]) {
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

  void _openPolicy({required bool terms}) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String which = terms
        ? text.uiTermsAndConditions
        : text.uiPrivacyPolicy;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.primary,
      icon: const Icon(Icons.description_outlined, color: Colors.white),
      text: text.uiWillOpenHere(which),
    );
  }

  /// [missing] is the already-translated complaint to show when the field is blank.
  String? _required(String? value, String missing) {
    if (value == null || value.trim().isEmpty) return missing;
    return null;
  }

  /// The complaint the server made about [field], as long as the value still
  /// is the one it rejected.
  String? _serverError(String field, String? value) {
    final message = _serverErrors[field];
    if (message == null) return null;
    if ((value ?? '').trim() != _rejectedValues[field]) return null;
    return message;
  }

  Future<void> _onCreateAccount() async {
    final formValid = _formKey.currentState!.validate();
    setState(() => _termsError = !_acceptedTerms);

    if (!_acceptedTerms) {
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.danger,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        text: AppLocalizations.of(context).valAcceptTerms,
      );
    }
    if (!formValid || !_acceptedTerms) return;

    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();

    /// The API wants the dial code and the national number as two fields, and
    /// the number as bare digits.
    final phoneDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final language = apiLocale(await _sharedPrefs.getLangCode() as String?);

    final request = SignupRequest(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneCountryCode: _country.dialCode,
      phoneNumber: phoneDigits,
      password: _passwordController.text,
      zipCode: _zipController.text.trim(),
      acceptedTermsAndPrivacyPolicy: _acceptedTerms,
      device: deviceLabel(),
      preferredLanguage: language,
    );

    await _provider.doSignup(request: request);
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
                                AppLocalizations.of(context).uiCreateAnAccount,
                                textAlign: TextAlign.center,
                                style: AppFonts.heading(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppLocalizations.of(context).uiEnterDetails,
                                textAlign: TextAlign.center,
                                style: AppFonts.body(
                                  fontSize: 13.5,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _firstNameController,
                                      hintText: AppLocalizations.of(context)
                                          .authFirstName,
                                      icon: Icons.person_outline_rounded,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      autofillHints: const [
                                        AutofillHints.givenName,
                                      ],
                                      onFieldSubmitted: (_) =>
                                          _lastNameFocus.requestFocus(),
                                      validator: (v) =>
                                          _serverError('firstName', v) ??
                                          _required(
                                            v,
                                            AppLocalizations.of(context)
                                                .valEnterFirstName,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _lastNameController,
                                      focusNode: _lastNameFocus,
                                      hintText: AppLocalizations.of(context)
                                          .authLastName,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      autofillHints: const [
                                        AutofillHints.familyName,
                                      ],
                                      onFieldSubmitted: (_) =>
                                          _emailFocus.requestFocus(),
                                      validator: (v) =>
                                          _serverError('lastName', v) ??
                                          _required(
                                            v,
                                            AppLocalizations.of(context)
                                                .valEnterLastName,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _emailController,
                                focusNode: _emailFocus,
                                hintText: AppLocalizations.of(context)
                                    .authEmail,
                                icon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                onFieldSubmitted: (_) =>
                                    _phoneFocus.requestFocus(),
                                validator: (value) {
                                  final serverError = _serverError(
                                    'email',
                                    value,
                                  );
                                  if (serverError != null) return serverError;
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
                              const SizedBox(height: 12),
                              PhoneField(
                                controller: _phoneController,
                                initialCountry: _country,
                                onCountryChanged: (c) =>
                                    setState(() => _country = c),
                                onFieldSubmitted: (_) =>
                                    _passwordFocus.requestFocus(),
                                validator: (value) {
                                  final serverError = _serverError(
                                    'phoneNumber',
                                    value,
                                  );
                                  if (serverError != null) return serverError;
                                  final digits = (value ?? '').replaceAll(
                                    RegExp(r'\D'),
                                    '',
                                  );
                                  if (digits.isEmpty)
                                    return AppLocalizations.of(context)
                                        .valEnterPhone;
                                  if (digits.length < 6) {
                                    return AppLocalizations.of(context)
                                        .valPhoneTooShort;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                hintText: AppLocalizations.of(context)
                                    .authPassword,
                                icon: Icons.lock_outline_rounded,
                                isPassword: true,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                onFieldSubmitted: (_) =>
                                    _confirmFocus.requestFocus(),
                                validator: (value) {
                                  final serverError = _serverError(
                                    'password',
                                    value,
                                  );
                                  if (serverError != null) return serverError;
                                  if (value == null || value.isEmpty) {
                                    return AppLocalizations.of(context)
                                        .valEnterAPassword;
                                  }
                                  if (!PasswordRules.valid(value)) {
                                    return AppLocalizations.of(context)
                                        .valPasswordRules;
                                  }
                                  return null;
                                },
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
                                    .authConfirmPassword,
                                icon: Icons.lock_outline_rounded,
                                isPassword: true,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                onFieldSubmitted: (_) =>
                                    _zipFocus.requestFocus(),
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
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _zipController,
                                focusNode: _zipFocus,
                                hintText: AppLocalizations.of(context)
                                    .authZipCode,
                                icon: Icons.location_on_outlined,
                                keyboardType: TextInputType.streetAddress,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.postalCode],
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                onFieldSubmitted: (_) => _onCreateAccount(),
                                validator: (v) =>
                                    _serverError('zipCode', v) ??
                                    _required(
                                      v,
                                      AppLocalizations.of(context)
                                          .valEnterZipCode,
                                    ),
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
                                builder: (context, provider, _) =>
                                    PrimaryButton(
                                      height: 50,
                                      label: AppLocalizations.of(context)
                                          .authCreateAccount,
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
                                    AppLocalizations.of(context)
                                        .uiAlreadyHaveAccount,
                                    style: AppFonts.body(
                                      fontSize: 13.5,
                                      color: AppColor.textSecondary,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _goToLogin,
                                    child: Text(
                                      AppLocalizations.of(context).uiSignIn,
                                      style: AppFonts.body(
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

    /// A 400 names the fields it did not like — pin those messages to the
    /// inputs themselves so the toast is not the only place they show up.
    final fieldErrors = _provider.fieldErrors;
    if (fieldErrors.isNotEmpty) {
      setState(() {
        _serverErrors = Map.of(fieldErrors);
        _rejectedValues = {
          'firstName': _firstNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'email': _emailController.text.trim(),
          'phoneNumber': _phoneController.text.trim(),
          'password': _passwordController.text.trim(),
          'zipCode': _zipController.text.trim(),
        };
      });
      _formKey.currentState?.validate();
    }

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
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }

  /// The view model calls this straight after [onSuccess]. A fresh account
  /// always goes to email verification, whatever screen the API suggests.
  @override
  goto({required String screen}) {
    if (!mounted) return;
    final email =
        _provider.signupResponse?.user?.email ?? _emailController.text.trim();
    _navigationService.navigatePushReplace(
      router.VerifyAccount,
      arguments: VerifyAccountArgs(email: email),
    );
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
    final linkStyle = AppFonts.body(
      fontSize: 12.5,
      height: 1.45,
      fontWeight: FontWeight.w800,
      color: AppColor.primary,
    );
    final bodyStyle = AppFonts.body(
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
            padding: const EdgeInsetsDirectional.only(top: 2, end: 10),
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
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).uiIAgreeToThe,
                  style: bodyStyle,
                ),
                TextSpan(
                  text: AppLocalizations.of(context).uiTermsAndConditions,
                  style: linkStyle,
                  recognizer: termsTap,
                ),
                TextSpan(
                  text: AppLocalizations.of(context).uiAndHaveReviewedThe,
                  style: bodyStyle,
                ),
                TextSpan(
                  text: AppLocalizations.of(context).uiPrivacyPolicy,
                  style: linkStyle,
                  recognizer: privacyTap,
                ),
                TextSpan(text: '.', style: bodyStyle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
