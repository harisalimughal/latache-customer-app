import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Home/model/service_category.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// `GET /api/services` — the service catalogue behind the Home category grid.
///
/// Authenticated with the guest token, so it works before the user signs in.
class ServiceCatalogService {
  ServiceCatalogService(this._dio);

  final IDio _dio;

  /// The active service categories, newest paging fields and all.
  ///
  /// The Home grid asks for `page=1&limit=9`, which is exactly the nine tiles
  /// it draws. Throws an [ApiError] for anything that is not a usable body, so
  /// the caller has one message it can show the user.
  Future<PagedResponse<ServiceCategory>> services({
    int page = 1,
    int limit = HOME_CATEGORY_LIMIT,
    String search = '',
  }) async {
    final Map<String, dynamic> query = {
      'page': page,
      'limit': limit,
      if (search.trim().isNotEmpty) 'search': search.trim(),
    };
    log('query....$query', name: 'services | ServiceCatalogService');

    dynamic result;
    try {
      result = await _dio.iGet(SERVICES, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'services | catch | ServiceCatalogService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final PagedResponse<ServiceCategory> page_ = PagedResponse.fromJson(
      Map<String, dynamic>.from(result),
      ServiceCategory.fromJson,
    );
    // The grid is ordered by the backend's own `sortOrder` rather than by the
    // order the page happened to arrive in, so the same trades stay in the
    // same tiles between launches.
    final List<ServiceCategory> ordered = [...page_.items]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return PagedResponse<ServiceCategory>(
      items: ordered,
      page: page_.page,
      limit: page_.limit,
      totalItems: page_.totalItems,
      totalPages: page_.totalPages,
    );
  }
}
