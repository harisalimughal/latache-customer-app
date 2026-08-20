import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';

/// The sheet behind "More Filters" on the Available Taskers screen.
///
/// Today it holds one control — the hourly budget — because that is the filter
/// the price on every result card invites. The slider works in whole dollars
/// between the cheapest and dearest tasker actually in the results, so every
/// position on it is a real answer rather than an arbitrary range.
class TaskerFilterSheet extends StatefulWidget {
  const TaskerFilterSheet({
    super.key,
    required this.floor,
    required this.ceiling,
    required this.initialRate,
    required this.matchCount,
    required this.totalCount,
  });

  final double floor;
  final double ceiling;

  /// Where the slider starts — the budget already in force, or the top of the
  /// range when none is set.
  final double initialRate;

  /// How many taskers a candidate budget would leave. Called as the slider
  /// moves so the user sees what a tighter budget costs them.
  final int Function(double rate) matchCount;

  /// The unfiltered total, for the "3 of 4" reading.
  final int totalCount;

  /// Returns the chosen budget, or null if the user backed out without
  /// applying. A value equal to [ceiling] means "no budget" — the view model
  /// treats a cap that excludes nobody as no filter at all.
  static Future<double?> show(
    BuildContext context, {
    required HomeViewModel model,
  }) => showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskerFilterSheet(
      floor: model.rateFloor,
      ceiling: model.rateCeiling,
      initialRate: model.maxRate,
      matchCount: model.countWithinRate,
      totalCount: model.categoryTaskerCount,
    ),
  );

  @override
  State<TaskerFilterSheet> createState() => _TaskerFilterSheetState();
}

class _TaskerFilterSheetState extends State<TaskerFilterSheet> {
  late double _rate = widget.initialRate.clamp(widget.floor, widget.ceiling);

  /// One stop per dollar, so the slider lands on round numbers people think
  /// in. Capped so a wide range does not turn into a thousand invisible steps.
  int get _divisions =>
      (widget.ceiling - widget.floor).round().clamp(1, 100);

  bool get _isFullRange => _rate >= widget.ceiling;

  int get _matches => widget.matchCount(_rate);

  void _reset() => setState(() => _rate = widget.ceiling);

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: MaxWidthBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filters',
                      style: GoogleFonts.manrope(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                  // Only offered once there is something to undo.
                  if (!_isFullRange)
                    GestureDetector(
                      onTap: _reset,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          'Reset',
                          style: GoogleFonts.manrope(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColor.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'YOUR BUDGET',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _BudgetReading(rate: _rate, showingAll: _isFullRange),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColor.primary,
                  inactiveTrackColor: AppColor.fieldBorder,
                  thumbColor: AppColor.primary,
                  overlayColor: AppColor.primary.withValues(alpha: 0.12),
                  valueIndicatorColor: AppColor.primary,
                  trackHeight: 4,
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: Slider(
                  value: _rate,
                  min: widget.floor,
                  max: widget.ceiling,
                  divisions: _divisions,
                  onChanged: (value) => setState(() => _rate = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    _RangeEnd(label: HomeViewModel.rateLabel(widget.floor)),
                    const Spacer(),
                    _RangeEnd(label: HomeViewModel.rateLabel(widget.ceiling)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _MatchLine(matches: _matches, total: widget.totalCount),
              const SizedBox(height: 20),
              PrimaryButton(
                label: _matches == 0 ? 'No taskers in range' : 'Show $_matches',
                height: 52,
                // A budget nobody meets is not worth applying — it would empty
                // the list and leave the user to work out why.
                onPressed: _matches == 0
                    ? null
                    : () => Navigator.of(context).pop(_rate),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The chosen budget, read back in plain words above the slider.
class _BudgetReading extends StatelessWidget {
  const _BudgetReading({required this.rate, required this.showingAll});

  final double rate;

  /// At the top of the range the cap excludes nobody, and saying "up to $45"
  /// would imply a filter the user does not have.
  final bool showingAll;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            showingAll ? 'Any rate' : HomeViewModel.rateLabel(rate),
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -0.8,
              color: AppColor.primary,
            ),
          ),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        showingAll ? '· showing everyone' : 'per hour or less',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColor.textSecondary,
        ),
      ),
    ],
  );
}

class _RangeEnd extends StatelessWidget {
  const _RangeEnd({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: GoogleFonts.manrope(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      color: AppColor.textSecondary,
    ),
  );
}

/// How many taskers survive the current budget, updated as the slider moves.
class _MatchLine extends StatelessWidget {
  const _MatchLine({required this.matches, required this.total});

  final int matches;
  final int total;

  @override
  Widget build(BuildContext context) {
    final bool none = matches == 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: none
            ? AppColor.danger.withValues(alpha: 0.07)
            : AppColor.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            none ? Icons.error_outline_rounded : Icons.people_alt_outlined,
            size: 17,
            color: none ? AppColor.danger : AppColor.primary,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              none
                  ? 'Nobody in these results works at that rate'
                  : '$matches of $total tasker${total == 1 ? '' : 's'} match',
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: none ? AppColor.danger : AppColor.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
