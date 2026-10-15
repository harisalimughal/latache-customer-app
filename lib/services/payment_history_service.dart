import 'dart:developer';

import 'package:latache/Wallet/model/payment_record.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// `GET /api/payments/transactions` — every card and wallet payment on the
/// account, newest first, optionally one kind at a time.
class PaymentHistoryService {
  PaymentHistoryService(this._dio);

  final IDio _dio;

  /// The most a page may hold; the endpoint accepts 1–100.
  static const int pageSize = 30;

  Future<PagedResponse<PaymentRecord>> records({
    PaymentKind kind = PaymentKind.all,
    int page = 1,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        PAYMENT_TRANSACTIONS,
        queryParameters: {
          if (kind != PaymentKind.all) 'kind': kind.apiValue,
          'page': page < 1 ? 1 : page,
          'limit': pageSize,
        },
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'records | catch | PaymentHistoryService',
      );
      throw error;
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return PagedResponse.fromJson(
      Map<String, dynamic>.from(result),
      PaymentRecord.fromJson,
    );
  }
}
