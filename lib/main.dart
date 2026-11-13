import 'dart:developer';
import 'dart:ui' show PlatformDispatcher;

import 'package:latache/Utils/glass.dart';
import 'package:latache/core/screen_fit.dart';
import 'package:flutter/material.dart';
import 'package:latache/Authentications/ForgotPassword/view_model/forgot_password_view_model.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/app_scroll_behavior.dart';
import 'package:latache/Utils/app_theme.dart';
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

import 'package:latache/core/session.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:latache/Calls/call_kit_service.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/core/locale/locale_refresher.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/core/notifications/in_app_notifications.dart';
import 'package:latache/core/notifications/notification_router.dart';
import 'package:latache/core/notifications/push_notifications.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/theme/page_backdrop.dart';
import 'package:latache/core/active_timer_overlay.dart';
import 'package:latache/core/active_timer_view_model.dart';
import 'package:latache/core/theme/palette_scope.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/core/theme/theme_reveal.dart';
import 'package:latache/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Before any screen can present a payment sheet.
  await StripeCheckout.init();

  ThemeMode mode = await getThemeMode();

  // Before the first frame, so the app opens in the customer's language
  // rather than flashing English and switching. Falls back to the phone's own
  // language when they have never chosen one.
  final LocaleController locales = LocaleController();
  await locales.load(deviceLocale: PlatformDispatcher.instance.locale);

  // Likewise light or dark, so the app does not open light and flash to dark.
  final ThemeController themes = ThemeController();
  await themes.load();

  final GlobalKey<NavigatorState> navigatorKey =
      locator<NavigationService>().navigatorKey;

  // A tasker calling rings from any screen, for as long as the app is open.
  final IncomingCallWatcher calls = IncomingCallWatcher(
    realtime: RealtimeService.shared,
    navigatorKey: navigatorKey,
  )..start();

  // In the background or closed, a call rings with the system call UI; its
  // Accept and Decline are handled here.
  CallKitService.shared = CallKitService(RealtimeService.shared, calls)
    ..start();

  // Tapping a notification — in the feed, in a banner, or in the system tray —
  // opens what it is about.
  final NotificationRouter router = NotificationRouter(
    navigatorKey: navigatorKey,
  );
  NotificationRouter.shared = router;

  // A notification that arrives while the app is open is shown as a banner
  // over whatever the customer is doing.
  InAppNotificationWatcher(navigatorKey: navigatorKey, router: router).start();

  await _startPushNotifications(router);

  runApp(MyApp(mode: mode, locales: locales, themes: themes));
}

/// Firebase, and this device's push registration.
///
/// Push is an extra channel — the socket and the notification feed carry the
/// same events — so a Firebase that will not start (no `google-services.json`,
/// a simulator with no APNs token) costs push, not the app.
Future<void> _startPushNotifications(NotificationRouter router) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(_onBackgroundPush);
    PushNotifications.shared = PushNotifications(
      messaging: const FirebasePushMessaging(),
      notifier: SystemNotifier(),
    )..router = router;
  } catch (e) {
    log(e.toString(), name: 'push | main');
  }
}

/// Runs in its own isolate when a push arrives with the app in the background
/// or closed.
///
/// The backend sends data-only pushes, so nothing is drawn unless this draws
/// it: without this the customer sees no notification at all until they next
/// open the app. A call is rung here rather than merely announced.
@pragma('vm:entry-point')
Future<void> _onBackgroundPush(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
    if (CallNotifications.isIncomingCall(data)) {
      // Decline taps while the app is killed go to this handler's own
      // engine; it tells the server (see `callKitBackgroundHandler`).
      await FlutterCallkitIncoming.onBackgroundMessage(
        callKitBackgroundHandler,
      );
    }
    await CallNotifications.prepareChannels();
    await CallNotifications.show(
      data,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
    );
  } catch (e) {
    log(e.toString(), name: 'backgroundPush | main');
  }
}

Future<ThemeMode> getThemeMode() async {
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

  /// Built before `runApp` so the first frame is already in the right
  /// language, and shared rather than recreated so changing it rebuilds.
  final LocaleController locales;

  /// Light or dark; shared for the same reason as [locales].
  final ThemeController themes;

  const MyApp({
    super.key,
    required this.mode,
    required this.locales,
    required this.themes,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provided first: every gate in the app reads it, and the splash
        // decides it before anything else is built.
        ChangeNotifierProvider(create: (_) => SessionViewModel()),
        // Which job has its timer running, for the floating timer over every screen.
        ChangeNotifierProvider(create: (_) => ActiveTimerViewModel()),
        ChangeNotifierProvider(create: (_) => SignUpViewModel()),
        ChangeNotifierProvider(create: (_) => SignInViewModel()),
        ChangeNotifierProvider(create: (_) => ForgotPasswordViewModel()),
        ChangeNotifierProvider(create: (_) => StartViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => TaskerViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => WalletViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleController>.value(value: locales),
          ChangeNotifierProvider<ThemeController>.value(value: themes),
        ],
        child: Consumer2<LocaleController, ThemeController>(
          builder: (_, model, theme, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              // Without this the app runs on stock Material defaults, whose
              // seed colour is purple — see [AppTheme].
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: theme.themeMode,
              // Android's clamp-and-stretch overscroll on every platform, so
              // an iPhone cannot drag a list off the scaffold.
              scrollBehavior: const AppScrollBehavior(),

              locale: model.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocale.supportedLocales,
              // What the phone asks for, resolved against what Latache
              // offers. Without this a Moroccan phone set to Darija would
              // fall through to the first supported locale — English.
              localeResolutionCallback: (device, _) =>
                  AppLocale.resolve(device).locale,
              // Re-fetches server-translated content when the language
              // changes, so the catalogue does not stay in the old one.
              // A narrow phone shows the same layout as a regular one,
              // scaled to fit, rather than crowding it.
              builder: (_, child) => ScreenFit(
                child: ThemeReveal(
                child: PaletteScope(
                  // The dark gradient behind every page.
                  child: PageBackdrop(
                    // Every card on every page is frosted glass over the page
                    // ground.
                    child: GlassScope(
                      // The running timer floats over whatever screen the
                      // customer goes to, and takes them back to it.
                      child: child == null
                          ? const SizedBox.shrink()
                          : ActiveTimerOverlay(child: LocaleRefresher(child: child)),
                    ),
                  ),
                ),
              ),
              ),
              // The switch is drawn by ThemeReveal; an animated theme would
              // repaint every screen once per frame for nothing.
              themeAnimationDuration: Duration.zero,
              home: Splashscreen(mode: mode),
              navigatorKey: locator<NavigationService>().navigatorKey,
              onGenerateRoute: routes.generateRoute,
            );
          },
        ),
      ),
    );
  }
}
