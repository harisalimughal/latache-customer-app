import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'support/api_fixtures.dart';

const Tasker _tasker = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Plumbing',
  photoUrl: '',
  rating: 4.8,
  jobsDone: 52,
  distanceKm: 2,
  hourlyRate: 45,
  serviceSlug: 'plumbing',
);

const UserLocation _home = UserLocation(
  label: 'Home',
  address: 'Zone 1, Islamabad',
  latitude: 33.7,
  longitude: 73.0,
);

const UserLocation _office = UserLocation(
  label: 'Office',
  address: 'Blue Area, Islamabad',
  latitude: 33.71,
  longitude: 73.05,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BookingViewModel model() {
    final dio = homeDio();
    return BookingViewModel(
      tasker: _tasker,
      serviceName: 'Plumbing',
      initialLocation: _home,
      taskerApi: TaskerApiService(dio),
      bookingApi: BookingApiService(dio),
    );
  }

  group('the venue address and apartment / suite', () {
    test('the venue starts as the service location and is required', () {
      final BookingViewModel vm = model();
      expect(vm.venueController.text, 'Zone 1, Islamabad');
      expect(vm.hasVenue, isTrue);
      vm.venueController.clear();
      expect(vm.hasVenue, isFalse);
    });

    test('a change of location updates the venue, unless the customer edited it', () {
      final BookingViewModel vm = model();
      vm.setLocation(_office);
      expect(vm.venueController.text, 'Blue Area, Islamabad');

      vm.venueController.text = 'Blue Area, tower 3';
      vm.setLocation(_home);
      expect(vm.venueController.text, 'Blue Area, tower 3');
      expect(vm.address, 'Blue Area, tower 3');
    });

    test('both travel to the backend as bookingDetails, the suite only when given', () {
      const BookingDetailsRequest withSuite = BookingDetailsRequest(
        venueAddress: 'Blue Area, tower 3',
        apartmentSuite: '232',
        description: 'Leaking tap',
      );
      expect(withSuite.toJson()['venueAddress'], 'Blue Area, tower 3');
      expect(withSuite.toJson()['apartmentSuite'], '232');

      const BookingDetailsRequest without = BookingDetailsRequest(
        venueAddress: 'Blue Area, tower 3',
        description: 'Leaking tap',
      );
      expect(without.toJson().containsKey('apartmentSuite'), isFalse);
    });
  });
}
