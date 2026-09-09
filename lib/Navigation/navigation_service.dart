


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
  /// Makes [routeName] the only route in the stack.
  ///
  /// This is what the dashboard needs. `pushReplacementNamed` only replaces the
  /// route on top, so signing in from a gate — guest dashboard → login →
  /// dashboard — would leave the guest's dashboard underneath. Two
  /// `PersistentTabView`s alive at once share the nav bar package's
  /// `GlobalKey<ScaffoldState>`, and Flutter throws on the duplicate.
  Future<dynamic>? navigateAndClearStack(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState?.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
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
