import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view/saved_taskers_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/saved_tasker_widgets.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Profile/view/profile_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/core/session.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/favorites_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

/// `GET /api/favorites/taskers?page=1&limit=20`, exactly as documented.
const Map<String, dynamic> _documentedPage = {
  'page': 1,
  'limit': 20,
  'totalItems': 1,
  'totalPages': 1,
  'items': [
    {
      'id': 'fav_1001',
      'tasker': {
        'id': '42',
        'name': 'Marcus Johnson',
        'profilePicture':
            'https://res.cloudinary.com/demo/image/upload/v1/latache/tasker-profiles/tasker/42/profile.webp',
        'aboutMe':
            'Professional home service specialist with 6 years of experience.',
        'rating': 4.8,
        'reviewsCount': 126,
        'completedTasks': 318,
        'isElite': true,
        'location': {'city': 'Rawalpindi', 'area': 'Bahria Town'},
        'services': [
          {
            'id': '7',
            'name': 'Home Cleaning',
            'slug': 'home-cleaning',
            'icon': 'https://cdn.example.com/icons/cleaning.svg',
            'hourlyRate': 18,
          },
        ],
      },
      'createdAt': '2026-09-10T12:20:00.000Z',
    },
  ],
};

Map<String, dynamic> _favorite(String id, [String? name]) => {
  'id': 'fav_$id',
  'tasker': {
    'id': id,
    'name': name ?? 'Tasker $id',
    'profilePicture': '',
    'rating': 4.5,
    'reviewsCount': 10,
    'completedTasks': 20,
    'isElite': false,
    'location': {'city': 'Rawalpindi', 'area': 'Bahria Town'},
    'services': [
      {
        'id': '7',
        'name': 'Home Cleaning',
        'slug': 'home-cleaning',
        'hourlyRate': 18,
      },
    ],
  },
  'createdAt': '2026-09-10T12:20:00.000Z',
};

Map<String, dynamic> _page(
  List<Map<String, dynamic>> items, {
  int page = 1,
  int totalPages = 1,
  int? total,
}) => {
  'page': page,
  'limit': 100,
  'totalItems': total ?? items.length,
  'totalPages': totalPages,
  'items': items,
};

List<String> _ids(List<Tasker> taskers) => [for (final t in taskers) t.id];

int _favoriteReads(FakeDio dio) =>
    dio.gets.where((g) => g.url == FAVORITE_TASKERS).length;

Widget _host(
  Widget child, {
  required HomeViewModel home,
  required SessionViewModel session,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>.value(value: home),
    ChangeNotifierProvider<SessionViewModel>.value(value: session),
    ChangeNotifierProvider<TaskerViewModel>(
      create: (_) => taskerModel(homeDio()),
    ),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
  ],
  child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
);

