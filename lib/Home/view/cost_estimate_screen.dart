import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/model/payment_method.dart';
import 'package:latache/Home/view/booking_confirmed_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

/// Step two of booking: what was picked, what it costs, and how it is paid.
///
/// Runs over the [BookingViewModel] the schedule screen created — the model is
/// handed in rather than rebuilt, so both steps read the same booking. The
/// schedule screen's provider still owns and disposes it.
class CostEstimateScreen extends StatelessWidget {
  const CostEstimateScreen({super.key, required this.model});

  final BookingViewModel model;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: model,
    child: const _CostEstimateView(),
  );
}

class _CostEstimateView extends StatefulWidget {
  const _CostEstimateView();

  @override
  State<_CostEstimateView> createState() => _CostEstimateViewState();
}

class _CostEstimateViewState extends State<_CostEstimateView>
    implements BookingView {
  late BookingViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.initPayment(view: this);
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  Future<void> _confirmAndPay() async {
    // The tab's own navigator, so the confirmation lands inside this tab and
    // the bottom bar stays on screen.
    final NavigatorState navigator = Navigator.of(context);
    final BookingConfirmation? confirmation = await _provider.confirmAndPay();
    if (confirmation == null || !mounted) return;
    // Once the money is held there is nothing left to edit, so the whole
    // booking stack is cleared: back from the confirmation returns to the tab
    // root rather than into a paid-for payment form.
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      PageTransition(
        duration: const Duration(milliseconds: 350),
        type: PageTransitionType.fade,
        child: BookingConfirmedScreen(confirmation: confirmation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingViewModel model = context.watch<BookingViewModel>();
    final BookingDraft draft = model.draft;
    final CostEstimate estimate = model.estimate;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          const BrandTopBar(title: 'Cost Estimate'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryCard(draft: draft),
                      const SizedBox(height: 16),
                      _BreakdownCard(estimate: estimate, draft: draft),
                      const SizedBox(height: 22),
                      Text(
                        'Payment Method',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final method in model.methods)
                        _PaymentOption(
                          method: method,
                          selected: method.id == model.selectedMethodId,
                          onTap: () => model.selectMethod(method),
                        ),
                      const SizedBox(height: 6),
                      const _EscrowNote(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _PayBar(
            total: estimate.total,
            loading: model.paying,
            onPay: _confirmAndPay,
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
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// What the user picked on the previous screen, echoed back so a wrong date or
/// address can be caught before any money moves.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking Summary',
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        _SummaryRow(label: 'Service', value: draft.serviceName),
        _SummaryRow(label: 'Tasker', value: draft.tasker.name),
        _SummaryRow(label: 'Date', value: draft.formattedDate),
        _SummaryRow(label: 'Time', value: draft.timeSlot),
        _SummaryRow(label: 'Location', value: draft.address),
        if (draft.urgency != ServiceUrgency.normal)
          _SummaryRow(label: 'Urgency', value: draft.urgency.label),
        if (draft.notes.isNotEmpty)
          _SummaryRow(label: 'Notes', value: draft.notes),
      ],
    ),
  );
}

/// Label left, value right. Both halves are flexible — a long label ("Estimated
/// Time" at a large text scale) wraps within its share instead of pushing the
/// value off the card, and a long address does the same on the other side.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13.5,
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
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w800,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.estimate, required this.draft});

  final CostEstimate estimate;
  final BookingDraft draft;

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cost Breakdown',
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        _SummaryRow(label: 'Hourly Rate', value: _money(estimate.hourlyRate)),
        _SummaryRow(
          label: 'Estimated Time',
          value: '${estimate.hours} hour${estimate.hours == 1 ? '' : 's'}',
        ),
        _SummaryRow(label: 'Service Total', value: _money(estimate.serviceTotal)),
        _SummaryRow(label: 'Platform Fee', value: _money(estimate.platformFee)),
        _SummaryRow(
          label: 'Tax (${estimate.taxPercent}%)',
          value: _money(estimate.tax),
        ),
        const Divider(height: 22, color: kCardBorder),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Total Amount',
                style: GoogleFonts.manrope(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  _money(estimate.total),
                  maxLines: 1,
                  style: GoogleFonts.manrope(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColor.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = method.enabled
        ? AppColor.textPrimary
        : AppColor.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          // A method the user has not set up yet stays on the cream ground so
          // it reads as unavailable without being hidden.
          color: method.enabled ? Colors.white : AppColor.fieldFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColor.primary : AppColor.fieldBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: method.enabled
                    ? AppColor.primary.withValues(alpha: 0.10)
                    : Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                method.icon,
                size: 20,
                color: method.enabled ? AppColor.primary : AppColor.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    method.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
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
}

/// The escrow promise. Amber rather than terracotta so it reads as a notice
/// and not as another card in the flow.
class _EscrowNote extends StatelessWidget {
  const _EscrowNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFBEB),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFF3E2B3)),
    ),
    child: RichText(
      text: TextSpan(
        style: GoogleFonts.manrope(
          fontSize: 12.5,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: AppColor.textPrimary,
        ),
        children: const [
          TextSpan(
            text: 'Note: ',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text:
                'The amount will be held in escrow and released to the tasker '
                'only after you confirm job completion.',
          ),
        ],
      ),
    ),
  );
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.total,
    required this.loading,
    required this.onPay,
  });

  final double total;
  final bool loading;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: kCardBorder)),
      boxShadow: [
        BoxShadow(
          color: Color(0x0F7A331F),
          blurRadius: 18,
          offset: Offset(0, -6),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: MaxWidthBox(
          child: PrimaryButton(
            label: 'Confirm & Pay \$${total.toStringAsFixed(2)}',
            height: 52,
            color: AppColor.primary,
            loading: loading,
            onPressed: onPay,
          ),
        ),
      ),
    ),
  );
}
