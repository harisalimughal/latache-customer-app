import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/dashboard_overview.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_stats.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/widgets/task_skeletons.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/dashboard_service.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

Widget _host(Widget child, {HomeViewModel? home, TaskerViewModel? tasker}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => home ?? homeModel(homeDio()),
        ),
        ChangeNotifierProvider<TaskerViewModel>(
          create: (_) => tasker ?? taskerModel(homeDio()),
        ),
        ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
        ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
        ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
        // The header gates the balance on the session; this suite is about a
        // signed-in dashboard.
        ChangeNotifierProvider(create: (_) => memberSession(homeDio())),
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

  group('DashboardOverview', () {
    test('parses the documented payload', () {
      final DashboardOverview overview = DashboardOverview.fromJson(
        overviewBody,
      );

      expect(overview.customer.id, '12');
      expect(overview.customer.firstName, 'Sarah');
      expect(overview.customer.isActive, isTrue);

      expect(overview.wallet.availableBalance, 1245.5);
      expect(overview.wallet.currency.code, 'USD');
      expect(overview.wallet.balanceLabel, '\$1,245.50');

      expect(overview.metrics.activeTasks, 2);
      expect(overview.metrics.completedTasks, 12);
      expect(overview.metrics.favoriteTaskers, 9);
      expect(overview.metrics.averageRatingGiven, 4.8);
      expect(overview.metrics.taskCompletionPercent, 92.3);
      // The tile has no room for the decimal.
      expect(overview.metrics.completionPercentRounded, 92);
      expect(overview.metrics.isEmpty, isFalse);
    });

    test('flattens the next task, ids and all', () {
      final DashboardNextTask task = DashboardOverview.fromJson(
        overviewBody,
      ).nextTask!;

      expect(task.id, 'TK-2025-0234');
      expect(task.status, BookingStatus.confirmed);
      expect(task.service.name, 'Ceiling Fan Installation');
      // The service id arrives as a number here and a string elsewhere.
      expect(task.service.id, '1');
      expect(task.taskerName, 'Marcus Jensen');
      expect(task.taskerFirstName, 'Marcus');
      expect(task.taskerRating, 4.8);
      expect(task.paymentStatus, 'ready');
      expect(task.scheduledAt, DateTime(2026, 9, 12, 10, 0));
    });

    test('skips the recentBookings placeholder rather than guessing', () {
      // The documented sample sends `["sample-value"]` — a placeholder, not a
      // shape — so nothing is invented from it.
      final DashboardOverview overview = DashboardOverview.fromJson(
        overviewBody,
      );
      expect(overview.recentBookings, isEmpty);
    });

    test('parses recentBookings when they are actually bookings', () {
      final DashboardOverview overview = DashboardOverview.fromJson({
        ...overviewBody,
        'recentBookings': [bookingItem(id: '234')],
      });
      expect(overview.recentBookings.single.id, '234');
    });

    test('reads the monthly spend and totals it', () {
      final DashboardOverview overview = DashboardOverview.fromJson(
        overviewBody,
      );

      expect(overview.monthlySpend, hasLength(2));
      expect(overview.monthlySpend.last.label, 'Feb 2026');
      expect(overview.monthlySpend.last.amountLabel, '\$108.90');
      expect(overview.totalSpend, 108.9);
    });

    test('survives an empty payload', () {
      final DashboardOverview overview = DashboardOverview.fromJson(const {});

      expect(overview.customer.firstName, isEmpty);
      expect(overview.wallet.availableBalance, 0);
      expect(overview.metrics.isEmpty, isTrue);
      expect(overview.nextTask, isNull);
      expect(overview.monthlySpend, isEmpty);
    });

    test('a customer with nothing coming up has no next task', () {
      final DashboardOverview overview = DashboardOverview.fromJson({
        ...overviewBody,
        'nextTask': null,
      });
      expect(overview.nextTask, isNull);
    });
  });

  group('DashboardService', () {
    test('calls the endpoint and parses it', () async {
      final FakeDio dio = homeDio();
      final DashboardOverview overview = await DashboardService(dio).overview();

      expect(dio.gets.single.url, DASHBOARD_OVERVIEW);
      expect(overview.customer.firstName, 'Sarah');
    });

    test('turns a failure into an ApiError', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/dashboard/overview': FakeDio.notFound(
            '/api/dashboard/overview',
            status: 500,
          ),
        },
      );
      await expectLater(
        DashboardService(dio).overview(),
        throwsA(isA<ApiError>().having((e) => e.statusCode, 'status', 500)),
      );
    });
  });

  group('HomeViewModel', () {
    test('fetches the overview on load and reads the greeting from it',
        () async {
      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      final FakeDio dio = homeDio();
      final HomeViewModel model = homeModel(dio);
      await model.load();

      expect(dio.gets.map((g) => g.url), contains(DASHBOARD_OVERVIEW));
      // The backend's name wins over the one cached at sign-in.
      expect(model.userName, 'Sarah');
      expect(model.customer!.id, '12');
      expect(model.walletBalance, 1245.5);
      expect(model.walletBalanceLabel, '\$1,245.50');
      expect(model.nextTask!.id, 'TK-2025-0234');
      expect(model.monthlySpend, hasLength(2));
    });

    test('falls back to the cached name when the overview fails', () async {
      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      final FakeDio dio = homeDio();
      dio.stub(
        'api/dashboard/overview',
        FakeDio.notFound('/api/dashboard/overview', status: 500),
      );
      final HomeViewModel model = homeModel(dio);
      await model.load();

      expect(model.overview, isNull);
      expect(model.userName, 'Cached Name');
      // And nothing that has a local fallback is left blank.
      expect(model.walletBalance, isNull);
      expect(model.metrics, isNull);
      // The rest of the tab loaded regardless.
      expect(model.categories, isNotEmpty);
      expect(model.taskers, isNotEmpty);
    });

    test('treats an all-zero metrics block as no metrics at all', () async {
      final FakeDio dio = homeDio();
      dio.stub('api/dashboard/overview', {
        ...overviewBody,
        'metrics': {
          'activeTasks': 0,
          'completedTasks': 0,
          'favoriteTaskers': 0,
          'averageRatingGiven': 0,
          'taskCompletionPercent': 0,
        },
      });
      final HomeViewModel model = homeModel(dio);
      await model.load();

      // Indistinguishable from a missing block, so the derived figures win.
      expect(model.metrics, isNull);
      // The rest of the overview is still in force.
      expect(model.walletBalance, 1245.5);
    });
  });

  group('TaskStats.fromMetrics', () {
    test('maps each metric onto the tile that states it', () {
      final TaskStats stats = TaskStats.fromMetrics(
        DashboardOverview.fromJson(overviewBody).metrics,
      );

      // The tile is captioned "Active".
      expect(stats.totalBookings, 2);
      // The rating this customer has *given* — what the "/5.0" implies.
      expect(stats.averageRating, 4.8);
      expect(stats.completionRate, 92);
    });
  });

  group('the header waits rather than guessing', () {
    testWidgets('Home shimmers the greeting and the balance until it lands', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // A name was cached at sign-in and the wallet holds its own seeded
      // figure — neither should be shown as this account's.
      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      // The fake is held open, so the loading frame can actually be inspected
      // — it otherwise resolves before `pumpWidget` returns.
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 300);
      final HomeViewModel home = homeModel(dio);
      await tester.pumpWidget(_host(const HomeScreen(), home: home));
      await tester.pump();

      expect(home.overviewLoading, isTrue);
      expect(find.byType(GreetingSkeleton), findsOneWidget);
      expect(find.byType(BalanceCardSkeleton), findsOneWidget);
      expect(find.textContaining('Welcome back'), findsNothing);
      // The wallet's seeded 1245.50 must not stand in for a real balance.
      expect(find.textContaining('1,245.50'), findsNothing);
      expect(find.textContaining('Cached Name'), findsNothing);

      await tester.pump(const Duration(milliseconds: 400));
      await _settle(tester);

      // And once it answers, the real values replace the placeholders.
      expect(find.byType(GreetingSkeleton), findsNothing);
      expect(find.byType(BalanceCardSkeleton), findsNothing);
      expect(find.text('Welcome back, Sarah'), findsOneWidget);
      expect(find.text('\$1,245.50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a failed overview stops the shimmer rather than spinning', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'user_sign_in': 'Cached Name'});
      final FakeDio dio = homeDio();
      dio.stub(
        'api/dashboard/overview',
        FakeDio.notFound('/api/dashboard/overview', status: 500),
      );
      final HomeViewModel home = homeModel(dio);
      await tester.pumpWidget(_host(const HomeScreen(), home: home));
      await _settle(tester);

      expect(home.overviewLoading, isFalse);
      expect(find.byType(GreetingSkeleton), findsNothing);
      expect(find.byType(BalanceCardSkeleton), findsNothing);
      // The cached name is the honest fallback once the call has failed.
      expect(find.text('Welcome back, Cached Name'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tasks shimmers its figures until the metrics are known', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 300);
      await tester.pumpWidget(
        _host(
          const TaskerScreen(),
          home: homeModel(dio),
          tasker: taskerModel(dio),
        ),
      );
      await tester.pump();

      // The wallet balance is Home's, not this tab's: no card, no balance.
      expect(find.byType(BalanceCardSkeleton), findsNothing);
      expect(find.textContaining('1,245.50'), findsNothing);
      expect(find.byType(StatsRowSkeleton), findsOneWidget);
      // No derived tile is shown first either.
      expect(find.text('50%'), findsNothing);
      // Let the held responses land before the tree goes away.
      await tester.pump(const Duration(milliseconds: 400));
      await _settle(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('the dashboard tabs', () {
    testWidgets('Home greets by the API name and shows its balance', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(const HomeScreen()));
      await _settle(tester);

      expect(find.textContaining('Sarah'), findsOneWidget);
      expect(find.text('\$1,245.50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the balance card on Home has a View button for the Wallet tab', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final HomeViewModel home = homeModel(homeDio());
      final List<int> asked = [];
      home.tabGuard = (index) {
        asked.add(index);
        return false;
      };
      await tester.pumpWidget(_host(const HomeScreen(), home: home));
      await _settle(tester);

      expect(find.text('View'), findsOneWidget);
      await tester.tap(find.text('View'));
      await tester.pump();
      // The Wallet is the fourth tab.
      expect(asked, [3]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tasks no longer shows the wallet', (tester) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      await home.refreshOverview();
      await tester.pumpWidget(
        _host(const TaskerScreen(), home: home, tasker: taskerModel(dio)),
      );
      await _settle(tester);

      expect(find.text('Current Balance'), findsNothing);
      expect(find.textContaining('1,245.50'), findsNothing);
      expect(find.text('View'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tasks shows the reported metrics, not the derived ones', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      // What the dashboard shell does on launch, so both tabs have it.
      await home.refreshOverview();
      await tester.pumpWidget(
        _host(const TaskerScreen(), home: home, tasker: taskerModel(dio)),
      );
      await _settle(tester);

      // activeTasks: 2 — not the 3 the buckets would have derived.
      expect(find.text('2'), findsWidgets);
      // averageRatingGiven: 4.8 — the number the buckets could not report.
      expect(find.text('4.8'), findsOneWidget);
      // taskCompletionPercent: 92.3 — not the buckets' 50%.
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('50%'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tasks falls back to the derived tiles without the overview', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub(
        'api/dashboard/overview',
        FakeDio.notFound('/api/dashboard/overview', status: 500),
      );
      final HomeViewModel home = homeModel(dio);
      await home.refreshOverview();
      await tester.pumpWidget(
        _host(const TaskerScreen(), home: home, tasker: taskerModel(dio)),
      );
      await _settle(tester);

      // Booked (2) + ongoing (1), and one completed of two finished.
      expect(find.text('3'), findsWidgets);
      expect(find.text('50%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
