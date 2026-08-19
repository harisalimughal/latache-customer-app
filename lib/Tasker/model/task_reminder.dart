import 'package:intl/intl.dart';

/// The beige "Next Task Reminder" card at the top of the Tasks tab.
class TaskReminder {
  const TaskReminder({
    required this.taskId,
    required this.taskerName,
    required this.service,
    required this.scheduledAt,
  });

  final String taskId;
  final String taskerName;
  final String service;
  final DateTime scheduledAt;

  factory TaskReminder.fromJson(Map<String, dynamic> json) => TaskReminder(
    taskId: (json['task_id'] ?? '').toString(),
    taskerName: (json['tasker_name'] ?? '').toString(),
    service: (json['service'] ?? '').toString(),
    scheduledAt: DateTime.tryParse('${json['scheduled_at']}') ?? DateTime.now(),
  );

  String get formattedDate => DateFormat('dd/MM/yyyy').format(scheduledAt);

  String get formattedTime => DateFormat('hh:mm a').format(scheduledAt);

  String get headline => '$taskerName is arriving soon!';

  /// "tomorrow" / "today" / the plain date, so the copy stays truthful as the
  /// booking gets closer instead of always saying "tomorrow".
  String get body {
    final DateTime now = DateTime.now();
    final int days = DateTime(
      scheduledAt.year,
      scheduledAt.month,
      scheduledAt.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final String when = switch (days) {
      0 => 'today',
      1 => 'tomorrow',
      _ => formattedDate,
    };
    return 'Your ${service.toLowerCase()} task is scheduled for $when at '
        '$formattedTime.';
  }
}
