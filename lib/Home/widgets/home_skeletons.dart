import 'package:flutter/material.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/shimmer.dart';

/// The loading shapes of the Home side of the app, each cut to the widget it
/// stands in for.
///
/// They live together rather than beside their screens because their whole job
/// is to be indistinguishable from the real layout — when a card's padding
/// changes, its skeleton has to change with it, and that is easier to keep
/// honest when they are all in one file.

/// Placeholder for the Home tab's service category grid.
///
/// Built on the same delegate and tile height as `_CategoryGrid`, so the nine
/// tiles do not jump when the real categories arrive.
class CategoryGridSkeleton extends StatelessWidget {
  const CategoryGridSkeleton({super.key, this.count = 9});

  final int count;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final double labelHeight = clampedTextScale(context) * 11.5 * 2.6;
      return SkeletonGrid(
        count: count,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridColumnsFor(constraints.maxWidth),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 72 + labelHeight,
        ),
        itemBuilder: (context, index) => SkeletonCard(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          radius: 18,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              ShimmerBox.circle(size: 42),
              SizedBox(height: 11),
              ShimmerLine(widthFactor: 0.7, height: 9),
            ],
          ),
        ),
      );
    },
  );
}

/// Placeholder for the compact tasker rows on the Home tab.
class FeaturedTaskerSkeleton extends StatelessWidget {
  const FeaturedTaskerSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    itemBuilder: (context, index) => SkeletonCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(height: 52, width: 52, radius: 17),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Names differ in length, so the placeholders do too — a
                // column of identical bars reads as a loading graphic rather
                // than as a list of people.
                ShimmerLine(
                  widthFactor: index.isEven ? 0.55 : 0.42,
                  height: 13,
                ),
                const SizedBox(height: 8),
                const ShimmerLine(widthFactor: 0.35, height: 10),
                const SizedBox(height: 10),
                const ShimmerLine(widthFactor: 0.8, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const ShimmerBox(height: 44, width: 52, radius: 12),
        ],
      ),
    ),
  );
}

/// Placeholder for the "Available Taskers" result cards, down to the two
/// buttons at the bottom.
class TaskerResultSkeleton extends StatelessWidget {
  const TaskerResultSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    itemBuilder: (context, index) => SkeletonCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox.circle(size: 58),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLine(
                      widthFactor: index.isEven ? 0.5 : 0.62,
                      height: 15,
                    ),
                    const SizedBox(height: 9),
                    const ShimmerLine(widthFactor: 0.34, height: 11),
                    const SizedBox(height: 10),
                    const ShimmerLine(widthFactor: 0.55, height: 11),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const ShimmerBox.circle(size: 22),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: ShimmerLine(widthFactor: 0.7, height: 13)),
              SizedBox(width: 8),
              ShimmerBox(height: 34, width: 58, radius: 8),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              ShimmerBox(height: 26, width: 66, radius: 8),
              SizedBox(width: 8),
              ShimmerBox(height: 26, width: 76, radius: 8),
              SizedBox(width: 8),
              ShimmerBox(height: 26, width: 58, radius: 8),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: ShimmerBox(height: 46, radius: 12)),
              SizedBox(width: 12),
              Expanded(child: ShimmerBox(height: 46, radius: 12)),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Placeholder for the big card at the top of the tasker profile: identity,
/// the three stats, the about paragraph and the skill tags.
class TaskerProfileSkeleton extends StatelessWidget {
  const TaskerProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: SkeletonCard(
      padding: const EdgeInsets.all(18),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerBox.circle(size: 76),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLine(widthFactor: 0.62, height: 18),
                    SizedBox(height: 10),
                    ShimmerLine(widthFactor: 0.45, height: 12),
                    SizedBox(height: 10),
                    ShimmerLine(widthFactor: 0.55, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: kCardBorder),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: _StatSkeleton()),
              Expanded(child: _StatSkeleton()),
              Expanded(child: _StatSkeleton()),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: kCardBorder),
          const SizedBox(height: 18),
          const ShimmerLine(widthFactor: 0.22, height: 14),
          const SizedBox(height: 12),
          const ShimmerParagraph(lines: 4),
          const SizedBox(height: 20),
          const ShimmerLine(widthFactor: 0.18, height: 14),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              ShimmerBox(height: 28, width: 72, radius: 8),
              ShimmerBox(height: 28, width: 86, radius: 8),
              ShimmerBox(height: 28, width: 64, radius: 8),
              ShimmerBox(height: 28, width: 94, radius: 8),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StatSkeleton extends StatelessWidget {
  const _StatSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: const [
      ShimmerBox.circle(size: 20),
      SizedBox(height: 10),
      ShimmerBox(height: 14, width: 46, radius: 6),
      SizedBox(height: 6),
      ShimmerBox(height: 10, width: 58, radius: 5),
    ],
  );
}

/// Placeholder for the review cards under the profile.
class ReviewSkeleton extends StatelessWidget {
  const ReviewSkeleton({super.key, this.count = 3});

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
              const ShimmerBox.circle(size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLine(
                      widthFactor: index.isEven ? 0.42 : 0.52,
                      height: 13,
                    ),
                    const SizedBox(height: 7),
                    const ShimmerLine(widthFactor: 0.28, height: 10),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const ShimmerBox(height: 15, width: 82, radius: 6),
            ],
          ),
          const SizedBox(height: 12),
          const ShimmerParagraph(lines: 2, lastLineFactor: 0.7),
        ],
      ),
    ),
  );
}

