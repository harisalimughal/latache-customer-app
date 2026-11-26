import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/view/hired_tasker_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';
import 'package:latache/Wallet/view/transaction_details_screen.dart';
import 'package:latache/Wallet/view/wallet_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Wallet/widgets/wallet_widgets.dart';
import 'package:latache/core/session.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

WalletTransaction _entry(int index) => WalletTransaction.fromJson(
  Map<String, dynamic>.from((walletTransactionsBody['items'] as List)[index]),
);

/// Omar, hired twice before and booked again; Sarah, once.
FakeDio _history() {
  final FakeDio dio = homeDio();
  dio.stub(
    'api/bookings',
    bookingsRoute(
      booked: bookingsBody('booked', [
        bookingItem(
          id: '300',
          status: 'pending',
          service: 'Carpentry',
          taskerName: 'Omar Haddad',
          taskerId: '43',
          date: '2026-12-01',
        ),
      ]),
      ongoing: bookingsBody('ongoing', const []),
      history: bookingsBody('history', [
        bookingItem(
          id: '301',
          status: 'completed',
          service: 'Plumbing',
          taskerName: 'Omar Haddad',
          taskerId: '43',
          date: '2026-08-01',
        ),
        bookingItem(
          id: '302',
          status: 'completed',
          service: 'Painting',
          taskerName: 'Omar Haddad',
          taskerId: '43',
          date: '2026-07-01',
        ),
        bookingItem(
          id: '303',
          status: 'completed',
          service: 'Cleaning',
          taskerName: 'Sarah Thompson',
          taskerId: '44',
          date: '2026-06-01',
        ),
      ]),
    ),
  );
  return dio;
}

