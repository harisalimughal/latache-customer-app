import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/user_location.dart';
import 'support/api_fixtures.dart';

const ServiceCategory _cleaning = ServiceCategory(
  id: '2',
  label: 'Cleaning',
  icon: Icons.cleaning_services_rounded,
  slug: 'cleaning',
  minimumHourlyRate: 5,
  maximumHourlyRate: 40,
  currencyCode: 'MAD',
  currencySymbol: 'MAD',
);

const UserLocation _elsewhere = UserLocation(
  label: 'Rabat',
  address: 'Agdal, Rabat, Morocco',
  latitude: 34.0209,
  longitude: -6.8416,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('the results screen searching around another place', () {
    test('searches around it, then returns to the app location when left', () async {
      final dio = homeDio();
      final home = homeModel(dio);
      home.openCategory(_cleaning);
      await Future<void>.delayed(Duration.zero);

      await home.searchAround(_elsewhere);
      expect(home.resultsLocation, _elsewhere);
      final Map<String, dynamic>? query = dio.gets.last.query;
      expect(query?['lat'], 34.0209);
      expect(query?['lng'], -6.8416);

      // Leaving forgets it; the next search is around the app's own place.
      home.forgetResultsPlace();
      expect(home.resultsLocation, home.location);
      home.openCategory(_cleaning);
      await Future<void>.delayed(Duration.zero);
      expect(home.resultsLocation, home.location);
    });

    test('searching around nothing goes back to the app location', () async {
      final dio = homeDio();
      final home = homeModel(dio);
      home.openCategory(_cleaning);
      await home.searchAround(_elsewhere);
      await home.searchAround(null);
      expect(home.resultsLocation, home.location);
      expect(dio.gets.last.query?['lat'], isNot(34.0209));
    });
  });
}
