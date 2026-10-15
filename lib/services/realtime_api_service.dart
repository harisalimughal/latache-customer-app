import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// `GET /api/realtime/session` — the connection contract, and the ICE servers
/// a call needs. Fetched before every connection rather than hard-coded, so
/// the namespace or the TURN credentials can change without an app release.
class RealtimeApiService {
  RealtimeApiService(this._dio);

  final IDio _dio;

  Future<RealtimeSession> session() async {
    dynamic result;
    try {
      result = await _dio.iGet(REALTIME_SESSION);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'session | catch | RealtimeApiService',
      );
      throw error;
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return RealtimeSession.fromJson(Map<String, dynamic>.from(result));
  }
}
