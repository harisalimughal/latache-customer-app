import 'dart:developer';

import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/locator.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:latache/navigation/router_path.dart' as routes;
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key, required this.mode});
  final ThemeMode mode;

  @override
  _SplashscreenState createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> implements LoginView {
  late NavigationService _navigationService;
  late SharedPrefs _sharedPrefs;
  late SignInViewModel signInViewModel;
  late StartViewModel provider ;

  @override
  void initState() {
    super.initState();
    print('insdie splash');
    _navigationService = locator<NavigationService>();
    _sharedPrefs= SharedPrefs();
    signInViewModel =Provider.of(context,listen: false);
    signInViewModel.init(loginView: this);
 provider = Provider.of<StartViewModel>(context, listen: false);

    provider.fetchLocale();

      login();



  }
  Future<void> login() async {

    String? userName = await _sharedPrefs.getEmail();
    String? userPass = await _sharedPrefs.getPassword();
    bool? isOk = await _sharedPrefs.getLogoutOk();

    log("n..........$userName...p..........$userPass....isOK...$isOk");

    if (isOk == null) {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }

    if (isOk == true) {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }

    if (userPass == null) {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }

    if (userName == null) {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }

    if (userPass == '') {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }

    if (userName == '') {
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.push(
            context,
            PageTransition(
                duration: const Duration(milliseconds: 500),
                type: PageTransitionType.rightToLeft,
                child: const Login()));
      });
      return;
    }
    signInViewModel.doLogin(userEmail: userName , userPass: userPass, type: 's');


  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<StartViewModel>(context, listen: true);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF086FC4), // Foundation primary blue color
              Color(0xFF73CAEB), // Violet color
            ],
          ),
        ),
        child: Center(
          child: SizedBox(
            height: 300,
            // child: Image.asset('assets/images/cosmo.png'), // Ensure the path matches the image in assets
          ),
        ),
      ),
    );
  }


  @override
  setViewModel(t) {
    setViewModel(t) => signInViewModel.baseLoginViewModel = t;

  }

  @override
  gotoScreen(String goto, String routeType) {
    if(goto==routes.LanguageScreen){
      print('login successfull');
      // _navigationService.navigatePushReplace(routes.LanguageScreen);

    }

  }

  @override
  showError(String msg) {
    ToastMessages.showToast(
      context: context,
      bgColor: Colors.red,
      icon: const Icon(Icons.error),
      text: msg,

    );
  }

  @override
  showSuccess(String msg) {

  }
}


 


