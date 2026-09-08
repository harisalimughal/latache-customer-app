/// Body of `POST api/auth/reset-password`.
class ResetPasswordRequest {
  final String email;

  /// The six digits from the reset email. The endpoint rejects anything else
  /// with `otp must contain exactly 6 digits`.
  final String otp;

  /// At least 8 characters, and it must carry a letter, a number and a special
  /// character — the server enforces all three.
  final String newPassword;

  const ResetPasswordRequest({
    required this.email,
    required this.otp,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      };

  /// Same as [toJson] minus the password, for logging.
  Map<String, dynamic> toRedactedJson() => toJson()..remove('newPassword');

  @override
  String toString() => '$runtimeType(${toRedactedJson()})';
}
