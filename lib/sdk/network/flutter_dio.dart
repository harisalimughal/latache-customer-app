import 'package:dio/dio.dart';
import 'package:latache/sdk/network/api_logger.dart';
import 'package:latache/sdk/network/utils/api_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

import 'dio_instance.dart';
import 'token_refresher.dart';

/// The app's [IDio]. Every method here goes through a Dio instance carrying
/// [ApiLogger], so requests, responses and failures are logged in one place
/// rather than by each method.
class FlutterDio implements IDio {
  @override
  Future iGet(String url, {Map<String, dynamic>? queryParameters}) async {
    var res = await withFreshToken(
      (token) => dioInstance(token).get(url, queryParameters: queryParameters),
    );

    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iPost(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      var res = await withFreshToken(
        (token) => dioInstance(token).post(
          url,
          // A multipart body is spent once sent, so a retry needs its own.
          data: data is FormData ? data.clone() : data,
          queryParameters: queryParameters,
          options: _options(headers),
        ),
      );
      var result = ApiResponse().dioResponse(res);
      return result;
    } catch (e) {
      // Rethrown rather than swallowed: a caller that got `null` back from a
      // failed POST would read it as an unexpected body and hide the real
      // reason the call failed. [ApiLogger] has already logged it.
      rethrow;
    }
  }

  @override
  Future iLogin(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await loginDioInstance().post(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iPatch(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    var res = await withFreshToken(
      (token) => dioInstance(token).patch(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _options(headers),
      ),
    );
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  /// Per-request headers, for the few calls that need one — the idempotency
  /// key on a wallet top-up, say. Null when there are none, so Dio keeps the
  /// instance's own headers untouched.
  Options? _options(Map<String, String>? headers) =>
      (headers == null || headers.isEmpty) ? null : Options(headers: headers);

  @override
  Future iPut(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await withFreshToken(
      (token) =>
          dioInstance(token)
              .put(url, data: data, queryParameters: queryParameters),
    );
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iDelete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await withFreshToken(
      (token) =>
          dioInstance(token)
              .delete(url, data: data, queryParameters: queryParameters),
    );
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iSignup(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await signupDioInstance().post(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iResetPassword(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await forgetPassDioInstance().post(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }

  @override
  Future iForgetPassword(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
  }) async {
    var res = await forgetPassDioInstance().post(url, data: data);
    var result = ApiResponse().dioResponse(res);
    return result;
  }
}
