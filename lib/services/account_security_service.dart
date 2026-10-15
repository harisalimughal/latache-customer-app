import 'dart:developer';

import 'package:latache/Profile/model/account_session.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// What the Privacy & Security screen can do to the account: change its
/// password, see where it is signed in, and sign devices out.
///
/// All four need the customer's bearer token, which [IDio] attaches.
class AccountSecurityService {
  AccountSecurityService(this._dio);

  final IDio _dio;

  /// `PATCH /api/auth/change-password`.
  ///
  /// A wrong current password is a 401, an unchanged one a 400, and a new one
  /// the server finds too weak a 400 with field errors — all arrive as an
  /// [ApiError]. On success the server has already ended every session.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _send(
      () => _dio.iPatch(
        AUTH_CHANGE_PASSWORD,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      ),
      'changePassword',
    );
  }

  /// `GET /api/auth/sessions`, newest activity first.
  Future<List<AccountSession>> sessions() async {
    final dynamic result = await _send(
      () => _dio.iGet(AUTH_SESSIONS),
      'sessions',
    );
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    final Object? data = result['data'];
    final Object? list = data is Map ? data['sessions'] : null;
    final List<AccountSession> sessions = <AccountSession>[
      if (list is List)
        for (final Object? entry in list)
          if (entry is Map)
            AccountSession.fromJson(Map<String, dynamic>.from(entry)),
    ];
    sessions.sort((AccountSession a, AccountSession b) {
      final DateTime? x = a.lastActive;
      final DateTime? y = b.lastActive;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });
    return sessions;
  }

  /// `DELETE /api/auth/sessions/:id`.
  Future<void> revoke(String id) =>
      _send(() => _dio.iDelete(authSession(id)), 'revoke');

  /// `POST /api/auth/sessions/logout-all`.
  Future<void> logoutAll() =>
      _send(() => _dio.iPost(AUTH_LOGOUT_ALL), 'logoutAll');

  Future<dynamic> _send(Future<dynamic> Function() call, String tag) async {
    try {
      return await call();
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | AccountSecurityService',
      );
      throw error;
    }
  }
}
