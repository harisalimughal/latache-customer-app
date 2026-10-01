import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// How an accepted booking is paid, chosen once the tasker has said yes: the
/// wallet, a saved card, or cash to the tasker in person.
///
/// The options come from the app-wide [WalletViewModel], so the balance is the
/// one on the Wallet tab and a card added a moment ago is already listed.
class PayStep extends StatefulWidget {
  const PayStep({
    super.key,
    required this.onPay,
    required this.paying,
    this.amountDueLabel = '',
    this.initialMethodId = '',
    this.onTopUp,
    this.onAddCard,
  });

  /// Called with `wallet`, `cash`, or a saved card's `pm_…` id.
  final void Function(String methodId) onPay;
  final bool paying;

  /// "$90.00" once the backend states what is due; empty until then.
  final String amountDueLabel;

  /// A method chosen before (`wallet` / `cash`), to open on.
  final String initialMethodId;
  final VoidCallback? onTopUp;
  final VoidCallback? onAddCard;

  @override
  State<PayStep> createState() => _PayStepState();
}

class _PayStepState extends State<PayStep> {
  String _selected = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initialMethodId;
    // A fresh balance and card list: this is the moment money moves.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WalletViewModel?>()?.load();
    });
  }

  /// The customer's own default card first, then the wallet.
  String _fallback(WalletViewModel? wallet) {
    for (final SavedPaymentMethod card in wallet?.cards ?? const []) {
      if (card.isDefault && !card.isExpired) return card.id;
    }
    return 'wallet';
  }

  @override
  Widget build(BuildContext context) {
    final WalletViewModel? wallet = context.watch<WalletViewModel?>();
    final List<PaymentMethod> options =
        wallet?.paymentOptions ?? const [cashPaymentMethod];
    final String selected = options.any((o) => o.id == _selected && o.enabled)
        ? _selected
        : _fallback(wallet);
    final bool cash = selected == 'cash';
    final String amount = widget.amountDueLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final PaymentMethod option in options)
          _Option(
            method: option,
            selected: option.id == selected,
            onTap: option.enabled && !widget.paying
                ? () => setState(() => _selected = option.id)
                : null,
          ),
        if (widget.onAddCard != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.paying ? null : widget.onAddCard,
              icon: const Icon(Icons.add_card_outlined, size: 18),
              label: Text(
                AppLocalizations.of(context).uiAddACard,
                style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColor.primary),
            ),
          ),
        const SizedBox(height: 4),
        PrimaryButton(
          label: cash
              ? AppLocalizations.of(context).uiConfirmPayInCash
              : amount.isEmpty
              ? AppLocalizations.of(context).uiPayNow
              : AppLocalizations.of(context).uiPayAmount(amount),
          icon: switch (selected) {
            'cash' => Icons.payments_rounded,
            'wallet' => Icons.account_balance_wallet_rounded,
            _ => Icons.credit_card_rounded,
          },
          height: 50,
          loading: widget.paying,
          onPressed: () => widget.onPay(selected),
        ),
        if (selected == 'wallet' && widget.onTopUp != null) ...[
          const SizedBox(height: 10),
          OutlineAction(
            label: AppLocalizations.of(context).uiTopUpWallet,
            icon: Icons.add_rounded,
            onTap: widget.onTopUp,
          ),
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.method, required this.selected, this.onTap});

  final PaymentMethod method;
  final bool selected;
  final VoidCallback? onTap;

  /// The wallet and cash are Latache's own rows and are translated here: both
  /// are built by view models with no `BuildContext`, so the words cannot be
  /// chosen where the row is made. A saved card's label is its brand and last
  /// four digits, which is not language at all.
  String _label(BuildContext context) => switch (method.id) {
    'wallet' => AppLocalizations.of(context).uiLatacheWallet,
    'cash' => AppLocalizations.of(context).uiCashWord,
    _ => method.label,
  };

  String _subtitle(BuildContext context) => method.id == 'cash'
      ? AppLocalizations.of(context).uiPayTaskerInPerson
      : method.subtitle;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: method.enabled ? Colors.white : AppColor.fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            method.icon,
            size: 20,
            color: method.enabled ? AppColor.primary : AppColor.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: method.enabled
                        ? AppColor.textPrimary
                        : AppColor.textSecondary,
                  ),
                ),
                Text(
                  _subtitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 20,
            color: selected ? AppColor.primary : AppColor.fieldBorder,
          ),
        ],
      ),
    ),
  );
}
