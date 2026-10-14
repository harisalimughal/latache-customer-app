import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/sdk/network/utils/config.dart';

/// The orderings `GET /api/taskers` accepts on `sort=`. The exact spelling is
/// validated by the backend, so these strings are the contract — do not
/// prettify them.
enum TaskerSort { nearest, priceAsc, priceDesc, ratingDesc, completedDesc }

extension TaskerSortX on TaskerSort {
  String get value => switch (this) {
    TaskerSort.nearest => 'nearest',
    TaskerSort.priceAsc => 'price_asc',
    TaskerSort.priceDesc => 'price_desc',
    TaskerSort.ratingDesc => 'rating_desc',
    TaskerSort.completedDesc => 'completed_desc',
  };

  String get label => switch (this) {
    TaskerSort.nearest => 'Nearest',
    TaskerSort.priceAsc => 'Lowest Price',
    TaskerSort.priceDesc => 'Highest Price',
    TaskerSort.ratingDesc => 'Top Rated',
    TaskerSort.completedDesc => 'Most Booked',
  };
}

/// What the Availability block of the filter sheet is asking for.
///
/// The endpoint takes a single `date` (optionally narrowed by `startTime` and
/// `endTime`), so "any day this week" is not something it can be asked. The
/// three choices here are the ones that map onto a real parameter: no date at
/// all, today, or a day the user names.
enum AvailabilityChoice { flexible, today, pickDate }

/// Everything the "Available Taskers" screen is currently asking the backend
/// for, in one immutable object.
///
/// It is the single thing the filter sheet returns and the service turns into
/// a query string, so a filter cannot be applied to the list without being
/// applied to the request as well.
///
/// One field, [minRating], is deliberately *not* sent: rating ranges are not a
/// supported `GET /api/taskers` parameter in the current backend even though
/// the design offers them, so it is applied client-side by [matches]. Every
/// other filter is server-side.
@immutable
class TaskerQuery {
  const TaskerQuery({
    this.serviceSlug = '',
    this.search = '',
    this.latitude,
    this.longitude,
    this.radiusKm = DEFAULT_SEARCH_RADIUS_KM,
    this.sort = TaskerSort.nearest,
    this.isElite = false,
    this.minPrice,
    this.maxPrice,
    this.availability = AvailabilityChoice.flexible,
    this.date,
    this.startTime = '',
    this.endTime = '',
    this.minRating = 0,
    this.page = 1,
    this.limit = TASKER_PAGE_LIMIT,
  });

  final String serviceSlug;
  final String search;

  final double? latitude;
  final double? longitude;
  final int radiusKm;

  final TaskerSort sort;

  /// `isElite=true` when set. Left off entirely when false, so the user is not
  /// silently asking for non-elite taskers only.
  final bool isElite;

  final double? minPrice;
  final double? maxPrice;

  final AvailabilityChoice availability;

  /// The day being asked for. Non-null exactly when [availability] names one.
  final DateTime? date;

  /// "HH:mm". [endTime] requires [startTime], and both require [date] — the
  /// backend rejects the combination otherwise, which [toQueryParameters]
  /// enforces rather than trusting the caller.
  final String startTime;
  final String endTime;

  /// Client-side only. 0 means "Any".
  final double minRating;

  final int page;
  final int limit;

  bool get hasPriceFilter => minPrice != null || maxPrice != null;
  bool get hasRatingFilter => minRating > 0;
  bool get hasDateFilter => date != null;

  /// Whether anything is narrowing the results beyond the plain nearby search.
  /// This is what lights the "Filters" chip up.
  bool get isFiltered =>
      isElite ||
      hasPriceFilter ||
      hasRatingFilter ||
      hasDateFilter ||
      radiusKm != DEFAULT_SEARCH_RADIUS_KM;

  /// How many filters are active, for the little count on the chip.
  int get activeCount => [
    isElite,
    hasPriceFilter,
    hasRatingFilter,
    hasDateFilter,
    radiusKm != DEFAULT_SEARCH_RADIUS_KM,
  ].where((active) => active).length;

  /// The query string for `GET /api/taskers`.
  ///
  /// Only what the user actually chose is sent: an absent filter is an absent
  /// parameter, never a parameter with a neutral value, which is what keeps
  /// the backend's own defaults in charge of everything untouched.
  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> params = {
      'page': page,
      'limit': limit,
      'sort': sort.value,
      'radius': radiusKm,
    };

    // The search is centred on the user's location; the API guide's test
    // coordinates stand in until a place with coordinates has been picked.
    params['lat'] = latitude ?? FALLBACK_LATITUDE;
    params['lng'] = longitude ?? FALLBACK_LONGITUDE;

    if (serviceSlug.isNotEmpty) params['serviceSlug'] = serviceSlug;
    if (search.trim().isNotEmpty) params['search'] = search.trim();
    if (isElite) params['isElite'] = true;
    if (minPrice != null) params['minPrice'] = minPrice!.round();
    if (maxPrice != null) params['maxPrice'] = maxPrice!.round();

    if (date != null) {
      params['date'] = TaskerAvailability.formatDate(date!);
      // endTime requires startTime, and the pair is meaningless without the
      // date above — so the window is only ever sent whole.
      if (startTime.isNotEmpty) {
        params['startTime'] = startTime;
        if (endTime.isNotEmpty) params['endTime'] = endTime;
      }
    }

    return params;
  }

  /// The one filter the endpoint cannot apply. Run over the returned page so
  /// the list matches what the sheet promised.
  bool matches(Tasker tasker) =>
      minRating <= 0 || tasker.rating >= minRating - 0.001;

  /// `copyWith` cannot clear a nullable field, so the three that can be unset
  /// take explicit flags. Clearing the date clears its time window with it —
  /// a start time on no day is not something the backend accepts.
  TaskerQuery copyWith({
    String? serviceSlug,
    String? search,
    double? latitude,
    double? longitude,
    int? radiusKm,
    TaskerSort? sort,
    bool? isElite,
    double? minPrice,
    double? maxPrice,
    AvailabilityChoice? availability,
    DateTime? date,
    String? startTime,
    String? endTime,
    double? minRating,
    int? page,
    int? limit,
    bool clearPrice = false,
    bool clearDate = false,
  }) => TaskerQuery(
    serviceSlug: serviceSlug ?? this.serviceSlug,
    search: search ?? this.search,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radiusKm: radiusKm ?? this.radiusKm,
    sort: sort ?? this.sort,
    isElite: isElite ?? this.isElite,
    minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
    maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
    availability:
        availability ??
        (clearDate ? AvailabilityChoice.flexible : this.availability),
    date: clearDate ? null : (date ?? this.date),
    startTime: clearDate ? '' : (startTime ?? this.startTime),
    endTime: clearDate ? '' : (endTime ?? this.endTime),
    minRating: minRating ?? this.minRating,
    page: page ?? this.page,
    limit: limit ?? this.limit,
  );

  /// Everything the user can set from the filter sheet, back to its defaults.
  /// The trade, the search text, the sort and where the user is standing are
  /// not the sheet's to reset.
  TaskerQuery reset() => TaskerQuery(
    serviceSlug: serviceSlug,
    search: search,
    latitude: latitude,
    longitude: longitude,
    sort: sort,
    limit: limit,
  );
}
