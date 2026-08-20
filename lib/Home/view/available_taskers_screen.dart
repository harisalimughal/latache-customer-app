import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_filter_sheet.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Opened from a service category on Home: everyone nearby who does that job.
///
/// Backed by the shared [HomeViewModel]: `openCategory` resets the results to
/// the tapped category, so this screen needs no view model of its own.
class AvailableTaskersScreen extends StatefulWidget {
  const AvailableTaskersScreen({super.key, required this.category});

  final ServiceCategory category;

  @override
  State<AvailableTaskersScreen> createState() => _AvailableTaskersScreenState();
}

class _AvailableTaskersScreenState extends State<AvailableTaskersScreen>
    implements HomeScreenView {
  late HomeViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.openCategory(widget.category);
  }

  @override
  void didUpdateWidget(covariant AvailableTaskersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Normally each category arrives on its own route with its own State, but
    // if this screen is rebuilt in place with a different category the results
    // behind it have to follow — otherwise it shows plumbers under a heading
    // that says electricians.
    if (oldWidget.category.id != widget.category.id) {
      _provider.openCategory(widget.category);
    }
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Everything opens inside the current tab, so the nav bar stays on screen.
  void _openProfile(Tasker tasker) => pushScreen(
    context,
    withNavBar: true,
    screen: TaskerProfileScreen(
      tasker: tasker,
      serviceName: widget.category.label,
    ),
  );

  void _openBooking(Tasker tasker) => pushScreen(
    context,
    withNavBar: true,
    screen: BookingScheduleScreen(
      tasker: tasker,
      serviceName: widget.category.label,
    ),
  );

  /// Opens the budget filter. Nothing to filter by until the results are in
  /// and they actually differ in price, so the chip says so rather than
  /// opening a sheet with a dead slider.
  Future<void> _openFilters() async {
    if (!_provider.canFilterByRate) {
      showError(
        _provider.categoryLoading
            ? 'Still finding taskers near you'
            : 'These taskers all charge the same rate',
      );
      return;
    }
    final double? rate = await TaskerFilterSheet.show(
      context,
      model: _provider,
    );
    if (rate != null) _provider.setMaxRate(rate);
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          const BrandTopBar(title: 'Available Taskers'),
          _FilterBar(
            selected: model.filter,
            onSelect: model.setFilter,
            rateLabel: model.hasRateFilter
                ? model.rateFilterLabel
                : 'More Filters',
            rateActive: model.hasRateFilter,
            onOpenFilters: _openFilters,
            onClearRate: model.clearRateFilter,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshCategory,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          model.categoryLoading
                              ? 'Finding taskers near you…'
                              : model.resultLabel,
                          style: GoogleFonts.manrope(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (final tasker in model.categoryTaskers)
                          _TaskerResultCard(
                            tasker: tasker,
                            onFavorite: () => model.toggleFavorite(tasker),
                            onViewProfile: () => _openProfile(tasker),
                            onBookNow: () => _openBooking(tasker),
                          ),
                        if (!model.categoryLoading &&
                            model.categoryTaskers.isEmpty) ...[
                          EmptyStateBox(
                            icon: Icons.person_search_outlined,
                            // A budget can empty the list in combination with
                            // a chip even though it matched on its own, so the
                            // message names the likely cause.
                            message: model.hasRateFilter
                                ? 'No taskers under '
                                      '${HomeViewModel.rateLabel(model.maxRate)}/hr '
                                      'match this filter.'
                                : 'No taskers match this filter yet.',
                          ),
                          if (model.hasRateFilter)
                            Center(
                              child: TextButton(
                                onPressed: model.clearRateFilter,
                                child: Text(
                                  'Clear budget',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.primary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ],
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

/// The sort chips, and the budget filter that closes the row. They scroll
/// horizontally so the row never wraps or squeezes on a narrow phone.
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.onSelect,
    required this.rateLabel,
    required this.rateActive,
    required this.onOpenFilters,
    required this.onClearRate,
  });

  final TaskerFilter selected;
  final ValueChanged<TaskerFilter> onSelect;

  /// What the budget chip reads: "More Filters" until one is set, then the cap.
  final String rateLabel;
  final bool rateActive;
  final VoidCallback onOpenFilters;

  /// Clears the budget straight from the chip, so undoing it does not mean
  /// reopening the sheet and hunting for Reset.
  final VoidCallback onClearRate;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Colors.white,
    padding: const EdgeInsets.only(bottom: 16),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final filter in TaskerFilter.values) ...[
            _FilterChip(
              label: filter.label,
              selected: filter == selected,
              onTap: () => onSelect(filter),
            ),
            const SizedBox(width: 10),
          ],
          _FilterChip(
            label: rateLabel,
            icon: Icons.tune_rounded,
            selected: rateActive,
            onTap: onOpenFilters,
            onClear: rateActive ? onClearRate : null,
          ),
        ],
      ),
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.onClear,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  /// When given, the chip grows a dismiss cross that clears it in one tap.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColor.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.fromLTRB(20, 11, onClear == null ? 20 : 10, 11),
        decoration: BoxDecoration(
          color: selected ? AppColor.primary : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColor.primary : AppColor.fieldBorder,
          ),
          boxShadow: selected ? AppShadows.primary : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onClear,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, size: 15, color: foreground),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One result: identity, availability, rate, the first few skills and the two
/// actions.
class _TaskerResultCard extends StatelessWidget {
  const _TaskerResultCard({
    required this.tasker,
    required this.onFavorite,
    required this.onViewProfile,
    required this.onBookNow,
  });

  final Tasker tasker;
  final VoidCallback onFavorite;
  final VoidCallback onViewProfile;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) => SoftCard(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaskerAvatar.of(tasker, size: 58, circle: true),
            const SizedBox(width: 12),
            Expanded(child: _Identity(tasker: tasker)),
            GestureDetector(
              onTap: onFavorite,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  tasker.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 22,
                  color: AppColor.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _AvailabilityRow(tasker: tasker),
        if (tasker.skills.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in tasker.skills.take(3)) SkillTag(label: skill),
            ],
          ),
        ],
        const SizedBox(height: 14),
        _CardActions(onViewProfile: onViewProfile, onBookNow: onBookNow),
      ],
    ),
  );
}

