import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/booking_draft.dart';

/// Which pot the job is settled from, as `POST /api/bookings` names them.
///
/// Chosen when the request is sent, but **not charged then**: the endpoint
/// saves the card and takes nothing until the work is finished and approved.
enum PaymentSource {
  /// A saved Stripe card.
  stripe,

  /// The Latache wallet balance.
  wallet,

  /// Handed to the tasker in person. Never enters the wallet, and the tasker
  /// confirms collection afterwards.
  cash,
}

/// The body of `POST /api/bookings` — the request the tasker accepts or
/// declines.
///
/// The fields mirror `POST /api/bookings/quote`, which prices exactly this
/// booking, plus the payment source and the slot the quote was taken against.
/// The published schema documents only `paymentSource` by name, so a rejection
/// here is surfaced verbatim rather than reworded — the server's own message
/// names the field it wants.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.taskerId,
    required this.serviceSlug,
    required this.date,
    required this.time,
    required this.paymentSource,
    this.slotId = '',
    this.notes = '',
    this.tipAmount = 0,
    this.donationAmount = 0,
  });

  final String taskerId;
  final String serviceSlug;

  /// "YYYY-MM-DD".
  final String date;

  /// "HH:mm", the slot's 24-hour start.
  final String time;

  /// The availability slot the quote priced. Sent when the schedule step
  /// carried one, since the endpoint reserves a real slot rather than a time.
  final String slotId;

  final String notes;
  final PaymentSource paymentSource;
  final double tipAmount;
  final double donationAmount;

  bool get isValid =>
      taskerId.isNotEmpty &&
      serviceSlug.isNotEmpty &&
      date.isNotEmpty &&
      time.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'taskerId': taskerId,
    'serviceSlug': serviceSlug,
    'date': date,
    'time': time,
    'paymentSource': paymentSource.name,
    if (slotId.isNotEmpty) 'slotId': slotId,
    if (notes.trim().isNotEmpty) 'notes': notes.trim(),
    if (tipAmount > 0) 'tipAmount': tipAmount,
    if (donationAmount > 0) 'donationAmount': donationAmount,
  };

  /// Everything but the payment source comes off the draft the two booking
  /// screens filled in.
  factory BookingRequest.fromDraft(
    BookingDraft draft, {
    required String serviceSlug,
    required PaymentSource paymentSource,
    double tipAmount = 0,
    double donationAmount = 0,
  }) => BookingRequest(
    taskerId: draft.tasker.id,
    serviceSlug: draft.serviceSlug.isEmpty ? serviceSlug : draft.serviceSlug,
    date: draft.apiDate,
    time: draft.apiTime,
    slotId: draft.slotId,
    notes: draft.notes,
    paymentSource: paymentSource,
    tipAmount: tipAmount,
    donationAmount: donationAmount,
  );
}
