import 'package:latache/core/locale/app_text.dart';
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

  /// Presents the payment sheet for a payment intent — a top-up paid with a
  /// new card.
  ///
  /// No customer is passed in, deliberately. The sheet would then list the
  /// customer's saved cards, and the only way here is the customer having just
  /// chosen "New card" over those very cards in the app's own picker.
  Future<PaymentOutcome> confirmPayment({
    required String clientSecret,
    String? amountLabel,
  }) => _present(
    clientSecret: clientSecret,
    fallback: appText.errPaymentNotCompletedDot,
    amountLabel: amountLabel,
  );

  /// Pays a payment intent with a card the customer already saved — a top-up
  /// where they picked one of their cards instead of typing a new one.
  ///
  /// The backend was sent the card with the top-up, and [status] is how far it
  /// got with it:
  ///
  /// * `requires_action` — it confirmed the intent with the card, and the bank
  ///   wants the customer to approve (3-D Secure). Stripe shows that step.
  /// * anything else still open — it only created the intent, so the intent
  ///   is confirmed here with the saved card's id. Stripe runs any 3-D Secure
  ///   step itself. Nothing is typed: the card is already on the account.
  ///
  /// No card number passes through the app either way; only the `pm_…` id,
  /// which is a reference, not a card.
  Future<PaymentOutcome> payWithSavedCard({
    required String clientSecret,
    required String paymentMethodId,
    String status = '',
  }) async {
    final String fallback = appText.errPaymentNotCompletedDot;
    if (clientSecret.isEmpty || paymentMethodId.isEmpty) {
      throw ApiError(message: fallback);
    }
    try {
      final PaymentIntent intent = status == 'requires_action'
          ? await Stripe.instance.handleNextAction(clientSecret)
          : await Stripe.instance.confirmPayment(
              paymentIntentClientSecret: clientSecret,
              data: PaymentMethodParams.cardFromMethodId(
                paymentMethodData: PaymentMethodDataCardFromMethod(
                  paymentMethodId: paymentMethodId,
                ),
              ),
            );
      return switch (intent.status) {
        // Processing is Stripe having accepted it: the balance follows from
        // the backend's webhook, as it does for a new card.
        PaymentIntentsStatus.Succeeded ||
        PaymentIntentsStatus.Processing ||
        PaymentIntentsStatus.RequiresCapture => PaymentOutcome.paid,
        // Back to needing a card means this one was refused.
        PaymentIntentsStatus.RequiresPaymentMethod => throw ApiError(
          message:
              appText.errCardDeclinedTryAnotherOrAdd,
        ),
        _ => throw ApiError(message: fallback),
      };
    } on StripeException catch (e) {
      // Closing the bank's approval screen is a cancel, not an error.
      if (e.error.code == FailureCode.Canceled) return PaymentOutcome.cancelled;
      log('${e.error.code} ${e.error.message}', name: 'StripeCheckout');
      throw ApiError(message: _message(e, fallback));
    } on ApiError {
      rethrow;
    } catch (e) {
      log('$e', name: 'StripeCheckout');
      throw ApiError(message: fallback);
    }
  }

  /// Runs the bank's confirmation step (3-D Secure) for an intent the backend
  /// already confirmed — a booking charge that came back `requires_action`.
  Future<PaymentOutcome> handleNextAction(String clientSecret) async {
    final String fallback = appText.errPaymentNotCompletedDot;
    if (clientSecret.isEmpty) throw ApiError(message: fallback);
    try {
      final PaymentIntent intent = await Stripe.instance.handleNextAction(
        clientSecret,
      );
      return switch (intent.status) {
        PaymentIntentsStatus.Succeeded ||
        PaymentIntentsStatus.Processing ||
        PaymentIntentsStatus.RequiresCapture => PaymentOutcome.paid,
        PaymentIntentsStatus.RequiresPaymentMethod => throw ApiError(
          message: appText.errCardDeclinedTryAnother,
        ),
        _ => throw ApiError(message: fallback),
      };
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return PaymentOutcome.cancelled;
      log('${e.error.code} ${e.error.message}', name: 'StripeCheckout');
      throw ApiError(message: _message(e, fallback));
    } on ApiError {
      rethrow;
    } catch (e) {
      log('$e', name: 'StripeCheckout');
      throw ApiError(message: fallback);
    }
  }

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
    final String fallback = appText.errCardNotSaved;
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
