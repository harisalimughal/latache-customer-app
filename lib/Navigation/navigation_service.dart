import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';
import 'package:latache/Navigation/router_path.dart' as routes;

class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<dynamic>? navigateTo(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState?.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  Future<dynamic>? navigatePushReplace(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState?.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  /// Makes [routeName] the only route in the stack.
  ///
  /// This is what the dashboard needs. `pushReplacementNamed` only replaces the
  /// route on top, so signing in from a gate — guest dashboard → login →
  /// dashboard — would leave the guest's dashboard underneath. Two
  /// `PersistentTabView`s alive at once share the nav bar package's
  /// `GlobalKey<ScaffoldState>`, and Flutter throws on the duplicate.
  Future<dynamic>? navigateAndClearStack(
    String routeName, {
    dynamic arguments,
  }) {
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
    String routName, {
    Map<String, dynamic>? arguments,
  }) {
    try {
      var a = navigatorKey.currentState!.pushNamedAndRemoveUntil(
        til,
        ModalRoute.withName(routName),
        arguments: arguments, // Pass arguments here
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
      MaterialPageRoute(
        settings: const RouteSettings(name: routes.Login),
        builder: (BuildContext context) => const Login(),
      ),
      ModalRoute.withName('/'),
    );
  }

  /// Pops back to the route named [routeName], past however many screens sit
  /// on top of it. True when it was found; false when the stack ran out first,
  /// in which case only the first route is left and the caller decides what
  /// to open.
  static bool popBackTo(NavigatorState navigator, String routeName) {
    String? landedOn;
    navigator.popUntil((route) {
      final bool stop = route.settings.name == routeName || route.isFirst;
      if (stop) landedOn = route.settings.name;
      return stop;
    });
    return landedOn == routeName;
  }
}
