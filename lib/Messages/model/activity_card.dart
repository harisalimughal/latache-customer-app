import 'package:latache/sdk/network/utils/paged_response.dart';

/// What happened to the booking, as the backend names it.
enum ActivityEvent {
  payment,
  cashSelected,
  cashReceived,
  refund,
  heading,
  arrived,
  started,
  completed,
  review,
  dispute,
  disputeResolved,
  invoice,
  receipt,
  arrivalProof,
  completionProof,
  other;

  static ActivityEvent parse(String raw) => switch (raw) {
    'payment' => payment,
    'cash_selected' => cashSelected,
    'cash_received' => cashReceived,
    'refund' => refund,
    'heading' => heading,
    'arrived' => arrived,
    'started' => started,
    'completed' => completed,
    'review' => review,
    'dispute' => dispute,
    'dispute_resolved' => disputeResolved,
    'invoice' => invoice,
    'receipt' => receipt,
    'arrival_proof' => arrivalProof,
    'completion_proof' => completionProof,
    _ => other,
  };
}

/// One label and value on a card ("Total" · "MAD 450.00").
class ActivityRow {
  const ActivityRow(this.label, this.value);

  final String label;
  final String value;
}

/// A photo shared with the card (arrival or completion proof).
class ActivityImage {
  const ActivityImage({required this.url, this.alt = ''});

  final String url;
  final String alt;
}

/// An automatic booking-activity card: a chat message the backend writes
/// itself (`kind: "system"`) when something happens to a booking, such as a
/// payment, the tasker setting off, the job finishing or an invoice being
/// issued. Shown as a card in the thread, never as somebody's bubble.
class ActivityCard {
  const ActivityCard({
    required this.event,
    this.title = '',
    this.titleOverride,
    this.summary = '',
    this.bookingId = '',
    this.bookingRef = '',
    this.rows = const [],
    this.actionKind,
    this.invoiceId,
    this.images = const [],
  });

  final ActivityEvent event;

  /// The backend's own wording; the app shows its translated title instead,
  /// unless [titleOverride] says otherwise.
  final String title;
  final String? titleOverride;
  final String summary;
  final String bookingId;

  /// "B-0175".
  final String bookingRef;
  final List<ActivityRow> rows;

  /// "invoice", "review" or "booking".
  final String? actionKind;
  final String? invoiceId;
  final List<ActivityImage> images;

  /// The row with this label, if the card has one.
  String? valueOf(String label) {
    for (final ActivityRow row in rows) {
      if (row.label == label) return row.value;
    }
    return null;
  }

  /// A refund the text still calls in progress.
  bool get refundInFlight =>
      event == ActivityEvent.refund &&
      RegExp(
        r'being refunded|will be refunded|is pending',
        caseSensitive: false,
      ).hasMatch(summary);

  bool get hasInvoice =>
      actionKind == 'invoice' && (invoiceId ?? '').isNotEmpty;

  /// Read from a message's `event` payload; null when it is not a card.
  static ActivityCard? fromMessage(Map<String, dynamic> json) {
    if (asText(json['kind']) != 'system') return null;
    final Map<String, dynamic> e = _map(json['event']);
    if (e.isEmpty) return null;
    final Map<String, dynamic> action = _map(e['action']);
    final String bookingId = asText(e['bookingId']);
    return ActivityCard(
      event: ActivityEvent.parse(asText(e['event'])),
      title: asText(e['title']),
      titleOverride: _textOrNull(e['titleOverride']),
      summary: asText(e['summary']),
      bookingId: bookingId,
      bookingRef: asText(e['bookingRef']).isNotEmpty
          ? asText(e['bookingRef'])
          : (bookingId.isEmpty ? '' : 'B-${bookingId.padLeft(4, '0')}'),
      rows: [
        for (final dynamic r
            in (e['rows'] is List ? e['rows'] as List : const []))
          if (r is Map) ActivityRow(asText(r['label']), asText(r['value'])),
      ],
      actionKind: action.isEmpty ? null : asText(action['kind']),
      invoiceId: action.isEmpty ? null : _textOrNull(action['invoiceId']),
      images: [
        for (final dynamic i
            in (e['images'] is List ? e['images'] as List : const []))
          if (i is Map && asText(i['url']).isNotEmpty)
            ActivityImage(url: asText(i['url']), alt: asText(i['alt'])),
      ],
    );
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};

String? _textOrNull(Object? value) {
  final String text = asText(value);
  return text.isEmpty ? null : text;
}
