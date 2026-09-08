import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/model/wallet_summary.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/stripe_checkout.dart';
import 'package:latache/services/wallet_service.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';

/// The one view model behind the money in the app: the Wallet tab, the Payment
/// Methods screen reached from either Wallet or Profile, and the Add Payment
/// Method form.
///
/// It is also what the booking flow charges against — [paymentOptions] is the
/// list the cost estimate offers — so the balance the user tops up here is the
/// same number the payment step checks. That shared truth is the reason the
/// three screens sit behind one view model rather than three.
///
/// Three endpoints back it:
///
/// * `GET /api/payments/wallet` — the balance and the saved cards
/// * `GET /api/payments/wallet/transactions` — the ledger
/// * `POST /api/payments/wallet/topups` — adding funds
///
/// plus `PATCH`/`DELETE` on `/api/payments/methods/:id` for the cards.
class WalletViewModel extends ChangeNotifier {
  /// The services are injected so tests can hand in a fake [IDio] without a
  /// network; in the app they are built on the shared [FlutterDio], which is
  /// what attaches the bearer token.
  WalletViewModel({
    WalletService? wallet,
    PaymentsService? payments,
    StripeCheckout? stripe,
  }) : _wallet = wallet ?? WalletService(FlutterDio()),
       _payments = payments ?? PaymentsService(FlutterDio()),
       _stripe = stripe ?? const StripeCheckout();

  final WalletService _wallet;
  final PaymentsService _payments;
  final StripeCheckout _stripe;
  // ---------------------------------------------------------------------------
  // Attached views. Several screens share this view model, so each attaches on
  // init and detaches on dispose; errors surface on whichever screen is on top.

  final List<HomeScreenView> _views = [];

