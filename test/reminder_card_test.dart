import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

/// A reminder [days] from today, at 09:00.
TaskReminder _reminder(
  BookingStatus status, {
  int days = 1,
  String service = 'Cleaning',
}) {
  final DateTime now = DateTime.now();
  return TaskReminder(
    taskId: '1',
    taskerName: 'Ayesha',
    service: service,
    scheduledAt: DateTime(now.year, now.month, now.day + days, 9),
    status: status,
  );
}

String _dateIn(int days) {
  final DateTime now = DateTime.now();
  return DateFormat('yyyy-MM-dd')
      .format(DateTime(now.year, now.month, now.day + days));
}

/// An account whose only upcoming bookings are [items]: the next-booking
/// endpoint and the Booked bucket agree, as the real API does, and nothing is
/// under way.
FakeDio _upcoming(List<Map<String, dynamic>> items) {
  final FakeDio dio = homeDio();
  dio.stub('api/bookings/next', items.first);
  dio.stub(
    'api/bookings',
    bookingsRoute(
      booked: bookingsBody('booked', items),
      ongoing: bookingsBody('ongoing', const []),
    ),
  );
  return dio;
}

/// Inside the carousel, which lays each card out once more, invisibly, to
/// size itself.
Finder _onCards(Finder finder) =>
    find.descendant(of: find.byType(PageView), matching: finder);

Widget _host(Widget child, {required TaskerViewModel tasker}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => homeModel(homeDio())),
    ChangeNotifierProvider<TaskerViewModel>.value(value: tasker),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
    ChangeNotifierProvider<SessionViewModel>(
      create: (_) => memberSession(homeDio()),
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supportedLocales,
    home: child,
  ),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// The reminder card's words are chosen by language now; the tests read them in
