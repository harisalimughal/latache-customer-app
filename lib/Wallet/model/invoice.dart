import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What kind of document an invoice is.
enum InvoiceKind { invoice, receipt, creditNote, lateCancellation, deposit }

/// One document from `GET /invoices`: a booking's invoice, the receipt sent
/// after paying up front, a credit note for a refund, a late-cancellation
/// invoice, or a tasker's deposit receipt.
class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.kind,
    required this.total,
    this.bookingId = '',
    this.issuedAt,
    this.voided = false,
  });

  final String id;

  /// "INV-2026-0042", "RCT-0007", "CN-0003"…
  final String number;
  final InvoiceKind kind;
  final Money total;
  final String bookingId;
  final DateTime? issuedAt;
  final bool voided;

  /// "B-0175", the reference the rest of the app uses.
  String get bookingRef =>
      bookingId.isEmpty ? '' : 'B-${bookingId.padLeft(4, '0')}';

  static InvoiceKind kindOf(String type, Object? details) {
    final Object? kind = details is Map ? details['kind'] : null;
    return switch (type) {
      'payment_receipt' => InvoiceKind.receipt,
      'credit_note' => InvoiceKind.creditNote,
      'tasker_deposit' => InvoiceKind.deposit,
      _ => kind == 'late_cancellation'
          ? InvoiceKind.lateCancellation
          : InvoiceKind.invoice,
    };
  }

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: asText(json['id']),
    number: asText(json['number']),
    kind: kindOf(asText(json['type']), json['details']),
    total: Money(
      amount: asDouble(json['total']),
      currency: Currency.fromCode(asText(json['currency'])),
    ),
    bookingId: asText(json['bookingId']),
    issuedAt: DateTime.tryParse(asText(json['issuedAt']))?.toLocal(),
    voided: asText(json['voidedAt']).isNotEmpty || asText(json['status']) == 'void',
  );
}
