import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';

/// The days the tasker has published time on, side by side in a row that scrolls
/// sideways: weekday, day, month and how many times are free, one card each.
///
/// Reading the whole calendar at a glance is the point; the calendar button
/// beside the title opens any other day (a custom time can be asked for on a
/// day with nothing published).
class AvailableDatesStrip extends StatelessWidget {
  const AvailableDatesStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
    required this.onMore,
    this.maxShown = 4,
  });

  /// The tasker's days with at least one slot, earliest first.
  final List<AvailabilityDay> days;

  /// The day chosen, which may be one the tasker has nothing on.
  final DateTime? selected;

  final ValueChanged<DateTime> onSelect;

  /// Opens the calendar of the published days, for any that are not shown.
  final VoidCallback onMore;

  /// How many published days are shown in the row. A tasker with a month of
  /// time would fill it, so the first few are shown and the calendar holds
  /// the rest.
  final int maxShown;

  static DateTime _day(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final DateTime? chosen = selected == null ? null : _day(selected!);

    final List<AvailabilityDay> published = [
      for (final AvailabilityDay day in days)
        if (day.dateTime != null) day,
    ];
    final List<AvailabilityDay> shown = published.take(maxShown).toList();
    // A day chosen on the calendar that the row does not show stands in it too,
    // so the choice is always visible: first if the tasker has nothing on it,
    // otherwise after the others.
    final bool chosenShown =
        chosen != null && shown.any((d) => _day(d.dateTime!) == chosen);
    AvailabilityDay? extra;
    if (chosen != null && !chosenShown) {
      for (final AvailabilityDay day in published) {
        if (_day(day.dateTime!) == chosen) extra = day;
      }
    }

    final List<({DateTime date, int slots})> cards = [
      if (chosen != null && !chosenShown && extra == null)
        (date: chosen, slots: 0),
      for (final AvailabilityDay day in shown)
        (date: _day(day.dateTime!), slots: day.slots.length),
      if (extra != null)
        (date: _day(extra.dateTime!), slots: extra.slots.length),
    ];

    // The cards have a fixed size, so their text stops growing a little early.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: SizedBox(
        height: 106,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: EdgeInsets.zero,
          // The calendar is the last card of the row.
          itemCount: cards.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            if (index == cards.length)
              return _MoreCard(label: text.scheduleMoreDates, onTap: onMore);
            final ({DateTime date, int slots}) card = cards[index];
            final bool isSelected = chosen != null && card.date == chosen;
            return _DateCard(
              // Keyed by the day, so when the row shifts a card keeps its state and
              // is not rebuilt from scratch (which would flash).
              key: ValueKey(card.date),
              date: card.date,
              caption: card.slots == 0
                  ? text.scheduleNoSlotsDay
                  : text.scheduleSlotsCount(card.slots),
              selected: isSelected,
              onTap: () => onSelect(card.date),
            );
          },
        ),
      ),
    );
  }
}

/// The last card of the row: a calendar, for any day not shown.
class _MoreCard extends StatefulWidget {
  const _MoreCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_MoreCard> createState() => _MoreCardState();
}

