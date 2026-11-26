import 'package:latache/Tasker/model/cancellation_quote.dart';
import 'package:intl/intl.dart';
import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/tasker_api_service.dart';

/// The bottom sheets a task's details screen asks its questions with: why it
/// is being cancelled, and which open slot to move to.

/// The white, rounded frame every sheet here sits in.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GlassBar(
    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    solidity: 0.88,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: MaxWidthBox(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColor.fieldBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<T?> _showSheet<T>(BuildContext context, Widget sheet) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );

/// A tappable option chip, lit when [selected].
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.caption,
  });

  final String label;
  final String? caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: selected ? AppColor.brand : AppColor.fieldFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppFonts.body(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppColor.textPrimary,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              style: AppFonts.body(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : AppColor.textSecondary,
              ),
            ),
        ],
      ),
    ),
  );
}

// -----------------------------------------------------------------------------

/// Why the booking is being cancelled — the endpoint requires a reason.
/// Resolves to it, or null when the customer keeps the booking.
class CancelBookingSheet extends StatefulWidget {
  const CancelBookingSheet({
    super.key,
    required this.taskerName,
    required this.pending,
    this.quote,
  });

  final String taskerName;

  /// What cancelling now gives back, and any late-cancellation fee. Shown at
  /// the top of the sheet once it arrives; left out when null or unreadable.
  final Future<CancellationQuote?>? quote;

  /// A request nobody has accepted is "withdrawn", not "cancelled".
  final bool pending;

  /// The reason sent to the endpoint, which the tasker reads on their side —
  /// so it stays in English and is only translated for display, below.
  static const List<String> reasons = [
    'My plans changed',
    'I booked the wrong time',
    'I found someone else',
    'The job is no longer needed',
  ];

  /// [reason] as the customer reads it.
  static String reasonLabel(BuildContext context, String reason) {
    final AppLocalizations text = AppLocalizations.of(context);
    return switch (reason) {
      'My plans changed' => text.uiReasonPlansChanged,
      'I booked the wrong time' => text.uiReasonWrongTime,
      'I found someone else' => text.uiReasonFoundSomeoneElse,
      _ => text.uiReasonNoLongerNeeded,
    };
  }

  static Future<String?> show(
    BuildContext context, {
    required String taskerName,
    required bool pending,
    Future<CancellationQuote?>? quote,
  }) => _showSheet<String>(
    context,
    CancelBookingSheet(taskerName: taskerName, pending: pending, quote: quote),
  );

  @override
  State<CancelBookingSheet> createState() => _CancelBookingSheetState();
}

class _CancelBookingSheetState extends State<CancelBookingSheet> {
  /// The API wants at least three characters (`CancelBookingDto`).
  static const int _minLength = 3;

  final TextEditingController _field = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// The reason as the customer sees it — a preset or their own words.
  String get _reason => _field.text.trim();

  bool _isPreset(BuildContext context, String reason) =>
      _reason == CancelBookingSheet.reasonLabel(context, reason);

