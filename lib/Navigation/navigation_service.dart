


import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';



class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<dynamic>? navigateTo(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState
        ?.pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic>? navigatePushReplace(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState
        ?.pushReplacementNamed(routeName, arguments: arguments);
  }
  //
  // Future<dynamic> pushNamedAndRemoveUntil(String til, String routName) {
  //   try {
  //     var a = navigatorKey.currentState!.pushNamedAndRemoveUntil(
  //       til,
  //       ModalRoute.withName(routName),
  //     );
  //     return a;
  //   } catch (e) {
  //     throw e;
  //   }
  // }
  Future<dynamic> pushNamedAndRemoveUntil(
      String til,
      String routName,
      {Map<String, dynamic>? arguments}
      ) {
    try {
      var a = navigatorKey.currentState!.pushNamedAndRemoveUntil(
        til,
        ModalRoute.withName(routName),
        arguments: arguments,  // Pass arguments here
      );
      return a;
    } catch (e) {
      throw e;
    }
  }


  void popUntil(String routName) {
    log('1234');
    try {
      var a = navigatorKey.currentState!.popUntil(
        ModalRoute.withName(routName),
      );
      return a;
    } catch (e) {
      log("error pop: ${e.toString()} ");
      throw e;
    }
  }

  goBack() {
    return navigatorKey.currentState!.pop();
  }

  maybeGoBack() {
    return navigatorKey.currentState!.maybePop();
  }

  goToRoot() {
    return navigatorKey.currentState!.popUntil((route) => route.isFirst);
  }

  bool canGoBack() {

    return navigatorKey.currentState!.canPop();
  }

  pushAndRemoveUntil() {
    navigatorKey.currentState!.pushAndRemoveUntil(
      MaterialPageRoute(builder: (BuildContext context) =>  const Login()),
      ModalRoute.withName('/'),
    );
  }
}
