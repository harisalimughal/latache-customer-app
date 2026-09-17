import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/services/uploads_service.dart';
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

  Future<void> _sendRequest() async {
    // The tab's own navigator, so the confirmation lands inside this tab and
    // the bottom bar stays on screen.
    final NavigatorState navigator = Navigator.of(context);
    final BookingConfirmation? confirmation = await _provider.sendRequest();
    if (confirmation == null || !mounted) return;
    // The slot is reserved and the tasker has been asked, so there is nothing
    // left to edit here: the whole booking stack is cleared, and back from the
    // next screen returns to the tab root rather than into the form that sent
    // the request.
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      PageTransition(
        duration: const Duration(milliseconds: 350),
        type: PageTransitionType.fade,
        child: BookingConfirmedScreen(
          confirmation: confirmation,
          bookingApi: _provider.bookingApi,
        ),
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
                      // Re-pricing (a retry, or a tip added) swaps the card for
                      // its skeleton rather than leaving a stale total under a
                      // spinner the user might read as current.
                      if (model.quoting)
                        const CostBreakdownSkeleton()
                      else
                        _BreakdownCard(estimate: estimate),
                      if (!model.quoting && !estimate.fromQuote) ...[
                        const SizedBox(height: 12),
                        _NoticeBox(
                          icon: Icons.info_outline_rounded,
                          message:
                              'This is an estimate — we could not reach our '
                              'pricing service. Tap to try again.',
                          onTap: model.refreshQuote,
                        ),
                      ],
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
                      // The saved cards are a round trip, so the picker holds
                      // its shape while they land.
                      if (model.paymentLoading)
                        const PaymentMethodSkeleton()
                      else
                        for (final method in model.methods)
                          _PaymentOption(
                            method: method,
                            selected: method.id == model.selectedMethodId,
                            onTap: () => model.selectMethod(method),
                          ),
                      const SizedBox(height: 6),
                      _EscrowNote(chargeTiming: model.quote?.chargeTiming ?? ''),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _PayBar(
            label: estimate.money(estimate.total),
            loading: model.sending || model.quoting,
            onPay: _sendRequest,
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
          _SummaryRow(label: 'Task details', value: draft.notes),
        if (draft.photos.isNotEmpty) _SummaryPhotos(photos: draft.photos),
      ],
    ),
  );
}

/// The photos going with the request, as small thumbnails in the summary —
/// so the last look before sending shows everything the tasker will get.
class _SummaryPhotos extends StatelessWidget {
  const _SummaryPhotos({required this.photos});

  final List<UploadedFile> photos;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            'Photos',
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
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final UploadedFile photo in photos)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: CachedNetworkImage(
                      imageUrl: photo.secureUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: AppColor.fieldFill),
                      errorWidget: (context, url, error) => Container(
                        color: AppColor.fieldFill,
                        child: const Icon(
                          Icons.image_outlined,
                          size: 18,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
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

/// Every line of the bill, priced by `POST /api/bookings/quote`.
///
/// The optional rows — a surcharge, a tip, a donation — only appear when the
/// quote actually carried one, so an ordinary booking reads exactly as the
/// design does rather than as a column of zeroes.
class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.estimate});

  final CostEstimate estimate;

  String _money(double value) => estimate.money(value);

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
        _SummaryRow(label: 'Estimated Time', value: estimate.timeLabel),
        _SummaryRow(label: 'Service Total', value: _money(estimate.serviceTotal)),
        if (estimate.hasSurcharge)
          _SummaryRow(
            label: 'Service Surcharge',
            value: _money(estimate.surcharge),
          ),
        _SummaryRow(label: 'Platform Fee', value: _money(estimate.platformFee)),
        if (estimate.hasTax)
          _SummaryRow(
            label: estimate.taxInclusive
                ? 'Tax (${estimate.taxPercentLabel}%, included)'
                : 'Tax (${estimate.taxPercentLabel}%)',
            value: _money(estimate.tax),
          ),
        if (estimate.hasTip)
          _SummaryRow(label: 'Tip', value: _money(estimate.tip)),
        if (estimate.hasDonation)
          _SummaryRow(label: 'Donation', value: _money(estimate.donation)),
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
        // The bill covers more time than the slot runs, because the tasker
        // bills a minimum. Better said here than queried afterwards.
        if (estimate.minimumBillingApplied) ...[
          const SizedBox(height: 10),
          Text(
            'This tasker bills a minimum call-out, so the estimate covers '
            '${estimate.timeLabel}.',
            style: GoogleFonts.manrope(
              fontSize: 11.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );
}

/// A tappable notice — used when the quote failed and the figures on screen
/// are the client's own estimate rather than a price.
class _NoticeBox extends StatelessWidget {
  const _NoticeBox({
    required this.icon,
    required this.message,
    required this.onTap,
  });

  final IconData icon;
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.sand.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.sand.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColor.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.manrope(
                fontSize: 12,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColor.textPrimary,
              ),
            ),
          ),
        ],
      ),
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
  const _EscrowNote({this.chargeTiming = ''});

  /// The backend's `chargeTiming`, e.g.
  /// `after_customer_approval_or_undisputed_auto_completion`. The promise on
  /// screen is the backend's, so it cannot drift from what actually happens.
  final String chargeTiming;

  /// Reads the machine value back as a sentence. An unrecognised value falls
  /// back to the general escrow wording rather than being printed raw.
  String get _promise => switch (chargeTiming) {
    'after_customer_approval_or_undisputed_auto_completion' =>
      'The amount will be held in escrow and released to the tasker only '
          'after you confirm job completion.',
    'immediately' || 'on_booking' =>
      'The amount will be charged now to confirm your booking.',
    _ =>
      'The amount will be held in escrow and released to the tasker only '
          'after you confirm job completion.',
  };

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
        children: [
          const TextSpan(
            text: 'Note: ',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: _promise),
        ],
      ),
    ),
  );
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.label,
    required this.loading,
    required this.onPay,
  });

  /// The total, already formatted in the booking's own currency.
  final String label;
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
            // Not "Confirm & Pay": this sends a request the tasker has yet
            // to accept, and takes no money. The total is still on the button
            // because it is what the customer is agreeing to.
            label: 'Send Request · $label',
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
