import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Tasker/model/booked_task.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Sand panel behind the "Next Task Reminder" card — a step warmer than the
/// page cream so the card reads as raised without a shadow.
const Color _reminderFill = Color(0xFFE6D7BE);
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

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: RefreshIndicator(
        color: AppColor.primary,
        onRefresh: model.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _Header(
              model: model,
              // The Wallet tab owns the balance detail, so "View" hands off
              // there instead of pushing another screen inside Tasks.
              onViewBalance: () =>
                  context.read<HomeViewModel>().goToTab(_walletTabIndex),
            ),
            if (model.reminder != null)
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
                    const SizedBox(height: 16),
                    if (model.segment == TaskSegment.reviews)
                      _ReviewList(reviews: model.reviews)
                    else
                      _TaskList(
                        tasks: model.visibleTasks,
                        loading: model.loading,
                        emptyMessage: model.segment == TaskSegment.history
                            ? 'No past tasks yet.'
                            : 'You have no booked tasks yet.',
                        onEdit: (task) => _openInTab(
                          task.service,
                          Icons.edit_calendar_outlined,
                          'Editing the ${task.service.toLowerCase()} booking '
                          'with ${task.taskerName} will happen here.',
                        ),
                      ),
                    if (model.previousTaskers.isNotEmpty) ...[
                      const SizedBox(height: 20),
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
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Terracotta panel: brand lockup, greeting, balance and the three stat tiles.
class _Header extends StatelessWidget {
  const _Header({required this.model, required this.onViewBalance});

  final TaskerViewModel model;
  final VoidCallback onViewBalance;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: MaxWidthBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CamelMark(size: 44),
                  const SizedBox(width: 10),
                  const TextLogo(height: 26, color: Colors.white),
                  const Spacer(),
                  const _NotificationBell(count: 3),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                'Welcome Back, ${model.userName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Here's what's happening on your trail today",
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 18),
              _BalanceCard(balance: model.balance, onView: onViewBalance),
              const SizedBox(height: 14),
              _StatsRow(model: model),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(
        Icons.notifications_none_rounded,
        color: Colors.white,
        size: 26,
      ),
      if (count > 0)
        Positioned(
          right: -3,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            constraints: const BoxConstraints(minWidth: 17),
            decoration: BoxDecoration(
              color: AppColor.danger,
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.primaryDark, width: 1.5),
            ),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: Colors.white,
              ),
            ),
          ),
        ),
    ],
  );
}

/// Same balance card as Home, plus the "View" affordance into the Wallet tab.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.onView});

  final double balance;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: AppColor.cream,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.attach_money_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Balance',
                style: GoogleFonts.manrope(
                  fontSize: 12.5,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                NumberFormat.currency(
                  symbol: '\$',
                  decimalDigits: 2,
                ).format(balance),
                style: GoogleFonts.manrope(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onView,
          child: Row(
            children: [
              Text(
                'View',
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  color: AppColor.textPrimary,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColor.textPrimary,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.model});

  final TaskerViewModel model;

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
            value: '${model.stats.totalBookings}',
            caption: 'Active',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.star_border_rounded,
            label: 'Avg. Rating',
            value: model.stats.averageRating.toStringAsFixed(1),
            caption: '/5.0',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.check_circle_outline,
            label: 'Completion',
            value: '${model.stats.completionRate}%',
            caption: 'Rate',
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
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: AppColor.fieldFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: AppColor.primary),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 11,
            height: 1.25,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 3),
        // "1,245" or "100%" would otherwise clip in a third of a narrow
        // screen, so the number scales down instead of being cut off.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: AppColor.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          caption,
          style: GoogleFonts.manrope(
            fontSize: 10.5,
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
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
    decoration: BoxDecoration(
      color: _reminderFill,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _reminderChipFill,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.access_time_rounded,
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
                    color: AppColor.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MetaChip(
              icon: Icons.access_time_rounded,
              label: reminder.formattedTime,
            ),
            _MetaChip(
              icon: Icons.calendar_today_outlined,
              label: reminder.formattedDate,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          reminder.headline,
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.2,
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
        const SizedBox(height: 16),
        _ReminderAction(label: 'Start Chat', onTap: onStartChat),
        const SizedBox(height: 10),
        _ReminderAction(label: 'Track ${reminder.taskerName}', onTap: onTrack),
        const SizedBox(height: 10),
        _ReminderAction(
          label: '✓ Send Reminder',
          onTap: onSendReminder,
          filled: true,
        ),
      ],
    ),
  );
}

