import 'package:latache/Home/model/booking_draft.dart';

/// The receipt the API hands back once payment is held in escrow.
class BookingConfirmation {
  const BookingConfirmation({
    required this.taskId,
    required this.draft,
    required this.totalPaid,
  });

  /// Human-facing reference shown on the confirmation ("#TK-2025-0234").
  final String taskId;
  final BookingDraft draft;
  final double totalPaid;

  factory BookingConfirmation.fromJson(
    Map<String, dynamic> json, {
    required BookingDraft draft,
  }) => BookingConfirmation(
    taskId: (json['task_id'] ?? '').toString(),
    draft: draft,
    totalPaid: double.tryParse('${json['total_paid']}') ?? 0,
  );
}
