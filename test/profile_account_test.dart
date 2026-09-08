import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Profile/model/user_profile.dart';

/// The user block exactly as `POST api/auth/login` returns it.
const Map<String, dynamic> _loginUser = {
  'id': 20,
  'firstName': 'atif',
  'lastName': 'mehmood',
  'email': 'atifmehmood255@gmail.com',
  'phoneCountryCode': '+92',
  'phoneNumber': '3125970968',
  'preferredLanguage': 'en',
  'zipCode': '44000',
  'profilePicture': '',
  'role': 'customer',
  'roles': ['customer'],
  'accountStatus': 'active',
  'isVerified': true,
  'dateOfBirth': '',
  'rating': '0',
  'reviewsCount': 0,
  'completedTasks': 0,
  'isElite': false,
  'createdAt': '2026-09-02T04:14:45.880Z',
  'updatedAt': '2026-09-03T08:25:57.915Z',
  'primaryRole': 'customer',
  'activeRole': 'customer',
};

void main() {
  group('AuthUser', () {
    test('parses the profile figures the login response carries', () {
      final user = AuthUser.fromJson(_loginUser);

      expect(user.fullName, 'atif mehmood');
      expect(user.fullPhoneNumber, '+923125970968');
      expect(user.zipCode, '44000');
      expect(user.isVerified, isTrue);

      /// `rating` arrives as a string, not a number.
      expect(user.rating, 0);
      expect(user.reviewsCount, 0);
      expect(user.completedTasks, 0);
      expect(user.isElite, isFalse);
      expect(user.createdAt, DateTime.parse('2026-09-02T04:14:45.880Z'));
    });

    test('reads a rating that came back as a decimal string', () {
      final user = AuthUser.fromJson({..._loginUser, 'rating': '4.8'});
      expect(user.rating, 4.8);
    });

    test('gives no phone rather than a bare dial code', () {
      final user = AuthUser.fromJson({
        ..._loginUser,
        'phoneNumber': '',
      });
      expect(user.fullPhoneNumber, '');
    });

    test('keeps every field the server sent when cached', () {
      final user = AuthUser.fromJson(_loginUser);
      expect(user.toJson()['activeRole'], 'customer');
      expect(user.toJson()['updatedAt'], '2026-09-03T08:25:57.915Z');
    });
  });

  group('UserProfile.fromAuthUser', () {
    test('maps the signed-in account onto the Profile tab', () {
      final profile = UserProfile.fromAuthUser(AuthUser.fromJson({
        ..._loginUser,
        'rating': '4.8',
        'reviewsCount': 9,
        'completedTasks': 12,
      }));

      expect(profile.name, 'atif mehmood');
      expect(profile.email, 'atifmehmood255@gmail.com');
      expect(profile.phone, '+923125970968');
      expect(profile.zipCode, '44000');
      expect(profile.roleLabel, 'Customer');
      expect(profile.isVerified, isTrue);
      expect(profile.tasksDone, 12);
      expect(profile.reviewCount, 9);
      expect(profile.averageRating, 4.8);
      expect(profile.memberSinceLabel, 'Member since September 2026');
      expect(profile.initials, 'AM');
      expect(profile.tier, 'Standard');
    });

    test('an empty date of birth stays absent rather than becoming a date', () {
      final profile = UserProfile.fromAuthUser(AuthUser.fromJson(_loginUser));
      expect(profile.dateOfBirth, isNull);
      expect(profile.formattedDateOfBirth, '');
    });

    test('reads a real date of birth when the account has one', () {
      final profile = UserProfile.fromAuthUser(
        AuthUser.fromJson({..._loginUser, 'dateOfBirth': '1995-04-18'}),
      );
      expect(profile.formattedDateOfBirth, 'April 18, 1995');
    });

    test('an elite account is labelled on the member card', () {
      final profile = UserProfile.fromAuthUser(
        AuthUser.fromJson({..._loginUser, 'isElite': true}),
      );
      expect(profile.tier, 'Elite');
    });

    test('copyWith keeps the account fields the form does not edit', () {
      final profile = UserProfile.fromAuthUser(AuthUser.fromJson(_loginUser))
          .copyWith(name: 'Atif M');

      expect(profile.name, 'Atif M');
      expect(profile.zipCode, '44000');
      expect(profile.role, 'customer');
      expect(profile.isVerified, isTrue);
    });
  });
}
