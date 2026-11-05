import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view/messages_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view/profile_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Wallet/view/wallet_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';

Widget _host(Widget child, {double textScale = 1.0}) => MultiProvider(
  providers: [
    // Fake-backed: this suite checks the tab layouts, not the network, and a
    // failed Home fetch would leave an error toast timer running past the test.
    ChangeNotifierProvider(create: (_) => homeModel(homeDio())),
    // Fake-backed for the same reason as the Home model above: the Tasks tab
    // is four booking calls deep, and a real one would go to the network.
    ChangeNotifierProvider(create: (_) => taskerModel(homeDio())),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
    // Screens gate on the session; these suites are about signed-in
    // behaviour, so it is resolved as a member.
    ChangeNotifierProvider(create: (_) => memberSession(homeDio())),
  ],
  child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: child,
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const sizes = <String, Size>{
    'small phone': Size(320, 640),
    'phone': Size(390, 844),
    'large phone': Size(430, 932),
    'tablet': Size(834, 1112),
    'landscape': Size(844, 390),
  };

  for (final entry in sizes.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('${entry.key} @${scale}x lays out every tab', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final screen in const [
          HomeScreen(),
          TaskerScreen(),
          MessagesScreen(),
          WalletScreen(),
          ProfileScreen(),
        ]) {
          await tester.pumpWidget(_host(screen, textScale: scale));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull);

          // Scroll the whole page to lay out everything below the fold.
          final scrollable = find.byType(Scrollable).first;
          for (var i = 0; i < 12; i++) {
            await tester.drag(scrollable, const Offset(0, -300));
            await tester.pump();
            expect(tester.takeException(), isNull);
          }
        }
      });
    }
  }

  testWidgets('tasks tab switches segments', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const TaskerScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The list sits below the fold, so scroll it into the viewport first.
    // `.first`: the page's own list. The reminder carousel is a (horizontal)
    // scrollable too.
    await tester.scrollUntilVisible(
      find.text('Booked Tasks'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    // The booked bucket and the ongoing one share this segment, with the job
    // that is running now at the top.
    expect(find.text('Cleaning'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('Electrician'), findsWidgets);

    Future<void> tapSegment(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pump();
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tapSegment('History');
    // "Carpentry" shows twice — once as the row's service, once as the trade
    // chip on the "Previously Hired" entry it produced — so the tasker's name
    // is what identifies the row.
    expect(find.text('With Omar Haddad'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    // Only the finished job says when it finished, not the cancelled one.
    expect(find.textContaining('Completed on '), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    await tapSegment('Reviews');
    // From `GET /api/reviews?view=given`, no longer seeded.
    expect(find.textContaining('left the place spotless'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
