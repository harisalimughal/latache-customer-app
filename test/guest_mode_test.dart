import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/dashboard_screen.dart';
import 'package:latache/Home/widgets/dashboard_header.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/session.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/core/sign_in_gate.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/guest_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

/// Every view model shares one [FakeDio], so a test can assert on which
/// endpoints the whole shell did and did not reach.
Widget _host(Widget child, {required SessionViewModel session, FakeDio? dio}) {
  final FakeDio shared = dio ?? homeDio();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SessionViewModel>.value(value: session),
      ChangeNotifierProvider(create: (_) => homeModel(shared)),
      ChangeNotifierProvider(create: (_) => TaskerViewModel()),
      ChangeNotifierProvider(create: (_) => walletModel(shared)),
      ChangeNotifierProvider(create: (_) => profileModel(shared)),
      ChangeNotifierProvider(create: (_) => chatModel(shared)),
    ],
    child: MaterialApp(home: child),
  );
}

const Tasker _marcus = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Cleaner',
  photoUrl: '',
  rating: 4.8,
  jobsDone: 52,
  distanceKm: 2,
  hourlyRate: 45,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('GuestSession', () {
    test('reads the documented response', () {
      final GuestSession session = GuestSession.fromJson(guestTokenBody());

      expect(session.guestId, 'guest_5f3d9a2b1c4e0f6a8b7d2c1e');
      expect(session.token, 'guest-opaque-token');
      expect(session.isUsable, isTrue);
      expect(session.isExpired, isFalse);
      expect(session.isLive, isTrue);
    });

    test('a token with no expiry is not treated as expired', () {
      // "No known expiry" and "expired" are different things; throwing away a
      // usable token because a field was absent would mint a new one on every
      // launch.
      final GuestSession session = GuestSession.fromJson(
        guestTokenBody()..remove('expiresAt'),
      );
      expect(session.expiresAt, isNull);
      expect(session.isLive, isTrue);
    });

    test('an expired token is not live', () {
      final GuestSession session = GuestSession.fromJson(
        guestTokenBody(expiresAt: '2020-01-01T00:00:00.000Z'),
      );
      expect(session.isExpired, isTrue);
      expect(session.isLive, isFalse);
    });

    test('a token about to expire is renewed early', () {
      // A minute of slack for clock skew, so the app renews just before the
      // backend starts refusing rather than just after.
      final String soon = DateTime.now()
          .add(const Duration(seconds: 20))
          .toUtc()
          .toIso8601String();
      expect(
        GuestSession.fromJson(guestTokenBody(expiresAt: soon)).isLive,
        isFalse,
      );
    });

    test('a response with no token is not a session', () {
      expect(
        GuestSession.fromJson(guestTokenBody(token: '')).isUsable,
        isFalse,
      );
    });
  });

  group('GuestService', () {
    test('mints a token and sends the device id', () async {
      final FakeDio dio = homeDio();
      final GuestSession session = await GuestService(
        dio,
      ).token(deviceId: 'device-1');

      expect(dio.posts.single, GUEST_TOKEN);
      expect(dio.postBodies[GUEST_TOKEN], {'deviceId': 'device-1'});
      expect(session.token, 'guest-opaque-token');
    });

    test('the device id is omitted rather than sent empty', () async {
      final FakeDio dio = homeDio();
      await GuestService(dio).token();
      expect(dio.postBodies[GUEST_TOKEN], <String, dynamic>{});
    });

    test('a tokenless response fails rather than being stored', () async {
      // Storing it would leave every later call 401-ing with no explanation.
      final FakeDio dio = homeDio();
      dio.postRoutes[GUEST_TOKEN] = guestTokenBody(token: '');

      await expectLater(
        GuestService(dio).token(),
        throwsA(isA<ApiError>()),
      );
    });

    test('reads the enveloped shape as well as the bare one', () async {
      final FakeDio dio = homeDio();
      dio.postRoutes[GUEST_TOKEN] = {'data': guestTokenBody()};

      final GuestSession session = await GuestService(dio).token();
      expect(session.token, 'guest-opaque-token');
    });
  });

  group('SessionViewModel', () {
    test('starting as a guest stores the token where every service reads it',
        () async {
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);

      expect(await session.startAsGuest(), isTrue);

      expect(session.isGuest, isTrue);
      expect(session.isMember, isFalse);
      expect(session.guestId, 'guest_5f3d9a2b1c4e0f6a8b7d2c1e');
      // The bearer slot every authenticated call already uses — which is what
      // lets a guest browse without a single service knowing guests exist.
      expect(await SharedPrefs().getAccessCode(), 'guest-opaque-token');
      expect(await SharedPrefs().getIsGuest(), isTrue);
    });

    test('a live stored token is reused rather than re-minted', () async {
      final FakeDio dio = homeDio();
      await guestSession(dio).startAsGuest();
      expect(dio.posts.where((p) => p == GUEST_TOKEN), hasLength(1));

      // A second launch. Minting again would leave the backend with a guest
      // per app open.
      await guestSession(dio).startAsGuest();
      expect(dio.posts.where((p) => p == GUEST_TOKEN), hasLength(1));
    });

    test('an expired stored token is replaced', () async {
      SharedPreferences.setMockInitialValues({
        'access_code': 'stale',
        'is_guest': true,
        'guest_id': 'guest_old',
        'guest_expires_at': '2020-01-01T00:00:00.000Z',
      });
      final FakeDio dio = homeDio();

      expect(await guestSession(dio).startAsGuest(), isTrue);

      expect(dio.posts, contains(GUEST_TOKEN));
      expect(await SharedPrefs().getAccessCode(), 'guest-opaque-token');
    });

    test('a failed mint reports it rather than pretending to browse', () async {
      // Every call the dashboard makes would 401, so the caller sends the user
      // to sign in instead.
      final FakeDio dio = homeDio();
      dio.postRoutes[GUEST_TOKEN] = FakeDio.notFound(GUEST_TOKEN, status: 500);
      final SessionViewModel session = guestSession(dio);

      expect(await session.startAsGuest(), isFalse);
      expect(session.isGuest, isFalse);
      expect(session.isResolved, isFalse);
    });

    test('signing in clears the guest record', () async {
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.startAsGuest();

      await session.signedIn();

      expect(session.isMember, isTrue);
      expect(session.guestId, isEmpty);
      // A lingering flag would have the gates locking a signed-in user out of
      // their own account.
      expect(await SharedPrefs().getIsGuest(), isFalse);
    });

    test('signing out returns to browsing rather than dead-ending', () async {
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.signedIn();

      expect(await session.signedOut(), isTrue);
      expect(session.isGuest, isTrue);
    });
  });

  group('what a guest may do', () {
    test('browsing is open, everything owned by a person is not', () {
      final SessionViewModel guest = guestSession(homeDio());

      expect(guest.canBrowse, isTrue);
      expect(guest.canBook, isFalse);
      expect(guest.canMessage, isFalse);
      expect(guest.canUseWallet, isFalse);
      expect(guest.canViewTasks, isFalse);
      expect(guest.canManageAccount, isFalse);
      expect(guest.canSaveFavourites, isFalse);
    });

    test('a member may do all of it', () async {
      final SessionViewModel member = guestSession(homeDio());
      await member.signedIn();

      expect(member.canBrowse, isTrue);
      expect(member.canBook, isTrue);
      expect(member.canMessage, isTrue);
      expect(member.canUseWallet, isTrue);
      expect(member.canViewTasks, isTrue);
      expect(member.canManageAccount, isTrue);
      expect(member.canSaveFavourites, isTrue);
    });
  });

  group('SignInGate', () {
    testWidgets('a guest tapping Book Now is asked to sign in', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.startAsGuest();

      await tester.pumpWidget(
        _host(
          const TaskerProfileScreen(tasker: _marcus, serviceName: 'Cleaning'),
          session: session,
          dio: dio,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Book Now'));
      await tester.pumpAndSettle();

      // Asked, not silently blocked — and told what for.
      expect(find.text('Sign in to book a tasker'), findsOneWidget);
      expect(find.text('Keep browsing'), findsOneWidget);
      // The booking screen is not behind the sheet.
      expect(find.text('Select Date & Time'), findsNothing);
    });

    testWidgets('a member goes straight through', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.signedIn();

      await tester.pumpWidget(
        _host(
          const TaskerProfileScreen(tasker: _marcus, serviceName: 'Cleaning'),
          session: session,
          dio: dio,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Book Now'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to book a tasker'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('require() lets a member act and stops a guest', (tester) async {
      final SessionViewModel guest = guestSession(homeDio());
      late BuildContext ctx;

      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
          session: guest,
        ),
      );

      final Future<bool> allowed = SignInGate.require(ctx, reason: 'test this');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep browsing'));
      await tester.pumpAndSettle();

      expect(await allowed, isFalse);
    });
  });

  group('a guest is never left loading', () {
    test('the overview resolves rather than shimmering forever', () async {
      // Skipping a call is not the same as a call being in flight. The header
      // and the stat tiles shimmer on `overviewLoading`, so a guest — whose
      // overview is deliberately never fetched — would spin for good.
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      home.readsAccount = false;

      await home.load();

      expect(home.overviewLoading, isFalse);
      expect(home.overview, isNull);
      expect(dio.gets.map((g) => g.url), isNot(contains(DASHBOARD_OVERVIEW)));
    });

    test('a member still waits for the real figures', () async {
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);

      expect(home.overviewLoading, isTrue);
      await home.load();

      expect(home.overviewLoading, isFalse);
      expect(home.overview, isNotNull);
    });

    testWidgets('a guest sees no balance and a greeting that reads', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'service_location': const UserLocation(
          label: 'Dubai Marina',
          address: 'Dubai Marina, Dubai',
        ).encode(),
      });
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.startAsGuest();

      await tester.pumpWidget(_host(
        const DashboardScreen(),
        session: session,
        dio: dio,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Not "Welcome back, " with nothing after it.
      expect(find.textContaining('Welcome back,'), findsNothing);
      expect(find.text('Welcome to Latache'), findsWidgets);
      // And no $0.00 card, which would read as an empty account rather than
      // no account.
      expect(find.byType(BalanceCard), findsNothing);
      expect(find.byType(BalanceCardSkeleton), findsNothing);
    });
  });

  group('the dashboard reacts to signing in', () {
    testWidgets('a guest fires no account calls', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // A location is already stored, so the mandatory first-run picker stays
      // shut and this test is about the calls rather than the sheet.
      SharedPreferences.setMockInitialValues({
        'service_location': const UserLocation(
          label: 'Dubai Marina',
          address: 'Dubai Marina, Dubai',
          latitude: 25.08,
          longitude: 55.14,
        ).encode(),
      });
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.startAsGuest();

      await tester.pumpWidget(_host(
        const DashboardScreen(),
        session: session,
        dio: dio,
      ));
      // Bounded pumps rather than `pumpAndSettle`: the shell has continuous
      // animations (shimmer, the nav bar) that never come to rest.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // The account endpoints belong to a person. A guest firing them would be
      // asking for 401s covering data no screen of theirs can reach — and the
      // catalogue, which is the point of a guest session, still loads.
      final List<String> called = dio.gets.map((g) => g.url).toList();
      expect(called, isNot(contains(AUTH_ME)));
      expect(called, isNot(contains(WALLET)));
      expect(called, isNot(contains(DASHBOARD_OVERVIEW)));
      expect(called, isNot(contains(FAVORITE_TASKERS)));
      expect(called, isNot(contains(ADDRESSES)));
      expect(called, contains(SERVICES));
    });

    testWidgets('signing in loads the account without a new dashboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'service_location': const UserLocation(
          label: 'Dubai Marina',
          address: 'Dubai Marina, Dubai',
          latitude: 25.08,
          longitude: 55.14,
        ).encode(),
      });
      final FakeDio dio = homeDio();
      final SessionViewModel session = guestSession(dio);
      await session.startAsGuest();

      await tester.pumpWidget(_host(
        const DashboardScreen(),
        session: session,
        dio: dio,
      ));
      // Bounded pumps rather than `pumpAndSettle`: the shell has continuous
      // animations (shimmer, the nav bar) that never come to rest.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Login pops back to this same dashboard rather than building another —
      // two `PersistentTabView`s share the nav bar package's ScaffoldState key
      // and Flutter rejects the duplicate. So the shell has to notice the
      // session changing under it.
      await session.signedIn();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final List<String> called = dio.gets.map((g) => g.url).toList();
      expect(called, contains(DASHBOARD_OVERVIEW));
      expect(called, contains(AUTH_ME));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
