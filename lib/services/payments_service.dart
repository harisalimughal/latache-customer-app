import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/model/wallet_summary.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The customer's saved cards: listing them, changing the default, removing
/// one, and starting the flow that attaches a new one.
///
/// They are read by the payment picker on the Cost Estimate screen, the
/// Payment Methods screen and the Wallet tab.
class PaymentsService {
  PaymentsService(this._dio);

  final IDio _dio;

  /// The saved methods, default first.
  ///
  /// This endpoint is the odd one out: it answers with a **bare JSON array**
  /// rather than the `{items, page, …}` envelope every other list endpoint
  /// uses, so it is parsed here by hand instead of through `PagedResponse`. An
  /// envelope is accepted too, in case it is normalised later.
  Future<List<SavedPaymentMethod>> methods() async {
    dynamic result;
    try {
      result = await _dio.iGet(PAYMENT_METHODS);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'methods | catch | PaymentsService',
      );
      throw error;
    }

    final Object? rows = result is Map ? result['items'] : result;
    if (rows is! List) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final List<SavedPaymentMethod> methods = [
      for (final Object? entry in rows)
        if (entry is Map)
          SavedPaymentMethod.fromJson(Map<String, dynamic>.from(entry)),
    ];

    // The user's nominated method leads the list, which is also what the
    // picker pre-selects.
    methods.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });
    return methods;
  }

  /// `PATCH /api/payments/methods/:id/default` — answers with the updated card.
  Future<SavedPaymentMethod> makeDefault(String id) async {
    dynamic result;
    try {
      result = await _dio.iPatch(paymentMethodDefault(id));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'makeDefault | catch | PaymentsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return SavedPaymentMethod.fromJson(Map<String, dynamic>.from(result));
  }

  /// `DELETE /api/payments/methods/:id`
  Future<void> remove(String id) async {
    try {
      await _dio.iDelete(paymentMethodById(id));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'remove | catch | PaymentsService',
      );
      throw error;
    }
  }

  /// `POST /api/payments/setup-intent` — starts attaching a card.
  ///
  /// The response's `clientSecret` is what Stripe's SDK confirms the card
  /// against, so the card number never reaches this app's servers. It is a
  /// credential: never logged, never sent anywhere but Stripe.
  Future<PaymentSetupIntent> setupIntent() async {
    dynamic result;
    try {
      result = await _dio.iPost(PAYMENT_SETUP_INTENT);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'setupIntent | catch | PaymentsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    final PaymentSetupIntent intent = PaymentSetupIntent.fromJson(
      Map<String, dynamic>.from(result),
    );
    if (!intent.isUsable) {
      throw ApiError(message: appText.errCouldNotStartAddingCard);
    }
    return intent;
  }
}
