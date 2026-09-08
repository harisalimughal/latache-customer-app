import 'package:flutter/material.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/shimmer.dart';

/// The loading shapes of the Tasks tab, cut to the widgets they stand in for.
///
/// The tab is four round trips deep on open — the next booking and all three
/// buckets — so the wait is spent drawing the page's shape rather than an
/// empty screen with a spinner over it.

/// Placeholder for the three stat tiles in the header.
///
/// It sits on the terracotta header, so it carries its own lighter base rather
/// than inheriting the page's cream one — a cream skeleton on terracotta is
/// invisible.
class StatsRowSkeleton extends StatelessWidget {
  const StatsRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    baseColor: Colors.white.withValues(alpha: 0.22),
    highlightColor: Colors.white.withValues(alpha: 0.42),
    child: Row(
      children: [
        for (int i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          const Expanded(child: _StatTileSkeleton()),
        ],
      ],
    ),
  );
}

class _StatTileSkeleton extends StatelessWidget {
  const _StatTileSkeleton();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        ShimmerBox.circle(size: 26),
        SizedBox(height: 10),
        ShimmerBox(height: 9, width: 62, radius: 4),
        SizedBox(height: 8),
        ShimmerBox(height: 16, width: 40, radius: 5),
        SizedBox(height: 6),
        ShimmerBox(height: 8, width: 30, radius: 4),
      ],
    ),
  );
}

/// Placeholder for the beige "Next Task Reminder" card: the chip, the two meta
/// lines, the headline, the body and the three buttons.
class ReminderCardSkeleton extends StatelessWidget {
  const ReminderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    baseColor: const Color(0xFFD7C3A1),
    highlightColor: const Color(0xFFF3E7D2),
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0E2CA), Color(0xFFE2CDAB)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(height: 26, width: 158, radius: 13),
          SizedBox(height: 14),
          Row(
            children: [
              ShimmerBox(height: 11, width: 86, radius: 5),
              SizedBox(width: 14),
              ShimmerBox(height: 11, width: 96, radius: 5),
            ],
          ),
          SizedBox(height: 14),
          ShimmerBox(height: 18, width: 210, radius: 6),
          SizedBox(height: 10),
          ShimmerParagraph(lines: 2, height: 10, lastLineFactor: 0.45),
          SizedBox(height: 18),
          ShimmerBox(height: 44, radius: 14),
          SizedBox(height: 10),
          ShimmerBox(height: 44, radius: 14),
          SizedBox(height: 10),
          ShimmerBox(height: 44, radius: 14),
        ],
      ),
    ),
  );
}

/// Placeholder for the booking rows under the segment bar — the date badge,
/// the title line with its status chip, and the meta chips below the rule.
class TaskListSkeleton extends StatelessWidget {
  const TaskListSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    itemBuilder: (context, index) => SkeletonCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerBox(height: 52, width: 54, radius: 15),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Service names differ in length, so the placeholders
                        // do too — a column of identical bars reads as a
                        // loading graphic rather than as a list of bookings.
                        // Fractional, so a narrow card shrinks them instead of
                        // overflowing the way a fixed width would.
                        Expanded(
                          child: ShimmerLine(
                            widthFactor: index.isEven ? 0.75 : 0.58,
                            height: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const ShimmerBox(height: 20, width: 58, radius: 10),
                      ],
                    ),
                    const SizedBox(height: 9),
                    const ShimmerLine(widthFactor: 0.45, height: 10),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(height: 1, color: kCardBorder),
          const SizedBox(height: 12),
          // A Wrap, like the meta chips it stands in for: at a large text
          // scale on a narrow phone the row has to break rather than overflow.
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: const [
              ShimmerBox(height: 11, width: 92, radius: 5),
              ShimmerBox(height: 11, width: 64, radius: 5),
              ShimmerBox(height: 11, width: 50, radius: 5),
            ],
          ),
        ],
      ),
    ),
  );
}
