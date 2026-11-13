import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/saved_booking_draft.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/core/booking_draft_store.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/available_taskers_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view/saved_taskers_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/widgets/saved_tasker_widgets.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/dashboard_header.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';

/// First tab of the dashboard: greeting header with the wallet balance, a
/// service search, the category grid and the featured taskers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> implements HomeScreenView {
  final TextEditingController _searchController = TextEditingController();
  late HomeViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.bootHome();
    // Idempotent, and the dashboard shell normally gets there first. It is
    // repeated here so a header shown outside the shell still fetches what it
    // is waiting on, rather than shimmering forever. A no-op for a guest —
    // [HomeViewModel.readsAccount] is what decides that, not this call site.
    _provider.bootOverview();
    // The booking left unfinished, if any, for the "Continue" card.
    BookingDraftStore.shared.load();
  }

  @override
  void dispose() {
    _provider.detach(this);
    _searchController.dispose();
    super.dispose();
  }

  /// A category is the entry point of the booking flow, and it opens straight
  /// onto the people who do that work: `GET /api/taskers?serviceSlug=…` is the
  /// question the tap is actually asking.
  void _openCategory(ServiceCategory category) => pushScreen(
    context,
    withNavBar: true,
    screen: AvailableTaskersScreen(category: category),
  );

  /// Changing the location here changes it everywhere — this is the app-wide
  /// default. Per-booking overrides happen on the schedule screen instead.
  Future<void> _changeLocation() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null) return;
    await _provider.setLocation(picked);
    showSuccess(
      AppLocalizations.of(context).uiShowingTaskersNear(picked.label),
    );
  }

  void _openTasker(Tasker tasker) => pushScreen(
    context,
    withNavBar: true,
    screen: TaskerProfileScreen(tasker: tasker, serviceName: tasker.profession),
  );

  /// Home shows a handful; this is everyone, paged in as it is scrolled,
  /// with the same sort chips and filters as a category.
  void _openAllTaskers() => pushScreen(
    context,
    withNavBar: true,
    screen: const AvailableTaskersScreen.all(),
  );

  /// Reopens the unfinished booking on its first step, choices filled in.
  void _resumeBooking(SavedBookingDraft draft) => pushScreen(
    context,
    withNavBar: true,
    screen: BookingScheduleScreen.resume(draft),
  );

  void _openSavedTaskers() =>
      pushScreen(context, withNavBar: true, screen: const SavedTaskersScreen());

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();
    // The wallet owns the balance, so a top-up on the Wallet tab shows here
    // without the two screens having to agree on a number separately.
    final WalletViewModel wallet = context.watch<WalletViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.page,
      body: GlassPage(child: RefreshIndicator(
        color: AppColor.primary,
        onRefresh: model.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          // Scrolling the results away from the search box puts the keyboard
          // away too, rather than leaving it over half the list.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            DashboardHeader(
              userName: model.userName,
              subtitle: text.uiTrailToday,
              loading: model.overviewLoading,
              // No count passed: the bell reads the live unread total itself.
              children: [
                // A guest has no wallet, so there is no balance to show —
                // and a zero here would read as an account with no money
                // rather than no account.
                if (!context.watch<SessionViewModel>().isMember)
                  const SizedBox.shrink()
                // The balance holds its shape until the dashboard states it,
                // rather than printing the wallet's local stand-in as though
                // it were this account's money.
                else if (model.overviewLoading)
                  const BalanceCardSkeleton(trailing: true)
                else
                  BalanceCard(
                    balance: model.walletBalance ?? wallet.balance,
                    label: model.walletBalanceLabel,
                    // The Wallet tab owns the balance detail, so "View" hands
                    // off there instead of pushing another screen inside Home.
                    trailing: _ViewBalanceLink(
                      onTap: () => model.goToTab(_walletTabIndex),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchField(
                      controller: _searchController,
                      onChanged: model.setSearchQuery,
                    ),
                    const SizedBox(height: 28),
                    // A booking left before sending, to pick up again. Not
                    // while searching: it is not a search result.
                    if (model.searchQuery.isEmpty)
                      ListenableBuilder(
                        listenable: BookingDraftStore.shared,
                        builder: (context, _) {
                          final SavedBookingDraft? draft =
                              BookingDraftStore.shared.draft;
                          if (draft == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 28),
                            child: _DraftCard(
                              draft: draft,
                              onResume: () => _resumeBooking(draft),
                              onDiscard: BookingDraftStore.shared.clear,
                            ),
                          );
                        },
                      ),
                    // While the two endpoints are in flight the page holds the
                    // shape of what is coming rather than collapsing to a
                    // spinner, so nothing jumps when the data lands.
                    if (model.loading) ...[
                      SectionHeading(
                        serif: true,
                        title: text.homeServiceCategories,
                        subtitle: text.homePickTrade,
                      ),
                      const SizedBox(height: 16),
                      const CategoryGridSkeleton(),
                      const SizedBox(height: 28),
                      SectionHeading(
                        serif: true,
                        title: text.homeNearbyTaskers,
                        subtitle: text.homeNearbyClosest,
                      ),
                      const SizedBox(height: 16),
                      const FeaturedTaskerSkeleton(),
                    ] else ...[
                      if (model.categories.isNotEmpty) ...[
                        SectionHeading(
                          serif: true,
                          title: text.homeServiceCategories,
                          subtitle: AppLocalizations.of(context).homePickTrade,
                        ),
                        const SizedBox(height: 16),
                        _CategoryGrid(
                          categories: model.categories,
                          onTap: _openCategory,
                        ),
                        const SizedBox(height: 28),
                      ],
                      // The shortcut past the categories for someone who
                      // already knows who they want. Members only, and only
                      // once they have saved someone — an empty rail would be
                      // an advert for a feature, not a shortcut. Hidden while
                      // searching, since it is not a search result.
                      if (context.watch<SessionViewModel>().isMember &&
                          model.searchQuery.isEmpty &&
                          model.savedTaskersPreview.isNotEmpty) ...[
                        SavedTaskersRail(
                          taskers: model.savedTaskersPreview,
                          total: model.savedTaskerCount,
                          onOpen: _openTasker,
                          onSeeAll: _openSavedTaskers,
                        ),
                        const SizedBox(height: 28),
                      ],
                      // Shown even when a chip finds nobody, so the chips
                      // stay to switch back; while searching, only when the
                      // search matched someone.
                      if (model.searchQuery.isEmpty ||
                          model.taskers.isNotEmpty) ...[
                        SectionHeading(
                          serif: true,
                          title: text.homeNearbyTaskers,
                          subtitle: switch (model.homeFilter) {
                            TaskerFilter.nearest => text.homeNearbyClosest,
                            TaskerFilter.topRated => text.homeNearbyTopRated,
                            TaskerFilter.eliteOnly => text.homeNearbyElite,
                          },
                          trailing: model.taskers.isEmpty
                              ? null
                              : GestureDetector(
                                  onTap: _openAllTaskers,
                                  child: GhostPill(label: text.homeViewAll),
                                ),
                        ),
                        const SizedBox(height: 12),
                        _NearbyFilters(
                          selected: model.homeFilter,
                          onSelect: model.setHomeFilter,
                        ),
                        const SizedBox(height: 14),
                        if (model.homeTaskersLoading)
                          const FeaturedTaskerSkeleton(count: 2)
                        else if (model.taskers.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              model.homeFilter == TaskerFilter.eliteOnly
                                  ? text.homeNoNearbyElite
                                  : text.homeNoNearbyTaskers,
                              textAlign: TextAlign.center,
                              style: AppFonts.body(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          )
                        else
                          for (final tasker in model.taskers)
                            _TaskerCard(
                              tasker: tasker,
                              onTap: () => _openTasker(tasker),
                            ),
                      ],
                      // Nearby Taskers says for itself when nobody is near;
                      // this is for a search that matched nothing at all.
                      if (!model.hasResults && model.searchQuery.isNotEmpty)
                        EmptyStateBox(
                          icon: Icons.search_off_rounded,
                          message: model.searchQuery.isEmpty
                              ? AppLocalizations.of(context).uiNothingHereYet
                              : AppLocalizations.of(context)
                                    .uiNothingMatchesQuery(model.searchQuery),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      )),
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

/// Position of the Wallet tab in the dashboard's nav bar.
const int _walletTabIndex = 3;

/// The hand-off from the balance card into the Wallet tab.
class _ViewBalanceLink extends StatelessWidget {
  const _ViewBalanceLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 8, 8, 8),
      decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context).tasksView,
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColor.primary,
          ),
        ],
      ),
    ),
  );
}

