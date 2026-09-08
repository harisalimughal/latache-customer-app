/// Body of `POST api/auth/login`.
class LoginRequest {
  final String email;
  final String password;

  /// Which account the app is signing in as. The endpoint serves customers,
  /// taskers and admins alike, so this is what stops a tasker's credentials
  /// from opening the customer dashboard.
  final String expectedRole;

  /// Human readable label for the device signing in, e.g. `Latache app on iOS`.
  /// It is what the account's session list shows.
  final String device;

  const LoginRequest({
    required this.email,
    required this.password,
    this.expectedRole = 'customer',
    required this.device,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'expectedRole': expectedRole,
        'device': device,
      };

  /// Same as [toJson] minus the password, for logging.
  Map<String, dynamic> toRedactedJson() => toJson()..remove('password');

  @override
  String toString() => '$runtimeType(${toRedactedJson()})';
}
