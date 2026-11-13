import 'package:latache/Utils/glass.dart';
import 'package:flutter/material.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';

/// The summary this app posts into the chat when a request is sent
/// ([BookingSummaryMessage]): "New booking request · T-0164", then Service /
/// When / Where / Estimate / Payment lines, the task details and a note about
/// photos. Read back out of that text so it can be shown as a card rather than
/// a block of words.
class BookingRequestSummary {
  const BookingRequestSummary({
    required this.reference,
    required this.service,
    required this.when,
    required this.where,
    required this.estimate,
    required this.payment,
    required this.details,
    this.photosAttached = false,
    this.photosOnRequest = 0,
  });

  final String reference;
  final String service;
  final String when;
  final String where;
  final String estimate;
  final String payment;
  final String details;
  final bool photosAttached;
  final int photosOnRequest;

  static const String _head = 'New booking request';
  static const String _estimateNote =
      '(the final price is set when the job is done)';

  /// Null for any message that is not such a summary.
  static BookingRequestSummary? tryParse(String body) {
    final String text = body.trim();
    if (!text.startsWith(_head)) return null;
    final List<String> lines = text.split('\n');
    final String first = lines.first.trim();
    final String reference = first.contains('·')
        ? first.split('·').last.trim()
        : '';

    String service = '', when = '', where = '', estimate = '', payment = '';
    final List<String> details = [];
    bool attached = false;
    int onRequest = 0;
    bool inDetails = false;

    bool photosLine(String line) {
      if (line.startsWith('Photos of the job')) {
        attached = true;
        return true;
      }
      final RegExpMatch? match = RegExp(
        r'^(\d+) photos? of the job',
      ).firstMatch(line);
      if (match == null) return false;
      onRequest = int.parse(match.group(1)!);
      return true;
    }

    for (final String raw in lines.skip(1)) {
      final String line = raw.trim();
      if (inDetails) {
        if (photosLine(line)) {
          inDetails = false;
        } else {
          details.add(raw);
        }
        continue;
      }
      if (line.isEmpty) continue;
      if (line.startsWith('Service:')) {
        service = line.substring(8).trim();
      } else if (line.startsWith('When:')) {
        when = line.substring(5).trim();
      } else if (line.startsWith('Where:')) {
        where = line.substring(6).trim();
      } else if (line.startsWith('Estimate:')) {
        estimate = line.substring(9).replaceFirst(_estimateNote, '').trim();
      } else if (line.startsWith('Payment:')) {
        payment = line.substring(8).trim();
      } else if (line == 'Task details:') {
        inDetails = true;
      } else {
        photosLine(line);
      }
    }
    return BookingRequestSummary(
      reference: reference,
      service: service,
      when: when,
      where: where,
      estimate: estimate,
      payment: payment,
      details: details.join('\n').trim(),
      photosAttached: attached,
      photosOnRequest: onRequest,
    );
  }
}

/// A booking request as a card of its own (not a chat bubble): a soft header
/// with the reference, what / when / where / how much at a glance, and the
/// customer's own words in a panel below. The same card in both apps, whoever
/// sent it.
class BookingRequestCard extends StatelessWidget {
  const BookingRequestCard({super.key, required this.summary, this.photos});

  final BookingRequestSummary summary;

  /// Photos sent with the request, shown across the top of the card.
  final Widget? photos;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final Color ink = AppColor.textPrimary;
    final Color soft = AppColor.textSecondary;

    Widget row(IconData icon, String label, String value, {String? note}) =>
        value.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColor.blush,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 18, color: AppColor.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppFonts.body(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                          color: soft,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        value,
                        style: AppFonts.body(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: ink,
                        ),
                      ),
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            note,
                            style: AppFonts.body(
                              fontSize: 11.5,
                              height: 1.3,
                              color: soft,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );

    final String photosNote = summary.photosAttached
        ? text.reqCardPhotosAttached
        : summary.photosOnRequest > 0
        ? text.reqCardPhotosOnRequest(summary.photosOnRequest)
        : '';

    return GlassContainer(radius: 20,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ?photos,
          Container(
            color: AppColor.blush,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text.reqCardTitle,
                    style: AppFonts.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryDark,
                    ),
                  ),
                ),
                if (summary.reference.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.surface,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      summary.reference,
                      style: AppFonts.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primaryDark,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                row(Icons.handyman_outlined, text.reqCardService, summary.service),
                row(Icons.event_outlined, text.reqCardWhen, summary.when),
                row(Icons.location_on_outlined, text.reqCardWhere, summary.where),
                row(
                  Icons.payments_outlined,
                  text.reqCardEstimate,
                  summary.estimate,
                  note: summary.estimate.isEmpty ? null : text.reqCardFinalPrice,
                ),
                row(
                  Icons.account_balance_wallet_outlined,
                  text.reqCardPayment,
                  summary.payment,
                ),
                if (summary.details.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColor.tanLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.reqCardDetails,
                          style: AppFonts.body(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: soft,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          summary.details,
                          style: AppFonts.body(
                            fontSize: 14,
                            height: 1.45,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (photosNote.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        Icon(Icons.photo_library_outlined, size: 15, color: soft),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            photosNote,
                            style: AppFonts.body(fontSize: 12, color: soft),
                          ),
                        ),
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
}