/// Search input, lifted off the page on the same warm shadow as the cards so
/// it reads as the first control rather than part of the background.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      boxShadow: AppShadows.card,
    ),
    child: AppTextField(
      controller: controller,
      hintText: AppLocalizations.of(context).homeWhatService,
      icon: Icons.search_rounded,
      fillColor: AppColor.surface,
      borderColor: kCardBorder,
      borderRadius: 28,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
    ),
  );
}

/// A tappable card that dips slightly under the finger and is announced as a
/// button. The cards paint their own white surface, so a Material ripple would
/// be hidden underneath it; the press is shown by scale instead.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.child,
    required this.onTap,
    required this.label,
  });

  final Widget child;
  final VoidCallback onTap;
  final String label;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    excludeSemantics: true,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    ),
  );
}

final List<LinearGradient> _discGradients = [
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColor.brand, AppColor.primaryLight],
  ),
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC98A3E), AppColor.sand],
  ),
  LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColor.brandDeep, AppColor.brand],
  ),
];

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onTap});

  final List<ServiceCategory> categories;
  final ValueChanged<ServiceCategory> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Three columns on a phone, more once there is room, and a fixed tile
      // height derived from the text size so a wrapped two-line label ("General
      // Repair") never overflows its tile.
      final double labelHeight = clampedTextScale(context) * 11.5 * 2.6;
      return GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridColumnsFor(constraints.maxWidth),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 72 + labelHeight,
        ),
        itemBuilder: (context, index) {
          final ServiceCategory category = categories[index];
          return _Pressable(
            label: category.label,
            onTap: () => onTap(category),
            child: SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              radius: 22,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Each icon sits on a filled disc, and the discs cycle
                  // through terracotta, gold and brown so the grid reads as a
                  // set of jewel-toned stamps rather than identical chips.
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _discGradients[index % _discGradients.length],
                      boxShadow: [
                        BoxShadow(
                          color: _discGradients[index % _discGradients.length]
                              .colors
                              .first
                              .withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(category.icon, size: 20, color: Colors.white),
                  ),
                  const SizedBox(height: 9),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      category.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppFonts.body(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _TaskerCard extends StatelessWidget {
  const _TaskerCard({required this.tasker, required this.onTap});

  final Tasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Pressable(
    label: '${tasker.name}, ${tasker.profession}',
    onTap: onTap,
    child: SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      radius: 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TaskerAvatar.of(tasker, size: 58),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A Wrap rather than a Row: at large text sizes the card's
                // text column gets narrow, and the Elite badge drops onto its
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
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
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
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _TaskerStats(tasker: tasker),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RatePill(label: tasker.rateLabel),
        ],
      ),
    ),
  );
}

/// The hourly rate, boxed so the eye can find the price on every row at the
/// same spot instead of hunting for it in the text.
class _RatePill extends StatelessWidget {
  const _RatePill({required this.label});

  /// Pre-formatted by the tasker in the currency its page was priced in, so a
  /// non-dollar market is not printed with a dollar sign.
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.circular(14),
      boxShadow: AppShadows.primary,
    ),
    child: Column(
      children: [
        Text(
          label,
          maxLines: 1,
          style: AppFonts.body(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: -0.3,
            color: Colors.white,
          ),
        ),
        Text(
          AppLocalizations.of(context).uiPerHour,
          maxLines: 1,
          style: AppFonts.body(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    ),
  );
}

class _TaskerStats extends StatelessWidget {
  const _TaskerStats({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      MetaChip(
        icon: Icons.star_rounded,
        label: tasker.rating.toStringAsFixed(1),
        color: AppColor.pending,
        background: AppColor.sand.withValues(alpha: 0.16),
        bold: true,
      ),
      MetaChip(
        icon: Icons.work_history_outlined,
        label: AppLocalizations.of(context).uiJobsCount(tasker.jobsDone),
      ),
      MetaChip(
        icon: Icons.place_outlined,
        label: AppLocalizations.of(context)
            .uiKmAway(tasker.distanceKm.toStringAsFixed(1)),
      ),
    ],
  );
}

/// Nearest / Top Rated / Elite Only above Nearby Taskers — the same three
/// chips as the full tasker list, so "View All" opens on the one picked here.
class _NearbyFilters extends StatelessWidget {
  const _NearbyFilters({required this.selected, required this.onSelect});

  final TaskerFilter selected;
  final ValueChanged<TaskerFilter> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final TaskerFilter filter in TaskerFilter.values) ...[
          _NearbyChip(
            label: filter.localizedLabel(context),
            icon: switch (filter) {
              TaskerFilter.nearest => Icons.near_me_rounded,
              TaskerFilter.topRated => Icons.star_rounded,
              TaskerFilter.eliteOnly => Icons.workspace_premium_rounded,
            },
            selected: filter == selected,
            onTap: () => onSelect(filter),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );
}

class _NearbyChip extends StatelessWidget {
  const _NearbyChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColor.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColor.brand : AppColor.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColor.primary : AppColor.fieldBorder,
            ),
            boxShadow: selected ? AppShadows.primary : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColor.sand,
              ),
              const SizedBox(width: 6),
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
      ),
    );
  }
}

/// "Continue your booking": the tasker, the service and the day and time
/// chosen so far, with Resume and a discard cross.
class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.draft,
    required this.onResume,
    required this.onDiscard,
  });

  final SavedBookingDraft draft;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final DateTime? day = draft.upcomingDate;
    final String when = day == null
        ? text.homeDraftNoTime
        : [
            DateFormat.MMMEd(text.localeName).format(day),
            if (draft.timeLabel.isNotEmpty) draft.timeLabel,
          ].join(' · ');
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      radius: 20,
      child: Row(
        children: [
          TaskerAvatar.of(draft.tasker, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.homeDraftTitle,
                  style: AppFonts.body(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: AppColor.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    draft.tasker.name,
                    if (draft.serviceName.isNotEmpty) draft.serviceName,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  when,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onResume,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: AppColor.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                text.homeDraftResume,
                style: AppFonts.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onDiscard,
            tooltip: text.homeDraftDiscard,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 20,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
