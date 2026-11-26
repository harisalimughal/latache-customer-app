import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/widgets/service_location_bar.dart';
import 'package:latache/Home/widgets/tasker_filter_sheet.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/core/sign_in_gate.dart';
import 'package:provider/provider.dart';

/// Opened from a service category on Home: everyone nearby who does that job.
/// Or, as [AvailableTaskersScreen.all] — "View All" on Home's Featured
/// Taskers — everyone nearby, whatever they do.
///
/// Backed by the shared [HomeViewModel]: `openCategory` / `openAllTaskers`
/// reset the results, so this screen needs no view model of its own. Either
/// way the list pages in as it is scrolled.
class AvailableTaskersScreen extends StatefulWidget {
  const AvailableTaskersScreen({
    super.key,
    required ServiceCategory this.category,
  });

  const AvailableTaskersScreen.all({super.key}) : category = null;

  /// Null for the whole directory.
  final ServiceCategory? category;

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
    _open();
  }

  void _open() {
    final ServiceCategory? category = widget.category;
    if (category == null) {
      _provider.openAllTaskers();
    } else {
      _provider.openCategory(category);
    }
  }

  @override
  void didUpdateWidget(covariant AvailableTaskersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Normally each category arrives on its own route with its own State, but
    // if this screen is rebuilt in place with a different category the results
    // behind it have to follow — otherwise it shows plumbers under a heading
    // that says electricians.
    if (oldWidget.category?.id != widget.category?.id) _open();
  }

  @override
  void dispose() {
    // A place picked here was for this search only.
    _provider.forgetResultsPlace();
    _provider.detach(this);
    super.dispose();
  }

  /// What a booking from here is for: the trade the user tapped on Home —
  /// also the `serviceSlug` these results were searched with — or, in the
  /// all-taskers directory, the tasker's own trade.
  String _serviceFor(Tasker tasker) =>
      _provider.serviceName.isEmpty ? tasker.profession : _provider.serviceName;

  /// Everything opens inside the current tab, so the nav bar stays on screen.
  void _openProfile(Tasker tasker) => pushScreen(
    context,
    withNavBar: true,
    screen: TaskerProfileScreen(
      tasker: tasker,
      serviceName: _serviceFor(tasker),
    ),
  );

  /// Booking is where a guest has to become a member; browsing the results is
  /// not.
  Future<void> _openBooking(Tasker tasker) async {
    if (!await SignInGate.require(
      context,
      reason: AppLocalizations.of(context).uiSignInToBookTasker,
    ))
      return;
    if (!mounted) return;
    pushScreen(
      context,
      withNavBar: true,
      screen: BookingScheduleScreen(
        tasker: tasker,
        serviceName: _serviceFor(tasker),
      ),
    );
  }

  /// A heart is stored against the account, so it needs one.
  Future<void> _toggleFavorite(HomeViewModel model, Tasker tasker) async {
    if (!await SignInGate.require(
      context,
      reason: AppLocalizations.of(context).uiSignInToSaveTaskers,
    ))
      return;
    await model.toggleFavorite(tasker);
  }

  /// How close to the end, in pixels, the next page is asked for — early
  /// enough that it has usually landed before the user reaches it.
  static const double _loadMoreThreshold = 400;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < _loadMoreThreshold) {
      // Guarded inside: a no-op while loading or when nothing is left.
      _provider.loadMoreTaskers();
    }
    return false;
  }

  /// Opens the filter sheet. It is available while the first page is still
  /// loading — every control maps onto a query parameter, so the user can
  /// narrow the search before seeing what came back.
  Future<void> _openFilters() async {
    final TaskerQuery? query = await TaskerFilterSheet.show(
      context,
      model: _provider,
    );
    if (query != null) _provider.applyQuery(query);
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(
            title: widget.category == null
                ? AppLocalizations.of(context).uiAllTaskers
                : AppLocalizations.of(context).uiAvailableTaskers,
          ),
          _FilterBar(
            selected: model.filter,
            onSelect: model.setFilter,
            filterLabel: model.hasActiveFilters
                ? AppLocalizations.of(context)
                      .uiFiltersCount(model.activeFilterCount)
                : AppLocalizations.of(context).uiMoreFilters,
            filtersActive: model.hasActiveFilters,
            onOpenFilters: _openFilters,
            onClearFilters: model.resetFilters,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshCategory,
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    MaxWidthBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Where the search is around, and a way to change it:
                          // a saved address, or a place found on the map.
                          const ServiceLocationBar(),
                          const SizedBox(height: 14),
                          Text(
                            model.categoryLoading &&
                                    model.categoryTaskers.isEmpty
                                ? AppLocalizations.of(context)
                                      .uiFindingTaskersNearYou
                                : model.resultLabel,
                            style: AppFonts.body(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColor.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // The search runs on the backend, so the wait is a real
                          // round trip: the page holds the shape of the cards
                          // that are coming rather than emptying out.
                          // The skeleton is for the first search only. A new
                          // filter keeps the results in place, faded, until
                          // the new ones arrive: the page never jumps.
                          if (model.categoryLoading &&
                              model.categoryTaskers.isEmpty)
                            const TaskerResultSkeleton()
                          else
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 220),
                              opacity: model.categoryLoading ? 0.45 : 1,
                              child: IgnorePointer(
                                ignoring: model.categoryLoading,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final tasker in model.categoryTaskers)
                                      _TaskerResultCard(
                                        tasker: tasker,
                                        onFavorite: () =>
                                            _toggleFavorite(model, tasker),
                                        onViewProfile: () =>
                                            _openProfile(tasker),
                                        onBookNow: () => _openBooking(tasker),
                                      ),
                                    if (model.categoryTaskers.isEmpty) ...[
                                      EmptyStateBox(
                                        icon: Icons.person_search_outlined,
                                        // Filters are the usual reason a nearby search
                                        // comes back empty, so the message names them
                                        // rather than leaving the user to guess.
                                        message: model.hasActiveFilters
                                            ? AppLocalizations.of(context)
                                                  .uiNoTaskersMatch
                                            : AppLocalizations.of(context)
                                                  .uiNoTaskersInAreaYet,
                                      ),
                                      if (model.hasActiveFilters)
                                        Center(
                                          child: TextButton(
                                            onPressed: model.resetFilters,
                                            child: Text(
                                              AppLocalizations.of(context)
                                                  .uiClearFilters,
                                              style: AppFonts.body(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: AppColor.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                    // Scrolling near the end fetches the next page by
                                    // itself; the button stays as the visible sign there
                                    // is more, and for anyone who stops short of it.
                                    if (model.hasMoreTaskers)
                                      _LoadMoreButton(
                                        loading: model.loadingMore,
                                        onTap: model.loadMoreTaskers,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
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
      bgColor: AppColor.toastSuccess,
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
    required this.filterLabel,
    required this.filtersActive,
    required this.onOpenFilters,
    required this.onClearFilters,
  });

  final TaskerFilter selected;
  final ValueChanged<TaskerFilter> onSelect;

  /// What the filter chip reads: "More Filters" until something is set, then
  /// how many filters are in force.
  final String filterLabel;
  final bool filtersActive;
  final VoidCallback onOpenFilters;

  /// Clears every filter straight from the chip, so undoing them does not mean
  /// reopening the sheet and hunting for Reset.
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) => GlassBar(
    edgeAtBottom: true,
    child: Padding(
      // The same space above the chips as below, so the row sits centred in
      // its band instead of against the line above it.
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (final filter in TaskerFilter.values) ...[
              _FilterChip(
                label: filter.localizedLabel(context),
                selected: filter == selected,
                onTap: () => onSelect(filter),
              ),
              const SizedBox(width: 10),
            ],
            _FilterChip(
              label: filterLabel,
              icon: Icons.tune_rounded,
              selected: filtersActive,
              onTap: onOpenFilters,
              onClear: filtersActive ? onClearFilters : null,
            ),
          ],
        ),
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
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    // Unselected chips are glass, not solid: a faint tint and a hairline, so
    // the row sits lightly on the header in both themes.
    final Color foreground = selected
        ? Colors.white
        : (dark ? Colors.white.withValues(alpha: 0.88) : AppColor.textPrimary);

    final Color restingFill = dark
        ? Colors.white.withValues(alpha: 0.07)
        : AppColor.surface.withValues(alpha: 0.72);
    const Duration speed = Duration(milliseconds: 220);

    // The chip keeps its size whether chosen or not (one font weight, one
    // padding), and the terracotta fades in on its own layer: changing the
    // filter never nudges the chips beside it.
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: speed,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: restingFill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: dark ? 0.18 : 0.35)
                : (dark
                      ? Colors.white.withValues(alpha: 0.14)
                      : AppColor.tanBorder.withValues(alpha: 0.7)),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.primary.withValues(alpha: selected ? 0.32 : 0),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                duration: speed,
                curve: Curves.easeOut,
                opacity: selected ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColor.primaryGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 9, onClear == null ? 18 : 8, 9),
              child: TweenAnimationBuilder<Color?>(
                duration: speed,
                tween: ColorTween(end: foreground),
                builder: (context, ink, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: ink),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: AppFonts.body(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                        color: ink,
                      ),
                    ),
                    if (onClear != null) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onClear,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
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
                padding: const EdgeInsetsDirectional.only(start: 4),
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
            style: AppFonts.body(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.textPrimary,
            ),
          ),
          if (tasker.showsEliteBadge) EliteBadge.of(tasker),
        ],
      ),
      const SizedBox(height: 3),
      Text(
        tasker.profession,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.body(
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
              Icon(Icons.star_rounded, size: 16, color: AppColor.sand),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  tasker.rating.toStringAsFixed(1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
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
                  style: AppFonts.body(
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
            label: AppLocalizations.of(context)
                .uiKmAway(tasker.distanceKm.toStringAsFixed(1)),
            iconSize: 14,
          ),
        ],
      ),
    ],
  );
}

