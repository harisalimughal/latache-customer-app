import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';

Widget _host(BookingNavigation navigation) => MaterialApp(
  supportedLocales: AppLocale.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(
    body: LiveTrackingMap(
      navigation: navigation,
      taskerInitials: 'AK',
      showTiles: false,
    ),
  ),
);

BookingNavigation _navigation({required double taskerLatitude}) =>
    BookingNavigation(
      destinationLatitude: 33.6844,
      destinationLongitude: 73.0479,
      tasker: TaskerPosition(latitude: taskerLatitude, longitude: 73.0479),
    );

void main() {
  group('the live tracking map', () {
    testWidgets('says how far the tasker is, in a straight line', (
      tester,
    ) async {
      // 0.0045 degrees of latitude is about 500 metres.
      await tester.pumpWidget(_host(_navigation(taskerLatitude: 33.6889)));
      await tester.pump();

      expect(find.text('500 m away'), findsOneWidget);
      expect(find.text('AK'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('says the tasker is at the address once they are there', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_navigation(taskerLatitude: 33.6844)));
      await tester.pump();

      expect(find.text('At your address'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the zoom and recentre buttons work without error', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_navigation(taskerLatitude: 33.6889)));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.my_location_rounded));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
