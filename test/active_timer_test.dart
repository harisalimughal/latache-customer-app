// The floating timer: while a job's clock runs, a card stays over every screen
// and takes the customer back to it, stepping aside on the job's own screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/active_timer_overlay.dart';
import 'package:latache/core/active_timer_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/session.dart';
import 'package:latache/locator.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/services/task_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/task_fixtures.dart';

Map<String, dynamic> _job({
  String timer = 'running',
  String status = 'in_progress',
  String id = '236',
  String service = 'Cleaning',
  String tasker = 'Sarah Thompson',
}) {
  final Map<String, dynamic> item = bookingItem(
    id: id,
    status: status,
    service: service,
    taskerName: tasker,
    taskerId: '44',
  );
  item['timing'] = {...Map<String, dynamic>.from(item['timing'] as Map), 'timerStatus': timer};
  return item;
}

ActiveTimerViewModel _model(List<Map<String, dynamic>> jobs, {String timerStatus = 'running', int elapsed = 3725}) {
  final FakeDio dio = FakeDio(
    routes: {
      'api/bookings': bookingsBody('ongoing', jobs),
      'api/bookings/236/timer': timerBody(status: timerStatus, elapsedSeconds: elapsed),
    },
  );
  return ActiveTimerViewModel(bookings: BookingsService(dio), tasks: TaskService(dio));
}