  void init({required HomeScreenView view}) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(HomeScreenView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  void _showSuccess(String msg) {
    if (_views.isNotEmpty) _views.last.showSuccess(msg);
  }

  /// Every network failure ends here: the API's own message when it sent one,
  /// and the screen's fallback when it did not.
  void _showApiError(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    log('${apiError.statusCode} ${apiError.displayMessage}',
        name: 'WalletViewModel');
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
  }

  /// Called from the Wallet tab's `initState`. Deferred to after the frame
  /// because the first `notifyListeners` would otherwise land mid-build.
  void boot() {
    if (_booted) return;
    _booted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  bool _booted = false;

  // ---------------------------------------------------------------------------
  // Balance and activity.

  bool _loading = true;
  bool get loading => _loading;

  double _balance = 0;
  double get balance => _balance;

  WalletSummary _summary = WalletSummary.empty;

  /// The whole `GET /api/payments/wallet` answer, for the figures the tiles
  /// below the balance do not cover.
  WalletSummary get summary => _summary;

  /// The balance in the currency the backend quoted it in.
  String get balanceLabel => _summary.availableBalance.label;

  List<WalletTransaction> _transactions = const [];
  List<WalletTransaction> get transactions => _transactions;

  bool _transactionsLoading = true;
  bool get transactionsLoading => _transactionsLoading;

  int _transactionPage = 1;
  int _transactionPages = 1;
  bool _loadingMore = false;

  bool get hasMoreTransactions => _transactionPage < _transactionPages;
  bool get loadingMoreTransactions => _loadingMore;

  /// The two tiles under the balance. Derived from the ledger rather than
  /// stored, so they can never disagree with the transactions listed below.
  double get moneyIn => _monthTotal(credit: true);
  double get moneyOut => _monthTotal(credit: false);

  double _monthTotal({required bool credit}) {
    final DateTime now = DateTime.now();
    return _transactions
        .where(
          (t) =>
              t.isCredit == credit &&
              t.createdAt.year == now.year &&
              t.createdAt.month == now.month,
        )
        .fold(0.0, (sum, t) => sum + t.amount.abs());
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    // Two independent calls: a failed ledger should not blank the balance, and
    // a failed balance should not hide the ledger.
    await Future.wait([_loadWallet(), loadTransactions()]);

    _loading = false;
    notifyListeners();
  }

  /// `GET /api/payments/wallet`
  Future<void> _loadWallet() async {
    try {
      final WalletSummary summary = await _wallet.wallet();
      _summary = summary;
      _balance = summary.availableBalance.amount;
      _cards = summary.savedCards;
      _selectedCardId = summary.defaultCardId.isNotEmpty
          ? summary.defaultCardId
          : (_cards.isEmpty ? '' : _cards.first.id);
    } catch (e) {
      _showApiError(e, 'Could not load your wallet');
    }
  }

  /// `GET /api/payments/wallet/transactions`
  Future<void> loadTransactions({int page = 1}) async {
    try {
      if (page == 1) _transactionsLoading = true;
      final TransactionPage result = await _wallet.transactions(page: page);
      _transactions = page == 1
          ? result.transactions
          : [..._transactions, ...result.transactions];
      _transactionPage = result.page;
      _transactionPages = result.totalPages;
    } catch (e) {
      if (page == 1) _transactions = const [];
      _showApiError(e, 'Could not load your transactions');
    } finally {
      _transactionsLoading = false;
      notifyListeners();
    }
  }

  /// Appends the next page of the ledger.
  Future<void> loadMoreTransactions() async {
    if (_loadingMore || !hasMoreTransactions) return;
    _loadingMore = true;
    notifyListeners();
    await loadTransactions(page: _transactionPage + 1);
    _loadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() => load();

  bool _toppingUp = false;
  bool get toppingUp => _toppingUp;

  /// `POST /api/payments/wallet/topups`, then Stripe's payment sheet.
  ///
  /// Two steps, because a top-up is two things. The endpoint creates a Stripe
  /// payment intent and hands back its `clientSecret`; the customer then
  /// confirms that intent with a card in [StripeCheckout]'s sheet. The card
  /// never touches this app.
  ///
  /// Even a confirmed intent is not money in the wallet yet — Stripe settles
  /// asynchronously and the backend credits the balance from its webhook. So
  /// this never adds to the balance itself: it re-reads the wallet and lets
  /// the server say what the balance now is, which may still be the old one
  /// for a moment.
  ///
  /// Returns the top-up when it was paid, and null when it was not — a
  /// cancelled sheet included, which is silent because nothing was charged.
  Future<WalletTopUp?> addFunds(double amount) async {
    if (amount <= 0) {
      _showError('Enter an amount to add');
      return null;
    }
    try {
      _toppingUp = true;
      notifyListeners();
      final WalletTopUp topUp = await _wallet.topUp(amount);

      if (topUp.needsConfirmation) {
        final PaymentOutcome outcome = await _stripe.confirmPayment(
          clientSecret: topUp.clientSecret,
          amountLabel: topUp.amount.label,
        );
        if (outcome == PaymentOutcome.cancelled) {
          // The intent stays open on Stripe's side; the next attempt makes a
          // new one. Nothing to say — the customer closed the sheet.
          await _loadWallet();
          return null;
        }
      }

      await _loadWallet();
      _showSuccess('${topUp.amount.label} added to your wallet');
      return topUp;
    } catch (e) {
      _showApiError(e, 'Could not add funds');
      return null;
    } finally {
      _toppingUp = false;
      notifyListeners();
    }
  }

  /// No withdrawal endpoint was specified, so this reports honestly instead of
  /// moving a balance the server does not agree with.
  Future<void> withdraw(double amount) async {
    if (amount <= 0) {
      _showError('Enter an amount to withdraw');
      return;
    }
    if (amount > _balance) {
      _showError('That is more than your available balance');
      return;
    }
    _showError('Withdrawals arrive with the payout endpoint');
  }

  /// Wallet money, in the currency the backend quoted the balance in.
  String _money(double value) =>
      _summary.availableBalance.currency.formatExact(value);

  // ---------------------------------------------------------------------------
  // Saved cards and one-tap providers.

  List<SavedPaymentMethod> _cards = const [];
  List<SavedPaymentMethod> get cards => _cards;

  String _selectedCardId = '';
  String get selectedCardId => _selectedCardId;

  /// Summary for the Profile row ("Visa ··· 4242").
  String get cardSummary {
    if (_cards.isEmpty) return 'No card added';
    final SavedPaymentMethod card = _cards.firstWhere(
      (c) => c.isDefault,
      orElse: () => _cards.first,
    );
    return '${card.brandLabel} ··· ${card.last4}';
  }

  void selectCard(SavedPaymentMethod card) {
    if (_selectedCardId == card.id) return;
    _selectedCardId = card.id;
    notifyListeners();
  }

  /// `PATCH /api/payments/methods/:id/default` — the card the booking flow
  /// pre-selects.
  ///
  /// Optimistic: the radio moves at once and the call catches up. A failure
  /// puts it back rather than leaving a default the server never recorded.
  Future<void> makePrimary(SavedPaymentMethod card) async {
    final List<SavedPaymentMethod> before = _cards;
    _cards = _cards.map((c) => c.copyWith(isDefault: c.id == card.id)).toList();
    _selectedCardId = card.id;
    notifyListeners();

    try {
      await _payments.makeDefault(card.id);
      _showSuccess('${card.label} is now your primary card');
    } catch (e) {
      _cards = before;
      notifyListeners();
      _showApiError(e, 'Could not change your primary card');
    }
  }

  /// `DELETE /api/payments/methods/:id`
  Future<void> deleteCard(SavedPaymentMethod card) async {
    final List<SavedPaymentMethod> before = _cards;
    final String previousSelection = _selectedCardId;

    _cards = _cards.where((c) => c.id != card.id).toList();
    // Losing the default promotes whatever is left, so the booking flow always
    // has something pre-selected. The server does the same; this keeps the
    // screen in step until the next fetch confirms it.
    if (card.isDefault && _cards.isNotEmpty) {
      _cards = [_cards.first.copyWith(isDefault: true), ..._cards.skip(1)];
    }
    if (_selectedCardId == card.id) {
      _selectedCardId = _cards.isEmpty ? '' : _cards.first.id;
    }
    notifyListeners();

    try {
      await _payments.remove(card.id);
      _showSuccess('${card.label} removed');
    } catch (e) {
      _cards = before;
      _selectedCardId = previousSelection;
      notifyListeners();
      _showApiError(e, 'Could not remove that card');
    }
  }

  // ---------------------------------------------------------------------------
  // Add Payment Method form.

  /// The one field of the form this app is allowed to hold. The card itself
  /// is typed into Stripe's own widget, which never hands its contents over.
  final TextEditingController holderController = TextEditingController();

  bool _savingCard = false;
  bool get savingCard => _savingCard;

  /// Whether Stripe's card field says it has a complete, valid card. It is the
  /// only thing this app knows about the number — not its digits, not its
  /// brand — and it arrives through [onCardChanged].
  bool _cardComplete = false;
  bool get cardComplete => _cardComplete;

  bool get canSaveCard =>
      !_savingCard && holderController.text.trim().isNotEmpty && _cardComplete;

  /// The CTA is enabled off [canSaveCard], so the form has to re-render as the
  /// user types for the button to light up at the right moment.
  void onFormChanged() => notifyListeners();

  /// Stripe's card field reporting whether what is typed is now a usable card.
  void onCardChanged(bool complete) {
    if (_cardComplete == complete) return;
    _cardComplete = complete;
    notifyListeners();
  }

  /// Empties the form for a fresh card. Deliberately silent: it runs from the
  /// screen's `initState`, before the first build, so there is nothing yet to
  /// rebuild — and notifying there would mark the provider dirty mid-build.
  ///
  /// Stripe's field is not cleared here — it is rebuilt empty with the screen.
  void beginAddCard() {
    holderController.clear();
    _cardComplete = false;
  }

  /// The intent the last "Save Payment Method" started, if any.
  PaymentSetupIntent? _setupIntent;
  PaymentSetupIntent? get setupIntent => _setupIntent;

  /// Starts attaching a card through `POST /api/payments/setup-intent`.
  ///
  /// Two steps, as with [addFunds]. The endpoint creates a Stripe setup
  /// intent — an authorisation to charge later rather than a charge — and
  /// Stripe's SDK then confirms it against the card in the on-screen card
  /// field, attaching it to the customer.
  ///
  /// The card never reaches this app or its servers: it is typed into Stripe's
  /// own widget and read from there by the native SDK, which is exactly what
  /// the security note on the form promises. All this view model ever sees is
  /// [cardComplete] and the cardholder's name.
  ///
  /// Returns true once the card is saved, so the screen can pop back to a list
  /// that has actually changed.
  Future<bool> saveCard() async {
    if (!canSaveCard) {
      _showError('Fill in the card details first');
      return false;
    }
    try {
      _savingCard = true;
      notifyListeners();

      _setupIntent = await _payments.setupIntent();
      final PaymentOutcome outcome = await _stripe.saveCard(
        clientSecret: _setupIntent!.clientSecret,
        cardholderName: holderController.text.trim(),
      );
      if (outcome == PaymentOutcome.cancelled) return false;

      // The list is the authority on what is saved, so it is re-read rather
      // than having a card appended to it locally.
      await _loadWallet();
      _showSuccess('Card saved');
      return true;
    } catch (e) {
      _showApiError(e, 'Could not save that card');
      return false;
    } finally {
      _savingCard = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // What the booking flow can charge.

  /// The payment picker on the cost estimate: the wallet first, then every
  /// saved card. Built here so adding a card in the wallet shows up in the
  /// booking flow without either screen knowing about the other.
  List<PaymentMethod> get paymentOptions => [
    PaymentMethod(
      id: 'wallet',
      label: 'Latache Wallet',
      subtitle: 'Balance: ${_money(_balance)}',
      icon: Icons.account_balance_wallet_outlined,
    ),
    for (final SavedPaymentMethod card in _cards) card.toPaymentMethod(),
    // Always last: the row that exists to be tapped when nothing above fits.
    const PaymentMethod(
      id: 'add_card',
      label: 'Credit/Debit Card',
      subtitle: 'Add new card',
      icon: Icons.add_card_outlined,
      enabled: false,
    ),
  ];

  @override
  void dispose() {
    holderController.dispose();
    super.dispose();
  }
}
