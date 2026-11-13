import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/app_fonts.dart';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/model/payment_record.dart';
import 'package:latache/Wallet/view_model/payment_history_view_model.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Every card and wallet payment on the account, a kind at a time.
///
/// The wallet's own list shows only wallet movements; this is the one place a
/// card payment for a booking, or a payment that failed, can be found.
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key, this.viewModel});

  /// For tests; the app builds its own on the shared network layer.
  final PaymentHistoryViewModel? viewModel;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<PaymentHistoryViewModel>(
        create: (_) => (viewModel ?? PaymentHistoryViewModel())..load(),
        child: const _HistoryBody(),
      );
}

String _kindLabel(AppLocalizations text, PaymentKind kind) => switch (kind) {
  PaymentKind.all => text.notifCategoryAll,
  PaymentKind.bookingCharge => text.txKindBookingPayment,
  PaymentKind.walletTopUp => text.txKindTopUp,
  PaymentKind.refund => text.txKindRefund,
};

class _HistoryBody extends StatelessWidget {
  const _HistoryBody();

  @override
  Widget build(BuildContext context) {
    final PaymentHistoryViewModel model = context
        .watch<PaymentHistoryViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.paymentHistoryTitle),
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              children: [
                for (final PaymentKind kind in PaymentKind.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _KindChip(
                      label: _kindLabel(text, kind),
                      selected: kind == model.kind,
                      onTap: () => model.setKind(kind),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [MaxWidthBox(child: _content(context, model, text))],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    PaymentHistoryViewModel model,
    AppLocalizations text,
  ) {
    if (model.loading && model.records.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: AppSpinner(color: AppColor.primary),
        ),
      );
    }
    if (model.failed) {
      return Column(
        children: [
          EmptyStateBox(
            icon: Icons.cloud_off_rounded,
            message: text.errCouldNotLoadPaymentHistory,
          ),
          OutlineAction(
            label: text.actionRetry,
            icon: Icons.refresh_rounded,
            onTap: model.load,
          ),
        ],
      );
    }
    if (model.records.isEmpty) {
      return EmptyStateBox(
        icon: Icons.receipt_long_outlined,
        message: text.paymentHistoryEmpty,
      );
    }
    return Column(
      children: [
        for (final PaymentRecord record in model.records)
          _RecordRow(record: record),
        if (model.hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlineAction(
              label: model.moreFailed
                  ? text.actionRetry
                  : text.paymentHistoryLoadMore,
              icon: model.moreFailed
                  ? Icons.refresh_rounded
                  : Icons.expand_more_rounded,
              loading: model.loadingMore,
              onTap: model.loadMore,
            ),
          ),
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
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
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColor.brand : AppColor.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
        ),
      ),
      child: Text(
        label,
        style: AppFonts.body(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColor.textPrimary,
        ),
      ),
    ),
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final PaymentRecord record;

  String _title(AppLocalizations text) => switch (record.knownKind) {
    PaymentKind.bookingCharge => text.txKindBookingPayment,
    PaymentKind.walletTopUp => text.txKindTopUp,
    PaymentKind.refund => text.txKindRefund,
    _ => text.txKindOther,
  };

  ({String label, Color color}) _state(AppLocalizations text) =>
      switch (record.outcome) {
        PaymentOutcome.succeeded => (
          label: text.txStatusCompleted,
          color: AppColor.success,
        ),
        PaymentOutcome.processing => (
          label: text.paymentStatusProcessing,
          color: AppColor.pending,
        ),
        PaymentOutcome.needsAction => (
          label: text.uiActionNeeded,
          color: AppColor.pending,
        ),
        PaymentOutcome.failed => (
          label: text.txStatusFailed,
          color: AppColor.danger,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final ({String label, Color color}) state = _state(text);
    final bool failed = record.outcome == PaymentOutcome.failed;
    final Color accent = record.isCredit
        ? AppColor.success
        : AppColor.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        radius: 16,
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppColor.fieldFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                record.isRefund
                    ? Icons.undo_rounded
                    : record.isCredit
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                size: 19,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat.yMMMd(locale).add_jm().format(record.createdAt),
                    style: AppFonts.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  if (failed && record.failureReason.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      record.failureReason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColor.danger,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${record.isCredit ? '+' : '-'}${record.amount.label}',
                  textDirection: ui.TextDirection.ltr,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: failed ? AppColor.textSecondary : accent,
                    decoration: failed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  state.label,
                  style: AppFonts.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: state.color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
