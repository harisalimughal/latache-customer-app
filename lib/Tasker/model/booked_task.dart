import 'package:intl/intl.dart';

/// Which list a task belongs to. The "Booked Tasks" and "History" segments
/// read from the same list, split on this flag, so a completed booking moves
/// between them without a second fetch.
enum TaskStatus { booked, completed, cancelled }

/// One row in the "Booked Tasks" / "History" list.
class BookedTask {
  const BookedTask({
    required this.id,
    required this.service,
    required this.taskerName,
    required this.scheduledAt,
    this.status = TaskStatus.booked,
  });

  final String id;
  final String service;
  final String taskerName;
  final DateTime scheduledAt;
  final TaskStatus status;

  factory BookedTask.fromJson(Map<String, dynamic> json) => BookedTask(
    id: (json['id'] ?? '').toString(),
    service: (json['service'] ?? '').toString(),
    taskerName: (json['tasker_name'] ?? '').toString(),
    scheduledAt: DateTime.tryParse('${json['scheduled_at']}') ?? DateTime.now(),
    status: statusFrom((json['status'] ?? '').toString()),
  );

  static TaskStatus statusFrom(String value) {
    switch (value.toLowerCase()) {
      case 'completed':
        return TaskStatus.completed;
      case 'cancelled':
        return TaskStatus.cancelled;
      default:
        return TaskStatus.booked;
    }
  }

  /// "06/02/2025" — the format the booking rows show.
  String get formattedDate => DateFormat('dd/MM/yyyy').format(scheduledAt);

  /// "10:00 AM"
  String get formattedTime => DateFormat('hh:mm a').format(scheduledAt);

  /// "06" — the big line of the date badge on a task card.
  String get dayOfMonth => DateFormat('dd').format(scheduledAt);

  /// "Feb 2025" — the small line under it.
  String get monthAndYear => DateFormat('MMM yyyy').format(scheduledAt);

  /// "Thursday"
  String get weekday => DateFormat('EEEE').format(scheduledAt);

  bool get isUpcoming => status == TaskStatus.booked;
}
