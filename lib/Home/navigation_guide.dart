// =============================================================================
// LATACHE — NAVIGATION CHEAT SHEET (persistent_bottom_nav_bar_v2 ^6.4.0)
// =============================================================================
// Reference only. This file is 100% comments, so it compiles to nothing and
// changes no behaviour. Copy the snippets you need out of it.
//
// Package source, if you want to read along:
//   ~/.pub-cache/hosted/pub.dev/persistent_bottom_nav_bar_v2-6.4.0/lib/
//
// -----------------------------------------------------------------------------
// 0. FILE MAP OF THE HOME MODULE
// -----------------------------------------------------------------------------
// lib/Home/
//   view/dashboard_screen.dart           -> PersistentTabView host (the 5 tabs)
//   view/home_screen.dart                -> Home tab UI (header, grid, taskers)
//   view/tab_placeholder_screen.dart     -> shell for the not-yet-built areas
//
// The other four tabs live in their own modules, each behind one view model:
//   lib/Tasker/    -> Tasks tab            (TaskerViewModel)
//   lib/Messages/  -> Messages tab + chat  (ChatViewModel, also the booking
//                                           chat sheet)
//   lib/Wallet/    -> Wallet tab + cards   (WalletViewModel, also the booking
//                                           payment step)
//   lib/Profile/   -> Profile tab, account (ProfileViewModel, also the
//                     screens, notifications  notification feed the bell opens)
//   view_model/home_view_model.dart      -> the shared VM: tab shell (owns the
//                                           PersistentTabController), Home tab
//                                           data, service location, category
//                                           results and the tasker profile
//   view_model/booking_view_model.dart   -> the booking transaction (schedule
//                                           + cost estimate), per-flow scoped
//   model/service_category.dart          -> category grid item
//   model/tasker.dart                    -> featured tasker item
//   widgets/latache_nav_bar.dart         -> the custom nav bar
//   navigation_guide.dart                -> this file
//
// Route entry point:  lib/Navigation/router.dart  -> case routes.Homescreen
// Route names:        lib/Navigation/router_path.dart
// Global service:     lib/Navigation/navigation_service.dart (ROOT navigator)
//
//
// =============================================================================
// 1. THE BIG IDEA: THERE ARE TWO NAVIGATORS
// =============================================================================
//
//   MaterialApp
//     └── ROOT Navigator            <- navigatorKey in NavigationService
//           └── DashboardScreen (PersistentTabView)
//                 ├── Tab 0 Navigator   <- its own stack   \
//                 ├── Tab 1 Navigator   <- its own stack    |  created by
//                 ├── Tab 2 Navigator   <- its own stack    |  CustomTabView
//                 ├── Tab 3 Navigator   <- its own stack    |
//                 └── Tab 4 Navigator   <- its own stack   /
//
// Push on a TAB navigator  -> the new screen sits ABOVE the tab content but
//                             BELOW the nav bar. Bar stays visible. Tab keeps
//                             its own back stack.
// Push on the ROOT navigator -> the new screen covers the ENTIRE dashboard,
//                             nav bar included.
//
// Everything below is just "which of those two am I pushing on".
//
//
// =============================================================================
// 2. THE PACKAGE'S OWN NAVIGATION API
// =============================================================================
// Defined in: lib/utils/navigator_functions.dart
// They are TOP-LEVEL FUNCTIONS (not a class), exported from
//   package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart
//
// --- push a WIDGET -----------------------------------------------------------
//   pushScreen<T>(
//     BuildContext context, {
//     required Widget screen,
//     bool withNavBar = false,                 // <-- !! DEFAULT IS FALSE !!
//     PageTransitionAnimation pageTransitionAnimation =
//         PageTransitionAnimation.platform,
//     RouteSettings? settings,
//   })
//   pushScreenWithNavBar<T>(BuildContext context, Widget screen)
//   pushScreenWithoutNavBar<T>(BuildContext context, Widget screen)
//
// --- push a ROUTE (MaterialPageRoute, your PageTransition, ...) ---------------
//   pushWithNavBar<T>(BuildContext context, Route<T> route)
//   pushWithoutNavBar<T>(BuildContext context, Route<T> route)
//
// --- replace -----------------------------------------------------------------
//   pushReplacementWithNavBar<T, TO>(BuildContext c, Route<T> r, {TO? result})
//   pushReplacementWithoutNavBar<T, TO>(BuildContext c, Route<T> r, {TO? result})
//
// --- pop ---------------------------------------------------------------------
//   popAllScreensOfCurrentTab(BuildContext context)
//
// There is NO magic inside them. The whole implementation is:
//
//   Navigator.of(context, rootNavigator: !withNavBar).push<T>(...);
//
// So `withNavBar: true` == "nearest navigator" == the tab's navigator.
//    `withNavBar: false` == "rootNavigator: true" == over the whole app.
//
// PageTransitionAnimation values (models/page_route_transitions.dart):
//   platform, cupertino, slideRight, scale, rotate, sizeUp, fade,
//   scaleRotate, slideUp
//
//
// =============================================================================
// 3. RECIPES — COPY THESE
// =============================================================================
//
// --- 3.1 Open a detail screen INSIDE the current tab (bar stays) -------------
//
//   pushScreen(
//     context,
//     withNavBar: true,
//     screen: const TaskDetailScreen(),
//     pageTransitionAnimation: PageTransitionAnimation.cupertino,
//   );
//
//   // shorthand, same thing:
//   pushScreenWithNavBar(context, const TaskDetailScreen());
//
//   // plain Flutter also works, because the nearest Navigator IS the tab's:
//   Navigator.of(context).push(
//     MaterialPageRoute(builder: (_) => const TaskDetailScreen()),
//   );
//
//   // by NAME (resolved through lib/Navigation/router.dart):
//   Navigator.of(context).pushNamed(router.VerifyAccount, arguments: 'a@b.com');
//
//   // Live examples in home_screen.dart: tapping a category, a tasker card,
//   // or "View All" — all go through _openInTab().
//
// --- 3.2 Open a screen OVER the nav bar (full screen) ------------------------
//
//   pushScreenWithoutNavBar(context, const FullScreenGallery());
//
//   // or by name on the root navigator:
//   Navigator.of(context, rootNavigator: true).pushNamed(router.Signup);
//
//   // or via the app-wide service (it holds the ROOT key, so same effect):
//   locator<NavigationService>().navigateTo(router.Signup);
//
// --- 3.3 Switch TABS from code ----------------------------------------------
//
//   // The controller lives in HomeViewModel, so any screen can reach it:
//   context.read<HomeViewModel>().goToTab(1);   // 1 = Tasks
//
//   // which internally is:
//   //   tabController.jumpToTab(1);
//
//
// --- 3.4 Go back -------------------------------------------------------------
//
//   Navigator.of(context).pop();          // one step, inside the tab
//   popAllScreensOfCurrentTab(context);   // straight back to the tab root
//   context.read<HomeViewModel>().tabController.jumpToPreviousTab();
//
// --- 3.5 Return a RESULT from an in-tab screen -------------------------------
//
//   final picked = await pushScreen<String>(
//     context,
//     withNavBar: true,
//     screen: const PickCategoryScreen(),
//   );
//   // and inside PickCategoryScreen:  Navigator.of(context).pop('groceries');
//
// --- 3.6 Leave the dashboard entirely (logout / session expired) -------------
//
//   // MUST be the root navigator, otherwise Login opens inside a tab with the
//   // nav bar still on screen.
//   final nav = locator<NavigationService>();
//   nav.navigatePushReplace(router.Login);
//
// --- 3.7 Enter the dashboard (already wired) ---------------------------------
//
//   // login_screen.dart -> gotoScreen()  and  splash_screen.dart
//   _navigationService.navigatePushReplace(router.Homescreen);
//   // pushReplace, so Login is not left underneath the dashboard.
//
//
// =============================================================================
// 4. PersistentTabController — THE TAB-LEVEL API
// =============================================================================
// models/persistent_tab_controller.dart
//
//   controller.index               // currently visible tab
//   controller.previousIndex       // tab before the last switch
//   controller.tabHistory          // List<int>, used by the back button
//   controller.jumpToTab(2);       // switch tab
//   controller.jumpToPreviousTab();// undo one tab switch
//   controller.historyIsEmpty();
//   controller.openDrawer();       // if PersistentTabView.drawer is set
//
// Constructor options:
//   PersistentTabController(
//     initialIndex: 0,
//     historyLength: 5,               // 0 = disabled -> back exits the app
//     clearHistoryOnInitialIndex: false,
//   )
//
// WHO OWNS IT: HomeViewModel (view_model/home_view_model.dart). It is created
// there and disposed in HomeViewModel.dispose(), so DashboardScreen must NOT
// dispose it. Reason: any tab can switch tabs without reaching into the
// dashboard's State.
//
//
// =============================================================================
// 5. ANDROID BACK BUTTON — WHAT HAPPENS
// =============================================================================
// components/persistent_tab_view.dart -> _handlePop()
//
//   1. Can the CURRENT tab's navigator pop?  -> pop it.
//   2. Else, is tabHistory non-empty?        -> jumpToPreviousTab().
//   3. Else                                  -> the app exits.
//
// Controlled by `handleAndroidBackButtonPress: true` on PersistentTabView
// (already enabled in dashboard_screen.dart).
//
// Tapping the ALREADY SELECTED tab is a separate config:
//
//   selectedTabPressConfig: SelectedTabPressConfig(
//     popAction: PopActionType.all,   // all | single | none
//     scrollToTop: true,              // needs PersistentTabConfig.scrollController
//     onPressed: (hadScreensPushed) {},
//   )
//
//
// =============================================================================
// 6. NavigatorConfig — PER-TAB ROUTING
// =============================================================================
// Set on each PersistentTabConfig (see dashboard_screen.dart):
//
//   PersistentTabConfig(
//     screen: const HomeScreen(),
//     item: _item(Icons.home_outlined, 'Home'),
//     navigatorConfig: NavigatorConfig(
//       navigatorKey: homeTabKey,            // optional, see section 7
//       initialRoute: null,
//       routes: {                            // routes scoped to THIS tab only
//         '/detail': (context) => const TaskDetailScreen(),
//       },
//       onGenerateRoute: routes.generateRoute,
//       onUnknownRoute: null,
//       navigatorObservers: [],
//     ),
//   )
//
// ROUTE LOOKUP ORDER when you pushNamed inside a tab
// (components/custom_tab_view.dart -> _onGenerateRoute):
//
//   1. name == '/'                      -> the tab's `screen`
//   2. navigatorConfig.routes[name]     -> per-tab route table
//   3. MaterialApp.onGenerateRoute      -> YOUR lib/Navigation/router.dart
//   4. navigatorConfig.onGenerateRoute  -> per-tab fallback
//   5. onUnknownRoute                   -> throws if null
//
// Note step 3: your global routes already resolve inside tabs even without a
// NavigatorConfig. Passing it is for per-tab routes and for the navigatorKey.
//
//
// =============================================================================
// 7. NAVIGATING WITHOUT A BuildContext (NavigationService style)
// =============================================================================
// Give the tab its own key, then drive that key from anywhere — same pattern as
// NavigationService, but scoped to one tab instead of the whole app.
//
//   // somewhere shared, e.g. next to the locator:
//   final GlobalKey<NavigatorState> homeTabKey = GlobalKey<NavigatorState>();
//
//   PersistentTabConfig(
//     screen: const HomeScreen(),
//     item: _item(Icons.home_outlined, 'Home'),
//     navigatorConfig: NavigatorConfig(
//       navigatorKey: homeTabKey,
//       onGenerateRoute: routes.generateRoute,
//     ),
//   )
//
//   // then, no context needed:
//   homeTabKey.currentState?.pushNamed(router.VerifyAccount);
//
// Deep link "switch to Tasks AND open a detail there":
//
//   context.read<HomeViewModel>().goToTab(1);
//   tasksTabKey.currentState?.pushNamed('/detail', arguments: taskId);
//
//
// =============================================================================
// 8. GOTCHAS / THINGS THAT BIT US
// =============================================================================
//
// [1] pushScreen(...) defaults to withNavBar: FALSE. If your bar disappears
//     for no reason, this is why. Use pushScreenWithNavBar or pass the flag.
//
// [2] NavigationService.navigatorKey is the ROOT navigator. Every method on it
//     (navigateTo, navigatePushReplace, popUntil, pushNamedAndRemoveUntil)
//     bypasses the tab navigators. Correct for login/logout, WRONG for in-tab
//     navigation.
//
// [3] pushReplacement replaces only the TOP route, never what is under it.
//     That is what caused the old "back from Login shows Login again" bug:
//     stack was [Splash, Login, Signup] and Signup pushReplaced Login ->
//     [Splash, Login, Login]. If a screen is already below you, POP to it.
//     See Registration.dart -> _goToLogin().
//
// [4] Routes must pass `settings: settings` to PageTransition (router.dart),
//     otherwise routes have NO NAME and ModalRoute.withName never matches ->
//     popUntil() empties the stack (black screen) and
//     pushNamedAndRemoveUntil() wipes it. Already fixed there; keep it in mind
//     when adding new cases.
//
// [5] Do not dispose the PersistentTabController in DashboardScreen — the
//     view model owns it (section 4).
//
// [6] Nav bar styling comes from each tab's ItemConfig, not from the bar
//     widget: icon (active, filled) / inactiveIcon (outline) /
//     activeForegroundColor / inactiveForegroundColor / textStyle, and
//     activeColorSecondary which becomes the terracotta-wash pill behind the
//     selected tab. Bar chrome (white, 26px top radius, layered shadow,
//     padding) is the NavBarDecoration passed to LatacheNavBar.
//
// [7] The package pulls in go_router transitively (it powers
//     PersistentTabView.router). We do not use that constructor.
//
//
// =============================================================================
// 9. QUICK DECISION TABLE
// =============================================================================
//
//   I want to ...                        | Use
//   -------------------------------------+--------------------------------------
//   open a detail, keep the bar          | pushScreenWithNavBar(context, screen)
//   open a named route, keep the bar     | Navigator.of(context).pushNamed(name)
//   open full screen over the bar        | pushScreenWithoutNavBar(context, s)
//   switch tab                           | context.read<HomeViewModel>().goToTab(i)
//   back one step in the tab             | Navigator.of(context).pop()
//   back to the tab's first screen       | popAllScreensOfCurrentTab(context)
//   go back to the previously used tab   | tabController.jumpToPreviousTab()
//   log out / go to Login                | NavigationService.navigatePushReplace
//   enter the dashboard after login      | NavigationService.navigatePushReplace
//                                        |   (router.Homescreen)
//
// =============================================================================
