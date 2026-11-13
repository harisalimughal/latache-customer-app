import 'package:latache/core/device_identity.dart';
import 'package:dio/dio.dart';
import 'package:latache/sdk/network/api_logger.dart';
import 'package:latache/sdk/network/utils/config.dart';

/// The language every request asks for, as the API's `Accept-Language`.
///
/// Set whenever the customer picks a language, and read on each request. The
/// backend prefers the account's saved `preferredLanguage` over this header,
/// so it matters most before anyone has signed in — a guest browsing the
/// catalogue, and the sign-up and password-reset emails, which would
/// otherwise all arrive in English.
String _acceptLanguage = '';

void setRequestLanguage(String code) => _acceptLanguage = code;

/// Every request the app makes goes through one of the instances below, and
/// each of them carries [ApiLogger] — so a call is logged wherever it was made
/// from, including the auth paths that use their own instance.
Dio _instance({Map<String, dynamic>? headers}) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: BASE_URL,
      // Without these a dead connection hangs the spinner indefinitely, and the
      // customer retries into the login rate limit. Generous on receive, since
      // some calls (a quote, a photo upload) are genuinely slow.
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        ...?headers,
        if (_acceptLanguage.isNotEmpty) 'Accept-Language': _acceptLanguage,
      },
    ),
  );
  // Sign-in style requests also carry this install's id and phone model.
  dio.interceptors.add(DeviceIdentityInterceptor(dio));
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
