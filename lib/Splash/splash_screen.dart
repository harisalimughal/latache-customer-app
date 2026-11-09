import 'package:latache/core/theme/page_backdrop.dart';
import 'package:latache/Authentications/VerifyAccount/screen/verify_account_screen.dart';

import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:latache/Authentications/SignIn/screen/login_screen.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/core/session.dart';
import 'package:latache/locator.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:latache/navigation/router_path.dart' as routes;
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key, required this.mode});
  final ThemeMode mode;

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen>
    with TickerProviderStateMixin
    implements LoginView {
  late NavigationService _navigationService;
  late SharedPrefs _sharedPrefs;
  late SignInViewModel signInViewModel;
  late StartViewModel provider;

  /// Drives the one-shot reveal: the camel lands first, the wordmark settles
  /// in just after it — a small choreography beats both fading in together.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// A slow breathing glow behind the lockup so the screen still feels alive
  /// during the quiet second or two while the login check runs.
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);

  late final Animation<double> _camelScale = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.0, 0.62, curve: Curves.easeOutBack),
  );
  late final Animation<double> _camelOpacity = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.0, 0.38, curve: Curves.easeOut),
  );
  late final Animation<double> _camelTilt = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.0, 0.62, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _textOpacity = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.42, 0.88, curve: Curves.easeOut),
  );
  late final Animation<Offset> _textSlide =
      Tween(begin: const Offset(-0.18, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _entrance,
          curve: const Interval(0.42, 1.0, curve: Curves.easeOutCubic),
        ),
      );
  late final Animation<double> _glowPulse = Tween(
    begin: 0.88,
    end: 1.12,
  ).animate(CurvedAnimation(parent: _glow, curve: Curves.easeInOut));
  late final Animation<double> _glowOpacity = Tween(
    begin: 0.55,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _glow, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _navigationService = locator<NavigationService>();
    _sharedPrefs = SharedPrefs();
    signInViewModel = Provider.of(context, listen: false);
    signInViewModel.init(loginView: this);
    provider = Provider.of<StartViewModel>(context, listen: false);
    provider.fetchLocale();

    _entrance.forward();
    login();
  }

  @override
  void dispose() {
    signInViewModel.detach(this);
    _entrance.dispose();
    _glow.dispose();
    super.dispose();
  }

  /// Every "not signed in yet" branch lands on the same screen, so decide once
  /// and hand off rather than repeating the delayed push six times.
  Future<void> login() async {
    final String? userName = await _sharedPrefs.getEmail();
    final String? userPass = await _sharedPrefs.getPassword();
    final bool? isOk = await _sharedPrefs.getLogoutOk();

    log("n..........$userName...p..........$userPass....isOK...$isOk");

    final bool hasStoredSession =
        isOk == false &&
        userName != null &&
        userName.isNotEmpty &&
        userPass != null &&
        userPass.isNotEmpty;

    if (hasStoredSession) {
      signInViewModel.doLogin(
        userEmail: userName,
        userPass: userPass,
        type: 's',
      );
      return;
    }

    // Nobody is signed in — which is not a reason to stop them at a login
    // screen. `POST /api/guest/token` gets a real bearer token for browsing,
    // and the app opens on the dashboard the way it would for a member. Only
    // the parts that belong to a person are gated, by [SignInGate].
    final SessionViewModel session = context.read<SessionViewModel>();
    final bool browsing = await session.startAsGuest();

    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    if (browsing) {
      _navigationService.navigateAndClearStack(routes.Homescreen);
      return;
    }

    // The guest token could not be minted, so every call the dashboard makes
    // would 401. Signing in is the only way forward, so that is where they go.
    Navigator.pushReplacement(
      context,
      PageTransition(
        // Named, so a later screen can find this Login and go back to it.
        settings: const RouteSettings(name: routes.Login),
        duration: const Duration(milliseconds: 500),
        type: PageTransitionType.fade,
        child: const PageBackdrop(child: Login()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<StartViewModel>(context, listen: true);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background_logo.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Breathing white halo behind the lockup — a true Gaussian
                // blur of a solid circle reads as a soft glow, where a flat
                // radial-gradient ring just looks like a tinted disc.
                AnimatedBuilder(
                  animation: _glow,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _glowOpacity.value,
                      child: Transform.scale(
                        scale: _glowPulse.value,
                        child: child,
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 46,
                          sigmaY: 46,
                        ),
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Camel lands first, wordmark settles in just after.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _entrance,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _camelOpacity.value,
                          child: Transform.rotate(
                            angle: (1 - _camelTilt.value) * -0.35,
                            child: Transform.scale(
                              scale: _camelScale.value,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: const CamelMark(size: 92, glow: false),
                    ),
                    const SizedBox(width: 20),
                    AnimatedBuilder(
                      animation: _entrance,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _textOpacity.value,
                          child: FractionalTranslation(
                            translation: _textSlide.value,
                            child: child,
                          ),
                        );
                      },
                      child: const TextLogo(height: 58),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  setViewModel(t) {
    signInViewModel.baseLoginViewModel = t;
  }

  @override
  gotoScreen(String goto, String routeType) {
    log('login successful');
    // A replayed session can still belong to an account that never cleared its
    // OTP, so send that one to verification rather than the dashboard.
    if (goto == routes.VerifyAccount) {
      // The silent re-login was refused for an unverified address, so no code
      // has been sent yet: the screen asks for one on arrival.
      _navigationService.navigatePushReplace(
        routes.VerifyAccount,
        arguments: VerifyAccountArgs(
          email: signInViewModel.emailToVerify.isNotEmpty
              ? signInViewModel.emailToVerify
              : (signInViewModel.loginResponse?.user?.email ?? ''),
          sendCode: true,
        ),
      );
      return;
    }
    // A replayed session is a real account, so the gates come down.
    context.read<SessionViewModel>().signedIn();
    _navigationService.navigateAndClearStack(routes.Homescreen);
  }

  @override
  showError(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
    // A failed silent re-login should still let the user in by hand.
    _navigationService.navigatePushReplace(routes.Login);
  }

  @override
  showSuccess(String msg) {}
}
