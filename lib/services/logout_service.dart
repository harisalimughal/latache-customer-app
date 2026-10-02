import 'dart:developer';

import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// `POST api/auth/logout` — revokes this device's session on the server.
///
/// Without it, signing out only wipes local storage: the refresh token that was
/// issued stays valid until it expires. It is best effort — someone with no
/// connection must still be able to leave their account — so failure is logged
/// and swallowed, and the caller carries on clearing what is stored here.
class LogoutService {
  LogoutService(this._dio);

  final IDio _dio;

  Future<void> logout() async {
    try {
      await _dio.iPost(AUTH_LOGOUT).timeout(const Duration(seconds: 5));
    } catch (e) {
      log('server logout skipped: $e', name: 'logout | LogoutService');
    }
  }
}
