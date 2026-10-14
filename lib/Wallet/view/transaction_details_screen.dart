import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/model/wallet_transaction.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/booking_api_service.dart';

/// Everything about one wallet transaction, opened from a row in Recent
/// Transactions or the full list.
///
/// There is no endpoint for a single transaction, so the record is the ledger
/// entry the row already holds. What it paid for is not: a booking payment
/// carries only the booking's id, and `GET /api/bookings/:id` fills in who,
/// what and when.
class TransactionDetailsScreen extends StatefulWidget {
  const TransactionDetailsScreen({
    super.key,
    required this.transaction,
    this.bookingApi,
  });

  final WalletTransaction transaction;

  /// Injected by tests. Null in the app, where it is built on [FlutterDio].
  final BookingApiService? bookingApi;

  @override
  State<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  late final BookingApiService _api =
      widget.bookingApi ?? BookingApiService(FlutterDio());

  Booking? _booking;
  bool _loadingBooking = false;
  bool _bookingFailed = false;

  WalletTransaction get _t => widget.transaction;

  @override
  void initState() {
    super.initState();
    if (_t.isForBooking) _loadBooking();
  }

  Future<void> _loadBooking() async {
    setState(() {
      _loadingBooking = true;
      _bookingFailed = false;
    });
    try {
      final Booking booking = await _api.booking(_t.bookingId);
      if (mounted) setState(() => _booking = booking);
    } catch (_) {
      // The record above still stands on its own; this block says it could
      // not add to it and offers a retry.
      if (mounted) setState(() => _bookingFailed = true);
    } finally {
      if (mounted) setState(() => _loadingBooking = false);
    }
  }

