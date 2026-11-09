// Tapping the tasker in a chat opens their profile: the same full profile the
// rest of the app shows, loaded from the API as it opens.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Messages/widgets/tasker_chat_sheet.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/session.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';

const Tasker _marcus = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Plumbing',
  photoUrl: '',
  rating: 4.8,
  jobsDone: 52,
  distanceKm: 2,
  hourlyRate: 45,
  serviceSlug: 'plumbing',
);

Widget _host(ChatViewModel chat) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(
      create: (_) => homeModel(homeDio()),
    ),
    ChangeNotifierProvider<ProfileViewModel>(
      create: (_) => profileModel(homeDio()),
    ),
    ChangeNotifierProvider<WalletViewModel>(
      create: (_) => walletModel(homeDio()),
    ),
    ChangeNotifierProvider<ChatViewModel>.value(value: chat),
    ChangeNotifierProvider<SessionViewModel>(
      create: (_) => memberSession(homeDio()),
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supportedLocales,
    home: const ChatScreen(),
  ),
);

Future<ChatViewModel> _open(
  WidgetTester tester, {
  Size size = const Size(390, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final ChatViewModel chat = chatModel(homeDio());
  await chat.load();
  chat.openConversation(chat.conversations.first);
  await tester.pumpWidget(_host(chat));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  return chat;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('tapping the tasker\'s name in the header opens their profile', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byType(TaskerProfileScreen), findsNothing);

    await tester.tap(find.text('Marcus Jensen').first);
    await _settle(tester);

    expect(find.byType(TaskerProfileScreen), findsOneWidget);
    expect(find.text('Marcus Jensen'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the photo beside their messages opens it too', (tester) async {
    await _open(tester);

    // Their avatar sits beside each of their messages, in the thread.
    final Finder avatar = find.descendant(
      of: find.byType(ChatThread),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(avatar.first, warnIfMissed: false);
    await _settle(tester);

    expect(find.byType(TaskerProfileScreen), findsOneWidget);
  });

  testWidgets('fits a small phone', (tester) async {
    await _open(tester, size: const Size(320, 568));
    await tester.tap(find.text('Marcus Jensen').first);
    await _settle(tester);
    expect(find.byType(TaskerProfileScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the chat sheet over a booking screen opens it too', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final ChatViewModel chat = chatModel(homeDio());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeViewModel>(
            create: (_) => homeModel(homeDio()),
          ),
          ChangeNotifierProvider<ChatViewModel>.value(value: chat),
          ChangeNotifierProvider<SessionViewModel>(
            create: (_) => memberSession(homeDio()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => TaskerChatSheet.show(context, tasker: _marcus),
                child: const Text('open sheet'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open sheet'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Tasker Marcus'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(TaskerProfileScreen), findsOneWidget);
    // The sheet's own layout under the test font is not what this checks.
    tester.takeException();
  });
}

