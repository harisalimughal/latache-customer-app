import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What a payment record is for, as `GET /api/payments/transactions` filters it.
enum PaymentKind {
  all('all'),
  bookingCharge('booking_charge'),
  walletTopUp('wallet_topup'),
  refund('refund');

  const PaymentKind(this.apiValue);

  final String apiValue;

  /// A record's own `kind`, or null for one this app has not met.
  static PaymentKind? from(String value) {
    for (final PaymentKind kind in values) {
      if (kind != all && kind.apiValue == value.toLowerCase()) return kind;
    }
    return null;
  }
}

/// Where a payment got to. Stripe's vocabulary, folded into four outcomes the
/// customer can act on.
enum PaymentOutcome { succeeded, processing, needsAction, failed }

/// One row of the payment history: a card or wallet movement, from
/// `GET /api/payments/transactions`.
///
/// Unlike the wallet ledger this includes card payments for bookings, which
/// never touch the wallet balance, and failed attempts.
@immutable
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.kind,
    required this.amount,
    required this.createdAt,
    this.provider = '',
    this.providerReference = '',
    this.bookingId = '',
    this.status = '',
    this.failureReason = '',
  });

  final String id;

  /// `booking_charge`, `wallet_topup`, `refund`, … kept verbatim.
  final String kind;
  final Money amount;
  final DateTime createdAt;
  final String provider;
  final String providerReference;
  final String bookingId;

  /// The API's own word for the state, kept verbatim.
  final String status;
  final String failureReason;

  PaymentKind? get knownKind => PaymentKind.from(kind);

  bool get isRefund => knownKind == PaymentKind.refund;

  /// Refunds and top-ups bring money in; charges take it out.
  bool get isCredit =>
      knownKind == PaymentKind.refund || knownKind == PaymentKind.walletTopUp;

  PaymentOutcome get outcome => switch (status.toLowerCase()) {
    'succeeded' ||
    'completed' ||
    'complete' ||
    'paid' => PaymentOutcome.succeeded,
    'requires_action' ||
    'requires_confirmation' ||
    'requires_payment_method' => PaymentOutcome.needsAction,
    'failed' || 'canceled' || 'cancelled' => PaymentOutcome.failed,
    _ => PaymentOutcome.processing,
  };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
    id: asText(json['id']),
    kind: asText(json['kind']),
    provider: asText(json['provider']),
    providerReference: asText(json['providerReference']),
    bookingId: asText(json['bookingId']),
    status: asText(json['status']),
    amount: Money.read(json['amount']),
    failureReason: asText(json['failureReason']),
    createdAt:
        DateTime.tryParse(asText(json['createdAt']))?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}
