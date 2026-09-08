import 'dart:convert';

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

import 'package:latache/Wallet/widgets/wallet_widgets.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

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
      create: (_) => profile ?? profileModel(homeDio()),
    ),
    ChangeNotifierProvider<WalletViewModel>(
      create: (_) => wallet ?? walletModel(homeDio()),
    ),
    ChangeNotifierProvider<ChatViewModel>(
      create: (_) => chat ?? chatModel(homeDio()),
    ),
  ],
  child: MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: child,
    ),
  ),
);

/// The account the login endpoint returns, as the app caches it at sign-in.
/// The Profile tab reads its whole identity block off this.
const Map<String, dynamic> _cachedUser = {
  'id': 20,
  'firstName': 'atif',
  'lastName': 'mehmood',
  'email': 'atifmehmood255@gmail.com',
  'phoneCountryCode': '+92',
  'phoneNumber': '3125970968',
  'zipCode': '44000',
  'profilePicture': '',
  'role': 'customer',
  'roles': ['customer'],
  'accountStatus': 'active',
  'isVerified': true,
  'rating': '4.8',
  'reviewsCount': 9,
  'completedTasks': 12,
  'isElite': false,
  'createdAt': '2026-09-02T04:14:45.880Z',
};

/// Puts a signed-in session in storage, the way a successful login would.
void _signIn([Map<String, dynamic> user = _cachedUser]) {
  SharedPreferences.setMockInitialValues({
    'login_response_data': json.encode(user),
  });
}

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

        // Signed in, so the identity block and the account details card are
        // populated — an empty profile would lay out trivially and prove less.
        _signIn();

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

  testWidgets('the profile tab shows the signed-in account and its counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _signIn();
    await tester.pumpWidget(_host(const ProfileScreen()));
    await _settle(tester);

    // Every one of these comes off `GET /api/auth/me`, which replaces the
    // account cached at sign-in as soon as it answers.
    expect(find.text('Sarah Al-Mansouri'), findsOneWidget);
    expect(find.text('sarah@example.com'), findsWidgets);
    expect(find.text('+971501234567'), findsWidgets);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('Member since January 2025'), findsOneWidget);

    // The details card picks up the rest of the account.
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('00000'), findsOneWidget);

    expect(find.text('Personal Information'), findsOneWidget);
    // The saved-address count comes from the same view model as the list.
    expect(find.text('2 saved locations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a guest sees an empty profile rather than a stranger\'s', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Nothing cached, and `GET /api/auth/me` refuses an unauthenticated
    // caller — so there is no account to show from either source.
    final FakeDio dio = homeDio();
    dio.stub(
      'api/auth/me',
      FakeDio.notFound('/api/auth/me', status: 401),
    );
    await tester.pumpWidget(
      _host(const ProfileScreen(), profile: profileModel(dio)),
    );
    await _settle(tester);

    expect(find.text('Sarah Al-Mansouri'), findsNothing);
    expect(find.text('atif mehmood'), findsNothing);
    expect(find.text('Verified'), findsNothing);
    expect(find.text('Personal Information'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('logging out asks first, and the dialog can be dismissed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    _signIn();
    final ProfileViewModel profile = profileModel(homeDio());
    await tester.pumpWidget(_host(const ProfileScreen(), profile: profile));
    await _settle(tester);

    // The list builds all its rows, so the finder matches while the row is
    // still below the fold — scroll it into reach before tapping.
    await tester.ensureVisible(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(find.text('Log out?'), findsOneWidget);
    expect(
      find.text('You will need to sign in again to book a tasker.'),
      findsOneWidget,
    );

    // Backing out leaves the session alone.
    await tester.tap(find.text('Stay Signed In'));
    await tester.pumpAndSettle();

    expect(find.text('Log out?'), findsNothing);
    expect(profile.profile.email, 'sarah@example.com');
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a default address moves the app-wide location', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    final ProfileViewModel profile = profileModel(homeDio());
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

    final ProfileViewModel profile = profileModel(homeDio());
    await tester.pumpWidget(
      _host(const NotificationsScreen(), profile: profile),
    );
    await _settle(tester);

    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    // The backend's own unread total, not a count of the rows on screen.
    expect(profile.unreadCount, 2);

    await tester.tap(find.text('Mark all as read'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(profile.unreadCount, 0);
    expect(find.text('NEW'), findsNothing);
    // Nothing is lost — the read items simply move down to Earlier.
    expect(find.text('Booking confirmed'), findsOneWidget);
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

    final FakeDio dio = homeDio();
    final WalletViewModel wallet = walletModel(dio);
    await tester.pumpWidget(_host(const WalletScreen(), wallet: wallet));
    await _settle(tester);

    // Balance, cards and ledger all come from the wallet endpoints.
    expect(find.text('\$1,245.50'), findsOneWidget);
    expect(find.text('Visa •••• 4242'), findsOneWidget);
    expect(wallet.transactions.first.title, 'Wallet top-up');
    expect(wallet.transactions.first.isCredit, isTrue);
    expect(wallet.transactions[1].isCredit, isFalse);

    await tester.tap(find.text('Add Funds'));
    await tester.pumpAndSettle();

    // "$100.00" also appears on the sheet's own amount display, so the tap is
    // scoped to the preset chip inside the sheet.
    await tester.tap(
      find.descendant(
        of: find.byType(AmountSheet),
        matching: find.text('\$100.00'),
      ).last,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Add to wallet'));
    await tester.pumpAndSettle();

    // The top-up went out with the amount and an idempotency key, so a retry
    // cannot charge the customer twice.
    expect(dio.posts, contains('api/payments/wallet/topups'));
    expect(
      dio.postBodies['api/payments/wallet/topups'],
      {'amount': 100.0},
    );
    expect(
      dio.postHeaders['api/payments/wallet/topups']!['Idempotency-Key'],
      isNotEmpty,
    );

    // The balance is the server's, not one the client moved: a top-up is a
    // Stripe intent, and the money only lands once it settles.
    expect(wallet.balance, closeTo(1245.50, 0.001));
    expect(find.text('\$1,245.50'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card form gates saving until the details are valid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeStripe stripe = FakeStripe();
    final WalletViewModel wallet = walletModel(homeDio(), stripe: stripe);
    await tester.pumpWidget(
      _host(const AddPaymentMethodScreen(), wallet: wallet),
    );
    await _settle(tester);

    expect(wallet.canSaveCard, isFalse);

    // The only field on this form the app owns. The number, expiry and CVC
    // are Stripe's own field, which reports completeness and nothing else.
    await tester.enterText(find.byType(TextFormField).at(0), 'Sarah Al-Mansouri');
    await tester.pump(const Duration(milliseconds: 300));
    expect(wallet.canSaveCard, isFalse);

    wallet.onCardChanged(true);
    await tester.pump(const Duration(milliseconds: 300));
    expect(wallet.canSaveCard, isTrue);

    await tester.tap(find.text('Save Payment Method'));
    await tester.pumpAndSettle();

    // Saving starts a Stripe setup intent rather than minting a card locally:
    // the number has to reach Stripe directly, which is what the security note
    // on this form promises.
    expect(wallet.setupIntent, isNotNull);
    expect(stripe.confirmed, ['seti_123_secret_example']);
    // And the card list is still whatever the server says it is.
    expect(wallet.cards.map((c) => c.id), ['pm_visa_4242']);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the messages tab lists threads with their unread counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ChatViewModel chat = chatModel(homeDio());
    await tester.pumpWidget(_host(const MessagesScreen(), chat: chat));
    await _settle(tester);

    expect(find.text('Marcus Jensen'), findsOneWidget);
    expect(find.text('I will be there at 10 AM tomorrow.'), findsOneWidget);
    // The backend's own total, which counts threads this page has not loaded.
    expect(chat.totalUnread, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sent message lands in the thread and updates the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ChatViewModel chat = chatModel(homeDio());
    await chat.load();
    chat.openConversation(chat.conversations.first);

    await tester.pumpWidget(_host(const ChatScreen(), chat: chat));
    await _settle(tester);

    expect(find.text('Marcus Jensen'), findsOneWidget);
    // No endpoint reports presence, so the header states the trade instead of
    // claiming the tasker is online.
    expect(find.text('Ceiling Fan Installation'), findsOneWidget);
    expect(find.text('Online · Electrician'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'See you at 10!');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('See you at 10!'), findsOneWidget);
    // The list row follows the thread, so the preview is never stale.
    expect(chat.conversations.first.lastMessageText, 'See you at 10!');
    expect(tester.takeException(), isNull);
  });
}
