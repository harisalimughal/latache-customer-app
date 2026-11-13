import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view/tasker_profile_screen.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/locale/status_labels.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/sign_in_gate.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// A tasker the customer has hired before: who they are, everything the two
/// have done together, and the way to book them again.
///
/// Opened from "Previously Hired" on the Tasks tab. Built from the bookings
/// that tab has already loaded, so it opens instantly and never disagrees with
/// the lists behind it; the tasker's full profile and reviews are one tap
/// away, on the profile screen.
class HiredTaskerScreen extends StatelessWidget {
  const HiredTaskerScreen({super.key, required this.previous});

  final PreviousTasker previous;

  /// The tasker as the booking screens expect one, from the most recent job.
  /// Their rate and trade are what they charged and did last time — which is
  /// what "Book Again" means.
  static Tasker taskerFrom(Booking booking) {
    final BookingCounterparty person = booking.counterparty;
    return Tasker(
      id: person.id,
      name: person.name,
      profession: booking.serviceName,
      photoUrl: person.photoUrl,
      rating: person.rating,
      jobsDone: person.completedTasks,
      distanceKm: 0,
      hourlyRate: booking.hourlyRate,
      reviewCount: person.reviewsCount,
      isElite: person.isElite,
      eliteBadgeVisible: person.isElite,
      serviceSlug: booking.service.slug,
      currency: booking.currency,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Booking> jobs = context.watch<TaskerViewModel>().bookingsWith(
      previous.id,
    );
    final Booking? latest = jobs.isEmpty ? null : jobs.first;
    final Tasker tasker = latest == null
        ? Tasker(
            id: previous.id,
            name: previous.name,
            profession: previous.profession,
            photoUrl: previous.photoUrl,
            rating: 0,
            jobsDone: 0,
            distanceKm: 0,
            hourlyRate: 0,
          )
        : taskerFrom(latest);
    final int completed = jobs
        .where((job) => job.status == BookingStatus.completed)
        .length;

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: previous.name),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                        tasker: tasker,
                        timesHired: completed == 0 ? jobs.length : completed,
                        lastHired: previous.formattedHiredOn,
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: AppLocalizations.of(context)
                            .uiBookNameAgain(tasker.firstName),
                        icon: Icons.event_available_rounded,
                        height: 52,
                        onPressed: () => _bookAgain(context, tasker),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (latest != null) ...[
                            Expanded(
                              child: _OutlinedAction(
                                label: AppLocalizations.of(context).uiMessage,
                                icon: Icons.chat_bubble_outline_rounded,
                                onTap: () => _message(context, latest),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: _OutlinedAction(
                              label: AppLocalizations.of(context)
                                  .homeViewProfile,
                              icon: Icons.person_outline_rounded,
                              onTap: () => pushScreen(
                                context,
                                withNavBar: true,
                                screen: TaskerProfileScreen(
                                  tasker: tasker,
                                  serviceName: tasker.profession,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      SectionHeading(
                        title: AppLocalizations.of(context).uiJobsTogether,
                        subtitle: jobs.length == 1
                            ? AppLocalizations.of(context).uiOneJobBooked
                            : AppLocalizations.of(context).uiEveryJobBooked,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: softTint(
                            AppColor.primary,
                            radius: 20,
                            alpha: 0.08,
                          ),
                          child: Text(
                            '${jobs.length}',
                            style: AppFonts.body(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (jobs.isEmpty)
                        EmptyStateBox(
                          icon: Icons.history_rounded,
                          message: AppLocalizations.of(context)
                              .uiNoJobsPullDown,
                        )
                      else
                        for (final Booking job in jobs) _JobRow(job: job),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _bookAgain(BuildContext context, Tasker tasker) async {
    if (!await SignInGate.require(
      context,
      reason: AppLocalizations.of(context).uiBookATasker,
    ))
      return;
    if (!context.mounted) return;
    pushScreen(
      context,
      withNavBar: true,
      screen: BookingScheduleScreen(
        tasker: tasker,
        serviceName: tasker.profession,
      ),
    );
  }

  /// One conversation per tasker, so this opens everything said with them
  /// across every job.
  void _message(BuildContext context, Booking booking) {
    final BookingCounterparty person = booking.counterparty;
    context.read<ChatViewModel>().openWithTasker(
      ChatParticipant(
        id: person.id,
        name: person.name,
        avatar: person.photoUrl,
        role: 'tasker',
      ),
    );
    pushScreen(context, withNavBar: true, screen: const ChatScreen());
  }
}

/// Who they are, and the history in one line.
class _Header extends StatelessWidget {
  const _Header({
    required this.tasker,
    required this.timesHired,
    required this.lastHired,
  });

  final Tasker tasker;
  final int timesHired;
  final String lastHired;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(16),
    radius: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TaskerAvatar.of(tasker, size: 64, circle: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        tasker.name,
                        style: AppFonts.body(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      if (tasker.showsEliteBadge) const EliteBadge(),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tasker.profession,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (tasker.rating > 0)
                        MetaChip(
                          icon: Icons.star_rounded,
                          label: tasker.reviewCount > 0
                              ? '${tasker.rating.toStringAsFixed(1)} '
                                    '(${tasker.reviewCount})'
                              : tasker.rating.toStringAsFixed(1),
                          color: AppColor.pending,
                          background: AppColor.sand.withValues(alpha: 0.16),
                          bold: true,
                        ),
                      if (tasker.jobsDone > 0)
                        MetaChip(
                          icon: Icons.task_alt_rounded,
                          label: AppLocalizations.of(context)
                              .uiTasksDoneCount(tasker.jobsDone),
                          background: AppColor.fieldFill,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: softTint(AppColor.primary, radius: 12, alpha: 0.06),
          child: Row(
            children: [
              Icon(
                Icons.handshake_outlined,
                size: 17,
                color: AppColor.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  timesHired == 1
                      ? AppLocalizations.of(context).uiHiredOnceLast(lastHired)
                      : AppLocalizations.of(context)
                            .uiHiredTimesLast(timesHired, lastHired),
                  style: AppFonts.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.primaryDark,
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

class _OutlinedAction extends StatelessWidget {
  const _OutlinedAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: GlassContainer(radius: 14,
      height: 46,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.primary, width: 1.3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColor.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One job with them: when, what, how it ended and what it cost.
class _JobRow extends StatelessWidget {
  const _JobRow({required this.job});

  final Booking job;

  Color get _statusColor => switch (job.status) {
    BookingStatus.completed => AppColor.success,
    BookingStatus.cancelled || BookingStatus.disputed => AppColor.danger,
    BookingStatus.pending ||
    BookingStatus.awaitingPayment => AppColor.pending,
    _ => AppColor.primary,
  };

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => pushScreen(
      context,
      withNavBar: true,
      screen: TaskDetailsScreen(bookingId: job.id, seed: job),
    ),
    behavior: HitTestBehavior.opaque,
    child: SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      radius: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: softTint(AppColor.primary, radius: 12, alpha: 0.08),
            child: Column(
              children: [
                Text(
                  job.dayOfMonth,
                  style: AppFonts.body(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: AppColor.primary,
                  ),
                ),
                Text(
                  job.monthAndYear.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        job.serviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.body(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: softTint(
                        _statusColor,
                        radius: 10,
                        alpha: 0.12,
                      ),
                      child: Text(
                        job.status.localizedLabel(context),
                        style: AppFonts.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    MetaChip(
                      icon: Icons.schedule_rounded,
                      label: job.timeRangeLabel,
                    ),
                    MetaChip(icon: Icons.event_outlined, label: job.weekday),
                    MetaChip(
                      icon: Icons.payments_outlined,
                      // What it came to, once there is a total; the rate until
                      // then.
                      label: job.payment.hasTotal
                          ? job.payment.totalLabel
                          : '${job.rateLabel}/hr',
                      bold: job.payment.hasTotal,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
