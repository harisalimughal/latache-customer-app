/// One written review on the tasker profile screen.
class TaskerReview {
  const TaskerReview({
    required this.id,
    required this.authorName,
    required this.authorPhotoUrl,
    required this.postedAgo,
    required this.rating,
    required this.comment,
  });

  final String id;
  final String authorName;
  final String authorPhotoUrl;

  /// Pre-formatted by the backend ("2 weeks ago") so the client does not have
  /// to carry a relative-time library for one label.
  final String postedAgo;
  final int rating;
  final String comment;

  factory TaskerReview.fromJson(Map<String, dynamic> json) => TaskerReview(
    id: (json['id'] ?? '').toString(),
    authorName: (json['author_name'] ?? '').toString(),
    authorPhotoUrl: (json['author_photo'] ?? '').toString(),
    postedAgo: (json['posted_ago'] ?? '').toString(),
    rating: int.tryParse('${json['rating']}') ?? 0,
    comment: (json['comment'] ?? '').toString(),
  );

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
