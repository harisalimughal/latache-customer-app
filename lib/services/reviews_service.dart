import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Profile/model/profile_review.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The reviews the customer writes about taskers:
///
/// * `GET /api/reviews?view=given` — the ones already written
/// * `POST /api/reviews/bookings/:bookingId` — one per finished booking
/// * `PATCH /api/reviews/:id` and `DELETE /api/reviews/:id`
class ReviewsService {
  ReviewsService(this._dio);

  final IDio _dio;

  Future<List<TaskReview>> given({int page = 1, int limit = 100}) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        REVIEWS,
        queryParameters: {'view': 'given', 'page': page, 'limit': limit},
      );
    } catch (e) {
      throw _failed(e, 'given');
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return PagedResponse<TaskReview>.fromJson(
      Map<String, dynamic>.from(result),
      TaskReview.fromApi,
    ).items;
  }

  /// `GET /api/reviews?view=given&bookingId=` — the review written for one
  /// booking, or null when there is none yet.
  Future<TaskReview?> forBooking(String bookingId) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        REVIEWS,
        queryParameters: {
          'view': 'given',
          'bookingId': int.tryParse(bookingId) ?? bookingId,
          'limit': 1,
        },
      );
    } catch (e) {
      throw _failed(e, 'forBooking');
    }
    if (result is! Map) return null;
    final List<TaskReview> items = PagedResponse<TaskReview>.fromJson(
      Map<String, dynamic>.from(result),
      TaskReview.fromApi,
    ).items;
    // The filter is new on the backend; an older server ignores it, so the
    // answer is checked rather than trusted.
    return items.where((r) => r.bookingId == bookingId).firstOrNull;
  }

  /// `GET /api/reviews` for the My Reviews screen: [view] is `received`
  /// (what taskers wrote about this customer) or `given`. [rating] keeps only
  /// the reviews with that many stars.
  Future<ProfileReviewPage> page({
    String view = 'received',
    int page = 1,
    int limit = 20,
    int? rating,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        REVIEWS,
        queryParameters: {
          'view': view,
          'page': page,
          'limit': limit,
          'rating': ?rating,
        },
      );
    } catch (e) {
      throw _failed(e, 'page');
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    final Map<String, dynamic> body = Map<String, dynamic>.from(result);
    final PagedResponse<ProfileReview> paged = PagedResponse.fromJson(
      body,
      ProfileReview.fromApi,
    );
    return ProfileReviewPage(
      items: paged.items,
      averageRating: num.tryParse('${body['averageRating']}')?.toDouble() ?? 0,
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// How many reviews of each star count, 5 down to 1: one small read per
  /// star, as the API counts per filter.
  Future<Map<int, int>> ratingBreakdown({String view = 'received'}) async {
    const List<int> stars = [5, 4, 3, 2, 1];
    final List<int> counts = await Future.wait([
      for (final int s in stars)
        page(view: view, rating: s, limit: 1).then((p) => p.totalItems),
    ]);
    return {for (int i = 0; i < stars.length; i++) stars[i]: counts[i]};
  }

  Future<TaskReview> create(
    String bookingId, {
    required int rating,
    String comment = '',
  }) async {
    try {
      return _read(
        await _dio.iPost(
          reviewForBooking(bookingId),
          data: _body(rating, comment),
        ),
      );
    } catch (e) {
      throw _failed(e, 'create');
    }
  }

  Future<TaskReview> update(
    String id, {
    required int rating,
    String comment = '',
  }) async {
    try {
      return _read(
        await _dio.iPatch(reviewById(id), data: _body(rating, comment)),
      );
    } catch (e) {
      throw _failed(e, 'update');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.iDelete(reviewById(id));
    } catch (e) {
      throw _failed(e, 'delete');
    }
  }

  Map<String, dynamic> _body(int rating, String comment) => {
    'rating': rating,
    if (comment.trim().isNotEmpty) 'comment': comment.trim(),
  };

  TaskReview _read(Object? result) {
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return TaskReview.fromApi(Map<String, dynamic>.from(result));
  }

  ApiError _failed(Object e, String tag) {
    final ApiError error = ApiError.from(e);
    log(
      'failed....${error.statusCode} ${error.displayMessage}',
      name: '$tag | catch | ReviewsService',
    );
    return error;
  }
}