/// Icon + value pair in the reminder card's meta line.
class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColor.primary),
      const SizedBox(width: 6),
      Text(
        label,
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColor.primary,
        ),
      ),
    ],
  );
}

class _ReminderAction extends StatelessWidget {
  const _ReminderAction({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;

  /// The primary action ("Send Reminder") is solid terracotta; the other two
  /// are white pills so only one action pulls the eye.
  final bool filled;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 46),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: filled ? AppColor.primary : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : AppColor.textPrimary,
        ),
      ),
    ),
  );
}

/// Booked Tasks / History / Reviews.
class _SegmentBar extends StatelessWidget {
  const _SegmentBar({required this.segment, required this.onChanged});

  final TaskSegment segment;
  final ValueChanged<TaskSegment> onChanged;

  static const Map<TaskSegment, String> _labels = {
    TaskSegment.booked: 'Booked Tasks',
    TaskSegment.history: 'History',
    TaskSegment.reviews: 'Reviews',
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColor.fieldBorder),
    ),
    child: Row(
      children: [
        for (final entry in _labels.entries)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(entry.key),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: entry.key == segment
                      ? AppColor.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: entry.key == segment
                          ? Colors.white
                          : AppColor.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.loading,
    required this.emptyMessage,
    required this.onEdit,
  });

  final List<BookedTask> tasks;
  final bool loading;
  final String emptyMessage;
  final ValueChanged<BookedTask> onEdit;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return _EmptyState(
        message: loading ? 'Loading your tasks…' : emptyMessage,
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

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onEdit});

  final BookedTask task;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColor.primary, width: 1.2),
    ),
    child: Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: AppColor.fieldFill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.calendar_month_outlined,
            size: 21,
            color: AppColor.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.service,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'With ${task.taskerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 12.5,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              // A single line rather than a Row of three: on a narrow screen
              // the date/time would otherwise overflow past the Edit button.
              Text(
                '${task.formattedDate}   •   ${task.formattedTime}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _metaStyle,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.primary),
            ),
            child: Text(
              'Edit',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColor.primary,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  static final TextStyle _metaStyle = GoogleFonts.manrope(
    fontSize: 12,
    color: AppColor.textSecondary,
  );
}

class _ReviewList extends StatelessWidget {
  const _ReviewList({required this.reviews});

  final List<TaskReview> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const _EmptyState(message: 'You have not left any reviews yet.');
    }
    return Column(
      children: [
        for (final review in reviews)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.fieldBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.taskerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColor.sand,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${review.service} · ${review.formattedDate}',
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  review.comment,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PreviouslyHiredCard extends StatelessWidget {
  const _PreviouslyHiredCard({required this.taskers, required this.onTap});

  final List<PreviousTasker> taskers;
  final ValueChanged<PreviousTasker> onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColor.fieldBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Previously Hired',
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Taskers you have worked with in the past',
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            color: AppColor.textSecondary,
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
            ClipOval(
              child: SizedBox(
                height: 44,
                width: 44,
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
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tasker.formattedHiredOn,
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
            // Capped so a long trade name shrinks the chip's text instead of
            // squeezing the name and date out of the row.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  tasker.profession,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(fontSize: 14, color: AppColor.textSecondary),
      ),
    ),
  );
}
