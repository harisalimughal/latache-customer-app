import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Navigation/navigation_service.dart';

/// Stands in for the dashboard.
///
/// The real one is a `PersistentTabView`, and the nav bar package hangs a
/// `GlobalKey<ScaffoldState>` off it — so two of them alive at once is not a
/// tidiness problem, it is a crash. This reproduces that with the same shape
/// and none of the package.
final GlobalKey<ScaffoldState> _dashboardKey = GlobalKey<ScaffoldState>();

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) =>
      Scaffold(key: _dashboardKey, body: const Text('dashboard'));
}

Widget _app(NavigationService nav) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
  navigatorKey: nav.navigatorKey,
  initialRoute: 'home',
  onGenerateRoute: (settings) => MaterialPageRoute(
    settings: settings,
    builder: (_) => settings.name == 'home'
        ? const _Dashboard()
        : const Scaffold(body: Text('login')),
  ),
);

void main() {
  testWidgets('signing in from a gate returns to the dashboard already there', (
    tester,
  ) async {
    final NavigationService nav = NavigationService();
    await tester.pumpWidget(_app(nav));
    await tester.pumpAndSettle();

    // A guest is browsing, taps a locked tab, and the gate pushes login on top
    // of the dashboard they were already on.
    nav.navigateTo('login');
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);

    // Signing in goes *back* to it. The dashboard is session-aware, so it does
    // not need rebuilding — and rebuilding it is what crashed.
    nav.goBack();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('dashboard'), findsOneWidget);
    expect(find.text('login'), findsNothing);
  });

  testWidgets('signing in with login as the root builds the dashboard', (
    tester,
  ) async {
    // Reached from the splash when a guest token could not be minted, or after
    // logging out. There is no dashboard underneath, so one is made.
    final NavigationService nav = NavigationService();
    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        navigatorKey: nav.navigatorKey,
        initialRoute: 'login',
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => settings.name == 'home'
              ? const _Dashboard()
              : const Scaffold(body: Text('login')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    nav.navigateAndClearStack('home');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('building a second dashboard over the first is what crashed', (
    tester,
  ) async {
    // Pins the reason login pops rather than pushes. The nav bar package hangs
    // a GlobalKey<ScaffoldState> off each PersistentTabView, and two alive at
    // once — even only during a transition — is "Multiple widgets used the
    // same GlobalKey".
    final NavigationService nav = NavigationService();
    await tester.pumpWidget(_app(nav));
    await tester.pumpAndSettle();

    nav.navigateTo('login');
    await tester.pumpAndSettle();

    nav.navigatePushReplace('home');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNotNull);
  });

  testWidgets('finishing a password reset leaves login as the only route', (
    tester,
  ) async {
    final NavigationService nav = NavigationService();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        navigatorKey: nav.navigatorKey,
        initialRoute: 'login',
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(body: Text(settings.name ?? '')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Login, then Forgot Password, then the code-and-new-password screen.
    nav.navigateTo('forgot');
    await tester.pumpAndSettle();
    nav.navigateTo('reset');
    await tester.pumpAndSettle();

    // What the screen used to do: only the top route is swapped, so Forgot
    // Password is still underneath — which is where a successful login then
    // popped back to.
    nav.navigatePushReplace('login');
    await tester.pumpAndSettle();
    expect(nav.canGoBack(), isTrue);
    nav.goBack();
    await tester.pumpAndSettle();
    expect(find.text('forgot'), findsOneWidget);

    // What it does now.
    nav.navigateTo('reset');
    await tester.pumpAndSettle();
    nav.navigateAndClearStack('login');
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);
    expect(nav.canGoBack(), isFalse);
  });
}