/// Bounded pumps: the shell has continuous animations that never settle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('FavoritesService', () {
    test('reads everything the documented response carries', () async {
      final FakeDio dio = FakeDio(routes: {FAVORITE_TASKERS: _documentedPage});
      final PagedResponse<Tasker> page = await FavoritesService(
        dio,
      ).favorites();
      final Tasker marcus = page.items.single;

      expect(marcus.id, '42');
      expect(marcus.name, 'Marcus Johnson');
      expect(marcus.photoUrl, endsWith('/42/profile.webp'));
      expect(marcus.rating, 4.8);
      expect(marcus.reviewCount, 126);
      expect(marcus.jobsDone, 318);
      expect(marcus.location.displayName, 'Bahria Town, Rawalpindi');
      expect(marcus.profession, 'Home Cleaning');
      expect(marcus.isFavorite, isTrue);
      expect(page.totalItems, 1);
      expect(page.hasMore, isFalse);
    });

    test('prices a saved tasker from their service, not at zero', () async {
      // The payload has no `pricePerHour` and no searched-for slug — only the
      // services with their rates. The card used to print a zero rate.
      final FakeDio dio = FakeDio(routes: {FAVORITE_TASKERS: _documentedPage});
      final Tasker marcus = (await FavoritesService(
        dio,
      ).favorites()).items.single;

      expect(marcus.hourlyRate, 18);
      expect(marcus.rateLabel, contains('18'));
    });

    test('badges an elite saved tasker', () async {
      // `isElite` with no `eliteProfileBadgeVisible` to honour — which used to
      // hide the badge on every saved tasker.
      final FakeDio dio = FakeDio(routes: {FAVORITE_TASKERS: _documentedPage});
      final Tasker marcus = (await FavoritesService(
        dio,
      ).favorites()).items.single;

      expect(marcus.showsEliteBadge, isTrue);
    });

    test('an elite tasker the backend asks to hide stays unbadged', () {
      final Tasker hidden = Tasker.fromJson({
        'id': '1',
        'name': 'A B',
        'isElite': true,
        'eliteProfileBadgeVisible': false,
      });
      expect(hidden.showsEliteBadge, isFalse);
    });

    test('asks for the page and size it is given, within the limits', () async {
      final FakeDio dio = FakeDio(routes: {FAVORITE_TASKERS: _documentedPage});
      final FavoritesService service = FavoritesService(dio);

      await service.favorites(page: 3, limit: 20);
      expect(dio.gets.last.query, {'page': 3, 'limit': 20});

      // The endpoint takes page ≥ 1 and limit 1–100.
      await service.favorites(page: 0, limit: 500);
      expect(dio.gets.last.query, {'page': 1, 'limit': 100});
    });

    test('a favourite whose tasker is gone is left out', () async {
      final FakeDio dio = FakeDio(
        routes: {
          FAVORITE_TASKERS: _page([
            {'id': 'fav_dead', 'tasker': null},
            _favorite('42'),
          ]),
        },
      );
      final PagedResponse<Tasker> page = await FavoritesService(
        dio,
      ).favorites();
      expect(_ids(page.items), ['42']);
    });
  });

  group('HomeViewModel saved taskers', () {
    test('one request fills the hearts, the saved list and the count', () async {
      final FakeDio dio = homeDio(
        favorites: _page([_favorite('42', 'Marcus Jensen'), _favorite('50')]),
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();

      expect(_favoriteReads(dio), 1);
      expect(dio.gets.firstWhere((g) => g.url == FAVORITE_TASKERS).query, {
        'page': 1,
        'limit': FavoritesService.maxPageSize,
      });
      expect(_ids(home.savedTaskers), ['42', '50']);
      expect(home.savedTaskerCount, 2);
      // And the featured card for the same person is hearted.
      expect(home.taskers.firstWhere((t) => t.id == '42').isFavorite, isTrue);
    });

    test('unhearting keeps the row, with a way back', () async {
      final FakeDio dio = homeDio(
        favorites: _page([_favorite('42'), _favorite('50')]),
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();

      await home.toggleFavorite(home.savedTaskers.first);

      // Still listed — the undo — but no longer saved anywhere it counts.
      expect(_ids(home.savedTaskers), ['42', '50']);
      expect(home.savedTaskers.first.isFavorite, isFalse);
      expect(_ids(home.savedTaskersPreview), ['50']);
      expect(home.savedTaskerCount, 1);
      expect(home.taskers.firstWhere((t) => t.id == '42').isFavorite, isFalse);
      expect(dio.deletes, ['api/favorites/taskers/42']);

      await home.toggleFavorite(home.savedTaskers.first);
      expect(_ids(home.savedTaskersPreview), ['42', '50']);
      expect(home.savedTaskerCount, 2);
    });

    test('hearting someone new puts them at the top of the rail', () async {
      final FakeDio dio = homeDio(favorites: _page([_favorite('42')]));
      final HomeViewModel home = homeModel(dio);
      await home.load();

      await home.toggleFavorite(home.taskers.firstWhere((t) => t.id == '43'));

      expect(home.savedTaskersPreview.first.id, '43');
      expect(home.savedTaskerCount, 2);
      // The set later pages are stamped from. A precedence slip once added the
      // id and removed it again in the same expression.
      expect(home.isFavorite('43'), isTrue);
    });

    test('a save the server refuses is taken back off the list', () async {
      final FakeDio dio = homeDio(favorites: _page([_favorite('42')]));
      dio.postRoutes['api/favorites/taskers/43'] = FakeDio.notFound(
        'api/favorites/taskers/43',
        status: 500,
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();

      await home.toggleFavorite(home.taskers.firstWhere((t) => t.id == '43'));

      expect(_ids(home.savedTaskersPreview), ['42']);
      expect(home.savedTaskerCount, 1);
      expect(home.taskers.firstWhere((t) => t.id == '43').isFavorite, isFalse);
    });

    test('scrolling on pages in the rest, once each', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        FAVORITE_TASKERS,
        (Map<String, dynamic>? query) => '${query?['page']}' == '2'
            // Saving someone in between shifts rows down a place, so the second
            // page can repeat the first one's last row.
            ? _page(
                [_favorite('50'), _favorite('51')],
                page: 2,
                totalPages: 2,
                total: 3,
              )
            : _page(
                [_favorite('42'), _favorite('50')],
                totalPages: 2,
                total: 3,
              ),
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();
      expect(home.savedHasMore, isTrue);

      await home.loadMoreSavedTaskers();

      expect(_ids(home.savedTaskers), ['42', '50', '51']);
      expect(dio.gets.last.query!['page'], 2);
      expect(home.savedHasMore, isFalse);
      expect(home.isFavorite('51'), isTrue);

      // Nothing left, so nothing is asked for.
      await home.loadMoreSavedTaskers();
      expect(_favoriteReads(dio), 2);
    });

    test('re-reading drops the rows unhearted since the last read', () async {
      final FakeDio dio = homeDio(
        favorites: _page([_favorite('42'), _favorite('50')]),
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();
      await home.toggleFavorite(home.savedTaskers.first);

      dio.stub(FAVORITE_TASKERS, _page([_favorite('50')]));
      await home.refreshSavedTaskers();

      expect(_ids(home.savedTaskers), ['50']);
      expect(home.savedTaskerCount, 1);
    });

    test('a failed re-read keeps the list that was already there', () async {
      final FakeDio dio = homeDio(favorites: _page([_favorite('42')]));
      final HomeViewModel home = homeModel(dio);
      await home.load();

      dio.stub(
        FAVORITE_TASKERS,
        FakeDio.notFound(FAVORITE_TASKERS, status: 500),
      );
      await home.refreshSavedTaskers();

      expect(_ids(home.savedTaskers), ['42']);
      expect(home.savedFailed, isTrue);
    });

    test('a guest has none, and asks for none', () async {
      final FakeDio dio = homeDio(favorites: _page([_favorite('42')]));
      final HomeViewModel home = homeModel(dio)..readsAccount = false;
      await home.load();

      expect(_favoriteReads(dio), 0);
      expect(home.savedTaskers, isEmpty);
      expect(home.savedTaskerCount, 0);
      expect(home.savedLoaded, isTrue);
    });
  });

  group('the Saved Taskers screen', () {
    testWidgets('lists what the account saved, with its detail', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(favorites: _documentedPage);
      final HomeViewModel home = homeModel(dio);
      await tester.pumpWidget(
        _host(
          const SavedTaskersScreen(),
          home: home,
          session: memberSession(dio),
        ),
      );
      await _settle(tester);

      expect(find.text('1 favourite tasker'), findsOneWidget);
      expect(find.text('Marcus Johnson'), findsOneWidget);
      expect(find.byType(EliteBadge), findsOneWidget);
      expect(find.text('Home Cleaning'), findsOneWidget);
      expect(find.text('Bahria Town, Rawalpindi'), findsOneWidget);
      expect(find.text('4.8 (126)'), findsOneWidget);
      expect(find.text('318 tasks done'), findsOneWidget);
      expect(find.text('View Profile'), findsOneWidget);
      expect(find.text('Book Again'), findsOneWidget);
      // Opening the screen reads the list afresh.
      expect(_favoriteReads(dio), 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unsaving leaves the card with an undo', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(favorites: _documentedPage);
      final HomeViewModel home = homeModel(dio);
      await tester.pumpWidget(
        _host(
          const SavedTaskersScreen(),
          home: home,
          session: memberSession(dio),
        ),
      );
      await _settle(tester);

      await tester.tap(find.byType(SavedHeartButton));
      await _settle(tester);

      expect(find.text('Marcus removed from favourites'), findsOneWidget);
      expect(find.text('Marcus Johnson'), findsOneWidget);
      expect(find.text('Book Again'), findsNothing);
      expect(find.text('0 favourite taskers'), findsOneWidget);
      expect(dio.deletes, ['api/favorites/taskers/42']);

      await tester.tap(find.text('Undo'));
      await _settle(tester);

      expect(find.text('Book Again'), findsOneWidget);
      expect(find.text('1 favourite tasker'), findsOneWidget);
      expect(dio.posts, contains('api/favorites/taskers/42'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('nothing saved says how to start, and where', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(favorites: _page(const []));
      await tester.pumpWidget(
        _host(
          const SavedTaskersScreen(),
          home: homeModel(dio),
          session: memberSession(dio),
        ),
      );
      await _settle(tester);

      expect(find.text('No favourite taskers yet'), findsOneWidget);
      expect(find.text('Find a Tasker'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a failed first read offers a retry that works', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub(
        FAVORITE_TASKERS,
        FakeDio.notFound(FAVORITE_TASKERS, status: 500),
      );
      await tester.pumpWidget(
        _host(
          const SavedTaskersScreen(),
          home: homeModel(dio),
          session: memberSession(dio),
        ),
      );
      await _settle(tester);

      expect(find.textContaining("couldn't load"), findsOneWidget);

      dio.stub(FAVORITE_TASKERS, _documentedPage);
      await tester.tap(find.text('Try Again'));
      await _settle(tester);

      expect(find.text('Marcus Johnson'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('where saved taskers appear', () {
    testWidgets('Home shows a member their saved taskers', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(
        favorites: _page([_favorite('42', 'Marcus Jensen'), _favorite('50')]),
      );
      await tester.pumpWidget(
        _host(
          const HomeScreen(),
          home: homeModel(dio),
          session: memberSession(dio),
        ),
      );
      await _settle(tester);

      expect(find.text('Favourite Taskers'), findsOneWidget);
      expect(find.byType(SavedTaskerRailCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('the rail steps aside while searching', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(favorites: _page([_favorite('50')]));
      final HomeViewModel home = homeModel(dio);
      await tester.pumpWidget(
        _host(const HomeScreen(), home: home, session: memberSession(dio)),
      );
      await _settle(tester);
      expect(find.text('Favourite Taskers'), findsOneWidget);

      home.setSearchQuery('marcus');
      await _settle(tester);

      expect(find.text('Favourite Taskers'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a guest sees no rail', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(favorites: _page([_favorite('50')]));
      await tester.pumpWidget(
        _host(
          const HomeScreen(),
          home: homeModel(dio),
          session: guestSession(dio),
        ),
      );
      await _settle(tester);

      expect(find.text('Favourite Taskers'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Profile has a Saved Taskers row with the count', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio(
        favorites: _page([_favorite('42'), _favorite('50')]),
      );
      final HomeViewModel home = homeModel(dio);
      await home.load();
      await tester.pumpWidget(
        _host(const ProfileScreen(), home: home, session: memberSession(dio)),
      );
      await _settle(tester);

      expect(find.text('Favourite Taskers'), findsOneWidget);
      expect(find.text('2 favourites'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