Widget _host(
  Widget child, {
  required FakeDio dio,
  TaskerViewModel? tasker,
  WalletViewModel? wallet,
  ChatViewModel? chat,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(create: (_) => homeModel(dio)),
    ChangeNotifierProvider<TaskerViewModel>(
      create: (_) => tasker ?? taskerModel(dio),
    ),
    ChangeNotifierProvider<WalletViewModel>(
      create: (_) => wallet ?? walletModel(dio),
    ),
    ChangeNotifierProvider(create: (_) => profileModel(dio)),
    ChangeNotifierProvider<ChatViewModel>(
      create: (_) => chat ?? chatModel(dio),
    ),
    // Built up front, not lazily: `signedIn()` resolves on a microtask, and a
    // session first created by the sign-in gate itself would still read as a
    // guest at that moment.
    ChangeNotifierProvider<SessionViewModel>.value(value: memberSession(dio)),
  ],
  child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('WalletTransaction', () {
    test('is priced in its own currency', () {
      final WalletTransaction aed = WalletTransaction.fromJson({
        'id': 't1',
        'amount': {'amount': 50, 'currency': 'AED'},
        'balanceDelta': 50,
      });
      // It used to print every currency with a dollar sign.
      expect(aed.formattedAmount, isNot(contains('\$')));
      expect(aed.formattedAmount, startsWith('+'));
      expect(_entry(1).formattedAmount, '-\$108.90');
    });

    test('names its kind in words, even one it has not met', () {
      expect(_entry(0).kindLabel, 'Wallet top-up');
      expect(_entry(1).kindLabel, 'Booking payment');
      WalletTransaction kind(String k, [double delta = 1]) =>
          WalletTransaction.fromJson({'kind': k, 'balanceDelta': delta});
      expect(kind('refund').kindLabel, 'Refund');
      expect(kind('promo_credit').kindLabel, 'Promo credit');
      expect(kind('', -5).kindLabel, 'Money out');
    });

    test('only a booking payment points at a booking', () {
      // The top-up fixture carries a booking id too; it is not about one.
      expect(_entry(0).isForBooking, isFalse);
      expect(_entry(1).isForBooking, isTrue);
    });
  });

  group('BookingApiService.booking', () {
    test('reads the whole booking, enveloped or bare', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/234': {'data': bookingItem(id: '234')},
        },
      );
      final Booking booking = await BookingApiService(dio).booking('234');
      expect(booking.id, '234');
      expect(booking.counterparty.name, 'Marcus Jensen');
    });

    test('an answer with no booking in it is an error', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/bookings/9': const <String, dynamic>{}},
      );
      await expectLater(
        BookingApiService(dio).booking('9'),
        throwsA(isA<ApiError>()),
      );
    });
  });

  test('bookingsWith gathers every job with one tasker, newest first',
      () async {
    final TaskerViewModel tasker = taskerModel(_history());
    await tasker.load();

    expect([for (final b in tasker.bookingsWith('43')) b.id], [
      '300',
      '301',
      '302',
    ]);
    expect(tasker.bookingsWith('44').single.id, '303');
    expect(tasker.bookingsWith(''), isEmpty);
  });

  group('Transaction Details', () {
    testWidgets('a top-up shows its record, and no booking', (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(
        _host(
          TransactionDetailsScreen(
            transaction: _entry(0),
            bookingApi: BookingApiService(dio),
          ),
          dio: dio,
        ),
      );
      await _settle(tester);

      expect(find.text('Transaction Details'), findsOneWidget);
      expect(find.text('+\$100.00'), findsOneWidget);
      expect(find.text('Wallet top-up'), findsWidgets);
      expect(find.text('Completed'), findsWidgets);
      expect(find.text('Into your wallet'), findsOneWidget);
      expect(find.text('wallet_001'), findsOneWidget);
      expect(find.text('pi_123'), findsOneWidget);
      expect(find.text('Paid for'), findsNothing);
      expect(dio.gets.map((g) => g.url), isNot(contains('api/bookings/sample_001')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a booking payment shows what it paid for', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub('api/bookings/234', bookingItem(id: '234'));
      await tester.pumpWidget(
        _host(
          TransactionDetailsScreen(
            transaction: _entry(1),
            bookingApi: BookingApiService(dio),
          ),
          dio: dio,
        ),
      );
      await _settle(tester);

      expect(find.text('-\$108.90'), findsOneWidget);
      expect(find.text('Out of your wallet'), findsOneWidget);
      expect(find.text('Paid for'), findsOneWidget);
      expect(find.text('With Marcus Jensen'), findsOneWidget);
      expect(find.text('Electrician'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a booking that will not load can be retried', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub('api/bookings/234', FakeDio.notFound('api/bookings/234', status: 500));
      await tester.pumpWidget(
        _host(
          TransactionDetailsScreen(
            transaction: _entry(1),
            bookingApi: BookingApiService(dio),
          ),
          dio: dio,
        ),
      );
      await _settle(tester);
      expect(find.text('Could not load the booking this paid for.'), findsOneWidget);

      dio.stub('api/bookings/234', bookingItem(id: '234'));
      await tester.tap(find.text('Retry'));
      await _settle(tester);

      expect(find.text('With Marcus Jensen'), findsOneWidget);
    });

    testWidgets('an id copies with one tap', (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final FakeDio dio = homeDio();
      await tester.pumpWidget(
        _host(
          TransactionDetailsScreen(
            transaction: _entry(0),
            bookingApi: BookingApiService(dio),
          ),
          dio: dio,
        ),
      );
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.copy_rounded).first);
      await tester.pump();

      expect(copied, 'wallet_001');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a row on the Wallet tab opens it', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(_host(const WalletScreen(), dio: dio));
      await _settle(tester);

      // Tapping a recent transaction used to do nothing.
      await tester.tap(find.text('Wallet top-up').first);
      await _settle(tester);

      expect(find.byType(TransactionDetailsScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('Wallet balance panel', () {
    testWidgets('offers Add Funds, which opens the amount sheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(const WalletScreen(), dio: homeDio()));
      await _settle(tester);

      expect(find.text('Available Balance'), findsOneWidget);
      expect(find.text('Add Funds'), findsOneWidget);
      // Withdrawing is a shortcut of its own, not a second balance button.
      expect(find.text('Withdraw'), findsOneWidget);

      await tester.tap(find.text('Add Funds'));
      await tester.pumpAndSettle();
      expect(find.byType(AmountSheet), findsOneWidget);
      expect(find.text('Add funds'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('fits a narrow phone at a large text size', (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(_host(const WalletScreen(), dio: homeDio()));
      await _settle(tester);

      expect(find.text('Add Funds'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('Hired Tasker', () {
    testWidgets('shows the history with them and the ways to hire again', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _history();
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();
      final PreviousTasker omar = tasker.previousTaskers.firstWhere(
        (t) => t.id == '43',
      );

      await tester.pumpWidget(
        _host(HiredTaskerScreen(previous: omar), dio: dio, tasker: tasker),
      );
      await _settle(tester);

      expect(find.text('Omar Haddad'), findsWidgets);
      expect(find.textContaining('Hired 2 times'), findsOneWidget);
      expect(find.text('Book Omar Again'), findsOneWidget);
      // All three jobs with Omar, and none of Sarah's.
      expect(find.text('Carpentry'), findsWidgets);
      expect(find.text('Plumbing'), findsOneWidget);
      expect(find.text('Painting'), findsOneWidget);
      expect(find.text('Cleaning'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Book Again opens the schedule for them', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _history();
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();
      await tester.pumpWidget(
        _host(
          HiredTaskerScreen(previous: tasker.previousTaskers.first),
          dio: dio,
          tasker: tasker,
        ),
      );
      await _settle(tester);

      await tester.tap(find.textContaining('Again'));
      await _settle(tester);

      final BookingScheduleScreen schedule = tester.widget(
        find.byType(BookingScheduleScreen),
      );
      expect(schedule.tasker.id, '43');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Message opens the conversation with them', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _history();
      final TaskerViewModel tasker = taskerModel(dio);
      final ChatViewModel chat = chatModel(dio);
      await tasker.load();
      await tester.pumpWidget(
        _host(
          HiredTaskerScreen(previous: tasker.previousTaskers.first),
          dio: dio,
          tasker: tasker,
          chat: chat,
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('Message'));
      await _settle(tester);

      expect(find.byType(ChatScreen), findsOneWidget);
      // One conversation per tasker, across every job with them — opened by
      // their id.
      expect(
        dio.gets.map((g) => g.url),
        contains('api/conversations/with/43/messages'),
      );
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('View Profile opens their profile', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _history();
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();
      await tester.pumpWidget(
        _host(
          HiredTaskerScreen(previous: tasker.previousTaskers.first),
          dio: dio,
          tasker: tasker,
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('View Profile'));
      await _settle(tester);

      expect(find.byType(TaskerProfileScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a Previously Hired row on the Tasks tab opens it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _history();
      final TaskerViewModel tasker = taskerModel(dio);
      await tester.pumpWidget(
        _host(const TaskerScreen(), dio: dio, tasker: tasker),
      );
      await _settle(tester);

      await tester.scrollUntilVisible(
        find.text('Previously Hired'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Sarah Thompson').last);
      await _settle(tester);

      // It used to open a placeholder page.
      final HiredTaskerScreen screen = tester.widget(
        find.byType(HiredTaskerScreen),
      );
      expect(screen.previous.id, '44');
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
