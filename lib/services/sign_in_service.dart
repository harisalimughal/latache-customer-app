import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Authentications/SignIn/Model/LoginResponse.dart';
import 'package:latache/Authentications/SignIn/Model/login_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

class SignInApiService {
  late final IDio _dio;

  SignInApiService(this._dio);

  /// Signs a customer in.
  ///
  /// Returns the parsed 200 body. Throws an [ApiError] for everything else —
  /// wrong credentials (401), an account signing in under the wrong role
  /// (403), a locked account or a dead connection — so the caller has one
  /// message it can show the user.
  Future<LoginResponse> login({required LoginRequest request}) async {
    log(
      "body....${request.toRedactedJson()}",
      name: "login | SignInApiService",
    );

    dynamic result;
    try {
      result = await _dio.iLogin(Login, data: request.toJson());
    } catch (e) {
      final error = ApiError.from(e);
      log(
        "failed....${error.statusCode} ${error.displayMessage}",
        name: "login | catch | SignInApiService",
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final response = LoginResponse.fromJson(Map<String, dynamic>.from(result));
    if (!response.success) {
      throw ApiError(
        message: response.message.isEmpty
            ? appText.errCouldNotSignIn
            : response.message,
      );
    }
    return response;
  }
}
