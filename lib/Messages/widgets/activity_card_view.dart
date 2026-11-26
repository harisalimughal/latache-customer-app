import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Messages/model/activity_card.dart';
import 'package:latache/Messages/view/invoice_pdf_screen.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/reviews_service.dart';

const Color _info = Color(0xFF2F6FB0);
const Color _teal = Color(0xFF1F7A74);
const Color _purple = Color(0xFF6B4FA0);

/// The look of one kind of card: its icon, colour, title and the quiet line at
/// its foot.
({IconData icon, Color color, String title, String note}) _styleOf(
  ActivityEvent event,
  AppLocalizations text,
) => switch (event) {
  ActivityEvent.payment => (
    icon: Icons.credit_card_rounded,
    color: AppColor.success,
    title: text.activityPaymentTitle,
    note: text.activityPaymentNote,
  ),
  ActivityEvent.cashSelected => (
    icon: Icons.payments_outlined,
    color: AppColor.warning,
    title: text.activityCashSelectedTitle,
    note: text.activityCashSelectedNote,
  ),
  ActivityEvent.cashReceived => (
    icon: Icons.volunteer_activism_outlined,
    color: AppColor.success,
    title: text.activityCashReceivedTitle,
    note: text.activityCashReceivedNote,
  ),
  ActivityEvent.refund => (
    icon: Icons.replay_rounded,
    color: _info,
    title: text.activityRefundTitle,
    note: text.activityRefundNote,
  ),
  ActivityEvent.heading => (
    icon: Icons.navigation_rounded,
    color: _info,
    title: text.activityHeadingTitle,
    note: text.activityHeadingNote,
  ),
  ActivityEvent.arrived => (
    icon: Icons.location_on_rounded,
    color: _teal,
    title: text.activityArrivedTitle,
    note: text.activityArrivedNote,
  ),
  ActivityEvent.started => (
    icon: Icons.play_circle_outline_rounded,
    color: _purple,
    title: text.activityStartedTitle,
    note: text.activityStartedNote,
  ),
  ActivityEvent.completed => (
    icon: Icons.check_circle_outline_rounded,
    color: AppColor.success,
    title: text.activityCompletedTitle,
    note: text.activityCompletedNote,
  ),
  ActivityEvent.review => (
    icon: Icons.star_outline_rounded,
    color: AppColor.primary,
    title: text.activityReviewTitle,
    note: text.activityReviewNote,
  ),
  ActivityEvent.dispute => (
    icon: Icons.gpp_maybe_outlined,
    color: AppColor.danger,
    title: text.activityDisputeTitle,
    note: text.activityDisputeNote,
  ),
  ActivityEvent.disputeResolved => (
    icon: Icons.verified_user_outlined,
    color: AppColor.success,
    title: text.activityDisputeResolvedTitle,
    note: text.activityDisputeResolvedNote,
  ),
  ActivityEvent.invoice => (
    icon: Icons.description_outlined,
    color: AppColor.primary,
    title: text.activityInvoiceTitle,
    note: text.activityInvoiceNote,
  ),
  ActivityEvent.receipt => (
    icon: Icons.receipt_long_outlined,
    color: AppColor.primary,
    title: text.activityReceiptTitle,
    note: text.activityReceiptNote,
  ),
  ActivityEvent.arrivalProof => (
    icon: Icons.photo_camera_outlined,
    color: _teal,
    title: text.activityArrivalProofTitle,
    note: text.activityArrivalProofNote,
  ),
  ActivityEvent.completionProof => (
    icon: Icons.photo_camera_outlined,
    color: AppColor.success,
    title: text.activityCompletionProofTitle,
    note: text.activityCompletionProofNote,
  ),
  ActivityEvent.other => (
    icon: Icons.info_outline_rounded,
    color: _info,
    title: text.activityOtherTitle,
    note: text.activityOtherNote,
  ),
};

/// The backend's row labels, in the app's language.
String _rowLabel(String label, AppLocalizations text) => switch (label) {
  'Service' => text.activityRowService,
  'When' => text.activityRowWhen,
  'Method' => text.activityRowMethod,
  'Service amount' => text.activityRowServiceAmount,
  'Platform fee' => text.activityRowPlatformFee,
  'Total' => text.activityRowTotal,
  'Refunded' => text.activityRowRefunded,
  'Invoice' => text.activityRowInvoice,
  'Receipt' => text.activityRowReceipt,
  _ => label,
};

