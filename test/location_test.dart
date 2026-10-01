import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/dashboard_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/services/geocoding/photon_geocoder.dart';
import 'package:latache/services/location_service.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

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

/// A backend where the customer has saved no addresses, so nothing seeds the
/// service location and the picker is the only way to set one.
FakeDio _noSavedAddresses() => homeDio(addresses: {'items': const []});

Widget _host(Widget child, {FakeDio? dio}) => MultiProvider(
  providers: [
    // Fake-backed: this suite is about the location shell, and a real
    // `HomeViewModel` would send the Home tab at the network and answer with
    // an error toast whose timer outlives the test.
    ChangeNotifierProvider(create: (_) => homeModel(dio ?? homeDio())),
    ChangeNotifierProvider(create: (_) => TaskerViewModel()),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => profileModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
    // Screens gate on the session; these suites are about signed-in
    // behaviour, so it is resolved as a member.
    ChangeNotifierProvider(create: (_) => memberSession(homeDio())),
  ],
  child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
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
    // No saved addresses either, so there is genuinely nothing to go on.
    final HomeViewModel first = homeModel(_noSavedAddresses());
    await first.loadLocation();
    expect(first.needsSelection, isTrue);

    await first.setLocation(_dubai);
    expect(first.needsSelection, isFalse);
    expect(first.locationLabel, 'Dubai Marina');

    // A fresh instance stands in for the next app launch.
    final HomeViewModel next = homeModel(_noSavedAddresses());
    await next.loadLocation();
    expect(next.needsSelection, isFalse);
    expect(next.location?.address, _dubai.address);

    await next.clearLocation();
    final HomeViewModel afterSignOut = homeModel(_noSavedAddresses());
    await afterSignOut.loadLocation();
    expect(afterSignOut.needsSelection, isTrue);
  });

  test('the default saved address seeds the location, so the picker stays shut',
      () async {
    // Nothing stored, but the customer has already said where they want
    // taskers on the Saved Addresses screen. Asking again would be asking a
    // question they have answered.
    final HomeViewModel model = homeModel(homeDio());
    await model.loadLocation();

    expect(model.needsSelection, isFalse);
    expect(model.locationLabel, 'Home');
    expect(model.location?.address, 'Al-Malqa District, Building 42, Riyadh');
    // The pin travels with it, so the tasker search is centred on the real
    // address rather than the app's fallback coordinates.
    expect(model.searchLatitude, closeTo(24.7136, 0.0001));
    expect(model.searchLongitude, closeTo(46.6753, 0.0001));
  });

  test('a picked location outranks the default saved address', () async {
    SharedPreferences.setMockInitialValues({
      'service_location': _dubai.encode(),
    });
    final HomeViewModel model = homeModel(homeDio());
    await model.loadLocation();

    // An explicit choice wins over the saved default, and the address call is
    // not even made.
    expect(model.locationLabel, 'Dubai Marina');
  });

  test('a failed address call falls back to the picker rather than blocking',
      () async {
    final FakeDio dio = homeDio();
    dio.stub('api/addresses', FakeDio.notFound('api/addresses', status: 500));
    final HomeViewModel model = homeModel(dio);

    await model.loadLocation();

    expect(model.locationLoaded, isTrue);
    expect(model.needsSelection, isTrue);
  });

  testWidgets('first launch opens the picker on the dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(const DashboardScreen(), dio: _noSavedAddresses()),
    );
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
    expect(tester.takeException(), isNull);
    // NOTE: this test used to also assert the Home header printed the chosen
    // location with a "Change" affordance next to it. That header was removed
    // in a redesign and nothing replaced it — `HomeViewModel.locationLabel`
    // now has no reader, and `_changeLocation` in `home_screen.dart` is dead
    // code the analyzer flags. The assertions were dropped rather than the
    // test, because what it is named for — a stored location keeps the picker
    // shut — is still true and still worth pinning. Put them back with the
    // chip if the header regains one.
  });

  testWidgets('the picker offers search and the device shortcut', (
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

    // Search runs through Photon, which needs no key, so it is available in a
    // test build too — the sheet opens inviting a query rather than explaining
    // that it cannot run one. The device shortcut sits above it either way.
    expect(find.text('Use my current location'), findsOneWidget);
    expect(find.textContaining('Start typing an address'), findsOneWidget);
    expect(
      find.textContaining('Address search is not configured'),
      findsNothing,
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
    // Screens gate on the session; these suites are about signed-in
    // behaviour, so it is resolved as a member.
    ChangeNotifierProvider(create: (_) => memberSession(homeDio())),
        ],
        child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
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

  group('LocationService.labelFor', () {
    test('names a place by the first part of its address', () {
      expect(
        LocationService.labelFor('Dubai Marina, Dubai, United Arab Emirates'),
        'Dubai Marina',
      );
    });

    test('bare coordinates are not a name', () {
      // Reverse geocoding falls back to raw coordinates with no Maps key, and
      // splitting those on the comma yields a lone latitude — which was being
      // saved as an address label reading "33.56543".
      expect(LocationService.labelFor('33.56543, 73.15311'), 'Current location');
      expect(LocationService.labelFor(''), 'Current location');
      expect(LocationService.labelFor('  '), 'Current location');
    });
  });

  group('PhotonGeocoder', () {
    final PhotonGeocoder geocoder = PhotonGeocoder();

    // A shop, as Photon returns one: named, on a street, with the same place
    // filed as both locality and district.
    const Map<String, Object> mall = {
      'properties': {
        'osm_type': 'W',
        'name': 'Dubai Marina Mall',
        'street': 'Al Marsa Street',
        'locality': 'Dubai Marina',
        'district': 'Dubai Marina',
        'state': 'Dubai',
        'country': 'United Arab Emirates',
      },
      'geometry': {
        'type': 'Point',
        'coordinates': [55.1402187, 25.0766362],
      },
    };

    test('a search result leads with the name and keeps the street', () {
      final UserLocation? place = geocoder.featureToLocation(
        mall,
        withName: true,
      );

      expect(place?.label, 'Dubai Marina Mall');
      expect(
        place?.address,
        'Dubai Marina Mall, Al Marsa Street, Dubai Marina, Dubai, '
        'United Arab Emirates',
      );
    });

    test('a repeated part of the address is printed once', () {
      // OSM files "Dubai Marina" as both the locality and the district, which
      // read back as "…, Dubai Marina, Dubai Marina, Dubai" before the join
      // started dropping repeats.
      final UserLocation? place = geocoder.featureToLocation(
        mall,
        withName: true,
      );

      final List<String> parts = place!.address.split(', ');
      expect(parts.where((part) => part == 'Dubai Marina').length, 1);
    });

    test('GeoJSON coordinates are read longitude-first', () {
      // The pair arrives reversed from every other coordinate in the app; a
      // straight read would put this booking in Somalia.
      final UserLocation? place = geocoder.featureToLocation(
        mall,
        withName: true,
      );

      expect(place?.latitude, closeTo(25.0766, 0.001));
      expect(place?.longitude, closeTo(55.1402, 0.001));
    });

    test('a reverse lookup drops the name of whatever is nearest', () {
      // The closest feature to a device fix is often a shop rather than the
      // address, and "Wmart, Braih Street, …" is not where the user is.
      final UserLocation? place = geocoder.featureToLocation(const {
        'properties': {
          'name': 'Wmart',
          'street': 'Braih Street',
          'district': 'Dubai Marina',
          'state': 'Dubai',
          'country': 'United Arab Emirates',
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [55.1404586, 25.0806238],
        },
      }, withName: false);

      expect(place?.address, isNot(contains('Wmart')));
      expect(
        place?.address,
        'Braih Street, Dubai Marina, Dubai, United Arab Emirates',
      );
    });

    test('a district with no street still names itself', () {
      final UserLocation? place = geocoder.featureToLocation(const {
        'properties': {
          'name': 'Dubai Marina',
          'state': 'Dubai',
          'country': 'United Arab Emirates',
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [55.1352524, 25.0786415],
        },
      }, withName: true);

      expect(place?.label, 'Dubai Marina');
      expect(place?.address, 'Dubai Marina, Dubai, United Arab Emirates');
    });

    test('a feature with nothing to print is dropped rather than shown', () {
      expect(geocoder.featureToLocation(const {}, withName: true), isNull);
      expect(
        geocoder.featureToLocation(const {'properties': {}}, withName: true),
        isNull,
      );
    });
  });
}
