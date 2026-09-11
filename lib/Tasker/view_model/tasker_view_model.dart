import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/model/task_stats.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/core/account_boot.dart';

/// The three segments under the reminder card.
enum TaskSegment { booked, history, reviews }

/// One bucket's worth of loaded bookings, and where its paging has got to.
///
/// Each bucket is fetched and paged on its own, so "show more" on History
/// cannot disturb what Booked Tasks is holding.
class BucketState {
  BucketState();

  List<Booking> bookings = const [];
  int page = 1;
  int totalPages = 1;
  int totalItems = 0;
  bool loading = false;
  bool loadingMore = false;

  /// True once a fetch has come back, successfully or not. It is what tells an
  /// empty list apart from a list that has not been asked for yet.
  bool loaded = false;

  bool get hasMore => page < totalPages;

  void apply(BookingPage page_, {bool append = false}) {
    bookings = append ? [...bookings, ...page_.bookings] : page_.bookings;
    page = page_.page;
    totalPages = page_.totalPages;
    totalItems = page_.totalItems;
    loaded = true;
  }
}

/// Backs the Tasks tab: header stats, the next-task reminder, the
/// booked/history/reviews segments and the previously-hired list.
///
/// It reads two endpoints:
///
/// * `GET /api/bookings?bucket=booked|ongoing|history` — the three lists
/// * `GET /api/bookings/next` — the reminder card
///
/// Everything else on the tab is derived from those rather than fetched
/// separately: the stat tiles, and the "Previously Hired" card, which is just
/// the counterparties on your finished bookings.
class TaskerViewModel extends ChangeNotifier with AccountBoot {
  /// The service is injected so tests can hand in a fake [IDio] without a
  /// network; in the app it is built on the shared [FlutterDio], which is what
  /// attaches the bearer token.
  TaskerViewModel({BookingsService? bookings})
    : _bookings = bookings ?? BookingsService(FlutterDio());

  final SharedPrefs _sharedPrefs = SharedPrefs();
  final BookingsService _bookings;

  TaskerView? _taskerView;

  void init({required TaskerView taskerView}) {
    taskerView.setViewModel(this);
    _taskerView = taskerView;
    boot();
  }

  @override
  bool get hasView => _taskerView != null;

  @override
  void settleWithoutAccount() => setLoading(false);

  void detach(TaskerView view) {
    if (identical(_taskerView, view)) _taskerView = null;
  }

  void _showError(String msg) => _taskerView?.showError(msg);
  void _showSuccess(String msg) => _taskerView?.showSuccess(msg);

  /// Every network failure ends here: the API's own message when it sent one,
  /// and the screen's fallback when it did not.
  void _showApiError(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    log('${apiError.statusCode} ${apiError.displayMessage}',
        name: 'TaskerViewModel');
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
  }

  // ---------------------------------------------------------------------------
  // Loading state.

  bool _loading = true;
  bool get loading => _loading;

  void setLoading(bool loading) {
    _loading = loading;
    notifyListeners();
  }

  String _userName = '';
  String get userName => _userName;

  // ---------------------------------------------------------------------------
  // The three buckets.

  final Map<BookingBucket, BucketState> _buckets = {
    for (final BookingBucket bucket in BookingBucket.values)
      bucket: BucketState(),
  };

  BucketState bucket(BookingBucket bucket) => _buckets[bucket]!;

  /// Upcoming bookings — the "Booked Tasks" segment.
  ///
  /// Two buckets in one list on purpose: a job in progress is neither history
  /// nor something the user should have to hunt for, so `ongoing` rides at the
  /// top of what is coming.
  List<Booking> get bookedTasks {
    final List<Booking> active = [...bucket(BookingBucket.ongoing).bookings]
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final List<Booking> upcoming = [...bucket(BookingBucket.booked).bookings]
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return [...active, ...upcoming];
  }

  /// Everything already finished or cancelled — the "History" segment, newest
  /// first, which is the order a history is read in.
  List<Booking> get historyTasks =>
      [...bucket(BookingBucket.history).bookings]
        ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

  /// The list the currently selected segment should render. Reviews have their
  /// own shape, so that segment is handled separately in the view.
  List<Booking> get visibleTasks =>
      _segment == TaskSegment.history ? historyTasks : bookedTasks;

  /// Whether the visible segment is still waiting on its first page.
  bool get segmentLoading => _segment == TaskSegment.history
      ? bucket(BookingBucket.history).loading
      : bucket(BookingBucket.booked).loading ||
            bucket(BookingBucket.ongoing).loading;

  /// Whether the visible segment has another page to ask for.
  bool get segmentHasMore => _segment == TaskSegment.history
      ? bucket(BookingBucket.history).hasMore
      : bucket(BookingBucket.booked).hasMore ||
            bucket(BookingBucket.ongoing).hasMore;

