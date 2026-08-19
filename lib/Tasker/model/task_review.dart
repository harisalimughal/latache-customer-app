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
  });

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
