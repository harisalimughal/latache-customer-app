import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Home/model/tasker.dart';

/// How soon the job needs doing. Anything above [normal] bills at a multiplier,
/// which is why the estimate screen reads this rather than the raw rate.
enum ServiceUrgency { normal, sameDay, emergency }

extension ServiceUrgencyX on ServiceUrgency {
  String get label => switch (this) {
    ServiceUrgency.normal => 'Normal',
    ServiceUrgency.sameDay => 'Same Day',
    ServiceUrgency.emergency => 'Emergency',
  };

  /// Applied to the hourly rate on the cost estimate.
  double get rateMultiplier => switch (this) {
    ServiceUrgency.normal => 1.0,
    ServiceUrgency.sameDay => 1.15,
    ServiceUrgency.emergency => 1.4,
  };
}

/// Everything collected on "Select Date & Time", carried forward to the cost
/// estimate and finally to the confirmation. Immutable: each edit on the
/// schedule screen produces a new draft, so no screen downstream can mutate
/// what an earlier one showed.
@immutable
class BookingDraft {
  const BookingDraft({
    required this.tasker,
    required this.serviceName,
    required this.urgency,
    required this.date,
    required this.timeSlot,
    required this.address,
    this.notes = '',
    this.photos = const [],
    this.estimatedHours = 2,
    this.slotId = '',
    this.startTime = '',
    this.endTime = '',
    this.serviceSlug = '',
  });

  final Tasker tasker;
  final String serviceName;
  final ServiceUrgency urgency;
  final DateTime date;

  /// Pre-formatted slot picked from the time strip ("10:00 AM"), which is what
  /// the summary and the receipt print.
  final String timeSlot;
  final String address;
  final String notes;

  /// Photos of the job, already uploaded — they travel with the request as
  /// `bookingDetails.attachments`, so the tasker sees the job before saying
  /// yes to it.
  final List<UploadedFile> photos;

  /// The client's own guess at how long the job runs, used only by the local
  /// fallback estimate. The real figure comes back from the quote as
  /// `estimatedBillableMinutes`.
  final int estimatedHours;

  /// The backend's identity for the chosen slot, and its 24-hour bounds.
  ///
  /// `POST /api/bookings/quote` is priced on `time: "10:00"`, not on the
  /// "10:00 AM" caption — which is why the schedule step keeps the whole slot
  /// rather than just what it printed.
  final String slotId;
  final String startTime;
  final String endTime;

  /// Which trade this booking is for, as `serviceSlug=` — the quote needs it
  /// to know which of the tasker's rates to price against.
  final String serviceSlug;

  String get formattedDate => DateFormat('MMMM dd, yyyy').format(date);

  String get formattedDateTime => '$formattedDate at $timeSlot';

  /// The urgency surcharge is folded in here so every screen that prints a
  /// rate prints the same one.
  double get effectiveHourlyRate =>
      tasker.hourlyRate * urgency.rateMultiplier;

  /// "YYYY-MM-DD" — the only date format the booking endpoints speak.
  String get apiDate => DateFormat('yyyy-MM-dd').format(date);

  /// The 24-hour start the quote is priced on.
  ///
  /// Normally the slot's own `startTime`. A draft built without one — a deep
  /// link into payment, say — falls back to reading its caption back into
  /// "HH:mm", because "10:00 AM" is not something the endpoint accepts.
  String get apiTime => startTime.isEmpty ? to24Hour(timeSlot) : startTime;

  /// "10:00 AM" → "10:00", "1:00 PM" → "13:00". Returns the input unchanged
  /// when it is already 24-hour or is not a time at all, so a future label
  /// format cannot silently become a wrong time.
  static String to24Hour(String label) {
    final RegExpMatch? match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*([AaPp])\.?[Mm]\.?$',
    ).firstMatch(label.trim());
    if (match == null) return label.trim();

    int hour = int.parse(match.group(1)!);
    final String minute = match.group(2)!;
    final bool pm = match.group(3)!.toLowerCase() == 'p';
    // 12 AM is midnight and 12 PM is noon — the one pair the arithmetic below
    // would otherwise get backwards.
    if (hour == 12) hour = 0;
    if (pm) hour += 12;
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  Map<String, dynamic> toJson() => {
    'tasker_id': tasker.id,
    'service': serviceName,
    'service_slug': serviceSlug,
    'urgency': urgency.name,
    'date': apiDate,
    'time_slot': timeSlot,
    'slot_id': slotId,
    'start_time': startTime,
    'end_time': endTime,
    'address': address,
    'notes': notes,
    'photos': photos.length,
    'estimated_hours': estimatedHours,
  };
}
