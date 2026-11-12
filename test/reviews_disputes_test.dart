import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Disputes/view/dispute_screen.dart';
import 'package:latache/Disputes/view/report_problem_screen.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/session.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/reviews_service.dart';
import 'package:latache/services/task_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/dispute_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/task_fixtures.dart';

Future<List<PickedPhoto>> _photo(_, _) async => [
  PickedPhoto(bytes: _png, filename: 'wiring.jpg', mimeType: 'image/jpeg'),
];

Widget _host(Widget child, FakeDio dio) => MultiProvider(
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
    home: child,
  ),
);

FakeDio _completedDio({List<Map<String, dynamic>> disputes = const []}) {
  final FakeDio dio = homeDio();
  dio.stub('api/bookings/234/timer', timerBody(status: 'stopped'));
  dio.stub('api/bookings/234', bookingItem(status: 'completed'));
  dio.stub('api/payments/bookings/234', paymentStateBody());
  dio.stub('api/reviews', givenReviewsBody(const []));
  dio.stub('api/disputes', disputesBody(disputes));
  return dio;
}

Widget _details(FakeDio dio) => TaskDetailsScreen(
  bookingId: '234',
  tasks: TaskService(dio),
  taskerApi: TaskerApiService(dio),
  realtime: RealtimeService.inert(),
  reviews: ReviewsService(dio),
  disputes: DisputesService(dio),
  uploads: UploadsService(dio),
  pickPhotos: _photo,
  showMapTiles: false,
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'the Reviews segment lists the reviews written, not seeded ones',
    () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/bookings',
        bookingsRoute(
          history: bookingsBody('history', [
            bookingItem(id: '301', status: 'completed', service: 'Plumbing'),
          ]),
        ),
      );
      final TaskerViewModel tasker = taskerModel(dio);
      await tasker.load();

      expect(tasker.reviews, hasLength(1));
      expect(tasker.reviews.single.taskerName, 'Omar Haddad');
      // Filled in from the booking it reviews.
      expect(tasker.reviews.single.service, 'Plumbing');
      expect(
        dio.gets.firstWhere((g) => g.url == 'api/reviews').query?['view'],
        'given',
      );
    },
  );

  test('the review for one booking is asked for by booking', () async {
    final FakeDio dio = homeDio();
    dio.stub(
      'api/reviews',
      givenReviewsBody([givenReviewItem(bookingId: '234')]),
    );
    final review = await ReviewsService(dio).forBooking('234');
    expect(review?.bookingId, '234');
    expect(dio.gets.single.query, containsPair('bookingId', 234));
    expect(dio.gets.single.query, containsPair('view', 'given'));
  });

  testWidgets('a finished job can be rated from its details', (tester) async {
    _tall(tester);
    final FakeDio dio = _completedDio();
    dio.postRoutes['api/reviews/bookings/234'] = givenReviewItem(
      bookingId: '234',
      rating: 4,
      comment: 'Neat work.',
      taskerName: 'Marcus Jensen',
    );

    await tester.pumpWidget(_host(_details(dio), dio));
    await _settle(tester);

    expect(find.text('Rate Marcus'), findsOneWidget);
    // The job is done and not yet reviewed: the review opens by itself.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('RATE THIS TASKER'), findsOneWidget);
    // Four aspects, each rated: 5, 4, 4, 3 average 4.
    final Finder fours = find.bySemanticsLabel('4 stars');
    expect(fours, findsNWidgets(4));
    await tester.tap(find.bySemanticsLabel('5 stars').at(0));
    await tester.tap(fours.at(1));
    await tester.tap(fours.at(2));
    await tester.tap(find.bySemanticsLabel('3 stars').at(3));
    await tester.pump();
    expect(find.text('4.0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Neat work.');
    await tester.tap(find.text('Submit review'));
    await _settle(tester);

    expect(dio.postBodies['api/reviews/bookings/234'], {
      'rating': 4,
      'comment': 'Neat work.',
    });
    expect(find.text('Your review'), findsOneWidget);
    expect(find.text('Neat work.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a problem is reported with photos and followed up', (
    tester,
  ) async {
    _tall(tester);
    final FakeDio dio = _completedDio();
    dio.postRoutes['api/uploads/single'] = {
      'secureUrl': 'https://example.test/wiring.jpg',
      'publicId': 'latache/booking-attachments/customer/12/wiring',
      'resourceType': 'image',
      'bytes': 8,
      'mimeType': 'image/jpeg',
      'originalFileName': 'wiring.jpg',
    };
    dio.postRoutes['api/bookings/234/disputes'] = {
      'id': 'dsp-1',
      'bookingId': '234',
      'status': 'open',
    };
    dio.stub('api/disputes/dsp-1', disputeItem());

    await tester.pumpWidget(_host(_details(dio), dio));
    await _settle(tester);

    await tester.ensureVisible(find.text('Report a problem'));
    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportProblemScreen), findsOneWidget);

    await tester.tap(find.text(DisputeCategory.poorQuality.label));
    await tester.enterText(
      find.byType(TextField),
      'The fan wobbles and the wiring was left exposed.',
    );
    await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose photos'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit report'));
    await tester.tap(find.text('Submit report'));
    await _settle(tester);

    final Map body = dio.postBodies['api/bookings/234/disputes'] as Map;
    expect(body['category'], 'poor_quality');
    expect(
      (body['attachments'] as List).single['secureUrl'],
      'https://example.test/wiring.jpg',
    );
    expect(
      dio.postHeaders['api/bookings/234/disputes']?['Idempotency-Key'],
      startsWith('dispute-'),
    );

    expect(find.byType(DisputeScreen), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a proposed settlement is accepted, and comments are sent', (
    tester,
  ) async {
    _tall(tester);
    final FakeDio dio = homeDio();
    dio.stub(
      'api/disputes/dsp-1',
      disputeItem(
        actions: const [
          'comment',
          'withdraw',
          'accept_proposal',
          'reject_proposal',
        ],
        proposal: proposalOutcome(),
      ),
    );
    dio.postRoutes['api/disputes/dsp-1/actions'] = (String url, dynamic data) {
      final String action = (data as Map)['action'] as String;
      return disputeItem(
        actions: const ['comment'],
        proposal: {
          ...proposalOutcome(
            status: action == 'accept_proposal' ? 'accepted' : 'proposed',
          ),
          'myResponse': action == 'accept_proposal' ? 'accept_proposal' : null,
        },
        comments: action == 'comment'
            ? [
                {
                  'id': 'c1',
                  'body': data['message'],
                  'author': {
                    'id': '12',
                    'role': 'customer',
                    'name': 'Sarah',
                    'isCurrentUser': true,
                  },
                  'createdAt': '2026-09-18T11:00:00.000Z',
                },
              ]
            : const [],
      );
    };

    await tester.pumpWidget(
      _host(
        DisputeScreen(
          disputeId: 'dsp-1',
          disputes: DisputesService(dio),
          uploads: UploadsService(dio),
          pickPhotos: _photo,
        ),
        dio,
      ),
    );
    await _settle(tester);

    expect(find.text('Proposed resolution: Partial refund'), findsOneWidget);
    expect(find.textContaining('Refund of \$40.00'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await _settle(tester);
    expect(dio.postBodies['api/disputes/dsp-1/actions'], {
      'action': 'accept_proposal',
      'resolutionId': 'res-1',
    });

    await tester.enterText(find.byType(TextField), 'Thanks for sorting this.');
    await tester.tap(find.byTooltip('Send comment'));
    await _settle(tester);
    expect(dio.postBodies['api/disputes/dsp-1/actions'], {
      'action': 'comment',
      'message': 'Thanks for sorting this.',
    });
    expect(find.text('Thanks for sorting this.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('an open dispute shows on the task, instead of Report', (
    tester,
  ) async {
    _tall(tester);
    final FakeDio dio = _completedDio(disputes: [disputeItem()]);
    await tester.pumpWidget(_host(_details(dio), dio));
    await _settle(tester);

    expect(find.text('Dispute: Poor quality work'), findsOneWidget);
    expect(find.text('Report a problem'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the Tasks tab lists written reviews', (tester) async {
    _tall(tester);
    final FakeDio dio = homeDio();
    await tester.pumpWidget(_host(const TaskerScreen(), dio));
    await _settle(tester);
    await tester.ensureVisible(find.text('Reviews'));
    await tester.tap(find.text('Reviews'));
    await _settle(tester);
    expect(find.text('Omar Haddad'), findsWidgets);
    expect(
      find.text('Turned up on time and left the place spotless.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets(
    'a resolved dispute shows the decision, its refund and its date',
    (tester) async {
      _tall(tester);
      final FakeDio dio = homeDio();
      dio.stub('api/disputes/dsp-1', {
        ...disputeItem(
          status: 'resolved',
          actions: const ['comment', 'appeal'],
          canRate: true,
          resolution: {
            'type': 'partial_refund',
            'refundAmount': 40,
            'currency': 'USD',
            'warningTarget': null,
            'summary': 'Half the service refunded for the exposed wiring.',
            'providerRefundStatus': 'succeeded',
            'appliedAt': '2026-09-19T10:00:00.000Z',
          },
        ),
        'resolvedAt': '2026-09-19T10:00:00.000Z',
      });

      await tester.pumpWidget(
        _host(
          DisputeScreen(
            disputeId: 'dsp-1',
            disputes: DisputesService(dio),
            uploads: UploadsService(dio),
            pickPhotos: _photo,
          ),
          dio,
        ),
      );
      await _settle(tester);

      expect(find.text('Resolved'), findsOneWidget);
      expect(find.text('Decision: Partial refund'), findsOneWidget);
      expect(find.textContaining('Refund of \$40.00'), findsOneWidget);
      expect(find.textContaining('Refund sent'), findsOneWidget);
      expect(find.textContaining('Decided on 19 Sep 2026'), findsOneWidget);
      expect(find.text('Appeal decision'), findsOneWidget);
      expect(find.textContaining('Reported 17 Sep 2026'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    },
  );

  test('a failed refund is told plainly; a refund in progress too', () {
    DisputeOutcome outcome(String status) => DisputeOutcome.read({
      'type': 'full_refund',
      'refundAmount': 80,
      'currency': 'USD',
      'providerRefundStatus': status,
    })!;
    expect(outcome('failed').refundStatus, 'failed');
    expect(outcome('pending').refundStatus, 'pending');
    expect(DisputeOutcome.read({'type': 'warning'})!.refundStatus, isEmpty);
  });

  testWidgets('a closed dispute is rated with a written comment', (
    tester,
  ) async {
    _tall(tester);
    final FakeDio dio = homeDio();
    dio.stub(
      'api/disputes/dsp-1',
      disputeItem(
        status: 'resolved',
        actions: const ['comment'],
        canRate: true,
      ),
    );
    dio.postRoutes['api/disputes/dsp-1/satisfaction'] = {'rating': 4};

    await tester.pumpWidget(
      _host(
        DisputeScreen(
          disputeId: 'dsp-1',
          disputes: DisputesService(dio),
          uploads: UploadsService(dio),
          pickPhotos: _photo,
        ),
        dio,
      ),
    );
    await _settle(tester);
    // No box until a star is picked.
    expect(find.text('Tell us more (optional)'), findsNothing);

    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Tell us more (optional)'),
      '  Quick and fair.  ',
    );
    await tester.pump();
    await tester.tap(find.text('Send rating'));
    await _settle(tester);

    expect(dio.postBodies['api/disputes/dsp-1/satisfaction'], {
      'rating': 4,
      'comment': 'Quick and fair.',
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });
}
