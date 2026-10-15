import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The notification feed the bell opens, and the two ways to mark it read.
class NotificationsService {
  NotificationsService(this._dio);

  final IDio _dio;

  /// `GET /api/notifications`
  ///
  /// The backend paginates two ways — a page number and an opaque cursor — so
  /// both are offered. Pass [cursor] to continue from a previous page's
  /// `nextCursor`; otherwise [page] is used.
  Future<NotificationPage> notifications({
    NotificationCategory category = NotificationCategory.all,
    bool? unread,
    String cursor = '',
    int page = 1,
    int limit = FEED_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    // `all` is the absence of a filter rather than a category the backend
    // knows, so it is never sent.
    if (category != NotificationCategory.all) {
      query['category'] = category.value;
    }
    if (unread != null) query['unread'] = unread;
    if (cursor.isNotEmpty) query['cursor'] = cursor;

    log('query....$query', name: 'notifications | NotificationsService');
    final Map<String, dynamic> body = await _get(
      NOTIFICATIONS,
      query,
      tag: 'notifications',
    );
    return NotificationPage.fromJson(body);
  }

  /// `GET /api/notifications/unread-count` — just the badge number.
  ///
  /// Cheap enough to poll on its own when the full feed is not needed, which
  /// is what every header does.
  Future<int> unreadCount() async {
    final Map<String, dynamic> body = await _get(
      NOTIFICATIONS_UNREAD_COUNT,
      const {},
      tag: 'unreadCount',
    );
    return asInt(body['unreadCount']);
  }

  /// `PATCH /api/notifications/:id/read` — answers with the updated row.
  Future<AppNotification> markRead(String id) async {
    dynamic result;
    try {
      result = await _dio.iPatch(notificationRead(id));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'markRead | catch | NotificationsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return AppNotification.fromJson(Map<String, dynamic>.from(result));
  }

  /// `POST /api/notifications/read-all` — answers with how many it changed.
  Future<int> markAllRead() async {
    dynamic result;
    try {
      result = await _dio.iPost(NOTIFICATIONS_READ_ALL);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'markAllRead | catch | NotificationsService',
      );
      throw error;
    }
    return result is Map ? asInt(result['updated']) : 0;
  }

  /// `POST /api/notifications/push-tokens` — this device's FCM token, so the
  /// backend can push to it. Safe to repeat: the backend upserts by token, and
  /// moves a token to whichever account last registered it.
  Future<void> registerPushToken({
    required String token,
    required String platform,
    String deviceId = '',
  }) async {
    try {
      await _dio.iPost(
        NOTIFICATIONS_PUSH_TOKENS,
        data: {
          'token': token,
          'platform': platform,
          if (deviceId.isNotEmpty) 'deviceId': deviceId,
        },
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'registerPushToken | catch | NotificationsService',
      );
      throw error;
    }
  }

  /// `DELETE /api/notifications/push-tokens` — stop pushing to this device.
  /// Needs the bearer token, so it runs before the session is cleared.
  Future<void> removePushToken(String token) async {
    try {
      await _dio.iDelete(NOTIFICATIONS_PUSH_TOKENS, data: {'token': token});
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'removePushToken | catch | NotificationsService',
      );
      throw error;
    }
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> query, {
    required String tag,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(url, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | NotificationsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
