import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:latache/sdk/network/dio_instance.dart';
import 'package:latache/sdk/network/token_refresher.dart';
import 'package:latache/Wallet/model/invoice.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Fetches an invoice or payment receipt as a PDF (`GET /invoices/:id/pdf`),
/// signed in as the customer.
class InvoiceService {
  const InvoiceService();

  /// One page of the customer's invoices, receipts and credit notes, newest
  /// first.
  Future<PagedResponse<Invoice>> list({int page = 1, int limit = 20}) async {
    final dynamic result = await FlutterDio().iGet(
      INVOICES,
      queryParameters: {'page': page, 'limit': limit},
    );
    if (result is! Map) return PagedResponse.empty<Invoice>();
    return PagedResponse<Invoice>.fromJson(
      Map<String, dynamic>.from(result),
      Invoice.fromJson,
    );
  }

  Future<Uint8List> pdf(String invoiceId) async {
    final Response<List<int>> response = await withFreshToken(
      (token) => dioInstance(token).get<List<int>>(
        invoicePdfUrl(invoiceId),
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Accept': 'application/pdf'},
        ),
      ),
    );
    final List<int> bytes = response.data ?? const [];
    if (bytes.isEmpty) throw StateError('Empty invoice');
    return Uint8List.fromList(bytes);
  }
}
