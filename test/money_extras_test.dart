// The cancellation fee shown before cancelling, withdrawing wallet money to a
// bank, and the list of invoices: all from the backend's finance work.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Tasker/model/cancellation_quote.dart';
import 'package:latache/Tasker/widgets/task_action_sheets.dart';
import 'package:latache/Wallet/model/invoice.dart';
import 'package:latache/Wallet/model/wallet_withdrawal.dart';
import 'package:latache/Wallet/view/invoices_screen.dart';
import 'package:latache/Wallet/view/withdraw_screen.dart';
import 'package:latache/Wallet/view_model/withdraw_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/invoice_service.dart';
import 'package:latache/services/wallet_service.dart';

import 'support/fake_dio.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocale.supportedLocales,
  home: home,
);

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

CancellationQuote _quote({required bool late}) => CancellationQuote.fromJson({
  'bookingId': '175',
  'cancellable': true,
  'currency': 'MAD',
  'paid': 450,
  'lateCancellationFee': late ? 90 : 0,
  'refund': late ? 360 : 450,
  'feeApplies': late,
  'freeCancellationUntil': '2030-03-01T08:00:00.000Z',
});

class _FakeWallet extends WalletService {
  _FakeWallet({this.unavailable = false}) : super(FakeDio());

  final bool unavailable;
  final List<WithdrawalRequest> sent = [];

  @override
  Future<List<WalletWithdrawal>> withdrawals({int limit = 30}) async => [
    WalletWithdrawal.fromJson({
      'id': 'w0',
      'amount': {'amount': 100, 'currency': 'MAD'},
      'status': 'paid',
      'destination': 'MA64 •••• 1234',
      'requestedAt': '2026-11-20T10:00:00.000Z',
    }),
  ];

  @override
  Future<WalletWithdrawal> requestWithdrawal(
    WithdrawalRequest request, {
    required String idempotencyKey,
  }) async {
    if (unavailable) {
      throw ApiError(
        statusCode: 503,
        code: 'WALLET_WITHDRAWAL_EXECUTION_NOT_CONFIGURED',
        message: 'Not configured',
      );
    }
    sent.add(request);
    return WalletWithdrawal.fromJson({
      'id': 'w1',
      'amount': {'amount': request.amount, 'currency': 'MAD'},
      'status': 'pending_review',
    });
  }
}

class _FakeInvoices extends InvoiceService {
  const _FakeInvoices();

  @override
  Future<PagedResponse<Invoice>> list({int page = 1, int limit = 20}) async =>
      PagedResponse<Invoice>.fromJson({
        'page': 1,
        'totalPages': 1,
        'items': [
          {
            'id': 'i1',
            'number': 'INV-0042',
            'type': 'booking',
            'currency': 'MAD',
            'total': 450,
            'bookingId': '175',
            'issuedAt': '2026-11-26T10:00:00.000Z',
          },
          {
            'id': 'i2',
            'number': 'CN-0003',
            'type': 'credit_note',
            'currency': 'MAD',
            'total': 90,
            'bookingId': '176',
          },
          {
            'id': 'i3',
            'number': 'INV-0050',
            'type': 'booking',
            'details': {'kind': 'late_cancellation'},
            'currency': 'MAD',
            'total': 90,
          },
        ],
      }, Invoice.fromJson);
}

