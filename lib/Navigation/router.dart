

import 'package:flutter/material.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';
import 'package:latache/Authentications/signup/screen/Registration.dart';
import 'package:latache/Language/Language_screen.dart';

import 'package:page_transition/page_transition.dart';

import 'router_path.dart' as routes;

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {

    case routes.Signup:
      return PageTransition(
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.rightToLeft,

        child: const Signup()
      );

    case routes.Login:
      return PageTransition(
          duration: const Duration(milliseconds: 500),
          type: PageTransitionType.rightToLeft,
          child:
               const Login()
      );
    case routes.LanguageScreen:
      return PageTransition(
          duration: const Duration(milliseconds: 500),
          type: PageTransitionType.rightToLeft,
          child:
          const ChooseLanguage()
      );








    default:
      return MaterialPageRoute(
        builder: (context) => Scaffold(
          body: Center(
            child: Text('No path for ${settings.name}'),
          ),
        ),
      );
  }
}
