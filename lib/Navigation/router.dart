import 'package:flutter/material.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';
import 'package:latache/Authentications/ForgotPassword/screen/forgot_password_screen.dart';
import 'package:latache/Authentications/ForgotPassword/screen/reset_password_screen.dart';
import 'package:latache/Authentications/VerifyAccount/screen/verify_account_screen.dart';
import 'package:latache/Authentications/signup/screen/Registration.dart';
import 'package:latache/Home/view/dashboard_screen.dart';

import 'package:latache/core/theme/page_backdrop.dart';
import 'package:page_transition/page_transition.dart';

import 'router_path.dart' as routes;

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case routes.Signup:
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,

        child: const PageBackdrop(child: Signup()),
      );

    case routes.Login:
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,
        child: const PageBackdrop(child: Login()),
      );

    case routes.Homescreen:
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 400),
        type: PageTransitionType.fade,
        child: const PageBackdrop(child: DashboardScreen()),
      );

    case routes.ForgotPassword:
      final args = settings.arguments;
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,
        child: PageBackdrop(
          child: ForgotPasswordScreen(email: args is String ? args : ''),
        ),
      );

    case routes.ResetPassword:
      final args = settings.arguments;
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,
        child: PageBackdrop(
          child: ResetPasswordScreen(email: args is String ? args : ''),
        ),
      );

    case routes.VerifyAccount:
      final args = settings.arguments;
      final VerifyAccountArgs verifyArgs = args is VerifyAccountArgs
          ? args
          : VerifyAccountArgs(email: args is String ? args : '');
      return PageTransition(
        settings: settings,
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,
        child: PageBackdrop(
          child: VerifyAccountScreen(
            email: verifyArgs.email,
            sendCodeOnOpen: verifyArgs.sendCode,
          ),
        ),
      );

    default:
      return MaterialPageRoute(
        builder: (context) =>
            Scaffold(body: Center(child: Text('No path for ${settings.name}'))),
      );
  }
}
