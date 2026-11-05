import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

Widget _host(Widget child, {TaskerViewModel? tasker, ChatViewModel? chat}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => homeModel(homeDio())),
        ChangeNotifierProvider<TaskerViewModel>(
          create: (_) => tasker ?? taskerModel(homeDio()),
        ),
        ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
        ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
        ChangeNotifierProvider<ChatViewModel>(
          create: (_) => chat ?? chatModel(homeDio()),
        ),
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

/// Inside the reminder carousel. It lays every card out once more, invisibly,
/// to size itself — so a finder on the whole tree sees each card twice.
Finder _onCards(Finder finder) =>
    find.descendant(of: find.byType(PageView), matching: finder);

/// The reminder card's words are chosen by language now; the tests read them in
/// English, which is what they were written against.
final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Booking', () {
    test('parses the documented payload end to end', () {
      final Booking booking = Booking.fromJson(nextBookingBody);

      expect(booking.id, '234');
      expect(booking.status, BookingStatus.confirmed);
      expect(booking.status.label, 'Booked');
      expect(booking.isUpcoming, isTrue);
      expect(booking.viewerRole, 'customer');

      expect(booking.serviceName, 'Electrician');
      expect(booking.serviceOption.name, 'Standard Installation');
      expect(booking.serviceOptionName, 'Standard Installation');

      expect(booking.counterparty.name, 'Marcus Jensen');
      expect(booking.counterparty.firstName, 'Marcus');
      expect(booking.counterparty.hasPhone, isTrue);
      expect(booking.counterparty.isElite, isTrue);

      expect(booking.hourlyRate, 45);
      expect(booking.currency.symbol, '\$');
      expect(booking.rateLabel, '\$45');

      expect(booking.location.displayAddress, '123 Main St, Business Bay, Dubai');
      expect(booking.details.fullAddress, '123 Main St, Apt 4B');
      expect(booking.details.attachments.single.sizeLabel, '240 KB');
      expect(booking.details.attachments.single.isImage, isFalse);

      expect(booking.workVerification.required, isTrue);
      expect(booking.workVerification.completedSteps, 4);
      expect(
        booking.workVerification.stateEndpoint,
        '/api/bookings/234/work-verification',
      );

      expect(booking.timing.authorizedDurationMinutes, 120);
      expect(booking.timing.durationLabel, '2 hours');
      expect(booking.timing.timerRunning, isFalse);

      expect(booking.counts.messages, 2);
    });

    test('combines the date and start time into one moment', () {
      final Booking booking = Booking.fromJson(nextBookingBody);

      expect(booking.scheduledAt, DateTime(2026, 9, 12, 10, 0));
      expect(booking.endsAt, DateTime(2026, 9, 12, 12, 0));
      expect(booking.formattedDate, '12/09/2026');
      expect(booking.formattedTime, '10:00 AM');
      expect(booking.dayOfMonth, '12');
      expect(booking.monthAndYear, 'Sep 2026');
      expect(booking.timeRangeLabel, '10:00 AM – 12:00 PM');
    });

    test('coerces a total the backend sent as a string', () {
      final Booking booking = Booking.fromJson(nextBookingBody);

      // The documented sample sends "sample-value" here, so the field cannot
      // be cast — and an unreadable total falls back to the lines.
      expect(booking.payment.totalChargedAmount, 0);
      expect(booking.payment.hasTotal, isFalse);
      expect(booking.payment.displayTotal, 10);
      expect(booking.payment.currency.code, 'USD');
    });

    test('reads every documented status, and flags an unknown one', () {
      expect(BookingStatusX.from('confirmed'), BookingStatus.confirmed);
      expect(BookingStatusX.from('in_progress'), BookingStatus.inProgress);
      expect(BookingStatusX.from('completed'), BookingStatus.completed);
      expect(BookingStatusX.from('cancelled'), BookingStatus.cancelled);
      // Unrecognised states are visible rather than silently folded in.
      expect(BookingStatusX.from('rescheduling'), BookingStatus.unknown);

      expect(BookingStatus.inProgress.label, 'In Progress');
      expect(BookingStatus.inProgress.isActive, isTrue);
      expect(BookingStatus.inProgress.isUpcoming, isFalse);
      expect(BookingStatus.completed.isUpcoming, isFalse);
    });

    test('survives a payload with nothing in it', () {
      final Booking booking = Booking.fromJson(const {'id': '1'});

      expect(booking.id, '1');
      expect(booking.status, BookingStatus.unknown);
      expect(booking.counterparty.initials, '?');
      expect(booking.location.displayAddress, isEmpty);
      expect(booking.details.attachments, isEmpty);
      expect(booking.timing.durationLabel, isEmpty);
      // No date means the row still sorts, on `createdAt` or now.
      expect(booking.scheduledAt, isNotNull);
    });
  });

  group('BookingsService', () {
    test('asks for the bucket it was given', () async {
      final FakeDio dio = homeDio();
      final BookingPage page = await BookingsService(
        dio,
      ).bookings(BookingBucket.history);

      final call = dio.gets.single;
      expect(call.url, BOOKINGS);
      expect(call.query, {'bucket': 'history', 'page': 1, 'limit': 20});
      expect(page.bucket, BookingBucket.history);
      expect(page.bookings, hasLength(2));
      expect(page.totalItems, 2);
      expect(page.hasMore, isFalse);
    });

    test('trusts the bucket the backend echoes back', () async {
      final FakeDio dio = FakeDio(
        routes: {
          // Asked for booked, answered as ongoing — the echo wins, so a late
          // response cannot be rendered under the wrong tab.
          'api/bookings': ongoingBookingsBody,
        },
      );
      final BookingPage page = await BookingsService(
        dio,
      ).bookings(BookingBucket.booked);
      expect(page.bucket, BookingBucket.ongoing);
    });

    test('pages', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings': bookingsBody(
            'booked',
            [bookingItem()],
            page: 2,
            totalItems: 40,
            totalPages: 3,
          ),
        },
      );
      final BookingPage page = await BookingsService(
        dio,
      ).bookings(BookingBucket.booked, page: 2);

      expect(dio.gets.single.query!['page'], 2);
      expect(page.page, 2);
      expect(page.hasMore, isTrue);
    });

    test('parses the next booking', () async {
      final FakeDio dio = homeDio();
      final Booking? booking = await BookingsService(dio).nextBooking();

      expect(dio.gets.single.url, NEXT_BOOKING);
      expect(booking, isNotNull);
      expect(booking!.id, '234');
    });

    test('a customer with nothing booked is null, not an error', () async {
      // A 404, an empty object and a body with no id all mean the same thing.
      for (final Object response in <Object>[
        FakeDio.notFound('/api/bookings/next'),
        const <String, dynamic>{},
        const <String, dynamic>{'data': null},
      ]) {
        final FakeDio dio = FakeDio(routes: {'api/bookings/next': response});
        expect(await BookingsService(dio).nextBooking(), isNull);
      }
    });

    test('a real failure on the next booking still throws', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/next': FakeDio.notFound(
            '/api/bookings/next',
            status: 500,
          ),
        },
      );
      await expectLater(
        BookingsService(dio).nextBooking(),
        throwsA(isA<ApiError>().having((e) => e.statusCode, 'status', 500)),
      );
    });
  });

  group('TaskerViewModel', () {
    test('fetches all three buckets and the next booking on load', () async {
      final FakeDio dio = homeDio();
      final TaskerViewModel model = taskerModel(dio);
      await model.load();

      final List<String?> buckets = dio.gets
          .where((g) => g.url == BOOKINGS)
          .map((g) => g.query!['bucket'] as String?)
          .toList();
      expect(buckets, containsAll(<String>['booked', 'ongoing', 'history']));
      expect(dio.gets.map((g) => g.url), contains(NEXT_BOOKING));
      expect(model.loading, isFalse);
    });

    test('shows a running job above what is merely booked', () async {
      final TaskerViewModel model = taskerModel(homeDio());
      await model.load();

      expect(model.bookedTasks, hasLength(3));
      // The ongoing bucket leads.
      expect(model.bookedTasks.first.status, BookingStatus.inProgress);
      expect(model.bookedTasks.first.serviceName, 'Cleaning');
      // Then what is coming, soonest first.
      expect(model.bookedTasks[1].serviceName, 'Electrician');
      expect(model.bookedTasks[2].serviceName, 'Plumbing');
    });

    test('history reads newest first', () async {
      final TaskerViewModel model = taskerModel(homeDio());
      await model.load();

      expect(model.historyTasks, hasLength(2));
      expect(model.historyTasks.first.serviceName, 'Carpentry');
      expect(
        model.historyTasks.first.scheduledAt.isAfter(
          model.historyTasks.last.scheduledAt,
        ),
        isTrue,
      );
    });

    test('derives the three stat tiles from the buckets', () async {
      final TaskerViewModel model = taskerModel(homeDio());
      await model.load();

      // Booked (2) + ongoing (1).
      expect(model.stats.totalBookings, 3);
      // History holds one completed and one cancelled.
      expect(model.stats.completionRate, 50);
      // The average rating of the taskers across every loaded booking.
      expect(model.stats.averageRating, closeTo(4.6, 0.05));
    });

    test('a customer with no history gets 0%, not a flattering 100%', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(history: bookingsBody('history', const [])),
      );
      final TaskerViewModel model = taskerModel(dio);
      await model.load();

      expect(model.historyTasks, isEmpty);
      expect(model.stats.completionRate, 0);
    });

    test('builds the reminder from the next booking', () async {
      final TaskerViewModel model = taskerModel(homeDio());
      await model.load();

      final TaskReminder reminder = model.reminder!;
      expect(reminder.taskId, '234');
      // First name only — the card is talking about a person.
      expect(reminder.taskerName, 'Marcus');
      expect(reminder.service, 'Electrician');
      // Accepted, so tracking is open; the headline's wording depends on the
      // day, and has its own tests in reminder_card_test.dart.
      expect(reminder.stage, ReminderStage.confirmed);
      expect(reminder.canTrack, isTrue);
      expect(reminder.headline(_en), startsWith('Marcus is'));
      expect(model.nextBooking!.counterparty.hasPhone, isTrue);
    });

    test('no next booking simply means no reminder card', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/bookings/next', const <String, dynamic>{});
      final TaskerViewModel model = taskerModel(dio);
      await model.load();

      expect(model.reminder, isNull);
      expect(model.nextBooking, isNull);
      // And the rest of the tab is unaffected.
      expect(model.bookedTasks, isNotEmpty);
    });

    test('derives "Previously Hired" from history, one row per tasker',
        () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(
          history: bookingsBody('history', [
            bookingItem(
              id: '230',
              status: 'completed',
              service: 'Carpentry',
              taskerName: 'Omar Haddad',
              taskerId: '45',
              date: '2025-11-18',
            ),
            // The same tasker again, on an older job.
            bookingItem(
              id: '229',
              status: 'completed',
              service: 'Assembly',
              taskerName: 'Omar Haddad',
              taskerId: '45',
              date: '2025-08-02',
            ),
          ]),
        ),
      );
      final TaskerViewModel model = taskerModel(dio);
      await model.load();

      final List<PreviousTasker> hired = model.previousTaskers;
      expect(hired, hasLength(1));
      expect(hired.single.name, 'Omar Haddad');
      // Dated to the most recent job, and named after the trade it was under.
      expect(hired.single.profession, 'Carpentry');
      expect(hired.single.hiredOn, DateTime(2025, 11, 18, 10, 0));
    });

    test('one failed bucket does not blank the others', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(history: FakeDio.notFound('/api/bookings', status: 500)),
      );
      final TaskerViewModel model = taskerModel(dio);
      await model.load();

      expect(model.historyTasks, isEmpty);
      expect(model.bookedTasks, hasLength(3));
    });

    test('paging appends to the bucket it asked for', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/next': const <String, dynamic>{},
          'api/bookings': (Map<String, dynamic>? query) {
            if (query?['bucket'] != 'history') {
              return bookingsBody('${query?['bucket']}', const []);
            }
            final int page = query?['page'] as int? ?? 1;
            return bookingsBody(
              'history',
              [bookingItem(id: 'h$page', status: 'completed')],
              page: page,
              totalItems: 2,
              totalPages: 2,
            );
          },
        },
      );
      final TaskerViewModel model = taskerModel(dio);
      await model.load();
      model.setSegment(TaskSegment.history);

      expect(model.historyTasks, hasLength(1));
      expect(model.segmentHasMore, isTrue);

      await model.loadMore();
      expect(model.historyTasks, hasLength(2));
      expect(model.segmentHasMore, isFalse);
      // The booked bucket was never asked for a second page.
      final List<String> pagedBuckets = dio.gets
          .where((g) => g.url == BOOKINGS && g.query!['page'] == 2)
          .map((g) => g.query!['bucket'] as String)
          .toList();
      expect(pagedBuckets, ['history']);
    });
  });

  group('the Tasks tab', () {
    testWidgets('renders the reminder, the stats and the booked rows', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final TaskerViewModel model = taskerModel(homeDio());
      await tester.pumpWidget(_host(const TaskerScreen(), tasker: model));
      await _settle(tester);

      expect(_onCards(find.text(model.reminder!.headline(_en))), findsOneWidget);
      expect(_onCards(find.text('Next Task Reminder')), findsWidgets);
      // The tiles state the dashboard's reported metrics, which the fake also
      // stubs. The derived fallback has its own coverage in
      // dashboard_overview_test.dart.
      expect(find.text('2'), findsWidgets);
      expect(find.text('92%'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Booked Tasks'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('With Marcus Jensen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Start Chat on the reminder opens that booking\'s thread', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio chatDio = homeDio();
      final ChatViewModel chat = chatModel(chatDio);
      await tester.pumpWidget(
        _host(const TaskerScreen(), tasker: taskerModel(homeDio()), chat: chat),
      );
      await _settle(tester);

      await tester.tap(_onCards(find.text('Start Chat')).first);
      await tester.pumpAndSettle();

      // The first card is the job under way — it leads the carousel — and
      // its Start Chat opens the thread with *that* booking's tasker, the
      // same conversation the Messages tab shows. Chat is kept per tasker,
      // not per booking.
      expect(chat.active, isNotNull);
      expect(
        chatDio.gets.map((g) => g.url),
        contains('api/conversations/with/44/messages'),
      );
      expect(find.byType(ChatScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an empty bucket says so rather than showing nothing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub('api/bookings/next', const <String, dynamic>{});
      dio.stub(
        'api/bookings',
        bookingsRoute(
          booked: bookingsBody('booked', const []),
          ongoing: bookingsBody('ongoing', const []),
          history: bookingsBody('history', const []),
        ),
      );

      await tester.pumpWidget(_host(const TaskerScreen(), tasker: taskerModel(dio)));
      await _settle(tester);

      await tester.scrollUntilVisible(
        find.text('Booked Tasks'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('You have no booked tasks yet.'), findsOneWidget);
      expect(find.text('Next Task Reminder'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('completion date', () {
    final DateTime approved = DateTime(2026, 9, 5, 14);
    final DateTime submitted = DateTime(2026, 9, 3, 14);

    test('a completed job shows the day it was approved', () {
      final Booking booking = Booking(
        id: '1',
        status: BookingStatus.completed,
        timing: BookingTiming(
          completionSubmittedAt: submitted,
          completionApprovedAt: approved,
        ),
      );

      expect(booking.completedAt, approved);
      expect(booking.completedOnLabel, '5 Sep 2026');
    });

    test('auto approval counts when the customer never approved', () {
      final Booking booking = Booking(
        id: '1',
        status: BookingStatus.completed,
        timing: BookingTiming(
          completionSubmittedAt: submitted,
          completionAutoApprovedAt: approved,
        ),
      );

      expect(booking.completedAt, approved);
    });

    test('falls back to when the tasker submitted it', () {
      final Booking booking = Booking(
        id: '1',
        status: BookingStatus.completed,
        timing: BookingTiming(completionSubmittedAt: submitted),
      );

      expect(booking.completedAt, submitted);
    });

    test('a job that did not complete has no date', () {
      final Booking booking = Booking(
        id: '1',
        status: BookingStatus.cancelled,
        timing: BookingTiming(completionApprovedAt: approved),
      );

      expect(booking.completedAt, isNull);
      expect(booking.completedOnLabel, isEmpty);
    });

    test('never guesses from the last update', () {
      final Booking booking = Booking(
        id: '1',
        status: BookingStatus.completed,
        updatedAt: approved,
      );

      expect(booking.completedAt, isNull);
    });
  });
}
