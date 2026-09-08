/// Response of `POST api/auth/customers/register`:
///
/// ```json
/// {"success": true,
///  "data": {"user": {...}, "tokens": {...}, "verificationRequired": true},
///  "message": "Customer account created. Verify the email with the six-digit OTP."}
/// ```
class SignupResponse {
  final bool success;
  final String message;
  final SignupData? data;

  const SignupResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) => SignupResponse(
        success: json['success'] == true,
        message: json['message']?.toString() ?? '',
        data: json['data'] is Map
            ? SignupData.fromJson(Map<String, dynamic>.from(json['data']))
            : null,
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        if (data != null) 'data': data!.toJson(),
      };

  AuthUser? get user => data?.user;
  AuthTokens? get tokens => data?.tokens;

  /// True when the account still has to confirm the emailed OTP before it can
  /// be used — the signup screen routes to verification on this.
  bool get verificationRequired => data?.verificationRequired ?? false;
}

class SignupData {
  final AuthUser? user;
  final AuthTokens? tokens;
  final bool verificationRequired;

  const SignupData({this.user, this.tokens, this.verificationRequired = false});

  factory SignupData.fromJson(Map<String, dynamic> json) => SignupData(
        user: json['user'] is Map
            ? AuthUser.fromJson(Map<String, dynamic>.from(json['user']))
            : null,
        tokens: json['tokens'] is Map
            ? AuthTokens.fromJson(Map<String, dynamic>.from(json['tokens']))
            : null,
        verificationRequired: json['verificationRequired'] == true,
      );

  Map<String, dynamic> toJson() => {
        if (user != null) 'user': user!.toJson(),
        if (tokens != null) 'tokens': tokens!.toJson(),
        'verificationRequired': verificationRequired,
      };
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final String tokenType;

  const AuthTokens({
    this.accessToken = '',
    this.refreshToken = '',
    this.tokenType = 'Bearer',
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
        accessToken: json['accessToken']?.toString() ?? '',
        refreshToken: json['refreshToken']?.toString() ?? '',
        tokenType: json['tokenType']?.toString() ?? 'Bearer',
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'tokenType': tokenType,
      };
}

/// The account the backend hands back. It ships a great many profile and
/// moderation fields the customer app has no use for yet, so only the ones we
/// act on are typed out; [raw] keeps the untouched payload for anything else.
class AuthUser {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneCountryCode;
  final String phoneNumber;
  final String preferredLanguage;
  final String zipCode;
  final String profilePicture;
  final String role;
  final List<String> roles;
  final String accountStatus;
  final bool isVerified;

  /// Profile figures the account carries. They are all zero on a fresh signup
  /// and grow as the user books work; the Profile tab reads them straight off
  /// the cached login.
  final String dateOfBirth;
  final double rating;
  final int reviewsCount;
  final int completedTasks;
  final bool isElite;
  final DateTime? createdAt;

  final Map<String, dynamic> raw;

  const AuthUser({
    this.id,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phoneCountryCode = '',
    this.phoneNumber = '',
    this.preferredLanguage = '',
    this.zipCode = '',
    this.profilePicture = '',
    this.role = '',
    this.roles = const [],
    this.accountStatus = '',
    this.isVerified = false,
    this.dateOfBirth = '',
    this.rating = 0,
    this.reviewsCount = 0,
    this.completedTasks = 0,
    this.isElite = false,
    this.createdAt,
    this.raw = const {},
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
        firstName: json['firstName']?.toString() ?? '',
        lastName: json['lastName']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phoneCountryCode: json['phoneCountryCode']?.toString() ?? '',
        phoneNumber: json['phoneNumber']?.toString() ?? '',
        preferredLanguage: json['preferredLanguage']?.toString() ?? '',
        zipCode: json['zipCode']?.toString() ?? '',
        profilePicture: json['profilePicture']?.toString() ?? '',
        role: json['role']?.toString() ?? json['primaryRole']?.toString() ?? '',
        roles: json['roles'] is List
            ? (json['roles'] as List).map((r) => r.toString()).toList()
            : const [],
        accountStatus: json['accountStatus']?.toString() ?? '',
        isVerified: json['isVerified'] == true,
        dateOfBirth: json['dateOfBirth']?.toString() ?? '',
        /// `rating` comes back as a string ("0"), not a number.
        rating: double.tryParse('${json['rating']}') ?? 0,
        reviewsCount: int.tryParse('${json['reviewsCount']}') ?? 0,
        completedTasks: int.tryParse('${json['completedTasks']}') ?? 0,
        isElite: json['isElite'] == true,
        createdAt: DateTime.tryParse('${json['createdAt']}'),
        raw: json,
      );

  /// Everything the server sent, so nothing is lost when the account is cached.
  Map<String, dynamic> toJson() => raw.isNotEmpty
      ? raw
      : {
          'id': id,
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phoneCountryCode': phoneCountryCode,
          'phoneNumber': phoneNumber,
          'preferredLanguage': preferredLanguage,
          'zipCode': zipCode,
          'profilePicture': profilePicture,
          'role': role,
          'roles': roles,
          'accountStatus': accountStatus,
          'isVerified': isVerified,
          'dateOfBirth': dateOfBirth,
          'rating': '$rating',
          'reviewsCount': reviewsCount,
          'completedTasks': completedTasks,
          'isElite': isElite,
          'createdAt': createdAt?.toIso8601String(),
        };

  String get fullName => '$firstName $lastName'.trim();

  /// `+212612345678` — what the UI shows and what the OTP screen echoes back.
  /// Empty when there is no number, rather than a bare dial code.
  String get fullPhoneNumber =>
      phoneNumber.isEmpty ? '' : '$phoneCountryCode$phoneNumber';

  bool get isPendingVerification => accountStatus == 'pending_verification';
}
