import 'package:latache/Utils/app_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/view/hired_tasker_screen.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Tasker/model/task_stats.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/Tasker/widgets/task_skeletons.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Deep terracotta behind the "Next Task Reminder" card, so the one thing that
/// needs attention is the darkest block on the cream page.
const Color _reminderTop = Color(0xFF7A331F);
const Color _reminderBottom = Color(0xFFA44A2C);

/// Position of the Wallet tab in the dashboard's nav bar.
const int _walletTabIndex = 3;

/// Second tab of the dashboard: booking stats, the next task reminder, the
/// booked / history / reviews segments and the previously-hired taskers.
class TaskerScreen extends StatefulWidget {
  const TaskerScreen({super.key});

  @override
  State<TaskerScreen> createState() => _TaskerScreenState();
}

class _TaskerScreenState extends State<TaskerScreen> implements TaskerView {
  late TaskerViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(taskerView: this);
    // The header here waits on the dashboard overview too. Idempotent — the
    // shell normally gets there first — so this only matters when the tab is
    // shown outside it.
    context.read<HomeViewModel>().bootOverview();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Opens the thread for the reminder's booking, the same one the Messages
  /// tab and the booking sheet show.
  ///
  /// Chat is kept per tasker, not per booking, so this opens everything the
  /// customer has said to them. Seeded from the booking's counterparty so the
  /// header names the tasker on the first frame; the server's copy replaces
  /// it a moment later.
  void _startChat(Booking booking) {
    final BookingCounterparty tasker = booking.counterparty;
    context.read<ChatViewModel>().openWithTasker(
      ChatParticipant(
        id: tasker.id,
        name: tasker.name,
        avatar: tasker.photoUrl,
        role: 'tasker',
      ),
    );
    pushScreen(context, withNavBar: true, screen: const ChatScreen());
  }

  /// The task, live — opened from its card or from "Track" on the reminder.
  void _openTask(Booking booking) => pushScreen(
    context,
    withNavBar: true,
    screen: TaskDetailsScreen(bookingId: booking.id, seed: booking),
  );

