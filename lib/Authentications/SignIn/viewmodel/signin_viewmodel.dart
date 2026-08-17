import 'dart:async';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:latache/Authentications/SignIn/Model/LoginResponse.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/sign_in_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';




class SignInViewModel extends ChangeNotifier implements BaseLoginViewModel {
  late LoginView _loginView;

  late SignInApiService _signInApiService;
  final GoogleSignIn _googlesignin = GoogleSignIn.instance;
  late BaseLoginViewModel baseLoginViewModel;
  late final SharedPrefs _sharedPrefs = SharedPrefs();
  init({required LoginView loginView}){
    loginView.setViewModel(this);
    _loginView = loginView;
    _signInApiService = SignInApiService(FlutterDio());
  }



bool _loadingLogin = false;

bool get getLoadingLogin => _loadingLogin;

setSignupLoading(bool loading) {
  _loadingLogin = loading;
  notifyListeners();
}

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
      _loginView.gotoScreen('languagescreen','l');
      setgoogleSignupLoading(false);
      // // _sharedPrefs.saveRoleID(_signInResponseModel.message!.role.toString()??"");
      _sharedPrefs. saveUserSignInName( signInUser: result.familyName ??"");
      _sharedPrefs.saveEmail(result.email!);

      _sharedPrefs.savePassword( password:"applesignin");


      _sharedPrefs.isLogoutOk(isOK: false);
      _loginView.showSuccess( 'login successfull');

    } on TimeoutException {
      log("",
          name: "sendSocialCredential | TimeoutException | SignInViewModel");


      //_loginView.showError(TIMEOUT_ERROR);
    } catch (e) {
      setgoogleSignupLoading(false);

      log(e.toString(),
          name: "sendSocialCredential | catch | SignInViewModel");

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
  Future doLogin({required String userEmail, required String userPass, required String type}) async {
    try {
      setSignupLoading( true);
      log('heeeelo');
      var result = await _signInApiService.login(email: userEmail, password: userPass);

      log("....data..=$result", name: "login | doLogin");
      LoginResponse _signInResponseModel =  LoginResponse.fromJson(result);
      log("result..=$result....", name: "doLogin | ViewModel");

      if (_signInResponseModel.status != null) {
        if (_signInResponseModel.message != null) {
          if (_signInResponseModel.status == true) {
            setSignupLoading( false);
            _loginView. showSuccess('login successfull');
            _sharedPrefs.saveEmail(userEmail);

            _sharedPrefs.saveRoleID(_signInResponseModel.message!.role.toString());
            _sharedPrefs. saveUserSignInName( signInUser: '${_signInResponseModel.message!.role??""}');
            _sharedPrefs.isLogoutOk(isOK: false);

            _sharedPrefs.savePassword( password:userPass);

            _sharedPrefs.saveUserID(_signInResponseModel.message!.id.toString());
            _sharedPrefs.saveAccessCode(_signInResponseModel.message!.apiToken.toString());
            _sharedPrefs.saveUser(_signInResponseModel.message).then((value) {
              _loginView. gotoScreen('languagescreen', '' );

            });
          }
          else  if (_signInResponseModel.status == false){
            log('loginfailed');


            _loginView.showError( '${_signInResponseModel.message}');
            setSignupLoading( false);
          }
        } else {
          log('loginfailed');
          _loginView.showError( '${_signInResponseModel.message}');

          setSignupLoading( false);
        }
      } else {
        log('loginfailed');
        _loginView.showError( '${_signInResponseModel.message}');
        setSignupLoading( false);
      }
    } on TimeoutException {


      _sharedPrefs.isLogoutOk(isOK: true);
      _sharedPrefs.isLogoutOk(isOK: true);
      setSignupLoading( false);
      //_loginView.showError(TIMEOUT_ERROR);
    } catch (e) {

      _sharedPrefs.isLogoutOk(isOK: true);
      setSignupLoading( false);
      if (e.toString().contains('SocketException')) {
        // _loginView.showError(SOCKET_ERROR);
      } else {


        _loginView.showError( 'Invalid Email Or Password');

        _sharedPrefs.isLogoutOk(isOK: true);
        setSignupLoading( false);
        log("e....${e.toString()}", name: "catch | doLogin");
        //  _loginView.showError('Exception occurred ${e.toString()}');
      }
    }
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
      _sharedPrefs. saveUserSignInName( signInUser: result.displayName ??"");
      _sharedPrefs.saveEmail(result.email);

      _sharedPrefs.savePassword( password:"googlesigin");


      _sharedPrefs.isLogoutOk(isOK: false);
      _loginView.showSuccess( 'login successfull');

    } on TimeoutException {
      log("",
          name: "sendSocialCredential | TimeoutException | SignInViewModel");


      //_loginView.showError(TIMEOUT_ERROR);
    } catch (e) {
      setgoogleSignupLoading(false);

      log(e.toString(),
          name: "sendSocialCredential | catch | SignInViewModel");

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
  sendSocialCredential({required String id, required String firstName, required String lastName, required String email, required String signupType, required String firebaseToken}) {
    // TODO: implement sendSocialCredential
    throw UnimplementedError();
  }

  @override
  setLoading(bool loading) {
    // TODO: implement setLoading
    throw UnimplementedError();
  }
}



