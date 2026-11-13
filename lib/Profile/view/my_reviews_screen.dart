import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:flutter/material.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart' show ChatAvatar;
import 'package:latache/Profile/model/profile_review.dart';
import 'package:latache/Profile/view_model/my_reviews_view_model.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/widgets/review_sheet.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/relative_time.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Profile → My Reviews: what taskers wrote about the customer, with the
/// average and how the stars are spread, and the reviews the customer wrote,
/// which they can change or remove.
class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key, this.viewModel});

  /// For tests; the app builds its own.
  final MyReviewsViewModel? viewModel;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<MyReviewsViewModel>(
    create: (_) => (viewModel ?? MyReviewsViewModel())..init(),
    child: const _MyReviewsBody(),
  );
}

class _MyReviewsBody extends StatefulWidget {
  const _MyReviewsBody();

  @override
  State<_MyReviewsBody> createState() => _MyReviewsBodyState();
}

class _MyReviewsBodyState extends State<_MyReviewsBody> {
  final ScrollController _scroll = ScrollController();

  MyReviewsViewModel get _model => context.read<MyReviewsViewModel>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _model.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String message, {required bool ok}) {
    if (message.isEmpty || !mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: ok ? AppColor.success : AppColor.danger,
      icon: Icon(ok ? Icons.check_circle_outline : Icons.error_outline, color: Colors.white),
      text: message,
    );
  }

  void _openTask(ProfileReview review) {
    if (review.bookingId.isEmpty) return;
    pushScreen(context, withNavBar: true, screen: TaskDetailsScreen(bookingId: review.bookingId));
  }

  Future<void> _edit(ProfileReview review) async {
    final ({int rating, String comment})? result = await ReviewSheet.show(
      context,
      taskerName: review.recipient.name.split(' ').first,
      initialRating: review.rating,
      initialComment: review.comment,
    );
    if (result == null) return;
    final outcome = await _model.edit(review, rating: result.rating, comment: result.comment);
    _toast(outcome.message, ok: outcome.ok);
  }

  Future<void> _delete(ProfileReview review) async {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          text.myReviewsDeleteTitle,
          style: AppFonts.body(fontSize: 18, fontWeight: FontWeight.w800, color: AppColor.textPrimary),
        ),
        content: Text(
          text.myReviewsDeleteBody,
          style: AppFonts.body(fontSize: 14, color: AppColor.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(text.actionCancel, style: AppFonts.body(fontWeight: FontWeight.w700, color: AppColor.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(text.myReviewsDelete, style: AppFonts.body(fontWeight: FontWeight.w800, color: AppColor.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final outcome = await _model.delete(review);
    _toast(outcome.message, ok: outcome.ok);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final MyReviewsViewModel model = context.watch<MyReviewsViewModel>();
    final bool aboutMe = model.view == ReviewsView.aboutMe;
    final Widget? summary = aboutMe && model.reviewCount > 0
        ? _RatingSummary(
            average: model.averageRating,
            total: model.reviewCount,
            breakdown: model.ratingBreakdown,
            selected: model.ratingFilter,
            onSelect: model.filter,
          )
        : null;

    final Widget empty = model.loading
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: AppSpinner()),
          )
        : model.error != null
        ? Column(
            children: [
              EmptyStateBox(icon: Icons.cloud_off_rounded, message: model.error!),
              TextButton(onPressed: model.refresh, child: Text(text.actionRetry)),
            ],
          )
        : EmptyStateBox(
            icon: Icons.star_outline_rounded,
            message: !aboutMe
                ? text.myReviewsEmptyWritten
                : model.ratingFilter != null
                ? text.myReviewsNoneWithStars(model.ratingFilter!)
                : text.myReviewsEmptyAboutMe,
          );

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(title: text.myReviewsTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: MaxWidthBox(
              child: Row(
                children: [
                  Expanded(
                    child: _Segment(
                      label: text.myReviewsAboutMe,
                      selected: aboutMe,
                      onTap: () => model.select(ReviewsView.aboutMe),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Segment(
                      label: text.myReviewsIWrote,
                      selected: !aboutMe,
                      onTap: () => model.select(ReviewsView.written),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refresh,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ?summary,
                        if (model.items.isEmpty) empty,
                        for (final ProfileReview review in model.items)
                          _ReviewTile(
                            review: review,
                            person: aboutMe ? review.author : review.recipient,
                            eyebrow: aboutMe ? null : text.myReviewsYouReviewed,
                            onOpenTask: () => _openTask(review),
                            onEdit: !aboutMe && review.canEdit && !model.busy ? () => _edit(review) : null,
                            onDelete: !aboutMe && review.canEdit && !model.busy ? () => _delete(review) : null,
                          ),
                        if (model.loadingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: AppSpinner()),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColor.brand : AppColor.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColor.primary : AppColor.cardBorder),
        ),
        child: Text(
          label,
          style: AppFonts.body(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColor.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// The average and how the stars are spread. Tapping a row shows only those
/// reviews; tapping it again shows them all.
class _RatingSummary extends StatelessWidget {
  const _RatingSummary({
    required this.average,
    required this.total,
    required this.breakdown,
    required this.selected,
    required this.onSelect,
  });

  final double average;
  final int total;
  final Map<int, int> breakdown;
  final int? selected;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                average.toStringAsFixed(1),
                style: AppFonts.body(fontSize: 36, fontWeight: FontWeight.w800, height: 1, color: AppColor.textPrimary),
              ),
              const SizedBox(height: 6),
              StarRatingInput(rating: average.round(), size: 14),
              const SizedBox(height: 4),
              Text(
                text.myReviewsCount(total),
                style: AppFonts.body(fontSize: 11.5, color: AppColor.textSecondary),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                for (final int stars in const [5, 4, 3, 2, 1])
                  Semantics(
                    button: true,
                    selected: selected == stars,
                    label: text.uiStarsCount(stars),
                    child: InkWell(
                      key: ValueKey('breakdown-$stars'),
                      onTap: () => onSelect(stars),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: selected != null && selected != stars ? 0.45 : 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 12,
                                child: Text(
                                  '$stars',
                                  style: AppFonts.body(fontSize: 12, fontWeight: FontWeight.w800, color: AppColor.textSecondary),
                                ),
                              ),
                              Icon(Icons.star_rounded, size: 13, color: AppColor.sand),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: total == 0 ? 0 : (breakdown[stars] ?? 0) / total,
                                    minHeight: 7,
                                    backgroundColor: AppColor.tanLight,
                                    color: selected == stars ? AppColor.primary : AppColor.sand,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 22,
                                child: Text(
                                  '${breakdown[stars] ?? 0}',
                                  textAlign: TextAlign.end,
                                  style: AppFonts.body(fontSize: 12, fontWeight: FontWeight.w700, color: AppColor.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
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
}

/// One review: the person, when, the stars with their word, the words in a
/// panel of their own, and a way to the task it was about.
class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    required this.review,
    required this.person,
    required this.onOpenTask,
    this.eyebrow,
    this.onEdit,
    this.onDelete,
  });

  final ProfileReview review;
  final ReviewPerson person;
  final String? eyebrow;
  final VoidCallback onOpenTask;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  static List<String> _words(AppLocalizations text) => [
    text.uiRatingPoor,
    text.uiRatingCouldBeBetter,
    text.uiRatingGood,
    text.uiRatingGreat,
    text.uiRatingExcellent,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final String name = person.name.isEmpty ? text.myReviewsSomeone : person.name;
    final bool dated = review.createdAt.millisecondsSinceEpoch > 0;
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChatAvatar(photoUrl: person.avatar, initials: person.initials, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null)
                      Text(
                        eyebrow!,
                        style: AppFonts.body(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColor.textSecondary),
                      ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(fontSize: 15, fontWeight: FontWeight.w800, color: AppColor.textPrimary),
                    ),
                    if (dated)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${DateFormat.yMMMd(locale).format(review.createdAt)} · ${shortRelativeTime(review.createdAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.body(fontSize: 12, color: AppColor.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColor.blush, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StarRatingInput(rating: review.rating, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: AppFonts.body(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColor.primaryDark),
                    ),
                  ],
                ),
              ),
              if (review.rating >= 1 && review.rating <= 5) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _words(text)[review.rating - 1],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(fontSize: 13, fontWeight: FontWeight.w800, color: AppColor.primary),
                  ),
                ),
              ],
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: BoxDecoration(color: AppColor.tanLight, borderRadius: BorderRadius.circular(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote_rounded, size: 18, color: AppColor.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      review.comment,
                      style: AppFonts.body(fontSize: 14, height: 1.5, color: AppColor.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (review.bookingId.isNotEmpty || onEdit != null || onDelete != null) ...[
            Divider(height: 22, color: AppColor.cardBorder),
            Row(
              children: [
                Expanded(
                  child: review.bookingId.isEmpty
                      ? const SizedBox.shrink()
                      : InkWell(
                          onTap: onOpenTask,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Icon(Icons.assignment_outlined, size: 17, color: AppColor.primary),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    text.myReviewsViewTask,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.body(fontSize: 13, fontWeight: FontWeight.w800, color: AppColor.primary),
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded, size: 18, color: AppColor.primary),
                              ],
                            ),
                          ),
                        ),
                ),
                if (onEdit != null)
                  _ActionChip(icon: Icons.edit_outlined, label: text.myReviewsEditShort, color: AppColor.primary, onTap: onEdit!),
                if (onDelete != null) ...[
                  const SizedBox(width: 8),
                  _ActionChip(icon: Icons.delete_outline_rounded, label: text.myReviewsDeleteShort, color: AppColor.danger, onTap: onDelete!),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A small tinted button on a review: Edit, or Delete.
class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(label, style: AppFonts.body(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    ),
  );
}
