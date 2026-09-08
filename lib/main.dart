//
// import 'package:cosmochat/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
// import 'package:cosmochat/Authentications/signup/view_model/signup_view_model.dart';
// import 'package:cosmochat/Splash/splash_screen.dart';
// import 'package:cosmochat/Templates/View%20Model/SmartEditor.dart';
// import 'package:cosmochat/Templates/View%20Model/open_ai_view_model.dart';
// import 'package:cosmochat/core/shared_prefs.dart';
// import 'package:cosmochat/main/main_view_model/start_view_model.dart';
import 'package:flutter/material.dart';
import 'package:latache/Authentications/ForgotPassword/view_model/forgot_password_view_model.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/app_scroll_behavior.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Splash/splash_screen.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/locator.dart';
import 'package:latache/main/main_view_model/start_view_model.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:provider/provider.dart'; // Import the provider package

import 'Navigation/router.dart' as routes;
import 'l10n/app_localizations.dart';


Future<void> main() async {


  WidgetsFlutterBinding.ensureInitialized();

  // Before any screen can present a payment sheet.
  await StripeCheckout.init();

  ThemeMode mode = await getThemeMode();



  runApp( MyApp(mode: mode,));
}
Future<ThemeMode>  getThemeMode() async{
  SharedPrefs sharedPrefs = SharedPrefs();
  setupLocator();
  ThemeMode mode = ThemeMode.light;
  bool? check = await sharedPrefs.getMode();

  if (check == null) {
    mode = ThemeMode.light;
  }

  if (check == true) {
    mode = ThemeMode.light;
  }

  if (check == false) {
    mode = ThemeMode.dark;
  }
  return mode;
}

class MyApp extends StatelessWidget {
  final ThemeMode mode;

  const MyApp({super.key, Key, required this.mode});

  @override
  Widget build(BuildContext context) {

    return MultiProvider(
        providers: [

          ChangeNotifierProvider(create: (_) => SignUpViewModel()),
          ChangeNotifierProvider(create: (_) => SignInViewModel()),
          ChangeNotifierProvider(create: (_) => ForgotPasswordViewModel()),
          ChangeNotifierProvider(create: (_) =>   StartViewModel()),
          ChangeNotifierProvider(create: (_) => HomeViewModel()),
          ChangeNotifierProvider(create: (_) => TaskerViewModel()),
          ChangeNotifierProvider(create: (_) => ProfileViewModel()),
          ChangeNotifierProvider(create: (_) => WalletViewModel()),
          ChangeNotifierProvider(create: (_) => ChatViewModel()),




        ],
        child:ChangeNotifierProvider<StartViewModel>(
            create: (_) => StartViewModel(),
            child:Consumer<StartViewModel>(builder: (_, model, __)  {
              return  MaterialApp(

                debugShowCheckedModeBanner: false,
                // Android's clamp-and-stretch overscroll on every platform, so
                // an iPhone cannot drag a list off the scaffold.
                scrollBehavior: const AppScrollBehavior(),

                locale: model.getLocal,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home:  Splashscreen(mode: mode,),
                navigatorKey: locator<NavigationService>().navigatorKey,
                onGenerateRoute: routes.generateRoute,

              );
            },

            )

        )

    );
  }
}


