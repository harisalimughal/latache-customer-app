import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// The answer to `GET /api/payments/wallet` — the balance, the two summary
/// figures and the cards, in one call.
@immutable
class WalletSummary {
  const WalletSummary({
    this.availableBalance = Money.zero,
    this.refunds = Money.zero,
    this.totalSpent = Money.zero,
    this.hasSavedCard = false,
    this.defaultCardId = '',
    this.savedCards = const [],
    this.attachCardEndpoint = '',
  });

  final Money availableBalance;

  /// Money refunded to the customer, and everything they have spent. Both are
  /// lifetime figures from the backend, not this month's — see
  /// `WalletViewModel.moneyIn` for the monthly tiles the design asks for.
  final Money refunds;
  final Money totalSpent;

  final bool hasSavedCard;

  /// Which of [savedCards] is the default. Also readable from the cards
  /// themselves; stated separately by the backend, and trusted here.
  final String defaultCardId;
  final List<SavedPaymentMethod> savedCards;

  /// Where to start adding a card, given by the backend rather than assembled
  /// on the client — so a change of route needs no app release.
  final String attachCardEndpoint;

  Currency get currency => availableBalance.currency;

  static const WalletSummary empty = WalletSummary();

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    final Object? cards = json['savedCards'];
    return WalletSummary(
      availableBalance: Money.read(json['availableBalance']),
      refunds: Money.read(json['refunds']),
      totalSpent: Money.read(json['totalSpent']),
      hasSavedCard: json['hasSavedCard'] == true,
      defaultCardId: asText(json['defaultCardId']),
      savedCards: [
        if (cards is List)
          for (final entry in cards)
            if (entry is Map)
              SavedPaymentMethod.fromJson(Map<String, dynamic>.from(entry)),
      ],
      attachCardEndpoint: asText(json['attachCardEndpoint']),
    );
  }
}

/// The answer to `POST /api/payments/setup-intent` — what the Stripe SDK needs
/// in order to attach a card without the number ever touching this app or the
/// Latache backend.
@immutable
class PaymentSetupIntent {
  const PaymentSetupIntent({
    this.id = '',
    this.clientSecret = '',
    this.customerId = '',
  });

  final String id;

  /// Handed to Stripe's SDK to confirm the card. It is a credential — never
  /// log it, and never send it anywhere but Stripe.
  final String clientSecret;
  final String customerId;

  bool get isUsable => clientSecret.isNotEmpty;

  factory PaymentSetupIntent.fromJson(Map<String, dynamic> json) =>
      PaymentSetupIntent(
        id: asText(json['id']),
        clientSecret: asText(json['clientSecret']),
        customerId: asText(json['customerId']),
      );
}

/// The answer to `POST /api/payments/wallet/topups`.
///
/// A top-up is not money in the wallet yet: the backend creates a Stripe
/// payment intent and hands back its secret, and the balance only moves once
/// that intent is confirmed and settles.
@immutable
class WalletTopUp {
  const WalletTopUp({
    this.transactionId = '',
    this.paymentIntentId = '',
    this.clientSecret = '',
    this.amount = Money.zero,
    this.status = '',
  });

  final String transactionId;
  final String paymentIntentId;

  /// A credential, like [PaymentSetupIntent.clientSecret].
  final String clientSecret;
  final Money amount;

  /// Stripe's own state, e.g. `requires_payment_method`, `requires_action`,
  /// `processing`, `succeeded`.
  final String status;

  /// True when the customer still has something to do before the money moves
  /// — enter a card, pick one, or approve it with their bank — which is the
  /// documented example's state, and the usual one.
  ///
  /// `processing` is not one of those: Stripe already has the payment, and a
  /// second confirmation of it would be refused.
  bool get needsConfirmation => status != 'succeeded' && status != 'processing';

  factory WalletTopUp.fromJson(Map<String, dynamic> json) => WalletTopUp(
    transactionId: asText(json['transactionId']),
    paymentIntentId: asText(json['paymentIntentId']),
    clientSecret: asText(json['clientSecret']),
    amount: Money.read(json['amount']),
    status: asText(json['status']),
  );
}