/// Where the tasker works on the left, rate on the right — the two facts that
/// decide whether the user reads any further down the card.
///
/// `GET /api/taskers` does not carry a next-free-slot, so the card states the
/// area it does know instead of inventing an availability; the real calendar
/// is fetched per tasker on the booking step.
class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) {
    final bool hasSlot = tasker.availability.isNotEmpty;
    final String place = tasker.location.displayName;
    final String value = hasSlot
        ? tasker.availability
        : (place.isEmpty ? AppLocalizations.of(context).uiOnRequest : place);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasSlot
                    ? AppLocalizations.of(context).uiAvailableWord
                    : AppLocalizations.of(context).uiWorksIn,
                style: AppFonts.body(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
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
        HourlyRate(label: tasker.rateLabel, size: 26),
      ],
    );
  }
}

/// Pulls the next page of results in under the ones already on screen.
class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Center(
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: GlassContainer(
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColor.primary, width: 1.2),
          ),
          child: loading
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: AppSpinner(color: AppColor.primary),
                )
              : Text(
                  AppLocalizations.of(context).uiShowMoreTaskers,
                  style: AppFonts.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
        ),
      ),
    ),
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
      final bool stacked =
          constraints.maxWidth < 260 * clampedTextScale(context);
      final Widget outlined = _ActionButton(
        label: AppLocalizations.of(context).homeViewProfile,
        onTap: onViewProfile,
        filled: false,
      );
      final Widget filled = _ActionButton(
        label: AppLocalizations.of(context).homeBookNow,
        onTap: onBookNow,
        filled: true,
      );

      if (stacked) {
        return Column(children: [outlined, const SizedBox(height: 10), filled]);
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
        color: filled ? AppColor.brand : AppColor.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primary, width: 1.3),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.body(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : AppColor.primary,
        ),
      ),
    ),
  );
}
