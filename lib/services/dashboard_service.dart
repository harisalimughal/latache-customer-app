import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Home/model/dashboard_overview.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// `GET /api/dashboard/overview` — the customer, their balance, their headline
/// metrics and their next task, in one call.
///
/// It is the first thing the Home tab asks for, because three things the app
/// used to guess at locally are stated here: the greeting name, the wallet
/// balance, and the numbers behind the Tasks tab's stat tiles.
class DashboardService {
  DashboardService(this._dio);

  final IDio _dio;

  Future<DashboardOverview> overview() async {
    dynamic result;
    try {
      result = await _dio.iGet(DASHBOARD_OVERVIEW);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'overview | catch | DashboardService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return DashboardOverview.fromJson(Map<String, dynamic>.from(result));
  }
}
