import 'package:latache/sdk/network/utils/config.dart';
import 'package:dio/dio.dart';


Dio dioInstance(String accessCode) {

  Dio dio = Dio();
  BaseOptions options =  BaseOptions(
    baseUrl: BASE_URL,
    headers: {'Authorization': 'Bearer $accessCode',
      'x-api-key': '$Apikey',

    }

  );

  dio.options = options;
  return dio;
}

Dio loginDioInstance() {

  Dio dio = Dio();
  BaseOptions options =  BaseOptions(
    baseUrl: BASE_URL,
    headers: {
      'x-api-key': '$Apikey',


    }

  );

  dio.options = options;


  return dio;
}

Dio signupDioInstance() {

  Dio dio = Dio();
  BaseOptions options =  BaseOptions(
    baseUrl: BASE_URL,
    headers: {
      'x-api-key': '$Apikey',
    }
  );

  dio.options = options;


  return dio;
}

Dio forgetPassDioInstance() {

  Dio dio = Dio();
  BaseOptions options =  BaseOptions(
    baseUrl: BASE_URL,
  );

  dio.options = options;


  return dio;
}