/// Placeholder for the time-slot strip on the "Select Date & Time" step.
class TimeSlotSkeleton extends StatelessWidget {
  const TimeSlotSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) =>
            const ShimmerBox(height: 44, width: 96, radius: 12),
      ),
    ),
  );
}

/// Placeholder for a horizontal strip of chips — the filter sheet's category
/// row while the service catalogue is still loading.
class ChipRowSkeleton extends StatelessWidget {
  const ChipRowSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (int i = 0; i < count; i++)
          ShimmerBox(height: 36, width: 74 + (i % 3) * 22, radius: 18),
      ],
    ),
  );
}

/// Placeholder for the Cost Breakdown card while `POST /api/bookings/quote`
/// is in flight — five lines and a heavier total, laid out on the same card.
class CostBreakdownSkeleton extends StatelessWidget {
  const CostBreakdownSkeleton({super.key, this.lines = 5});

  final int lines;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: SkeletonCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerLine(widthFactor: 0.4, height: 14),
          const SizedBox(height: 18),
          for (int i = 0; i < lines; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              children: [
                // Labels vary in length, so the placeholders do too — a column
                // of identical bars reads as a loading graphic, not as a bill.
                // Fixed widths rather than fractions: a [ShimmerLine] needs a
                // bounded width, and a Row beside a Spacer gives it none.
                ShimmerBox(height: 11, width: i.isEven ? 104 : 84, radius: 5),
                const Spacer(),
                ShimmerBox(height: 11, width: i.isEven ? 58 : 46, radius: 5),
              ],
            ),
          ],
          const SizedBox(height: 20),
          const Divider(height: 1, color: kCardBorder),
          const SizedBox(height: 18),
          Row(
            children: const [
              ShimmerBox(height: 14, width: 112, radius: 6),
              Spacer(),
              ShimmerBox(height: 20, width: 86, radius: 6),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Placeholder for the payment picker while `GET /api/payments/methods`
/// answers: the wallet row and one card, on the same 14px rows.
class PaymentMethodSkeleton extends StatelessWidget {
  const PaymentMethodSkeleton({super.key, this.count = 2});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    itemBuilder: (context, index) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.fieldBorder),
      ),
      child: Row(
        children: [
          const ShimmerBox(height: 42, width: 42, radius: 11),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLine(widthFactor: index.isEven ? 0.5 : 0.4, height: 13),
                const SizedBox(height: 8),
                const ShimmerLine(widthFactor: 0.32, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const ShimmerBox.circle(size: 21),
        ],
      ),
    ),
  );
}

/// The greeting line and the balance card both sit on the terracotta header,
/// so they carry a translucent white base rather than the page's warm one — a
/// cream skeleton on terracotta is invisible.
Shimmer _onHeader({required Widget child}) => Shimmer(
  baseColor: Colors.white.withValues(alpha: 0.22),
  highlightColor: Colors.white.withValues(alpha: 0.42),
  child: child,
);

/// Placeholder for "Welcome back, {name}".
///
/// Shown until `GET /api/dashboard/overview` answers. The alternative is
/// printing the name cached at sign-in — or the neutral "there" — which reads
/// as a finished greeting rather than one still arriving.
class GreetingSkeleton extends StatelessWidget {
  const GreetingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _onHeader(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        ShimmerBox(height: 26, width: 214, radius: 8),
        SizedBox(height: 12),
        ShimmerBox(height: 12, width: 260, radius: 6),
      ],
    ),
  );
}

/// Placeholder for the "Current Balance" card.
///
/// The balance is the one number on the dashboard nobody should ever be shown
/// a guess at, so the card holds its shape until the real figure lands instead
/// of printing the wallet's local stand-in.
class BalanceCardSkeleton extends StatelessWidget {
  const BalanceCardSkeleton({
    super.key,
    this.trailing = false,
    this.glass = false,
  });

  /// Leaves room for the Tasks tab's "View" hand-off, so the card does not
  /// change width when the real one replaces it.
  final bool trailing;

  /// The Tasks tab's frosted strip rather than Home's white card: translucent,
  /// so it matches what replaces it on the terracotta.
  final bool glass;

  @override
  Widget build(BuildContext context) => Shimmer(
    // The white card's contents take the ordinary warm base; the frosted one
    // sits on the terracotta, so its contents are translucent white instead.
    baseColor: glass ? Colors.white.withValues(alpha: 0.22) : kSkeletonBase,
    highlightColor: glass
        ? Colors.white.withValues(alpha: 0.42)
        : kSkeletonHighlight,
    child: Container(
      padding: glass
          ? const EdgeInsets.fromLTRB(14, 12, 12, 12)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(glass ? 22 : 18),
        color: glass ? Colors.white.withValues(alpha: 0.14) : null,
        border: glass
            ? Border.all(color: Colors.white.withValues(alpha: 0.30))
            : null,
        gradient: glass
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, AppColor.cream],
              ),
        boxShadow: glass ? null : AppShadows.onHeader,
      ),
      child: Row(
        children: [
          const ShimmerBox(height: 44, width: 44, radius: 14),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerBox(height: 11, width: 96, radius: 5),
                SizedBox(height: 9),
                ShimmerBox(height: 22, width: 132, radius: 6),
              ],
            ),
          ),
          if (trailing) ...[
            const SizedBox(width: 8),
            const ShimmerBox(height: 30, width: 62, radius: 15),
          ],
        ],
      ),
    ),
  );
}