  @override
  void initState() {
    super.initState();
    // Starts on the first reason, as the sheet always has.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _field.text = CancelBookingSheet.reasonLabel(
          context,
          CancelBookingSheet.reasons.first,
        );
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Widget _chip(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppColor.dangerLight : AppColor.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? AppColor.danger : AppColor.fieldBorder,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Text(
        label,
        style: AppFonts.body(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? AppColor.danger : AppColor.textPrimary,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool presetChosen = [
      for (final String r in CancelBookingSheet.reasons) _isPreset(context, r),
    ].contains(true);
    final bool tooShort = _reason.isNotEmpty && _reason.length < _minLength;

    return _SheetFrame(
      title: widget.pending
          ? text.uiWithdrawThisRequestQ
          : text.uiCancelThisBookingQ,
      subtitle: text.uiToldStraightAway(widget.taskerName),
      children: [
        if (widget.quote != null)
          FutureBuilder<CancellationQuote?>(
            future: widget.quote,
            builder: (context, snapshot) {
              final CancellationQuote? quote = snapshot.data;
              if (snapshot.connectionState != ConnectionState.done) {
                return const _QuoteLoading();
              }
              if (quote == null || !quote.hasPayment) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _CancellationQuotePanel(quote: quote),
              );
            },
          ),
        Text(
          text.cancelReasonHeading,
          style: AppFonts.body(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String reason in CancelBookingSheet.reasons)
              _chip(
                context,
                CancelBookingSheet.reasonLabel(context, reason),
                _isPreset(context, reason),
                () => setState(() {
                  _field.text = CancelBookingSheet.reasonLabel(context, reason);
                }),
              ),
            _chip(context, text.cancelReasonOther, !presetChosen, () {
              setState(_field.clear);
              _focus.requestFocus();
            }),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _field,
          focusNode: _focus,
          minLines: 2,
          maxLines: 4,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          style: AppFonts.body(fontSize: 14, color: AppColor.textPrimary),
          decoration: InputDecoration(
            hintText: text.cancelReasonHint,
            hintStyle: AppFonts.body(
              fontSize: 14,
              color: AppColor.textSecondary,
            ),
            filled: true,
            fillColor: AppColor.fieldFill,
            errorText: tooShort ? text.cancelReasonTooShort : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColor.fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColor.fieldBorder),
            ),
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: widget.pending ? text.uiWithdrawRequest : text.uiCancelBooking,
          color: AppColor.danger,
          shadow: false,
          height: 50,
          onPressed: _reason.length < _minLength
              ? null
              : () => Navigator.of(context).pop(_reason),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            widget.pending ? text.uiKeepRequest : text.uiKeepBooking,
            style: AppFonts.body(
              fontWeight: FontWeight.w700,
              color: AppColor.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------

/// Another open slot on the tasker's calendar. Resolves to the new
/// `(date, time)` pair the reschedule endpoint takes, or null.
class RescheduleSheet extends StatefulWidget {
  const RescheduleSheet({
    super.key,
    required this.taskerId,
    required this.taskerName,
    required this.api,
    this.currentDate = '',
    this.currentTime = '',
    this.onMessage,
  });

  final String taskerId;
  final String taskerName;
  final TaskerApiService api;
  final String currentDate;
  final String currentTime;

  /// Opens the chat with the tasker, for a customer who cannot find a time that
  /// suits. The sheet closes first. Without it, the link is not shown.
  final VoidCallback? onMessage;

  static Future<({String date, String time})?> show(
    BuildContext context, {
    required String taskerId,
    required String taskerName,
    required TaskerApiService api,
    String currentDate = '',
    String currentTime = '',
    VoidCallback? onMessage,
  }) => _showSheet<({String date, String time})>(
    context,
    RescheduleSheet(
      taskerId: taskerId,
      taskerName: taskerName,
      api: api,
      currentDate: currentDate,
      currentTime: currentTime,
      onMessage: onMessage,
    ),
  );

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  TaskerAvailability _availability = TaskerAvailability.empty;
  bool _loading = true;
  String _error = '';
  String _date = '';
  AvailabilitySlot? _slot;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final TaskerAvailability availability = await widget.api.availability(
        widget.taskerId,
      );
      if (!mounted) return;
      final List<AvailabilityDay> days = availability.bookableDays;
      setState(() {
        _availability = availability;
        _date = days.isEmpty ? '' : days.first.date;
      });
    } catch (e) {
      if (!mounted) return;
      final ApiError error = ApiError.from(e);
      setState(
        () => _error = error.displayMessage.isEmpty
            ? AppLocalizations.of(context)
                  .uiCouldNotLoadCalendar(widget.taskerName)
            : error.displayMessage,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<AvailabilitySlot> get _slots {
    for (final AvailabilityDay day in _availability.bookableDays) {
      if (day.date == _date) {
        return [
          for (final AvailabilitySlot slot in day.slots)
            // The booking's own slot is not somewhere to move to.
            if (!(day.date == widget.currentDate &&
                slot.startTime == widget.currentTime))
              slot,
        ];
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final List<AvailabilityDay> days = _availability.bookableDays;
    return _SheetFrame(
      title: AppLocalizations.of(context).taskReschedule,
      subtitle: AppLocalizations.of(context)
          .uiPickAnotherSlot(widget.taskerName),
      children: [
        if (_loading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: AppSpinner(color: AppColor.primary)),
          )
        else if (_error.isNotEmpty) ...[
          Text(
            _error,
            style: AppFonts.body(fontSize: 13.5, color: AppColor.danger),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: AppLocalizations.of(context).actionRetry,
            height: 48,
            onPressed: _load,
          ),
        ] else if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              '${widget.taskerName} has no open slots right now.',
              style: AppFonts.body(
                fontSize: 13.5,
                color: AppColor.textSecondary,
              ),
            ),
          )
        else ...[
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final AvailabilityDay day = days[index];
                final DateTime? parsed = day.dateTime;
                return ChoiceTile(
                  label: parsed == null
                      ? day.date
                      : TaskerAvailability.dayLabel(parsed),
                  caption: AppLocalizations.of(context)
                      .scheduleSlotsCount(day.slots.length),
                  selected: day.date == _date,
                  onTap: () => setState(() {
                    _date = day.date;
                    _slot = null;
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (_slots.isEmpty)
            Text(
              AppLocalizations.of(context).uiNoOtherTimes,
              style: AppFonts.body(fontSize: 13, color: AppColor.textSecondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final AvailabilitySlot slot in _slots)
                  ChoiceTile(
                    label: slot.rangeLabel,
                    selected: _slot?.id == slot.id,
                    onTap: () => setState(() => _slot = slot),
                  ),
              ],
            ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: AppLocalizations.of(context).taskRequestNewTime,
            icon: Icons.event_repeat_rounded,
            height: 50,
            onPressed: _slot == null
                ? null
                : () =>
                      Navigator.of(context)
                          .pop((date: _date, time: _slot!.startTime)),
          ),
        ],
        // Nothing suits? Say so to the tasker: it opens the chat.
        if (!_loading && widget.onMessage != null) ...[
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
                widget.onMessage!();
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    style: AppFonts.body(
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text:
                            '${AppLocalizations.of(context).customTimeCantFind} ',
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context)
                            .taskMessageYourTasker,
                        style:
                            AppFonts.body(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColor.primary,
                            ).copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: AppColor.primary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// While the refund is being worked out: a quiet placeholder of the panel's
/// height, so the sheet does not jump when it arrives.
class _QuoteLoading extends StatelessWidget {
  const _QuoteLoading();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColor.fieldFill,
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}

/// What cancelling now means for the money: inside the late window, the fee
/// kept and the smaller refund, in amber; otherwise a full refund, in green,
/// with until when it stays free.
class _CancellationQuotePanel extends StatelessWidget {
  const _CancellationQuotePanel({required this.quote});

  final CancellationQuote quote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool fee = quote.feeApplies;
    final Color tone = fee ? AppColor.warning : AppColor.success;
    final DateTime? freeUntil = quote.freeUntil;

    Widget row(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppFonts.body(
                fontSize: 13,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
                color: strong ? AppColor.textPrimary : AppColor.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: AppFonts.body(
              fontSize: strong ? 15 : 13,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              color: AppColor.textPrimary,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                fee ? Icons.schedule_rounded : Icons.verified_outlined,
                size: 18,
                color: tone,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fee ? text.cancelQuoteLateTitle : text.cancelQuoteFreeTitle,
                  style: AppFonts.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: tone,
                  ),
                ),
              ),
            ],
          ),
          if (fee) ...[
            const SizedBox(height: 4),
            row(text.cancelQuotePaid, quote.paid.label),
            row(text.cancelQuoteFee, '- ${quote.fee.label}'),
            const SizedBox(height: 4),
            Divider(height: 1, color: tone.withValues(alpha: 0.3)),
            row(text.cancelQuoteRefund, quote.refund.label, strong: true),
          ] else ...[
            const SizedBox(height: 4),
            Text(
              text.cancelQuoteFreeBody(quote.refund.label),
              style: AppFonts.body(fontSize: 13, height: 1.4),
            ),
            if (freeUntil != null) ...[
              const SizedBox(height: 4),
              Text(
                text.cancelQuoteFreeUntil(
                  DateFormat('EEE d MMM, HH:mm').format(freeUntil),
                ),
                style: AppFonts.body(
                  fontSize: 12,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
