/// Body of `POST api/auth/customers/register`.
class SignupRequest {
  final String firstName;
  final String lastName;
  final String email;

  /// International dialing prefix, `+` included — e.g. `+212`.
  final String phoneCountryCode;

  /// Digits only, without the country code — e.g. `612345678`.
  final String phoneNumber;
  final String password;
  final String zipCode;
  final bool acceptedTermsAndPrivacyPolicy;

  /// Human readable label for the device signing up, e.g. `Latache app on iOS`.
  final String device;

  /// ISO language code the app is currently running in.
  final String preferredLanguage;

  const SignupRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneCountryCode,
    required this.phoneNumber,
    required this.password,
    required this.zipCode,
    required this.acceptedTermsAndPrivacyPolicy,
    required this.device,
    required this.preferredLanguage,
  });

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phoneCountryCode': phoneCountryCode,
        'phoneNumber': phoneNumber,
        'password': password,
        'zipCode': zipCode,
        'acceptedTermsAndPrivacyPolicy': acceptedTermsAndPrivacyPolicy,
        'device': device,
        'preferredLanguage': preferredLanguage,
      };

  /// Same as [toJson] minus the password, for logging.
  Map<String, dynamic> toRedactedJson() => toJson()..remove('password');

  @override
  String toString() => '$runtimeType(${toRedactedJson()})';
}
