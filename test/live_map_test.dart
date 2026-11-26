import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';

import 'support/fake_google_maps.dart';

Widget _host(BookingNavigation navigation, {List<CameraUpdate>? moves}) =>
    MaterialApp(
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
      cameraDriver: moves == null ? null : (update) async => moves.add(update),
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
  late FakeGoogleMaps maps;
  setUp(() => maps = FakeGoogleMaps.install());

  group('the live tracking map', () {
    testWidgets('says how far the tasker is, in a straight line', (
      tester,
    ) async {
      // 0.0045 degrees of latitude is about 500 metres.
      await tester.pumpWidget(_host(_navigation(taskerLatitude: 33.6889)));
      await tester.pump();

      expect(find.text('500 m away'), findsOneWidget);
      expect(find.byType(GoogleMap), findsOneWidget);
      expect(
        maps.markers[const MarkerId('tasker')]!.position,
        const LatLng(33.6889, 73.0479),
      );
      expect(
        maps.markers[const MarkerId('destination')]!.position,
        const LatLng(33.6844, 73.0479),
      );
      // The dotted line runs from the tasker to the address.
      expect(maps.polylines[const PolylineId('way')]!.points, [
        const LatLng(33.6889, 73.0479),
        const LatLng(33.6844, 73.0479),
      ]);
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

    testWidgets('the zoom and recentre buttons move the camera', (
      tester,
    ) async {
      final List<CameraUpdate> moves = [];
      await tester.pumpWidget(
        _host(_navigation(taskerLatitude: 33.6889), moves: moves),
      );
      await tester.pump();
      moves.clear();

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.my_location_rounded));
      await tester.pump();
      expect(
        moves.map((m) => (m.toJson() as List<Object?>).first),
        ['zoomBy', 'zoomBy', 'newLatLngBounds'],
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('follows the tasker as they move, until the map is touched', (
      tester,
    ) async {
      final List<CameraUpdate> moves = [];
      await tester.pumpWidget(
        _host(_navigation(taskerLatitude: 33.70), moves: moves),
      );
      await tester.pump();
      moves.clear();

      await tester.pumpWidget(
        _host(_navigation(taskerLatitude: 33.695), moves: moves),
      );
      await tester.pump();
      expect(moves, hasLength(1), reason: 'the camera keeps both in view');
      expect(
        maps.markers[const MarkerId('tasker')]!.position.latitude,
        33.695,
      );

      // The customer takes the map: it stops chasing.
      await tester.tap(find.byType(GoogleMap));
      await tester.pumpWidget(
        _host(_navigation(taskerLatitude: 33.69), moves: moves),
      );
      await tester.pump();
      expect(moves, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  });
}