class _MoreCardState extends State<_MoreCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(22);
    return Semantics(
      button: true,
      label: widget.label,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Container(
          width: 84,
          decoration: BoxDecoration(
            color: AppColor.primary.withValues(alpha: 0.07),
            borderRadius: radius,
            border: Border.all(
              color: AppColor.primary.withValues(alpha: 0.4),
              width: 1.3,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              splashColor: AppColor.primary.withValues(alpha: 0.2),
              highlightColor: Colors.transparent,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    size: 28,
                    color: AppColor.primary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primary,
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

class _DateCard extends StatefulWidget {
  const _DateCard({
    super.key,
    required this.date,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_DateCard> createState() => _DateCardState();
}

class _DateCardState extends State<_DateCard> {
  /// One length for everything that changes when the card is chosen, so the
  /// colour, the shadow and the text all move together and nothing jumps.
  static const Duration _blend = Duration(milliseconds: 240);

  /// A finger is on the card.
  bool _down = false;

  @override
  void initState() {
    super.initState();
    if (widget.selected) _bringIntoView(animate: false);
  }

  @override
  void didUpdateWidget(_DateCard old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _bringIntoView();
  }

  /// Slides the row only when the chosen card is not fully in view: a tap on a
  /// card that is already visible must not move the row under the finger.
  void _bringIntoView({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final RenderObject? box = context.findRenderObject();
      final ScrollableState? scrollable = Scrollable.maybeOf(context);
      if (box is! RenderBox || scrollable == null || !box.attached) return;
      final RenderBox? viewport = scrollable.context.findRenderObject() as RenderBox?;
      if (viewport == null || !viewport.hasSize) return;
      final double left = box.localToGlobal(Offset.zero, ancestor: viewport).dx;
      final double right = left + box.size.width;
      if (left >= 0 && right <= viewport.size.width) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: animate ? const Duration(milliseconds: 380) : Duration.zero,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool selected = widget.selected;
    final DateTime date = widget.date;
    final String locale = Localizations.localeOf(context).toString();
    final Color on = selected ? Colors.white : AppColor.textPrimary;
    final Color soft = selected ? Colors.white.withValues(alpha: 0.85) : AppColor.textSecondary;
    final BorderRadius radius = BorderRadius.circular(22);
    // Both states are gradients of two colours, so the change between them is a
    // blend and not a switch.
    final List<Color> fill = selected
        ? [AppColor.primary, AppColor.primaryDark]
        : [AppColor.surface, AppColor.surface];

    Widget text(String value, TextStyle style) => AnimatedDefaultTextStyle(
      duration: _blend,
      curve: Curves.easeOut,
      style: style,
      maxLines: 1,
      child: Text(value),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: DateFormat.yMMMMEEEEd(locale).format(date),
      // A small press in, and straight back: it does not change size when chosen,
      // so there is nothing to wobble.
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: _blend,
          curve: Curves.easeOut,
          width: 74,
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: fill),
            borderRadius: radius,
            border: Border.all(color: selected ? Colors.transparent : AppColor.cardBorder),
            boxShadow: [
              BoxShadow(
                color: selected ? const Color(0x4D994328) : const Color(0x14000000),
                blurRadius: selected ? 14 : 8,
                offset: Offset(0, selected ? 6 : 3),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              splashColor: (selected ? Colors.white : AppColor.primary).withValues(alpha: 0.2),
              highlightColor: Colors.transparent,
              onHighlightChanged: (bool down) => setState(() => _down = down),
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                // Whatever the text size, the card's text scales down to fit it.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      text(
                        DateFormat.E(locale).format(date).toUpperCase(),
                        AppFonts.body(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: soft),
                      ),
                      const SizedBox(height: 2),
                      text('${date.day}', AppFonts.heading(fontSize: 28, height: 1.05, color: on)),
                      text(
                        DateFormat.MMM(locale).format(date),
                        AppFonts.body(fontSize: 12, fontWeight: FontWeight.w700, color: on),
                      ),
                      const SizedBox(height: 4),
                      text(
                        widget.caption,
                        AppFonts.body(fontSize: 10.5, fontWeight: FontWeight.w700, color: soft),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the custom time sheet hands back: a day and a time.
typedef CustomTimeChoice = ({DateTime day, TimeOfDay time});

/// "Request a custom time": the day (a calendar of any day) and the time (a
/// clock) in one place, so asking for a time off the tasker's calendar is one
/// sheet and not a clock that silently uses whatever day was selected.
class CustomTimeSheet extends StatefulWidget {
  const CustomTimeSheet({
    super.key,
    required this.taskerName,
    required this.firstDay,
    required this.lastDay,
    required this.initialDay,
    this.initialTime,
    required this.pickDay,
    required this.pickTime,
  });

  final String taskerName;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime initialDay;
  final TimeOfDay? initialTime;

  /// Opens the calendar and the clock, themed by the caller.
  final Future<DateTime?> Function(
    DateTime initial,
    DateTime first,
    DateTime last,
  )
  pickDay;
  final Future<TimeOfDay?> Function(TimeOfDay initial) pickTime;

  static Future<CustomTimeChoice?> show(
    BuildContext context, {
    required String taskerName,
    required DateTime firstDay,
    required DateTime lastDay,
    required DateTime initialDay,
    TimeOfDay? initialTime,
    required Future<DateTime?> Function(
      DateTime initial,
      DateTime first,
      DateTime last,
    )
    pickDay,
    required Future<TimeOfDay?> Function(TimeOfDay initial) pickTime,
  }) => showModalBottomSheet<CustomTimeChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CustomTimeSheet(
      taskerName: taskerName,
      firstDay: firstDay,
      lastDay: lastDay,
      initialDay: initialDay,
      initialTime: initialTime,
      pickDay: pickDay,
      pickTime: pickTime,
    ),
  );

  @override
  State<CustomTimeSheet> createState() => _CustomTimeSheetState();
}

class _CustomTimeSheetState extends State<CustomTimeSheet> {
  late DateTime _day = widget.initialDay;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _time = widget.initialTime;
  }

  /// A time that has gone today cannot be asked for.
  bool get _inFuture {
    final TimeOfDay? time = _time;
    if (time == null) return false;
    final DateTime at = DateTime(
      _day.year,
      _day.month,
      _day.day,
      time.hour,
      time.minute,
    );
    return at.isAfter(DateTime.now());
  }

  Future<void> _chooseDay() async {
    final DateTime? picked = await widget.pickDay(
      _day,
      widget.firstDay,
      widget.lastDay,
    );
    if (picked != null && mounted)
      setState(() => _day = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _chooseTime() async {
    final TimeOfDay? picked = await widget.pickTime(
      _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final TimeOfDay? time = _time;
    final bool pastTime = time != null && !_inFuture;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cream,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        18 +
            MediaQuery.paddingOf(context).bottom +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColor.textSecondary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            text.customSheetTitle,
            style: AppFonts.heading(fontSize: 23, color: AppColor.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            text.customSheetNote(widget.taskerName),
            style: AppFonts.body(
              fontSize: 13,
              height: 1.4,
              color: AppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          _PickerRow(
            icon: Icons.calendar_month_rounded,
            label: text.customSheetDate,
            value: DateFormat.yMMMEd(locale).format(_day),
            onTap: _chooseDay,
          ),
          const SizedBox(height: 10),
          _PickerRow(
            icon: Icons.schedule_rounded,
            label: text.customSheetTime,
            value: time == null ? text.uiChooseATime : time.format(context),
            placeholder: time == null,
            onTap: _chooseTime,
          ),
          if (pastTime) ...[
            const SizedBox(height: 10),
            Text(
              text.errPickFutureTime,
              style: AppFonts.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColor.danger,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: time != null && _inFuture
                  ? () => Navigator.of(context).pop((day: _day, time: time))
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: Text(
                text.customSheetConfirm,
                style: AppFonts.body(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool placeholder;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColor.surface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColor.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColor.primary),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppFonts.body(
                fontSize: 13.5,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 14.5,
                  fontWeight: placeholder ? FontWeight.w500 : FontWeight.w800,
                  color: placeholder
                      ? AppColor.textSecondary
                      : AppColor.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: AppColor.textSecondary),
          ],
        ),
      ),
    ),
  );
}
