import 'package:latache/Authentications/signup/model/Signup_model.dart';

/// [AuthUser] and [AuthTokens] are the same shapes register hands back, so
/// callers get them from here without reaching into the signup models.
export 'package:latache/Authentications/signup/model/Signup_model.dart'
    show AuthUser, AuthTokens;

/// Response of `POST api/auth/login`:
///
/// ```json
/// {"success": true,
///  "data": {"user": {...}, "tokens": {...}},
///  "message": "Login successful."}
/// ```
class LoginResponse {
  final bool success;
  final String message;
  final LoginData? data;

  const LoginResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        success: json['success'] == true,
        message: json['message']?.toString() ?? '',
        data: json['data'] is Map
            ? LoginData.fromJson(Map<String, dynamic>.from(json['data']))
            : null,
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        if (data != null) 'data': data!.toJson(),
      };

  AuthUser? get user => data?.user;
  AuthTokens? get tokens => data?.tokens;

  /// A session is only usable if the server actually issued an access token —
  /// a 200 with an empty token would otherwise put the user on the dashboard
  /// with every subsequent call unauthenticated.
  bool get hasSession => (tokens?.accessToken ?? '').isNotEmpty;

  /// An account that never cleared its emailed OTP has to finish verifying
  /// before it reaches the dashboard.
  bool get verificationRequired {
    final user = this.user;
    if (user == null) return false;
    return !user.isVerified || user.isPendingVerification;
  }
}

class LoginData {
  final AuthUser? user;
  final AuthTokens? tokens;

  const LoginData({this.user, this.tokens});

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
        user: json['user'] is Map
            ? AuthUser.fromJson(Map<String, dynamic>.from(json['user']))
            : null,
        tokens: json['tokens'] is Map
            ? AuthTokens.fromJson(Map<String, dynamic>.from(json['tokens']))
            : null,
      );

  Map<String, dynamic> toJson() => {
        if (user != null) 'user': user!.toJson(),
        if (tokens != null) 'tokens': tokens!.toJson(),
      };
}
