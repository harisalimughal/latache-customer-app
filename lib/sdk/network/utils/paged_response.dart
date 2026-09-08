/// The list envelope every paginated Latache endpoint answers with:
///
/// ```json
/// {"items": [...], "page": 1, "limit": 9, "totalItems": 20, "totalPages": 3}
/// ```
///
/// `/api/services`, `/api/taskers`, `/api/taskers/:id/reviews` and
/// `/api/favorites/taskers` all share it, so the paging fields are parsed once
/// here and each service only has to say how one item is read.
class PagedResponse<T> {
  const PagedResponse({
    required this.items,
    this.page = 1,
    this.limit = 0,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  /// True while there is another page to ask for, which is what a list screen
  /// checks before firing an "load more" request it cannot fill.
  bool get hasMore => page < totalPages;

  bool get isEmpty => items.isEmpty;

  /// [readItem] maps one raw entry; anything that is not a JSON object is
  /// skipped rather than throwing, so one malformed row cannot empty a page.
  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) readItem,
  ) {
    final Object? raw = json['items'];
    final List<T> items = [];
    if (raw is List) {
      for (final Object? entry in raw) {
        if (entry is Map) {
          items.add(readItem(Map<String, dynamic>.from(entry)));
        }
      }
    }

    return PagedResponse<T>(
      items: items,
      page: asInt(json['page'], fallback: 1),
      limit: asInt(json['limit']),
      // A backend that omits the count still has to describe a full page, or
      // the caller would think it had reached the end after the first request.
      totalItems: asInt(json['totalItems'], fallback: items.length),
      totalPages: asInt(json['totalPages'], fallback: 1),
    );
  }

  /// The empty page, used where a call is skipped rather than failed.
  static PagedResponse<T> empty<T>() => PagedResponse<T>(items: const []);
}

/// The three coercions the API models repeat. The backend sends ids as strings
/// and numbers as either, so every field is read leniently rather than being
/// cast and hoping.
int asInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse('$value') ?? fallback;
}

double asDouble(Object? value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? fallback;
}

String asText(Object? value) => value == null ? '' : value.toString();

/// A list of plain strings ("vehicles", "workImages", "skills"), empty for
/// anything that is not a list.
List<String> asStringList(Object? value) => value is List
    ? value.map((e) => e.toString()).toList(growable: false)
    : const <String>[];
