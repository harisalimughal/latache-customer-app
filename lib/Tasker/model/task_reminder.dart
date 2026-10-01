import 'package:intl/intl.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/l10n/app_localizations.dart';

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
  String badge(AppLocalizations text) => switch (stage) {
    ReminderStage.awaitingAcceptance => text.reminderBadgeAwaiting,
    ReminderStage.confirmed => text.reminderBadgeNext,
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute => text.reminderBadgeOnTheWay,
      BookingStatus.arrived => text.reminderBadgeArrived,
      BookingStatus.awaitingApproval => text.reminderBadgeReadyForReview,
      _ => text.reminderBadgeInProgress,
    },
  };

  String headline(AppLocalizations text) => switch (stage) {
    ReminderStage.awaitingAcceptance => text.uiWaitingToAccept(taskerName),
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute => text.uiNameIsOnTheWay(taskerName),
      BookingStatus.arrived => text.uiNameHasArrived(taskerName),
      BookingStatus.awaitingApproval => text.uiNameFinishedJob(taskerName),
      _ => text.reminderOnTheJob(taskerName),
    },
    // "Arriving soon" only on the day. A tasker booked for next week is not
    // arriving soon, and saying so makes the card cry wolf.
    ReminderStage.confirmed => switch (_daysAway) {
      <= 0 => text.reminderArrivingSoon(taskerName),
      1 => text.reminderComingTomorrow(taskerName),
      _ => text.reminderConfirmed(taskerName),
    },
  };

  String body(AppLocalizations text) => switch (stage) {
    ReminderStage.awaitingAcceptance => text.reminderBodyAwaiting(
      _service,
      _when(text),
      formattedTime,
      taskerName,
    ),
    ReminderStage.underway => switch (status) {
      BookingStatus.enRoute => text.reminderBodyEnRoute(
        _service,
        formattedTime,
      ),
      BookingStatus.arrived => text.reminderBodyArrived,
      BookingStatus.awaitingApproval => text.reminderBodyAwaitingApproval(
        _service,
      ),
      _ => text.reminderBodyInProgress(_service, formattedTime),
    },
    ReminderStage.confirmed => text.reminderBodyConfirmed(
      _service,
      _when(text),
      formattedTime,
    ),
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
  String _when(AppLocalizations text) => switch (_daysAway) {
    0 => text.uiToday,
    1 => text.uiTomorrow,
    _ => formattedDate,
  };
}
