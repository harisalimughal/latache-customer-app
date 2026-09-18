import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/task_details_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/session.dart';
import 'package:latache/services/bookings_service.dart';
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
    child: MaterialApp(home: child),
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

  group('TaskDetailsScreen', () {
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
      expect(find.byType(ProofPhoto), findsOneWidget);
      expect(find.byType(LiveTrackingMap), findsOneWidget);

      await tester.ensureVisible(find.text('Get start code'));
      await tester.tap(find.text('Get start code'));
      await _settle(tester);

      expect(dio.posts, contains('api/bookings/234/work/start-code'));
      expect(find.text('Read this code to Marcus'), findsOneWidget);
      for (final String digit in ['4', '8', '2', '1', '9', '3']) {
        expect(find.text(digit), findsOneWidget);
      }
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

      expect(find.text('Marcus is working'), findsWidgets);
      // Elapsed as the server stated it, counting on while it runs.
      expect(find.text('01:05'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('2h authorised'), findsOneWidget);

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
      await tester.tap(find.text('11:00 AM'));
      await tester.pump();
      await tester.tap(find.text('Request new time'));
      await _settle(tester);

      expect(dio.postBodies['api/bookings/234/reschedule'], {
        'date': availabilityDate,
        'time': '11:00',
      });
      await _finish(tester);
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
}

class _NullView implements TaskDetailsView {
  @override
  setViewModel(t) {}
  @override
  showError(String msg) {}
  @override
  showSuccess(String msg) {}
}
