import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/model/wallet_card.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';
import 'package:latache/Wallet/view/add_payment_method_screen.dart';
import 'package:latache/Wallet/view/payment_history_screen.dart';
import 'package:latache/Wallet/view/payment_methods_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_skeletons.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/view/transaction_details_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Wallet/widgets/wallet_widgets.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Fourth tab: the balance, where it went, and what it can be spent with.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> implements HomeScreenView {
  late WalletViewModel _provider;

  /// How many transactions the tab shows before handing off to the full list.
  static const int _recentCount = 4;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.boot();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  void _open(Widget screen) =>
      pushScreen(context, withNavBar: true, screen: screen);

  /// The amount, then — for a customer with saved cards — which card to pay
  /// with. Without any, there is nothing to choose between, and the new-card
  /// form opens straight after the amount, as it always has.
  Future<void> _addFunds() async {
    final List<SavedPaymentMethod> cards = [
      for (final SavedPaymentMethod method in _provider.cards)
        if (method.isCard) method,
    ];
    final double? amount = await AmountSheet.show(
      context,
      currency: _provider.currency,
      title: AppLocalizations.of(context).walletAddFunds,
      actionLabel: cards.isEmpty
          ? AppLocalizations.of(context).uiAddToWallet
          : AppLocalizations.of(context).actionContinue,
    );
    if (amount == null || !mounted) return;

    TopUpPayment payment = const TopUpPayment.newCard();
    if (cards.isNotEmpty) {
      final TopUpPayment? chosen = await TopUpMethodSheet.show(
        context,
        amount: amount,
        currency: _provider.currency,
        cards: cards,
      );
      // Backing out of "Pay with" cancels the top-up, not just the choice.
      if (chosen == null) return;
      payment = chosen;
    }
    await _provider.addFunds(amount, paymentMethodId: payment.paymentMethodId);
  }

  @override
  Widget build(BuildContext context) {
    final WalletViewModel model = context.watch<WalletViewModel>();
    // The payments endpoint carries no cardholder name; the account holder's
    // is whose card it is.
    final String holder = context.watch<ProfileViewModel>().profile.name;
    final List<WalletTransaction> recent = model.transactions
        .take(_recentCount)
        .toList();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Stack(
        children: [
          Column(
            children: [
              BrandTopBar(title: AppLocalizations.of(context).walletTitle, showBack: false),
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.primary,
                  onRefresh: model.refresh,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      MaxWidthBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (model.loading)
                              const WalletBalanceSkeleton()
                            else ...[
                              BalancePanel(
                                balance: model.balance,
                                currency: model.currency,
                                onAddFunds: _addFunds,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: MoneyTile(
                                      label: AppLocalizations.of(context).walletMoneyIn,
                                      amount: model.moneyIn,
                                      currency: model.currency,
                                      credit: true,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: MoneyTile(
                                      label: AppLocalizations.of(context).walletMoneyOut,
                                      amount: model.moneyOut,
                                      currency: model.currency,
                                      credit: false,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 26),
                            _SectionRow(
                              title: AppLocalizations.of(context).walletPaymentMethods,
                              actionLabel: '+ Add New',
                              onAction: () =>
                                  _open(const AddPaymentMethodScreen()),
                            ),
                            const SizedBox(height: 14),
                            if (model.loading)
                              const CardListSkeleton(count: 1)
                            else ...[
                              for (final SavedPaymentMethod card in model.cards)
                                PaymentCardRow(
                                  card: card,
                                  holder: holder,
                                  selected: card.id == model.selectedCardId,
                                  onTap: () => model.selectCard(card),
                                ),
                              if (model.cards.isEmpty)
                                EmptyStateBox(
                                  icon: Icons.credit_card_off_outlined,
                                  message: AppLocalizations.of(context).walletNoCardsHint,
                                ),
                            ],
                            const SizedBox(height: 4),
                            _ManageCardsLink(
                              onTap: () => _open(const PaymentMethodsScreen()),
                            ),
                            const SizedBox(height: 26),
                            _SectionRow(
                              title: AppLocalizations.of(context).walletRecentTransactions,
                              actionLabel: model.transactions.length > _recentCount
                                  ? AppLocalizations.of(context).uiViewAll
                                  : '',
                              onAction: () => _open(const _AllTransactionsScreen()),
                            ),
                            const SizedBox(height: 14),
                            if (model.transactionsLoading)
                              const TransactionListSkeleton()
                            else ...[
                              for (final WalletTransaction transaction in recent)
                                TransactionRow(
                                  transaction: transaction,
                                  onTap: () =>
                                      _openTransaction(context, transaction),
                                ),
                              if (model.transactions.isEmpty)
                                EmptyStateBox(
                                  icon: Icons.receipt_long_outlined,
                                  message: AppLocalizations.of(context).uiNoTransactions,
                                ),
                              const SizedBox(height: 8),
                              _PaymentHistoryLink(
                                onTap: () => _open(const PaymentHistoryScreen()),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Every wait of a top-up — creating it, charging the card, reading
          // back the balance — used to pass with nothing on screen reacting.
          if (model.toppingUp)
            Positioned.fill(
              child: TopUpProgress(
                amount: model.topUpAmount,
                status: switch (model.topUpStage) {
                  TopUpStage.preparing => AppLocalizations.of(
                    context,
                  ).uiPreparingPayment,
                  TopUpStage.paying => model.topUpCard.isEmpty
                      ? AppLocalizations.of(context).uiConfirmingPayment
                      : AppLocalizations.of(
                          context,
                        ).uiChargingCard(model.topUpCard),
                  TopUpStage.updating || TopUpStage.idle =>
                    AppLocalizations.of(context).uiUpdatingBalance,
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  setViewModel(t) {
    _provider = t;
  }

  @override
  showError(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      text: msg,
    );
  }

  @override
  showSuccess(String msg) {
    if (!mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Section title with its quiet action on the right.
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;

  /// Empty hides the action — used when there is nothing more to show.
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColor.textPrimary,
          ),
        ),
      ),
      if (actionLabel.isNotEmpty)
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              actionLabel,
              maxLines: 1,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ),
    ],
  );
}

class _ManageCardsLink extends StatelessWidget {
  const _ManageCardsLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      children: [
        const Icon(Icons.tune_rounded, size: 16, color: AppColor.primary),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            AppLocalizations.of(context).uiManagePaymentMethods,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColor.primary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The way into every card and wallet payment, failed ones included — the list
/// above is only the wallet's own movements.
class _PaymentHistoryLink extends StatelessWidget {
  const _PaymentHistoryLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 16, color: AppColor.primary),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              AppLocalizations.of(context).paymentHistoryTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColor.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The full ledger, for when the four most recent are not enough.
class _AllTransactionsScreen extends StatelessWidget {
  const _AllTransactionsScreen();

  @override
  Widget build(BuildContext context) {
    final WalletViewModel model = context.watch<WalletViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).uiTransactions),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    children: [
                      for (final WalletTransaction transaction
                          in model.transactions)
                        TransactionRow(
                                  transaction: transaction,
                                  onTap: () =>
                                      _openTransaction(context, transaction),
                                ),
                      if (model.transactions.isEmpty)
                        EmptyStateBox(
                          icon: Icons.receipt_long_outlined,
                          message: AppLocalizations.of(context).uiNoTransactions,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The full record of one transaction, inside the Wallet tab so the nav bar
/// stays on screen.
void _openTransaction(BuildContext context, WalletTransaction transaction) =>
    pushScreen(
      context,
      withNavBar: true,
      screen: TransactionDetailsScreen(transaction: transaction),
    );
