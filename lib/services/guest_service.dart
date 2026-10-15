import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// A browsing session for someone who has not signed up — the answer to
/// `POST /api/guest/token`.
///
/// The [token] is a bearer credential like any other, which is why it is
/// stored in the same slot as a signed-in user's: every service in the app
/// then authenticates a guest without being told one exists.
@immutable
class GuestSession {
  const GuestSession({
    required this.guestId,
    required this.token,
    this.expiresAt,
  });

  final String guestId;
  final String token;

  /// Null when the backend did not say. Treated as "no known expiry" rather
  /// than "expired", so a session is never thrown away on a missing field.
  final DateTime? expiresAt;

  /// A session with no token cannot authenticate anything, whatever else came
  /// back with it.
  bool get isUsable => token.isNotEmpty;

  /// True once the token has run out. A minute of slack absorbs clock skew
  /// between the device and the server, so the app renews just before the
  /// backend would start refusing rather than just after.
  bool get isExpired {
    final DateTime? expiry = expiresAt;
    if (expiry == null) return false;
    return DateTime.now().isAfter(expiry.subtract(const Duration(minutes: 1)));
  }

  bool get isLive => isUsable && !isExpired;

  factory GuestSession.fromJson(Map<String, dynamic> json) => GuestSession(
    guestId: asText(json['guestId']),
    token: asText(json['token']),
    expiresAt: DateTime.tryParse(asText(json['expiresAt']))?.toLocal(),
  );

  /// Rebuilt from what was stored, so a session survives a restart instead of
  /// a fresh token being minted on every launch.
  factory GuestSession.stored({
    required String guestId,
    required String token,
    required String expiresAt,
  }) => GuestSession(
    guestId: guestId,
    token: token,
    expiresAt: DateTime.tryParse(expiresAt),
  );
}

/// `POST /api/guest/token` — the one call the app can make with no credential.
class GuestService {
  GuestService(this._dio);

  final IDio _dio;

  /// Mints a browsing session.
  ///
  /// Sent through the **public** transport rather than the authenticated one:
  /// this is what a device with no credential calls, and attaching a stale or
  /// expired bearer to it would be offering a credential the endpoint has no
  /// use for. [deviceId] is optional and lets the backend recognise a
  /// returning install.
  Future<GuestSession> token({String deviceId = ''}) async {
    dynamic result;
    try {
      result = await _dio.iLogin(
        GUEST_TOKEN,
        data: {if (deviceId.isNotEmpty) 'deviceId': deviceId},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'token | catch | GuestService',
      );
      throw error;
    }

    // Accepts the bare object and the `{data: …}` envelope the auth endpoints
    // use, so this does not depend on which shape this route settled on.
    final Object? row = result is Map && result['data'] is Map
        ? result['data']
        : result;
    if (row is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final GuestSession session = GuestSession.fromJson(
      Map<String, dynamic>.from(row),
    );
    // A session without a token is not a session. Failing here rather than
    // storing it means the caller falls back to asking for a sign-in, instead
    // of every later call failing with a 401 it cannot explain.
    if (!session.isUsable) {
      throw ApiError(message: appText.errGuestSessionFailed);
    }
    return session;
  }
}
