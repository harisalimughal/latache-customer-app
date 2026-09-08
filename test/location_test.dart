import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/dashboard_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';

const UserLocation _dubai = UserLocation(
  label: 'Dubai Marina',
  address: 'Dubai Marina, Dubai, United Arab Emirates',
  placeId: 'place-1',
  latitude: 25.0805,
  longitude: 55.1403,
);

const Tasker _tasker = Tasker(
  id: '1',
  name: 'Marcus Jensen',
  profession: 'Electrician',
  photoUrl: '',
  rating: 4.9,
  jobsDone: 234,
  distanceKm: 2.3,
  hourlyRate: 45,
);

Widget _host(Widget child) => MultiProvider(
  providers: [
    // Fake-backed: this suite is about the location shell, and a real
    // `HomeViewModel` would send the Home tab at the network and answer with
    // an error toast whose timer outlives the test.
    ChangeNotifierProvider(create: (_) => homeModel(homeDio())),
    ChangeNotifierProvider(create: (_) => TaskerViewModel()),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
  ],
  child: MaterialApp(home: child),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a stored location survives the round trip through preferences', () {
    final UserLocation? decoded = UserLocation.decode(_dubai.encode());
    expect(decoded, isNotNull);
    expect(decoded!.label, 'Dubai Marina');
    expect(decoded.address, _dubai.address);
    expect(decoded.latitude, closeTo(25.0805, 0.0001));
    expect(decoded.hasCoordinates, isTrue);
  });

  test('a corrupt stored value asks again instead of throwing', () {
    expect(UserLocation.decode(null), isNull);
    expect(UserLocation.decode(''), isNull);
    expect(UserLocation.decode('not json'), isNull);
    expect(UserLocation.decode('{"label":"","address":""}'), isNull);
  });

  test('selection is owed on first launch and never again after saving', () async {
    final HomeViewModel first = homeModel(homeDio());
    await first.loadLocation();
    expect(first.needsSelection, isTrue);

    await first.setLocation(_dubai);
    expect(first.needsSelection, isFalse);
    expect(first.locationLabel, 'Dubai Marina');

    // A fresh instance stands in for the next app launch.
    final HomeViewModel next = homeModel(homeDio());
    await next.loadLocation();
    expect(next.needsSelection, isFalse);
    expect(next.location?.address, _dubai.address);

    await next.clearLocation();
    final HomeViewModel afterSignOut = homeModel(homeDio());
    await afterSignOut.loadLocation();
    expect(afterSignOut.needsSelection, isTrue);
  });

  testWidgets('first launch opens the picker on the dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const DashboardScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Where do you need help?'), findsOneWidget);
    expect(find.text('Use my current location'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a saved location keeps the picker closed', (tester) async {
    SharedPreferences.setMockInitialValues({
      'service_location': _dubai.encode(),
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const DashboardScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Where do you need help?'), findsNothing);
    // The header shows it instead, as the way to change it.
    expect(find.text('Dubai Marina'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the picker still offers current location without a key', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => LocationPickerSheet.show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Tests build without --dart-define, so search is off but the device
    // shortcut must still be reachable.
    expect(find.text('Use my current location'), findsOneWidget);
    expect(
      find.textContaining('Address search is not configured'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('booking starts from the saved location and can override it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'service_location': _dubai.encode(),
    });
    tester.view.physicalSize = const Size(390, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // The shell loads the location, then the booking screen inherits it.
    final HomeViewModel home = homeModel(homeDio());
    await home.loadLocation();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeViewModel>.value(value: home),
          ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
          ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
          ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
        ],
        child: MaterialApp(
          home: BookingScheduleScreen(
            tasker: _tasker,
            serviceName: 'Electrician',
            taskerApi: TaskerApiService(homeDio()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Service Location'), findsOneWidget);
    expect(find.text(_dubai.address), findsOneWidget);
    // Not an override until the user changes it for this booking.
    expect(find.text('Just for this booking'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
