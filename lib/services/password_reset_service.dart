import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Authentications/ForgotPassword/model/auth_message_response.dart';
import 'package:latache/Authentications/ForgotPassword/model/forgot_password_request.dart';
import 'package:latache/Authentications/ForgotPassword/model/reset_password_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

class PasswordResetService {
  late final IDio _dio;

  PasswordResetService(this._dio);

  /// Asks the backend to email a six-digit reset code.
  ///
  /// The reply is deliberately vague — "If an eligible account exists..." — so
  /// an unknown address is indistinguishable from a known one. Pass that
  /// message straight through rather than claiming the email was sent.
  Future<AuthMessageResponse> forgotPassword({
    required ForgotPasswordRequest request,
  }) async {
    log(
      "body....${request.toJson()}",
      name: "forgotPassword | PasswordResetService",
    );
    return _post(
      () => _dio.iForgetPassword(FORGOT_PASSWORD, data: request.toJson()),
      fallback: appText.errResetCodeNotSent,
      tag: 'forgotPassword',
    );
  }

  /// Exchanges the emailed code for a new password.
  Future<AuthMessageResponse> resetPassword({
    required ResetPasswordRequest request,
  }) async {
    log(
      "body....${request.toRedactedJson()}",
      name: "resetPassword | PasswordResetService",
    );
    return _post(
      () => _dio.iResetPassword(RESET_PASSWORD, data: request.toJson()),
      fallback: appText.errPasswordNotReset,
      tag: 'resetPassword',
    );
  }

  /// Both endpoints answer with the same envelope and fail the same way, so
  /// the send-parse-check cycle lives here once.
  Future<AuthMessageResponse> _post(
    Future<dynamic> Function() send, {
    required String fallback,
    required String tag,
  }) async {
    dynamic result;
    try {
      result = await send();
    } catch (e) {
      final error = ApiError.from(e);
      log(
        "failed....${error.statusCode} ${error.displayMessage}",
        name: "$tag | catch | PasswordResetService",
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final response = AuthMessageResponse.fromJson(
      Map<String, dynamic>.from(result),
    );
    if (!response.success) {
      throw ApiError(
        message: response.message.isEmpty ? fallback : response.message,
      );
    }
    return response;
  }
}
