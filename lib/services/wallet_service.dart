import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';
import 'dart:math' as math;

import 'package:latache/Wallet/model/wallet_summary.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';
import 'package:latache/Wallet/model/wallet_withdrawal.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// One page of the wallet ledger.
class TransactionPage {
  const TransactionPage({
    required this.transactions,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<WalletTransaction> transactions;
  final int page;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;

  static const TransactionPage empty = TransactionPage(transactions: []);
}

/// The Wallet tab: the balance summary, the ledger and topping up.
class WalletService {
  WalletService(this._dio);

  final IDio _dio;

  /// `GET /api/payments/wallet` — balance, refunds, total spent and the cards.
  Future<WalletSummary> wallet() async {
    final Map<String, dynamic> body = await _get(
      WALLET,
      const {},
      tag: 'wallet',
    );
    return WalletSummary.fromJson(body);
  }

  /// `GET /api/payments/wallet/transactions`
  Future<TransactionPage> transactions({
    int page = 1,
    int limit = FEED_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> body = await _get(WALLET_TRANSACTIONS, {
      'page': page,
      'limit': limit,
    }, tag: 'transactions');

    final PagedResponse<WalletTransaction> paged = PagedResponse.fromJson(
      body,
      WalletTransaction.fromJson,
    );
    return TransactionPage(
      transactions: paged.items,
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// `POST /api/payments/wallet/topups`
  ///
  /// Carries an `Idempotency-Key` header, which the endpoint requires: a
  /// retried top-up — a flaky connection, an impatient second tap — must not
  /// charge the customer twice. Pass the same [idempotencyKey] when retrying
  /// *the same* top-up, and a fresh one for a new one.
  ///
  /// The returned [WalletTopUp] is a Stripe payment intent, not money in the
  /// wallet: the balance moves only once that intent is confirmed and settles.
  ///
  /// [paymentMethodId] is a saved card's `pm_…`, sent as
  /// `stripePaymentMethodId` — the same field `POST /api/bookings` charges a
  /// saved card with — so the backend can create the intent against that card.
  /// Left out for a new card, which the customer then types into Stripe's
  /// sheet.
  Future<WalletTopUp> topUp(
    double amount, {
    String? paymentMethodId,
    String? idempotencyKey,
  }) async {
    if (amount <= 0) {
      throw ApiError(message: appText.errEnterAmountDot);
    }

    dynamic result;
    try {
      result = await _dio.iPost(
        WALLET_TOPUPS,
        data: {
          'amount': amount,
          if (paymentMethodId != null && paymentMethodId.isNotEmpty)
            'stripePaymentMethodId': paymentMethodId,
        },
        headers: {'Idempotency-Key': idempotencyKey ?? newIdempotencyKey()},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'topUp | catch | WalletService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return WalletTopUp.fromJson(Map<String, dynamic>.from(result));
  }

  /// Asks Latache to send [request.amount] from the wallet to the customer's
  /// bank. The amount is held at once and the transfer waits for review.
  Future<WalletWithdrawal> requestWithdrawal(
    WithdrawalRequest request, {
    required String idempotencyKey,
  }) async {
    dynamic result;
    try {
      result = await _dio.iPost(
        WALLET_WITHDRAWALS,
        data: request.toJson(),
        headers: {'Idempotency-Key': idempotencyKey},
      );
    } catch (e) {
      throw ApiError.from(e);
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return WalletWithdrawal.fromJson(Map<String, dynamic>.from(result));
  }

  /// The customer's withdrawal requests, newest first.
  Future<List<WalletWithdrawal>> withdrawals({int limit = 30}) async {
    final Map<String, dynamic> body = await _get(
      WALLET_WITHDRAWALS,
      {'page': 1, 'limit': limit},
      tag: 'withdrawals',
    );
    final Object? items = body['items'];
    return [
      if (items is List)
        for (final Object? item in items)
          if (item is Map) WalletWithdrawal.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  /// A key unique to one top-up attempt. Time plus randomness rather than a
  /// UUID package — it only has to be unique to this customer's requests, and
  /// pulling in a dependency for that is not worth it.
  static String newIdempotencyKey() {
    final int now = DateTime.now().microsecondsSinceEpoch;
    final int noise = math.Random().nextInt(1 << 32);
    return 'topup-$now-${noise.toRadixString(16)}';
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> query, {
    required String tag,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(url, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | WalletService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
