import 'package:flutter/foundation.dart';

/// The body of `POST /api/bookings/quote`:
///
/// ```json
/// {"taskerId": 42, "serviceSlug": "ceiling-fan-installation",
///  "date": "2026-09-12", "time": "10:00",
///  "tipAmount": 10, "donationAmount": 5}
/// ```
///
/// `time` is the slot's 24-hour start, not the "10:00 AM" label the strip
/// shows — which is why the schedule step keeps the whole [AvailabilitySlot]
/// and not just its caption.
@immutable
class BookingQuoteRequest {
  const BookingQuoteRequest({
    required this.taskerId,
    required this.serviceSlug,
    required this.date,
    required this.time,
    this.tipAmount = 0,
    this.donationAmount = 0,
  });

  final String taskerId;
  final String serviceSlug;

  /// "YYYY-MM-DD".
  final String date;

  /// "HH:mm".
  final String time;

  /// Both optional extras. Zero means "not adding one", and neither is sent in
  /// that case — the backend's own default should decide, not a zero from us.
  final double tipAmount;
  final double donationAmount;

  /// Everything the endpoint needs is present. A quote cannot be asked for
  /// without a tasker, a trade and a moment.
  bool get isValid =>
      taskerId.isNotEmpty &&
      serviceSlug.isNotEmpty &&
      date.isNotEmpty &&
      time.isNotEmpty;

  Map<String, dynamic> toJson() => {
    // Sent as a string: ids arrive from the tasker endpoints as strings, and
    // the backend accepts either.
    'taskerId': taskerId,
    'serviceSlug': serviceSlug,
    'date': date,
    'time': time,
    if (tipAmount > 0) 'tipAmount': tipAmount,
    if (donationAmount > 0) 'donationAmount': donationAmount,
  };

  BookingQuoteRequest copyWith({double? tipAmount, double? donationAmount}) =>
      BookingQuoteRequest(
        taskerId: taskerId,
        serviceSlug: serviceSlug,
        date: date,
        time: time,
        tipAmount: tipAmount ?? this.tipAmount,
        donationAmount: donationAmount ?? this.donationAmount,
      );
}
