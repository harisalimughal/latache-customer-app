import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Home/model/tasker.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The customer's saved taskers: `GET`, `POST` and `DELETE` on
/// `/api/favorites/taskers`.
///
/// The heart on every tasker card and on the profile is backed by these three
/// calls.
class FavoritesService {
  FavoritesService(this._dio);

  final IDio _dio;

  /// The most a page may hold. The endpoint accepts 1–100, and the Home load
  /// asks for the whole allowance: one request then fills the hearts on every
  /// card *and* the saved list, rather than a small page for one and a big one
  /// for the other.
  static const int maxPageSize = 100;

  /// `GET /api/favorites/taskers?page=&limit=` — one page of the saved list.
  ///
  /// Each row wraps the tasker in a favourite record (`{"id": "fav_001",
  /// "tasker": {...}, "createdAt": ...}`), so the tasker is unwrapped here and
  /// comes back as the same [Tasker] every other screen works with, already
  /// hearted. The paging fields come back too, so the Saved Taskers screen
  /// knows whether there is another page to ask for.
  Future<PagedResponse<Tasker>> favorites({
    int page = 1,
    int limit = 20,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        FAVORITE_TASKERS,
        queryParameters: {
          // Clamped to what the endpoint accepts, so a bad caller gets the
          // nearest valid page rather than a 400.
          'page': page < 1 ? 1 : page,
          'limit': limit.clamp(1, maxPageSize),
        },
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'favorites | catch | FavoritesService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final PagedResponse<Tasker?> paged = PagedResponse.fromJson(
      Map<String, dynamic>.from(result),
      (item) {
        final Object? tasker = item['tasker'];
        if (tasker is! Map) return null;
        return Tasker.fromJson(Map<String, dynamic>.from(tasker))
            .copyWith(isFavorite: true);
      },
    );
    return PagedResponse<Tasker>(
      // A record whose tasker is missing — deleted since it was saved — is
      // dropped rather than drawn as a blank card.
      items: paged.items.whereType<Tasker>().toList(growable: false),
      page: paged.page,
      limit: paged.limit,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// The ids alone, which is all the list screens need to draw a filled heart.
  Future<Set<String>> favoriteIds() async {
    final PagedResponse<Tasker> saved = await favorites(limit: maxPageSize);
    return saved.items.map((tasker) => tasker.id).toSet();
  }

  /// `POST /api/favorites/taskers/:taskerId`.
  Future<void> add(String taskerId) =>
      _write(() => _dio.iPost(favoriteTasker(taskerId)), tag: 'add');

  /// `DELETE /api/favorites/taskers/:taskerId`.
  Future<void> remove(String taskerId) =>
      _write(() => _dio.iDelete(favoriteTasker(taskerId)), tag: 'remove');

  /// Both writes answer with a small acknowledgement nothing on screen reads —
  /// the heart has already flipped — so only the failure matters here.
  Future<void> _write(
    Future<dynamic> Function() send, {
    required String tag,
  }) async {
    try {
      await send();
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | FavoritesService',
      );
      throw error;
    }
  }
}
