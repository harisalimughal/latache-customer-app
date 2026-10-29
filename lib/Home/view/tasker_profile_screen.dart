import 'package:latache/Utils/app_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Home/widgets/tasker_services_list.dart';
import 'package:latache/Home/widgets/tasker_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/core/sign_in_gate.dart';
import 'package:provider/provider.dart';

/// Opened from "View Profile": the tasker's full story and their reviews, with
/// the rate and the booking CTA pinned to the bottom.
///
/// Backed by the shared [HomeViewModel]: the tasker arrives from the previous
/// screen so the header can paint at once, and `openProfile` fills the rest in
/// from `GET /api/taskers/:id` and `GET /api/taskers/:id/reviews`. This screen
/// needs no view model of its own.
class TaskerProfileScreen extends StatefulWidget {
  const TaskerProfileScreen({
    super.key,
    required this.tasker,
    required this.serviceName,
  });

  final Tasker tasker;

  /// Carried through so a booking started here still knows what job it is for.
  final String serviceName;

  @override
  State<TaskerProfileScreen> createState() => _TaskerProfileScreenState();
}

class _TaskerProfileScreenState extends State<TaskerProfileScreen>
    implements HomeScreenView {
  late HomeViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.openProfile(widget.tasker);
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Booking is where a guest has to become a member: everything up to here —
  /// the profile, the reviews, the rates — is theirs to read.
  Future<void> _openBooking(Tasker tasker) async {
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
        serviceName: widget.serviceName,
      ),
    );
  }

  /// A heart is stored against the account, so it needs one.
  Future<void> _toggleFavorite(HomeViewModel model, Tasker tasker) async {
    if (!await SignInGate.require(
      context,
      reason: AppLocalizations.of(context).uiSignInToSaveTaskers,
    ))
      return;
    await model.toggleFavorite(tasker);
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();
    final Tasker tasker = model.profileTasker ?? widget.tasker;
    final AppLocalizations text = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshProfile,
              child: ListView(
                padding: EdgeInsets.zero,
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  _ProfileHero(
                    tasker: tasker,
                    title: text.homeTaskerProfile,
                    onFavorite: () => _toggleFavorite(model, tasker),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
                    child: MaxWidthBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The card the user tapped already knows the name, the
                          // photo and the rate, so the profile is only skeletoned
                          // on a cold open — arriving without one, from a deep
                          // link or a favourite.
                          if (model.profileLoading && tasker.about.isEmpty)
                            const TaskerProfileSkeleton()
                          else
                            _AboutCard(tasker: tasker),
                          if (tasker.workImages.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            _SectionTitle(text.uiRecentWork),
                            const SizedBox(height: 14),
                            _WorkGallery(images: tasker.workImages),
                          ],
                          const SizedBox(height: 28),
                          // The count is the backend's total, not how many rows
                          // were fetched — a first page of twenty out of thirty
                          // should not read as "Reviews (20)".
                          _SectionTitle(
                            model.reviewsLoading
                                ? 'Reviews'
                                : 'Reviews (${model.reviewCount})',
                          ),
                          const SizedBox(height: 14),
                          if (model.reviewsLoading)
                            const ReviewSkeleton()
                          else ...[
                            for (final review in model.reviews)
                              _ReviewCard(review: review),
                            if (model.reviews.isEmpty)
                              EmptyStateBox(
                                icon: Icons.rate_review_outlined,
                                message: text.homeNoReviews,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _BookingBar(
            rateLabel: tasker.rateLabel,
            onBookNow: () => _openBooking(tasker),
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

/// The terracotta panel the page opens with: the brand bar, a back button and
/// the heart, then the person — large photo, name in the display serif, trade,
/// rating — and jobs / experience / distance on a frosted strip.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.tasker,
    required this.title,
    required this.onFavorite,
  });

  final Tasker tasker;
  final String title;
  final VoidCallback onFavorite;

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
              size: 270,
              color: AppColor.sand.withValues(alpha: 0.32),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: SoftGlow(
              size: 280,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _GlassButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          iconSize: 17,
                          label: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.heading(
                              fontSize: 24,
                              height: 1.15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _GlassButton(
                          icon: tasker.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          iconColor: tasker.isFavorite
                              ? AppColor.sandLight
                              : Colors.white,
                          iconSize: 21,
                          onTap: onFavorite,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _HeroIdentity(tasker: tasker),
                    const SizedBox(height: 20),
                    _StatsRow(tasker: tasker),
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

/// A round frosted button on the terracotta: back, and the heart.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.iconSize = 20,
    this.iconColor = Colors.white,
    this.label,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;
  final Color iconColor;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        ),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    ),
  );
}

/// Photo, name, trade and rating, centred.
class _HeroIdentity extends StatelessWidget {
  const _HeroIdentity({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
        ),
        child: TaskerAvatar.of(tasker, size: 96, circle: true),
      ),
      const SizedBox(height: 12),
      // A Wrap rather than a Row: at large text sizes the Elite badge drops
      // onto its own line instead of squeezing the name.
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            tasker.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.heading(
              fontSize: 30,
              height: 1.12,
              color: Colors.white,
            ),
          ),
          if (tasker.showsEliteBadge) EliteBadge.of(tasker),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        tasker.displayTitle,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.body(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.86),
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
        ),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.star_rounded, size: 18, color: AppColor.sand),
            Text(
              tasker.rating.toStringAsFixed(1),
              style: AppFonts.body(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              '(${tasker.reviewCount} reviews)',
              style: AppFonts.body(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Jobs / experience / distance on one frosted strip, in equal thirds so the
/// columns stay aligned whatever the numbers are.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    Widget rule() => Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.white.withValues(alpha: 0.22),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      // Stretch so the rules span the tallest column even when a label wraps
      // at large text sizes; IntrinsicHeight bounds the row first.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Stat(
                icon: Icons.work_outline_rounded,
                value: '${tasker.jobsDone}',
                label: text.homeJobsDone,
              ),
            ),
            rule(),
            Expanded(
              child: _Stat(
                icon: Icons.schedule_rounded,
                value: '${tasker.experienceYears} Years',
                label: text.homeExperience,
              ),
            ),
            rule(),
            Expanded(
              child: _Stat(
                icon: Icons.place_outlined,
                value: '${tasker.distanceKm.toStringAsFixed(1)} km',
                label: text.homeDistance,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 19, color: AppColor.sandLight),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: AppFonts.heading(
              fontSize: 24,
              height: 1.1,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppFonts.body(
            fontSize: 11.5,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    ),
  );
}

/// About, services, skills and certifications, in one white card under the
/// hero.
class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final bool hasAbout = tasker.about.isNotEmpty;
    final bool hasSkills = tasker.skills.isNotEmpty;
    final bool hasCerts = tasker.certifications.isNotEmpty;
    final bool hasServices = tasker.services.isNotEmpty;
    if (!hasAbout && !hasServices && !hasSkills && !hasCerts) {
      return const SizedBox.shrink();
    }

    return SoftCard(
      padding: const EdgeInsets.all(20),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasAbout) ...[
            _BlockTitle(text.uiAbout),
            const SizedBox(height: 8),
            Text(
              tasker.about,
              style: AppFonts.body(
                fontSize: 14,
                height: 1.6,
                color: AppColor.textSecondary,
              ),
            ),
          ],
          if (hasServices) ...[
            if (hasAbout) const SizedBox(height: 22),
            _BlockTitle(text.uiServicesOffered),
            const SizedBox(height: 4),
            TaskerServicesList(
              services: tasker.services,
              currency: tasker.currency,
            ),
          ],
          if (hasSkills) ...[
            if (hasAbout || hasServices) const SizedBox(height: 22),
            _BlockTitle(text.uiSkills),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in tasker.skills) _SkillChip(label: skill),
              ],
            ),
          ],
          if (hasCerts) ...[
            if (hasAbout || hasServices || hasSkills)
              const SizedBox(height: 22),
            Row(
              children: [
                Container(
                  height: 28,
                  width: 28,
                  decoration: softTint(
                    AppColor.primary,
                    radius: 14,
                    alpha: 0.10,
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
                    size: 16,
                    color: AppColor.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(child: _BlockTitle(text.uiCertifications)),
              ],
            ),
            const SizedBox(height: 12),
            for (final certification in tasker.certifications)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsetsDirectional.only(top: 2, end: 9),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppColor.success,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        certification,
                        style: AppFonts.body(
                          fontSize: 13.5,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// A skill, as a soft terracotta pill.
class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
    decoration: BoxDecoration(
      color: AppColor.primary.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColor.primary.withValues(alpha: 0.16)),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppFonts.body(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColor.primary,
      ),
    ),
  );
}

/// A heading for a block of the page, outside the profile card, in the serif.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppFonts.heading(
      fontSize: 24,
      height: 1.15,
      color: AppColor.textPrimary,
    ),
  );
}

