import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/dio_instance.dart';
import 'package:latache/sdk/network/utils/config.dart';

/// Where the tokens live, behind a seam so the refresh rules can be tested.
abstract class TokenStore {
  Future<String> accessToken();
  Future<String> refreshToken();
  Future<bool> isGuest();
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> saveGuestToken(String accessToken);
}

class PrefsTokenStore implements TokenStore {
  const PrefsTokenStore();

  @override
  Future<String> accessToken() async =>
      ((await SharedPrefs().getAccessCode()) ?? '').toString();

  @override
  Future<String> refreshToken() async =>
      ((await SharedPrefs().getJWTToken()) ?? '').toString();

  @override
  Future<bool> isGuest() => SharedPrefs().getIsGuest();

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    await SharedPrefs().saveAccessCode(accessToken);
    await SharedPrefs().saveJWTToken(jwtToken: refreshToken);
  }

  @override
  Future<void> saveGuestToken(String accessToken) =>
      SharedPrefs().saveAccessCode(accessToken);
}

/// Gets a new access token when the stored one has expired (1 day on this
/// backend), so a phone that kept the app open overnight keeps working
/// instead of failing every call — and every socket reconnect — with a 401.
///
/// **One refresh at a time.** Refresh tokens rotate, and the backend treats a
/// refresh token used twice as stolen: it revokes every session on the
/// account. So when several calls hit a 401 together, they all wait on the
/// same refresh rather than each spending the token.
class TokenRefresher {
  TokenRefresher({
    TokenStore? store,
    Future<Map<String, dynamic>> Function(String refreshToken)? refreshCall,
    Future<Map<String, dynamic>> Function()? guestCall,
  }) : _store = store ?? const PrefsTokenStore(),
       _refreshCall = refreshCall ?? _postRefresh,
       _guestCall = guestCall ?? _postGuestToken;

  static TokenRefresher shared = TokenRefresher();

  final TokenStore _store;
  final Future<Map<String, dynamic>> Function(String) _refreshCall;
  final Future<Map<String, dynamic>> Function() _guestCall;

  Future<bool>? _inFlight;

  /// Makes sure the stored access token is newer than [rejectedToken], the one
  /// a request was just refused with. True when there is a token worth
  /// retrying with.
  Future<bool> renew(String rejectedToken) async {
    // Claimed before any await: a gap between checking and claiming is
    // exactly where two refreshes would slip through together.
    final Future<bool> attempt = _inFlight ??= _renew(rejectedToken);
    try {
      return await attempt;
    } finally {
      if (identical(_inFlight, attempt)) _inFlight = null;
    }
  }

  Future<bool> _renew(String rejectedToken) async {
    try {
      // Another call already renewed it after this request was sent: retry
      // with that one rather than spend the refresh token again.
      final String current = await _store.accessToken();
      if (current.isNotEmpty && current != rejectedToken) return true;

      if (await _store.isGuest()) {
        final Map<String, dynamic> body = _unwrap(await _guestCall());
        final String token = _text(body['accessToken'] ?? body['token']);
        if (token.isEmpty) return false;
        await _store.saveGuestToken(token);
        return true;
      }
      final String refresh = await _store.refreshToken();
      if (refresh.isEmpty) return false;
      final Map<String, dynamic> body = _unwrap(await _refreshCall(refresh));
      final String access = _text(body['accessToken']);
      final String rotated = _text(body['refreshToken']);
      if (access.isEmpty || rotated.isEmpty) return false;
      await _store.save(accessToken: access, refreshToken: rotated);
      log('access token refreshed', name: 'TokenRefresher');
      return true;
    } catch (e) {
      // Expired (30 days), revoked, or reused: this session is over. The
      // original 401 goes back to the caller; the next launch signs in again.
      log('refresh failed: $e', name: 'TokenRefresher');
      return false;
    }
  }

  /// The API wraps bodies as `{success, data, message}`; take `data` when
  /// it is there.
  static Map<String, dynamic> _unwrap(Map<String, dynamic> body) {
    final Object? data = body['data'];
    return data is Map ? Map<String, dynamic>.from(data) : body;
  }

  static String _text(Object? value) => value == null ? '' : value.toString();

  /// A plain instance with no bearer header, so the refresh call can never
  /// itself trigger a refresh.
  static Future<Map<String, dynamic>> _postRefresh(String refreshToken) async {
    final Response<dynamic> res = await loginDioInstance().post(
      AUTH_REFRESH,
      data: {'refreshToken': refreshToken},
    );
    return res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
  }

  static Future<Map<String, dynamic>> _postGuestToken() async {
    String deviceId = '';
    try {
      deviceId = await SharedPrefs().deviceId();
    } catch (_) {}
    final Response<dynamic> res = await loginDioInstance().post(
      GUEST_TOKEN,
      data: {if (deviceId.isNotEmpty) 'deviceId': deviceId},
    );
    return res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
  }
}

/// Sends a request with the stored access token and, if the server refuses
/// that token (401), renews it once and sends the request again.
Future<T> withFreshToken<T>(
  Future<T> Function(String accessToken) send, {
  TokenStore? store,
  TokenRefresher? refresher,
}) async {
  final TokenStore tokens = store ?? const PrefsTokenStore();
  final String token = await tokens.accessToken();
  try {
    return await send(token);
  } on DioException catch (e) {
    if (e.response?.statusCode != 401 || token.isEmpty) rethrow;
    if (!await (refresher ?? TokenRefresher.shared).renew(token)) rethrow;
    return send(await tokens.accessToken());
  }
}
