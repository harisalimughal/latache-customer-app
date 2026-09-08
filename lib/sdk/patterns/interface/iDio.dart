abstract class IDio {
  Future<dynamic> iGet(
    String url, {
    Map<String, dynamic>? queryParameters,
  });
  Future<dynamic> iPost(
    String url, {
   dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Partial updates. `PATCH /api/auth/me`, `PATCH /api/notifications/:id/read`
  /// and `PATCH /api/payments/methods/:id/default` all use it.
  Future<dynamic> iPatch(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });
  Future<dynamic> iLogin(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  });
  Future<dynamic> iSignup(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
      });

  Future<dynamic> iForgetPassword(
      String url, {
       dynamic data,
        Map<String, dynamic>? queryParameters,
      });

  Future<dynamic> iResetPassword(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
      });

  Future<dynamic> iPut(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  });
  Future<dynamic> iDelete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  });
}
