import 'package:flutter/foundation.dart';
import 'package:latache/Utils/relative_time.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One written review on the tasker profile, from
/// `GET /api/taskers/:id/reviews`:
///
/// ```json
/// {"id": "review_001", "bookingId": "234", "rating": 5,
///  "comment": "Excellent work.",
///  "author": {"id": "12", "name": "Sarah Al-Mansouri", "avatar": "…",
///             "role": "customer"},
///  "canEdit": false, "canDelete": false,
///  "createdAt": "2026-09-01T09:00:00.000Z"}
/// ```
@immutable
class TaskerReview {
  const TaskerReview({
    required this.id,
    required this.authorName,
    required this.authorPhotoUrl,
    required this.rating,
    required this.comment,
    this.bookingId = '',
    this.authorId = '',
    this.createdAt,
    this.canEdit = false,
    this.canDelete = false,
  });

  final String id;
  final String bookingId;
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final int rating;
  final String comment;

  /// When it was written. The backend sends a timestamp rather than the "2
  /// weeks ago" the design asks for, so the wording is derived here with the
  /// same helper the notifications and chat rows use.
  final DateTime? createdAt;

  /// Whether the signed-in user owns this review. Not acted on yet — a
  /// customer cannot edit a review from a tasker's profile — but carried so
  /// the "my reviews" screen does not have to re-fetch to find out.
  final bool canEdit;
  final bool canDelete;

  /// "2 weeks ago". Empty when the backend sent no timestamp, which the card
  /// renders as no date line rather than as "Just now".
  String get postedAgo => createdAt == null ? '' : relativeTime(createdAt!);

  factory TaskerReview.fromJson(Map<String, dynamic> json) {
    final Object? rawAuthor = json['author'];
    final Map<String, dynamic> author = rawAuthor is Map
        ? Map<String, dynamic>.from(rawAuthor)
        : const {};

    return TaskerReview(
      id: asText(json['id']),
      bookingId: asText(json['bookingId']),
      authorId: asText(author['id']),
      authorName: asText(author['name']),
      authorPhotoUrl: asText(author['avatar']),
      rating: asInt(json['rating']),
      comment: asText(json['comment']),
      createdAt: DateTime.tryParse(asText(json['createdAt']))?.toLocal(),
      canEdit: json['canEdit'] == true,
      canDelete: json['canDelete'] == true,
    );
  }

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// The reviews envelope. It adds the tasker's average to the usual paging
/// fields, which is the number the profile header quotes.
@immutable
class TaskerReviewPage {
  const TaskerReviewPage({
    required this.reviews,
    this.averageRating = 0,
    this.totalItems = 0,
    this.page = 1,
    this.totalPages = 1,
  });

  final List<TaskerReview> reviews;
  final double averageRating;
  final int totalItems;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  static const TaskerReviewPage empty = TaskerReviewPage(reviews: []);

  factory TaskerReviewPage.fromJson(Map<String, dynamic> json) {
    final PagedResponse<TaskerReview> paged = PagedResponse.fromJson(
      json,
      TaskerReview.fromJson,
    );
    return TaskerReviewPage(
      reviews: paged.items,
      averageRating: asDouble(json['averageRating']),
      totalItems: paged.totalItems,
      page: paged.page,
      totalPages: paged.totalPages,
    );
  }
}
