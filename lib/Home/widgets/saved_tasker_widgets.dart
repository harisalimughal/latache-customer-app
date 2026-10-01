import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/shimmer.dart';

/// The pieces of the saved-taskers experience: the full card on the Saved
/// Taskers screen, and the compact card and rail on Home.
///
/// A saved tasker is someone the customer has already chosen, so these lead
/// with what matters when booking a person again — who they are, what they do
/// and what they charge — and put booking one tap away. Discovery detail (the
/// distance, the skills) belongs to the search screens and is left off.

/// One saved tasker on the Saved Taskers screen.
///
/// Unhearting does not remove the card. It fades, and its actions give way to
/// a "Removed · Undo" bar, until the list is next read — so a mis-tap is
/// answered on the spot rather than by hunting for the tasker again.
class SavedTaskerCard extends StatelessWidget {
  const SavedTaskerCard({
    super.key,
    required this.tasker,
    required this.onOpen,
    required this.onBook,
    required this.onToggleSaved,
  });

  final Tasker tasker;
  final VoidCallback onOpen;
  final VoidCallback onBook;
  final VoidCallback onToggleSaved;

  bool get _saved => tasker.isFavorite;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onOpen,
    behavior: HitTestBehavior.opaque,
    child: SoftCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      borderColor: _saved ? kCardBorder : AppColor.fieldBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Faded as a block, not card and all: the Undo bar underneath has to
          // stay at full strength, since it is now the thing to press.
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _saved ? 1 : 0.5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TaskerAvatar.of(tasker, size: 58, circle: true),
                    const SizedBox(width: 12),
                    Expanded(child: _SavedIdentity(tasker: tasker)),
                    const SizedBox(width: 4),
                    SavedHeartButton(saved: _saved, onTap: onToggleSaved),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: _TrackRecord(tasker: tasker)),
                    const SizedBox(width: 10),
                    if (tasker.hourlyRate > 0)
                      HourlyRate(label: tasker.rateLabel, size: 20),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _saved
                ? _SavedActions(
                    key: const ValueKey('actions'),
                    onOpen: onOpen,
                    onBook: onBook,
                  )
                : _RemovedBar(
                    key: const ValueKey('removed'),
                    name: tasker.firstName,
                    onUndo: onToggleSaved,
                  ),
          ),
        ],
      ),
    ),
  );
}

/// The filled heart on a saved card. A padded hit area, because it sits on
/// the card's corner, where a thumb is least accurate.
class SavedHeartButton extends StatelessWidget {
  const SavedHeartButton({super.key, required this.saved, required this.onTap});

  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: saved
        ? AppLocalizations.of(context).uiRemoveFromSavedTaskers
        : AppLocalizations.of(context).uiSaveTasker,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 38,
        width: 38,
        decoration: softTint(
          AppColor.primary,
          radius: 19,
          alpha: saved ? 0.10 : 0.04,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(saved),
            size: 20,
            color: AppColor.primary,
          ),
        ),
      ),
    ),
  );
}

/// Name and badge, the trade, and where they work.
class _SavedIdentity extends StatelessWidget {
  const _SavedIdentity({required this.tasker});

  final Tasker tasker;

  /// "Home Cleaning", or "Home Cleaning · +2 more" for a tasker with several
  /// trades — the others are on the profile, one tap away.
  String get _trade {
    final int others = tasker.services.length - 1;
    if (others <= 0) return tasker.profession;
    return '${tasker.profession} · +$others more';
  }

  @override
  Widget build(BuildContext context) {
    final String area = tasker.location.displayName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A Wrap, so at large text sizes the badge drops under the name
        // instead of pushing it off the card.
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
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: AppColor.textPrimary,
              ),
            ),
            if (tasker.showsEliteBadge) EliteBadge.of(tasker),
          ],
        ),
        if (_trade.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            _trade,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColor.primary,
            ),
          ),
        ],
        if (area.isNotEmpty) ...[
          const SizedBox(height: 5),
          MetaChip(icon: Icons.place_outlined, label: area),
        ],
      ],
    );
  }
}

/// Rating with its review count, and the jobs done — the two numbers that
/// say whether someone is worth booking again.
class _TrackRecord extends StatelessWidget {
  const _TrackRecord({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      MetaChip(
        icon: Icons.star_rounded,
        // An unrated tasker says so, rather than advertising a "0.0".
        label: tasker.rating > 0
            ? tasker.reviewCount > 0
                  ? '${tasker.rating.toStringAsFixed(1)} (${tasker.reviewCount})'
                  : tasker.rating.toStringAsFixed(1)
            : 'New',
        color: const Color(0xFF9A6B21),
        background: AppColor.sand.withValues(alpha: 0.16),
        bold: true,
      ),
      if (tasker.jobsDone > 0)
        MetaChip(
          icon: Icons.task_alt_rounded,
          label: AppLocalizations.of(context).uiTasksDoneCount(tasker.jobsDone),
          background: AppColor.fieldFill,
        ),
    ],
  );
}

/// View Profile and Book Again, side by side — or stacked when a large text
/// size leaves no room for both labels.
class _SavedActions extends StatelessWidget {
  const _SavedActions({super.key, required this.onOpen, required this.onBook});

