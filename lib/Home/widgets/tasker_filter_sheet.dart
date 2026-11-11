import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';

/// The sheet behind the "Filters" chip on the Available Taskers screen.
///
/// Every control maps onto a real `GET /api/taskers` parameter, with one
/// deliberate exception:
///
/// * Task Category → `serviceSlug`
/// * Price per hour → `minPrice` / `maxPrice`
/// * Availability   → `date` (+ `startTime` / `endTime`)
/// * Distance       → `radius`
/// * **Ratings**    → applied client-side. Rating ranges are not a supported
///   parameter on this endpoint, so the chips narrow the returned page rather
///   than the query. That is called out under the chips so the count is never
///   a surprise.
///
/// The Availability block offers Flexible / Today / a date the user names,
/// because a single `date` is what the endpoint understands — "this week" is
/// not a range it can be asked for.
class TaskerFilterSheet extends StatefulWidget {
  const TaskerFilterSheet({
    super.key,
    required this.initialQuery,
    required this.categories,
    required this.priceFloor,
    required this.priceCeiling,
    required this.currencySymbol,
  });

  /// The filters the results on screen were fetched with. The sheet opens on
  /// these and hands back a modified copy.
  final TaskerQuery initialQuery;

  /// The trades the category chips offer, from `GET /api/services`.
  final List<ServiceCategory> categories;

  final double priceFloor;
  final double priceCeiling;
  final String currencySymbol;

  /// Returns the query to search with, or null if the user backed out.
  static Future<TaskerQuery?> show(
    BuildContext context, {
    required HomeViewModel model,
  }) => showModalBottomSheet<TaskerQuery>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskerFilterSheet(
      initialQuery: model.query,
      categories: model.allCategories,
      // A trade with no published range and no results yet still needs a
      // slider that moves, so a sane default stands in.
      priceFloor: model.canFilterByPrice ? model.priceFloor : 20,
      priceCeiling: model.canFilterByPrice ? model.priceCeiling : 150,
      currencySymbol: model.currencySymbol,
    ),
  );

  @override
  State<TaskerFilterSheet> createState() => _TaskerFilterSheetState();
}

class _TaskerFilterSheetState extends State<TaskerFilterSheet> {
  late TaskerQuery _query = widget.initialQuery;

  /// The slider works in whole units of the range the sheet was opened with,
  /// clamped so a budget carried over from a dearer trade cannot start the
  /// thumb outside the track.
  late RangeValues _price = RangeValues(
    (_query.minPrice ?? widget.priceFloor).clamp(_floor, _ceiling),
    (_query.maxPrice ?? widget.priceCeiling).clamp(_floor, _ceiling),
  );

  double get _floor => widget.priceFloor;
  double get _ceiling => widget.priceCeiling;

  /// One stop per unit of currency, capped so a wide range does not become a
  /// thousand invisible steps.
  int get _priceDivisions => (_ceiling - _floor).round().clamp(1, 130);

  bool get _isFullPriceRange =>
      _price.start <= _floor && _price.end >= _ceiling;

  String _money(double amount) =>
      '${widget.currencySymbol}${amount.toStringAsFixed(0)}';

  /// "$45 – $120+" — the plus marks a top-of-range end, which does not exclude
  /// anybody above it.
  String get _priceLabel {
    final String end = _price.end >= _ceiling
        ? '${_money(_ceiling)}+'
        : _money(_price.end);
    return '${_money(_price.start)} – $end';
  }

  void _reset() => setState(() {
    _query = _query.reset();
    _price = RangeValues(_floor, _ceiling);
  });

  void _selectCategory(ServiceCategory category) => setState(() {
    // Tapping the selected trade again clears it, so the user can widen the
    // search back to every trade without leaving the sheet.
    final bool selected = _query.serviceSlug == category.filterSlug;
    _query = _query.copyWith(serviceSlug: selected ? '' : category.filterSlug);
  });

