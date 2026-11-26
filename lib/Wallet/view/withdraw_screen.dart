import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/labeled_field.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/Wallet/model/wallet_withdrawal.dart';
import 'package:latache/Wallet/view_model/withdraw_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Sending wallet money to the customer's bank: the balance, a short form
/// (amount, account holder, IBAN or RIB) and the requests made so far.
/// Latache reviews each request before the transfer.
class WithdrawScreen extends StatelessWidget {
  const WithdrawScreen({super.key, required this.available, this.viewModel});

  /// What can be withdrawn now.
  final Money available;

  /// Injected by tests.
  final WithdrawViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final WithdrawViewModel? given = viewModel;
    return given != null
        ? ChangeNotifierProvider<WithdrawViewModel>.value(
            value: given,
            child: _WithdrawBody(available: available),
          )
        : ChangeNotifierProvider<WithdrawViewModel>(
            create: (_) => WithdrawViewModel()..load(),
            child: _WithdrawBody(available: available),
          );
  }
}

class _WithdrawBody extends StatefulWidget {
  const _WithdrawBody({required this.available});

  final Money available;

  @override
  State<_WithdrawBody> createState() => _WithdrawBodyState();
}

class _WithdrawBodyState extends State<_WithdrawBody> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _holder = TextEditingController();
  final TextEditingController _iban = TextEditingController();
  final TextEditingController _bank = TextEditingController();

  @override
  void dispose() {
    for (final TextEditingController c in [_amount, _holder, _iban, _bank]) {
      c.dispose();
    }
    super.dispose();
  }

  double? get _typedAmount =>
      double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  Future<void> _submit(WithdrawViewModel model) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final String? problem = await model.submit(
      WithdrawalRequest(
        amount: _typedAmount!,
        accountHolderName: _holder.text,
        iban: WithdrawalRequest.clean(_iban.text),
        bankName: _bank.text,
      ),
    );
    if (!mounted) return;
    final AppLocalizations text = AppLocalizations.of(context);
    if (problem == null) {
      _amount.clear();
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.success,
        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
        text: text.withdrawSent,
      );
    } else if (!model.unavailable) {
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.danger,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        text: problem,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final WithdrawViewModel model = context.watch<WithdrawViewModel>();
    final Money available = widget.available;

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.withdrawTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                _AvailableCard(available: available),
                const SizedBox(height: 18),
                if (model.unavailable)
                  _Notice(
                    icon: Icons.info_outline_rounded,
                    color: AppColor.primary,
                    message: text.withdrawUnavailable,
                  )
                else
                  Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LabeledField(
                          label: text.withdrawAmount,
                          child: AppTextField(
                            controller: _amount,
                            hintText: '0.00',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            suffix: available.amount > 0
                                ? TextButton(
                                    onPressed: () => setState(
                                      () => _amount.text = available.amount
                                          .toStringAsFixed(2),
                                    ),
                                    child: Text(
                                      text.withdrawMax,
                                      style: AppFonts.body(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  )
                                : null,
                            validator: (_) {
                              final double? amount = _typedAmount;
                              if (amount == null || amount < 1) {
                                return text.withdrawAmountMin;
                              }
                              if (amount > available.amount) {
                                return text.withdrawAmountTooHigh(
                                  available.label,
                                );
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        LabeledField(
                          label: text.withdrawHolder,
                          child: AppTextField(
                            controller: _holder,
                            hintText: text.withdrawHolderHint,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            validator: (value) =>
                                (value ?? '').trim().length < 2
                                ? text.withdrawHolderMissing
                                : null,
                          ),
                        ),
                        const SizedBox(height: 14),
                        LabeledField(
                          label: text.withdrawIban,
                          helper: text.withdrawIbanHelp,
                          child: AppTextField(
                            controller: _iban,
                            hintText: 'MA64 0000 0000 0000 0000 0000 0000',
                            textCapitalization: TextCapitalization.characters,
                            validator: (value) =>
                                WithdrawalRequest.looksValid(value ?? '')
                                ? null
                                : text.withdrawIbanInvalid,
                          ),
                        ),
                        const SizedBox(height: 14),
                        LabeledField(
                          label: text.withdrawBank,
                          child: AppTextField(
                            controller: _bank,
                            hintText: text.withdrawBankHint,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _Notice(
                          icon: Icons.schedule_rounded,
                          color: AppColor.primary,
                          message: text.withdrawReviewNote,
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: text.withdrawSubmit,
                          icon: Icons.account_balance_outlined,
                          height: 52,
                          loading: model.sending,
                          onPressed: available.amount >= 1
                              ? () => _submit(model)
                              : null,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 28),
                Text(
                  text.withdrawHistory,
                  style: AppFonts.heading(
                    fontSize: 20,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                if (model.loading && model.history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: SizedBox(width: 36, height: 36, child: AppSpinner()),
                    ),
                  )
                else if (model.history.isEmpty)
                  Text(
                    text.withdrawNone,
                    style: AppFonts.body(
                      fontSize: 13.5,
                      color: AppColor.textSecondary,
                    ),
                  )
                else
                  for (final WalletWithdrawal w in model.history)
                    _WithdrawalRow(withdrawal: w),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailableCard extends StatelessWidget {
  const _AvailableCard({required this.available});

  final Money available;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: AppColor.bandGradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.withdrawAvailable,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  available.label,
                  style: AppFonts.heading(fontSize: 26, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: AppFonts.body(fontSize: 13, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _WithdrawalRow extends StatelessWidget {
  const _WithdrawalRow({required this.withdrawal});

  final WalletWithdrawal withdrawal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, Color color) = switch (withdrawal.status) {
      'paid' => (text.withdrawStatusPaid, AppColor.success),
      'processing' => (text.withdrawStatusProcessing, AppColor.warning),
      'pending_review' => (text.withdrawStatusReview, AppColor.warning),
      'rejected' => (text.withdrawStatusRejected, AppColor.danger),
      'failed' => (text.withdrawStatusFailed, AppColor.danger),
      'cancelled' => (text.withdrawStatusCancelled, AppColor.textSecondary),
      _ => (withdrawal.status, AppColor.textSecondary),
    };
    final DateTime? at = withdrawal.requestedAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  withdrawal.amount.label,
                  style: AppFonts.body(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: AppFonts.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (withdrawal.destination.isNotEmpty) withdrawal.destination,
              if (at != null) DateFormat('d MMM y').format(at),
            ].join('  ·  '),
            style: AppFonts.body(fontSize: 12.5, color: AppColor.textSecondary),
          ),
          if (withdrawal.isUnsuccessful &&
              withdrawal.failureReason.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              withdrawal.failureReason,
              style: AppFonts.body(fontSize: 12.5, color: AppColor.danger),
            ),
          ],
        ],
      ),
    );
  }
}
