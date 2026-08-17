abstract class IDio {
  Future<dynamic> iGet(
    String url, {
    Map<String, dynamic> queryParameters,
  });
  Future<dynamic> iPost(
    String url, {
   dynamic data,
    Map<String, dynamic> queryParameters,
  });
  Future<dynamic> iLogin(
    String url, {
    dynamic data,
    Map<String, dynamic> queryParameters,
  });
  Future<dynamic> iSignup(
      String url, {
        dynamic data,
        Map<String, dynamic> queryParameters,
      });

  Future<dynamic> iForgetPassword(
      String url, {
       dynamic data,
        Map<String, dynamic> queryParameters,
      });

  Future<dynamic> iPut(
    String url, {
    Map<String, dynamic> data,
    Map<String, dynamic> queryParameters,
  });
  Future<dynamic> iDelete(
    String url, {
    Map<String, dynamic> data,
    Map<String, dynamic> queryParameters,
  });
}
