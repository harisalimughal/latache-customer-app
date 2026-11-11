import 'package:latache/core/theme/page_backdrop.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/view/booking_confirmed_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/widgets/booking_widgets.dart';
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
        child: PageBackdrop(
          child: BookingConfirmedScreen(
            confirmation: confirmation,
            bookingApi: _provider.bookingApi,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingViewModel model = context.watch<BookingViewModel>();
    final BookingDraft draft = model.draft;
    // Null until the backend has quoted a price. The app never works one out
    // for itself, so until then there is a loading state or a retry — not a
    // number.
    final CostEstimate? estimate = model.estimate;

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BookingHero(
            title: AppLocalizations.of(context).homeCostEstimate,
            step: 3,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryCard(draft: draft),
                      const SizedBox(height: 16),
                      // Re-pricing (a retry) swaps the card for
                      // its skeleton rather than leaving a stale total under a
                      // spinner the user might read as current.
                      if (model.quoting)
                        const CostBreakdownSkeleton()
                      else if (estimate != null)
                        _BreakdownCard(estimate: estimate)
                      else
                        _NoticeBox(
                          icon: Icons.info_outline_rounded,
                          message: AppLocalizations.of(context)
                              .errCouldNotPrice,
                          onTap: model.refreshQuote,
                        ),
                      const SizedBox(height: 22),
                      _HowYouPayNote(
                        taskerName: draft.tasker.name.split(' ').first,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _PayBar(
            label: estimate == null ? '' : estimate.money(estimate.total),
            loading: model.sending || model.quoting,
            onPay: estimate == null ? null : _sendRequest,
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
    padding: const EdgeInsets.all(20),
    radius: 26,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookingSectionTitle(
          AppLocalizations.of(context).uiBookingSummary,
          icon: Icons.event_note_rounded,
        ),
        const SizedBox(height: 16),
        _SummaryRow(
          label: AppLocalizations.of(context).homeService,
          value: draft.serviceName,
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeTasker,
          value: draft.tasker.name,
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeDate,
          value: draft.formattedDate,
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeTime,
          value: draft.timeSlot,
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeLocation,
          value: draft.address,
        ),
        if (draft.apartmentSuite.isNotEmpty)
          _SummaryRow(
            label: AppLocalizations.of(context).bookingSuiteLabel,
            value: draft.apartmentSuite,
          ),
        // What the customer wrote about the job, full width: a long note would
        // be squeezed into a narrow right-hand column as a row.
        if (draft.notes.isNotEmpty) ...[
          Divider(height: 22, color: AppColor.cardBorder),
          Text(
            AppLocalizations.of(context).homeTaskDetails,
            style: AppFonts.body(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            draft.notes,
            style: AppFonts.body(
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
        ],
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
            AppLocalizations.of(context).disputePhotos,
            style: AppFonts.body(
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
                        child: Icon(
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
            style: AppFonts.body(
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
            textAlign: TextAlign.end,
            style: AppFonts.body(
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
/// The optional rows — a surcharge, a donation — only appear when the
/// quote actually carried one, so an ordinary booking reads exactly as the
/// design does rather than as a column of zeroes.
class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.estimate});

  final CostEstimate estimate;

  String _money(double value) => estimate.money(value);

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(20),
    radius: 26,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookingSectionTitle(
          AppLocalizations.of(context).uiCostBreakdown,
          icon: Icons.receipt_long_rounded,
        ),
        const SizedBox(height: 16),
        _SummaryRow(
          label: AppLocalizations.of(context).homeHourlyRate,
          value: _money(estimate.hourlyRate),
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeEstimatedTime,
          value: estimate.timeLabel,
        ),
        _SummaryRow(
          label: AppLocalizations.of(context).homeServiceTotal,
          value: _money(estimate.serviceTotal),
        ),
        if (estimate.hasSurcharge)
          _SummaryRow(
            label: AppLocalizations.of(context).homeServiceSurcharge,
            value: _money(estimate.surcharge),
          ),
        _SummaryRow(
          label: AppLocalizations.of(context).homePlatformFee,
          value: _money(estimate.platformFee),
        ),
        if (estimate.hasTax)
          _SummaryRow(
            label: estimate.taxInclusive
                ? 'Tax (${estimate.taxPercentLabel}%, included)'
                : 'Tax (${estimate.taxPercentLabel}%)',
            value: _money(estimate.tax),
          ),
        if (estimate.hasDonation)
          _SummaryRow(
            label: AppLocalizations.of(context).homeDonation,
            value: _money(estimate.donation),
          ),
        // The total, as a plain line under a rule: the Send Request button
        // below already carries it in its own colour, so this does not need a
        // second coloured block of its own.
        Divider(height: 22, color: kCardBorder),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                AppLocalizations.of(context).uiTotalAmount,
                style: AppFonts.body(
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
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  _money(estimate.total),
                  maxLines: 1,
                  style: AppFonts.heading(
                    fontSize: 26,
                    height: 1.1,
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
            AppLocalizations.of(context).uiMinimumCallout(estimate.timeLabel),
            style: AppFonts.body(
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
        borderRadius: BorderRadius.circular(20),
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
              style: AppFonts.body(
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

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.label,
    required this.loading,
    required this.onPay,
  });

  /// The total, already formatted in the booking's own currency. Empty while
  /// there is no quoted price, in which case the button is disabled.
  final String label;
  final bool loading;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColor.surface,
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
            label: label.isEmpty
                ? AppLocalizations.of(context).uiSendRequest
                : AppLocalizations.of(context).uiSendRequestWith(label),
            height: 54,
            borderRadius: 27,
            loading: loading,
            onPressed: onPay,
          ),
        ),
      ),
    ),
  );
}

/// Nothing is paid when the request is sent: the customer chooses card, wallet
/// or cash once the tasker accepts, and pays then to confirm the booking.
class _HowYouPayNote extends StatelessWidget {
  const _HowYouPayNote({required this.taskerName});

  final String taskerName;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColor.pendingSoft,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColor.pendingBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.payments_outlined, size: 20, color: AppColor.pending),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppFonts.body(
                fontSize: 12.5,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: AppColor.textPrimary,
              ),
              children: [
                TextSpan(
                  text: AppLocalizations.of(context).uiNoPaymentNow,
                  style: AppFonts.body(fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: AppLocalizations.of(context).uiOnceAcceptsChoosePay(
                    taskerName.isEmpty
                        ? AppLocalizations.of(context).uiYourTaskerLower
                        : taskerName,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