  /// Everything opens inside this tab, so the nav bar stays on screen.
  void _openInTab(String title, IconData icon, String message) {
    pushScreen(
      context,
      withNavBar: true,
      screen: TabPlaceholderScreen(title: title, icon: icon, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TaskerViewModel model = context.watch<TaskerViewModel>();
    // Every booking still ahead — requests waiting on a tasker and bookings
    // they accepted — one swipeable card each.
    final List<Booking> upcoming = model.upcomingBookings;
    // The dashboard overview is app-wide, so this header and Home's read the
    // same greeting, balance and metrics from the one place.
    final HomeViewModel home = context.watch<HomeViewModel>();
    // Stands in for the balance until that endpoint answers.
    final WalletViewModel wallet = context.watch<WalletViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: RefreshIndicator(
        color: AppColor.primary,
        onRefresh: model.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _TasksHero(
              loading: home.overviewLoading,
              // Read from the shared `HomeViewModel` for the same reason Home
              // does: one balance, stated once.
              balance: home.walletBalance ?? wallet.balance,
              balanceLabel: home.walletBalanceLabel,
              // The Wallet tab owns the balance detail, so "View" hands off
              // there instead of pushing another screen inside Tasks.
              onViewBalance: () => home.goToTab(_walletTabIndex),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: MaxWidthBox(
                // The figures wait on the dashboard too: showing the derived
                // ones first and swapping them for the reported ones a moment
                // later would read as the numbers correcting themselves.
                child: model.loading || home.overviewLoading
                    ? const StatsRowSkeleton()
                    : _StatsRow(
                        stats: home.metrics == null
                            ? model.stats
                            : TaskStats.fromMetrics(home.metrics!),
                      ),
              ),
            ),
            if (model.loading)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: MaxWidthBox(child: ReminderCardSkeleton()),
              )
            else if (upcoming.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: MaxWidthBox(
                  child: _ReminderCarousel(
                    count: upcoming.length,
                    cardAt: (index) {
                      final Booking booking = upcoming[index];
                      final TaskReminder reminder = TaskReminder.fromBooking(
                        booking,
                      );
                      return _ReminderCard(
                        reminder: reminder,
                        onStartChat: () => _startChat(booking),
                        onTrack: () => _openTask(booking),
                        onSendReminder: () => model.sendReminder(reminder),
                      );
                    },
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SegmentBar(
                      segment: model.segment,
                      onChanged: model.setSegment,
                    ),
                    const SizedBox(height: 18),
                    if (model.segment == TaskSegment.reviews)
                      _ReviewList(
                        reviews: model.reviews,
                        onEdit: (review) async {
                          final ({int rating, String comment})? edited =
                              await ReviewSheet.show(
                                context,
                                taskerName: review.taskerName.split(' ').first,
                                initialRating: review.rating.round(),
                                initialComment: review.comment,
                              );
                          if (edited != null) {
                            await model.editReview(
                              review,
                              rating: edited.rating,
                              comment: edited.comment,
                            );
                          }
                        },
                      )
                    else if (model.segmentLoading)
                      // Each bucket is its own round trip, so the list holds
                      // the shape of the cards that are coming.
                      const TaskListSkeleton()
                    else ...[
                      _TaskList(
                        tasks: model.visibleTasks,
                        emptyMessage: model.segment == TaskSegment.history
                            ? AppLocalizations.of(context).tasksNoPast
                            : AppLocalizations.of(context).tasksNoBooked,
                        onOpen: _openTask,
                        onEdit: (task) => _openInTab(
                          task.serviceName,
                          Icons.edit_calendar_outlined,
                          AppLocalizations.of(context).uiEditingBookingHere(
                            task.serviceName.toLowerCase(),
                            task.taskerName,
                          ),
                        ),
                      ),
                      if (model.segmentHasMore)
                        _LoadMoreButton(
                          loading: model.segmentLoadingMore,
                          onTap: model.loadMore,
                        ),
                    ],
                    if (model.previousTaskers.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      _PreviouslyHiredCard(
                        taskers: model.previousTaskers,
                        // Everything done with them, and the way to book
                        // them again — rather than a placeholder page.
                        onTap: (tasker) => pushScreen(
                          context,
                          withNavBar: true,
                          screen: HiredTaskerScreen(previous: tasker),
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

/// The Tasks tab's opening panel: the brand bar, the page title in the display
/// serif, and the wallet balance on a frosted strip.
///
/// Kept short on purpose. The figures that used to crowd this panel now sit on
/// the page below it, so the terracotta reads as a banner, not a wall.
class _TasksHero extends StatelessWidget {
  const _TasksHero({
    required this.loading,
    required this.balance,
    required this.balanceLabel,
    required this.onViewBalance,
  });

  /// The dashboard overview is still in flight: the balance holds its shape.
  final bool loading;
  final double balance;
  final String? balanceLabel;
  final VoidCallback onViewBalance;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      boxShadow: [
        BoxShadow(
          color: Color(0x3D7A331F),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -60,
            child: SoftGlow(
              size: 260,
              color: AppColor.sand.withValues(alpha: 0.32),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -70,
            child: SoftGlow(
              size: 260,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandBarRow(),
                    const SizedBox(height: 22),
                    Text(
                      AppLocalizations.of(context).navTasks,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.heading(
                        fontSize: 38,
                        height: 1.1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (loading)
                      const BalanceCardSkeleton(trailing: true, glass: true)
                    else
                      _GlassBalance(
                        balance: balance,
                        label: balanceLabel,
                        onView: onViewBalance,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Frosted strip: the wallet, the balance and the way into the Wallet tab.
class _GlassBalance extends StatelessWidget {
  const _GlassBalance({
    required this.balance,
    required this.label,
    required this.onView,
  });

  final double balance;
  final String? label;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0.09),
        ],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
    ),
    child: Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColor.goldGradient,
            boxShadow: [
              BoxShadow(
                color: AppColor.sand.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            size: 21,
            color: AppColor.primaryDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).uiCurrentBalance,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: Colors.white.withValues(alpha: 0.80),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label ??
                      NumberFormat.currency(
                        symbol: '\$',
                        decimalDigits: 2,
                      ).format(balance),
                  maxLines: 1,
                  style: AppFonts.heading(
                    fontSize: 28,
                    height: 1.1,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _ViewBalanceLink(onTap: onView),
      ],
    ),
  );
}

/// The hand-off from the balance strip into the Wallet tab.
class _ViewBalanceLink extends StatelessWidget {
  const _ViewBalanceLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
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
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColor.primary,
          ),
        ],
      ),
    ),
  );
}

/// The three booking figures as three jewel-coloured tiles in a row.
///
/// The labels are written to be unambiguous on their own ("Active Bookings",
/// not "Total"), so there is no second line of explanation taking up room; the
/// longer hint is read out by screen readers instead.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final TaskStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return IntrinsicHeight(
      // Stretch so the tiles share the tallest one's height even when a label
      // wraps at large text sizes; IntrinsicHeight bounds the row first.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              icon: Icons.event_available_rounded,
              label: text.tasksTotalBookings,
              hint: text.tasksStatActiveHint,
              value: '${stats.totalBookings}',
              colors: const [AppColor.primary, AppColor.primaryLight],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              icon: Icons.star_rounded,
              label: text.tasksAvgRating,
              hint: text.tasksStatRatingHint,
              value: stats.averageRating.toStringAsFixed(1),
              caption: '/5',
              colors: const [Color(0xFFC98A3E), AppColor.sand],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              icon: Icons.check_circle_rounded,
              label: text.tasksCompletionRate,
              hint: text.tasksStatCompletionHint,
              value: '${stats.completionRate}%',
              colors: const [Color(0xFF237A52), Color(0xFF3FAE7B)],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.hint,
    required this.value,
    required this.colors,
    this.caption,
  });

  final IconData icon;
  final String label;

  /// What the number counts; spoken by screen readers, not drawn.
  final String hint;
  final String value;

  /// Unit that belongs beside the number, like the "/5" on the rating.
  final String? caption;

  /// The tile's gradient, one hue per metric.
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value${caption ?? ''}. $hint',
    excludeSemantics: true,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // The icon, large and faint in the corner, as a watermark rather
            // than another thing to read.
            PositionedDirectional(
              end: -8,
              top: -8,
              child: Icon(
                icon,
                size: 58,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // "100%" or a long count would otherwise clip in a third of
                  // a narrow screen, so the number and unit scale down together.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          value,
                          maxLines: 1,
                          style: AppFonts.heading(
                            fontSize: 28,
                            height: 1.1,
                            color: Colors.white,
                          ),
                        ),
                        if (caption != null) ...[
                          const SizedBox(width: 2),
                          Text(
                            caption!,
                            maxLines: 1,
                            style: AppFonts.body(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One upcoming booking on the sand panel: what stage it is at, when, and
/// what can be done about it — which depends on whether the tasker has
/// accepted.
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.onStartChat,
    required this.onTrack,
    required this.onSendReminder,
  });

  final TaskReminder reminder;
  final VoidCallback onStartChat;
  final VoidCallback onTrack;
  final VoidCallback onSendReminder;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      boxShadow: AppShadows.card,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_reminderTop, _reminderBottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -50,
              right: -40,
              child: SoftGlow(
                size: 170,
                color: AppColor.sand.withValues(alpha: 0.28),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                // In the carousel every card is as tall as the tallest, so a
                // shorter card's buttons settle at the bottom, level with the
                // cards either side of it.
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ReminderDetails(reminder: reminder),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      if (reminder.stage == ReminderStage.awaitingAcceptance)
                        ..._awaitingActions(context)
                      else
                        ..._bookedActions(context),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _awaitingActions(BuildContext context) => [
    // A pending request moves when the two of them talk, so messaging the
    // tasker is the one thing to do — and the card's main button.
    _ReminderAction(
      label: AppLocalizations.of(context).uiMessageName(reminder.taskerName),
      icon: Icons.chat_bubble_outline_rounded,
      onTap: onStartChat,
      filled: true,
    ),
    const SizedBox(height: 10),
    // Shown but locked, so the customer learns where tracking will be and
    // what unlocks it — rather than finding a "Track" that follows someone
    // who has not said yes.
    _ReminderAction(
      label: AppLocalizations.of(context).uiTrackName(reminder.taskerName),
      icon: Icons.lock_outline_rounded,
      onTap: null,
    ),
    const SizedBox(height: 8),
    Text(
      AppLocalizations.of(context).uiTrackingOpensOnAccept(reminder.taskerName),
      textAlign: TextAlign.center,
      style: AppFonts.body(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.white.withValues(alpha: 0.75),
      ),
    ),
  ];

  List<Widget> _bookedActions(BuildContext context) => [
    _ReminderAction(
      label: AppLocalizations.of(context).tasksStartChat,
      icon: Icons.chat_bubble_outline_rounded,
      onTap: onStartChat,
    ),
    const SizedBox(height: 10),
    _ReminderAction(
      label: AppLocalizations.of(context).uiTrackName(reminder.taskerName),
      icon: Icons.location_on_outlined,
      onTap: onTrack,
    ),
    const SizedBox(height: 10),
    _ReminderAction(
      label: AppLocalizations.of(context).tasksSendReminder,
      icon: Icons.check_rounded,
      onTap: onSendReminder,
      filled: true,
    ),
  ];
}

/// The top of a reminder card: the stage chip, what is happening, when, and —
/// for a request still waiting — where it has got to.
class _ReminderDetails extends StatelessWidget {
  const _ReminderDetails({required this.reminder});

  final TaskReminder reminder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              switch (reminder.stage) {
                ReminderStage.awaitingAcceptance => Icons.hourglass_top_rounded,
                ReminderStage.confirmed => Icons.notifications_active_rounded,
                ReminderStage.underway => Icons.handyman_rounded,
              },
              size: 15,
              color: AppColor.sandLight,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                reminder.badge(AppLocalizations.of(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                  color: AppColor.sandLight,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Text(
        reminder.headline(AppLocalizations.of(context)),
        style: AppFonts.body(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.3,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        reminder.body(AppLocalizations.of(context)),
        style: AppFonts.body(
          fontSize: 13.5,
          height: 1.45,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
      const SizedBox(height: 14),
      // Time and date sit on white slips so they stay readable where the sand
      // gradient is at its darkest.
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _ReminderSlip(
            icon: Icons.access_time_rounded,
            label: reminder.formattedTime,
          ),
          _ReminderSlip(
            icon: Icons.calendar_today_outlined,
            label: reminder.formattedDate,
          ),
        ],
      ),
      if (reminder.stage == ReminderStage.awaitingAcceptance) ...[
        const SizedBox(height: 16),
        _RequestProgress(taskerName: reminder.taskerName),
      ],
    ],
  );
}

/// Every upcoming booking as its own card, swiped sideways.
///
/// The next card peeks in from the right edge — the cue that there is more to
/// swipe to — and the dots underneath say how many and which one this is. One
/// booking gets the card on its own, with none of that.
///
/// Pending and booked cards differ in height, and a carousel whose height
/// jumps as it is swiped reads as broken. So every card is laid out once,
/// invisibly, to find the tallest; all of them take that height, and the
/// buttons of the shorter ones settle to the bottom, level with the rest.
class _ReminderCarousel extends StatefulWidget {
  const _ReminderCarousel({required this.count, required this.cardAt});

  final int count;
  final Widget Function(int index) cardAt;

  @override
  State<_ReminderCarousel> createState() => _ReminderCarouselState();
}

class _ReminderCarouselState extends State<_ReminderCarousel> {
  /// How much of the width one card takes; the rest is the next card peeking.
  static const double _cardWidth = 0.92;

  /// The gap before the next card, and room underneath for the card's shadow,
  /// which the page view would otherwise clip.
  static const EdgeInsets _pagePadding = EdgeInsets.fromLTRB(0, 2, 10, 14);

  late final PageController _controller = PageController(
    viewportFraction: _cardWidth,
  );
  int _index = 0;

  @override
  void didUpdateWidget(covariant _ReminderCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A request withdrawn or accepted elsewhere can shorten the list under
    // the card being looked at.
    if (_index >= widget.count) _index = widget.count - 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count == 1) return widget.cardAt(0);

    return Column(
      children: [
        Stack(
          children: [
            // The sizer: every card, stacked and invisible, at exactly the
            // width a page gives it. The tallest decides the carousel's height.
            Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              // Full width, so the stack — which takes its size from this —
              // is as wide as the carousel. Left to itself it would shrink to
              // the card's width, the pages would come out narrower than the
              // cards measured here, and their text would wrap past the height
              // this found.
              child: Align(
                alignment: Alignment.topLeft,
                child: FractionallySizedBox(
                  widthFactor: _cardWidth,
                  child: Padding(
                    padding: _pagePadding,
                    child: Stack(
                      children: [
                        for (int i = 0; i < widget.count; i++) widget.cardAt(i),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: AppLocalizations.of(context)
                    .uiUpcomingTasksPosition(_index + 1, widget.count),
                child: PageView.builder(
                  controller: _controller,
                  // The first card lines up with the list below it rather than
                  // sitting centred with a gap on its left.
                  padEnds: false,
                  itemCount: widget.count,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => Padding(
                    padding: _pagePadding,
                    child: widget.cardAt(index),
                  ),
                ),
              ),
            ),
          ],
        ),
        _PageDots(count: widget.count, index: _index),
      ],
    );
  }
}

/// Which card of how many: the current one a stretched pill, the rest dots.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (int i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 7,
          width: i == index ? 20 : 7,
          decoration: BoxDecoration(
            color: i == index
                ? AppColor.primary
                : AppColor.primary.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}

/// Requested → Accepted → Job day, for a request still waiting on the tasker.
///
/// The step the customer is on is the one they cannot act on alone, so the
/// strip says plainly that the ball is with the tasker — which is the thing a
/// pending booking most needs to get across.
class _RequestProgress extends StatelessWidget {
  const _RequestProgress({required this.taskerName});

  final String taskerName;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ProgressStep(
            label: AppLocalizations.of(context).tasksRequested,
            state: _StepState.done,
          ),
        ),
        _ProgressLine(active: true),
        Expanded(
          child: _ProgressStep(
            label: AppLocalizations.of(context).uiNameAccepts(taskerName),
            state: _StepState.current,
          ),
        ),
        _ProgressLine(active: false),
        Expanded(
          child: _ProgressStep(
            label: AppLocalizations.of(context).tasksJobDay,
            state: _StepState.upcoming,
          ),
        ),
      ],
    ),
  );
}

enum _StepState { done, current, upcoming }

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final bool reached = state != _StepState.upcoming;
    return Column(
      children: [
        Container(
          height: 24,
          width: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: state == _StepState.done
                ? AppColor.sand
                : Colors.transparent,
            border: Border.all(
              color: reached
                  ? AppColor.sand
                  : Colors.white.withValues(alpha: 0.35),
              width: state == _StepState.current ? 2 : 1.4,
            ),
          ),
          child: switch (state) {
            _StepState.done => const Icon(
              Icons.check_rounded,
              size: 14,
              color: Colors.white,
            ),
            _StepState.current => const Icon(
              Icons.more_horiz_rounded,
              size: 14,
              color: AppColor.sand,
            ),
            _StepState.upcoming => null,
          },
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.body(
            fontSize: 11,
            height: 1.25,
            fontWeight: state == _StepState.current
                ? FontWeight.w800
                : FontWeight.w600,
            color: reached ? Colors.white : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

/// The rule between two steps, level with the dots.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 2,
    margin: const EdgeInsets.only(top: 11),
    decoration: BoxDecoration(
      color: active ? AppColor.sand : Colors.white.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(1),
    ),
  );
}

/// Icon + value slip in the reminder card's meta line.
class _ReminderSlip extends StatelessWidget {
  const _ReminderSlip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColor.sandLight),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppFonts.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}

class _ReminderAction extends StatelessWidget {
  const _ReminderAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;

  /// Null draws the action locked: there, but not yet available.
  final VoidCallback? onTap;

  /// The primary action is solid terracotta; the rest are white pills so only
  /// one action pulls the eye.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    final Color foreground = filled
        ? AppColor.primaryDark
        : enabled
        ? AppColor.textPrimary
        : Colors.white.withValues(alpha: 0.6);

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: filled
                ? null
                : Colors.white.withValues(alpha: enabled ? 1 : 0.12),
            gradient: filled ? AppColor.goldGradient : null,
            borderRadius: BorderRadius.circular(24),
            border: enabled
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.25)),
            boxShadow: filled
                ? AppShadows.primary
                : enabled
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Booked Tasks / History / Reviews.
class _SegmentBar extends StatelessWidget {
  const _SegmentBar({required this.segment, required this.onChanged});

  final TaskSegment segment;
  final ValueChanged<TaskSegment> onChanged;

  /// Built per language rather than held as a constant: the order is the
  /// contract, the words are not.
  static List<MapEntry<TaskSegment, String>> _labelsOf(AppLocalizations text) =>
      [
        MapEntry(TaskSegment.booked, text.tasksBooked),
        MapEntry(TaskSegment.history, text.tasksHistory),
        MapEntry(TaskSegment.reviews, text.tasksReviews),
      ];

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<TaskSegment, String>> labels = _labelsOf(
      AppLocalizations.of(context),
    );
    final int index = labels.indexWhere((e) => e.key == segment);

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(28),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          height: 42,
          child: Stack(
            children: [
              // One pill that slides between the three slots, rather than
              // three that fade in and out — the movement is what tells you
              // which way you just switched.
              AnimatedAlign(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment(-1 + index * (2 / (labels.length - 1)), 0),
                child: Container(
                  width: constraints.maxWidth / labels.length,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F7A331F),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final entry in labels)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(entry.key),
                        behavior: HitTestBehavior.opaque,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOut,
                                style: AppFonts.body(
                                  fontSize: 13,
                                  fontWeight: entry.key == segment
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: entry.key == segment
                                      ? AppColor.primary
                                      : AppColor.textSecondary,
                                ),
                                child: Text(entry.value, maxLines: 1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.emptyMessage,
    required this.onOpen,
    required this.onEdit,
  });

  final List<Booking> tasks;
  final String emptyMessage;
  final ValueChanged<Booking> onOpen;
  final ValueChanged<Booking> onEdit;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return EmptyStateBox(
        icon: Icons.event_available_outlined,
        message: emptyMessage,
      );
    }
    return Column(
      children: [
        for (final task in tasks)
          _TaskCard(
            task: task,
            onOpen: () => onOpen(task),
            onEdit: () => onEdit(task),
          ),
      ],
    );
  }
}

/// Per-status colour for the date badge and the status chip on a task card.
/// The wording comes from the status itself, so the API's vocabulary is the
/// only place it is written down.
Color _statusColor(BookingStatus status) => switch (status) {
  BookingStatus.completed => AppColor.success,
  BookingStatus.cancelled => AppColor.danger,
  BookingStatus.disputed => AppColor.danger,
  // Waiting on the customer: it should stand out from the booked ones.
  BookingStatus.awaitingPayment => const Color(0xFF9A6B21),
  BookingStatus.enRoute ||
  BookingStatus.arrived ||
  BookingStatus.inProgress ||
  BookingStatus.awaitingApproval => AppColor.sand,
  _ => AppColor.primary,
};

/// One booking, laid out as a small ticket: who and what on top, then a band
/// tinted in the status colour that carries the date, the time and the rate.
///
/// The band is what the eye reads first when scanning a list of bookings, so
/// the date gets the serif and the status colour; the person and the service
/// sit above it on white.
class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onOpen,
    required this.onEdit,
  });

  final Booking task;

  /// Opens the task's details — its live status, and what can be done now.
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final Color color = _statusColor(task.status);
    final AppLocalizations text = AppLocalizations.of(context);

    return GestureDetector(
      onTap: onOpen,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: kCardBorder),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Row(
                children: [
                  TaskerAvatar(
                    photoUrl: task.counterparty.photoUrl,
                    initials: task.counterparty.initials,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.serviceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.heading(
                            fontSize: 20,
                            height: 1.15,
                            color: AppColor.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          text.uiWithName(task.taskerName),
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
                  Flexible(
                    child: _StatusChip(
                      color: color,
                      label: task.status.localizedLabel(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  // Day over month, in the status colour: the date is what a
                  // list of bookings is scanned for.
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        task.dayOfMonth,
                        maxLines: 1,
                        style: AppFonts.heading(
                          fontSize: 28,
                          height: 1,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task.monthAndYear.toUpperCase(),
                        maxLines: 1,
                        style: AppFonts.body(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: color.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 1,
                    height: 38,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: color.withValues(alpha: 0.22),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MetaChip(
                          icon: Icons.schedule_rounded,
                          label: task.timeRangeLabel,
                          color: AppColor.textPrimary,
                          bold: true,
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            MetaChip(
                              icon: Icons.event_outlined,
                              label: task.weekday,
                            ),
                            if (task.hourlyRate > 0)
                              MetaChip(
                                icon: Icons.payments_outlined,
                                label: text.uiRatePerHourShortValue(
                                  task.rateLabel,
                                ),
                              ),
                            if (task.counts.messages > 0)
                              MetaChip(
                                icon: Icons.chat_bubble_outline_rounded,
                                label: '${task.counts.messages}',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 20, color: color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 6,
          width: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: 0.2,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _EditPill extends StatelessWidget {
  const _EditPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColor.primary.withValues(alpha: 0.07),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.edit_outlined, size: 14, color: AppColor.primary),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).tasksEdit,
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ReviewList extends StatelessWidget {
  const _ReviewList({required this.reviews, required this.onEdit});

  final List<TaskReview> reviews;
  final ValueChanged<TaskReview> onEdit;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return EmptyStateBox(
        icon: Icons.rate_review_outlined,
        message: AppLocalizations.of(context).tasksNoReviews,
      );
    }
    return Column(
      children: [
        for (final review in reviews)
          GestureDetector(
            onTap: review.canEdit ? () => onEdit(review) : null,
            behavior: HitTestBehavior.opaque,
            child: _ReviewCard(review: review),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final TaskReview review;

  @override
  Widget build(BuildContext context) => SoftCard(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.taskerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${review.service} · ${review.formattedDate}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 12,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _RatingStars(rating: review.rating),
          ],
        ),
        const SizedBox(height: 12),
        // The sand rule gives the comment its own voice inside the card
        // instead of it running on from the header. IntrinsicHeight bounds the
        // row so the rule can stretch to the height of the quote — inside the
        // scrolling column that height is otherwise unbounded.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3,
                margin: const EdgeInsetsDirectional.only(end: 11),
                decoration: BoxDecoration(
                  color: AppColor.sand.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Text(
                  review.comment,
                  style: AppFonts.body(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColor.textPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Five stars with the rating beside them — a half star for a 4.5.
class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: AppColor.sand.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : (rating >= i - 0.5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded),
            size: 13,
            color: AppColor.sand,
          ),
        const SizedBox(width: 5),
        Text(
          rating.toStringAsFixed(1),
          style: AppFonts.body(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF9A6B21),
          ),
        ),
      ],
    ),
  );
}

class _PreviouslyHiredCard extends StatelessWidget {
  const _PreviouslyHiredCard({required this.taskers, required this.onTap});

  final List<PreviousTasker> taskers;
  final ValueChanged<PreviousTasker> onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeading(
        serif: true,
        title: AppLocalizations.of(context).tasksPreviouslyHired,
        subtitle: AppLocalizations.of(context).tasksPreviouslyHiredSubtitle,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
          child: Text(
            '${taskers.length}',
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      for (final PreviousTasker tasker in taskers)
        _PreviousTaskerRow(tasker: tasker, onTap: () => onTap(tasker)),
    ],
  );
}

/// One person you have hired: a warm panel with the photo in its gold ring, the
/// name, when they last worked for you, and their trade on the right.
class _PreviousTaskerRow extends StatelessWidget {
  const _PreviousTaskerRow({required this.tasker, required this.onTap});

  final PreviousTasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColor.sand.withValues(alpha: 0.16)],
        ),
        border: Border.all(color: kCardBorder),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          TaskerAvatar(
            photoUrl: tasker.photoUrl,
            initials: tasker.initials,
            size: 54,
            circle: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tasker.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.heading(
                    fontSize: 19,
                    height: 1.15,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tasker.formattedHiredOn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 12,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                // A long trade name shrinks the chip's text instead of
                // squeezing the name and date out of the row.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: softTint(
                    AppColor.primary,
                    radius: 14,
                    alpha: 0.09,
                  ),
                  child: Text(
                    tasker.profession,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 34,
            width: 34,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColor.primaryGradient,
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Pulls the next page of the visible segment in under the rows already on
/// screen. Each bucket pages on its own, so History and Booked Tasks never
/// interfere with each other.
class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 6),
    child: Center(
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColor.primary, width: 1.2),
          ),
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColor.primary,
                  ),
                )
              : Text(
                  AppLocalizations.of(context).tasksShowMore,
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