/// English, which is what they were written against.
final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('what the reminder says', () {
    test('a request not yet accepted is waiting, not arriving', () {
      final TaskReminder pending = _reminder(BookingStatus.pending);

      expect(pending.stage, ReminderStage.awaitingAcceptance);
      expect(pending.badge(_en), 'Awaiting Confirmation');
      expect(pending.headline(_en), 'Waiting for Ayesha to accept');
      expect(
        pending.body(_en),
        'Your cleaning request for tomorrow at 09:00 AM has been sent. '
        "We'll let you know as soon as Ayesha accepts.",
      );
      // Nobody has agreed to come, so there is no one to follow.
      expect(pending.canTrack, isFalse);
    });

    test('"arriving soon" only on the day itself', () {
      expect(
        _reminder(BookingStatus.confirmed, days: 0).headline(_en),
        'Ayesha is arriving soon!',
      );
      expect(
        _reminder(BookingStatus.confirmed, days: 1).headline(_en),
        'Ayesha is coming tomorrow',
      );
      expect(
        _reminder(BookingStatus.confirmed, days: 6).headline(_en),
        'Ayesha is confirmed',
      );
    });

    test('an accepted booking can be tracked', () {
      final TaskReminder confirmed = _reminder(BookingStatus.confirmed);
      expect(confirmed.badge(_en), 'Next Task Reminder');
      expect(confirmed.canTrack, isTrue);
      expect(
        confirmed.body(_en),
        'Your cleaning task is scheduled for tomorrow at 09:00 AM.',
      );
    });

    test('a job underway says so', () {
      final TaskReminder underway = _reminder(
        BookingStatus.inProgress,
        days: 0,
      );
      expect(underway.headline(_en), 'Ayesha is on the job');
      expect(underway.canTrack, isTrue);
    });

    test('no service name reads cleanly', () {
      expect(
        _reminder(BookingStatus.pending, service: '').body(_en),
        startsWith('Your request for tomorrow'),
      );
    });

    test('the status comes from the booking', () {
      final Booking booking = Booking.fromJson(bookingItem(status: 'pending'));
      expect(
        TaskReminder.fromBooking(booking).stage,
        ReminderStage.awaitingAcceptance,
      );
    });
  });

  group('the reminder card on the Tasks tab', () {
    testWidgets('two requests are two cards, swiped between', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _upcoming([
        bookingItem(
          id: '301',
          status: 'pending',
          service: 'Cleaning',
          taskerName: 'Ayesha Khan',
          date: _dateIn(1),
          startTime: '09:00',
        ),
        bookingItem(
          id: '302',
          status: 'pending',
          service: 'Electrician',
          taskerName: 'Haris Ali',
          taskerId: '43',
          date: _dateIn(1),
          startTime: '11:00',
        ),
      ]);
      await tester.pumpWidget(
        _host(const TaskerScreen(), tasker: taskerModel(dio)),
      );
      await _settle(tester);

      // Both requests have a card — the screenshot showed only Ayesha's.
      expect(find.byType(PageView), findsOneWidget);
      expect(
        _onCards(find.text('Waiting for Ayesha to accept')),
        findsOneWidget,
      );
      // The second card peeks in from the edge, which is the cue to swipe.
      expect(
        _onCards(find.text('Waiting for Haris to accept')),
        findsOneWidget,
      );

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      // Swiped: Haris's card is the one in view — Ayesha's has moved off to
      // the left, peeking — and it carries its own chat.
      final Rect view = tester.getRect(find.byType(PageView));
      final Rect haris = tester.getRect(
        _onCards(find.text('Waiting for Haris to accept')),
      );
      final Rect ayesha = tester.getRect(
        _onCards(find.text('Waiting for Ayesha to accept')),
      );
      expect(haris.left, greaterThanOrEqualTo(view.left));
      expect(haris.right, lessThanOrEqualTo(view.right));
      expect(ayesha.left, lessThan(view.left));
      expect(_onCards(find.text('Message Haris')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a job under way leads, then what is coming by date', (
      tester,
    ) async {
      final FakeDio dio = homeDio();
      dio.stub('api/bookings/next', bookingItem(id: '402', date: _dateIn(3)));
      dio.stub(
        'api/bookings',
        bookingsRoute(
          booked: bookingsBody('booked', [
            bookingItem(id: '402', date: _dateIn(3)),
            bookingItem(id: '401', status: 'pending', date: _dateIn(1)),
          ]),
          ongoing: bookingsBody('ongoing', [
            bookingItem(id: '400', status: 'in_progress', date: _dateIn(0)),
          ]),
        ),
      );
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();

      expect(
        [for (final b in tasker.upcomingBookings) b.id],
        ['400', '401', '402'],
      );
    });

    test('the carousel stops at five; Booked Tasks has the rest', () async {
      final FakeDio dio = _upcoming([
        for (int i = 0; i < 8; i++)
          bookingItem(id: '50$i', status: 'pending', date: _dateIn(i + 1)),
      ]);
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();

      expect(
        tasker.upcomingBookings,
        hasLength(TaskerViewModel.maxUpcomingCards),
      );
      expect(tasker.upcomingBookings.first.id, '500');
    });

    testWidgets('a pending request shows chat and tracking locked', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _upcoming([
        bookingItem(status: 'pending', date: _dateIn(1), startTime: '09:00'),
      ]);
      await tester.pumpWidget(
        _host(const TaskerScreen(), tasker: taskerModel(dio)),
      );
      await _settle(tester);

      expect(find.text('Awaiting Confirmation'), findsOneWidget);
      expect(find.text('Waiting for Marcus to accept'), findsOneWidget);
      expect(find.textContaining('arriving soon'), findsNothing);
      expect(find.text('Marcus accepts'), findsOneWidget);
      expect(find.text('Message Marcus'), findsOneWidget);
      expect(
        find.text('Messages and tracking open once Marcus accepts.'),
        findsOneWidget,
      );
      // A reminder about a booking nobody has agreed to would be nagging.
      expect(find.text('Send Reminder'), findsNothing);

      // Locked: tapping Track or Message opens nothing.
      await tester.tap(find.text('Track Marcus'));
      await _settle(tester);
      expect(find.byType(TaskDetailsScreen), findsNothing);
      await tester.tap(find.text('Message Marcus'));
      await _settle(tester);
      expect(find.byType(ChatScreen), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('tapping the card opens the task, even before it is accepted', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _upcoming([
        bookingItem(status: 'pending', date: _dateIn(1), startTime: '09:00'),
      ]);
      await tester.pumpWidget(
        _host(const TaskerScreen(), tasker: taskerModel(dio)),
      );
      await _settle(tester);

      await tester.tap(find.text('Waiting for Marcus to accept'));
      await _settle(tester);
      expect(find.byType(TaskDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('an accepted booking can be tracked and reminded', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = _upcoming([
        bookingItem(status: 'confirmed', date: _dateIn(1), startTime: '09:00'),
      ]);
      await tester.pumpWidget(
        _host(const TaskerScreen(), tasker: taskerModel(dio)),
      );
      await _settle(tester);

      expect(find.text('Next Task Reminder'), findsOneWidget);
      expect(find.text('Marcus is coming tomorrow'), findsOneWidget);
      expect(find.text('Send Reminder'), findsOneWidget);
      expect(find.text('Tracking opens once Marcus accepts.'), findsNothing);

      // "Track" opens the task itself: its live status, map and actions.
      dio.stub('api/bookings/234', bookingItem(status: 'confirmed'));
      await tester.tap(find.text('Track Marcus'));
      await _settle(tester);
      expect(find.byType(TaskDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });
  });

  test('a refresh picks up a booking made since the tab loaded', () async {
    final FakeDio dio = homeDio();
    dio.stub('api/bookings/next', const <String, dynamic>{});
    final TaskerViewModel tasker = taskerModel(dio);
    await tasker.load();
    expect(tasker.reminder, isNull);

    // The request is sent; the confirmation screen then refreshes the tab.
    dio.stub('api/bookings/next', bookingItem(status: 'pending'));
    await tasker.refresh();

    expect(tasker.reminder?.stage, ReminderStage.awaitingAcceptance);
  });
}
