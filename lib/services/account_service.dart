import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The fields `PATCH /api/auth/me` accepts.
///
/// Only what the Personal Information form can change: the email and the role
/// are not editable here, and sending them would be asking the backend to
/// ignore them.
class UpdateProfileRequest {
  const UpdateProfileRequest({
    this.firstName,
    this.lastName,
    this.phoneCountryCode,
    this.phoneNumber,
    this.profilePicture,
    this.preferredLanguage,
    this.bio,
  });

  final String? firstName;
  final String? lastName;
  final String? phoneCountryCode;
  final String? phoneNumber;
  final String? profilePicture;
  final String? preferredLanguage;

  /// Sent as an empty string to clear it.
  final String? bio;

  /// A field the user did not touch is left out entirely — a PATCH should not
  /// have to restate what it is not changing, and sending an empty string
  /// would clear it.
  Map<String, dynamic> toJson() => {
    if (firstName != null) 'firstName': firstName,
    if (lastName != null) 'lastName': lastName,
    if (phoneCountryCode != null) 'phoneCountryCode': phoneCountryCode,
    if (phoneNumber != null) 'phoneNumber': phoneNumber,
    if (profilePicture != null) 'profilePicture': profilePicture,
    if (preferredLanguage != null) 'preferredLanguage': preferredLanguage,
    if (bio != null) 'bio': bio,
  };

  bool get isEmpty => toJson().isEmpty;
}

/// The signed-in account: `GET /api/auth/me` and `PATCH /api/auth/me`.
///
/// Both answer with the same `{success, data: {user, profiles}, message}`
/// envelope the login endpoint uses, so the account comes back as the same
/// [AuthUser] the rest of the app already stores.
class AccountService {
  AccountService(this._dio);

  final IDio _dio;

  Future<AuthUser> me() async {
    dynamic result;
    try {
      result = await _dio.iGet(AUTH_ME);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'me | catch | AccountService',
      );
      throw error;
    }
    return _readUser(result, fallback: appText.errCouldNotLoadAccount);
  }

  /// Updates the account and hands back what the server now holds — which is
  /// the version the app caches, not the one it sent.
  Future<AuthUser> updateMe(UpdateProfileRequest request) async {
    if (request.isEmpty) {
      throw ApiError(message: appText.errNothingToSave);
    }
    log('body....${request.toJson()}', name: 'updateMe | AccountService');

    dynamic result;
    try {
      result = await _dio.iPatch(AUTH_ME, data: request.toJson());
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'updateMe | catch | AccountService',
      );
      throw error;
    }
    return _readUser(result, fallback: appText.errCouldNotSaveProfileDot);
  }

  /// Unwraps the shared envelope. A 200 that says `success: false`, or one with
  /// no user in it, is a failure — not an empty account to render.
  AuthUser _readUser(dynamic result, {required String fallback}) {
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    final Map<String, dynamic> body = Map<String, dynamic>.from(result);

    if (body.containsKey('success') && body['success'] != true) {
      final String message = body['message']?.toString() ?? '';
      throw ApiError(message: message.isEmpty ? fallback : message);
    }

    final Object? data = body['data'];
    final Object? user = data is Map ? data['user'] : null;
    if (user is! Map) throw ApiError(message: fallback);

    return AuthUser.fromJson(
      withRoleFigures(
        Map<String, dynamic>.from(user),
        data is Map ? data['profiles'] : null,
      ),
    );
  }

  /// Puts the active role's own rating and review count on [user].
  ///
  /// `user.rating` and `user.reviewsCount` are a summary kept for older
  /// clients, and for an account that is also a tasker they hold the *tasker's*
  /// figures — so a customer with a 4.5 rating read 0.0. The numbers for the
  /// role actually in use are in `profiles.<role>`, which is where they are
  /// taken from here. `completedTasks` follows only if that block carries one:
  /// the user-level count is the tasker's, and a customer's is not sent yet.
  ///
  /// Done on the response itself, before it is parsed, so the cached copy of
  /// the account holds the same corrected figures.
  static Map<String, dynamic> withRoleFigures(
    Map<String, dynamic> user,
    Object? profiles,
  ) {
    if (profiles is! Map) return user;
    final String role = (user['activeRole'] ?? user['role'] ?? '').toString();
    final Object? own = profiles[role];
    if (own is! Map) return user;

    final Map<String, dynamic> merged = Map<String, dynamic>.from(user);
    if (own.containsKey('rating')) merged['rating'] = own['rating'];
    if (own.containsKey('reviewsCount')) {
      merged['reviewsCount'] = own['reviewsCount'];
    }
    if (own.containsKey('completedTasks')) {
      merged['completedTasks'] = own['completedTasks'];
    }
    return merged;
  }
}
