import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What the customer gets back if they cancel now
/// (`GET /bookings/:id/cancellation-quote`). Inside the late-cancellation
/// window a fee is kept from what was paid; cash and unpaid bookings never
/// carry one.
class CancellationQuote {
  const CancellationQuote({
    required this.paid,
    required this.fee,
    required this.refund,
    this.feeApplies = false,
    this.cancellable = true,
    this.freeUntil,
  });

  final Money paid;
  final Money fee;
  final Money refund;
  final bool feeApplies;
  final bool cancellable;

  /// Cancelling is free until then; null when there is no fee policy.
  final DateTime? freeUntil;

  /// Something was paid, so there is money to talk about.
  bool get hasPayment => paid.amount > 0;

  factory CancellationQuote.fromJson(Map<String, dynamic> json) {
    final Currency currency = Currency.fromCode(asText(json['currency']));
    Money money(Object? value) => Money(amount: asDouble(value), currency: currency);
    return CancellationQuote(
      paid: money(json['paid']),
      fee: money(json['lateCancellationFee']),
      refund: money(json['refund']),
      feeApplies: json['feeApplies'] == true,
      cancellable: json['cancellable'] != false,
      freeUntil: DateTime.tryParse(asText(json['freeCancellationUntil']))?.toLocal(),
    );
  }
}