  final VoidCallback onOpen;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final bool stacked =
          constraints.maxWidth < 260 * clampedTextScale(context);
      final Widget profile = _CardButton(
        label: AppLocalizations.of(context).homeViewProfile,
        onTap: onOpen,
        filled: false,
      );
      final Widget book = _CardButton(
        label: AppLocalizations.of(context).homeBookAgain,
        icon: Icons.event_available_rounded,
        onTap: onBook,
        filled: true,
      );
      if (stacked) {
        return Column(children: [profile, const SizedBox(height: 10), book]);
      }
      return Row(
        children: [
          Expanded(child: profile),
          const SizedBox(width: 12),
          Expanded(child: book),
        ],
      );
    },
  );
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.onTap,
    required this.filled,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? Colors.white : AppColor.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: filled ? AppColor.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.primary, width: 1.3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: foreground),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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

/// Stands in for the actions once a tasker is unsaved, with the way back.
class _RemovedBar extends StatelessWidget {
  const _RemovedBar({super.key, required this.name, required this.onUndo});

  final String name;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
    decoration: BoxDecoration(
      color: AppColor.fieldFill,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColor.fieldBorder),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.heart_broken_outlined,
          size: 16,
          color: AppColor.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name.isEmpty
                ? AppLocalizations.of(context).uiRemovedFromSaved
                : AppLocalizations.of(context).uiNameRemovedFromSaved(name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: onUndo,
          style: TextButton.styleFrom(
            foregroundColor: AppColor.primary,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 36),
          ),
          child: Text(
            AppLocalizations.of(context).uiUndo,
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// "Your Saved Taskers" on Home: a horizontal strip of the people the
/// customer keeps coming back to, one tap from their profile.
///
/// Placed after the categories and before Featured Taskers: the categories are
/// how most bookings start, and this is the shortcut past them for someone who
/// already knows who they want.
class SavedTaskersRail extends StatelessWidget {
  const SavedTaskersRail({
    super.key,
    required this.taskers,
    required this.total,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<Tasker> taskers;

  /// Every saved tasker on the account, which can be more than the rail shows.
  final int total;
  final ValueChanged<Tasker> onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeading(
        title: AppLocalizations.of(context).homeYourSavedTaskers,
        subtitle: total == 1
            ? AppLocalizations.of(context).uiKeepForNextTime
            : AppLocalizations.of(context).uiBookPeopleYouTrust,
        trailing: GestureDetector(
          onTap: onSeeAll,
          child: GhostPill(
            label: total > taskers.length
                ? AppLocalizations.of(context).uiSeeAllCount(total)
                : AppLocalizations.of(context).uiSeeAll,
          ),
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        // Tall enough for two lines of name at the largest text size the app
        // allows, so no card is clipped.
        height: 168 * clampedTextScale(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          // Lets the shadows breathe instead of being cut at the strip's edge.
          clipBehavior: Clip.none,
          padding: const EdgeInsets.only(bottom: 6),
          itemCount: taskers.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) => SavedTaskerRailCard(
            tasker: taskers[index],
            onTap: () => onOpen(taskers[index]),
          ),
        ),
      ),
    ],
  );
}

/// One saved tasker on the Home rail: face first, then name, trade and the two
/// numbers that matter — rating and rate.
///
/// No heart button: the rail is a way to book, not to manage the list, and a
/// heart this close to a scrolling edge would be tapped by accident.
class SavedTaskerRailCard extends StatelessWidget {
  const SavedTaskerRailCard({
    super.key,
    required this.tasker,
    required this.onTap,
  });

  final Tasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SizedBox(
      width: 148,
      child: SoftCard(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                TaskerAvatar.of(tasker, size: 56, circle: true),
                // A small filled heart on the avatar, as the reason this person
                // is here — not a control.
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    height: 22,
                    width: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.card,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 13,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    tasker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColor.textPrimary,
                    ),
                  ),
                ),
                if (tasker.showsEliteBadge) ...[
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.verified_rounded,
                    size: 14,
                    color: Color(0xFFC98A3E),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(
              tasker.profession,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColor.textSecondary,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Color(0xFFD9A441),
                ),
                const SizedBox(width: 2),
                Text(
                  tasker.rating > 0 ? tasker.rating.toStringAsFixed(1) : 'New',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                if (tasker.hourlyRate > 0) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(
                      height: 3,
                      width: 3,
                      decoration: const BoxDecoration(
                        color: AppColor.fieldBorder,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '${tasker.rateLabel}/hr',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Placeholder for [SavedTaskerCard], cut to the same shape — avatar and
/// identity, the track record and rate, then the two buttons — so nothing
/// jumps when the list lands.
class SavedTaskerSkeleton extends StatelessWidget {
  const SavedTaskerSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    itemBuilder: (context, index) => SkeletonCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox.circle(size: 62),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLine(
                      widthFactor: index.isEven ? 0.6 : 0.45,
                      height: 14,
                    ),
                    const SizedBox(height: 8),
                    const ShimmerLine(widthFactor: 0.4, height: 11),
                    const SizedBox(height: 8),
                    const ShimmerLine(widthFactor: 0.5, height: 11),
                  ],
                ),
              ),
              const ShimmerBox.circle(size: 38),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              ShimmerBox(height: 24, width: 84, radius: 9),
              SizedBox(width: 6),
              ShimmerBox(height: 24, width: 96, radius: 9),
              Spacer(),
              ShimmerBox(height: 30, width: 52, radius: 8),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(child: ShimmerBox(height: 44, radius: 12)),
              SizedBox(width: 12),
              Expanded(child: ShimmerBox(height: 44, radius: 12)),
            ],
          ),
        ],
      ),
    ),
  );
}
