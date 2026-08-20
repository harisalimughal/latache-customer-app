import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child, {double textScale = 1.0}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => HomeViewModel()),
    ChangeNotifierProvider(create: (_) => TaskerViewModel()),
    ChangeNotifierProvider(create: (_) => WalletViewModel()),
    ChangeNotifierProvider(create: (_) => ProfileViewModel()),
    ChangeNotifierProvider(create: (_) => ChatViewModel()),
  ],
  child: MaterialApp(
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
    await tester.scrollUntilVisible(find.text('Booked Tasks'), 300);
    await tester.pump();
    expect(find.text('Electrician'), findsWidgets);

    Future<void> tapSegment(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pump();
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tapSegment('History');
    expect(find.text('Carpentry'), findsOneWidget);
    await tapSegment('Reviews');
    expect(find.textContaining('perfectly level'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