/// The card's title in the app's language, for the conversation list.
String activityTitle(ActivityCard card, AppLocalizations text) {
  final String? override = card.titleOverride;
  return override != null && override.isNotEmpty
      ? override
      : _styleOf(card.event, text).title;
}

/// An automatic booking-activity card in the chat (payment, the tasker on the
/// way, arrived, completed, invoice…): centred, with a coloured edge, its
/// details, any photos, and a button when there is something to do: open the
/// invoice, or rate the tasker once the job is done.
class ActivityCardView extends StatefulWidget {
  const ActivityCardView({
    super.key,
    required this.card,
    required this.at,
    this.taskerName = '',
    this.reviews,
  });

  final ActivityCard card;
  final DateTime at;

  /// Named in the rating sheet.
  final String taskerName;

  /// Injected by tests.
  final ReviewsService? reviews;

  @override
  State<ActivityCardView> createState() => _ActivityCardViewState();
}

class _ActivityCardViewState extends State<ActivityCardView> {
  late final ReviewsService _reviews =
      widget.reviews ?? ReviewsService(FlutterDio());
  bool _rated = false;
  bool _rating = false;

  ActivityCard get card => widget.card;

  /// Opens the rating sheet (filled in with the customer's earlier review,
  /// if there is one) and saves it.
  Future<void> _rate() async {
    if (_rating) return;
    final AppLocalizations text = AppLocalizations.of(context);
    setState(() => _rating = true);
    try {
      TaskReview? existing;
      try {
        existing = await _reviews.forBooking(card.bookingId);
      } catch (_) {
        // Not knowing about an earlier review is no reason not to rate.
      }
      if (!mounted) return;
      final ({int rating, String comment})? review = await ReviewSheet.show(
        context,
        taskerName: widget.taskerName,
        initialRating: existing?.rating.round() ?? 0,
        initialComment: existing?.comment ?? '',
      );
      if (review == null || !mounted) return;
      if (existing == null) {
        await _reviews.create(
          card.bookingId,
          rating: review.rating,
          comment: review.comment,
        );
      } else {
        await _reviews.update(
          existing.id,
          rating: review.rating,
          comment: review.comment,
        );
      }
      if (!mounted) return;
      setState(() => _rated = true);
      _toast(
        text.activityRatingSaved,
        AppColor.success,
        Icons.check_circle_outline,
      );
    } catch (_) {
      if (mounted) {
        _toast(text.activityRatingFailed, AppColor.danger, Icons.error_outline);
      }
    } finally {
      if (mounted) setState(() => _rating = false);
    }
  }

