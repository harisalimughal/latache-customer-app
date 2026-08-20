import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/available_taskers_screen.dart';
import 'package:latache/Home/view/booking_confirmed_screen.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/cost_estimate_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ServiceCategory _category = ServiceCategory(
  id: 'electrician',
  label: 'Electrician',
  icon: Icons.bolt_rounded,
);

const Tasker _tasker = Tasker(
  id: '1',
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
  availability: 'Today 3:00 PM',
  experienceYears: 5,
  about: 'Licensed electrician with over 5 years of experience.',
  skills: ['Wiring', 'Fixtures', 'Emergency Repair', 'Installation'],
  certifications: ['Licensed Master Electrician', 'Background Verified'],
);

final BookingDraft _draft = BookingDraft(
  tasker: _tasker,
  serviceName: 'Ceiling Fan Installation',
  urgency: ServiceUrgency.normal,
  date: DateTime(2025, 6, 2),
  timeSlot: '10:00 AM',
  address: '123 Main St, Apt 4B, Dubai',
);

/// The five booking screens, each in the state the flow hands it.
Map<String, Widget> _screens() => {
  'available taskers': const AvailableTaskersScreen(category: _category),
  'tasker profile': const TaskerProfileScreen(
    tasker: _tasker,
    serviceName: 'Electrician',
  ),
  'booking schedule': const BookingScheduleScreen(
    tasker: _tasker,
    serviceName: 'Electrician',
  ),
  'cost estimate': CostEstimateScreen(model: BookingViewModel.forDraft(_draft)),
  'booking confirmed': BookingConfirmedScreen(
    confirmation: BookingConfirmation(
      taskId: '#TK-2025-0234',
      draft: _draft,
      totalPaid: 108.90,
    ),
  ),
};

