import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view/messages_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view/notifications_screen.dart';
import 'package:latache/Profile/view/personal_information_screen.dart';
import 'package:latache/Profile/view/profile_screen.dart';
import 'package:latache/Profile/view/saved_addresses_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view/add_payment_method_screen.dart';
import 'package:latache/Wallet/view/payment_methods_screen.dart';
import 'package:latache/Wallet/view/wallet_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hosts a screen with the app-level providers it expects. Individual view
/// models can be passed in when a test needs to assert against them.
Widget _host(
  Widget child, {
  double textScale = 1.0,
  HomeViewModel? home,
  ProfileViewModel? profile,
  WalletViewModel? wallet,
  ChatViewModel? chat,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(
      create: (_) => home ?? HomeViewModel(),
    ),
    ChangeNotifierProvider<ProfileViewModel>(
      create: (_) => profile ?? ProfileViewModel(),
    ),
    ChangeNotifierProvider<WalletViewModel>(
      create: (_) => wallet ?? WalletViewModel(),
    ),
    ChangeNotifierProvider<ChatViewModel>(
      create: (_) => chat ?? ChatViewModel(),
    ),
  ],
  child: MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: child,
    ),
  ),
);

/// Lets the post-frame loads in each view model settle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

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
      testWidgets('${entry.key} @${scale}x lays out the account screens', (
        tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final Map<String, Widget> screens = {
          'profile': const ProfileScreen(),
          'personal information': const PersonalInformationScreen(),
          'saved addresses': const SavedAddressesScreen(),
          'notifications': const NotificationsScreen(),
          'wallet': const WalletScreen(),
          'payment methods': const PaymentMethodsScreen(),
          'add payment method': const AddPaymentMethodScreen(),
          'messages': const MessagesScreen(),
        };

        for (final screen in screens.entries) {
          await tester.pumpWidget(_host(screen.value, textScale: scale));
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: screen.key);

          // Scroll the page to lay out everything below the fold.
          final scrollable = find.byType(Scrollable).first;
          for (var i = 0; i < 10; i++) {
            await tester.drag(scrollable, const Offset(0, -300));
            await tester.pump();
            expect(tester.takeException(), isNull, reason: screen.key);
          }
        }
      });
    }
  }

  testWidgets('the profile tab shows the account and its counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const ProfileScreen()));
    await _settle(tester);

    expect(find.text('Sarah Al-Mansouri'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
    // The saved-address count comes from the same view model as the list.
    expect(find.text('2 saved locations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a default address moves the app-wide location', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    final ProfileViewModel profile = ProfileViewModel();
    await tester.pumpWidget(
      _host(const SavedAddressesScreen(), home: home, profile: profile),
    );
    profile.boot();
    await _settle(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('DEFAULT'), findsOneWidget);

    await tester.tap(find.text('Office'));
    await tester.pump(const Duration(milliseconds: 400));

    // The badge moved, and so did the location the tasker search works against.
    expect(profile.defaultAddress?.label, 'Office');
    expect(home.location?.label, 'Office');
    expect(find.text('DEFAULT'), findsOneWidget);
    // Let the confirmation toast expire so it does not outlive the test.
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('marking notifications read empties the new group', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ProfileViewModel profile = ProfileViewModel();
    await tester.pumpWidget(
      _host(const NotificationsScreen(), profile: profile),
    );
    await _settle(tester);

    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(profile.unreadCount, 3);

    await tester.tap(find.text('Mark all as read'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(profile.unreadCount, 0);
    expect(find.text('NEW'), findsNothing);
    // Nothing is lost — the read items simply move down to Earlier.
    expect(find.text('Booking Confirmed'), findsOneWidget);
    // Let the toast expire so it does not outlive the test.
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('adding funds moves the balance and writes a transaction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final WalletViewModel wallet = WalletViewModel();
    await tester.pumpWidget(_host(const WalletScreen(), wallet: wallet));
    await _settle(tester);

    expect(find.text('\$1,245.50'), findsOneWidget);
    expect(find.text('Visa •••• 4242'), findsOneWidget);

    await tester.tap(find.text('Add Funds'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('\$100.00'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Add to wallet'));
    await tester.pumpAndSettle();

    expect(wallet.balance, closeTo(1345.50, 0.001));
    expect(wallet.transactions.first.title, 'Wallet Top-up');
    expect(find.text('\$1,345.50'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card form gates saving until the details are valid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final WalletViewModel wallet = WalletViewModel();
    await tester.pumpWidget(
      _host(const AddPaymentMethodScreen(), wallet: wallet),
    );
    await _settle(tester);

    expect(wallet.canSaveCard, isFalse);

    await tester.enterText(find.byType(TextFormField).at(0), 'Sarah Al-Mansouri');
    await tester.enterText(find.byType(TextFormField).at(1), '4242424242424242');
    await tester.enterText(find.byType(TextFormField).at(2), '1230');
    await tester.enterText(find.byType(TextFormField).at(3), '123');
    await tester.pump(const Duration(milliseconds: 300));

    // The number is grouped as it is typed, and the network is detected.
    expect(find.text('4242 4242 4242 4242'), findsOneWidget);
    expect(find.text('12/30'), findsOneWidget);
    expect(wallet.canSaveCard, isTrue);

    await tester.tap(find.text('Save Payment Method'));
    await tester.pumpAndSettle();

    // Only the last four digits are kept.
    expect(wallet.cards.last.last4, '4242');
    expect(wallet.cards.last.expiry, '12/30');
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the messages tab lists threads with their unread counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ChatViewModel chat = ChatViewModel();
    await tester.pumpWidget(_host(const MessagesScreen(), chat: chat));
    await _settle(tester);

    expect(find.text('Marcus Jensen'), findsOneWidget);
    expect(find.text("I'll be there at 10 AM tomorrow!"), findsOneWidget);
    expect(chat.totalUnread, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sent message lands in the thread and updates the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ChatViewModel chat = ChatViewModel();
    await chat.load();
    chat.openConversation(chat.conversations.first);

    await tester.pumpWidget(_host(const ChatScreen(), chat: chat));
    await _settle(tester);

    expect(find.text('Marcus Jensen'), findsOneWidget);
    expect(find.text('Online · Electrician'), findsOneWidget);
    // Opening a thread is reading it.
    expect(chat.totalUnread, 1);

    await tester.enterText(find.byType(TextField).last, 'See you at 10!');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('See you at 10!'), findsOneWidget);
    // The list row follows the thread, so the preview is never stale.
    expect(chat.conversations.first.lastMessage, 'See you at 10!');
    expect(tester.takeException(), isNull);
  });
}
