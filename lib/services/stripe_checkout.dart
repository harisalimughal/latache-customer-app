import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';

/// How a payment sheet ended.
enum PaymentOutcome {
  /// Stripe confirmed the intent — the money is on its way.
  paid,

  /// The customer closed the sheet. Not an error: nothing was charged and
  /// nothing needs saying beyond putting the screen back as it was.
  cancelled,
}

/// The Stripe half of paying: it takes a `clientSecret` the backend created
/// and puts Stripe's own sheet in front of the customer to confirm it.
///
/// The card number never reaches this app or its servers — the sheet is
/// Stripe's, and the device talks to Stripe directly with
/// [STRIPE_PUBLISHABLE_KEY]. That is what keeps the app out of PCI scope.
///
/// Confirming an intent is *not* the same as money in the wallet: Stripe
/// settles asynchronously and the backend credits the balance from its
/// webhook, so callers re-read the wallet afterwards rather than adding the
/// amount themselves.
class StripeCheckout {
  const StripeCheckout();

  /// Wires the publishable key into the native SDKs. Called once from `main`,
  /// before any sheet is presented.
  static Future<void> init() async {
    Stripe.publishableKey = STRIPE_PUBLISHABLE_KEY;
    await Stripe.instance.applySettings();
  }

  /// Presents the payment sheet for a payment intent — the top-up flow.
  Future<PaymentOutcome> confirmPayment({
    required String clientSecret,
    String? amountLabel,
  }) => _present(
    clientSecret: clientSecret,
    fallback: 'The payment could not be completed.',
    amountLabel: amountLabel,
  );

  /// Saves the card currently typed into the on-screen `CardFormField`
  /// against a setup intent — the Add Payment Method form.
  ///
  /// The card is not passed in, because this app never holds it: the native
  /// SDK reads it straight out of Stripe's own field widget, which is why one
  /// has to be on screen when this is called. [cardholderName] is ordinary
  /// billing text and is safe to send.
  Future<PaymentOutcome> saveCard({
    required String clientSecret,
    String cardholderName = '',
  }) async {
    const String fallback = 'The card could not be saved.';
    if (clientSecret.isEmpty) {
      throw ApiError(message: fallback);
    }
    try {
      await Stripe.instance.confirmSetupIntent(
        paymentIntentClientSecret: clientSecret,
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: cardholderName.isEmpty
                ? null
                : BillingDetails(name: cardholderName),
          ),
        ),
      );
      return PaymentOutcome.paid;
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return PaymentOutcome.cancelled;
      log('${e.error.code} ${e.error.message}', name: 'StripeCheckout');
      throw ApiError(message: _message(e, fallback));
    } catch (e) {
      log('$e', name: 'StripeCheckout');
      throw ApiError(message: fallback);
    }
  }

  Future<PaymentOutcome> _present({
    required String clientSecret,
    required String fallback,
    String? amountLabel,
  }) async {
    if (clientSecret.isEmpty) {
      throw ApiError(message: fallback);
    }
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'Latache',
          paymentIntentClientSecret: clientSecret,
          // Cards only, settled on the spot: a wallet that credits on a
          // delayed method would show money the account has not received.
          allowsDelayedPaymentMethods: false,
          primaryButtonLabel: amountLabel == null ? null : 'Pay $amountLabel',
          style: ThemeMode.light,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return PaymentOutcome.paid;
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return PaymentOutcome.cancelled;
      log('${e.error.code} ${e.error.message}', name: 'StripeCheckout');
      throw ApiError(message: _message(e, fallback));
    } catch (e) {
      log('$e', name: 'StripeCheckout');
      throw ApiError(message: fallback);
    }
  }

  /// Stripe's own wording when it has any — "Your card was declined." says
  /// more than any sentence written here could.
  String _message(StripeException e, String fallback) {
    final String stripes =
        e.error.localizedMessage ?? e.error.message ?? '';
    return stripes.isEmpty ? fallback : stripes;
  }
}
