import 'package:latache/Wallet/view/invoices_screen.dart';
import 'package:latache/Wallet/view/withdraw_screen.dart';
import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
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
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: GlassPage(child: Stack(
        children: [
          RefreshIndicator(
            color: AppColor.primary,
            onRefresh: model.refresh,
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                WalletHero(
                  loading: model.loading,
                  balance: model.balance,
                  moneyIn: model.moneyIn,
                  moneyOut: model.moneyOut,
                  currency: model.currency,
                  onAddFunds: _addFunds,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
                  child: MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // What people come here to do, before any scrolling.
                        _ActionStrip(
                          actions: [
                            (
                              icon: Icons.account_balance_outlined,
                              label: text.walletQuickWithdraw,
                              onTap: () => _open(
                                WithdrawScreen(
                                  available: model.summary.availableBalance,
                                ),
                              ),
                            ),
                            (
                              icon: Icons.receipt_long_outlined,
                              label: text.invoicesTitle,
                              onTap: () => _open(const InvoicesScreen()),
                            ),
                            (
                              icon: Icons.history_rounded,
                              label: text.walletQuickHistory,
                              onTap: () => _open(const PaymentHistoryScreen()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        _SectionRow(
                          title: text.walletPaymentMethods,
                          actionLabel: text.uiAddNew,
                          onAction: () => _open(const AddPaymentMethodScreen()),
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
                            _EmptyNote(
                              icon: Icons.credit_card_off_outlined,
                              message: text.walletNoCardsHint,
                            ),
                        ],
                        const SizedBox(height: 4),
                        _LinkPill(
                          icon: Icons.tune_rounded,
                          label: text.uiManagePaymentMethods,
                          onTap: () => _open(const PaymentMethodsScreen()),
                        ),
                        const SizedBox(height: 28),
                        _SectionRow(
                          title: text.walletRecentTransactions,
                          actionLabel: model.transactions.length > _recentCount
                              ? text.uiViewAll
                              : '',
                          onAction: () => _open(const _AllTransactionsScreen()),
                        ),
                        const SizedBox(height: 14),
                        if (model.transactionsLoading)
                          const TransactionListSkeleton()
                        else ...[
                          if (recent.isEmpty)
                            _EmptyNote(
                              icon: Icons.receipt_long_outlined,
                              message: text.uiNoTransactions,
                            )
                          else
                            // One card for the lot, with a rule between rows,
                            // rather than four cards stacked.
                            GlassContainer(radius: 24,
                              decoration: BoxDecoration(
                                color: AppColor.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: kCardBorder),
                                boxShadow: AppShadows.card,
                              ),
                              child: Column(
                                children: [
                                  for (int i = 0; i < recent.length; i++) ...[
                                    if (i > 0)
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              start: 66,
                                            ),
                                        child: Container(
                                          height: 1,
                                          color: kCardBorder,
                                        ),
                                      ),
                                    TransactionRow(
                                      flat: true,
                                      transaction: recent[i],
                                      onTap: () =>
                                          _openTransaction(context, recent[i]),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Every wait of a top-up — creating it, charging the card, reading
          // back the balance — used to pass with nothing on screen reacting.
          if (model.toppingUp)
            Positioned.fill(
              child: TopUpProgress(
                amount: model.topUpAmount,
                status: switch (model.topUpStage) {
                  TopUpStage.preparing => text.uiPreparingPayment,
                  TopUpStage.paying =>
                    model.topUpCard.isEmpty
                        ? text.uiConfirmingPayment
                        : text.uiChargingCard(model.topUpCard),
                  TopUpStage.updating ||
                  TopUpStage.idle => text.uiUpdatingBalance,
                },
              ),
            ),
        ],
      )),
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

/// Section title in the display serif, with its quiet action on the right.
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
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.heading(
            fontSize: 24,
            height: 1.15,
            color: AppColor.textPrimary,
          ),
        ),
      ),
      if (actionLabel.isNotEmpty)
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
            child: Text(
              actionLabel,
              maxLines: 1,
              style: AppFonts.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ),
    ],
  );
}

/// The quiet "nothing here yet" line, in one slim row rather than a tall box.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    decoration: BoxDecoration(
      color: AppColor.primary.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColor.primary.withValues(alpha: 0.14)),
    ),
    child: Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: softTint(AppColor.primary, radius: 19, alpha: 0.10),
          child: Icon(icon, size: 19, color: AppColor.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: AppFonts.body(
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// An outlined pill that opens a fuller screen — manage cards, payment history.
class _LinkPill extends StatelessWidget {
  const _LinkPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: GlassContainer(radius: 22,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColor.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColor.primary,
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
      backgroundColor: AppColor.page,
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
                          onTap: () => _openTransaction(context, transaction),
                        ),
                      if (model.transactions.isEmpty)
                        EmptyStateBox(
                          icon: Icons.receipt_long_outlined,
                          message: AppLocalizations.of(context)
                              .uiNoTransactions,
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

/// The shortcuts under the balance, on one frosted-glass panel: each a small
/// terracotta badge with a white icon over a label, split by hairlines.
class _ActionStrip extends StatelessWidget {
  const _ActionStrip({required this.actions});

  final List<({IconData icon, String label, VoidCallback onTap})> actions;

  @override
  Widget build(BuildContext context) => GlassSurface(
    radius: 24,
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (int i = 0; i < actions.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(vertical: 18),
                color: AppColor.textSecondary.withValues(alpha: 0.16),
              ),
            Expanded(child: _StripItem(action: actions[i])),
          ],
        ],
      ),
    ),
  );
}

class _StripItem extends StatelessWidget {
  const _StripItem({required this.action});

  final ({IconData icon, String label, VoidCallback onTap}) action;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: action.label,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppColor.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primary.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(action.icon, size: 21, color: Colors.white),
              ),
              const SizedBox(height: 9),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
