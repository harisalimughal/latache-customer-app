import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Messages/view/invoice_pdf_screen.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Wallet/model/invoice.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/invoice_service.dart';

/// Every invoice, payment receipt and credit note the customer has had, newest
/// first. A row opens the PDF.
class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key, this.service = const InvoiceService()});

  final InvoiceService service;

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final List<Invoice> _items = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final PagedResponse<Invoice> page = await widget.service.list(
        page: _page + 1,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _page = page.page;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final Widget body;
    if (_items.isEmpty && _loading) {
      body = const Center(
        child: SizedBox(width: 44, height: 44, child: AppSpinner()),
      );
    } else if (_items.isEmpty) {
      body = _Empty(
        icon: _failed ? Icons.cloud_off_rounded : Icons.receipt_long_outlined,
        message: _failed ? text.invoicesLoadFailed : text.invoicesEmpty,
        onRetry: _failed ? _refresh : null,
      );
    } else {
      body = RefreshIndicator(
        color: AppColor.primary,
        onRefresh: _refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 300) _loadMore();
            return false;
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            itemCount: _items.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) => index == _items.length
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: AppSpinner(),
                      ),
                    ),
                  )
                : InvoiceRow(invoice: _items[index]),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.invoicesTitle),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// One document: what it is, its number and booking, the date and the total.
class InvoiceRow extends StatelessWidget {
  const InvoiceRow({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String kind, IconData icon, Color color) = switch (invoice.kind) {
      InvoiceKind.receipt => (
        text.invoiceKindReceipt,
        Icons.receipt_long_outlined,
        AppColor.primary,
      ),
      InvoiceKind.creditNote => (
        text.invoiceKindCreditNote,
        Icons.replay_rounded,
        AppColor.success,
      ),
      InvoiceKind.lateCancellation => (
        text.invoiceKindLateCancellation,
        Icons.event_busy_outlined,
        AppColor.warning,
      ),
      InvoiceKind.deposit => (
        text.invoiceKindDeposit,
        Icons.shield_outlined,
        AppColor.primary,
      ),
      InvoiceKind.invoice => (
        text.invoiceKindInvoice,
        Icons.description_outlined,
        AppColor.primary,
      ),
    };
    final DateTime? at = invoice.issuedAt;
    final bool credit = invoice.kind == InvoiceKind.creditNote;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.cardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => InvoicePdfScreen.open(
            context,
            invoiceId: invoice.id,
            title: kind,
            number: invoice.number,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 21, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kind,
                        style: AppFonts.body(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          invoice.number,
                          if (invoice.bookingRef.isNotEmpty) invoice.bookingRef,
                          if (at != null) DateFormat('d MMM y').format(at),
                        ].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.body(
                          fontSize: 12,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      credit
                          ? '- ${invoice.total.label}'
                          : invoice.total.label,
                      style: AppFonts.body(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: credit ? AppColor.success : AppColor.textPrimary,
                      ),
                    ),
                    if (invoice.voided)
                      Text(
                        text.invoiceVoided,
                        style: AppFonts.body(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColor.danger,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColor.tanBorder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.message, this.onRetry});

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppColor.primary),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 14,
              height: 1.4,
              color: AppColor.textSecondary,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: onRetry,
              child: Text(
                AppLocalizations.of(context).actionRetry,
                style: AppFonts.body(
                  fontWeight: FontWeight.w700,
                  color: AppColor.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
