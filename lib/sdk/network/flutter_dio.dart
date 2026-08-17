import 'dart:developer';


import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/utils/api_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

import 'dio_instance.dart';

class FlutterDio implements IDio {

  @override
  Future iGet(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    SharedPrefs _sharedPrefs = SharedPrefs();
    String accessCode = await _sharedPrefs.getAccessCode();
    var res = await dioInstance(accessCode).get(url);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iPost(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {

    try{
      log("response.........1", name: "iPost | FlutterDio");

      SharedPrefs _sharedPrefs = SharedPrefs();
      String accessCode = await _sharedPrefs.getAccessCode();

      log("response.........1", name: "iPost | FlutterDio");
      var res = await dioInstance(accessCode).post(url, data: data);
      log("response....2.....$res", name: "iPost | FlutterDio");
      var result = ApiResponse().dioResponse(res);
      return result;
    }catch(e){
      log("response....2.....${e.toString()}", name: "iPost | FlutterDio");

    }
  }

  @override
  Future iLogin(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    log("url....$url", name: "iLogin | FlutterDio");
    log("data....$data", name: "iLogin | FlutterDio");
    var res = await loginDioInstance().post(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iPut(
      String url, {
        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters
      }) async {
    var res = await dioInstance(queryParameters!['accessCode']).put(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iDelete(String url,
      {Map<String, dynamic>? data, Map<String, dynamic>? queryParameters}) async {
    var res = await dioInstance(queryParameters!['accessCode']).delete(url);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iSignup(String url, {data, Map<String, dynamic>? queryParameters}) async{
    log("data....1", name: "iSignup | FlutterDio");
    var res = await signupDioInstance().post(url, data: data);
    log("data....2${res.data}", name: "iSignup | FlutterDio");
    var result = ApiResponse().dioResponse(res);
    log("data....3$result", name: "iSignup | FlutterDio");
    return result;
  }

  @override
  Future iForgetPassword(String url, {data, Map<String, dynamic>? queryParameters}) async{

    log("url....=$url", name: "iSignup | FlutterDio");
    var res = await forgetPassDioInstance().post(url, data: data);
    log("data....2${res.data}", name: "iSignup | FlutterDio");
    var result = ApiResponse().dioResponse(res);
    log("data....3$result", name: "iSignup | FlutterDio");
    return result;

  }
}
