import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/dashboard_header.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_stats.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Tasker/widgets/task_skeletons.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Sand panel behind the "Next Task Reminder" card — a step warmer than the
/// page cream so the card reads as raised without borrowing the header's
/// terracotta.
const Color _reminderTop = Color(0xFFF0E2CA);
const Color _reminderBottom = Color(0xFFE2CDAB);
const Color _reminderChipFill = Color(0xFFD7C3A1);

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
            DashboardHeader(
              userName: model.userName,
              subtitle: "Here's what's happening on your trail today",
              loading: home.overviewLoading,
              children: [
                // The balance holds its shape until the dashboard states it,
                // rather than printing the wallet's local stand-in as though
                // it were this account's money.
                if (home.overviewLoading)
                  const BalanceCardSkeleton(trailing: true)
                else
                  BalanceCard(
                    // Read from the shared `HomeViewModel` for the same reason
                    // Home does: one balance, stated once.
                    balance: home.walletBalance ?? wallet.balance,
                    label: home.walletBalanceLabel,
                    // The Wallet tab owns the balance detail, so "View" hands
                    // off there instead of pushing another screen inside Tasks.
                    trailing: _ViewBalanceLink(
                      onTap: () => home.goToTab(_walletTabIndex),
                    ),
                  ),
                const SizedBox(height: 14),
                // The tiles wait on the dashboard too: showing the derived
                // figures first and swapping them for the reported ones a
                // moment later would read as the numbers correcting themselves.
                if (model.loading || home.overviewLoading)
                  const StatsRowSkeleton()
                else
                  _StatsRow(
                    stats: home.metrics == null
                        ? model.stats
                        : TaskStats.fromMetrics(home.metrics!),
                  ),
              ],
            ),
            if (model.loading)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: MaxWidthBox(child: ReminderCardSkeleton()),
              )
            else if (model.reminder != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: MaxWidthBox(
                  child: _ReminderCard(
                    reminder: model.reminder!,
                    onStartChat: () => _openInTab(
                      'Chat',
                      Icons.chat_bubble_outline,
                      'Your conversation with ${model.reminder!.taskerName} '
                          'will open here.',
                    ),
                    onTrack: () => _openInTab(
                      'Track ${model.reminder!.taskerName}',
                      Icons.location_on_outlined,
                      'Live tracking for this task will show here.',
                    ),
                    onSendReminder: model.sendReminder,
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
                      _ReviewList(reviews: model.reviews)
                    else if (model.segmentLoading)
                      // Each bucket is its own round trip, so the list holds
                      // the shape of the cards that are coming.
                      const TaskListSkeleton()
                    else ...[
                      _TaskList(
                        tasks: model.visibleTasks,
                        emptyMessage: model.segment == TaskSegment.history
                            ? 'No past tasks yet.'
                            : 'You have no booked tasks yet.',
                        onEdit: (task) => _openInTab(
                          task.serviceName,
                          Icons.edit_calendar_outlined,
                          'Editing the ${task.serviceName.toLowerCase()} '
                          'booking with ${task.taskerName} will happen here.',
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
                        onTap: (tasker) => _openInTab(
                          tasker.name,
                          Icons.person_outline,
                          '${tasker.name}\'s profile and reviews will be here.',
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

/// The hand-off from the balance card into the Wallet tab.
class _ViewBalanceLink extends StatelessWidget {
  const _ViewBalanceLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(11, 7, 7, 7),
      decoration: softTint(AppColor.primary, radius: 20, alpha: 0.09),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'View',
            style: GoogleFonts.manrope(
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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final TaskStats stats;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    // Stretch so all three tiles share the tallest one's height even when a
    // label wraps at large text sizes. IntrinsicHeight bounds the row first —
    // stretching inside the unbounded scrolling column would be infinite.
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.calendar_today_outlined,
            label: 'Total Bookings',
            value: '${stats.totalBookings}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.star_rounded,
            label: 'Avg. Rating',
            value: stats.averageRating.toStringAsFixed(1),
            caption: '/5.0',
            accent: AppColor.sand,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.check_circle_outline,
            label: 'Completion Rate',
            value: '${stats.completionRate}%',
            accent: AppColor.success,
          ),
        ),
      ],
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.accent = AppColor.primary,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Unit that belongs beside the number, like the "/5.0" on the rating. Left
  /// off where the label already says it — "85% Rate" reads worse than "85%".
  final String? caption;

  /// One colour per metric, so the three tiles are told apart by hue as well
  /// as by their label.
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: AppShadows.onHeader,
    ),
    child: Column(
      children: [
        Container(
          height: 32,
          width: 32,
          decoration: softTint(accent, radius: 11, alpha: 0.12),
          child: Icon(icon, size: 16, color: accent),
        ),
        const SizedBox(height: 9),
        // "1,245" or "100%" would otherwise clip in a third of a narrow
        // screen, so the number and its unit scale down together.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                maxLines: 1,
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  letterSpacing: -0.5,
                  color: AppColor.textPrimary,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(width: 3),
                Text(
                  caption!,
                  maxLines: 1,
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 11,
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: AppColor.textSecondary,
          ),
        ),
      ],
    ),
  );
}

/// The sand "Next Task Reminder" panel with its three actions.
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
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _reminderChipFill,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          size: 15,
                          color: AppColor.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Next Task Reminder',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.1,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    reminder.headline,
                    style: GoogleFonts.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -0.3,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reminder.body,
                    style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppColor.primaryDark.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Time and date sit on white slips so they stay readable
                  // where the sand gradient is at its darkest.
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
                  const SizedBox(height: 16),
                  _ReminderAction(
                    label: 'Start Chat',
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: onStartChat,
                  ),
                  const SizedBox(height: 10),
                  _ReminderAction(
                    label: 'Track ${reminder.taskerName}',
                    icon: Icons.location_on_outlined,
                    onTap: onTrack,
                  ),
                  const SizedBox(height: 10),
                  _ReminderAction(
                    label: 'Send Reminder',
                    icon: Icons.check_rounded,
                    onTap: onSendReminder,
                    filled: true,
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

/// Icon + value slip in the reminder card's meta line.
class _ReminderSlip extends StatelessWidget {
  const _ReminderSlip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColor.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppColor.primary,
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
  final VoidCallback onTap;

  /// The primary action ("Send Reminder") is solid terracotta; the other two
  /// are white pills so only one action pulls the eye.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? Colors.white : AppColor.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: filled ? null : Colors.white,
          gradient: filled ? AppColor.primaryGradient : null,
          borderRadius: BorderRadius.circular(24),
          boxShadow: filled
              ? AppShadows.primary
              : const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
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
                style: GoogleFonts.manrope(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                ),
              ),
            ),
          ],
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

  static const List<MapEntry<TaskSegment, String>> _labels = [
    MapEntry(TaskSegment.booked, 'Booked Tasks'),
    MapEntry(TaskSegment.history, 'History'),
    MapEntry(TaskSegment.reviews, 'Reviews'),
  ];

  @override
  Widget build(BuildContext context) {
    final int index = _labels.indexWhere((e) => e.key == segment);

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kCardBorder),
        boxShadow: AppShadows.card,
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
                alignment: Alignment(
                  -1 + index * (2 / (_labels.length - 1)),
                  0,
                ),
                child: Container(
                  width: constraints.maxWidth / _labels.length,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppColor.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppShadows.primary,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final entry in _labels)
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
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: entry.key == segment
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: entry.key == segment
                                      ? Colors.white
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
    required this.onEdit,
  });

  final List<Booking> tasks;
  final String emptyMessage;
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
          _TaskCard(task: task, onEdit: () => onEdit(task)),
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
  BookingStatus.inProgress => AppColor.sand,
  _ => AppColor.primary,
};

