import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Authentications/signup/model/signup_request.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/signupapi_service.dart';

class SignUpViewModel extends ChangeNotifier {
  late HomeView homeView;

  late final SignupApiService _signupApiService = SignupApiService(
    FlutterDio(),
  );
  final SharedPrefs _sharedPrefs = SharedPrefs();

  //
  bool _loadingSignup = false;

  bool get getLoadingSignup => _loadingSignup;

  setSignupLoading(bool loading) {
    _loadingSignup = loading;
    notifyListeners();
  }

  /// Field-level complaints from the last rejected signup, keyed by the API's
  /// field name (`email`, `phoneNumber`, ...). The form paints these under the
  /// offending inputs instead of dumping one long toast on the user.
  Map<String, String> _fieldErrors = {};

  Map<String, String> get fieldErrors => _fieldErrors;

  String? fieldError(String field) => _fieldErrors[field];

  clearFieldErrors() {
    if (_fieldErrors.isEmpty) return;
    _fieldErrors = {};
    notifyListeners();
  }

  /// The account created by the last successful signup, kept so the OTP screen
  /// knows which email it is verifying.
  SignupResponse? _signupResponse;

  SignupResponse? get signupResponse => _signupResponse;

  initialize({required HomeView homeView}) {
    this.homeView = homeView;
  }

  /// Registers a customer, caches the session it comes back with, and hands
  /// the view on to email verification.
  Future<void> doSignup({required SignupRequest request}) async {
    if (_loadingSignup) return;

    clearFieldErrors();
    setSignupLoading(true);

    try {
      final response = await _signupApiService.signup(request: request);
      _signupResponse = response;

      await _cacheSession(response);

      setSignupLoading(false);
      onSuccess(
        response.message.isEmpty ? appText.okAccountCreated : response.message,
        'verifyaccount',
      );
    } catch (e) {
      setSignupLoading(false);

      final error = ApiError.from(e);
      log(
        "signup failed....${error.statusCode} ${error.code}",
        name: "doSignup | SignUpViewModel",
      );

      if (error.fieldErrors.isNotEmpty) {
        _fieldErrors = {
          for (final entry in error.fieldErrors.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value.first,
        };
        notifyListeners();
      }

      onError(error.displayMessage);
    }
  }

  /// A fresh account still has to clear the OTP, but the server already issued
  /// tokens, so store them — the verification call goes out authenticated.
  Future<void> _cacheSession(SignupResponse response) async {
    final tokens = response.tokens;
    if (tokens != null && tokens.accessToken.isNotEmpty) {
      await _sharedPrefs.saveAccessCode(tokens.accessToken);
      await _sharedPrefs.saveJWTToken(jwtToken: tokens.refreshToken);
    }

    final user = response.user;
    if (user != null) {
      await _sharedPrefs.saveEmail(user.email);
      await _sharedPrefs.saveUserID('${user.id ?? ''}');
      await _sharedPrefs.saveUserSignInName(signInUser: user.fullName);
      await _sharedPrefs.saveRoleID(user.role);
      await _sharedPrefs.saveUser(user.toJson());
    }

    /// The account exists now, so the app is no longer in a logged-out state.
    await _sharedPrefs.isLogoutOk(isOK: false);
  }

  onSuccess(String msg, String screen) {
    log("onSuccess...................msg, screen..............$screen");
    homeView.onSuccess(msg: '$msg');
    homeView.goto(screen: screen);
  }

  onError(String msg) {
    homeView.onError(errorMsg: msg);
  }

  goto(String msg) {}
}
