import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Utils/shimmer.dart';

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
  home: Scaffold(
    body: SingleChildScrollView(child: Padding(
      padding: const EdgeInsets.all(20),
      child: child,
    )),
  ),
);

void main() {
  testWidgets('a placeholder renders on its own, outside a Shimmer', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const ShimmerBox(height: 20, width: 80)));
    await tester.pump();

    expect(find.byType(ShimmerBox), findsOneWidget);
    expect(tester.getSize(find.byType(ShimmerBox)), const Size(80, 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('one Shimmer drives every placeholder under it', (tester) async {
    await tester.pumpWidget(
      _host(
        SkeletonList(
          count: 4,
          spacing: 8,
          itemBuilder: (context, index) =>
              const ShimmerBox(height: 40, radius: 12),
        ),
      ),
    );
    await tester.pump();

    // Four rows, one animation.
    expect(find.byType(ShimmerBox), findsNWidgets(4));
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);

    // The sweep runs without throwing across a full cycle.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a disabled Shimmer holds still, so a test can settle', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Shimmer(
          enabled: false,
          child: ShimmerBox(height: 30),
        ),
      ),
    );

    // With the animation stopped there is nothing left scheduled, which is
    // what lets a page that has finished loading reach a settled state.
    await tester.pumpAndSettle();
    expect(find.byType(ShimmerBox), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a paragraph ends on a short line', (tester) async {
    await tester.pumpWidget(
      _host(const Shimmer(child: ShimmerParagraph(lines: 3))),
    );
    await tester.pump();

    final List<double> widths = tester
        .widgetList<ShimmerLine>(find.byType(ShimmerLine))
        .map((line) => line.widthFactor)
        .toList();
    expect(widths, hasLength(3));
    expect(widths.last, lessThan(widths.first));
    expect(tester.takeException(), isNull);
  });

  group('the Home skeletons lay out at every size', () {
    const sizes = <String, Size>{
      'small phone': Size(320, 640),
      'phone': Size(390, 844),
      'tablet': Size(834, 1112),
    };

    final Map<String, Widget> skeletons = {
      'category grid': const CategoryGridSkeleton(),
      'featured taskers': const FeaturedTaskerSkeleton(),
      'tasker results': const TaskerResultSkeleton(),
      'tasker profile': const TaskerProfileSkeleton(),
      'reviews': const ReviewSkeleton(),
      'time slots': const TimeSlotSkeleton(),
      'chip row': const ChipRowSkeleton(),
      'cost breakdown': const CostBreakdownSkeleton(),
      'payment methods': const PaymentMethodSkeleton(),
    };

    for (final size in sizes.entries) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('${size.key} @${scale}x', (tester) async {
          tester.view.physicalSize = size.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          for (final skeleton in skeletons.entries) {
            await tester.pumpWidget(
              MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
                home: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Scaffold(
                    body: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: skeleton.value,
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            expect(tester.takeException(), isNull, reason: skeleton.key);
          }
        });
      }
    }
  });
}
