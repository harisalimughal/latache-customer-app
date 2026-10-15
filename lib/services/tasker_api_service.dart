import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// One page of tasker results, plus the currency the whole page is priced in.
class TaskerPage {
  const TaskerPage({
    required this.taskers,
    this.currency = Currency.fallback,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<Tasker> taskers;
  final Currency currency;
  final int page;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;
  bool get isEmpty => taskers.isEmpty;

  static const TaskerPage empty = TaskerPage(taskers: []);
}

/// The tasker endpoints: the search behind "Available Taskers", one profile,
/// its reviews and its published calendar.
///
/// All four take the customer bearer token, which [IDio] reads from storage.
class TaskerApiService {
  TaskerApiService(this._dio);

  final IDio _dio;

  /// `GET /api/taskers` — everyone matching [query].
  ///
  /// A nearby search that comes back empty is retried once at
  /// [WIDE_SEARCH_RADIUS_KM], per the API guide: an empty first page usually
  /// means the radius was too tight, not that nobody does this job.
  Future<TaskerPage> taskers(
    TaskerQuery query, {
    bool widenIfEmpty = true,
  }) async {
    final TaskerPage page = await _taskerPage(query);
    if (!widenIfEmpty ||
        page.taskers.isNotEmpty ||
        query.page > 1 ||
        query.radiusKm >= WIDE_SEARCH_RADIUS_KM) {
      return page;
    }
    log(
      'empty at ${query.radiusKm}km, retrying at ${WIDE_SEARCH_RADIUS_KM}km',
      name: 'taskers | TaskerApiService',
    );
    return _taskerPage(query.copyWith(radiusKm: WIDE_SEARCH_RADIUS_KM));
  }

  Future<TaskerPage> _taskerPage(TaskerQuery query) async {
    final Map<String, dynamic> params = query.toQueryParameters();
    log('query....$params', name: 'taskers | TaskerApiService');

    final Map<String, dynamic> body = await _get(
      TASKERS,
      params,
      tag: 'taskers',
    );

    final Currency currency = Currency.read(body['currency']);
    final PagedResponse<Tasker> paged = PagedResponse.fromJson(
      body,
      (item) => Tasker.fromJson(
        item,
        currency: currency,
        serviceSlug: query.serviceSlug,
      ),
    );

    // The rating range the design offers is not a parameter this endpoint
    // supports, so it is the one filter applied here rather than by the
    // backend. Everything else in [query] came back already narrowed.
    final List<Tasker> matching = paged.items
        .where(query.matches)
        .toList(growable: false);

    return TaskerPage(
      taskers: matching,
      currency: currency,
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// `GET /api/taskers/:id` — the full profile.
  ///
  /// [serviceSlug] picks which of the tasker's trades is shown as the primary
  /// one, so a profile opened from a cleaning search is priced as a cleaner.
  Future<Tasker> tasker(String id, {String serviceSlug = ''}) async {
    final Map<String, dynamic> body = await _get(taskerById(id), {
      if (serviceSlug.isNotEmpty) 'serviceSlug': serviceSlug,
    }, tag: 'tasker');
    return Tasker.fromJson(body, serviceSlug: serviceSlug);
  }

  /// `GET /api/taskers/:id/reviews` — the reviews block on the profile.
  Future<TaskerReviewPage> reviews(
    String id, {
    int page = 1,
    int limit = 20,
    int? rating,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    // Optional star filter — left off entirely when the caller wants them all.
    if (rating != null) query['rating'] = rating;

    final Map<String, dynamic> body = await _get(
      taskerReviews(id),
      query,
      tag: 'reviews',
    );
    return TaskerReviewPage.fromJson(body);
  }

  /// `GET /api/taskers/:id/availability` — the days and slots behind the
  /// "Select Date & Time" step.
  Future<TaskerAvailability> availability(String id) async {
    final Map<String, dynamic> body = await _get(
      taskerAvailability(id),
      const {},
      tag: 'availability',
    );
    return TaskerAvailability.fromJson(body);
  }

  /// The send-parse-check cycle all four calls share: anything the network
  /// layer throws becomes an [ApiError], and a body that is not a JSON object
  /// is treated as a failure rather than parsed into an empty result.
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
        name: '$tag | catch | TaskerApiService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
