import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/saved_tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/sign_in_gate.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// The taskers the customer has hearted — `GET /api/favorites/taskers`.
///
/// Reached from Profile → Saved Taskers and from "See All" on the Home rail.
/// Opens on the list Home already loaded, if any, and re-reads it at once, so
/// the screen is never blank while it catches up. Scrolling to the end pages
/// in the rest.
class SavedTaskersScreen extends StatefulWidget {
  const SavedTaskersScreen({super.key});

  @override
  State<SavedTaskersScreen> createState() => _SavedTaskersScreenState();
}

class _SavedTaskersScreenState extends State<SavedTaskersScreen>
    implements HomeScreenView {
  late HomeViewModel _provider;

  /// How close to the end of the list, in pixels, the next page is asked for
  /// — early enough that it has usually landed before the user gets there.
  static const double _loadMoreThreshold = 400;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Every open reads afresh, which is also what finally drops the rows
    // unhearted last time. After the frame, since it notifies.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _provider.refreshSavedTaskers(),
    );
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  void _open(Tasker tasker) => pushScreen(
    context,
    withNavBar: true,
    screen: TaskerProfileScreen(tasker: tasker, serviceName: tasker.profession),
  );

  /// Straight to the schedule, for the trade the tasker is known for — the
  /// profile is one tap further for anyone who wants to pick another.
  Future<void> _book(Tasker tasker) async {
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
        serviceName: tasker.profession,
      ),
    );
  }

  Future<void> _toggle(Tasker tasker) async {
    if (!await SignInGate.require(
      context,
      reason: AppLocalizations.of(context).uiSignInToSaveTaskers,
    ))
      return;
    await _provider.toggleFavorite(tasker);
  }

  /// The empty state's way out: back to Home, where the taskers are.
  void _findTaskers() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _provider.goToTab(0);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < _loadMoreThreshold) {
      // Guarded inside: a no-op while a page is in flight or none is left.
      _provider.loadMoreSavedTaskers();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();
    final List<Tasker> taskers = model.savedTaskers;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).homeSavedTaskers),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshSavedTaskers,
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  // Pullable even when the list is short or empty, so the
                  // error and empty states can be refreshed the same way.
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    MaxWidthBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (taskers.isEmpty &&
                              (!model.savedLoaded || model.savedLoading))
                            const SavedTaskerSkeleton()
                          else if (taskers.isEmpty && model.savedFailed)
                            _LoadFailed(onRetry: model.refreshSavedTaskers)
                          else if (taskers.isEmpty)
                            _NoneSaved(onFindTaskers: _findTaskers)
                          else ...[
                            _Summary(count: model.savedTaskerCount),
                            const SizedBox(height: 16),
                            for (final Tasker tasker in taskers)
                              SavedTaskerCard(
                                key: ValueKey(tasker.id),
                                tasker: tasker,
                                onOpen: () => _open(tasker),
                                onBook: () => _book(tasker),
                                onToggleSaved: () => _toggle(tasker),
                              ),
                            if (model.savedLoadingMore)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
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

/// The line above the list: how many, and what the list is for.
class _Summary extends StatelessWidget {
  const _Summary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const IconBadge(
        icon: Icons.favorite_rounded,
        size: 40,
        iconSize: 19,
        radius: 13,
        solid: true,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).uiFavouriteTaskerCount(count),
              style: AppFonts.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              AppLocalizations.of(context).uiTrustedPeople,
              style: AppFonts.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColor.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Nothing saved yet. Says what the list is for and how to fill it, and
/// offers the way to go and do that — rather than a bare "No results".
class _NoneSaved extends StatelessWidget {
  const _NoneSaved({required this.onFindTaskers});

  final VoidCallback onFindTaskers;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 36),
    child: SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            height: 96,
            width: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColor.sand.withValues(alpha: 0.30),
                  AppColor.primary.withValues(alpha: 0.14),
                ],
              ),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 42,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context).uiNoSavedTaskers,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              AppLocalizations.of(context).uiSavedTaskersHint,
              textAlign: TextAlign.center,
              style: AppFonts.body(
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: AppLocalizations.of(context).homeFindTasker,
            icon: Icons.search_rounded,
            onPressed: onFindTaskers,
          ),
        ],
      ),
    ),
  );
}

/// The first read failed, so there is nothing to show — says so, and offers
/// the retry that pull-to-refresh also gives.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      EmptyStateBox(
        icon: Icons.cloud_off_rounded,
        message: AppLocalizations.of(context).uiCouldNotLoadSavedTaskers,
      ),
      OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 18),
        label: Text(
          AppLocalizations.of(context).uiTryAgain,
          style: AppFonts.body(fontWeight: FontWeight.w800),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColor.primary,
          side: const BorderSide(color: AppColor.primary, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ],
  );
}