  /// For support: the ids are what a payment is traced by, and nobody should
  /// have to type one out.
  void _copy(String what, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: AppLocalizations.of(context).uiWhatCopied(what),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColor.cream,
    body: Column(
      children: [
        BrandTopBar(title: AppLocalizations.of(context).uiTransactionDetails),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AmountCard(transaction: _t),
                    const SizedBox(height: 16),
                    SoftCard(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      radius: 18,
                      child: Column(
                        children: [
                          _DetailRow(
                            label: AppLocalizations.of(context).uiType,
                            value: localizedTransactionKind(
                              AppLocalizations.of(context),
                              _t,
                            ),
                          ),
                          _DetailRow(
                            label: AppLocalizations.of(context).homeDate,
                            value: _t.formattedDateTime,
                          ),
                          _DetailRow(
                            label: AppLocalizations.of(context).uiStatus,
                            value: _t.status.localizedLabel(context),
                          ),
                          _DetailRow(
                            label: AppLocalizations.of(context).walletAmount,
                            value:
                                '${_t.formattedMagnitude} ${_t.currency.code}'
                                    .trim(),
                          ),
                          _DetailRow(
                            label: AppLocalizations.of(context).walletDirection,
                            value: _t.isCredit
                                ? AppLocalizations.of(context).uiIntoYourWallet
                                : AppLocalizations.of(context)
                                      .uiOutOfYourWallet,
                          ),
                          if (_t.id.isNotEmpty)
                            _DetailRow(
                              label: AppLocalizations.of(context)
                                  .uiTransactionId,
                              value: _t.id,
                              onCopy: () => _copy(
                                AppLocalizations.of(context).uiTransactionId,
                                _t.id,
                              ),
                            ),
                          if (_t.providerReference.isNotEmpty)
                            _DetailRow(
                              label: AppLocalizations.of(context)
                                  .walletPaymentReference,
                              value: _t.providerReference,
                              onCopy: () => _copy(
                                AppLocalizations.of(context)
                                    .walletPaymentReference,
                                _t.providerReference,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_t.isForBooking) ...[
                      const SizedBox(height: 16),
                      _LinkedBooking(
                        booking: _booking,
                        loading: _loadingBooking,
                        failed: _bookingFailed,
                        onRetry: _loadBooking,
                      ),
                    ],
                    if (_t.status == TransactionStatus.pending) ...[
                      const SizedBox(height: 16),
                      _Note(AppLocalizations.of(context).uiPendingNote),
                    ],
                    if (_t.status == TransactionStatus.failed) ...[
                      const SizedBox(height: 16),
                      _Note(AppLocalizations.of(context).uiFailedPaymentNote),
                    ],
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

/// The headline: which way the money went, how much, and whether it landed.
class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final bool credit = transaction.isCredit;
    final Color accent = credit ? AppColor.success : AppColor.danger;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      radius: 20,
      child: Column(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              credit ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 24,
              color: accent,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            transaction.formattedAmount,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            transaction.title.isEmpty
                ? localizedTransactionKind(
                    AppLocalizations.of(context),
                    transaction,
                  )
                : transaction.title,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _StatusPill(status: transaction.status),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      TransactionStatus.completed => AppColor.success,
      TransactionStatus.pending => const Color(0xFF9A6B21),
      TransactionStatus.failed => AppColor.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: softTint(color, radius: 20, alpha: 0.12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            switch (status) {
              TransactionStatus.completed => Icons.check_circle_rounded,
              TransactionStatus.pending => Icons.schedule_rounded,
              TransactionStatus.failed => Icons.cancel_rounded,
            },
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            status.localizedLabel(context),
            style: AppFonts.body(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Label left, value right; the long ids wrap rather than truncate, since a
/// truncated reference is useless to support. [onCopy] adds a copy button.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.onCopy});

  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: AppFonts.body(
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppFonts.body(
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w800,
              color: AppColor.textPrimary,
            ),
          ),
        ),
        if (onCopy != null)
          Semantics(
            button: true,
            label: AppLocalizations.of(context).uiCopyWhat(label),
            child: GestureDetector(
              onTap: onCopy,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsetsDirectional.only(start: 8, top: 1),
                child: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: AppColor.primary,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// What a booking payment paid for: the tasker, the job and the booking's own
/// total, fetched by the booking id the ledger entry carries.
class _LinkedBooking extends StatelessWidget {
  const _LinkedBooking({
    required this.booking,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final Booking? booking;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Booking? b = booking;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).uiPaidFor,
            style: AppFonts.body(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (loading && b == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColor.primary,
                  ),
                ),
              ),
            )
          else if (failed && b == null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).uiCouldNotLoadBooking,
                    style: AppFonts.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    AppLocalizations.of(context).uiRetry,
                    style: AppFonts.body(
                      fontWeight: FontWeight.w800,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ],
            )
          else if (b != null) ...[
            Row(
              children: [
                TaskerAvatar(
                  photoUrl: b.counterparty.photoUrl,
                  initials: _initials(b.counterparty.name),
                  size: 44,
                  circle: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.serviceName,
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
                        b.counterparty.name.isEmpty
                            ? b.formattedDate
                            : 'With ${b.counterparty.name}',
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
              ],
            ),
            const SizedBox(height: 14),
            _DetailRow(
              label: AppLocalizations.of(context).homeDate,
              value: b.formattedDate,
            ),
            _DetailRow(
              label: AppLocalizations.of(context).homeTime,
              value: b.timeRangeLabel,
            ),
            _DetailRow(
              label: AppLocalizations.of(context).walletBookingStatus,
              value: b.status.localizedLabel(context),
            ),
            if (b.payment.hasTotal)
              _DetailRow(
                label: AppLocalizations.of(context).walletBookingTotal,
                value: b.payment.totalLabel,
              ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => pushScreen(
                  context,
                  withNavBar: true,
                  screen: TaskDetailsScreen(bookingId: b.id, seed: b),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(
                  AppLocalizations.of(context).uiViewTask,
                  style: AppFonts.body(fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(foregroundColor: AppColor.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _Note extends StatelessWidget {
  const _Note(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColor.fieldFill,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColor.fieldBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 17,
          color: AppColor.textSecondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: AppFonts.body(
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