Widget _host(Widget child, {double textScale = 1.0, HomeViewModel? home}) =>
    MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(
      create: (_) => home ?? HomeViewModel(),
    ),
    ChangeNotifierProvider(create: (_) => WalletViewModel()),
    ChangeNotifierProvider(create: (_) => ProfileViewModel()),
    ChangeNotifierProvider(create: (_) => ChatViewModel()),
  ],
  child: MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: child,
    ),
  ),
);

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

        for (final screen in _screens().entries) {
          await tester.pumpWidget(_host(screen.value, textScale: scale));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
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

  testWidgets('tasker list filters and shows both actions', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const AvailableTaskersScreen(category: _category)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('4 taskers available near you'), findsOneWidget);
    expect(find.text('View Profile'), findsWidgets);
    expect(find.text('Book Now'), findsWidgets);

    // Elite Only drops the two non-elite taskers. The chip strip scrolls, so
    // bring it into view before tapping.
    await tester.ensureVisible(find.text('Elite Only'));
    await tester.pump();
    await tester.tap(find.text('Elite Only'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2 taskers available near you'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the budget filter narrows the list by hourly rate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The seeded rates run $29–$45, so the slider has a real range to work in.
    expect(home.rateFloor, 29);
    expect(home.rateCeiling, 45);
    expect(home.canFilterByRate, isTrue);
    expect(find.text('More Filters'), findsOneWidget);
    expect(find.text('4 taskers available near you'), findsOneWidget);

    // The chip strip scrolls, so bring the chip into view before tapping.
    await tester.ensureVisible(find.text('More Filters'));
    await tester.pump();
    await tester.tap(find.text('More Filters'));
    await tester.pumpAndSettle();

    // The sheet opens on the full range, so it starts by excluding nobody.
    expect(find.text('Any rate'), findsOneWidget);
    expect(find.text('4 of 4 taskers match'), findsOneWidget);

    // Drag the slider left to tighten the budget.
    await tester.drag(find.byType(Slider), const Offset(-70, 0));
    await tester.pumpAndSettle();
    expect(find.text('Any rate'), findsNothing);

    await tester.tap(find.textContaining('Show '));
    await tester.pumpAndSettle();

    // A cap is in force, and it is doing something.
    expect(home.hasRateFilter, isTrue);
    expect(home.maxRate, lessThan(45));
    expect(home.resultCount, lessThan(4));
    expect(home.resultCount, home.categoryTaskers.length);
    // Every survivor is inside the budget.
    for (final tasker in home.categoryTaskers) {
      expect(tasker.hourlyRate, lessThanOrEqualTo(home.maxRate));
    }
    // The chip now states the cap instead of saying "More Filters".
    expect(find.text('More Filters'), findsNothing);
    expect(find.text(home.rateFilterLabel), findsOneWidget);
    expect(find.textContaining('under'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the budget chip clears itself in one tap', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    home.setMaxRate(35);
    await tester.pump(const Duration(milliseconds: 300));

    // $29 and $32 are inside a $35 budget; $38 and $45 are not.
    expect(home.resultCount, 2);
    expect(find.text('2 taskers under \$35/hr near you'), findsOneWidget);
    expect(find.text('Up to \$35'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    expect(home.hasRateFilter, isFalse);
    expect(home.resultCount, 4);
    expect(find.text('More Filters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a budget survives sorting and combines with Elite Only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    home.setMaxRate(40);
    await tester.pump(const Duration(milliseconds: 300));
    expect(home.resultCount, 3);

    // Switching the sort keeps the budget rather than quietly dropping it.
    await tester.ensureVisible(find.text('Top Rated'));
    await tester.pump();
    await tester.tap(find.text('Top Rated'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(home.hasRateFilter, isTrue);
    expect(home.resultCount, 3);

    // Elite Only leaves one elite tasker inside a $40 budget: the $38 one.
    await tester.ensureVisible(find.text('Elite Only'));
    await tester.pump();
    await tester.tap(find.text('Elite Only'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(home.resultCount, 1);
    expect(home.categoryTaskers.single.hourlyRate, 38);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening a different category starts without a budget', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final HomeViewModel home = HomeViewModel();
    await tester.pumpWidget(
      _host(const AvailableTaskersScreen(category: _category), home: home),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    home.setMaxRate(30);
    await tester.pump(const Duration(milliseconds: 300));
    expect(home.hasRateFilter, isTrue);

    // A budget set while shopping for one trade must not follow the user into
    // another, where the going rate is different.
    await tester.pumpWidget(
      _host(
        const AvailableTaskersScreen(
          category: ServiceCategory(
            id: 'plumbing',
            label: 'Plumbing',
            icon: Icons.plumbing_rounded,
          ),
        ),
        home: home,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(home.hasRateFilter, isFalse);
    expect(home.resultCount, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('schedule screen gates the CTA until date and time are picked', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(const BookingScheduleScreen(tasker: _tasker, serviceName: 'Electrician')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Urgency switches without disturbing the rest of the form.
    await tester.tap(find.text('Emergency'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tapping Continue with nothing chosen must not navigate.
    await tester.tap(find.text('Continue to Payment'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select Date & Time'), findsOneWidget);
    expect(find.text('Cost Estimate'), findsNothing);
    // Let the "pick a date" toast expire so it does not outlive the test.
    await tester.pump(const Duration(seconds: 4));

    await tester.tap(find.text('09:00 AM'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('chat popup opens from the booking screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(const BookingScheduleScreen(tasker: _tasker, serviceName: 'Electrician')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Hi, Your Tasker Marcus!'));
    await tester.pumpAndSettle();

    expect(find.text('Tasker Marcus'), findsOneWidget);
    expect(find.text('Chat online'), findsOneWidget);
    expect(find.text('Share a message'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'What time can you start?');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('What time can you start?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cost estimate derives every line from one estimate', (tester) async {
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(CostEstimateScreen(model: BookingViewModel.forDraft(_draft))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Ceiling Fan Installation'), findsOneWidget);
    expect(find.text('June 02, 2025'), findsOneWidget);
    expect(find.text('\$45.00'), findsOneWidget);
    expect(find.text('\$90.00'), findsOneWidget);
    expect(find.text('\$9.00'), findsOneWidget);
    expect(find.text('\$108.90'), findsOneWidget);
    expect(find.text('Confirm & Pay \$108.90'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
