import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/addresses_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('SavedAddress', () {
    test('reads the row the API guide documents', () {
      final SavedAddress address = SavedAddress.fromJson(addressItem());

      expect(address.id, 'addr_001');
      expect(address.label, 'Home');
      expect(address.isDefault, isTrue);
      expect(address.city, 'Riyadh');
      expect(address.area, 'Al-Malqa District');
      expect(address.latitude, 24.7136);
      expect(address.longitude, 46.6753);
      expect(address.address, 'Al-Malqa District, Building 42');
      // The city joins the street line for the summary rows that only have one
      // line to spend.
      expect(address.fullAddress, 'Al-Malqa District, Building 42, Riyadh');
    });

    test('the icon is inferred from the label the server stored', () {
      expect(SavedAddress.fromJson(addressItem()).kind, AddressKind.home);
      expect(
        SavedAddress.fromJson(addressItem(label: 'Office')).kind,
        AddressKind.office,
      );
      expect(
        SavedAddress.fromJson(addressItem(label: 'Mum’s place')).kind,
        AddressKind.other,
      );
    });

    test('a missing pin stays absent rather than becoming 0,0', () {
      final Map<String, dynamic> row = addressItem()
        ..remove('latitude')
        ..remove('longitude');
      final SavedAddress address = SavedAddress.fromJson(row);

      expect(address.hasCoordinates, isFalse);
      expect(address.latitude, isNull);
      expect(address.toUserLocation().latitude, isNull);
    });

    test('coordinates sent as strings are still read', () {
      final SavedAddress address = SavedAddress.fromJson(
        addressItem()..addAll({'latitude': '24.7136', 'longitude': '46.6753'}),
      );
      expect(address.latitude, 24.7136);
      expect(address.longitude, 46.6753);
    });

    test('hands the booking flow a location with its pin', () {
      final UserLocation location = SavedAddress.fromJson(addressItem())
          .toUserLocation();

      expect(location.label, 'Home');
      expect(location.address, 'Al-Malqa District, Building 42, Riyadh');
      expect(location.hasCoordinates, isTrue);
    });
  });

  group('AddressesService', () {
    test('lists the saved addresses, default first', () async {
      final FakeDio dio = homeDio();
      final PagedResponse<SavedAddress> page = await AddressesService(dio)
          .addresses();

      expect(dio.gets.single.url, ADDRESSES);
      expect(dio.gets.single.query, {'page': 1, 'limit': ADDRESSES_PAGE_LIMIT});
      expect(page.totalItems, 2);
      expect(page.items.map((a) => a.label), ['Home', 'Office']);
      expect(page.items.first.isDefault, isTrue);
    });

    test(
      'the default leads the list even when the server sent it second',
      () async {
        final FakeDio dio = homeDio(
          addresses: {
            'page': 1,
            'totalItems': 2,
            'totalPages': 1,
            'items': [
              addressItem(id: 'addr_002', label: 'Office', isDefault: false),
              addressItem(),
            ],
          },
        );
        final PagedResponse<SavedAddress> page = await AddressesService(dio)
            .addresses();

        expect(page.items.map((a) => a.label), ['Home', 'Office']);
      },
    );

    test('a bare array is read as well as the usual envelope', () async {
      final FakeDio dio = homeDio(addresses: [addressItem()]);
      final PagedResponse<SavedAddress> page = await AddressesService(dio)
          .addresses();

      expect(page.items.single.label, 'Home');
      expect(page.totalItems, 1);
    });

    test('one malformed row does not empty the page', () async {
      final FakeDio dio = homeDio(
        addresses: {
          'totalItems': 2,
          'items': ['not an address', addressItem()],
        },
      );
      final PagedResponse<SavedAddress> page = await AddressesService(dio)
          .addresses();

      expect(page.items.single.label, 'Home');
    });

    test('sends only the fields it was given', () async {
      final FakeDio dio = homeDio();
      await AddressesService(dio).create(
        const AddressRequest(
          label: 'Home',
          address: 'Al-Malqa District, Building 42',
          latitude: 24.7136,
          longitude: 46.6753,
          isDefault: true,
        ),
      );

      expect(dio.posts.single, ADDRESSES);
      expect(dio.postBodies[ADDRESSES], {
        'label': 'Home',
        'isDefault': true,
        'address': 'Al-Malqa District, Building 42',
        'latitude': 24.7136,
        'longitude': 46.6753,
      });
    });

    test('sends no property outside the documented schema', () {
      // The backend rejects unknown properties, so the field list is pinned
      // rather than spot checked. `addressLine1`/`addressLine2` were the
      // proposed names and are not what shipped.
      const Set<String> allowed = {
        'label',
        'isDefault',
        'address',
        'city',
        'area',
        'latitude',
        'longitude',
      };
      final Map<String, dynamic> body = const AddressRequest(
        label: 'Home',
        isDefault: true,
        address: 'Al-Malqa District, Building 42',
        city: 'Riyadh',
        area: 'Al-Malqa',
        latitude: 24.7136,
        longitude: 46.6753,
      ).toJson();

      expect(body.keys.toSet().difference(allowed), isEmpty);
      expect(body.containsKey('addressLine1'), isFalse);
    });

    test('refuses to save an address with no street line', () async {
      final FakeDio dio = homeDio();
      await expectLater(
        AddressesService(dio).create(const AddressRequest(label: 'Home')),
        throwsA(isA<ApiError>()),
      );
      expect(dio.posts, isEmpty);
    });

    test('a rename patches the label and nothing else', () async {
      final FakeDio dio = homeDio();
      await AddressesService(dio)
          .update('addr_001', const AddressRequest(label: 'Mum’s place'));

      expect(dio.patches.single, addressById('addr_001'));
      expect(dio.patchBodies[addressById('addr_001')], {
        'label': 'Mum’s place',
      });
    });

    test('a PATCH with nothing to say is never sent', () async {
      final FakeDio dio = homeDio();
      await expectLater(
        AddressesService(dio).update('addr_001', const AddressRequest()),
        throwsA(isA<ApiError>()),
      );
      expect(dio.patches, isEmpty);
    });

    test('reads a write that came back wrapped in an envelope', () async {
      final FakeDio dio = homeDio(addresses: {'data': addressItem()});
      final SavedAddress saved = await AddressesService(dio)
          .update('addr_001', const AddressRequest(isDefault: true));

      expect(saved.label, 'Home');
    });

    test('deletes by id', () async {
      final FakeDio dio = homeDio();
      await AddressesService(dio).remove('addr_001');

      expect(dio.deletes.single, addressById('addr_001'));
    });

    test('surfaces the API message when a write is rejected', () async {
      final FakeDio dio = homeDio();
      dio.stub(ADDRESSES, FakeDio.notFound(ADDRESSES, status: 422));

      await expectLater(
        AddressesService(dio).addresses(),
        throwsA(isA<ApiError>().having((e) => e.statusCode, 'statusCode', 422)),
      );
    });
  });

  group('ProfileViewModel addresses', () {
    test('loads the saved addresses and summarises them', () async {
      final ProfileViewModel model = profileModel(homeDio());
      await model.loadAddresses();

      expect(model.addressesLoading, isFalse);
      expect(model.addresses.map((a) => a.label), ['Home', 'Office']);
      expect(model.addressCount, 2);
      expect(model.addressSummary, '2 saved locations');
      expect(model.defaultAddress?.label, 'Home');
    });

    test(
      'promoting an address moves the badge and returns its location',
      () async {
        final FakeDio dio = homeDio();
        final ProfileViewModel model = profileModel(dio);
        await model.loadAddresses();

        final SavedAddress office = model.addresses.last;
        final UserLocation? location = await model.setDefaultAddress(office);

        expect(dio.patchBodies[addressById('addr_002')], {'isDefault': true});
        expect(location?.label, 'Office');
        // Exactly one row wears the flag, and it is now the one at the top.
        expect(model.addresses.where((a) => a.isDefault).length, 1);
        expect(model.defaultAddress?.id, 'addr_002');
        expect(model.addresses.first.id, 'addr_002');
      },
    );

    test('a rejected promotion leaves the list as it was', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();
      dio.stub(
        'api/addresses/',
        FakeDio.notFound('api/addresses/', status: 500),
      );

      final UserLocation? location = await model.setDefaultAddress(
        model.addresses.last,
      );

      // Null, so the caller does not point the tasker search at an address the
      // backend never accepted.
      expect(location, isNull);
      expect(model.defaultAddress?.label, 'Home');
      expect(model.addresses.first.label, 'Home');
    });

    test('the first address saved becomes the default on its own', () async {
      final FakeDio dio = homeDio(addresses: {'items': const []});
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();
      expect(model.addresses, isEmpty);

      await model.addAddress(
        location: const UserLocation(
          label: 'Home',
          address: 'Al-Malqa District, Building 42',
          latitude: 24.7136,
          longitude: 46.6753,
        ),
      );

      expect(dio.postBodies[ADDRESSES], {
        'label': 'Home',
        'isDefault': true,
        'address': 'Al-Malqa District, Building 42',
        'latitude': 24.7136,
        'longitude': 46.6753,
      });
    });

    test('a later address does not claim the default for itself', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      await model.addAddress(
        location: const UserLocation(label: 'Gym', address: 'Olaya Street'),
      );

      final Map<String, dynamic> sent = Map<String, dynamic>.from(
        dio.postBodies[ADDRESSES] as Map,
      );
      expect(sent.containsKey('isDefault'), isFalse);
      expect(sent['label'], 'Gym');
      expect(sent['address'], 'Olaya Street');
    });

    test('a place with no address is not sent at all', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      final SavedAddress? saved = await model.addAddress(
        location: const UserLocation(label: '', address: ''),
      );

      expect(saved, isNull);
      expect(dio.posts, isEmpty);
    });

    test('deleting the default promotes what is left', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      await model.deleteAddress(model.addresses.first);

      expect(dio.deletes.single, addressById('addr_001'));
      expect(model.addresses.single.label, 'Office');
      expect(model.defaultAddress?.label, 'Office');
    });

    test('deleting reports whether the address is actually gone', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      expect(await model.deleteAddress(model.addresses.first), isTrue);

      dio.stub(
        'api/addresses/',
        FakeDio.notFound('api/addresses/', status: 500),
      );
      expect(await model.deleteAddress(model.addresses.first), isFalse);
    });

    test('a failed delete puts the address back', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();
      dio.stub(
        'api/addresses/',
        FakeDio.notFound('api/addresses/', status: 500),
      );

      await model.deleteAddress(model.addresses.first);

      expect(model.addresses.map((a) => a.label), ['Home', 'Office']);
      expect(model.defaultAddress?.label, 'Home');
    });

    test('renaming to the same label is not a request', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      await model.updateAddress(model.addresses.first, label: '  Home  ');

      expect(dio.patches, isEmpty);
    });

    test('moving an address sends its new place, and keeps the name', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        addressById('addr_001'),
        addressItem(
          address: 'Olaya Street, Riyadh',
          latitude: 24.6900,
          longitude: 46.6850,
        ),
      );
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();

      final SavedAddress? saved = await model.updateAddress(
        model.addresses.first,
        label: 'Home',
        location: const UserLocation(
          label: 'Olaya Street',
          address: 'Olaya Street, Riyadh',
          latitude: 24.6900,
          longitude: 46.6850,
        ),
      );

      // The name did not change, so it is not sent.
      expect(dio.patchBodies[addressById('addr_001')], {
        'address': 'Olaya Street, Riyadh',
        'latitude': 24.6900,
        'longitude': 46.6850,
      });
      expect(saved?.latitude, 24.6900);
      expect(model.addresses.first.address, 'Olaya Street, Riyadh');
      expect(model.addresses.first.label, 'Home');
    });

    test('a failed move puts the address back as it was', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        addressById('addr_001'),
        FakeDio.notFound(addressById('addr_001'), status: 500),
      );
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();
      final SavedAddress before = model.addresses.first;

      final SavedAddress? saved = await model.updateAddress(
        before,
        location: const UserLocation(
          label: 'Olaya Street',
          address: 'Olaya Street, Riyadh',
          latitude: 24.6900,
          longitude: 46.6850,
        ),
      );

      expect(saved, isNull);
      expect(model.addresses.first.latitude, before.latitude);
      expect(model.addresses.first.address, before.address);
    });

    test('a failed first load leaves an empty list', () async {
      final FakeDio dio = homeDio();
      dio.stub(ADDRESSES, FakeDio.notFound(ADDRESSES, status: 500));
      final ProfileViewModel model = profileModel(dio);

      await model.loadAddresses();

      expect(model.addresses, isEmpty);
      expect(model.addressesLoading, isFalse);
      expect(model.addressSummary, '0 saved locations');
    });

    test('a failed re-read keeps the rows already on screen', () async {
      // The screen re-reads on every open, so blanking here would replace a
      // correct list with "No saved addresses yet." — a false empty state
      // rather than a blank one.
      final FakeDio dio = homeDio();
      final ProfileViewModel model = profileModel(dio);
      await model.loadAddresses();
      expect(model.addresses, hasLength(2));

      dio.stub(ADDRESSES, FakeDio.notFound(ADDRESSES, status: 500));
      await model.refreshAddresses();

      expect(model.addresses.map((a) => a.label), ['Home', 'Office']);
      expect(model.addressesLoading, isFalse);
    });
  });

  group('SavedAddress.matches', () {
    test('recognises the app-wide location as this address', () {
      final SavedAddress address = SavedAddress.fromJson(addressItem());

      expect(address.matches(address.toUserLocation()), isTrue);
      // The picker prints the street line without the city, so both readings
      // of the same place have to count.
      expect(
        address.matches(
          const UserLocation(
            label: 'Home',
            address: 'Al-Malqa District, Building 42',
          ),
        ),
        isTrue,
      );
    });

    test('a different place, no location, and an empty one do not match', () {
      final SavedAddress address = SavedAddress.fromJson(addressItem());

      expect(
        address.matches(
          const UserLocation(label: 'Gym', address: 'Olaya Street'),
        ),
        isFalse,
      );
      expect(address.matches(null), isFalse);
      expect(
        address.matches(const UserLocation(label: '', address: '')),
        isFalse,
      );
    });
  });

  group('HomeViewModel first-run location', () {
    test('keeps a first location as the account default address', () async {
      // No stored location and no saved addresses: the mandatory picker runs,
      // and what it returns is this customer's first address.
      final FakeDio dio = homeDio(addresses: {'items': const []});
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();
      expect(home.needsSelection, isTrue);

      await home.setLocation(
        const UserLocation(
          label: 'Dubai Marina',
          address: 'Dubai Marina, Dubai',
          latitude: 25.08,
          longitude: 55.14,
        ),
        save: true,
      );

      expect(dio.posts, contains(ADDRESSES));
      expect(dio.postBodies[ADDRESSES], {
        'label': 'Dubai Marina',
        'isDefault': true,
        'address': 'Dubai Marina, Dubai',
        'latitude': 25.08,
        'longitude': 55.14,
      });
    });

    test('a customer who already has addresses gets no second one', () async {
      // The boot fetch found rows, so the picker is not first-run and writing
      // here would duplicate an address the account already holds.
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();

      await home.setLocation(
        const UserLocation(label: 'Gym', address: 'Olaya Street'),
        save: true,
      );

      expect(dio.posts, isNot(contains(ADDRESSES)));
    });

    test(
      'a failed address fetch writes nothing rather than duplicating',
      () async {
        // The account may well have addresses; this call simply could not say.
        // Writing on that basis is how a duplicate row gets created.
        final FakeDio dio = homeDio();
        dio.stub(ADDRESSES, FakeDio.notFound(ADDRESSES, status: 500));
        final HomeViewModel home = homeModel(dio);
        await home.loadLocation();

        await home.setLocation(
          const UserLocation(label: 'Gym', address: 'Olaya Street'),
          save: true,
        );

        expect(dio.posts, isNot(contains(ADDRESSES)));
      },
    );

    test('changing location later does not write an address', () async {
      final FakeDio dio = homeDio(addresses: {'items': const []});
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();

      // The default: browsing taskers elsewhere is not a request to add an
      // address, and would move the default out from under their bookings.
      await home.setLocation(
        const UserLocation(label: 'Gym', address: 'Olaya Street'),
      );

      expect(dio.posts, isNot(contains(ADDRESSES)));
    });

    test('a failed save leaves the location working locally', () async {
      final FakeDio dio = homeDio(addresses: {'items': const []});
      dio.postRoutes[ADDRESSES] = FakeDio.notFound(ADDRESSES, status: 500);
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();

      await home.setLocation(
        const UserLocation(label: 'Dubai Marina', address: 'Dubai Marina'),
        save: true,
      );

      // Silent: the user asked to set a location, not to manage an address
      // book, and the location itself is set.
      expect(home.location?.label, 'Dubai Marina');
      expect(home.needsSelection, isFalse);
    });
  });

  group('HomeViewModel forgetLocation', () {
    test('drops the cached location and re-arms the picker', () async {
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();
      await home.setLocation(
        const UserLocation(label: 'Home', address: 'Al-Malqa District'),
      );
      expect(home.needsSelection, isFalse);

      await home.forgetLocation();

      // The app now has nowhere to work, so the dashboard's mandatory picker
      // is owed an answer again.
      expect(home.location, isNull);
      expect(home.needsSelection, isTrue);
    });

    test('the next place picked is saved as the first address', () async {
      // Deleting the last address leaves the account with none. Were the next
      // pick not saved, the customer would be right back to having none — the
      // loop this whole path exists to close.
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();
      await home.forgetLocation();

      await home.setLocation(
        const UserLocation(label: 'Dubai Marina', address: 'Dubai Marina'),
        save: true,
      );

      expect(dio.posts, contains(ADDRESSES));
      final Map<String, dynamic> sent = Map<String, dynamic>.from(
        dio.postBodies[ADDRESSES] as Map,
      );
      expect(sent['isDefault'], isTrue);
      expect(sent['address'], 'Dubai Marina');
    });

    test('sign-out does not mark the account as address-less', () async {
      // clearLocation hands the app to the next user, who is unknown — a pick
      // of theirs must not be written against an account nobody has read.
      final FakeDio dio = homeDio();
      final HomeViewModel home = homeModel(dio);
      await home.loadLocation();
      await home.clearLocation();

      await home.setLocation(
        const UserLocation(label: 'Dubai Marina', address: 'Dubai Marina'),
        save: true,
      );

      expect(dio.posts, isNot(contains(ADDRESSES)));
    });
  });
}
