import 'package:intl/intl.dart';
import 'package:latache/Home/model/booking_draft.dart';

/// The message posted into a booking's chat the moment the request is sent,
/// so the conversation with the tasker starts from what was actually asked
/// for — the job, when, where, what it should cost — rather than from "hi, I
/// booked you".
///
/// Plain text on purpose: the tasker's app renders messages as text, and a
/// summary it cannot read would be worse than none.
class BookingSummaryMessage {
  const BookingSummaryMessage._();

  /// The message endpoint's limit on `body`.
  static const int maxLength = 5000;

  /// The same id for the same booking, every time. The endpoint treats a
  /// repeated `clientMessageId` as a retry of the same message, so the summary
  /// can never land in the thread twice.
  static String clientMessageIdFor(String bookingId) =>
      'booking-summary-$bookingId';

  static String build({
    required BookingDraft draft,
    String reference = '',
    String estimate = '',
    String payment = '',
    bool photosAttached = false,
    int photosOnRequest = 0,
  }) {
    final String head = [
      reference.isEmpty
          ? 'New booking request'
          : 'New booking request · $reference',
      '',
      'Service: ${draft.serviceName}',
      'When: ${_when(draft)}',
      if (draft.address.trim().isNotEmpty) 'Where: ${draft.address.trim()}',
      if (draft.urgency != ServiceUrgency.normal)
        'Urgency: ${draft.urgency.label}',
      if (estimate.isNotEmpty)
        'Estimate: $estimate (the final price is set when the job is done)',
      if (payment.isNotEmpty) 'Payment: $payment',
    ].join('\n');

    final String footer = photosAttached
        ? 'Photos of the job are attached.'
        : photosOnRequest == 1
        ? '1 photo of the job is on the booking request.'
        : photosOnRequest > 1
        ? '$photosOnRequest photos of the job are on the booking request.'
        : '';

    String notes = draft.notes.trim();
    const String notesLabel = '\n\nTask details:\n';
    final String tail = footer.isEmpty ? '' : '\n\n$footer';
    if (notes.isNotEmpty) {
      // The task details are the one part that can run long; they give way,
      // not the facts above them.
      final int room =
          maxLength - head.length - notesLabel.length - tail.length;
      if (notes.length > room) {
        notes = '${notes.substring(0, room < 1 ? 0 : room - 1).trimRight()}…';
      }
    }
    return notes.isEmpty ? '$head$tail' : '$head$notesLabel$notes$tail';
  }

  /// "Tuesday, 15 September 2026, 10:00 AM – 12:00 PM" — the slot's own range
  /// when the draft has it, the picked caption otherwise.
  static String _when(BookingDraft draft) {
    final String day = DateFormat('EEEE, d MMMM yyyy').format(draft.date);
    final String start = _clock(draft.startTime);
    final String end = _clock(draft.endTime);
    final String time = start.isNotEmpty && end.isNotEmpty
        ? '$start – $end'
        : draft.timeSlot;
    return time.isEmpty ? day : '$day, $time';
  }

  /// "13:00" → "1:00 PM". Anything else comes back empty.
  static String _clock(String value) {
    final RegExpMatch? match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) return '';
    final int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return '';
    return DateFormat('h:mm a').format(DateTime(2000, 1, 1, hour, minute));
  }
}
