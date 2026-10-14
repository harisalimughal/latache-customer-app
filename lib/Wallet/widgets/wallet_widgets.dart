import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/shimmer.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/model/wallet_card.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';

/// The pieces the money screens repeat: the balance panel, the card artwork,
/// the transaction rows and the amount sheet behind Add Funds.

/// [value] in the currency the backend quoted it in — never an assumed one. The
/// wallet endpoints state a currency on every amount, and each widget below is
/// handed that currency rather than guessing a symbol.
String _money(double value, Currency currency) =>
    Money(amount: value, currency: currency).label;

/// The Wallet tab's opening panel: the brand bar, the page title, the balance
/// in large serif figures, the one action, and this month's money in and out on
/// a frosted strip.
///
/// There is no Withdraw: the wallet is money set aside for booking, not an
/// account to cash out of, so a single full-width Add Funds is the whole
/// action and nothing competes with it.
class WalletHero extends StatelessWidget {
  const WalletHero({
    super.key,
    required this.loading,
    required this.balance,
    required this.moneyIn,
    required this.moneyOut,
    required this.currency,
    required this.onAddFunds,
  });

  /// The wallet has not been read yet: the figures hold their shape.
  final bool loading;
  final double balance;
  final double moneyIn;
  final double moneyOut;
  final Currency currency;
  final VoidCallback onAddFunds;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColor.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: Color(0x3D7A331F),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -60,
              child: SoftGlow(
                size: 270,
                color: AppColor.sand.withValues(alpha: 0.32),
              ),
            ),
            Positioned(
              bottom: -120,
              left: -80,
              child: SoftGlow(
                size: 280,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BrandBarRow(),
                      const SizedBox(height: 20),
                      Text(
                        text.walletTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.heading(
                          fontSize: 34,
                          height: 1.1,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (loading)
                        const _WalletHeroSkeleton()
                      else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                text.uiAvailableBalance,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.body(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                              ),
                            ),
                            Container(
                              height: 36,
                              width: 36,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColor.goldGradient,
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 18,
                                color: AppColor.primaryDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _money(balance, currency),
                            maxLines: 1,
                            style: AppFonts.heading(
                              fontSize: 50,
                              height: 1.1,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          text.uiWalletPayHint,
                          style: AppFonts.body(
                            fontSize: 12.5,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _AddFundsButton(onTap: onAddFunds),
                        const SizedBox(height: 16),
                        _MoneyStrip(
                          moneyIn: moneyIn,
                          moneyOut: moneyOut,
                          currency: currency,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The balance's loading shape on the terracotta: translucent white, since the
/// page's warm skeleton base would vanish against it.
class _WalletHeroSkeleton extends StatelessWidget {
  const _WalletHeroSkeleton();

  @override
  Widget build(BuildContext context) => Shimmer(
    baseColor: Colors.white.withValues(alpha: 0.22),
    highlightColor: Colors.white.withValues(alpha: 0.42),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        ShimmerBox(height: 12, width: 120, radius: 5),
        SizedBox(height: 14),
        ShimmerBox(height: 46, width: 230, radius: 10),
        SizedBox(height: 12),
        ShimmerBox(height: 11, width: 200, radius: 5),
        SizedBox(height: 20),
        ShimmerBox(height: 52, radius: 26),
        SizedBox(height: 16),
        ShimmerBox(height: 74, radius: 22),
      ],
    ),
  );
}

/// The panel's one action: gold on the terracotta, the full width of the card,
/// so it reads as the thing this panel is for.
class _AddFundsButton extends StatelessWidget {
  const _AddFundsButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).walletAddFunds,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 52,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: AppColor.goldGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_rounded,
              size: 22,
              color: AppColor.primaryDark,
            ),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                AppLocalizations.of(context).uiAddFunds,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Money in and money out this month, side by side on one frosted strip.
class _MoneyStrip extends StatelessWidget {
  const _MoneyStrip({
    required this.moneyIn,
    required this.moneyOut,
    required this.currency,
  });

  final double moneyIn;
  final double moneyOut;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _MoneyColumn(
                label: text.walletMoneyIn,
                amount: moneyIn,
                currency: currency,
                credit: true,
              ),
            ),
            Container(width: 1, color: Colors.white.withValues(alpha: 0.22)),
            Expanded(
              child: _MoneyColumn(
                label: text.walletMoneyOut,
                amount: moneyOut,
                currency: currency,
                credit: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoneyColumn extends StatelessWidget {
  const _MoneyColumn({
    required this.label,
    required this.amount,
    required this.currency,
    required this.credit,
  });

  final String label;
  final double amount;
  final Currency currency;

  /// Mint arrow in for credits, coral arrow out for debits — the colour
  /// language the transaction rows use, lightened to read on the terracotta.
  final bool credit;

  @override
  Widget build(BuildContext context) {
    final Color accent = credit
        ? const Color(0xFFA6F0C6)
        : const Color(0xFFFFB4A6);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                credit ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 15,
                color: accent,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _money(amount, currency),
              maxLines: 1,
              style: AppFonts.heading(
                fontSize: 22,
                height: 1.1,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppLocalizations.of(context).uiThisMonth,
            maxLines: 1,
            style: AppFonts.body(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// The full-size card artwork on the Payment Methods screen.
class CreditCardTile extends StatelessWidget {
  const CreditCardTile({
    super.key,
    required this.card,
    this.holder = '',
    this.onTap,
    this.onLongPress,
  });

  final SavedPaymentMethod card;

  /// The cardholder's name. `GET /api/payments/methods` does not carry one —
  /// Stripe does not return it — so the account holder's name is passed in
  /// from the profile, which is whose card it is.
  final String holder;
  final VoidCallback? onTap;

  /// Long-press promotes a card to primary — a destructive-adjacent action
  /// that should not sit under an easy tap.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    onLongPress: onLongPress,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: card.cardBrand.gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E1B2557),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).uiCardHolder,
                      style: AppFonts.body(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      holder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                card.brandLabel,
                style: AppFonts.body(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.3,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              card.maskedNumber,
              maxLines: 1,
              style: AppFonts.body(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'EXPIRY',
                    style: AppFonts.body(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card.expiryShort,
                    style: AppFonts.body(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              if (card.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'PRIMARY',
                    style: AppFonts.body(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// A selectable card row — the compact list on the Wallet tab, as opposed to
/// the full artwork on the Payment Methods screen.
class PaymentCardRow extends StatelessWidget {
  const PaymentCardRow({
    super.key,
    required this.card,
    required this.selected,
    required this.onTap,
    this.holder = '',
    this.enabled = true,
  });

  final SavedPaymentMethod card;

  /// Off for a card that cannot be charged — an expired one. It stays listed,
  /// dimmed and saying why, rather than vanishing and leaving the customer
  /// wondering where their card went.
  final bool enabled;

  /// The cardholder's name. `GET /api/payments/methods` does not carry one —
  /// Stripe does not return it — so the account holder's name is passed in
  /// from the profile, which is whose card it is.
  final String holder;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: enabled ? onTap : null,
    behavior: HitTestBehavior.opaque,
    child: Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColor.primary : kCardBorder,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            // A miniature of the card itself, in its brand's colours, rather
            // than the same generic icon on every row.
            Container(
              height: 40,
              width: 58,
              padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
              decoration: BoxDecoration(
                gradient: card.cardBrand.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 7,
                    width: 11,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    card.brandLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    enabled
                        ? 'Expires ${card.expiryShort}'
                        : 'Expired ${card.expiryShort}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 21,
              color: selected ? AppColor.primary : AppColor.fieldBorder,
            ),
          ],
        ),
      ),
    ),
  );
}

/// One line in "Recent Transactions". Tapping it opens the full record.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    this.onTap,
    this.flat = false,
  });

  final WalletTransaction transaction;

  /// Opens the transaction's details. Null leaves the row a plain summary.
  final VoidCallback? onTap;

  /// Drawn without a card of its own, for a list that sits inside one shared
  /// card with rules between the rows.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final bool credit = transaction.isCredit;
    final Color accent = credit ? AppColor.success : AppColor.danger;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SoftCard(
        margin: flat ? EdgeInsets.zero : const EdgeInsets.only(bottom: 10),
        padding: flat
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : const EdgeInsets.all(13),
        radius: flat ? 0 : 16,
        color: flat ? Colors.transparent : Colors.white,
        borderColor: flat ? null : kCardBorder,
        shadows: flat ? const [] : AppShadows.card,
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                credit ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 18,
                color: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title.isEmpty
                        ? localizedTransactionKind(
                            AppLocalizations.of(context),
                            transaction,
                          )
                        : transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.formattedDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  transaction.formattedAmount,
                  maxLines: 1,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.status.localizedLabel(context),
                  maxLines: 1,
                  style: AppFonts.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
            // The cue that the row opens something.
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColor.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The sheet behind Add Funds: three common amounts, or type one.
class AmountSheet extends StatefulWidget {
  const AmountSheet({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.currency,
  });

  final String title;
  final String actionLabel;

  /// What the amount is in: the wallet's own currency.
  final Currency currency;

  /// Returns the chosen amount, or null if the user backed out.
  static Future<double?> show(
    BuildContext context, {
    required String title,
    required String actionLabel,
    required Currency currency,
  }) => showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        AmountSheet(title: title, actionLabel: actionLabel, currency: currency),
  );

  @override
  State<AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<AmountSheet> {
  final TextEditingController _controller = TextEditingController();

  static const List<double> _presets = [50, 100, 200];

  double get _amount => double.tryParse(_controller.text.trim()) ?? 0;

  bool get _valid => _amount > 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _choose(double amount) {
    _controller.text = amount.toStringAsFixed(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Lifts the sheet above the keyboard so the field stays visible.
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: MaxWidthBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColor.fieldBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.title,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final double preset in _presets)
                      _PresetChip(
                        label: _money(preset, widget.currency),
                        selected: _amount == preset,
                        onTap: () => _choose(preset),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  style: AppFonts.body(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                  decoration: InputDecoration(
                    prefixText: '${widget.currency.symbol.trimRight()} ',
                    prefixStyle: AppFonts.body(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primary,
                    ),
                    hintText: '0.00',
                    hintStyle: AppFonts.body(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColor.textSecondary,
                    ),
                    filled: true,
                    fillColor: AppColor.fieldFill,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColor.fieldBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColor.fieldBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColor.primary,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _valid ? 1 : 0.6,
                  child: PrimaryButton(
                    label: widget.actionLabel,
                    height: 52,
                    onPressed: _valid
                        ? () => Navigator.of(context).pop(_amount)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        color: selected ? AppColor.primary : AppColor.fieldFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
        ),
      ),
      child: Text(
        label,
        style: AppFonts.body(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: selected ? Colors.white : AppColor.textPrimary,
        ),
      ),
    ),
  );
}

/// How the customer chose to pay for a top-up: one of their saved cards, or a
/// new one typed into Stripe's sheet.
@immutable
class TopUpPayment {
  const TopUpPayment.savedCard(String this.paymentMethodId);
  const TopUpPayment.newCard() : paymentMethodId = null;

  /// The saved card's `pm_…`, or null for a new card.
  final String? paymentMethodId;

  bool get isNewCard => paymentMethodId == null;
}

/// "Pay with" — the step between choosing an amount and paying it.
///
/// Lists the saved cards with the default already chosen, so the usual top-up
/// is the amount and then one tap, and "New card" beneath them for anything
/// else. An expired card stays listed but cannot be chosen.
class TopUpMethodSheet extends StatefulWidget {
  const TopUpMethodSheet({
    super.key,
    required this.amount,
    required this.currency,
    required this.cards,
  });

  final double amount;
  final Currency currency;
  final List<SavedPaymentMethod> cards;

  /// Resolves to the choice, or null if the customer backed out.
  static Future<TopUpPayment?> show(
    BuildContext context, {
    required double amount,
    required Currency currency,
    required List<SavedPaymentMethod> cards,
  }) => showModalBottomSheet<TopUpPayment>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        TopUpMethodSheet(amount: amount, currency: currency, cards: cards),
  );

  @override
  State<TopUpMethodSheet> createState() => _TopUpMethodSheetState();
}

class _TopUpMethodSheetState extends State<TopUpMethodSheet> {
  /// Stands for "New card" in [_selected], next to the saved cards' ids.
  static const String _newCard = '';

  late String _selected = _initialChoice();

  /// The default card if it can be charged, then any card that can, and a new
  /// card only when none can.
  String _initialChoice() {
    final List<SavedPaymentMethod> usable = [
      for (final SavedPaymentMethod card in widget.cards)
        if (!card.isExpired) card,
    ];
    if (usable.isEmpty) return _newCard;
    return usable
        .firstWhere((card) => card.isDefault, orElse: () => usable.first)
        .id;
  }

  void _pay() => Navigator.of(context).pop(
    _selected == _newCard
        ? const TopUpPayment.newCard()
        : TopUpPayment.savedCard(_selected),
  );

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    return Container(
      // Tall enough for a handful of cards; a longer list scrolls inside it.
      constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: MaxWidthBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColor.fieldBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  AppLocalizations.of(context).uiPayWith,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Adding ${_money(widget.amount, widget.currency)} to your wallet',
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      _SheetLabel(AppLocalizations.of(context).uiSavedCards),
                      const SizedBox(height: 10),
                      for (final SavedPaymentMethod card in widget.cards)
                        PaymentCardRow(
                          card: card,
                          enabled: !card.isExpired,
                          selected: _selected == card.id,
                          onTap: () => setState(() => _selected = card.id),
                        ),
                      const SizedBox(height: 4),
                      _NewCardRow(
                        selected: _selected == _newCard,
                        onTap: () => setState(() => _selected = _newCard),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 14,
                      color: AppColor.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _selected == _newCard
                            ? AppLocalizations.of(context).uiStripeFormNote
                            : AppLocalizations.of(context).uiChargedViaStripe,
                        style: AppFonts.body(
                          fontSize: 11.5,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: _selected == _newCard
                      ? AppLocalizations.of(context).uiContinueToCardDetails
                      : AppLocalizations.of(
                          context,
                        ).uiPayAmount(_money(widget.amount, widget.currency)),
                  icon: _selected == _newCard
                      ? Icons.arrow_forward_rounded
                      : Icons.lock_rounded,
                  height: 52,
                  onPressed: _pay,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppFonts.body(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.0,
      color: AppColor.textSecondary,
    ),
  );
}

/// "New card", drawn in the same shape as a [PaymentCardRow] so the two read
/// as one list of choices.
class _NewCardRow extends StatelessWidget {
  const _NewCardRow({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? Colors.white : AppColor.fieldFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected ? AppShadows.card : null,
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: softTint(
              selected ? AppColor.primary : AppColor.textSecondary,
              radius: 11,
            ),
            child: Icon(
              Icons.add_card_rounded,
              size: 19,
              color: selected ? AppColor.primary : AppColor.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).uiNewCard,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).uiPayUnsavedCard,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 21,
            color: selected ? AppColor.primary : AppColor.fieldBorder,
          ),
        ],
      ),
    ),
  );
}

/// Over the wallet while a top-up is in flight: a dimmed, untouchable page and
/// a card saying what is being added and which step it is on.
///
/// Untouchable on purpose — a second Add Funds, or a card removed mid-charge,
/// would start something the first one has not finished. For a new card,
/// Stripe's own sheet opens over this during the paying step.
class TopUpProgress extends StatelessWidget {
  const TopUpProgress({super.key, required this.amount, required this.status});

  /// "$100.00".
  final String amount;

  /// What is happening right now — "Charging Visa •••• 4242…".
  final String status;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const ModalBarrier(dismissible: false, color: Color(0x73000000)),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Semantics(
            liveRegion: true,
            label: AppLocalizations.of(context)
                .uiAddingToWallet(amount, status),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 38,
                    width: 38,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Adding $amount',
                    textAlign: TextAlign.center,
                    style: AppFonts.body(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      status,
                      key: ValueKey(status),
                      textAlign: TextAlign.center,
                      style: AppFonts.body(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppLocalizations.of(context).uiKeepAppOpen,
                    textAlign: TextAlign.center,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
