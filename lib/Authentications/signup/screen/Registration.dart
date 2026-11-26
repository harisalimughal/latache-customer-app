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
import 'package:latache/Utils/labeled_field.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/entrance_animation.dart';
import 'package:latache/Utils/phone_field.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/device_label.dart';
import 'package:latache/core/pending_referral.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:latache/sdk/network/utils/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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
  final _referralController = TextEditingController();

  /// The referral box stays folded behind a link until it is wanted.
  bool _showReferral = false;

  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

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
      _referralController,
    ]) {
      c.dispose();
    }
    for (final f in [
      _lastNameFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
      _confirmFocus,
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

  static final Uri _termsUrl = Uri.parse('https://xn--latche-yta.com/en/terms');
  static final Uri _privacyUrl = Uri.parse('https://xn--latche-yta.com/en/privacy');

  /// Opens the policy on the website, in the browser.
  Future<void> _openPolicy({required bool terms}) async {
    final AppLocalizations text = AppLocalizations.of(context);
    bool opened = false;
    try {
      opened = await launchUrl(
        terms ? _termsUrl : _privacyUrl,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (opened || !mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: text.errCouldNotOpenLink,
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

    // Claimed once the customer is signed in: the backend needs the account.
    await PendingReferral.save(_showReferral ? _referralController.text : '');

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
      acceptedTermsAndPrivacyPolicy: _acceptedTerms,
      device: deviceLabel(),
      preferredLanguage: language,
    );

    await _provider.doSignup(request: request);
  }

  /// A field in the sign-up style: filled with the glass tint and a soft edge.
  Widget _field({
    required TextEditingController controller,
    required String hint,
    FocusNode? focusNode,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
    bool isPassword = false,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) => AppTextField(
    inputFormatters: inputFormatters,
    controller: controller,
    focusNode: focusNode,
    hintText: hint,
    fillColor: AppColor.surface.withValues(alpha: 0.62),
    borderColor: AppColor.fieldBorder,
    borderRadius: 14,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    textCapitalization: textCapitalization,
    autofillHints: autofillHints,
    isPassword: isPassword,
    onFieldSubmitted: onFieldSubmitted,
    validator: validator,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);

    final Widget firstName = LabeledField(
      label: text.authFirstName,
      child: _field(
        controller: _firstNameController,
        hint: 'Ahmad',
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.givenName],
        onFieldSubmitted: (_) => _lastNameFocus.requestFocus(),
        validator: (v) =>
            _serverError('firstName', v) ?? _required(v, text.valEnterFirstName),
      ),
    );
    final Widget lastName = LabeledField(
      label: text.authLastName,
      child: _field(
        controller: _lastNameController,
        focusNode: _lastNameFocus,
        hint: 'Al-Rashidi',
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.familyName],
        onFieldSubmitted: (_) => _emailFocus.requestFocus(),
        validator: (v) =>
            _serverError('lastName', v) ?? _required(v, text.valEnterLastName),
      ),
    );

    return Scaffold(
      backgroundColor: AppColor.page,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton(
                          onPressed: () => _navigationService.goBack(),
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColor.primaryDark,
                          ),
                          tooltip: text.uiBack,
                        ),
                      ),
                      const FadeSlideIn(
                        child: Center(child: BrandLockup(height: 44)),
                      ),
                      const SizedBox(height: 18),
                      FadeSlideIn(
                        offsetY: 18,
                        child: Text(
                          text.uiCreateAnAccount,
                          textAlign: TextAlign.center,
                          style: AppFonts.heading(
                            fontSize: 26,
                            color: AppColor.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        text.uiEnterDetails,
                        textAlign: TextAlign.center,
                        style: AppFonts.body(
                          fontSize: 13.5,
                          color: AppColor.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 26),
                      LayoutBuilder(
                        builder: (context, constraints) =>
                            constraints.maxWidth < 340
                            ? Column(
                                children: [
                                  firstName,
                                  const SizedBox(height: 14),
                                  lastName,
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: firstName),
                                  const SizedBox(width: 12),
                                  Expanded(child: lastName),
                                ],
                              ),
                      ),
                      const SizedBox(height: 14),
                      LabeledField(
                        label: text.authEmail,
                        child: _field(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          hint: 'ahmad@example.com',
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
                          validator: (value) {
                            final serverError = _serverError('email', value);
                            if (serverError != null) return serverError;
                            if (value == null || value.trim().isEmpty) {
                              return text.valEnterEmail;
                            }
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return text.valValidEmail;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      LabeledField(
                        label: text.utilsPhoneNumber,
                        child: PhoneField(
                          controller: _phoneController,
                          initialCountry: _country,
                          onCountryChanged: (c) {
                            // The server judged the number against the old
                            // country, so its complaint no longer applies;
                            // left in place it would block the retry.
                            final bool hadError =
                                _serverErrors.remove('phoneNumber') != null;
                            setState(() => _country = c);
                            if (hadError) _formKey.currentState?.validate();
                          },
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
                            if (digits.isEmpty) return text.valEnterPhone;
                            if (digits.length < 6) return text.valPhoneTooShort;
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      LabeledField(
                        label: text.authPassword,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _field(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              hint: '••••••••',
                              isPassword: true,
                              autofillHints: const [AutofillHints.newPassword],
                              onFieldSubmitted: (_) =>
                                  _confirmFocus.requestFocus(),
                              validator: (value) {
                                final serverError = _serverError(
                                  'password',
                                  value,
                                );
                                if (serverError != null) return serverError;
                                if (value == null || value.isEmpty) {
                                  return text.valEnterAPassword;
                                }
                                if (!PasswordRules.valid(value)) {
                                  return text.valPasswordRules;
                                }
                                return null;
                              },
                            ),
                            PasswordStrengthMeter(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      LabeledField(
                        label: text.authConfirmPassword,
                        child: _field(
                          controller: _confirmController,
                          focusNode: _confirmFocus,
                          hint: '••••••••',
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          onFieldSubmitted: (_) => _onCreateAccount(),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return text.valConfirmPassword;
                            }
                            if (value != _passwordController.text) {
                              return text.valPasswordsMismatch;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_showReferral)
                        LabeledField(
                          label: text.authReferralLabel,
                          child: _field(
                            controller: _referralController,
                            hint: text.authReferralHint,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp('[A-Za-z0-9]'),
                              ),
                              LengthLimitingTextInputFormatter(20),
                            ],
                            validator: (value) {
                              final String code = (value ?? '').trim();
                              if (code.isNotEmpty && code.length < 8) {
                                return text.authReferralLength;
                              }
                              return null;
                            },
                          ),
                        )
                      else
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () =>
                                setState(() => _showReferral = true),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 10,
                              ),
                            ),
                            icon: Icon(
                              Icons.card_giftcard_rounded,
                              size: 18,
                              color: AppColor.link,
                            ),
                            label: Text(
                              text.authReferralAsk,
                              style: AppFonts.body(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.link,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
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
                          label: text.authCreateAccount,
                          icon: Icons.chevron_right_rounded,
                          color: AppColor.brand,
                          loading: provider.getLoadingSignup,
                          onPressed: _onCreateAccount,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            text.uiAlreadyHaveAccount,
                            style: AppFonts.body(
                              fontSize: 13.5,
                              color: AppColor.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: _goToLogin,
                            child: Text(
                              text.uiSignIn,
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
                color: value ? AppColor.brand : Colors.transparent,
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
