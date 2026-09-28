import 'package:flutter/material.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Wallet/model/wallet_card.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One row of `GET /api/payments/methods`:
///
/// ```json
/// {"id": "pm_123", "type": "card", "brand": "visa", "last4": "4242",
///  "expMonth": 12, "expYear": 2028, "isDefault": true}
/// ```
///
/// Unlike every other list endpoint in this app, that one answers with a bare
/// JSON array rather than an `{items: […]}` envelope — see
/// `PaymentsService.methods`.
@immutable
class SavedPaymentMethod {
  const SavedPaymentMethod({
    required this.id,
    this.type = 'card',
    this.brand = '',
    this.last4 = '',
    this.expMonth = 0,
    this.expYear = 0,
    this.isDefault = false,
  });

  final String id;

  /// "card" today. Anything else is still listed, just without card wording.
  final String type;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;

  /// The method the user has nominated. It is what the payment picker opens
  /// pre-selected on, so the common path is one tap on the CTA.
  final bool isDefault;

  bool get isCard => type.toLowerCase() == 'card';

  /// A card is good through the last day of its expiry month. A card whose
  /// date was not sent is not treated as expired — nothing says it is.
  bool get isExpired {
    if (expYear <= 0 || expMonth <= 0) return false;
    final DateTime now = DateTime.now();
    final int year = expYear < 100 ? 2000 + expYear : expYear;
    return year < now.year || (year == now.year && expMonth < now.month);
  }

  /// "Visa •••• 4242" — the same wording the Wallet tab uses for a saved card,
  /// so one card reads identically in both places.
  String get label {
    final String network = brandLabel;
    if (last4.isEmpty) return network.isEmpty ? 'Saved method' : network;
    return '$network •••• $last4';
  }

  /// The brand, title-cased. Unknown networks print as sent rather than being
  /// forced into one of the three this app draws cards for.
  String get brandLabel {
    if (brand.isEmpty) return isCard ? 'Card' : type;
    return brand[0].toUpperCase() + brand.substring(1);
  }

  /// "Expires 12/28". Empty when the backend sent no expiry, in which case the
  /// picker falls back to naming the method type.
  String get expiryLabel {
    if (expMonth <= 0 || expYear <= 0) return '';
    final String month = expMonth.toString().padLeft(2, '0');
    final String year = expYear.toString().padLeft(4, '0');
    return 'Expires $month/${year.substring(year.length - 2)}';
  }

  /// Which glyph the picker draws. Matched on the network so a Visa and a
  /// Mastercard are not both a generic rectangle.
  IconData get icon => isCard
      ? Icons.credit_card_rounded
      : Icons.account_balance_wallet_outlined;

  /// The network as the Wallet tab models it, so a card from this endpoint can
  /// be rendered by the existing card widgets.
  CardBrand get cardBrand => CardBrand.values.firstWhere(
    (b) => b.name == brand.toLowerCase(),
    orElse: () => CardBrand.visa,
  );

  /// "08/27" — the expiry as the card face prints it.
  String get expiryShort {
    if (expMonth <= 0 || expYear <= 0) return '';
    final String month = expMonth.toString().padLeft(2, '0');
    final String year = expYear.toString().padLeft(4, '0');
    return '$month/${year.substring(year.length - 2)}';
  }

  /// "•••• •••• •••• 4242" — the masked number on the card face.
  String get maskedNumber => '•••• •••• •••• ${last4.isEmpty ? '••••' : last4}';

  /// Only the default flag is the app's to change optimistically; everything
  /// else comes back from the API on the next fetch.
  SavedPaymentMethod copyWith({bool? isDefault}) => SavedPaymentMethod(
    id: id,
    type: type,
    brand: brand,
    last4: last4,
    expMonth: expMonth,
    expYear: expYear,
    isDefault: isDefault ?? this.isDefault,
  );

  factory SavedPaymentMethod.fromJson(Map<String, dynamic> json) =>
      SavedPaymentMethod(
        id: asText(json['id']),
        type: asText(json['type']).isEmpty ? 'card' : asText(json['type']),
        brand: asText(json['brand']),
        last4: asText(json['last4']),
        expMonth: asInt(json['expMonth']),
        expYear: asInt(json['expYear']),
        isDefault: json['isDefault'] == true,
      );

  /// The picker row this method becomes on the Cost Estimate screen.
  PaymentMethod toPaymentMethod() => PaymentMethod(
    id: id,
    label: label,
    subtitle: expiryLabel.isEmpty
        ? (isDefault ? 'Default method' : brandLabel)
        : (isDefault ? '${expiryLabel} · Default' : expiryLabel),
    icon: icon,
    // Shown, so the customer sees why it is not offered, but not payable.
    enabled: !isExpired,
  );
}
