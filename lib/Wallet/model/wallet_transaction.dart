import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Where a transaction got to. Anything not [completed] is still shown, so a
/// pending top-up does not look like money that vanished.
enum TransactionStatus { completed, pending, failed }

extension TransactionStatusX on TransactionStatus {
  String get label => switch (this) {
    TransactionStatus.completed => 'Completed',
    TransactionStatus.pending => 'Pending',
    TransactionStatus.failed => 'Failed',
  };

  /// The API's own vocabulary, which is Stripe's.
  static TransactionStatus from(String value) => switch (value.toLowerCase()) {
    'succeeded' || 'completed' || 'complete' => TransactionStatus.completed,
    'failed' || 'canceled' || 'cancelled' => TransactionStatus.failed,
    _ => TransactionStatus.pending,
  };
}

/// One line in "Recent Transactions", from
/// `GET /api/payments/wallet/transactions`.
///
/// `balanceDelta` is the single source of truth for direction: it picks the
/// arrow, the colour and the leading + or -, so a credit can never be drawn as
/// a debit. `amount` is always positive — it is the size of the movement, not
/// its sign.
@immutable
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.createdAt,
    this.status = TransactionStatus.completed,
    this.kind = '',
    this.bookingId = '',
    this.providerReference = '',
    this.currency = Currency.fallback,
  });

  final String id;

  /// The API's `description`.
  final String title;

  /// The API's `balanceDelta`: positive for money in, negative for money out.
  final double amount;
  final DateTime createdAt;
  final TransactionStatus status;

  /// `wallet_topup`, `booking_charge`, `refund`, … Kept verbatim so a new kind
  /// is visible rather than hidden behind a guess.
  final String kind;

  /// The booking this paid for, when it paid for one.
  final String bookingId;

  /// Stripe's own id for the movement, for support to trace a payment.
  final String providerReference;

  /// The entry's own `amount.currency`. Once hard-coded to dollars, which
  /// printed a dirham top-up with a `$` in front of it.
  final Currency currency;

  bool get isCredit => amount >= 0;

  /// "$1,245.50" — the size of the movement, unsigned, in its own currency.
  String get formattedMagnitude => NumberFormat.currency(
    symbol: currency.symbol,
    decimalDigits: 2,
  ).format(amount.abs());

  String get formattedAmount => '${isCredit ? '+' : '-'}$formattedMagnitude';

  String get formattedDate => DateFormat('MMMM dd, yyyy').format(createdAt);

  /// "September 05, 2026 · 09:00 AM" — for the details screen, where the time
  /// of day is part of the record.
  String get formattedDateTime =>
      DateFormat('MMMM dd, yyyy · hh:mm a').format(createdAt);

  /// What kind of movement this is, in words. [kind] is the API's code, kept
  /// verbatim on the model; this is only how it is read out.
  String get kindLabel {
    switch (kind.toLowerCase()) {
      case 'wallet_topup' || 'topup' || 'top_up':
        return 'Wallet top-up';
      case 'booking_charge' || 'booking_payment':
        return 'Booking payment';
      case 'refund' || 'booking_refund':
        return 'Refund';
      case 'withdrawal' || 'wallet_withdrawal':
        return 'Withdrawal';
      case 'tip':
        return 'Tip';
      case '':
        return isCredit ? 'Money in' : 'Money out';
    }
    // A kind this app has not met is still named, from its own code.
    final String words = kind.replaceAll(RegExp('[_-]+'), ' ').trim();
    return words.isEmpty
        ? 'Transaction'
        : words[0].toUpperCase() + words.substring(1);
  }

  /// Whether this moved money for a booking, so it has one worth showing.
  /// Top-ups and withdrawals are the wallet's own business, whatever id rides
  /// along with them.
  bool get isForBooking {
    if (bookingId.isEmpty) return false;
    final String k = kind.toLowerCase();
    return !(k.contains('topup') ||
        k.contains('top_up') ||
        k.contains('withdraw'));
  }

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    final Money money = Money.read(json['amount']);
    // `balanceDelta` carries the sign; `amount.amount` is the magnitude. A
    // payload with only the latter falls back to it unsigned, which at least
    // states the size correctly.
    final double delta = json.containsKey('balanceDelta')
        ? asDouble(json['balanceDelta'])
        : money.amount;

    return WalletTransaction(
      id: asText(json['id']),
      title: asText(json['description']),
      amount: delta,
      createdAt:
          DateTime.tryParse(asText(json['createdAt']))?.toLocal() ??
          DateTime.now(),
      status: TransactionStatusX.from(asText(json['status'])),
      kind: asText(json['kind']),
      bookingId: asText(json['bookingId']),
      providerReference: asText(json['providerReference']),
      currency: money.currency,
    );
  }
}
