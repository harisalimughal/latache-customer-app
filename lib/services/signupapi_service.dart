import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Authentications/signup/model/signup_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

class SignupApiService {
  late final IDio _dio;

  SignupApiService(this._dio);

  /// Registers a customer account.
  ///
  /// Returns the parsed 201 body. Throws an [ApiError] for everything else —
  /// a duplicate email (409), a rejected field (400) or a dead connection —
  /// so the caller has one message it can show the user.
  Future<SignupResponse> signup({required SignupRequest request}) async {
    log(
      "body....${request.toRedactedJson()}",
      name: "signup | SignupApiService",
    );

    dynamic result;
    try {
      result = await _dio.iSignup(SIGN_UP, data: request.toJson());
    } catch (e) {
      final error = ApiError.from(e);
      log(
        "failed....${error.statusCode} ${error.displayMessage}",
        name: "signup | catch | SignupApiService",
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final response = SignupResponse.fromJson(Map<String, dynamic>.from(result));
    if (!response.success) {
      throw ApiError(
        message: response.message.isEmpty
            ? appText.errCouldNotCreateAccount
            : response.message,
      );
    }
    return response;
  }
}
