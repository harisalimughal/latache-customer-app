import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/available_taskers_screen.dart';
import 'package:latache/Home/view/booking_confirmed_screen.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/cost_estimate_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

const ServiceCategory _category = ServiceCategory(
  id: '2',
  label: 'Electrician',
  icon: Icons.bolt_rounded,
  slug: 'electrician',
);

const Tasker _tasker = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Electrician',
  title: 'Master Electrician',
  photoUrl: '',
  rating: 4.9,
  jobsDone: 234,
  reviewCount: 234,
  distanceKm: 2.3,
  hourlyRate: 45,
  isElite: true,
  eliteBadgeVisible: true,
  serviceSlug: 'ceiling-fan-installation',
  availability: 'Today 3:00 PM',
  experienceYears: 5,
  about: 'Licensed electrician with over 5 years of experience.',
  skills: ['Wiring', 'Fixtures', 'Emergency Repair', 'Installation'],
  certifications: ['Licensed Master Electrician', 'Background Verified'],
);

const UserLocation _location = UserLocation(
  label: 'Dubai Marina',
  address: 'Dubai Marina, Dubai',
  latitude: 25.0805,
  longitude: 55.1403,
);

final BookingDraft _draft = BookingDraft(
  tasker: _tasker,
  serviceName: 'Ceiling Fan Installation',
  date: DateTime(2025, 6, 2),
  timeSlot: '10:00 AM',
  address: '123 Main St, Apt 4B, Dubai',
  notes: 'The tap drips and the cabinet under the sink is damp.',
  apartmentSuite: '232',
);

/// The booking screens, each in the state the flow hands it.
Map<String, Widget> _screens(FakeDio dio) => {
  'available taskers': const AvailableTaskersScreen(category: _category),
  'tasker profile': const TaskerProfileScreen(
    tasker: _tasker,
    serviceName: 'Electrician',
  ),
  'booking schedule': BookingScheduleScreen(
    tasker: _tasker,
    serviceName: 'Electrician',
    taskerApi: TaskerApiService(dio),
  ),
  'cost estimate': CostEstimateScreen(model: _draftModel(dio)),
  'booking confirmed': BookingConfirmedScreen(
    confirmation: BookingConfirmation(
      taskId: '#TK-2025-0234',
      draft: _draft,
      totalPaid: 108.90,
    ),
  ),
};

/// A booking model entered straight on the payment step, wired to [dio] so
/// the quote and the saved cards are answered without a network.
BookingViewModel _draftModel(FakeDio dio) => BookingViewModel.forDraft(
  _draft,
  bookingApi: BookingApiService(dio),
);

/// A booking model on the schedule step, wired the same way.
BookingViewModel _scheduleModel(FakeDio dio) => BookingViewModel(
  tasker: _tasker,
  serviceName: 'Electrician',
  taskerApi: TaskerApiService(dio),
  bookingApi: BookingApiService(dio),
);

Widget _host(
  Widget child, {
  double textScale = 1.0,
  HomeViewModel? home,
  WalletViewModel? wallet,
  TaskerViewModel? tasker,
}) => MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => home ?? homeModel(homeDio()),
        ),
        // App-level in `main.dart`: the confirmation screen tells it about the
        // booking just made.
        ChangeNotifierProvider<TaskerViewModel>(
          create: (_) => tasker ?? taskerModel(homeDio()),
        ),
        ChangeNotifierProvider(create: (_) => wallet ?? walletModel(homeDio())),
        ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
        ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
    // Screens gate on the session; these suites are about signed-in
    // behaviour, so it is resolved as a member.
    ChangeNotifierProvider(create: (_) => memberSession(homeDio())),
      ],
      child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: child,
        ),
      ),
    );

