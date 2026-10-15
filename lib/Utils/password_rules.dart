/// The password rules the Latache backend enforces, so the app can say what is
/// missing as the user types instead of waiting for the server to refuse it.
///
/// Mirrors `PASSWORD_PATTERN` in the backend's `security.constants.ts`:
///
/// ```
/// /^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z\d\s]).{8,128}$/
/// ```
///
/// That is 8–128 characters with at least one English letter, one digit and one
/// character that is none of a letter, a digit or whitespace. There is no
/// upper-case or lower-case rule, so none is shown here either.
class PasswordRules {
  const PasswordRules._({
    required this.hasLength,
    required this.hasLetter,
    required this.hasDigit,
    required this.hasSpecial,
    required this.withinMax,
  });

  static const int minLength = 8;
  static const int maxLength = 128;

  final bool hasLength;
  final bool hasLetter;
  final bool hasDigit;
  final bool hasSpecial;

  /// Not over the backend's 128-character limit.
  final bool withinMax;

  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _special = RegExp(r'[^A-Za-z0-9\s]');

  factory PasswordRules.of(String password) => PasswordRules._(
    hasLength: password.length >= minLength,
    hasLetter: _letter.hasMatch(password),
    hasDigit: _digit.hasMatch(password),
    hasSpecial: _special.hasMatch(password),
    withinMax: password.length <= maxLength,
  );

  /// How many of the four visible rules are met, 0–4.
  int get met =>
      [hasLength, hasLetter, hasDigit, hasSpecial].where((m) => m).length;

  /// Whether the backend will take it.
  bool get isValid => met == 4 && withinMax;

  /// Weak below three rules, medium at three, strong once the server would
  /// accept it. Strength here is only ever "how close to accepted".
  PasswordStrength get strength => isValid
      ? PasswordStrength.strong
      : met >= 3
      ? PasswordStrength.medium
      : PasswordStrength.weak;

  /// Whether [password] is acceptable.
  static bool valid(String password) => PasswordRules.of(password).isValid;
}

enum PasswordStrength { weak, medium, strong }