  bool get segmentLoadingMore => _segment == TaskSegment.history
      ? bucket(BookingBucket.history).loadingMore
      : bucket(BookingBucket.booked).loadingMore ||
            bucket(BookingBucket.ongoing).loadingMore;

  TaskSegment _segment = TaskSegment.booked;
  TaskSegment get segment => _segment;

  void setSegment(TaskSegment segment) {
    if (segment == _segment) return;
    _segment = segment;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Derived: the reminder, the stat tiles and the previously-hired list.

  TaskReminder? _reminder;
  TaskReminder? get reminder => _reminder;

  Booking? _nextBooking;

  /// The booking behind the reminder card, kept whole so its actions (chat,
  /// tracking) have the tasker and the job, not just the card's wording.
  Booking? get nextBooking => _nextBooking;

  List<TaskReview> _reviews = const [];
  List<TaskReview> get reviews => _reviews;

  /// Taskers already worked with, newest first and one row each — the same
  /// person hired three times is one entry, dated to the most recent job.
  List<PreviousTasker> get previousTaskers {
    final Map<String, PreviousTasker> byTasker = {};
    for (final Booking booking in historyTasks) {
      final String id = booking.counterparty.id;
      if (id.isEmpty || byTasker.containsKey(id)) continue;
      byTasker[id] = PreviousTasker.fromBooking(booking);
    }
    return byTasker.values.toList(growable: false);
  }

  /// The three tiles under the balance card.
  ///
  /// All derived from the buckets — there is no stats endpoint, and deriving
  /// them keeps the numbers in step with the lists underneath rather than
  /// letting the two drift.
  TaskStats get stats => TaskStats(
    // "Total Bookings / Active": what is booked plus what is running.
    totalBookings:
        bucket(BookingBucket.booked).totalItems +
        bucket(BookingBucket.ongoing).totalItems,
    averageRating: _averageTaskerRating,
    completionRate: _completionRate,
  );

  /// The average rating of the taskers on your bookings.
  ///
  /// Not the same thing as "your average rating" — no endpoint reports that —
  /// but it is a real number from real data, and it is the reading the tile's
  /// "/5.0" implies. Point it at a stats endpoint when one exists.
  double get _averageTaskerRating {
    final List<double> ratings = [
      for (final Booking booking in _allBookings)
        if (booking.counterparty.rating > 0) booking.counterparty.rating,
    ];
    if (ratings.isEmpty) return 0;
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }

  /// Of the bookings that have finished one way or the other, how many
  /// completed. A customer with no history yet gets 0 rather than a
  /// flattering 100%.
  int get _completionRate {
    final List<Booking> finished = [
      for (final Booking booking in bucket(BookingBucket.history).bookings)
        if (booking.status == BookingStatus.completed ||
            booking.status == BookingStatus.cancelled)
          booking,
    ];
    if (finished.isEmpty) return 0;
    final int completed = finished
        .where((b) => b.status == BookingStatus.completed)
        .length;
    return ((completed / finished.length) * 100).round();
  }

  List<Booking> get _allBookings => [
    for (final BucketState state in _buckets.values) ...state.bookings,
  ];

  // ---------------------------------------------------------------------------
  // Fetching.

  @override
  Future<void> load() async {
    markBooted();
    _loading = true;
    for (final BucketState state in _buckets.values) {
      state.loading = true;
    }
    notifyListeners();

    _userName = await _greetingName();

    // The four calls are independent: a failed bucket must not blank the other
    // two, and a missing reminder is not a reason to hide the lists. Run
    // together rather than in sequence — the tab is four round trips deep, and
    // serialising them would be four times the wait.
    await Future.wait([
      _loadReminder(),
      for (final BookingBucket bucket in BookingBucket.values)
        _loadBucket(bucket),
    ]);

    _reviews = await _fetchReviews();
    _loading = false;
    notifyListeners();
  }

  /// Pull-to-refresh on the Tasks tab.
  Future<void> refresh() => load();

  Future<void> _loadReminder() async {
    try {
      _nextBooking = await _bookings.nextBooking();
      _reminder = _nextBooking == null
          ? null
          : TaskReminder.fromBooking(_nextBooking!);
    } catch (e) {
      // The reminder is the one part of this tab that is genuinely optional:
      // failing to fetch it should not put an error toast over a screen full
      // of perfectly good bookings.
      log(ApiError.from(e).displayMessage,
          name: '_loadReminder | catch | TaskerViewModel');
      _nextBooking = null;
      _reminder = null;
    }
  }

  Future<void> _loadBucket(BookingBucket bucket) async {
    final BucketState state = _buckets[bucket]!;
    try {
      state.loading = true;
      final BookingPage page = await _bookings.bookings(bucket);
      state.apply(page);
    } catch (e) {
      state.bookings = const [];
      state.totalItems = 0;
      state.totalPages = 1;
      state.loaded = true;
      _showApiError(e, 'Could not load your ${bucket.value} tasks');
    } finally {
      state.loading = false;
      notifyListeners();
    }
  }

  /// Appends the next page of whichever buckets the visible segment is made
  /// of. The results already on screen stay exactly as they are on failure.
  Future<void> loadMore() async {
    final List<BookingBucket> buckets = _segment == TaskSegment.history
        ? const [BookingBucket.history]
        : const [BookingBucket.ongoing, BookingBucket.booked];

    await Future.wait([
      for (final BookingBucket bucket in buckets) _loadMoreBucket(bucket),
    ]);
  }

  Future<void> _loadMoreBucket(BookingBucket bucket) async {
    final BucketState state = _buckets[bucket]!;
    if (state.loading || state.loadingMore || !state.hasMore) return;
    try {
      state.loadingMore = true;
      notifyListeners();
      final BookingPage page = await _bookings.bookings(
        bucket,
        page: state.page + 1,
      );
      state.apply(page, append: true);
    } catch (e) {
      _showApiError(e, 'Could not load more tasks');
    } finally {
      state.loadingMore = false;
      notifyListeners();
    }
  }

  /// The greeting is cosmetic, so a storage hiccup falls back to a neutral
  /// name instead of taking the whole screen down with it.
  Future<String> _greetingName() async {
    try {
      // Bounded so a stalled storage read cannot hold the screen in its
      // loading state indefinitely.
      final Object? stored = await _sharedPrefs.getSignInName().timeout(
        const Duration(seconds: 5),
      );
      final String name = (stored ?? '').toString();
      return name.isEmpty ? 'there' : name;
    } catch (e) {
      log(e.toString(), name: '_greetingName | catch');
      return 'there';
    }
  }

  /// Actions on the reminder card. They only report back for now; wire them to
  /// chat / tracking / notification endpoints when those exist.
  ///
  /// [reminder] is the card it was pressed on — the carousel holds several —
  /// and defaults to the next booking's.
  Future<void> sendReminder([TaskReminder? reminder]) async {
    final TaskReminder? current = reminder ?? _reminder;
    if (current == null) return;
    _showSuccess('Reminder sent to ${current.taskerName}');
  }

  /// The most cards the carousel at the top of the tab pages through. It is a
  /// glance at what is coming, not a second list — Booked Tasks, just below,
  /// has every one.
  static const int maxUpcomingCards = 5;

  /// Every booking still ahead, soonest first, for the swipeable cards at the
  /// top of the tab — not just the one `GET /api/bookings/next` names.
  ///
  /// Built from what the tab has already fetched: the Ongoing bucket for jobs
  /// under way, which lead, since that is where someone is right now; then the
  /// Booked bucket's requests and bookings by date. The next booking is folded
  /// in too, in case it sits beyond the first page of Booked. So there is no
  /// extra request, and a card can never disagree with its row in the list.
  List<Booking> get upcomingBookings {
    final Map<String, Booking> byId = {};
    void add(Booking booking) => byId.putIfAbsent(booking.id, () => booking);

    final List<Booking> underway = [
      for (final Booking b in bucket(BookingBucket.ongoing).bookings)
        if (b.isActive) b,
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final List<Booking> ahead = [
      for (final Booking b in bucket(BookingBucket.booked).bookings)
        if (b.isUpcoming) b,
      if (_nextBooking != null && _nextBooking!.isUpcoming) _nextBooking!,
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    underway.forEach(add);
    ahead.forEach(add);
    // Nothing in the buckets — they failed, or are still empty — but the
    // next booking answered: that one card is still worth showing.
    if (byId.isEmpty && _nextBooking != null) add(_nextBooking!);
    return byId.values.take(maxUpcomingCards).toList(growable: false);
  }

  /// The Reviews segment is the one part of this tab still on seeded data:
  /// there is no endpoint for the reviews a *customer* has written.
  /// `GET /api/taskers/:id/reviews` answers with `view: "received"` — the
  /// reviews a tasker was given — which is a different list. Swap the body of
  /// this method the moment a written-reviews endpoint exists; nothing else
  /// has to change.
  Future<List<TaskReview>> _fetchReviews() async => [
    TaskReview(
      id: '1',
      taskerName: 'Omar Haddad',
      service: 'Carpentry',
      rating: 5,
      comment:
          'Turned up on time, cleaned up after himself and the shelves are '
          'perfectly level. Would book again.',
      createdAt: DateTime(2024, 11, 19),
    ),
    TaskReview(
      id: '2',
      taskerName: 'Marcus Jensen',
      service: 'Electrician',
      rating: 4.5,
      comment: 'Quick diagnosis on the fuse box and fair on the price.',
      createdAt: DateTime(2024, 9, 8),
    ),
  ];
}