/// Lets the deferred post-frame fetches run and the results land, so the
/// screen under test is past its skeleton before anything is asserted.
Future<void> _settleFetch(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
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
      testWidgets('${entry.key} @${scale}x lays out the booking flow', (
        tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final screen in _screens(homeDio()).entries) {
          await tester.pumpWidget(_host(screen.value, textScale: scale));
          await _settleFetch(tester);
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

  testWidgets('the results screen searches the tapped trade and lists it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    // The tapped trade is what the endpoint was asked for.
    final taskerCall = dio.gets.firstWhere((g) => g.url == 'api/taskers');
    expect(taskerCall.query!['serviceSlug'], 'electrician');
    expect(taskerCall.query!['sort'], 'nearest');
    expect(taskerCall.query!['radius'], 15);

    expect(home.categoryTaskers, hasLength(2));
    expect(find.text('2 taskers available near you'), findsOneWidget);
    expect(find.text('Marcus Jensen'), findsOneWidget);
    expect(find.text('View Profile'), findsWidgets);
    expect(find.text('Book Now'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sort chips re-run the search on the backend', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    // The chip strip scrolls, so bring the chip into view before tapping.
    await tester.ensureVisible(find.text('Elite Only'));
    await tester.pump();
    await tester.tap(find.text('Elite Only'));
    await _settleFetch(tester);

    final last = dio.gets.lastWhere((g) => g.url == 'api/taskers');
    expect(last.query!['isElite'], isTrue);
    expect(last.query!['sort'], 'rating_desc');
    expect(home.filter, TaskerFilter.eliteOnly);

    await tester.ensureVisible(find.text('Top Rated'));
    await tester.pump();
    await tester.tap(find.text('Top Rated'));
    await _settleFetch(tester);

    final rated = dio.gets.lastWhere((g) => g.url == 'api/taskers');
    expect(rated.query!['sort'], 'rating_desc');
    // Leaving Elite Only drops the flag rather than leaving it stuck on.
    expect(rated.query!.containsKey('isElite'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('applying filters sends them and lights the chip', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    expect(find.text('More Filters'), findsOneWidget);

    home.applyQuery(
      home.query.copyWith(minPrice: 20, maxPrice: 60, radiusKm: 25),
    );
    await _settleFetch(tester);

    final last = dio.gets.lastWhere((g) => g.url == 'api/taskers');
    expect(last.query!['minPrice'], 20);
    expect(last.query!['maxPrice'], 60);
    expect(last.query!['radius'], 25);

    expect(home.hasActiveFilters, isTrue);
    expect(home.activeFilterCount, 2);
    expect(find.text('Filters (2)'), findsOneWidget);
    expect(find.text('2 taskers match your filters'), findsOneWidget);

    // The chip clears everything in one tap.
    await tester.ensureVisible(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await _settleFetch(tester);

    expect(home.hasActiveFilters, isFalse);
    expect(find.text('More Filters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed search says so and shows an empty state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    dio.stub(
      'api/taskers',
      FakeDio.notFound('/api/taskers', status: 500),
    );
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    expect(home.categoryTaskers, isEmpty);
    expect(home.categoryLoading, isFalse);
    expect(
      find.text('No taskers are working in this area yet.'),
      findsOneWidget,
    );
    // Let the failure toast expire before the tree goes away.
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the profile fills itself in from the detail and review calls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(
        const TaskerProfileScreen(tasker: _tasker, serviceName: 'Electrician'),
        home: home,
      ),
    );
    await _settleFetch(tester);

    expect(
      dio.gets.map((g) => g.url),
      containsAll(<String>['api/taskers/42', 'api/taskers/42/reviews']),
    );

    // The detail call replaces the card's short bio and skills.
    expect(home.profileTasker!.about, 'Reliable professional.');
    expect(home.profileTasker!.skills, ['Electrical', 'Installation']);
    // The distance the search computed survives the merge.
    expect(home.profileTasker!.distanceKm, 2.3);

    // The heading quotes the endpoint's total, not the page size.
    expect(home.reviewCount, 37);
    expect(find.text('Reviews (37)'), findsOneWidget);
    expect(find.text('Excellent work.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hearting a tasker posts, and un-hearting deletes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio(favorites: {'items': [], 'totalItems': 0});
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    final Tasker marcus = home.categoryTaskers.first;
    expect(marcus.isFavorite, isFalse);

    await home.toggleFavorite(marcus);
    await tester.pump();
    expect(dio.posts, ['api/favorites/taskers/42']);
    expect(home.categoryTaskers.first.isFavorite, isTrue);

    await home.toggleFavorite(home.categoryTaskers.first);
    await tester.pump();
    expect(dio.deletes, ['api/favorites/taskers/42']);
    expect(home.categoryTaskers.first.isFavorite, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed heart flips back rather than lying', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio(favorites: {'items': [], 'totalItems': 0});
    dio.stub(
      'api/favorites/taskers/42',
      FakeDio.notFound('/api/favorites/taskers/42', status: 500),
    );
    final HomeViewModel home = homeModel(dio);
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await _settleFetch(tester);

    await home.toggleFavorite(home.categoryTaskers.first);
    await tester.pump();
    expect(home.categoryTaskers.first.isFavorite, isFalse);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the schedule screen offers the tasker\'s published slots', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    expect(
      dio.gets.single.url,
      'api/taskers/42/availability',
    );
    // The AM/PM labels the backend sent, not times parsed on the client, and
    // the whole window of each slot rather than only when it starts.
    expect(find.text('9:00 AM – 11:00 AM'), findsOneWidget);
    expect(find.text('11:00 AM – 1:00 PM'), findsOneWidget);
    expect(find.text('Times shown in Africa/Casablanca'), findsOneWidget);

    await tester.tap(find.text('9:00 AM – 11:00 AM'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tasker with no published calendar says so', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = FakeDio(
      routes: {
        'api/taskers/42/availability': {
          'taskerId': '42',
          'timezone': 'Africa/Casablanca',
          'days': [],
        },
      },
    );
    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    expect(find.textContaining('has not published any times'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('schedule screen asks for a day and a time, with no urgency', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(homeDio()),
        ),
      ),
    );
    await _settleFetch(tester);

    expect(find.text('Available Date'), findsOneWidget);
    expect(find.text('Available Time'), findsOneWidget);
    expect(find.text('Service Urgency'), findsNothing);
    expect(find.text('Emergency'), findsNothing);
    expect(find.text('Same Day'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('schedule screen gates the CTA until date and time are picked', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(homeDio()),
        ),
      ),
    );
    await _settleFetch(tester);

    // Tapping Continue with nothing chosen must not navigate.
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Schedule Your Task'), findsOneWidget);
    expect(find.text('Task Details'), findsNothing);
    expect(find.text('Review Your Booking'), findsNothing);
    // Let the "pick a date" toast expire so it does not outlive the test.
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('chat popup opens from the booking screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(homeDio()),
        ),
      ),
    );
    await _settleFetch(tester);

    await tester.tap(find.text('Hi, Your Tasker Marcus!'));
    await tester.pumpAndSettle();

    // Chat is scoped to a booking, and there is not one yet on this step — so
    // the sheet explains that rather than offering a composer with nowhere to
    // post.
    expect(find.text('Chat opens once you book'), findsOneWidget);
    expect(find.textContaining('as soon as this one is confirmed'),
        findsOneWidget);
    expect(find.text('Share a message'), findsNothing);

    await tester.tap(find.text('Back to booking'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule Your Task'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cost estimate derives every line from one estimate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    await tester.pumpWidget(_host(CostEstimateScreen(model: _draftModel(dio)))); 
    await _settleFetch(tester);

    // Entered directly on this step, the screen prices itself against the
    // quote endpoint rather than showing the local fallback.
    expect(dio.posts, contains('api/bookings/quote'));

    expect(find.text('Ceiling Fan Installation'), findsOneWidget);
    expect(find.text('June 02, 2025'), findsOneWidget);
    // What the customer wrote about the job, and the apartment, are on the
    // review.
    expect(
      find.text('The tap drips and the cabinet under the sink is damp.'),
      findsOneWidget,
    );
    expect(find.text('232'), findsOneWidget);
    // Every figure is the backend's, not the client's arithmetic.
    expect(find.text('\$45.00'), findsOneWidget);   // hourly rate
    expect(find.text('\$90.00'), findsOneWidget);   // service total
    expect(find.text('\$10.80'), findsOneWidget);   // platform fee
    expect(find.text('Tip'), findsNothing);         // tipping is not offered
    expect(find.text('\$5.00'), findsOneWidget);    // donation
    expect(find.text('\$115.80'), findsOneWidget);  // total
    expect(find.text('Send Booking Request · \$115.80'), findsOneWidget);
    // A 0% tax rate drops the row instead of printing a zero.
    expect(find.textContaining('Tax ('), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continue to payment prices the booking before it navigates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final HomeViewModel home = homeModel(dio);
    await home.setLocation(_location);

    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(dio),
          bookingApi: BookingApiService(dio),
        ),
        home: home,
      ),
    );
    await _settleFetch(tester);

    // Nothing picked yet, so nothing has been priced.
    expect(dio.posts, isEmpty);

    await tester.tap(find.text('9:00 AM – 11:00 AM'));
    await tester.pump(const Duration(milliseconds: 300));
    // Date and time first, then the job's details, then the price.
    await tester.tap(find.text('Continue'));
    await _settleFetch(tester);
    expect(find.text('Task Details'), findsOneWidget);
    await tester.tap(find.text('Continue Booking'));
    await _settleFetch(tester);

    // The quote went out with the slot's 24-hour start, not its caption.
    expect(dio.posts, contains('api/bookings/quote'));
    final Map<String, dynamic> body = Map<String, dynamic>.from(
      dio.postBodies['api/bookings/quote'] as Map,
    );
    expect(body['taskerId'], '42');
    expect(body['serviceSlug'], 'ceiling-fan-installation');
    expect(body['date'], availabilityDate);
    expect(body['time'], '09:00');

    // And only a priced booking moves on.
    expect(find.text('Review Your Booking'), findsOneWidget);
    // Every figure on it is the backend's.
    expect(find.text('\$115.80'), findsOneWidget);
    expect(find.text('Send Booking Request · \$115.80'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sending the request creates a pending booking, and pays nothing',
      (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    // POST routes are matched longest-prefix-first, so the quote keeps its own
    // answer while `api/bookings` takes the creation.
    dio.postRoutes['api/bookings/quote'] = quoteBody;
    dio.postRoutes['api/bookings'] = createdBookingBody;
    dio.stub('api/bookings/901', createdBookingBody);

    final WalletViewModel wallet = walletModel(dio);
    await wallet.load();
    final double before = wallet.balance;

    await tester.pumpWidget(
      _host(CostEstimateScreen(model: _draftModel(dio)), wallet: wallet),
    );
    await _settleFetch(tester);

    await tester.tap(find.text('Send Booking Request · \$115.80'));
    await tester.pumpAndSettle();

    // The request went to the bookings endpoint, carrying the moment the quote
    // was taken against and the source that will settle it later.
    expect(dio.posts, contains('api/bookings'));
    final Map<String, dynamic> body = Map<String, dynamic>.from(
      dio.postBodies['api/bookings'] as Map,
    );
    expect(body['taskerId'], '42');
    expect(body['date'], _draft.apiDate);
    expect(body['time'], _draft.apiTime);
    // No payment is chosen yet: the customer picks card, wallet or cash once
    // the tasker accepts.
    expect(body.containsKey('paymentSource'), isFalse);
    expect(body.containsKey('stripePaymentMethodId'), isFalse);
    // The endpoint rejects `slotId` outright ("property slotId should not
    // exist"); the slot travels as the date and time it resolved to.
    expect(body.containsKey('slotId'), isFalse);
    // The variant the quote priced, so the booking is for what was quoted.
    expect(body['serviceOptionId'], '7');
    expect(
      Map<String, dynamic>.from(body['location'] as Map)['label'],
      isNotEmpty,
    );
    // Retried on a flaky connection, this must not book the slot twice.
    expect(dio.postHeaders['api/bookings']!['Idempotency-Key'], isNotEmpty);

    // It is a request, not a booking: the tasker has not answered yet.
    expect(find.text('Request Sent!'), findsOneWidget);
    expect(find.text('Booking Confirmed!'), findsNothing);
    // And nothing to track until they do.
    expect(find.text('Track Task'), findsNothing);
    // Above all, no money moved.
    expect(wallet.balance, before);
    // Lets the success toast expire, so its timer does not outlive the tree.
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the request turns into a booking when the tasker accepts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    // What `GET /api/bookings/901` says the tasker has done.
    dio.stub('api/bookings/901', acceptedBookingBody);

    await tester.pumpWidget(
      _host(
        BookingConfirmedScreen(
          confirmation: BookingConfirmation(
            taskId: '#TK-2026-0901',
            bookingId: '901',
            draft: _draft,
            totalPaid: 115.80,
          ),
          bookingApi: BookingApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    // The screen asked, and re-read itself as booked.
    expect(dio.gets.map((g) => g.url), contains('api/bookings/901'));
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(find.text('Track Task'), findsOneWidget);
    expect(find.text('Withdraw request'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card booking the tasker accepts asks to be paid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    dio.stub('api/bookings/901', {
      ...acceptedBookingBody,
      'status': 'awaiting_payment',
    });

    await tester.pumpWidget(
      _host(
        BookingConfirmedScreen(
          confirmation: BookingConfirmation(
            taskId: '#TK-2026-0901',
            bookingId: '901',
            draft: _draft,
            totalPaid: 115.80,
          ),
          bookingApi: BookingApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    // Not booked yet: the tasker cannot set off until it is paid.
    expect(find.text('Accepted — Payment Due'), findsOneWidget);
    expect(find.text('Booking Confirmed!'), findsNothing);
    expect(find.text('Choose payment'), findsOneWidget);
    expect(find.text('Withdraw request'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Tasks tab hears about the booking just made', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    dio.stub('api/bookings/901', createdBookingBody);
    // The Tasks tab loaded before this booking existed: nothing next.
    final FakeDio tasksDio = homeDio();
    tasksDio.stub('api/bookings/next', const <String, dynamic>{});
    final TaskerViewModel tasker = taskerModel(tasksDio);
    await tasker.load();
    expect(tasker.reminder, isNull);

    // The request lands, and the next booking is now this one.
    tasksDio.stub('api/bookings/next', bookingItem(id: '901', status: 'pending'));
    await tester.pumpWidget(
      _host(
        BookingConfirmedScreen(
          confirmation: BookingConfirmation(
            taskId: '#TK-2026-0901',
            bookingId: '901',
            draft: _draft,
            totalPaid: 115.80,
          ),
          bookingApi: BookingApiService(dio),
        ),
        tasker: tasker,
      ),
    );
    await _settleFetch(tester);

    // "View in Tasks" used to open on the list from before this booking, and
    // the request only appeared after restarting the app.
    expect(tasker.reminder?.taskId, '901');
    expect(tasker.reminder?.stage, ReminderStage.awaitingAcceptance);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pending request can be withdrawn', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    dio.stub('api/bookings/901', createdBookingBody);

    await tester.pumpWidget(
      _host(
        BookingConfirmedScreen(
          confirmation: BookingConfirmation(
            taskId: '#TK-2026-0901',
            bookingId: '901',
            draft: _draft,
            totalPaid: 115.80,
          ),
          bookingApi: BookingApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    // Chatting the tasker is the first thing offered: it is what moves a
    // pending request along.
    expect(find.text('Message Marcus'), findsOneWidget);

    await tester.ensureVisible(find.text('Withdraw request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw request'));
    await tester.pumpAndSettle();
    // It asks before giving the slot back.
    expect(find.text('Withdraw this request?'), findsOneWidget);
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();

    expect(dio.posts, contains('api/bookings/901/cancel'));
    final Map<String, dynamic> body = Map<String, dynamic>.from(
      dio.postBodies['api/bookings/901/cancel'] as Map,
    );
    // The endpoint requires one, so one is always sent.
    expect(body['reason'], isNotEmpty);
    expect(find.text('Request Withdrawn'), findsWidgets);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed quote keeps the user on the details step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    dio.stub(
      'api/bookings/quote',
      FakeDio.notFound('/api/bookings/quote', status: 422),
    );
    // A booking needs somewhere to send the tasker before it can be priced.
    final HomeViewModel home = homeModel(dio);
    await home.setLocation(_location);

    await tester.pumpWidget(
      _host(
        BookingScheduleScreen(
          tasker: _tasker,
          serviceName: 'Electrician',
          taskerApi: TaskerApiService(dio),
          bookingApi: BookingApiService(dio),
        ),
        home: home,
      ),
    );
    await _settleFetch(tester);

    await tester.tap(find.text('9:00 AM – 11:00 AM'));
    await tester.pump(const Duration(milliseconds: 300));
    // Date and time first, then the job's details, then the price.
    await tester.tap(find.text('Continue'));
    await _settleFetch(tester);
    expect(find.text('Task Details'), findsOneWidget);
    await tester.tap(find.text('Continue Booking'));
    await _settleFetch(tester);

    // The quote was attempted and refused, so the flow stays put rather than
    // opening a Cost Estimate screen that cannot state a cost.
    expect(dio.posts, contains('api/bookings/quote'));
    expect(find.text('Task Details'), findsOneWidget);
    expect(find.text('Review Your Booking'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the estimate asks for no payment method', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final BookingViewModel model = _draftModel(dio);
    await tester.pumpWidget(_host(CostEstimateScreen(model: model)));
    await _settleFetch(tester);

    expect(find.text('Payment Method'), findsNothing);
    expect(find.text('Latache Wallet'), findsNothing);
    expect(find.textContaining('No payment now.', findRichText: true), findsOneWidget);
    // Nothing to choose, so nothing to fetch.
    expect(dio.gets.map((g) => g.url), isNot(contains('api/payments/methods')));
    expect(model.canSend, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a confirmed booking offers tracking, not payment', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    // Already paid (or cash chosen): nothing left to pay.
    dio.stub('api/bookings/901', acceptedBookingBody);

    await tester.pumpWidget(
      _host(
        BookingConfirmedScreen(
          confirmation: BookingConfirmation(
            taskId: '#TK-2026-0901',
            bookingId: '901',
            draft: _draft,
            totalPaid: 115.80,
          ),
          bookingApi: BookingApiService(dio),
        ),
      ),
    );
    await _settleFetch(tester);

    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(find.text('Choose payment'), findsNothing);
    expect(find.text('Track Task'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('with no quote from the backend there is no price at all', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    final Object quote = dio.routes['api/bookings/quote']!;
    // The pricing service cannot be reached.
    dio.routes['api/bookings/quote'] = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionError,
    );
    final BookingViewModel model = _draftModel(dio);
    await tester.pumpWidget(_host(CostEstimateScreen(model: model)));
    await _settleFetch(tester);

    // Nothing is worked out locally to stand in for it.
    expect(model.hasEstimate, isFalse);
    expect(model.canSend, isFalse);
    expect(
      find.text('We could not price this booking. Please try again.'),
      findsOneWidget,
    );
    // 45/hr for 2 hours plus 10% fee and 10% tax is what the old local
    // fallback would have invented.
    expect(find.text('\$108.90'), findsNothing);
    expect(find.textContaining('Send Booking Request ·'), findsNothing);
    expect(find.text('Send Booking Request'), findsOneWidget);

    // Trying again, with the service back, shows the backend's figures.
    dio.routes['api/bookings/quote'] = quote;
    await tester.tap(
      find.text('We could not price this booking. Please try again.'),
    );
    await _settleFetch(tester);

    expect(model.hasEstimate, isTrue);
    expect(find.text('\$115.80'), findsOneWidget);
    expect(find.text('Send Booking Request · \$115.80'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });
}
