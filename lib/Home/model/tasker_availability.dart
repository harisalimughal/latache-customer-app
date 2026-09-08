import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One bookable window, as `GET /api/taskers/:id/availability` returns it:
///
/// ```json
/// {"id": "101", "startTime": "09:00", "endTime": "11:00",
///  "startTimeAMPM": "9:00 AM", "endTimeAMPM": "11:00 AM"}
/// ```
///
/// The backend sends both forms deliberately: the 24-hour pair is what a
/// booking is submitted with, the AM/PM pair is what the chip shows. Neither
/// is derived from the other on the client, so a locale change cannot make
/// the label and the submitted time disagree.
@immutable
class AvailabilitySlot {
  const AvailabilitySlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    this.startTimeLabel = '',
    this.endTimeLabel = '',
  });

  final String id;

  /// 24-hour, "HH:mm" — what `startTime=` / `endTime=` are filtered and booked
  /// with.
  final String startTime;
  final String endTime;

  final String startTimeLabel;
  final String endTimeLabel;

  /// What the time strip prints. Falls back to the 24-hour value so a payload
  /// without the AM/PM pair still renders something the user can read.
  String get label => startTimeLabel.isEmpty ? startTime : startTimeLabel;

  /// "9:00 AM – 11:00 AM", for the summary line once a slot is chosen.
  String get rangeLabel {
    final String end = endTimeLabel.isEmpty ? endTime : endTimeLabel;
    if (end.isEmpty) return label;
    return '$label – $end';
  }

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) =>
      AvailabilitySlot(
        id: asText(json['id']),
        startTime: asText(json['startTime']),
        endTime: asText(json['endTime']),
        startTimeLabel: asText(json['startTimeAMPM']),
        endTimeLabel: asText(json['endTimeAMPM']),
      );
}

/// One day of a tasker's calendar and the slots free on it.
@immutable
class AvailabilityDay {
  const AvailabilityDay({required this.date, required this.slots});

  /// The API's `"2026-09-12"`, kept as sent — it is both the map key and the
  /// value `date=` is filtered with.
  final String date;
  final List<AvailabilitySlot> slots;

  DateTime? get dateTime => DateTime.tryParse(date);

  bool get isEmpty => slots.isEmpty;

  factory AvailabilityDay.fromJson(Map<String, dynamic> json) {
    final Object? raw = json['slots'];
    return AvailabilityDay(
      date: asText(json['date']),
      slots: [
        if (raw is List)
          for (final entry in raw)
            if (entry is Map)
              AvailabilitySlot.fromJson(Map<String, dynamic>.from(entry)),
      ],
    );
  }
}

/// A tasker's whole published calendar.
@immutable
class TaskerAvailability {
  const TaskerAvailability({
    this.taskerId = '',
    this.timezone = '',
    this.days = const [],
  });

  final String taskerId;

  /// The tasker's own timezone. Printed beside the time strip so a slot is
  /// never silently read as the customer's local time.
  final String timezone;
  final List<AvailabilityDay> days;

  static const TaskerAvailability empty = TaskerAvailability();

  bool get isEmpty => days.every((day) => day.isEmpty);

  /// Every day the tasker has at least one slot on, in the order sent.
  List<AvailabilityDay> get bookableDays =>
      days.where((day) => day.slots.isNotEmpty).toList(growable: false);

  /// The slots free on [date], or nothing when the tasker does not work that
  /// day — which is what turns the time strip into its "no slots" message
  /// rather than showing yesterday's times.
  List<AvailabilitySlot> slotsOn(DateTime? date) {
    if (date == null) return const [];
    final String key = formatDate(date);
    for (final AvailabilityDay day in days) {
      if (day.date == key) return day.slots;
    }
    return const [];
  }

  /// The first day with anything free, used to open the date field on a day
  /// the user can actually book.
  DateTime? get firstBookableDate {
    for (final AvailabilityDay day in days) {
      if (day.slots.isNotEmpty) {
        final DateTime? parsed = day.dateTime;
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  /// The "Available: Today 9:00 AM" line on a result card — the earliest free
  /// slot, said the way a person would.
  String get nextSlotLabel {
    for (final AvailabilityDay day in days) {
      if (day.slots.isEmpty) continue;
      final DateTime? parsed = day.dateTime;
      final String when = parsed == null ? day.date : dayLabel(parsed);
      return '$when ${day.slots.first.label}';
    }
    return '';
  }

  factory TaskerAvailability.fromJson(Map<String, dynamic> json) {
    final Object? raw = json['days'];
    return TaskerAvailability(
      taskerId: asText(json['taskerId']),
      timezone: asText(json['timezone']),
      days: [
        if (raw is List)
          for (final entry in raw)
            if (entry is Map)
              AvailabilityDay.fromJson(Map<String, dynamic>.from(entry)),
      ],
    );
  }

  /// "YYYY-MM-DD" — the only date format `/api/taskers` and the availability
  /// endpoint speak.
  static String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// "Today" / "Tomorrow" / "12 Sep" for a calendar date.
  static String dayLabel(DateTime date, {DateTime? now}) {
    final DateTime today = _dateOnly(now ?? DateTime.now());
    final int days = _dateOnly(date).difference(today).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return '${date.day} ${_months[date.month - 1]}';
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
}
