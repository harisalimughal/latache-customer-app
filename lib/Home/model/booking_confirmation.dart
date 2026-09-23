import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Tasker/model/booking.dart';

/// What `POST /api/bookings` hands back: a booking the tasker has **not**
/// agreed to yet.
///
/// The name is historical — this used to be a receipt for money already taken.
/// It is not one any more. Creating a booking reserves the tasker's slot and
/// saves the payment source; nothing is charged yet. What the customer is
/// waiting for is the tasker's `POST /api/bookings/:id/confirm`, which moves
/// [status] from `pending` to `confirmed` for cash, or to `awaiting_payment`
/// for a card or wallet booking — which the customer then pays to confirm.
class BookingConfirmation {
  const BookingConfirmation({
    required this.taskId,
    required this.draft,
    required this.totalPaid,
    this.bookingId = '',
    this.status = BookingStatus.pending,
    this.detailsSentToChat = false,
  });

  /// Human-facing reference the customer can quote ("#TK-2025-0234").
  final String taskId;

  /// The booking's own id — what the chat, the status poll and the cancel
  /// endpoint are addressed by. It exists from the moment the request is sent,
  /// which is what makes messaging the tasker possible before acceptance.
  final String bookingId;

  final BookingDraft draft;

  /// The quoted total. Named "paid" from when this was a receipt; it is what
  /// the job is expected to cost, not money that has moved.
  final double totalPaid;

  /// Where the request stands. A fresh one is [BookingStatus.pending] until
  /// the tasker accepts it.
  final BookingStatus status;

  /// Whether the request's details went to the tasker in chat when it was
  /// sent. The confirmation screen only says so when this is true.
  final bool detailsSentToChat;

  /// Waiting on the tasker. The screen shows the request, the chat and the
  /// option to withdraw it — but not tracking, which has nothing to track yet.
  bool get isPending => status == BookingStatus.pending;

  /// The tasker accepted a card or wallet booking; paying confirms it.
  bool get isAwaitingPayment => status == BookingStatus.awaitingPayment;

  /// The tasker accepted. Only now is this a booking in the ordinary sense.
  bool get isConfirmed =>
      status == BookingStatus.confirmed || status.isActive;

  bool get isCancelled => status == BookingStatus.cancelled;

  BookingConfirmation copyWith({
    BookingStatus? status,
    bool? detailsSentToChat,
  }) => BookingConfirmation(
    taskId: taskId,
    draft: draft,
    totalPaid: totalPaid,
    bookingId: bookingId,
    status: status ?? this.status,
    detailsSentToChat: detailsSentToChat ?? this.detailsSentToChat,
  );

  /// The response body is not published in the API schema, so every field is
  /// read through the spellings the rest of the bookings API uses and falls
  /// back rather than throwing — a booking that was created but parsed badly
  /// must not look like a booking that failed.
  factory BookingConfirmation.fromJson(
    Map<String, dynamic> json, {
    required BookingDraft draft,
    double fallbackTotal = 0,
  }) {
    // Some endpoints wrap the row in a `booking` or `data` envelope.
    final Object? nested = json['booking'] ?? json['data'];
    final Map<String, dynamic> body = nested is Map
        ? Map<String, dynamic>.from(nested)
        : json;

    final Object? total =
        body['total'] ?? body['totalAmount'] ?? body['total_paid'];

    return BookingConfirmation(
      taskId: (body['reference'] ?? body['taskId'] ?? body['task_id'] ?? '')
          .toString(),
      bookingId: (body['id'] ?? body['bookingId'] ?? '').toString(),
      draft: draft,
      totalPaid: double.tryParse('$total') ?? fallbackTotal,
      status: BookingStatusX.from((body['status'] ?? 'pending').toString()),
    );
  }
}
