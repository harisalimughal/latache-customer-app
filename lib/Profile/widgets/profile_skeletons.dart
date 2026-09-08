import 'package:flutter/material.dart';
import 'package:latache/Utils/shimmer.dart';

/// The loading shapes of the Profile side of the app, cut to the widgets they
/// stand in for.

/// Placeholder for the notification feed: the group label and the rows under
/// it, each with its coloured icon bubble and two lines of text.
class NotificationListSkeleton extends StatelessWidget {
  const NotificationListSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerBox(height: 10, width: 46, radius: 5),
        const SizedBox(height: 14),
        for (int i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _NotificationRowSkeleton(index: i),
        ],
      ],
    ),
  );
}

class _NotificationRowSkeleton extends StatelessWidget {
  const _NotificationRowSkeleton({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => SkeletonCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerBox.circle(size: 44),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Titles differ in length, so the placeholders do too — a
                  // column of identical bars reads as a loading graphic
                  // rather than as a list of notifications.
                  Expanded(
                    child: ShimmerLine(
                      widthFactor: index.isEven ? 0.55 : 0.42,
                      height: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const ShimmerBox(height: 10, width: 58, radius: 5),
                ],
              ),
              const SizedBox(height: 11),
              const ShimmerParagraph(lines: 2, height: 10, lastLineFactor: 0.6),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Placeholder for the Personal Information form while `GET /api/auth/me`
/// answers — the avatar, then a label and a field per row.
class ProfileFormSkeleton extends StatelessWidget {
  const ProfileFormSkeleton({super.key, this.fields = 4});

  final int fields;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      children: [
        const ShimmerBox.circle(size: 96),
        const SizedBox(height: 12),
        const ShimmerBox(height: 11, width: 128, radius: 5),
        const SizedBox(height: 24),
        SkeletonCard(
          padding: const EdgeInsets.all(18),
          radius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < fields; i++) ...[
                if (i > 0) const SizedBox(height: 18),
                const ShimmerBox(height: 10, width: 84, radius: 5),
                const SizedBox(height: 9),
                const ShimmerBox(height: 46, radius: 12),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Placeholder for the saved-card faces on the Payment Methods screen.
class CardListSkeleton extends StatelessWidget {
  const CardListSkeleton({super.key, this.count = 2});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    spacing: 14,
    itemBuilder: (context, index) =>
        const ShimmerBox(height: 186, radius: 20),
  );
}

/// Placeholder for the wallet's balance panel and the two tiles beneath it.
class WalletBalanceSkeleton extends StatelessWidget {
  const WalletBalanceSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      children: [
        const ShimmerBox(height: 168, radius: 22),
        const SizedBox(height: 14),
        Row(
          children: const [
            Expanded(child: ShimmerBox(height: 96, radius: 18)),
            SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 96, radius: 18)),
          ],
        ),
      ],
    ),
  );
}

/// Placeholder for the "Recent Transactions" rows.
class TransactionListSkeleton extends StatelessWidget {
  const TransactionListSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: count,
    spacing: 12,
    itemBuilder: (context, index) => SkeletonCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const ShimmerBox.circle(size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLine(
                  widthFactor: index.isEven ? 0.55 : 0.42,
                  height: 13,
                ),
                const SizedBox(height: 8),
                const ShimmerLine(widthFactor: 0.35, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const ShimmerBox(height: 14, width: 74, radius: 6),
        ],
      ),
    ),
  );
}
