import 'package:intl/intl.dart';

/// A review the customer left on a finished task — the "Reviews" segment.
class TaskReview {
  const TaskReview({
    required this.id,
    required this.taskerName,
    required this.service,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.bookingId = '',
    this.taskerPhotoUrl = '',
    this.canEdit = false,
    this.canDelete = false,
  });

  /// The booking it reviews — how a task's details find the review written
  /// for them.
  final String bookingId;
  final String taskerPhotoUrl;
  final bool canEdit;
  final bool canDelete;

  /// One item of `GET /api/reviews?view=given`. The API names the tasker as
  /// the review's `recipient` and does not repeat the service, so the caller
  /// passes it in when it knows the booking.
  factory TaskReview.fromApi(Map<String, dynamic> json, {String service = ''}) {
    final Object? recipient = json['recipient'];
    final Map<String, dynamic> tasker = recipient is Map
        ? Map<String, dynamic>.from(recipient)
        : const {};
    return TaskReview(
      id: (json['id'] ?? '').toString(),
      bookingId: (json['bookingId'] ?? '').toString(),
      taskerName: (tasker['name'] ?? '').toString(),
      taskerPhotoUrl: (tasker['avatar'] ?? '').toString(),
      service: service,
      rating: double.tryParse('${json['rating']}') ?? 0,
      comment: (json['comment'] ?? '').toString(),
      canEdit: json['canEdit'] == true,
      canDelete: json['canDelete'] == true,
      createdAt:
          DateTime.tryParse('${json['createdAt']}')?.toLocal() ??
          DateTime.now(),
    );
  }

  TaskReview withService(String value) => TaskReview(
    id: id,
    bookingId: bookingId,
    taskerName: taskerName,
    taskerPhotoUrl: taskerPhotoUrl,
    service: value,
    rating: rating,
    comment: comment,
    canEdit: canEdit,
    canDelete: canDelete,
    createdAt: createdAt,
  );

  final String id;
  final String taskerName;
  final String service;
  final double rating;
  final String comment;
  final DateTime createdAt;

  factory TaskReview.fromJson(Map<String, dynamic> json) => TaskReview(
    id: (json['id'] ?? '').toString(),
    taskerName: (json['tasker_name'] ?? '').toString(),
    service: (json['service'] ?? '').toString(),
    rating: double.tryParse('${json['rating']}') ?? 0,
    comment: (json['comment'] ?? '').toString(),
    createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
  );

  String get formattedDate => DateFormat('dd/MM/yyyy').format(createdAt);
}