  void _toast(String message, Color color, IconData icon) =>
      ToastMessages.showToast(
        context: context,
        bgColor: color,
        icon: Icon(icon, color: Colors.white),
        text: message,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final style = _styleOf(card.event, text);
    final bool refund = card.event == ActivityEvent.refund;
    final Color tone = refund
        ? (card.refundInFlight ? AppColor.warning : AppColor.success)
        : style.color;
    final bool payment =
        card.event == ActivityEvent.payment ||
        card.event == ActivityEvent.cashReceived;
    final String? total = payment ? card.valueOf('Total') : null;
    final String? refunded = refund ? card.valueOf('Refunded') : null;
    final List<ActivityRow> rows = [
      for (final ActivityRow row in card.rows)
        if (!(total != null && row.label == 'Total') &&
            !(refunded != null && row.label == 'Refunded'))
          row,
    ];
    final bool proof =
        card.event == ActivityEvent.arrivalProof ||
        card.event == ActivityEvent.completionProof;
    final bool canRate = card.actionKind == 'review';

    return Semantics(
      container: true,
      label: activityTitle(card, text),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColor.cardBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 3, color: tone),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: tone.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(style.icon, size: 20, color: tone),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activityTitle(card, text),
                                    style: AppFonts.heading(
                                      fontSize: 17,
                                      color: AppColor.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    [
                                      if (card.bookingRef.isNotEmpty)
                                        card.bookingRef,
                                      DateFormat.jm().format(widget.at),
                                    ].join('  ·  '),
                                    style: AppFonts.body(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (rows.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Divider(height: 1, color: AppColor.fieldBorder),
                          const SizedBox(height: 10),
                          for (final ActivityRow row in rows)
                            _DetailRow(
                              label: _rowLabel(row.label, text),
                              value: row.value,
                            ),
                        ],
                        if (card.images.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _ProofPhotos(images: card.images),
                        ],
                        if (proof && card.summary.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            card.summary,
                            style: AppFonts.body(
                              fontSize: 13,
                              height: 1.4,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ],
                        if (card.event == ActivityEvent.receipt) ...[
                          const SizedBox(height: 12),
                          _Band(
                            color: AppColor.primary,
                            child: Text(
                              text.activityReceiptExplain,
                              style: AppFonts.body(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                        ],
                        if (refunded != null) ...[
                          const SizedBox(height: 12),
                          _Band(
                            color: tone,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.refundInFlight
                                      ? text.activityRefundAmount
                                      : text.activityRefundedAmount,
                                  style: AppFonts.body(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: tone,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  refunded,
                                  style: AppFonts.body(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: tone,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  card.refundInFlight
                                      ? text.activityRefundProcessing
                                      : text.activityRefundCompleted,
                                  style: AppFonts.body(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: tone,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (card.summary.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              card.summary,
                              style: AppFonts.body(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ],
                        ],
                        if (total != null) ...[
                          const SizedBox(height: 12),
                          _Band(
                            color: AppColor.success,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    text.activityTotalPaid,
                                    style: AppFonts.body(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.success,
                                    ),
                                  ),
                                ),
                                Text(
                                  total,
                                  style: AppFonts.body(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (card.hasInvoice) ...[
                          const SizedBox(height: 12),
                          _ActionButton(
                            icon: Icons.picture_as_pdf_outlined,
                            label: text.activityViewPdf,
                            onTap: () => InvoicePdfScreen.open(
                              context,
                              invoiceId: card.invoiceId!,
                              title: card.event == ActivityEvent.receipt
                                  ? text.invoiceReceiptTitle
                                  : text.invoiceDocTitle,
                              number:
                                  card.valueOf('Receipt') ??
                                  card.valueOf('Invoice') ??
                                  '',
                            ),
                          ),
                        ],
                        if (canRate) ...[
                          const SizedBox(height: 12),
                          _ActionButton(
                            icon: _rated
                                ? Icons.edit_outlined
                                : Icons.star_rounded,
                            label: _rated
                                ? text.activityEditRating
                                : text.activityRateTasker,
                            filled: !_rated,
                            busy: _rating,
                            onTap: _rate,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 13,
                              color: AppColor.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                style.note,
                                textAlign: TextAlign.center,
                                style: AppFonts.body(
                                  fontSize: 11,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: AppFonts.body(fontSize: 12.5, color: AppColor.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 7,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A soft panel in the card's colour, for the total, a refund or a note.
class _Band extends StatelessWidget {
  const _Band({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

/// A full-width button on the card: filled for the main thing to do,
/// outlined otherwise.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final Color ink = filled ? Colors.white : AppColor.primary;
    return Material(
      color: filled ? AppColor.primary : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: filled ? BorderSide.none : BorderSide(color: AppColor.tanBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: busy ? null : onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                SizedBox(width: 16, height: 16, child: AppSpinner(color: ink))
              else
                Icon(icon, size: 18, color: ink),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppFonts.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Arrival or completion photos: one wide, or two to a row; tap to open.
class _ProofPhotos extends StatelessWidget {
  const _ProofPhotos({required this.images});

  final List<ActivityImage> images;

  @override
  Widget build(BuildContext context) {
    final List<ChatPhoto> photos = [
      for (final ActivityImage i in images) ChatPhoto(url: i.url),
    ];
    Widget tile(int index, double height) => GestureDetector(
      onTap: () => ChatPhotoViewer.show(context, photos, index),
      child: Semantics(
        image: true,
        label: images[index].alt,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(height: height, child: photos[index].build()),
        ),
      ),
    );

    if (photos.length == 1) return tile(0, 180);
    return LayoutBuilder(
      builder: (context, constraints) {
        final double side = (constraints.maxWidth - 6) / 2;
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (int i = 0; i < photos.length; i++)
              SizedBox(width: side, child: tile(i, side * 0.8)),
          ],
        );
      },
    );
  }
}
