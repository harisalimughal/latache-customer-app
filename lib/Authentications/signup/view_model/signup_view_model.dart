

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';

class SignUpViewModel extends ChangeNotifier {
   late HomeView homeView;

  //
  bool _loadingSignup = false;

  bool get getLoadingSignup => _loadingSignup;

  setSignupLoading(bool loading) {
    _loadingSignup = loading;
    notifyListeners();
  }







  initialize({required  HomeView homeView}) {



    this.homeView = homeView;



  }

  onSuccess(String msg, String screen) {
    log("onSuccess...................msg, screen..............$screen");
    homeView.onSuccess(msg: '$msg');
    homeView.goto(screen: screen);

  }

  onError(String msg) {
    homeView.onError(errorMsg: msg);


  }
   goto(String msg) {


   }




}




