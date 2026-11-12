// The dates the tasker has published, side by side, and a custom time that has
// a calendar of its own.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/widgets/schedule_pickers.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'support/api_fixtures.dart';
import 'package:latache/l10n/app_localizations.dart';

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocale.supportedLocales,
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

String _iso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

AvailabilityDay _day(DateTime date, int slots) => AvailabilityDay(
  date: _iso(date),
  slots: [
    for (int i = 0; i < slots; i++)
      AvailabilitySlot(id: '${date.day}-$i', startTime: '0${9 + i}:00', endTime: '1${i}:00'),
  ],
);

void main() {
  final DateTime today = DateUtils.dateOnly(DateTime.now());
  final DateTime second = today.add(const Duration(days: 2));
  final DateTime third = today.add(const Duration(days: 5));

  group('the available dates', () {
    testWidgets('every day the tasker has published is in the row, with its slot count', (tester) async {
      DateTime? picked;
      await tester.pumpWidget(
        _host(
          AvailableDatesStrip(
            days: [_day(second, 2), _day(third, 1)],
            selected: second,
            onSelect: (d) => picked = d,
            onMore: () {},
          ),
        ),
      );

      expect(find.text('${second.day}'), findsOneWidget);
      expect(find.text('${third.day}'), findsOneWidget);
      expect(find.text('2 slots'), findsOneWidget);
      expect(find.text('1 slot'), findsOneWidget);

      await tester.tap(find.text('${third.day}'));
      expect(picked, third);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the calendar is the last card, for any other day', (tester) async {
      int more = 0;
      await tester.pumpWidget(
        _host(
          AvailableDatesStrip(days: [_day(second, 1)], selected: second, onSelect: (_) {}, onMore: () => more++),
        ),
      );

      expect(find.text('More dates'), findsOneWidget);
      await tester.tap(find.text('More dates'));
      expect(more, 1);
    });

    testWidgets('a day picked on the calendar with nothing published stands first, as such', (tester) async {
      final DateTime unpublished = today.add(const Duration(days: 9));
      await tester.pumpWidget(
        _host(
          AvailableDatesStrip(days: [_day(second, 1)], selected: unpublished, onSelect: (_) {}, onMore: () {}),
        ),
      );

      expect(find.text('${unpublished.day}'), findsOneWidget);
      expect(find.text('No slots'), findsOneWidget);
    });

    testWidgets('a card gives under the finger, and a ripple and a tap choose it', (tester) async {
      DateTime? picked;
      await tester.pumpWidget(
        _host(
          AvailableDatesStrip(
            days: [_day(second, 2), _day(third, 1)],
            selected: second,
            onSelect: (d) => picked = d,
            onMore: () {},
          ),
        ),
      );

      double scaleOf(String label) =>
          tester.widget<AnimatedScale>(find.ancestor(of: find.text(label), matching: find.byType(AnimatedScale)).first).scale;

      // Chosen or not, a card is the same size at rest: choosing one must not
      // make it grow, which is what looked like trembling.
      expect(scaleOf('${second.day}'), 1);
      expect(scaleOf('${third.day}'), 1);

      // A finger on a card presses it in.
      final TestGesture finger = await tester.startGesture(tester.getCenter(find.text('${third.day}')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scaleOf('${third.day}'), lessThan(1));
      expect(find.byType(InkWell), findsWidgets);

      await finger.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(picked, third);
      expect(scaleOf('${third.day}'), 1, reason: 'it springs back when the finger lifts');
    });

    testWidgets('choosing a card that is already in view does not move the row', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      DateTime selected = second;
      late StateSetter update;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return AvailableDatesStrip(
                days: [_day(second, 1), _day(third, 1), _day(today.add(const Duration(days: 7)), 1)],
                selected: selected,
                onSelect: (d) => setState(() => selected = d),
                onMore: () {},
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      double offset() => tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
      final double before = offset();

      await tester.tap(find.text('${third.day}'));
      // Through the whole of the colour change, the row does not shift.
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        expect(offset(), before);
      }
      await tester.pumpAndSettle();
      expect(offset(), before);
      expect(selected, third);
      update(() {});
    });

    testWidgets('with a lot of days only four are shown, and the calendar holds the rest', (tester) async {
      final List<AvailabilityDay> days = [for (int i = 1; i <= 12; i++) _day(today.add(Duration(days: i)), 1)];
      await tester.pumpWidget(
        _host(
          AvailableDatesStrip(
            days: days,
            selected: today.add(const Duration(days: 1)),
            onSelect: (_) {},
            onMore: () {},
          ),
        ),
      );

      for (int i = 1; i <= 4; i++) {
        expect(find.text('${today.add(Duration(days: i)).day}'), findsOneWidget, reason: 'day $i is shown');
      }
      // The fifth day and beyond are not in the row...
      expect(find.text('${today.add(const Duration(days: 5)).day}'), findsNothing);
      expect(find.text('${today.add(const Duration(days: 12)).day}'), findsNothing);
      // ...the calendar is, to pick any of them.
      expect(find.text('More dates'), findsOneWidget);
    });

    testWidgets('a published day picked on the calendar joins the row, and slides into view', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final List<AvailabilityDay> days = [for (int i = 1; i <= 14; i++) _day(today.add(Duration(days: i)), 3)];
      final DateTime far = today.add(const Duration(days: 11));
      await tester.pumpWidget(
        _host(AvailableDatesStrip(days: days, selected: far, onSelect: (_) {}, onMore: () {})),
      );
      await tester.pumpAndSettle();

      expect(find.text('${far.day}'), findsOneWidget);
      expect(find.text('3 slots'), findsWidgets);
      final Rect card = tester.getRect(find.text('${far.day}'));
      expect(card.left, greaterThanOrEqualTo(0));
      expect(card.right, lessThanOrEqualTo(360));
      // Still no more than the first four besides it.
      expect(find.text('${today.add(const Duration(days: 5)).day}'), findsNothing);
    });

    testWidgets('holds together on a narrow phone at a large text size', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: Scaffold(
            body: AvailableDatesStrip(
              days: [for (int i = 1; i <= 6; i++) _day(today.add(Duration(days: i)), i)],
              selected: today.add(const Duration(days: 1)),
              onSelect: (_) {},
              onMore: () {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('the custom time sheet', () {
    Future<CustomTimeChoice?> open(WidgetTester tester, {TimeOfDay? time, DateTime? day}) async {
      CustomTimeChoice? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await CustomTimeSheet.show(
                context,
                taskerName: 'Haris',
                firstDay: today,
                lastDay: today.add(const Duration(days: 60)),
                initialDay: second,
                pickDay: (initial, first, last) async => day ?? today.add(const Duration(days: 12)),
                pickTime: (initial) async => time ?? const TimeOfDay(hour: 15, minute: 30),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('has its own calendar and clock, and says who has to agree', (tester) async {
      await open(tester);

      expect(find.text('Request a custom time'), findsOneWidget);
      expect(find.text('Pick any day and time. Haris will accept or decline it.'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Time'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    });

    testWidgets('nothing can be requested until a time is chosen, then the chosen day and time are returned', (tester) async {
      CustomTimeChoice? result;
      final DateTime chosenDay = today.add(const Duration(days: 12));
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await CustomTimeSheet.show(
                context,
                taskerName: 'Haris',
                firstDay: today,
                lastDay: today.add(const Duration(days: 60)),
                initialDay: second,
                pickDay: (initial, first, last) async => chosenDay,
                pickTime: (initial) async => const TimeOfDay(hour: 15, minute: 30),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // No time yet: the button does nothing.
      await tester.tap(find.text('Request this time'));
      await tester.pumpAndSettle();
      expect(find.text('Request a custom time'), findsOneWidget);

      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request this time'));
      await tester.pumpAndSettle();

      expect(result?.day, chosenDay);
      expect(result?.time, const TimeOfDay(hour: 15, minute: 30));
    });

    testWidgets('a time that has already gone today is refused', (tester) async {
      await open(tester, day: today, time: const TimeOfDay(hour: 0, minute: 0));

      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Time'));
      await tester.pumpAndSettle();

      expect(find.text('Pick a time that has not passed yet'), findsOneWidget);
    });
  });

  group('the calendar of published days', () {
    const Tasker tasker = Tasker(
      id: '42',
      name: 'Marcus Jensen',
      profession: 'Electrician',
      photoUrl: '',
      rating: 4.8,
      jobsDone: 52,
      distanceKm: 2,
      hourlyRate: 45,
      serviceSlug: 'electrician',
    );

    Future<BookingViewModel> loaded() async {
      final dio = homeDio();
      final BookingViewModel model = BookingViewModel(
        tasker: tasker,
        serviceName: 'Electrician',
        taskerApi: TaskerApiService(dio),
        bookingApi: BookingApiService(dio),
      );
      await model.loadSlots();
      return model;
    }

    test('only the days the tasker works are selectable, the rest are greyed out', () async {
      final BookingViewModel model = await loaded();
      final DateTime published = DateTime.parse(availabilityDate);

      expect(model.isBookableDay(published), isTrue);
      expect(model.isBookableDay(published.add(const Duration(days: 1))), isFalse);
      expect(model.isBookableDay(published.subtract(const Duration(days: 1))), isFalse);
    });

    test('it opens on the next published day, and on none when there is none ahead', () async {
      final BookingViewModel model = await loaded();
      final DateTime published = DateTime.parse(availabilityDate);

      expect(model.nearestBookableDay(published.subtract(const Duration(days: 3))), published);
      expect(model.nearestBookableDay(published), published);
      expect(model.nearestBookableDay(published.add(const Duration(days: 1))), isNull);
    });
  });
}
