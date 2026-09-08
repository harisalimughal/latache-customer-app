import 'package:dio/dio.dart';
import 'package:latache/sdk/network/api_logger.dart';
import 'package:latache/sdk/network/utils/config.dart';

/// Every request the app makes goes through one of the instances below, and
/// each of them carries [ApiLogger] — so a call is logged wherever it was made
/// from, including the auth paths that use their own instance.
Dio _instance({Map<String, dynamic>? headers}) {
  final Dio dio = Dio(
    BaseOptions(baseUrl: BASE_URL, headers: headers ?? const {}),
  );
  dio.interceptors.add(const ApiLogger());
  return dio;
}

/// Authenticated calls. [accessCode] is empty for a guest, which the
/// catalogue endpoints accept.
Dio dioInstance(String accessCode) => _instance(
  headers: {'Authorization': 'Bearer $accessCode', 'x-api-key': Apikey},
);

Dio loginDioInstance() => _instance(headers: {'x-api-key': Apikey});

Dio signupDioInstance() => _instance(headers: {'x-api-key': Apikey});

Dio forgetPassDioInstance() => _instance();