/// One booking. The card is split into two zones — who and what on top, when
/// and the edit affordance underneath the rule — so the meta line gets the
/// full width of the card instead of being squeezed into the narrow column
/// between an icon and a button.
class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onEdit});

  final Booking task;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final Color color = _statusColor(task.status);

    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _DateBadge(task: task, color: color),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The status rides the title line: it fills the space a
                    // short service name leaves empty, and keeps the card two
                    // lines tall instead of three. Both halves are flexible —
                    // "In Progress" is twice the width of "Booked", and on a
                    // narrow phone at a large text scale it would otherwise
                    // push the service name off the card.
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            task.serviceName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              letterSpacing: -0.2,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 2,
                          child: _StatusChip(
                            color: color,
                            label: task.status.label,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'With ${task.taskerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(height: 1, color: kCardBorder),
          const SizedBox(height: 11),
          Row(
            children: [
              // The chips get the whole width down here, so they only wrap at
              // the largest text sizes instead of on every narrow screen.
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    MetaChip(
                      icon: Icons.schedule_rounded,
                      label: task.timeRangeLabel,
                      bold: true,
                    ),
                    MetaChip(icon: Icons.event_outlined, label: task.weekday),
                    if (task.hourlyRate > 0)
                      MetaChip(
                        icon: Icons.payments_outlined,
                        label: '${task.rateLabel}/hr',
                      ),
                    if (task.counts.messages > 0)
                      MetaChip(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: '${task.counts.messages}',
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // _EditPill(onTap: onEdit),
            ],
          ),
        ],
      ),
    );
  }
}

