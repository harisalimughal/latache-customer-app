import 'package:intl/intl.dart';
import 'package:latache/Tasker/model/booking.dart';

/// The beige "Next Task Reminder" card at the top of the Tasks tab.
///
/// Built from `GET /api/bookings/next` — the same [Booking] the list rows are
/// built from, so the card and the row for one job can never disagree.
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

  /// The card refers to the tasker by first name — "Marcus is arriving soon!"
  /// reads as a person, where the full name reads as a record.
  factory TaskReminder.fromBooking(Booking booking) => TaskReminder(
    taskId: booking.id,
    taskerName: booking.counterparty.firstName,
    service: booking.serviceName,
    scheduledAt: booking.scheduledAt,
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
