import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/task_details_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/work_code_store.dart';
import 'package:latache/core/session.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/task_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/reviews_service.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';
import 'support/task_fixtures.dart';
import 'support/dispute_fixtures.dart';

/// A booking at [status], as `GET /api/bookings/234` answers it.
FakeDio _taskDio(String status, {Map<String, Object> extra = const {}}) =>
    FakeDio(
      routes: {
        'api/bookings/234': bookingItem(status: status),
        'api/reviews': givenReviewsBody(const []),
        'api/disputes': disputesBody(const []),
        ...extra,
      },
    );

Widget _host(Widget child, {FakeDio? tabs}) {
  final FakeDio dio = tabs ?? homeDio();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => homeModel(dio)),
      ChangeNotifierProvider(create: (_) => taskerModel(dio)),
      ChangeNotifierProvider(create: (_) => walletModel(dio)),
      ChangeNotifierProvider(create: (_) => profileModel(dio)),
      ChangeNotifierProvider(create: (_) => chatModel(dio)),
      ChangeNotifierProvider<SessionViewModel>.value(value: memberSession(dio)),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
  );
}

Widget _screen(FakeDio dio, RealtimeService realtime) => _host(
  TaskDetailsScreen(
    bookingId: '234',
    tasks: TaskService(dio),
    taskerApi: TaskerApiService(dio),
    realtime: realtime,
    reviews: ReviewsService(dio),
    disputes: DisputesService(dio),
    uploads: UploadsService(dio),
    pickPhotos: (_, _) async => [
      PickedPhoto(
        bytes: _png,
        filename: 'leak.jpg',
        mimeType: 'image/jpeg',
      ),
    ],
    showMapTiles: false,
  ),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Unmounts the screen so its tickers and toasts are gone before the test
/// ends.
Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 4));
}

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TaskDetailsViewModel', () {
    test('an en-route job loads the map and follows the tasker', () async {
      final FakeDio dio = _taskDio(
        'en_route',
        extra: {'api/bookings/234/navigation': navigationBody()},
      );
      final RealtimeService realtime = RealtimeService.inert();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: realtime,
      );
      await model.load();
      expect(model.showsMap, isTrue);
      expect(model.navigation?.tasker?.latitude, 25.2);

      model.init(view: _NullView());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(realtime.subscribedBookings, contains('234'));
      realtime.debugReceive(
        'booking:location',
        FakeRealtime.envelope({
          'bookingId': '234',
          'lat': 25.21,
          'lng': 55.28,
          'capturedAt': '2026-09-17T10:05:00.000Z',
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(model.navigation?.tasker?.latitude, 25.21);

      model.dispose();
      expect(realtime.subscribedBookings, isNot(contains('234')));
    });

    test('a status push re-reads the booking', () async {
      final FakeDio dio = _taskDio('confirmed');
      final RealtimeService realtime = RealtimeService.inert();
      int changes = 0;
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: realtime,
        refreshDelay: Duration.zero,
        onBookingChanged: () => changes++,
      );
      model.init(view: _NullView());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(model.status, BookingStatus.confirmed);

      dio.stub('api/bookings/234', bookingItem(status: 'en_route'));
      dio.stub('api/bookings/234/navigation', navigationBody());
      realtime.debugReceive(
        'booking:updated',
        FakeRealtime.envelope({
          'bookingId': '234',
          'status': 'en_route',
          'reason': 'navigation_started',
        }),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(model.status, BookingStatus.enRoute);
      expect(changes, 1);
      model.dispose();
    });
  });

  group('the start code', () {
    FakeDio dioWithPendingCode({required bool pending}) {
      final FakeDio dio = _taskDio(
        'arrived',
        extra: {
          'api/bookings/234/navigation': navigationBody(status: 'arrived'),
          'api/bookings/234/work-verification': {
            ...workVerificationBody(),
            'startCodePending': pending,
          },
        },
      );
      dio.postRoutes['api/bookings/234/work/start-code'] = codeBody(code: '482193');
      return dio;
    }

    TaskDetailsViewModel open(FakeDio dio) => TaskDetailsViewModel(
      bookingId: '234',
      tasks: TaskService(dio),
      realtime: RealtimeService.inert(),
    );

    setUp(() => WorkCodeStore.shared.clear());

    test('coming back to the screen shows the same code, and asks for no new one', () async {
      final FakeDio dio = dioWithPendingCode(pending: true);

      final TaskDetailsViewModel first = open(dio);
      await first.load();
      await first.generateStartCode();
      expect(first.code?.code, '482193');
      first.dispose(); // the customer goes back

      final TaskDetailsViewModel second = open(dio); // and comes back
      await second.load();
      expect(second.code?.code, '482193');
      expect(second.code?.purpose, WorkCodePurpose.start);
      expect(
        dio.posts.where((url) => url.endsWith('work/start-code')),
        hasLength(1),
        reason: 'a second request would cancel the code the tasker was given',
      );
      second.dispose();
    });

    test('a code the server no longer has waiting is not shown again', () async {
      final FakeDio first = dioWithPendingCode(pending: true);
      final TaskDetailsViewModel a = open(first);
      await a.load();
      await a.generateStartCode();
      a.dispose();

      // The tasker has used it: the server reports none pending.
      final TaskDetailsViewModel b = open(dioWithPendingCode(pending: false));
      await b.load();
      expect(b.code, isNull);
      expect(WorkCodeStore.shared.read('234', WorkCodePurpose.start), isNull);
      b.dispose();
    });

    test('a code that has run out is not kept', () {
      final WorkCode old = WorkCode(
        purpose: WorkCodePurpose.start,
        code: '111111',
        expiresAt: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      WorkCodeStore.shared.save('234', old);
      expect(WorkCodeStore.shared.read('234', WorkCodePurpose.start), isNull);
    });
  });

  group('TaskDetailsScreen', () {
    testWidgets('once the photo is in, the way to get the code is on screen without scrolling', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final FakeDio dio = _taskDio(
        'arrived',
        extra: {
          'api/bookings/234/navigation': navigationBody(status: 'arrived'),
          'api/bookings/234/work-verification': workVerificationBody(),
        },
      );

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      final Finder button = find.text('Get start code');
      expect(button, findsOneWidget);
      // Above the tab bar, with no scrolling: the code comes before the map.
      expect(tester.getRect(button).bottom, lessThan(844 - 90));
      expect(
        tester.getTopLeft(find.byType(ProofThumbnail)).dy,
        lessThan(tester.getTopLeft(find.byType(LiveTrackingMap)).dy),
        reason: 'the photo and the code come before the map',
      );
      // Getting the code shows it where the button was, still without scrolling.
      dio.postRoutes['api/bookings/234/work/start-code'] = codeBody(code: '482193');
      await tester.tap(button);
      await _settle(tester);
      expect(find.text('Read this code to Marcus'), findsOneWidget);
      // The tab bar and the gesture area take about 80 of the 844.
      expect(tester.getRect(find.text('Copy code')).bottom, lessThan(844 - 80));
      expect(tester.takeException(), isNull);
      await _finish(tester);
    });

    testWidgets('at the door: check the photo, then share the start code', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'arrived',
        extra: {
          'api/bookings/234/navigation': navigationBody(status: 'arrived'),
          'api/bookings/234/work-verification': workVerificationBody(),
        },
      );
      dio.postRoutes['api/bookings/234/work/start-code'] = codeBody(
        code: '482193',
      );

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Marcus has arrived'), findsWidgets);
      expect(find.text('Share the start code'), findsOneWidget);
      expect(find.byType(ProofThumbnail), findsOneWidget);
      expect(find.byType(LiveTrackingMap), findsOneWidget);

      // The photo of the door is in, so the map has folded down to a strip...
      expect(tester.getSize(find.byType(LiveTrackingMap)).height, 120);
      // ...and the customer can open it up again.
      await tester.ensureVisible(find.byIcon(Icons.open_in_full_rounded));
      await tester.tap(find.byIcon(Icons.open_in_full_rounded));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(LiveTrackingMap)).height, 300);

      await tester.ensureVisible(find.text('Get start code'));
      await tester.tap(find.text('Get start code'));
      await _settle(tester);

      expect(dio.posts, contains('api/bookings/234/work/start-code'));
      expect(find.text('Read this code to Marcus'), findsOneWidget);
      for (final String digit in ['4', '8', '2', '1', '9', '3']) {
        expect(find.text(digit), findsOneWidget);
      }

      // The code can be copied.
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.ensureVisible(find.text('Copy code'));
      await tester.tap(find.text('Copy code'));
      await tester.pump();
      expect(copied, '482193');
      expect(tester.takeException(), isNull);
      await _finish(tester);
    });

    testWidgets('while working: the clock runs and time can be added', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'in_progress',
        extra: {
          'api/bookings/234/timer': timerBody(elapsedSeconds: 65),
          'api/bookings/234/work-verification': workVerificationBody(
            status: 'in_progress',
            started: true,
            timerStatus: 'running',
          ),
        },
      );
      dio.postRoutes['api/bookings/234/extend'] = {
        'authorizedDurationMinutes': 150,
      };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Work is underway.'), findsOneWidget);
      // The timer card is the screen: no status banner (with its steps) above it.
      expect(find.text('Marcus is working'), findsNothing);
      expect(find.text('Requested'), findsNothing);
      expect(find.text('Contact support about this booking'), findsNothing);
      // Elapsed as the server stated it, counting on while it runs.
      expect(find.text('01:05'), findsOneWidget);
      expect(find.text('2h authorised'), findsOneWidget);

      // The booked time is not used up, so time cannot be added yet.
      expect(find.text('Add time'), findsNothing);
      expect(find.text('You can add time once the booked time is up.'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('once the booked time is used up, time can be added', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'in_progress',
        extra: {
          // Two hours and a bit worked of the two booked.
          'api/bookings/234/timer': timerBody(elapsedSeconds: 7300),
          'api/bookings/234/work-verification': workVerificationBody(
            status: 'in_progress',
            started: true,
            timerStatus: 'running',
          ),
        },
      );
      dio.postRoutes['api/bookings/234/extend'] = {
        'authorizedDurationMinutes': 150,
      };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('You can add time once the booked time is up.'), findsNothing);
      await tester.tap(find.text('Add time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add 30 minutes'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/extend'], {'minutes': 30});
      await _finish(tester);
    });

    testWidgets('the finished work shows its photo and the completion code', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'in_progress',
        extra: {
          'api/bookings/234/timer': timerBody(status: 'stopped'),
          'api/bookings/234/work-verification': workVerificationBody(
            status: 'in_progress',
            started: true,
            completionProof: true,
            timerStatus: 'stopped',
          ),
        },
      );
      dio.postRoutes['api/bookings/234/work/completion-code'] = codeBody(
        code: '777111',
      );

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(
        find.text('Check the work, then share the completion code'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Get completion code'));
      await tester.tap(find.text('Get completion code'));
      await _settle(tester);
      expect(dio.posts, contains('api/bookings/234/work/completion-code'));
      expect(find.text('Read this code to Marcus'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('a submitted job is approved from the screen', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'awaiting_customer_approval',
        extra: {'api/bookings/234/timer': timerBody(status: 'stopped')},
      );
      dio.postRoutes['api/bookings/234/complete'] = (String url, dynamic _) {
        dio.stub('api/bookings/234', bookingItem(status: 'completed'));
        dio.stub('api/payments/bookings/234', paymentStateBody());
        return {
          'booking': bookingItem(status: 'completed'),
          'payment': {'status': 'paid'},
        };
      };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      await tester.ensureVisible(find.text('Approve & complete'));
      await tester.tap(find.text('Approve & complete'));
      await _settle(tester);

      expect(dio.posts, contains('api/bookings/234/complete'));
      expect(find.text('Job complete'), findsWidgets);
      expect(find.textContaining('Paid \$90.00'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('a failed charge can be retried', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'completed',
        extra: {
          'api/bookings/234/timer': timerBody(status: 'stopped'),
          'api/payments/bookings/234': paymentStateBody(
            status: 'failed',
            total: null,
            failureReason: 'Your card was declined.',
          ),
        },
      );
      dio.postRoutes['api/payments/bookings/234/retry'] = {
        'status': 'processing',
      };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Your card was declined.'), findsOneWidget);
      expect(find.text('Action needed'), findsOneWidget);
      await tester.ensureVisible(find.text('Retry payment'));
      await tester.tap(find.text('Retry payment'));
      await _settle(tester);
      expect(dio.posts, contains('api/payments/bookings/234/retry'));
      await _finish(tester);
    });

    testWidgets('a pending request can be withdrawn with a reason', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio('pending');
      dio.postRoutes['api/bookings/234/cancel'] = (String url, dynamic _) {
        dio.stub('api/bookings/234', {
          ...bookingItem(status: 'cancelled'),
          'cancelledByRole': 'customer',
          'cancellationReason': 'I found someone else',
        });
        return bookingItem(status: 'cancelled');
      };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);
      expect(find.text('Waiting for Marcus to accept'), findsOneWidget);

      await tester.ensureVisible(find.text('Withdraw'));
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I found someone else'));
      await tester.pump();
      await tester.tap(find.text('Withdraw request'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/cancel'], {
        'reason': 'I found someone else',
      });
      expect(find.text('You cancelled this booking'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('a booking moves to another open slot', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'confirmed',
        extra: {'api/taskers/42/availability': availabilityBody()},
      );
      dio.postRoutes['api/bookings/234/reschedule'] = bookingItem(
        status: 'pending',
      );

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      await tester.ensureVisible(find.text('Reschedule'));
      await tester.tap(find.text('Reschedule'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('11:00 AM – 1:00 PM'));
      await tester.pump();
      await tester.tap(find.text('Request new time'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/reschedule'], {
        'date': availabilityDate,
        'time': '11:00',
      });
      await _finish(tester);
    });

    testWidgets('the reschedule sheet offers a way to message the tasker', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'confirmed',
        extra: {'api/taskers/42/availability': availabilityBody()},
      );

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      await tester.ensureVisible(find.text('Reschedule'));
      await tester.tap(find.text('Reschedule'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining("Can't find a time that works?", findRichText: true),
        findsOneWidget,
      );
      await tester.tap(
        find.textContaining('Message your Tasker', findRichText: true),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // The sheet has closed on its way to the chat.
      expect(find.text('Request new time'), findsNothing);
    });

    testWidgets('a time the tasker proposes arrives live and is accepted', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio(
        'confirmed',
        extra: {
          'api/bookings/234/reschedule-proposals/prop-1': proposalBody(),
        },
      );
      dio.postRoutes['api/bookings/234/reschedule-proposals/prop-1/respond'] =
          proposalBody(status: 'accepted');
      final RealtimeService realtime = RealtimeService.inert();

      dio.postRoutes['api/bookings/234/reschedule-proposals/prop-1/respond'] =
          (String url, dynamic _) {
            // Answered: the booking no longer carries it.
            dio.stub('api/bookings/234', bookingItem(status: 'pending'));
            return proposalBody(status: 'accepted');
          };

      await tester.pumpWidget(_screen(dio, realtime));
      await _settle(tester);

      // The tasker proposes: the booking now carries it, and the event says so.
      dio.stub('api/bookings/234', {
        ...bookingItem(status: 'confirmed'),
        'pendingRescheduleProposal': proposalBody(),
      });
      realtime.debugReceive(
        'booking:updated',
        FakeRealtime.envelope({
          'bookingId': '234',
          'status': 'confirmed',
          'reason': 'reschedule_proposed',
          'proposalId': 'prop-1',
        }),
      );
      await _settle(tester);

      expect(find.text('Marcus suggested a new time'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await _settle(tester);
      expect(
        dio.postBodies['api/bookings/234/reschedule-proposals/prop-1/respond'],
        {'accept': true},
      );
      expect(find.text('Marcus suggested a new time'), findsNothing);
      await _finish(tester);
    });
  });

  testWidgets('a proposal made while the app was closed is on the booking', (
    tester,
  ) async {
    _tallScreen(tester);
    // No socket event: the booking itself names the proposal waiting.
    final FakeDio dio = FakeDio(
      routes: {
        'api/bookings/234': {
          ...bookingItem(status: 'confirmed'),
          'pendingRescheduleProposal': proposalBody(),
        },
        'api/reviews': givenReviewsBody(const []),
        'api/disputes': disputesBody(const []),
      },
    );
    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    expect(find.text('Marcus suggested a new time'), findsOneWidget);
    await _finish(tester);
  });

  group('the Tasks tab', () {
    testWidgets('a task card opens its details', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(
          booked: bookingsBody('booked', [bookingItem(status: 'confirmed')]),
          ongoing: bookingsBody('ongoing', const []),
        ),
      );
      dio.stub('api/bookings/234', bookingItem(status: 'confirmed'));

      await tester.pumpWidget(_host(const TaskerScreen(), tabs: dio));
      await _settle(tester);

      await tester.tap(find.text('With Marcus Jensen').first);
      await _settle(tester);
      expect(find.byType(TaskDetailsScreen), findsOneWidget);
      await _finish(tester);
    });

    test('a status push refreshes the lists quietly', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(
          booked: bookingsBody('booked', [bookingItem(status: 'pending')]),
          ongoing: bookingsBody('ongoing', const []),
        ),
      );
      final RealtimeService realtime = RealtimeService.inert();
      final TaskerViewModel tasker = TaskerViewModel(
        bookings: BookingsService(dio),
        realtime: realtime,
        liveRefreshDelay: Duration.zero,
      );
      await tasker.load();
      expect(realtime.subscribedBookings, contains('234'));

      dio.stub(
        'api/bookings',
        bookingsRoute(
          booked: bookingsBody('booked', const []),
          ongoing: bookingsBody('ongoing', [bookingItem(status: 'en_route')]),
        ),
      );
      final int before = dio.gets.length;
      realtime.debugReceive(
        'booking:updated',
        FakeRealtime.envelope({'bookingId': '234', 'status': 'en_route'}),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(dio.gets.length, greaterThan(before));
      expect(tasker.loading, isFalse);
      expect(tasker.bookedTasks.single.status, BookingStatus.enRoute);
      tasker.dispose();
    });
  });

  group('the tasker asking for more time', () {
    Map<String, dynamic> requestBody({
      String id = 'ext-1',
      int minutes = 30,
      String note = 'The wiring is older than expected.',
      String status = 'pending',
    }) => {
      'id': id,
      'requestedByRole': 'tasker',
      'minutes': minutes,
      'note': note,
      'status': status,
      'createdAt': '2026-09-20T10:00:00.000Z',
    };

    FakeDio workingDio({Map<String, dynamic>? request}) {
      final FakeDio dio = _taskDio(
        'in_progress',
        extra: {
          'api/bookings/234/timer': timerBody(elapsedSeconds: 65),
          'api/bookings/234/work-verification': workVerificationBody(
            status: 'in_progress',
            started: true,
            timerStatus: 'running',
          ),
        },
      );
      if (request != null) {
        dio.stub('api/bookings/234', {
          ...bookingItem(status: 'in_progress'),
          'pendingExtensionRequest': request,
        });
      }
      return dio;
    }

    test('a request waiting on the booking is picked up, and approved', () async {
      final FakeDio dio = workingDio(request: requestBody());
      dio.postRoutes['api/bookings/234/extension-requests/ext-1/respond'] =
          (String url, dynamic _) {
            dio.stub('api/bookings/234', bookingItem(status: 'in_progress'));
            return {'booking': bookingItem(status: 'in_progress')};
          };
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
      );
      await model.load();

      expect(model.extensionRequest?.minutes, 30);
      expect(model.extensionRequest?.minutesLabel, '30 minutes');
      expect(model.extensionRequest?.note, contains('older than expected'));

      await model.respondToExtensionRequest(approve: true);
      expect(
        dio.postBodies['api/bookings/234/extension-requests/ext-1/respond'],
        {'approve': true},
      );
      expect(model.extensionRequest, isNull);
      model.dispose();
    });

    test('it is offered only while the job is running', () async {
      final FakeDio dio = _taskDio('awaiting_customer_approval', extra: {
        'api/bookings/234/timer': timerBody(status: 'stopped'),
      });
      dio.stub('api/bookings/234', {
        ...bookingItem(status: 'awaiting_customer_approval'),
        // The backend only sends it while in progress; ignored if it lingers.
        'pendingExtensionRequest': requestBody(),
      });
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
      );
      await model.load();
      expect(model.extensionRequest, isNull);
      model.dispose();
    });

    test('an answered or withdrawn request stops being offered', () async {
      final FakeDio dio = workingDio(request: requestBody(status: 'cancelled'));
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
      );
      await model.load();
      expect(model.extensionRequest, isNull);
      model.dispose();
    });

    test('a request pushed live arrives without a refresh', () async {
      final FakeDio dio = workingDio();
      final RealtimeService realtime = RealtimeService.inert();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: realtime,
        refreshDelay: Duration.zero,
      );
      model.init(view: _NullView());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(model.extensionRequest, isNull);

      dio.stub('api/bookings/234', {
        ...bookingItem(status: 'in_progress'),
        'pendingExtensionRequest': requestBody(minutes: 60),
      });
      realtime.debugReceive(
        'booking:updated',
        FakeRealtime.envelope({
          'bookingId': '234',
          'status': 'in_progress',
          'reason': 'extension_requested',
          'extensionRequestId': 'ext-1',
          'requestedMinutes': 60,
        }),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(model.extensionRequest?.minutesLabel, '1 hour');
      model.dispose();
    });

    testWidgets('the card shows what it costs, and declines', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = workingDio(request: requestBody());
      dio.postRoutes['api/bookings/234/extension-requests/ext-1/respond'] =
          (String url, dynamic _) {
            dio.stub('api/bookings/234', bookingItem(status: 'in_progress'));
            return {'booking': bookingItem(status: 'in_progress')};
          };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Marcus needs 30 minutes more'), findsOneWidget);
      expect(find.textContaining('older than expected'), findsOneWidget);
      // $45/h over 30 minutes.
      expect(find.textContaining('about \$22.50 more'), findsOneWidget);

      await tester.ensureVisible(find.text('Decline'));
      await tester.tap(find.text('Decline'));
      await _settle(tester);

      expect(
        dio.postBodies['api/bookings/234/extension-requests/ext-1/respond'],
        {'approve': false},
      );
      expect(find.text('Marcus needs 30 minutes more'), findsNothing);
      await _finish(tester);
    });
  });

  testWidgets('an unfinished job is priced from the estimate, not from nothing', (
    tester,
  ) async {
    _tallScreen(tester);
    // The server writes the booking's own line items only when it makes the
    // final charge, so before that they are empty and `estimate` is the only
    // breakdown there is. Reading the empty ones printed a total of $0.00.
    final FakeDio dio = _taskDio('confirmed');
    dio.stub('api/bookings/234', {
      ...bookingItem(status: 'confirmed'),
      'payment': {
        'source': 'stripe',
        'status': 'ready',
        'currency': 'USD',
        'serviceAmount': null,
        'platformFeeAmount': 0,
        'taxAmount': 0,
        'serviceSurchargeAmount': 0,
        'tipAmount': 0,
        'donationAmount': 0,
        'referralDiscountAmount': 0,
        'totalChargedAmount': null,
        'estimate': {
          'billableMinutes': 120,
          'serviceAmount': 90,
          'platformFeeAmount': 13.5,
          'serviceSurchargeAmount': 0,
          'taxAmount': 5.2,
          'taxInclusive': false,
          'tipAmount': 0,
          'donationAmount': 0,
          'total': 108.7,
        },
      },
    });

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    expect(find.text('Estimated total'), findsOneWidget);
    expect(find.text('\$108.70'), findsOneWidget);
    expect(find.text('\$90.00'), findsOneWidget);
    expect(find.text('\$13.50'), findsOneWidget);
    expect(find.text('\$0.00'), findsNothing);
    await _finish(tester);
  });

  testWidgets('a wallet too short to settle offers a way out, not a shrug', (
    tester,
  ) async {
    _tallScreen(tester);
    // The likely ending after extra time is approved: the bill grew past the
    // balance. The work is done and owed for, so the screen has to offer
    // something — this used to read "The final charge is being prepared."
    final FakeDio dio = _taskDio(
      'completed',
      extra: {
        'api/bookings/234/timer': timerBody(status: 'stopped'),
        'api/payments/bookings/234': paymentStateBody(
          status: 'payment_method_required',
          source: 'wallet',
          total: null,
          failureReason: 'Customer wallet balance is insufficient',
        ),
      },
    );
    dio.postRoutes['api/payments/bookings/234/retry'] = {'status': 'paid'};

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    expect(find.text('Action needed'), findsOneWidget);
    expect(
      find.textContaining('Customer wallet balance is insufficient'),
      findsOneWidget,
    );
    expect(find.text('The final charge is being prepared.'), findsNothing);
    expect(find.text('Top up wallet'), findsOneWidget);

    await tester.ensureVisible(find.text('Try the payment again'));
    await tester.tap(find.text('Try the payment again'));
    await _settle(tester);
    expect(dio.posts, contains('api/payments/bookings/234/retry'));
    await _finish(tester);
  });

  testWidgets('a finished job that is not paid yet offers no tip', (
    tester,
  ) async {
    _tallScreen(tester);
    // This was the exact moment the tip button used to show.
    final FakeDio dio = _taskDio(
      'completed',
      extra: {
        'api/bookings/234/timer': timerBody(status: 'stopped'),
        'api/payments/bookings/234': paymentStateBody(
          status: 'pending',
          total: null,
        ),
      },
    );

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    expect(find.textContaining('Tip'), findsNothing);
    expect(find.byIcon(Icons.volunteer_activism_outlined), findsNothing);
    expect(dio.patchBodies.containsKey('api/bookings/234/billing'), isFalse);
    await _finish(tester);
  });

  testWidgets('a card booking with no card saved offers to add one', (
    tester,
  ) async {
    _tallScreen(tester);
    final FakeDio dio = _taskDio(
      'completed',
      extra: {
        'api/bookings/234/timer': timerBody(status: 'stopped'),
        'api/payments/bookings/234': paymentStateBody(
          status: 'payment_method_required',
          total: null,
        ),
      },
    );

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    expect(find.textContaining('no card saved'), findsOneWidget);
    expect(find.text('Add a card'), findsOneWidget);
    expect(find.text('Top up wallet'), findsNothing);
    await _finish(tester);
  });

  testWidgets('overtime states the exact charge the server priced', (
    tester,
  ) async {
    _tallScreen(tester);
    final FakeDio dio = _taskDio(
      'completed',
      extra: {
        'api/bookings/234/timer': timerBody(
          status: 'stopped',
          elapsedSeconds: 145 * 60,
        ),
        'api/payments/bookings/234': paymentStateBody(
          status: 'review_required_duration_exceeded',
          total: null,
          failureReason:
              'Actual task duration (145 minutes) exceeds the customer-authorized duration (120 minutes).',
          durationReview: durationReviewBody(),
        ),
      },
    );

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    // The server's figure, not the app's guess: no "about".
    expect(
      find.textContaining('25 minutes over the 2h you authorised'),
      findsOneWidget,
    );
    expect(find.textContaining('Approving charges \$22.50'), findsOneWidget);
    // Not hedged: the server priced it, so it is not "about" anything.
    expect(find.textContaining('about \$'), findsNothing);
    // And the amount is on the button that spends it.
    expect(find.text('Approve & pay \$22.50'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('overtime falls back to an estimate, said as one', (tester) async {
    _tallScreen(tester);
    // An older booking priced before durationReview existed.
    final FakeDio dio = _taskDio(
      'completed',
      extra: {
        'api/bookings/234/timer': timerBody(
          status: 'stopped',
          elapsedSeconds: 145 * 60,
        ),
        'api/payments/bookings/234': paymentStateBody(
          status: 'review_required_duration_exceeded',
          total: null,
        ),
      },
    );

    await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
    await _settle(tester);

    // $45/h over 25 minutes, and honest about being approximate.
    expect(find.textContaining('about \$18.75 more'), findsOneWidget);
    expect(find.text('Approve extra time'), findsOneWidget);
    await _finish(tester);
  });

  group('paying once the tasker accepts', () {
    test('awaiting_payment is its own status, not a confirmed booking', () {
      final Booking booking = Booking.fromJson(
        bookingItem(status: 'awaiting_payment'),
      );
      expect(booking.status, BookingStatus.awaitingPayment);
      expect(booking.status.label, 'Payment Due');
      expect(booking.isUpcoming, isTrue);
      // Not chosen until the tasker accepts.
      expect(Booking.fromJson({
        ...bookingItem(status: 'pending'),
        'payment': {'source': null, 'status': 'payment_method_required'},
      }).paymentSource, isEmpty);
      // The amount due is the backend's to state; the app never guesses it.
      expect(booking.payment.amountDueLabel, isEmpty);
      expect(Booking.fromJson({
        ...bookingItem(status: 'awaiting_payment'),
        'payment': {'currency': 'USD', 'amountDue': 118.8},
      }).payment.amountDueLabel, '\$118.80');
    });

    test('paying with the saved card confirms the booking', () async {
      final FakeDio dio = _taskDio('awaiting_payment');
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            dio.stub('api/bookings/234', bookingItem(status: 'confirmed'));
            return {'bookingId': 234, 'status': 'confirmed'};
          };
      final _FakeStripe stripe = _FakeStripe();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
        stripe: stripe,
      );
      await model.load();
      expect(model.canCancel, isTrue);

      await model.payForBooking('pm_visa_4242');

      expect(dio.postBodies['api/bookings/234/complete-payment'], {
        'source': 'stripe',
        'paymentMethodId': 'pm_visa_4242',
      });
      expect(stripe.secrets, isEmpty);
      expect(model.status, BookingStatus.confirmed);
      model.dispose();
    });

    test('a card the bank wants approved is completed after 3-D Secure', () async {
      final FakeDio dio = _taskDio('awaiting_payment');
      int calls = 0;
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            calls++;
            if (calls == 1) {
              return {'requiresAction': true, 'clientSecret': 'pi_1_secret'};
            }
            dio.stub('api/bookings/234', bookingItem(status: 'confirmed'));
            return {'bookingId': 234, 'status': 'confirmed'};
          };
      final _FakeStripe stripe = _FakeStripe();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
        stripe: stripe,
      );
      await model.load();
      await model.payForBooking('pm_visa_4242');

      expect(stripe.secrets, ['pi_1_secret']);
      // Completing it again, with the same card, confirms the booking at once
      // (the webhook would too, but later).
      expect(calls, 2);
      expect(model.status, BookingStatus.confirmed);
      model.dispose();
    });

    test('closing the bank step leaves the booking waiting, quietly', () async {
      final FakeDio dio = _taskDio('awaiting_payment');
      int calls = 0;
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            calls++;
            return {'requiresAction': true, 'clientSecret': 'pi_1_secret'};
          };
      final _RecordingView view = _RecordingView();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
        stripe: _FakeStripe(outcome: PaymentOutcome.cancelled),
      );
      model.init(view: view);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await model.payForBooking('pm_visa_4242');

      expect(calls, 1);
      expect(model.status, BookingStatus.awaitingPayment);
      expect(view.errors, isEmpty);
      model.dispose();
    });

    test('too little in the wallet says so in plain words', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/234': bookingItem(status: 'awaiting_payment'),
          'api/reviews': givenReviewsBody(const []),
          'api/disputes': disputesBody(const []),
        },
      );
      dio.postRoutes['api/bookings/234/complete-payment'] = FakeDio.notFound(
        'api/bookings/234/complete-payment',
        status: 402,
      );
      final _RecordingView view = _RecordingView();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
        stripe: _FakeStripe(),
      );
      model.init(view: view);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await model.payForBooking('wallet');

      expect(dio.postBodies['api/bookings/234/complete-payment'], {
        'source': 'wallet',
      });
      expect(view.errors.single, contains('wallet balance is too low'));
      expect(model.status, BookingStatus.awaitingPayment);
      model.dispose();
    });

    test('choosing cash confirms the booking with nothing charged', () async {
      final FakeDio dio = _taskDio('awaiting_payment');
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            dio.stub(
              'api/bookings/234',
              bookingItem(status: 'confirmed', paymentSource: 'cash'),
            );
            return {
              'bookingId': 234,
              'status': 'confirmed',
              'paymentSource': 'cash',
              'capturedAmount': 0,
              'capturedAt': null,
            };
          };
      final _FakeStripe stripe = _FakeStripe();
      final TaskDetailsViewModel model = TaskDetailsViewModel(
        bookingId: '234',
        tasks: TaskService(dio),
        realtime: RealtimeService.inert(),
        stripe: stripe,
      );
      await model.load();
      await model.payForBooking('cash');

      expect(dio.postBodies['api/bookings/234/complete-payment'], {
        'source': 'cash',
      });
      expect(stripe.secrets, isEmpty);
      expect(model.status, BookingStatus.confirmed);
      model.dispose();
    });

    testWidgets('a cash job never asks to be paid in the app', (tester) async {
      _tallScreen(tester);
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/234': bookingItem(
            status: 'confirmed',
            paymentSource: 'cash',
          ),
          'api/reviews': givenReviewsBody(const []),
          'api/disputes': disputesBody(const []),
        },
      );
      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Marcus is booked'), findsWidgets);
      expect(find.textContaining('Pay \$'), findsNothing);
      expect(find.text('Paid in cash to your tasker'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('the pay-by deadline is shown, and missing it is explained', (
      tester,
    ) async {
      _tallScreen(tester);
      final DateTime due = DateTime.now().add(const Duration(minutes: 30));
      final FakeDio dio = _taskDio('awaiting_payment');
      dio.stub('api/bookings/234', {
        ...bookingItem(status: 'awaiting_payment'),
        'paymentDueAt': due.toUtc().toIso8601String(),
      });
      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);
      expect(
        find.textContaining('or the booking is cancelled and you are not charged'),
        findsOneWidget,
      );
      await _finish(tester);

      dio.stub('api/bookings/234', {
        ...bookingItem(status: 'cancelled'),
        'cancelledByRole': 'system',
        'cancellationReason':
            'Automatically cancelled: payment was not completed before the deadline',
      });
      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);
      expect(
        find.text('Cancelled — payment was not completed in time'),
        findsOneWidget,
      );
      await _finish(tester);
    });

    testWidgets('the screen offers wallet, cards and cash, and pays with the default card', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio('awaiting_payment');
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            dio.stub('api/bookings/234', bookingItem(status: 'confirmed'));
            return {'bookingId': 234, 'status': 'confirmed'};
          };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      expect(find.text('Marcus accepted — choose how to pay'), findsOneWidget);
      expect(find.text('Latache Wallet'), findsOneWidget);
      expect(find.text('Visa •••• 4242'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('Add a card'), findsOneWidget);
      // No amount until the backend states one.
      await tester.ensureVisible(find.text('Pay now'));
      await tester.tap(find.text('Pay now'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/complete-payment'], {
        'source': 'stripe',
        'paymentMethodId': 'pm_visa_4242',
      });
      expect(find.text('Marcus is booked'), findsWidgets);
      expect(find.text('Pay now'), findsNothing);
      await _finish(tester);
    });

    testWidgets('picking cash turns the button into a cash confirmation', (
      tester,
    ) async {
      _tallScreen(tester);
      final FakeDio dio = _taskDio('awaiting_payment');
      dio.postRoutes['api/bookings/234/complete-payment'] =
          (String url, dynamic _) {
            dio.stub(
              'api/bookings/234',
              bookingItem(status: 'confirmed', paymentSource: 'cash'),
            );
            return {'bookingId': 234, 'status': 'confirmed', 'paymentSource': 'cash'};
          };

      await tester.pumpWidget(_screen(dio, RealtimeService.inert()));
      await _settle(tester);

      await tester.ensureVisible(find.text('Cash'));
      await tester.tap(find.text('Cash'));
      await tester.pump();
      expect(find.text('Top up wallet'), findsNothing);
      await tester.ensureVisible(find.text('Confirm — pay in cash'));
      await tester.tap(find.text('Confirm — pay in cash'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/complete-payment'], {
        'source': 'cash',
      });
      expect(find.text('Paid in cash to your tasker'), findsOneWidget);
      await _finish(tester);
    });
  });
}

class _FakeStripe extends StripeCheckout {
  _FakeStripe({this.outcome = PaymentOutcome.paid});

  final PaymentOutcome outcome;
  final List<String> secrets = [];

  @override
  Future<PaymentOutcome> handleNextAction(String clientSecret) async {
    secrets.add(clientSecret);
    return outcome;
  }
}

class _RecordingView implements TaskDetailsView {
  final List<String> errors = [];

  @override
  setViewModel(t) {}
  @override
  showError(String msg) => errors.add(msg);
  @override
  showSuccess(String msg) {}
}

class _NullView implements TaskDetailsView {
  @override
  setViewModel(t) {}
  @override
  showError(String msg) {}
  @override
  showSuccess(String msg) {}
}