  void _selectAvailability(AvailabilityChoice choice) async {
    if (choice == AvailabilityChoice.flexible) {
      setState(() => _query = _query.copyWith(clearDate: true));
      return;
    }
    if (choice == AvailabilityChoice.today) {
      setState(
        () => _query = _query.copyWith(
          availability: AvailabilityChoice.today,
          date: DateUtils.dateOnly(DateTime.now()),
        ),
      );
      return;
    }

    final DateTime first = DateUtils.dateOnly(DateTime.now());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _query.date ?? first,
      firstDate: first,
      lastDate: DateTime(first.year, first.month, first.day + 60),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            // The clock's AM/PM toggle is painted with tertiaryContainer, which
            // would otherwise be Material's teal.
            tertiary: AppColor.primary,
            tertiaryContainer: AppColor.primary.withValues(alpha: 0.16),
            onTertiaryContainer: AppColor.primary,
            primary: AppColor.primary,
            onPrimary: Colors.white,
            onSurface: AppColor.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _query = _query.copyWith(
        availability: AvailabilityChoice.pickDate,
        date: picked,
      ),
    );
  }

  /// The time window is only offered once a day is chosen — the backend
  /// rejects a start time with no date to hang it on.
  Future<void> _pickWindow() async {
    final TimeOfDay? start = await showTimePicker(
      context: context,
      initialTime:
          _parseTime(_query.startTime) ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: AppLocalizations.of(context).uiEarliestStart,
    );
    if (start == null || !mounted) return;
    final TimeOfDay? end = await showTimePicker(
      context: context,
      initialTime:
          _parseTime(_query.endTime) ??
          TimeOfDay(hour: (start.hour + 2) % 24, minute: start.minute),
      helpText: AppLocalizations.of(context).uiLatestFinish,
    );
    if (!mounted) return;
    setState(
      () => _query = _query.copyWith(
        startTime: _formatTime(start),
        endTime: end == null ? '' : _formatTime(end),
      ),
    );
  }

  void _clearWindow() =>
      setState(() => _query = _query.copyWith(startTime: '', endTime: ''));

  static TimeOfDay? _parseTime(String value) {
    final List<String> parts = value.split(':');
    if (parts.length != 2) return null;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// "HH:mm", which is the only shape the endpoint accepts.
  static String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  void _apply() {
    // A range that excludes nobody is sent as no range at all, so the backend
    // is not asked to filter on the bounds of its own data.
    final TaskerQuery applied = _isFullPriceRange
        ? _query.copyWith(clearPrice: true)
        : _query.copyWith(minPrice: _price.start, maxPrice: _price.end);
    Navigator.of(context).pop(applied);
  }

  @override
  Widget build(BuildContext context) => Container(
    // Tall but never full-bleed: the strip of the results left showing is what
    // makes this read as a filter over them rather than a new page.
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.9,
    ),
    decoration: BoxDecoration(
      color: AppColor.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Header(
            showReset: _query.isFiltered || !_isFullPriceRange,
            onReset: _reset,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BlockTitle(AppLocalizations.of(context).uiTaskCategory),
                    const SizedBox(height: 12),
                    if (widget.categories.isEmpty)
                      const ChipRowSkeleton()
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final category in widget.categories)
                            _Chip(
                              label: category.label,
                              selected:
                                  _query.serviceSlug == category.filterSlug,
                              onTap: () => _selectCategory(category),
                            ),
                        ],
                      ),
                    const SizedBox(height: 26),
                    _BlockTitle(
                      AppLocalizations.of(context).uiPricePerHour,
                      trailing: _isFullPriceRange
                          ? AppLocalizations.of(context).uiAnyPrice
                          : _priceLabel,
                    ),
                    const SizedBox(height: 6),
                    RangeSlider(
                      values: _price,
                      min: _floor,
                      max: _ceiling,
                      divisions: _priceDivisions,
                      activeColor: AppColor.brand,
                      inactiveColor: AppColor.fieldBorder,
                      onChanged: (values) => setState(() => _price = values),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          _Caption(_money(_floor)),
                          const Spacer(),
                          _Caption('${_money(_ceiling)}+'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _BlockTitle(AppLocalizations.of(context).uiAvailability),
                    const SizedBox(height: 12),
                    _AvailabilityPicker(
                      selected: _query.availability,
                      date: _query.date,
                      onSelect: _selectAvailability,
                    ),
                    if (_query.hasDateFilter) ...[
                      const SizedBox(height: 12),
                      _TimeWindowRow(
                        startTime: _query.startTime,
                        endTime: _query.endTime,
                        onPick: _pickWindow,
                        onClear: _clearWindow,
                      ),
                    ],
                    const SizedBox(height: 26),
                    _BlockTitle(AppLocalizations.of(context).uiRatings),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final rating in const [0.0, 3.5, 4.0, 4.5])
                          _Chip(
                            label: rating == 0 ? 'Any' : '$rating+',
                            icon: rating == 0 ? null : Icons.star_rounded,
                            selected: _query.minRating == rating,
                            onTap: () => setState(
                              () => _query = _query.copyWith(minRating: rating),
                            ),
                          ),
                      ],
                    ),
                    if (_query.hasRatingFilter) ...[
                      const SizedBox(height: 10),
                      _Note(AppLocalizations.of(context).uiRatingsNote),
                    ],
                    const SizedBox(height: 26),
                    _BlockTitle(
                      AppLocalizations.of(context).uiDistanceRadius,
                      trailing: AppLocalizations.of(context)
                          .uiKmAway('${_query.radiusKm}'),
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _query.radiusKm.toDouble().clamp(1, 50),
                      min: 1,
                      max: 50,
                      divisions: 49,
                      activeColor: AppColor.brand,
                      inactiveColor: AppColor.fieldBorder,
                      onChanged: (value) => setState(
                        () => _query = _query.copyWith(radiusKm: value.round()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: const [
                          _Caption('1 km'),
                          Spacer(),
                          _Caption('50 km'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          StickyActionBar(
            child: PrimaryButton(
              label: AppLocalizations.of(context).homeApplyFilters,
              height: 52,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.showReset, required this.onReset});

  final bool showReset;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: AppColor.primary),
        ),
        Expanded(
          child: Text(
            AppLocalizations.of(context).uiFilters,
            style: AppFonts.body(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.primary,
            ),
          ),
        ),
        // Only offered once there is something to undo.
        if (showReset)
          GestureDetector(
            onTap: onReset,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                'RESET',
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: AppColor.primary,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.title, {this.trailing});

  final String title;

  /// The block's current reading, printed in brand colour on the right the way
  /// the design pairs "Price per hour" with the chosen range.
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: AppFonts.body(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColor.textPrimary,
          ),
        ),
      ),
      if (trailing != null)
        Flexible(
          child: Text(
            trailing!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppFonts.body(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
    ],
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: AppFonts.body(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      color: AppColor.textSecondary,
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: softTint(AppColor.sand, radius: 10, alpha: 0.14),
    child: Text(
      message,
      style: AppFonts.body(
        fontSize: 11.5,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: AppColor.textSecondary,
      ),
    ),
  );
}

/// The three availability choices, each of which maps onto a `date` the
/// endpoint can actually be given.
class _AvailabilityPicker extends StatelessWidget {
  const _AvailabilityPicker({
    required this.selected,
    required this.date,
    required this.onSelect,
  });

  final AvailabilityChoice selected;
  final DateTime? date;
  final ValueChanged<AvailabilityChoice> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _AvailabilityTile(
          icon: Icons.all_inclusive_rounded,
          label: AppLocalizations.of(context).homeFlexible,
          selected: selected == AvailabilityChoice.flexible,
          onTap: () => onSelect(AvailabilityChoice.flexible),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _AvailabilityTile(
          icon: Icons.today_rounded,
          label: AppLocalizations.of(context).homeToday,
          selected: selected == AvailabilityChoice.today,
          onTap: () => onSelect(AvailabilityChoice.today),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _AvailabilityTile(
          icon: Icons.event_available_rounded,
          // Once a day is chosen the tile states it, so the filter is legible
          // without reopening the calendar.
          label: selected == AvailabilityChoice.pickDate && date != null
              ? TaskerAvailability.dayLabel(date!)
              : AppLocalizations.of(context).uiPickADate,
          selected: selected == AvailabilityChoice.pickDate,
          onTap: () => onSelect(AvailabilityChoice.pickDate),
        ),
      ),
    ],
  );
}

class _AvailabilityTile extends StatelessWidget {
  const _AvailabilityTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: selected
            ? AppColor.primary.withValues(alpha: 0.08)
            : AppColor.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.fieldBorder,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: selected ? AppColor.primary : AppColor.textSecondary,
          ),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected ? AppColor.primary : AppColor.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The optional `startTime` / `endTime` window under a chosen date.
class _TimeWindowRow extends StatelessWidget {
  const _TimeWindowRow({
    required this.startTime,
    required this.endTime,
    required this.onPick,
    required this.onClear,
  });

  final String startTime;
  final String endTime;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final bool set = startTime.isNotEmpty;
    final String label = !set
        ? AppLocalizations.of(context).uiAnyTimeThatDay
        : endTime.isEmpty
        ? AppLocalizations.of(context).uiFromTime(startTime)
        : '$startTime – $endTime';

    return GestureDetector(
      onTap: onPick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColor.fieldFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.fieldBorder),
        ),
        child: Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 18,
              color: AppColor.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
            if (set)
              GestureDetector(
                onTap: onClear,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColor.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A pill in the category or rating rows.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColor.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColor.brand : AppColor.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColor.primary : AppColor.fieldBorder,
          ),
          boxShadow: selected ? AppShadows.primary : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : AppColor.sand,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppFonts.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
