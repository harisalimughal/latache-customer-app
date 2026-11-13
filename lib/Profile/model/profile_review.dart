import 'package:flutter/foundation.dart';

/// Someone on a review: who wrote it, or who it is about.
@immutable
class ReviewPerson {
  const ReviewPerson({this.id = '', this.name = '', this.avatar = ''});

  final String id;
  final String name;
  final String avatar;

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory ReviewPerson.read(Object? json) {
    if (json is! Map) return const ReviewPerson();
    return ReviewPerson(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}'.trim(),
      avatar: '${json['avatar'] ?? json['profilePicture'] ?? ''}'.trim(),
    );
  }
}

/// One review on the My Reviews screen: one a tasker wrote about the
/// customer (About me), or one the customer wrote (I wrote).
@immutable
class ProfileReview {
  const ProfileReview({
    required this.id,
    required this.rating,
    required this.createdAt,
    this.bookingId = '',
    this.comment = '',
    this.author = const ReviewPerson(),
    this.recipient = const ReviewPerson(),
    this.canEdit = false,
  });

  final String id;
  final String bookingId;
  final int rating;
  final String comment;
  final ReviewPerson author;
  final ReviewPerson recipient;
  final DateTime createdAt;
  final bool canEdit;

  factory ProfileReview.fromApi(Map<String, dynamic> json) => ProfileReview(
    id: '${json['id'] ?? ''}',
    bookingId: '${json['bookingId'] ?? ''}',
    rating: (num.tryParse('${json['rating']}') ?? 0).round().clamp(0, 5),
    comment: '${json['comment'] ?? ''}'.trim(),
    author: ReviewPerson.read(json['author']),
    recipient: ReviewPerson.read(json['recipient']),
    canEdit: json['canEdit'] == true,
    createdAt:
        DateTime.tryParse('${json['createdAt']}')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}

/// One page of `GET /api/reviews`.
@immutable
class ProfileReviewPage {
  const ProfileReviewPage({
    required this.items,
    this.averageRating = 0,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<ProfileReview> items;
  final double averageRating;
  final int page;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