/// Day over month on a tinted block. The date is what the eye looks for first
/// when scanning a list of bookings, so it gets its own shape.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.task, required this.color});

  final Booking task;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 54,
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
    decoration: softTint(color, radius: 15, alpha: 0.09),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            task.dayOfMonth,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.05,
              letterSpacing: -0.5,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            task.monthAndYear.toUpperCase(),
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: 0.4,
              color: color.withValues(alpha: 0.75),
            ),
          ),
        ),
      ],
    ),
  );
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
            style: GoogleFonts.manrope(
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
            'Edit',
            style: GoogleFonts.manrope(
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
  const _ReviewList({required this.reviews});

  final List<TaskReview> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const EmptyStateBox(
        icon: Icons.rate_review_outlined,
        message: 'You have not left any reviews yet.',
      );
    }
    return Column(
      children: [for (final review in reviews) _ReviewCard(review: review)],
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
                    style: GoogleFonts.manrope(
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
                    style: GoogleFonts.manrope(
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
                margin: const EdgeInsets.only(right: 11),
                decoration: BoxDecoration(
                  color: AppColor.sand.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Text(
                  review.comment,
                  style: GoogleFonts.manrope(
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
          style: GoogleFonts.manrope(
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
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.fromLTRB(16, 16, 14, 6),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Previously Hired',
          subtitle: 'Taskers you have worked with in the past',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: softTint(AppColor.primary, radius: 20, alpha: 0.08),
            child: Text(
              '${taskers.length}',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (final tasker in taskers)
          _PreviousTaskerRow(tasker: tasker, onTap: () => onTap(tasker)),
      ],
    ),
  );
}

class _PreviousTaskerRow extends StatelessWidget {
  const _PreviousTaskerRow({required this.tasker, required this.onTap});

  final PreviousTasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColor.primary.withValues(alpha: 0.10),
      alignment: Alignment.center,
      child: Text(
        tasker.initials,
        style: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColor.sand.withValues(alpha: 0.5),
                    AppColor.primary.withValues(alpha: 0.18),
                  ],
                ),
              ),
              child: ClipOval(
                child: SizedBox(
                  height: 42,
                  width: 42,
                  child: tasker.photoUrl.isEmpty
                      ? fallback
                      : CachedNetworkImage(
                          imageUrl: tasker.photoUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => fallback,
                          errorWidget: (context, url, error) => fallback,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tasker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tasker.formattedHiredOn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Capped so a long trade name shrinks the chip's text instead of
            // squeezing the name and date out of the row.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: softTint(AppColor.primary, radius: 14, alpha: 0.09),
                child: Text(
                  tasker.profession,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColor.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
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
                  'Show more tasks',
                  style: GoogleFonts.manrope(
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
