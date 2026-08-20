import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Wallet/model/wallet_card.dart';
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
/// The data is seeded locally for now. When the endpoints land, swap the bodies
/// of the private `_fetch*` methods for API calls — the views do not change.
class WalletViewModel extends ChangeNotifier {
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

  List<WalletTransaction> _transactions = const [];
  List<WalletTransaction> get transactions => _transactions;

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
    try {
      _loading = true;
      notifyListeners();
      _balance = await _fetchBalance();
      _cards = await _fetchCards();
      _transactions = await _fetchTransactions();
      _connections = await _fetchConnections();
      _selectedCardId = _cards.isEmpty
          ? ''
          : _cards.firstWhere((c) => c.isPrimary, orElse: () => _cards.first).id;
    } catch (e) {
      log(e.toString(), name: 'load | catch | WalletViewModel');
      _showError('Could not load your wallet');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  /// Tops the wallet up. The ledger entry is written alongside the new balance
  /// so the tiles and the transaction list move together.
  Future<void> addFunds(double amount) async {
    if (amount <= 0) {
      _showError('Enter an amount to add');
      return;
    }
    _applyTransaction(
      title: 'Wallet Top-up',
      amount: amount,
    );
    _showSuccess('${_money(amount)} added to your wallet');
  }

  Future<void> withdraw(double amount) async {
    if (amount <= 0) {
      _showError('Enter an amount to withdraw');
      return;
    }
    if (amount > _balance) {
      _showError('That is more than your available balance');
      return;
    }
    _applyTransaction(title: 'Withdrawal', amount: -amount);
    _showSuccess('${_money(amount)} is on its way to your bank');
  }

  void _applyTransaction({required String title, required double amount}) {
    _balance += amount;
    _transactions = [
      WalletTransaction(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        createdAt: DateTime.now(),
      ),
      ..._transactions,
    ];
    notifyListeners();
  }

  /// Charges the wallet for a booking. Returns false when the balance will not
  /// cover it, so the payment step can stop before pretending it succeeded.
  bool chargeWallet(double amount, {required String description}) {
    if (amount > _balance) return false;
    _applyTransaction(title: description, amount: -amount);
    return true;
  }

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  // ---------------------------------------------------------------------------
  // Saved cards and one-tap providers.

  List<WalletCard> _cards = const [];
  List<WalletCard> get cards => _cards;

  List<WalletConnection> _connections = const [];
  List<WalletConnection> get connections => _connections;

  String _selectedCardId = '';
  String get selectedCardId => _selectedCardId;

  /// Summary for the Profile row ("Visa ··· 4242").
  String get cardSummary {
    if (_cards.isEmpty) return 'No card added';
    final WalletCard card = _cards.firstWhere(
      (c) => c.isPrimary,
      orElse: () => _cards.first,
    );
    return '${card.brand.label} ··· ${card.last4}';
  }

  void selectCard(WalletCard card) {
    if (_selectedCardId == card.id) return;
    _selectedCardId = card.id;
    notifyListeners();
  }

  /// Promotes a card to primary — the one the booking flow pre-selects.
  void makePrimary(WalletCard card) {
    _cards = _cards.map((c) => c.copyWith(isPrimary: c.id == card.id)).toList();
    _selectedCardId = card.id;
    notifyListeners();
    _showSuccess('${card.shortLabel} is now your primary card');
  }

  void deleteCard(WalletCard card) {
    final bool wasPrimary = card.isPrimary;
    _cards = _cards.where((c) => c.id != card.id).toList();
    // Losing the primary promotes whatever is left, so the booking flow always
    // has something pre-selected.
    if (wasPrimary && _cards.isNotEmpty) {
      _cards = [_cards.first.copyWith(isPrimary: true), ..._cards.skip(1)];
    }
    if (_selectedCardId == card.id) {
      _selectedCardId = _cards.isEmpty ? '' : _cards.first.id;
    }
    notifyListeners();
    _showSuccess('${card.shortLabel} removed');
  }

  void toggleConnection(WalletConnection connection) {
    _connections = _connections
        .map(
          (c) => c.id == connection.id
              ? c.copyWith(connected: !c.connected)
              : c,
        )
        .toList();
    notifyListeners();
    _showSuccess(
      connection.connected
          ? '${connection.label} disconnected'
          : '${connection.label} connected',
    );
  }

  // ---------------------------------------------------------------------------
  // Add Payment Method form.

  final TextEditingController holderController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  bool _savingCard = false;
  bool get savingCard => _savingCard;

  /// Digits only — the spaces the field shows are presentation, and every
  /// check below works on the raw number.
  String get _cardDigits => numberController.text.replaceAll(RegExp(r'\D'), '');

  /// Live brand detection, so the form can show the network as it is typed.
  CardBrand get typedBrand => CardBrandX.fromNumber(_cardDigits);

  bool get canSaveCard =>
      !_savingCard &&
      holderController.text.trim().isNotEmpty &&
      _cardDigits.length >= 13 &&
      _isValidExpiry(expiryController.text) &&
      cvvController.text.trim().length >= 3;

  /// The CTA is enabled off [canSaveCard], so the form has to re-render as the
  /// user types for the button to light up at the right moment.
  void onFormChanged() => notifyListeners();

  /// Empties the form for a fresh card. Deliberately silent: it runs from the
  /// screen's `initState`, before the first build, so there is nothing yet to
  /// rebuild — and notifying there would mark the provider dirty mid-build.
  void beginAddCard() {
    holderController.clear();
    numberController.clear();
    expiryController.clear();
    cvvController.clear();
  }

  bool _isValidExpiry(String value) {
    final RegExpMatch? match = RegExp(
      r'^(\d{2})/?(\d{2})$',
    ).firstMatch(value.trim());
    if (match == null) return false;
    final int month = int.parse(match.group(1)!);
    if (month < 1 || month > 12) return false;
    // A card that expired last month is no use, and the processor would only
    // reject it later with a worse message.
    final int year = 2000 + int.parse(match.group(2)!);
    final DateTime now = DateTime.now();
    return DateTime(year, month + 1).isAfter(DateTime(now.year, now.month));
  }

  /// Stores the card and returns true so the caller can pop back to the list.
  Future<bool> saveCard() async {
    if (!canSaveCard) {
      _showError('Fill in the card details first');
      return false;
    }
    try {
      _savingCard = true;
      notifyListeners();
      final String digits = _cardDigits;
      final WalletCard card = WalletCard(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        brand: CardBrandX.fromNumber(digits),
        holder: holderController.text.trim(),
        // Only the last four are kept — the rest never leaves the form, which
        // is what the security note on the screen promises.
        last4: digits.substring(digits.length - 4),
        expiry: _normalisedExpiry(expiryController.text),
        isPrimary: _cards.isEmpty,
      );
      await _submitCard(card);
      _cards = [..._cards, card];
      if (_selectedCardId.isEmpty) _selectedCardId = card.id;
      _showSuccess('${card.shortLabel} added');
      return true;
    } catch (e) {
      log(e.toString(), name: 'saveCard | catch | WalletViewModel');
      _showError('Could not save that card');
      return false;
    } finally {
      _savingCard = false;
      notifyListeners();
    }
  }

  String _normalisedExpiry(String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    return '${digits.substring(0, 2)}/${digits.substring(2)}';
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
    for (final WalletCard card in _cards)
      PaymentMethod(
        id: card.id,
        label: card.shortLabel,
        subtitle: 'Expires ${card.expiry}',
        icon: Icons.credit_card_rounded,
      ),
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
    numberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Seed data, to be replaced by API calls.

  Future<double> _fetchBalance() async => 1245.50;

  Future<void> _submitCard(WalletCard card) async =>
      Future<void>.delayed(const Duration(milliseconds: 400));

  Future<List<WalletCard>> _fetchCards() async => const [
    WalletCard(
      id: 'card-1',
      brand: CardBrand.visa,
      holder: 'Sarah Al-Mansouri',
      last4: '4242',
      expiry: '08/27',
      isPrimary: true,
    ),
    WalletCard(
      id: 'card-2',
      brand: CardBrand.mastercard,
      holder: 'Sarah Al-Mansouri',
      last4: '8899',
      expiry: '12/26',
    ),
  ];

  Future<List<WalletConnection>> _fetchConnections() async => const [
    WalletConnection(
      id: 'apple_pay',
      label: 'Apple Pay',
      background: Color(0xFF111111),
      foreground: Colors.white,
      connected: true,
    ),
    WalletConnection(
      id: 'stc_pay',
      label: 'stc pay',
      background: Color(0xFF5B2D8E),
      foreground: Colors.white,
    ),
    WalletConnection(
      id: 'google_pay',
      label: 'Google Pay',
      background: Color(0xFF2E6FD8),
      foreground: Colors.white,
    ),
  ];

  Future<List<WalletTransaction>> _fetchTransactions() async {
    final DateTime now = DateTime.now();
    return [
      WalletTransaction(
        id: '1',
        title: 'Payment to Marcus',
        amount: -108.90,
        createdAt: DateTime(now.year, now.month, 23),
      ),
      WalletTransaction(
        id: '2',
        title: 'Wallet Top-up',
        amount: 500,
        createdAt: DateTime(now.year, now.month, 20),
      ),
      WalletTransaction(
        id: '3',
        title: 'Payment to Ahmed',
        amount: -85.50,
        createdAt: DateTime(now.year, now.month, 18),
      ),
      WalletTransaction(
        id: '4',
        title: 'Refund from Omar',
        amount: 50,
        createdAt: DateTime(now.year, now.month, 12),
      ),
      WalletTransaction(
        id: '5',
        title: 'Payment to Sarah',
        amount: -120,
        createdAt: DateTime(now.year, now.month, 4),
      ),
    ];
  }
}