void main() {
  group('which job is shown', () {
    test('a job in progress with its clock running', () async {
      final ActiveTimerViewModel model = _model([_job()]);
      await model.refresh();

      expect(model.current?.bookingId, '236');
      expect(model.current?.serviceName, 'Cleaning');
      expect(model.current?.taskerName, 'Sarah Thompson');
      expect(model.current?.timer.isRunning, isTrue);
      expect(model.visible, isTrue);
    });

    test('a paused clock is still shown, as paused', () async {
      final ActiveTimerViewModel model = _model([_job(timer: 'paused')], timerStatus: 'paused');
      await model.refresh();

      expect(model.current?.timer.isPaused, isTrue);
    });

    test('nothing is shown when no clock is running', () async {
      for (final String timer in ['not_started', 'stopped']) {
        final ActiveTimerViewModel model = _model([_job(timer: timer)]);
        await model.refresh();
        expect(model.current, isNull, reason: timer);
      }
      final ActiveTimerViewModel none = _model([]);
      await none.refresh();
      expect(none.current, isNull);
    });

    test('it steps aside on the job\'s own screen, and comes back after', () async {
      final ActiveTimerViewModel model = _model([_job()]);
      await model.refresh();

      model.setViewing('236');
      expect(model.visible, isFalse);
      model.setViewing('999');
      expect(model.visible, isTrue, reason: 'another job\'s screen is no reason to hide it');
      model.setViewing(null);
      expect(model.visible, isTrue);
    });

    test('signing out clears it', () async {
      final ActiveTimerViewModel model = _model([_job()]);
      await model.refresh();
      model.clear();
      expect(model.current, isNull);
    });
  });

  group('the floating card', () {
    Future<ActiveTimerViewModel> pump(WidgetTester tester, {String timerStatus = 'running'}) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final ActiveTimerViewModel model = _model([_job(timer: timerStatus)], timerStatus: timerStatus);
      await tester.pumpWidget(
        ChangeNotifierProvider<ActiveTimerViewModel>.value(
          value: model,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            builder: (_, child) => ActiveTimerOverlay(
              animate: false,
              pollEvery: const Duration(hours: 1),
              child: child!,
            ),
            home: const Scaffold(body: Center(child: Text('Home screen'))),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return model;
    }

    testWidgets('floats over the screen with the job and the clock counting', (tester) async {
      await pump(tester);

      expect(find.text('Home screen'), findsOneWidget);
      expect(find.text('TIMER RUNNING'), findsOneWidget);
      expect(find.text('Cleaning · Sarah'), findsOneWidget);
      // 3725 seconds: 1h 2m 5s, and counting.
      expect(find.byKey(const ValueKey('active-timer-clock')), findsOneWidget);
      expect(find.textContaining('1:02:0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('says so when the clock is paused', (tester) async {
      await pump(tester, timerStatus: 'paused');
      expect(find.text('TIMER PAUSED'), findsOneWidget);
    });

    testWidgets('is gone on the job\'s own screen, and back when the customer leaves it', (tester) async {
      final ActiveTimerViewModel model = await pump(tester);
      expect(tester.getRect(find.byType(ActiveTimerCard)).bottom, lessThan(800));

      model.setViewing('236');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // Not tappable, and out of sight.
      expect(tester.widget<IgnorePointer>(find.ancestor(of: find.byType(ActiveTimerCard), matching: find.byType(IgnorePointer)).first).ignoring, isTrue);

      model.setViewing(null);
      await tester.pump();
      expect(tester.widget<IgnorePointer>(find.ancestor(of: find.byType(ActiveTimerCard), matching: find.byType(IgnorePointer)).first).ignoring, isFalse);
    });

    testWidgets('can be dragged out of the way', (tester) async {
      await pump(tester);
      final double before = tester.getRect(find.byType(ActiveTimerCard)).top;

      await tester.drag(find.byType(ActiveTimerCard), const Offset(0, -120));
      await tester.pump();

      expect(tester.getRect(find.byType(ActiveTimerCard)).top, lessThan(before - 80), reason: 'it follows the finger, less the touch slop');
    });
  });

  group('opening the job', () {
    test('the root navigator is reachable from the floating card, without a context', () {
      // Registered the way the app does it.
      try {
        setupLocator();
      } catch (_) {
        // Already set up by another test in this run.
      }
      // No navigator is attached in a unit test, but the lookup itself must work:
      // it failed on a device because the service was imported under another
      // spelling than the one it is registered with.
      expect(() => rootNavigator, returnsNormally);
      expect(rootNavigator, isNull);
    });
  });

  group('signing in', () {
    testWidgets('the card appears as soon as the customer is signed in, not on the next beat', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings': bookingsBody('ongoing', [_job()]),
          'api/bookings/236/timer': timerBody(),
        },
      );
      final ActiveTimerViewModel model = ActiveTimerViewModel(bookings: BookingsService(dio), tasks: TaskService(dio));
      // The splash has not decided yet: not a member.
      final SessionViewModel session = guestSession(dio);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ActiveTimerViewModel>.value(value: model),
            ChangeNotifierProvider<SessionViewModel>.value(value: session),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            builder: (_, child) => ActiveTimerOverlay(
              animate: false,
              pollEvery: const Duration(hours: 1),
              child: child!,
            ),
            home: const Scaffold(body: Text('Home screen')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ActiveTimerCard), findsNothing);

      // The session resolves as a member.
      await tester.runAsync(() => session.signedIn());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ActiveTimerCard), findsOneWidget);
    });
  });

  group('two timers at the same time', () {
    ActiveTimerViewModel two() {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings': bookingsBody('ongoing', [
            _job(),
            _job(id: '237', service: 'Plumbing', tasker: 'Omar Haddad'),
          ]),
          'api/bookings/236/timer': timerBody(elapsedSeconds: 3725),
          'api/bookings/237/timer': timerBody(elapsedSeconds: 600),
        },
      );
      return ActiveTimerViewModel(bookings: BookingsService(dio), tasks: TaskService(dio));
    }

    test('every running job is kept, not only the first', () async {
      final ActiveTimerViewModel model = two();
      await model.refresh();

      expect(model.timers.map((t) => t.bookingId), ['236', '237']);
      expect(model.timers.map((t) => t.serviceName), ['Cleaning', 'Plumbing']);
      // Each one with its own clock.
      expect(model.timers.first.timer.elapsedSeconds, 3725);
      expect(model.timers.last.timer.elapsedSeconds, 600);
    });

    test('on one job\'s screen only the other is left to float', () async {
      final ActiveTimerViewModel model = two();
      await model.refresh();

      model.setViewing('236');
      expect(model.visibleTimers.map((t) => t.bookingId), ['237']);
      expect(model.visible, isTrue);

      model.setViewing('237');
      expect(model.visibleTimers.map((t) => t.bookingId), ['236']);
    });

    testWidgets('one card with the count, that opens into the whole list', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final ActiveTimerViewModel model = two();
      await tester.pumpWidget(
        ChangeNotifierProvider<ActiveTimerViewModel>.value(
          value: model,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            builder: (_, child) => ActiveTimerOverlay(
              animate: false,
              pollEvery: const Duration(hours: 1),
              child: child!,
            ),
            home: const Scaffold(body: Text('Home screen')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Folded: the first job, and how many there are.
      expect(find.byType(ActiveTimerCard), findsOneWidget);
      expect(find.text('2 TIMERS RUNNING'), findsOneWidget);
      expect(find.text('Cleaning · Sarah'), findsOneWidget);
      expect(find.text('Plumbing · Omar'), findsNothing);

      // Tap it: both are listed, each with its own clock.
      await tester.tap(find.byType(ActiveTimerCard));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ActiveTimerCard), findsNWidgets(2));
      expect(find.text('Cleaning · Sarah'), findsOneWidget);
      expect(find.text('Plumbing · Omar'), findsOneWidget);
      expect(find.text('Hide'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Hide folds it back.
      await tester.tap(find.text('Hide'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ActiveTimerCard), findsOneWidget);
    });

    testWidgets('a single timer is a plain card, with no count', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final ActiveTimerViewModel model = _model([_job()]);
      await tester.pumpWidget(
        ChangeNotifierProvider<ActiveTimerViewModel>.value(
          value: model,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            builder: (_, child) => ActiveTimerOverlay(animate: false, pollEvery: const Duration(hours: 1), child: child!),
            home: const Scaffold(body: Text('Home screen')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ActiveTimerCard), findsOneWidget);
      expect(find.textContaining('TIMERS RUNNING'), findsNothing);
    });
  });
}
