import 'dart:developer';

import 'package:latache/Authentications/ForgotPassword/model/auth_message_response.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/core/device_label.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The two calls behind the "Verify your account" screen.
///
/// Both endpoints are public: the person is holding an emailed code, not a
/// session, so they go out through the unauthenticated POST rather than the one
/// that attaches and refreshes a token.
class EmailVerificationService {
  late final IDio _dio;

  EmailVerificationService(this._dio);

  /// `POST api/auth/verify-email` — exchanges the six-digit code for a
  /// verified account. The reply carries a fresh user and token pair, which is
  /// returned so a caller can use it; a wrong or expired code is a 400 and
  /// arrives as an [ApiError].
  Future<SignupResponse> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final Map<String, dynamic> body = {
      'email': email.trim(),
      'otp': otp,
      'device': deviceLabel(),
    };
    log(
      'verify for ${body['email']}',
      name: 'verifyEmail | EmailVerificationService',
    );

    final Map<String, dynamic> json = await _post(
      VERIFY_EMAIL,
      body,
      'verifyEmail',
    );
    final SignupResponse response = SignupResponse.fromJson(json);
    if (!response.success) {
      throw ApiError(
        message: response.message.isEmpty
            ? appText.errCouldNotVerifyAccount
            : response.message,
      );
    }
    return response;
  }

  /// `POST api/auth/resend-verification-email` — sends a new code. The reply
  /// is deliberately the same for every address, so it says nothing about
  /// whether the account exists; callers should not claim it did.
  Future<AuthMessageResponse> resendVerification({
    required String email,
  }) async {
    final Map<String, dynamic> body = {
      'email': email.trim(),
      'device': deviceLabel(),
    };
    final Map<String, dynamic> json = await _post(
      RESEND_VERIFICATION,
      body,
      'resendVerification',
    );
    final AuthMessageResponse response = AuthMessageResponse.fromJson(json);
    if (!response.success) {
      throw ApiError(
        message: response.message.isEmpty
            ? appText.errCouldNotResendCode
            : response.message,
      );
    }
    return response;
  }

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, dynamic> body,
    String tag,
  ) async {
    dynamic result;
    try {
      result = await _dio.iForgetPassword(url, data: body);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | EmailVerificationService',
      );
      throw error;
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
