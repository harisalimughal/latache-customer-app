import 'dart:developer';

import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';


class SignupApiService {
  late final IDio _dio;

  SignupApiService(this._dio);

  Future<dynamic> signup({
    required dynamic signUpRequest,
    required SignUpViewModel provider,
  }) async {
    try {
      provider.setSignupLoading(true);

      var result = await _dio.iSignup(SIGN_UP, data: signUpRequest);
      log("$result.d", name:"signup | SignupApiService");
      provider.setSignupLoading(false);
      SignupResponse signupResponse = SignupResponse.fromJson(result);
      if (signupResponse.status == true) {
      provider.onSuccess('${signupResponse.message}', 'login');


      } else {
        provider.onError("${signupResponse.status}");
      }
    } catch (e) {
      provider.setSignupLoading(false);

      return '';
    }
  }




}
