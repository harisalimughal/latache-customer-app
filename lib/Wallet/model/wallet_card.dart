import 'package:flutter/material.dart';

/// Card networks the wallet can hold. The brand decides the card's colour, so
/// the user recognises their Visa in the stack before reading the digits.
enum CardBrand { visa, mastercard, amex }

extension CardBrandX on CardBrand {
  String get label => switch (this) {
    CardBrand.visa => 'Visa',
    CardBrand.mastercard => 'Mastercard',
    CardBrand.amex => 'Amex',
  };

  /// Each network's own identity, darkened enough that white type sits on it
  /// at full contrast.
  Gradient get gradient => switch (this) {
    CardBrand.visa => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2E3A8C), Color(0xFF1B2557)],
    ),
    CardBrand.mastercard => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD8433A), Color(0xFFA82A22)],
    ),
    CardBrand.amex => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2A7DA8), Color(0xFF16536F)],
    ),
  };

  /// Detects the network from the digits as they are typed, so the user never
  /// has to tell us what they already told us.
  static CardBrand fromNumber(String digits) {
    if (digits.startsWith('4')) return CardBrand.visa;
    if (digits.startsWith('5') || digits.startsWith('2')) {
      return CardBrand.mastercard;
    }
    if (digits.startsWith('34') || digits.startsWith('37')) return CardBrand.amex;
    return CardBrand.visa;
  }
}

/// One saved card, as the wallet and the payment picker show it.
@immutable
class WalletCard {
  const WalletCard({
    required this.id,
    required this.brand,
    required this.holder,
    required this.last4,
    required this.expiry,
    this.isPrimary = false,
  });

  final String id;
  final CardBrand brand;
  final String holder;

  /// Only the last four digits ever reach this app — the rest stays with the
  /// payment processor, which is what the security note on the form promises.
  final String last4;

  /// Pre-formatted "MM/YY".
  final String expiry;
  final bool isPrimary;

  String get maskedNumber => '•••• •••• •••• $last4';

  /// One-line form for the picker rows ("Visa •••• 4242").
  String get shortLabel => '${brand.label} •••• $last4';

  WalletCard copyWith({bool? isPrimary}) => WalletCard(
    id: id,
    brand: brand,
    holder: holder,
    last4: last4,
    expiry: expiry,
    isPrimary: isPrimary ?? this.isPrimary,
  );

  factory WalletCard.fromJson(Map<String, dynamic> json) => WalletCard(
    id: (json['id'] ?? '').toString(),
    brand: CardBrand.values.firstWhere(
      (b) => b.name == json['brand'],
      orElse: () => CardBrand.visa,
    ),
    holder: (json['holder'] ?? '').toString(),
    last4: (json['last4'] ?? '').toString(),
    expiry: (json['expiry'] ?? '').toString(),
    isPrimary: json['is_primary'] == true,
  );
}

/// A one-tap wallet provider (Apple Pay, stc pay, Google Pay). These are not
/// cards — they are connections, so they carry a connected flag rather than
/// any card detail.
@immutable
class WalletConnection {
  const WalletConnection({
    required this.id,
    required this.label,
    required this.background,
    required this.foreground,
    this.connected = false,
  });

  final String id;
  final String label;
  final Color background;
  final Color foreground;
  final bool connected;

  String get status => connected ? 'Connected' : 'Not Connected';

  WalletConnection copyWith({bool? connected}) => WalletConnection(
    id: id,
    label: label,
    background: background,
    foreground: foreground,
    connected: connected ?? this.connected,
  );
}
