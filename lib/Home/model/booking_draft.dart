import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    this.estimatedHours = 2,
  });

  final Tasker tasker;
  final String serviceName;
  final ServiceUrgency urgency;
  final DateTime date;

  /// Pre-formatted slot picked from the time strip ("10:00 AM").
  final String timeSlot;
  final String address;
  final String notes;
  final int estimatedHours;

  String get formattedDate => DateFormat('MMMM dd, yyyy').format(date);

  String get formattedDateTime => '$formattedDate at $timeSlot';

  /// The urgency surcharge is folded in here so every screen that prints a
  /// rate prints the same one.
  double get effectiveHourlyRate =>
      tasker.hourlyRate * urgency.rateMultiplier;

  Map<String, dynamic> toJson() => {
    'tasker_id': tasker.id,
    'service': serviceName,
    'urgency': urgency.name,
    'date': DateFormat('yyyy-MM-dd').format(date),
    'time_slot': timeSlot,
    'address': address,
    'notes': notes,
    'estimated_hours': estimatedHours,
  };
}
