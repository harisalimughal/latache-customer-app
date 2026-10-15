import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:latache/Authentications/SignIn/Model/LoginResponse.dart';
import 'package:latache/Authentications/SignIn/Model/login_request.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/core/device_label.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/navigation/router_path.dart' as router;
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/sign_in_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SignInViewModel extends ChangeNotifier implements BaseLoginViewModel {
  /// Every screen that has attached and not yet gone, newest last.
  ///
  /// This view model lives for the whole app, but the screens that drive it
  /// come and go — the splash, and more than one Login when sign-up and email
  /// verification bring the user back to sign in. Holding only the latest left
  /// it pointing at a screen that had since closed, so a successful login had
  /// nowhere to go and the user sat on the login screen. Screens now detach
  /// when they close, and the newest one still open is the one told.
  final List<LoginView> _views = [];

  /// The screen to tell about the login. Throws when none is open, which
  /// [_tellView] catches.
  LoginView get _loginView => _views.last;

  /// Called by a screen as it closes.
  void detach(LoginView view) => _views.remove(view);

  late SignInApiService _signInApiService;
  final GoogleSignIn _googlesignin = GoogleSignIn.instance;
  late BaseLoginViewModel baseLoginViewModel;
  late final SharedPrefs _sharedPrefs = SharedPrefs();

  /// How long a silent re-login waits before its one retry. A field so tests
  /// need not wait it out.
  Duration retryDelay = const Duration(seconds: 2);

  /// [service] is for tests; the app builds one on the shared network layer.
  init({required LoginView loginView, SignInApiService? service}) {
    loginView.setViewModel(this);
    _views
      ..remove(loginView)
      ..add(loginView);
    _signInApiService = service ?? SignInApiService(FlutterDio());
  }

  bool _loadingLogin = false;

  bool get getLoadingLogin => _loadingLogin;

  setSignupLoading(bool loading) {
    _loadingLogin = loading;
    notifyListeners();
  }

  /// The session from the last successful login, kept so the view can read the
  /// account back — the OTP screen needs the email it is verifying.
  LoginResponse? _loginResponse;

  LoginResponse? get loginResponse => _loginResponse;

  /// The address a login was refused for because it is unverified, so the
  /// view can hand it to the verification screen.
  String _emailToVerify = '';
  String get emailToVerify => _emailToVerify;

  @override
  appleSignIn() async {
    try {
      setgoogleSignupLoading(true);
      var result = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      log('this is result ${result.identityToken}');
      _loginView.gotoScreen('languagescreen', 'l');
      setgoogleSignupLoading(false);
      // // _sharedPrefs.saveRoleID(_signInResponseModel.message!.role.toString()??"");
      _sharedPrefs.saveUserSignInName(signInUser: result.familyName ?? "");
      _sharedPrefs.saveEmail(result.email!);

      _sharedPrefs.savePassword(password: "applesignin");

      _sharedPrefs.isLogoutOk(isOK: false);
      _loginView.showSuccess('login successfull');
    } on TimeoutException {
      log(
        "",
        name: "sendSocialCredential | TimeoutException | SignInViewModel",
      );

      //_loginView.showError(TIMEOUT_ERROR);
    } catch (e) {
      setgoogleSignupLoading(false);

      log(e.toString(), name: "sendSocialCredential | catch | SignInViewModel");

      if (e.toString().contains('SocketException')) {
        setgoogleSignupLoading(false);
        //_loginView.showError(SOCKET_ERROR);
      } else {
        setgoogleSignupLoading(false);
        // _loginView.showError('Exception occurred ${e.toString()}');
      }
    }
  }

  /// Signs the user in and hands the view on to the dashboard.
  ///
  /// [type] is `m` when the user typed the credentials and `s` when the splash
  /// screen is replaying a stored session; both take the same route, but only
  /// a failed manual attempt should clear the stored password.
  @override
  Future doLogin({
    required String userEmail,
    required String userPass,
    required String type,
    bool retried = false,
  }) async {
    if (_loadingLogin) return;

    setSignupLoading(true);

    final request = LoginRequest(
      email: userEmail.trim(),
      password: userPass,
      expectedRole: 'customer',
      device: deviceLabel(),
    );

    final LoginResponse response;
    try {
      response = await _signInApiService.login(request: request);
      _loginResponse = response;

      if (!response.hasSession) {
        throw ApiError(message: appText.errNoSession);
      }

      await _cacheSession(response, password: userPass);
    } catch (e) {
      setSignupLoading(false);

      final error = ApiError.from(e);
      log(
        "login failed....${error.statusCode} ${error.code}",
        name: "doLogin | SignInViewModel",
      );

      // A bad connection is not a rejected login. Treating it as one wiped the
      // stored session, so the next launch opened as a guest — which is why the
      // app seemed to sign in only some of the time. A silent replay therefore
      // gets one more try, and the session is only dropped when the server
      // actually refused it.
      if (_isTransient(error)) {
        if (type == 's' && !retried) {
          await Future<void>.delayed(retryDelay);
          return doLogin(
            userEmail: userEmail,
            userPass: userPass,
            type: type,
            retried: true,
          );
        }
        _tellView(() => _loginView.showError(error.displayMessage));
        return;
      }

      await _sharedPrefs.isLogoutOk(isOK: true);

      // The password was right but the email was never confirmed, and the
      // server refuses a session until it is. That is not a failed login: the
      // verification screen asks for a fresh code and finishes the job.
      if (error.code == 'EMAIL_NOT_VERIFIED') {
        _emailToVerify = userEmail.trim();
        _tellView(() => _loginView.gotoScreen(router.VerifyAccount, type));
        return;
      }

      /// The stored session is what the splash screen replays on next launch.
      /// Rejected credentials mean there is nothing worth replaying.
      _tellView(() => _loginView.showError(error.displayMessage));
      return;
    }

    // Signed in. What follows is only telling the screen, and none of it can
    // undo that: a screen the customer has already left refuses to be told
    // anything, which used to be read as a failed login — and then the error
    // report to that same closed screen threw again, uncaught.
    setSignupLoading(false);

    _tellView(
      () => _loginView.showSuccess(
        response.message.isEmpty ? 'Login successful' : response.message,
      ),
    );

    /// An account that has not cleared its emailed OTP finishes verifying
    /// first; everyone else lands on the dashboard.
    _tellView(
      () => _loginView.gotoScreen(
        response.verificationRequired
            ? router.VerifyAccount
            : router.Homescreen,
        type,
      ),
    );
  }

  /// Runs a call into the attached screen, tolerating one that is gone.
  void _tellView(void Function() call) {
    try {
      call();
    } catch (e) {
      log('screen not available: $e', name: '_tellView | SignInViewModel');
    }
  }

  /// Whether [error] says nothing about the credentials: no answer at all, a
  /// timeout, or a server fault.
  static bool _isTransient(ApiError error) {
    final int? status = error.statusCode;
    return status == null || status >= 500;
  }

  /// Caches the session so the app starts signed in: the tokens authenticate
  /// every later call, and the email/password pair is what the splash screen
  /// replays to refresh them.
  Future<void> _cacheSession(
    LoginResponse response, {
    required String password,
  }) async {
    final tokens = response.tokens;
    if (tokens != null) {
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

    await _sharedPrefs.savePassword(password: password);
    await _sharedPrefs.isLogoutOk(isOK: false);
  }

  @override
  faceIdOrFingerSignIn() {
    // TODO: implement faceIdOrFingerSignIn
    throw UnimplementedError();
  }

  @override
  facebookSignIn() {
    // TODO: implement facebookSignIn
    throw UnimplementedError();
  }

  bool _googleloadingLogin = false;

  bool get getgoogleLoadingLogin => _googleloadingLogin;

  setgoogleSignupLoading(bool loading) {
    _googleloadingLogin = loading;
    notifyListeners();
  }

  @override
  googleSignIn() async {
    try {
      setgoogleSignupLoading(true);

      var result = await _googlesignin.authenticate();
      log('this is result ${result!}');
      setgoogleSignupLoading(false);
      // _sharedPrefs.saveRoleID(_signInResponseModel.message!.role.toString()??"");
      _sharedPrefs.saveUserSignInName(signInUser: result.displayName ?? "");
      _sharedPrefs.saveEmail(result.email);

      _sharedPrefs.savePassword(password: "googlesigin");

      _sharedPrefs.isLogoutOk(isOK: false);
      _loginView.showSuccess('login successfull');
    } on TimeoutException {
      log(
        "",
        name: "sendSocialCredential | TimeoutException | SignInViewModel",
      );

      //_loginView.showError(TIMEOUT_ERROR);
    } catch (e) {
      setgoogleSignupLoading(false);

      log(e.toString(), name: "sendSocialCredential | catch | SignInViewModel");

      if (e.toString().contains('SocketException')) {
        setgoogleSignupLoading(false);
        //_loginView.showError(SOCKET_ERROR);
      } else {
        setgoogleSignupLoading(false);
        // _loginView.showError('Exception occurred ${e.toString()}');
      }
    }
  }

  @override
  initialize({required LoginView loginView}) {
    // TODO: implement initialize
    throw UnimplementedError();
  }

  @override
  sendSocialCredential({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    required String signupType,
    required String firebaseToken,
  }) {
    // TODO: implement sendSocialCredential
    throw UnimplementedError();
  }

  @override
  setLoading(bool loading) {
    // TODO: implement setLoading
    throw UnimplementedError();
  }
}