/// A heading inside the profile card.
class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppFonts.heading(
      fontSize: 21,
      height: 1.15,
      color: AppColor.textPrimary,
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final TaskerReview review;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColor.primary.withValues(alpha: 0.10),
      alignment: Alignment.center,
      child: Text(
        review.authorInitials,
        style: AppFonts.body(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  height: 42,
                  width: 42,
                  child: review.authorPhotoUrl.isEmpty
                      ? fallback
                      : CachedNetworkImage(
                          imageUrl: review.authorPhotoUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => fallback,
                          errorWidget: (context, url, error) => fallback,
                        ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    Text(
                      review.postedAgo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RatingStars(rating: review.rating.toDouble()),
            ],
          ),
          const SizedBox(height: 11),
          // The sand rule gives the comment its own voice instead of it
          // running on from the header. IntrinsicHeight bounds the row so the
          // rule can stretch to the height of the quote.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  margin: const EdgeInsetsDirectional.only(end: 11),
                  decoration: BoxDecoration(
                    color: AppColor.sand.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: Text(
                    review.comment,
                    style: AppFonts.body(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColor.textSecondary,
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

/// Rate on the left, CTA on the right, pinned above the nav bar so the price
/// is never scrolled away from the button that commits to it.
class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.rateLabel, required this.onBookNow});

  /// Already formatted in the tasker's own currency.
  final String rateLabel;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      boxShadow: [
        BoxShadow(
          color: Color(0x147A331F),
          blurRadius: 22,
          offset: Offset(0, -8),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: MaxWidthBox(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).homeHourlyRate,
                    style: AppFonts.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  Text(
                    rateLabel,
                    style: AppFonts.heading(
                      fontSize: 28,
                      height: 1.1,
                      color: AppColor.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: onBookNow,
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColor.primaryGradient,
                      borderRadius: BorderRadius.circular(27),
                      boxShadow: AppShadows.primary,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context).homeBookNow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.body(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The tasker's `workImages`, in a strip that scrolls sideways so a long
/// portfolio does not push the reviews off the bottom of the page.
class _WorkGallery extends StatelessWidget {
  const _WorkGallery({required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 124,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: images.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final Widget fallback = Container(
          color: AppColor.fieldFill,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_outlined,
            size: 22,
            color: AppColor.textSecondary,
          ),
        );
        return GestureDetector(
          onTap: () => _WorkViewer.show(context, images, index),
          behavior: HitTestBehavior.opaque,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: AppShadows.card,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 124,
                width: 160,
                child: CachedNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => fallback,
                  errorWidget: (context, url, error) => fallback,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// A work photo at full size: swipe between the tasker's photos, pinch to zoom,
/// tap the cross (or the back button) to close.
///
/// Pushed on the root navigator so it covers the nav bar — a photo viewer with
/// a tab bar across the bottom reads as a page, not a photo.
class _WorkViewer extends StatefulWidget {
  const _WorkViewer({required this.images, required this.initialIndex});

  final List<String> images;
  final int initialIndex;

  static Future<void> show(
    BuildContext context,
    List<String> images,
    int index,
  ) => Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondary) => FadeTransition(
        opacity: animation,
        child: _WorkViewer(images: images, initialIndex: index),
      ),
    ),
  );

  @override
  State<_WorkViewer> createState() => _WorkViewerState();
}

class _WorkViewerState extends State<_WorkViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.images.length,
          onPageChanged: (index) => setState(() => _index = index),
          itemBuilder: (context, index) => InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: CachedNetworkImage(
                imageUrl: widget.images[index],
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image_outlined,
                  size: 44,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: MaterialLocalizations.of(context).closeButtonTooltip,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (widget.images.length > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_index + 1} / ${widget.images.length}',
                      style: AppFonts.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
