// Opening an invoice from its chat card must not throw while it loads (it
// once handed setState a Future).

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Messages/view/invoice_pdf_screen.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Wallet/model/invoice.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/invoice_service.dart';

class _SlowInvoices implements InvoiceService {
  final Completer<Uint8List> pending = Completer<Uint8List>();
  int calls = 0;

  @override
  Future<PagedResponse<Invoice>> list({int page = 1, int limit = 20}) async =>
      PagedResponse.empty<Invoice>();

  @override
  Future<Uint8List> pdf(String invoiceId) {
    calls++;
    return pending.future;
  }
}

void main() {
  testWidgets('opens and starts loading without an error', (tester) async {
    final _SlowInvoices invoices = _SlowInvoices();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: InvoicePdfScreen(
          invoiceId: 'inv_1',
          title: 'Invoice',
          service: invoices,
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(invoices.calls, 1);
  });
}
