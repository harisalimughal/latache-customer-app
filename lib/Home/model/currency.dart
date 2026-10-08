import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// The money the prices on a screen are quoted in:
///
/// ```json
/// {"code": "USD", "symbol": "$", "market": "default"}
/// ```
///
/// `GET /api/taskers` states it once for the whole page and `GET
/// /api/taskers/:id` repeats it for the one profile, so every rate the user
/// sees can be printed in the currency the backend actually priced it in
/// rather than a hard-coded dollar sign.
@immutable
class Currency {
  const Currency({this.code = 'USD', this.symbol = '\$', this.market = ''});

  final String code;
  final String symbol;
  final String market;

  /// What every rate on the tasker screens is formatted with. Whole units —
  /// hourly rates are quoted without cents on the cards and the profile.
  String format(double amount) => '$symbol${amount.toStringAsFixed(0)}';

  /// The exact form, for money the user is about to be charged. The cost
  /// breakdown and the pay button use this: a total rounded to whole units
  /// would not match the receipt.
  String formatExact(double amount) => '$symbol${amount.toStringAsFixed(2)}';

  static const Currency fallback = Currency();

  /// `POST /api/bookings/quote` states its currency as a bare code ("USD")
  /// rather than the `{code, symbol}` object the tasker endpoints send, so the
  /// symbol is looked up here. An unknown code prints as itself — "PKR 45" is
  /// still a price a person can read, where a wrong "$45" is a lie.
  factory Currency.fromCode(String code) {
    final String upper = code.trim().toUpperCase();
    if (upper.isEmpty) return fallback;
    return Currency(code: upper, symbol: _symbols[upper] ?? '$upper ');
  }

  static const Map<String, String> _symbols = {
    'USD': '\$',
    'CAD': 'CA\$',
    'AUD': 'A\$',
    'EUR': '€',
    'GBP': '£',
    'AED': 'AED ',
    'SAR': 'SAR ',
    'MAD': 'MAD ',
    'PKR': 'Rs ',
    'INR': '₹',
  };

  factory Currency.fromJson(Map<String, dynamic> json) {
    final String symbol = asText(json['symbol']);
    return Currency(
      code: asText(json['code']).isEmpty ? 'USD' : asText(json['code']),
      symbol: symbol.isEmpty ? '\$' : spaced(symbol),
      market: asText(json['market']),
    );
  }

  /// A symbol made of letters — "MAD", "AED" — needs a space before the
  /// amount: "MAD 9", not "MAD9", which reads as one word. A symbol like "$"
  /// or "€" sits against the number, so those are left alone.
  static String spaced(String symbol) {
    final String trimmed = symbol.trimRight();
    if (trimmed.isEmpty) return symbol;
    final int last = trimmed.codeUnitAt(trimmed.length - 1);
    final bool endsInLetter =
        (last >= 0x41 && last <= 0x5A) || (last >= 0x61 && last <= 0x7A);
    return endsInLetter ? '$trimmed ' : symbol;
  }

  /// Reads the `currency` block out of any envelope that carries one, falling
  /// back to dollars so a payload without it still renders.
  static Currency read(Object? value) => value is Map
      ? Currency.fromJson(Map<String, dynamic>.from(value))
      : fallback;
}

/// An amount and the currency it is in: `{"amount": 1245.5, "currency": "USD"}`.
///
/// The payments and wallet endpoints quote every figure this way rather than
/// as a bare number, so the two travel together and a total can never be
/// printed in the wrong currency.
@immutable
class Money {
  const Money({this.amount = 0, this.currency = Currency.fallback});

  final double amount;
  final Currency currency;

  bool get isZero => amount == 0;

  /// "\$1,245.50" — grouped and to the cent, for money the user is looking at.
  String get label => NumberFormat.currency(
    symbol: currency.symbol,
    decimalDigits: 2,
  ).format(amount);

  /// The same, signed: "+\$100.00" / "-\$108.90". Used where direction matters
  /// more than the number.
  String get signedLabel {
    final String money = NumberFormat.currency(
      symbol: currency.symbol,
      decimalDigits: 2,
    ).format(amount.abs());
    return '${amount < 0 ? '-' : '+'}$money';
  }

  static const Money zero = Money();

  factory Money.fromJson(Map<String, dynamic> json) => Money(
    amount: asDouble(json['amount']),
    currency: Currency.fromCode(asText(json['currency'])),
  );

  /// Reads a money block wherever one appears. A bare number is accepted too,
  /// since some payloads quote an amount without its currency.
  static Money read(Object? value, {Currency? currency}) {
    if (value is Map) {
      final Money money = Money.fromJson(Map<String, dynamic>.from(value));
      // An entry that omitted its own currency inherits the envelope's.
      return currency != null && asText(value['currency']).isEmpty
          ? Money(amount: money.amount, currency: currency)
          : money;
    }
    if (value is num) {
      return Money(
        amount: value.toDouble(),
        currency: currency ?? Currency.fallback,
      );
    }
    return currency == null ? zero : Money(currency: currency);
  }
}