class _Identity extends StatelessWidget {
  const _Identity({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // A Wrap rather than a Row: at large text sizes the badge drops onto its
      // own line instead of being pushed off the card.
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            tasker.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.textPrimary,
            ),
          ),
          if (tasker.isElite) const EliteBadge(),
        ],
      ),
      const SizedBox(height: 3),
      Text(
        tasker.profession,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColor.textSecondary,
        ),
      ),
      const SizedBox(height: 7),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // The rating and its review count travel together, so they sit in
          // one Row that the Wrap moves as a unit. Both labels are Flexible:
          // at large text sizes the row is capped by the Wrap's width and
          // would otherwise overflow rather than shrink.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, size: 16, color: AppColor.sand),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  tasker.rating.toStringAsFixed(1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '(${tasker.reviewCount})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          MetaChip(
            icon: Icons.place_outlined,
            label: '${tasker.distanceKm.toStringAsFixed(1)} km',
            iconSize: 14,
          ),
        ],
      ),
    ],
  );
}

/// Next free slot on the left, rate on the right — the two facts that decide
/// whether the user reads any further down the card.
class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available',
              style: GoogleFonts.manrope(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tasker.availability.isEmpty ? 'On request' : tasker.availability,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: AppColor.textPrimary,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      HourlyRate(rate: tasker.hourlyRate, size: 26),
    ],
  );
}

/// The two CTAs. They sit in a [LayoutBuilder] so that when the text scale
/// pushes the labels past the row's width they stack instead of clipping.
class _CardActions extends StatelessWidget {
  const _CardActions({required this.onViewProfile, required this.onBookNow});

  final VoidCallback onViewProfile;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final bool stacked = constraints.maxWidth < 260 * clampedTextScale(context);
      final Widget outlined = _ActionButton(
        label: 'View Profile',
        onTap: onViewProfile,
        filled: false,
      );
      final Widget filled = _ActionButton(
        label: 'Book Now',
        onTap: onBookNow,
        filled: true,
      );

      if (stacked) {
        return Column(
          children: [outlined, const SizedBox(height: 10), filled],
        );
      }
      return Row(
        children: [
          Expanded(child: outlined),
          const SizedBox(width: 12),
          Expanded(child: filled),
        ],
      );
    },
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
    required this.filled,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 46,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: filled ? AppColor.primary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primary, width: 1.3),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : AppColor.primary,
        ),
      ),
    ),
  );
}
