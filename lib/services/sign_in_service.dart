import 'dart:developer';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:dio/dio.dart';


class SignInApiService {
  late IDio iDio;

  SignInApiService(this.iDio);

  Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    var formData =
        FormData.fromMap({"user": email, "pass": password});

    try {
      log("url......data..=$formData", name: "login | SignInApiService");
      var result = iDio.iLogin(Login, data: formData);
      return result;
    } catch (e) {
      log("$e....data..=$formData", name: "login | catch | SignInApiService");
      return e;
    }
  }



  // Future<dynamic> forgetPassword({required String forgetEmail }) async{
  //   try{
  //
  //     log("$forgetEmail",name: "forgetPassword | SignInService");
  //
  //     var formData = FormData.fromMap({
  //       "email":"$forgetEmail",
  //     });
  //
  //     return iDio.iForgetPassword(FORGET_PASSWORD,data: formData);
  //
  //
  //   }catch(e){
  //     log("$e",name: "forgetPassword | catch |SignInService");
  //
  //     return e;
  //   }
  //
  // }

}