void main() {
  group('cancelling', () {
    test('the quote reads the fee and what comes back', () {
      final CancellationQuote late = _quote(late: true);
      expect(late.feeApplies, isTrue);
      expect(late.fee.amount, 90);
      expect(late.refund.amount, 360);
      expect(_quote(late: false).feeApplies, isFalse);
    });

    testWidgets('late: the sheet shows the fee and the smaller refund', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: CancelBookingSheet(
              taskerName: 'Atif',
              pending: false,
              quote: Future.value(_quote(late: true)),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Late cancellation fee applies'), findsOneWidget);
      expect(find.text('You get back'), findsOneWidget);
      expect(find.textContaining('360'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('early: a free cancellation with the full refund', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: CancelBookingSheet(
              taskerName: 'Atif',
              pending: false,
              quote: Future.value(_quote(late: false)),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Free cancellation'), findsOneWidget);
      expect(find.textContaining('Free to cancel until'), findsOneWidget);
    });
  });

  group('withdrawing', () {
    test('an IBAN or a 24-digit RIB, with spaces, passes; junk does not', () {
      expect(
        WithdrawalRequest.looksValid('MA64 0111 1100 0001 2345 6789 0123'),
        isTrue,
      );
      expect(
        WithdrawalRequest.looksValid('0111 1100 0001 2345 6789 0123'),
        isTrue,
      );
      expect(WithdrawalRequest.looksValid('12345'), isFalse);
      expect(WithdrawalRequest.clean('ma64 0111-1100'), 'MA6401111100');
    });

    testWidgets('a request goes through and shows in the history', (
      tester,
    ) async {
      _tall(tester);
      final _FakeWallet wallet = _FakeWallet();
      final WithdrawViewModel model = WithdrawViewModel(service: wallet);
      await model.load();
      await tester.pumpWidget(
        _app(
          WithdrawScreen(
            available: Money(amount: 500, currency: Currency.fromCode('MAD')),
            viewModel: model,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Sent'), findsOneWidget, reason: 'an earlier one, paid');

      await tester.enterText(find.byType(TextFormField).at(0), '200');
      await tester.enterText(find.byType(TextFormField).at(1), 'Atif Mehmood');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'MA64 0111 1100 0001 2345 6789 0123',
      );
      await tester.tap(find.text('Request withdrawal'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(wallet.sent.single.amount, 200);
      expect(wallet.sent.single.iban, 'MA64011111000001234567890123');
      expect(find.text('In review'), findsOneWidget);
      // Let the confirmation toast finish.
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('more than the balance is refused before sending', (
      tester,
    ) async {
      _tall(tester);
      final _FakeWallet wallet = _FakeWallet();
      await tester.pumpWidget(
        _app(
          WithdrawScreen(
            available: Money(amount: 50, currency: Currency.fromCode('MAD')),
            viewModel: WithdrawViewModel(service: wallet),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).at(0), '200');
      await tester.enterText(find.byType(TextFormField).at(1), 'Atif');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        '011111000001234567890123',
      );
      await tester.tap(find.text('Request withdrawal'));
      await tester.pump();
      expect(find.textContaining('You can withdraw up to'), findsOneWidget);
      expect(wallet.sent, isEmpty);
    });

    testWidgets('switched off on the backend: it says so instead', (
      tester,
    ) async {
      _tall(tester);
      final WithdrawViewModel model = WithdrawViewModel(
        service: _FakeWallet(unavailable: true),
      );
      await tester.pumpWidget(
        _app(
          WithdrawScreen(
            available: Money(amount: 500, currency: Currency.fromCode('MAD')),
            viewModel: model,
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).at(0), '100');
      await tester.enterText(find.byType(TextFormField).at(1), 'Atif');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        '011111000001234567890123',
      );
      await tester.tap(find.text('Request withdrawal'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(find.textContaining("aren't available yet"), findsOneWidget);
    });
  });

  group('invoices', () {
    test('each document knows what it is', () {
      expect(Invoice.kindOf('payment_receipt', null), InvoiceKind.receipt);
      expect(Invoice.kindOf('credit_note', null), InvoiceKind.creditNote);
      expect(
        Invoice.kindOf('booking', {'kind': 'late_cancellation'}),
        InvoiceKind.lateCancellation,
      );
      expect(Invoice.kindOf('booking', null), InvoiceKind.invoice);
    });

    testWidgets('the list shows each one, a refund as money back', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(
        _app(const InvoicesScreen(service: _FakeInvoices())),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Invoice'), findsOneWidget);
      expect(find.text('Credit note (refund)'), findsOneWidget);
      expect(find.text('Late cancellation'), findsOneWidget);
      expect(find.textContaining('B-0175'), findsOneWidget);
      expect(find.textContaining('- '), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
