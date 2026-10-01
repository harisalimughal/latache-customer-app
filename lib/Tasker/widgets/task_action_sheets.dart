import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/tasker_api_service.dart';

/// The bottom sheets a task's details screen asks its questions with: how
/// much time to add, how much to tip, why it is being cancelled, and which
/// open slot to move to.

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
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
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
                  style: GoogleFonts.manrope(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.manrope(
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
        color: selected ? AppColor.primary : AppColor.fieldFill,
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
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppColor.textPrimary,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              style: GoogleFonts.manrope(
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

/// How many minutes to add while the job is running. Resolves to the minutes,
/// or null when dismissed.
class ExtendTimeSheet extends StatefulWidget {
  const ExtendTimeSheet({super.key, required this.taskerName, this.hourlyRate});

  final String taskerName;

  /// Shown as a rough cost per option when known.
  final String? hourlyRate;

  static const List<int> options = [15, 30, 60, 90];

  static Future<int?> show(
    BuildContext context, {
    required String taskerName,
    String? hourlyRate,
  }) => _showSheet<int>(
    context,
    ExtendTimeSheet(taskerName: taskerName, hourlyRate: hourlyRate),
  );

  @override
  State<ExtendTimeSheet> createState() => _ExtendTimeSheetState();
}

class _ExtendTimeSheetState extends State<ExtendTimeSheet> {
  int _minutes = 30;

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: AppLocalizations.of(context).taskAddMoreTime,
    subtitle: AppLocalizations.of(
      context,
    ).uiLetsKeepWorking(widget.taskerName),
    children: [
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final int minutes in ExtendTimeSheet.options)
            ChoiceTile(
              label: minutes < 60
                  ? '$minutes min'
                  : '${minutes ~/ 60}${minutes % 60 == 0 ? '' : '.5'} hr',
              selected: _minutes == minutes,
              onTap: () => setState(() => _minutes = minutes),
            ),
        ],
      ),
      if (widget.hourlyRate != null) ...[
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context).uiRatePerHour('${widget.hourlyRate}'),
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColor.textSecondary,
          ),
        ),
      ],
      const SizedBox(height: 18),
      PrimaryButton(
        label: AppLocalizations.of(context).uiAddMinutes(_minutes),
        icon: Icons.more_time_rounded,
        height: 50,
        onPressed: () => Navigator.of(context).pop(_minutes),
      ),
    ],
  );
}

// -----------------------------------------------------------------------------

/// How much to tip. Resolves to the amount (0 removes a tip), or null when
/// dismissed.
class TipSheet extends StatefulWidget {
  const TipSheet({
    super.key,
    required this.taskerName,
    required this.currency,
    this.current = 0,
  });

  final String taskerName;
  final Currency currency;
  final double current;

  static const List<double> options = [0, 5, 10, 20];

  static Future<double?> show(
    BuildContext context, {
    required String taskerName,
    required Currency currency,
    double current = 0,
  }) => _showSheet<double>(
    context,
    TipSheet(taskerName: taskerName, currency: currency, current: current),
  );

  @override
  State<TipSheet> createState() => _TipSheetState();
}

class _TipSheetState extends State<TipSheet> {
  late double _amount = TipSheet.options.contains(widget.current)
      ? widget.current
      : 10;

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: AppLocalizations.of(context).uiTipName(widget.taskerName),
    subtitle: AppLocalizations.of(context).uiTipNote,
    children: [
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final double amount in TipSheet.options)
            ChoiceTile(
              label: amount == 0
                  ? AppLocalizations.of(context).uiNoTip
                  : widget.currency.format(amount),
              selected: _amount == amount,
              onTap: () => setState(() => _amount = amount),
            ),
        ],
      ),
      const SizedBox(height: 18),
      PrimaryButton(
        label: _amount == 0
            ? AppLocalizations.of(context).actionSave
            : AppLocalizations.of(
                context,
              ).uiTipAmountAction(widget.currency.format(_amount)),
        icon: Icons.volunteer_activism_outlined,
        height: 50,
        onPressed: () => Navigator.of(context).pop(_amount),
      ),
    ],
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
  });

  final String taskerName;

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
  }) => _showSheet<String>(
    context,
    CancelBookingSheet(taskerName: taskerName, pending: pending),
  );

  @override
  State<CancelBookingSheet> createState() => _CancelBookingSheetState();
}

class _CancelBookingSheetState extends State<CancelBookingSheet> {
  String _reason = CancelBookingSheet.reasons.first;

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: widget.pending
        ? AppLocalizations.of(context).uiWithdrawThisRequestQ
        : AppLocalizations.of(context).uiCancelThisBookingQ,
    subtitle: AppLocalizations.of(
      context,
    ).uiToldStraightAway(widget.taskerName),
    children: [
      for (final String reason in CancelBookingSheet.reasons)
        GestureDetector(
          onTap: () => setState(() => _reason = reason),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  _reason == reason
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 21,
                  color: _reason == reason
                      ? AppColor.danger
                      : AppColor.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    CancelBookingSheet.reasonLabel(context, reason),
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 16),
      PrimaryButton(
        label: widget.pending
            ? AppLocalizations.of(context).uiWithdrawRequest
            : AppLocalizations.of(context).uiCancelBooking,
        color: AppColor.danger,
        shadow: false,
        height: 50,
        onPressed: () => Navigator.of(context).pop(_reason),
      ),
      const SizedBox(height: 6),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          widget.pending
              ? AppLocalizations.of(context).uiKeepRequest
              : AppLocalizations.of(context).uiKeepBooking,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            color: AppColor.textSecondary,
          ),
        ),
      ),
    ],
  );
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
  });

  final String taskerId;
  final String taskerName;
  final TaskerApiService api;
  final String currentDate;
  final String currentTime;

  static Future<({String date, String time})?> show(
    BuildContext context, {
    required String taskerId,
    required String taskerName,
    required TaskerApiService api,
    String currentDate = '',
    String currentTime = '',
  }) => _showSheet<({String date, String time})>(
    context,
    RescheduleSheet(
      taskerId: taskerId,
      taskerName: taskerName,
      api: api,
      currentDate: currentDate,
      currentTime: currentTime,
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
            ? AppLocalizations.of(
                context,
              ).uiCouldNotLoadCalendar(widget.taskerName)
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
      subtitle: AppLocalizations.of(
        context,
      ).uiPickAnotherSlot(widget.taskerName),
      children: [
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: CircularProgressIndicator(color: AppColor.primary),
            ),
          )
        else if (_error.isNotEmpty) ...[
          Text(
            _error,
            style: GoogleFonts.manrope(fontSize: 13.5, color: AppColor.danger),
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: AppLocalizations.of(context).actionRetry, height: 48, onPressed: _load),
        ] else if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              '${widget.taskerName} has no open slots right now.',
              style: GoogleFonts.manrope(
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
                  caption: '${day.slots.length} slots',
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
              style: GoogleFonts.manrope(
                fontSize: 13,
                color: AppColor.textSecondary,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final AvailabilitySlot slot in _slots)
                  ChoiceTile(
                    label: slot.label,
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
                : () => Navigator.of(
                    context,
                  ).pop((date: _date, time: _slot!.startTime)),
          ),
        ],
      ],
    );
  }
}
