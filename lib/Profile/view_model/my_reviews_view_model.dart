import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Profile/model/profile_review.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/reviews_service.dart';

/// Which reviews the My Reviews screen shows.
enum ReviewsView {
  /// What taskers wrote about this customer.
  aboutMe('received'),

  /// What this customer wrote about taskers; these can be changed or removed.
  written('given');

  const ReviewsView(this.apiValue);
  final String apiValue;
}

/// The reviews behind one tab, a page at a time.
class _ReviewList {
  final List<ProfileReview> items = [];
  int page = 0;
  bool hasMore = true;
  bool loading = false;
  bool loadedOnce = false;
  String? error;
}

/// Backs the customer's My Reviews screen: the reviews taskers wrote about
/// them, with the average and how the stars are spread (which also filters
/// the list), and the ones they wrote, which can be edited or deleted.
class MyReviewsViewModel extends ChangeNotifier {
  MyReviewsViewModel({ReviewsService? reviews})
    : _api = reviews ?? ReviewsService(FlutterDio());

  final ReviewsService _api;

  static const int pageSize = 20;

  final Map<ReviewsView, _ReviewList> _lists = {
    for (final ReviewsView v in ReviewsView.values) v: _ReviewList(),
  };

  ReviewsView _view = ReviewsView.aboutMe;
  ReviewsView get view => _view;

  _ReviewList get _current => _lists[_view]!;

  List<ProfileReview> get items => List.unmodifiable(_current.items);
  bool get loading => _current.loading && _current.items.isEmpty;
  bool get loadingMore => _current.loading && _current.items.isNotEmpty;
  String? get error => _current.error;

  // The overall figures, from the unfiltered About me list.
  double _average = 0;
  double get averageRating => _average;
  int _total = 0;
  int get reviewCount => _total;

  /// Reviews received per star count, 5 down to 1; empty until loaded.
  Map<int, int> _breakdown = const {};
  Map<int, int> get ratingBreakdown => _breakdown;

  /// Only the About me reviews with this many stars; null for all.
  int? _ratingFilter;
  int? get ratingFilter => _ratingFilter;

  bool _busy = false;
  bool get busy => _busy;

  Future<void> init() async {
    await Future.wait([refresh(), loadRatingBreakdown()]);
  }

  Future<void> select(ReviewsView view) async {
    if (_view == view) return;
    _view = view;
    notifyListeners();
    if (!_current.loadedOnce) await refresh();
  }

  Future<void> filter(int? stars) async {
    _ratingFilter = _ratingFilter == stars ? null : stars;
    notifyListeners();
    await _load(ReviewsView.aboutMe, reset: true);
  }

  Future<void> refresh() async {
    await _load(_view, reset: true);
    if (_view == ReviewsView.aboutMe) await loadRatingBreakdown();
  }

  Future<void> loadMore() async {
    if (_current.loading || !_current.hasMore) return;
    await _load(_view);
  }

  Future<void> loadRatingBreakdown() async {
    try {
      _breakdown = await _api.ratingBreakdown();
      notifyListeners();
    } catch (e) {
      log(ApiError.from(e).displayMessage, name: 'breakdown | MyReviewsViewModel');
    }
  }

  Future<void> _load(ReviewsView view, {bool reset = false}) async {
    final _ReviewList list = _lists[view]!;
    if (list.loading && !reset) return;
    list.loading = true;
    list.error = null;
    if (reset) {
      list.items.clear();
      list.page = 0;
      list.hasMore = true;
    }
    notifyListeners();
    final int? stars = view == ReviewsView.aboutMe ? _ratingFilter : null;
    try {
      final ProfileReviewPage page = await _api.page(
        view: view.apiValue,
        page: list.page + 1,
        limit: pageSize,
        rating: stars,
      );
      list.items.addAll(page.items);
      list.page = page.page;
      list.hasMore = page.hasMore;
      list.loadedOnce = true;
      if (view == ReviewsView.aboutMe && stars == null) {
        _average = page.averageRating;
        _total = page.totalItems;
      }
    } catch (e) {
      list.error = ApiError.from(e).displayMessage;
    } finally {
      list.loading = false;
      notifyListeners();
    }
  }

  /// Changes a review this customer wrote. Returns the message to show.
  Future<({bool ok, String message})> edit(
    ProfileReview review, {
    required int rating,
    String comment = '',
  }) => _run(() async {
    await _api.update(review.id, rating: rating, comment: comment);
    await _load(ReviewsView.written, reset: true);
  }, ok: appText.okReviewUpdated, failed: appText.errCouldNotUpdateReview);

  /// Removes a review this customer wrote.
  Future<({bool ok, String message})> delete(ProfileReview review) => _run(
    () async {
      await _api.delete(review.id);
      _lists[ReviewsView.written]!.items.removeWhere((r) => r.id == review.id);
    },
    ok: appText.okReviewDeleted,
    failed: appText.errCouldNotDeleteReview,
  );

  Future<({bool ok, String message})> _run(
    Future<void> Function() action, {
    required String ok,
    required String failed,
  }) async {
    if (_busy) return (ok: false, message: '');
    _busy = true;
    notifyListeners();
    try {
      await action();
      return (ok: true, message: ok);
    } catch (e) {
      final String reason = ApiError.from(e).displayMessage;
      return (ok: false, message: reason.isEmpty ? failed : reason);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
