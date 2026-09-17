import 'package:intl/intl.dart';
import 'package:latache/Tasker/model/booking.dart';

/// Where the next booking stands, which decides what the reminder card can
/// honestly say and offer.
enum ReminderStage {
  /// Requested, and not yet accepted. Nobody is coming yet: there is no one to
  /// track and nothing to be reminded of — only a tasker to hear back from.
  awaitingAcceptance,

  /// The tasker accepted. Tracking opens up.
  confirmed,

  /// The job has started.
  underway,
}

/// The beige "Next Task Reminder" card at the top of the Tasks tab.
///
/// Built from `GET /api/bookings/next` — the same [Booking] the list rows are
/// built from, so the card and the row for one job can never disagree. That
/// includes the status: a request the tasker has not accepted is shown as one,
/// never as a tasker "arriving soon".
class TaskReminder {
  const TaskReminder({
    required this.taskId,
    required this.taskerName,
    required this.service,
    required this.scheduledAt,
    this.status = BookingStatus.confirmed,
  });

  final String taskId;
  final String taskerName;
  final String service;
  final DateTime scheduledAt;
  final BookingStatus status;

  /// The card refers to the tasker by first name — "Marcus is arriving soon!"
  /// reads as a person, where the full name reads as a record.
  factory TaskReminder.fromBooking(Booking booking) => TaskReminder(
    taskId: booking.id,
    taskerName: booking.counterparty.firstName,
    service: booking.serviceName,
    scheduledAt: booking.scheduledAt,
    status: booking.status,
  );

  ReminderStage get stage => switch (status) {
    BookingStatus.pending => ReminderStage.awaitingAcceptance,
    BookingStatus.enRoute ||
    BookingStatus.arrived ||
    BookingStatus.inProgress ||
    BookingStatus.awaitingApproval => ReminderStage.underway,
    // `unknown` reads as "Booked" on the list rows, so it reads the same here.
    _ => ReminderStage.confirmed,
  };

  /// Tracking follows someone who has agreed to come. Until the tasker
  /// accepts, there is no one on the way — the booking confirmation screen
  /// says the same.
  bool get canTrack => stage != ReminderStage.awaitingAcceptance;

  String get formattedDate => DateFormat('dd/MM/yyyy').format(scheduledAt);

  String get formattedTime => DateFormat('hh:mm a').format(scheduledAt);

  /// The words on the chip above the headline.
  String get badge => switch (stage) {
    ReminderStage.awaitingAcceptance => 'Awaiting Confirmation',
    ReminderStage.confirmed => 'Next Task Reminder',
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute => 'On the Way',
      BookingStatus.arrived => 'Tasker Arrived',
      BookingStatus.awaitingApproval => 'Ready for Review',
      _ => 'Task in Progress',
    },
  };

  String get headline => switch (stage) {
    ReminderStage.awaitingAcceptance => 'Waiting for $taskerName to accept',
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute => '$taskerName is on the way',
      BookingStatus.arrived => '$taskerName has arrived',
      BookingStatus.awaitingApproval => '$taskerName finished the job',
      _ => '$taskerName is on the job',
    },
    // "Arriving soon" only on the day. A tasker booked for next week is not
    // arriving soon, and saying so makes the card cry wolf.
    ReminderStage.confirmed => switch (_daysAway) {
      <= 0 => '$taskerName is arriving soon!',
      1 => '$taskerName is coming tomorrow',
      _ => '$taskerName is confirmed',
    },
  };

  String get body => switch (stage) {
    ReminderStage.awaitingAcceptance =>
      'Your ${_service}request for $_when at $formattedTime has been sent. '
          "We'll let you know as soon as $taskerName accepts.",
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute =>
        'Follow them live on the map for your ${_service}task at $formattedTime.',
      BookingStatus.arrived =>
        'Open the task to check their arrival and share the start code.',
      BookingStatus.awaitingApproval =>
        'Check the finished ${_service}task and approve it to complete.',
      _ => 'Your ${_service}task started at $formattedTime.',
    },
    ReminderStage.confirmed =>
      'Your ${_service}task is scheduled for $_when at $formattedTime.',
  };

  /// "cleaning " — lower-cased to sit mid-sentence, with its own trailing
  /// space so a booking with no service name reads "Your task…" rather than
  /// "Your  task…".
  String get _service =>
      service.trim().isEmpty ? '' : '${service.trim().toLowerCase()} ';

  /// Whole days between today and the job, by calendar date.
  int get _daysAway {
    final DateTime now = DateTime.now();
    return DateTime(
      scheduledAt.year,
      scheduledAt.month,
      scheduledAt.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  /// "today" / "tomorrow" / the plain date, so the copy stays truthful as the
  /// booking gets closer instead of always saying "tomorrow".
  String get _when => switch (_daysAway) {
    0 => 'today',
    1 => 'tomorrow',
    _ => formattedDate,
  };
}
