import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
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
    if (!await SignInGate.require(context, reason: AppLocalizations.of(context).uiSignInToBookTasker)) return;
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
    if (!await SignInGate.require(context, reason: AppLocalizations.of(context).uiSignInToSaveTaskers)) return;
    await model.toggleFavorite(tasker);
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel model = context.watch<HomeViewModel>();
    final Tasker tasker = model.profileTasker ?? widget.tasker;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).homeTaskerProfile),
          Expanded(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: model.refreshProfile,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  MaxWidthBox(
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
                          _ProfileCard(
                            tasker: tasker,
                            onFavorite: () => _toggleFavorite(model, tasker),
                          ),
                        if (tasker.workImages.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _SectionTitle(
                            AppLocalizations.of(context).uiRecentWork,
                          ),
                          const SizedBox(height: 14),
                          _WorkGallery(images: tasker.workImages),
                        ],
                        const SizedBox(height: 24),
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
                              message: AppLocalizations.of(context).homeNoReviews,
                            ),
                        ],
                      ],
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

/// The one big card: identity, the three stats, about, skills, certifications.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.tasker, required this.onFavorite});

  final Tasker tasker;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.all(18),
    radius: 22,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaskerAvatar.of(tasker, size: 76, circle: true),
            const SizedBox(width: 14),
            Expanded(child: _ProfileIdentity(tasker: tasker)),
            GestureDetector(
              onTap: onFavorite,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                tasker.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 22,
                color: AppColor.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(height: 1, color: kCardBorder),
        const SizedBox(height: 16),
        _StatsRow(tasker: tasker),
        const SizedBox(height: 16),
        const Divider(height: 1, color: kCardBorder),
        if (tasker.about.isNotEmpty) ...[
          const SizedBox(height: 18),
          _BlockTitle(AppLocalizations.of(context).uiAbout),
          const SizedBox(height: 8),
          Text(
            tasker.about,
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              height: 1.55,
              color: AppColor.textSecondary,
            ),
          ),
        ],
        if (tasker.skills.isNotEmpty) ...[
          const SizedBox(height: 20),
          _BlockTitle(AppLocalizations.of(context).uiSkills),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in tasker.skills) SkillTag(label: skill),
            ],
          ),
        ],
        if (tasker.certifications.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 19,
                color: AppColor.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).uiCertifications,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: AppColor.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final certification in tasker.certifications)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 6, end: 8),
                    child: Container(
                      height: 5,
                      width: 5,
                      decoration: const BoxDecoration(
                        color: AppColor.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      certification,
                      style: GoogleFonts.manrope(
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

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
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
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppColor.textPrimary,
            ),
          ),
          if (tasker.showsEliteBadge) EliteBadge.of(tasker),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        tasker.displayTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColor.textSecondary,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(Icons.star_rounded, size: 17, color: AppColor.sand),
          Text(
            tasker.rating.toStringAsFixed(1),
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColor.textPrimary,
            ),
          ),
          Text(
            '(${tasker.reviewCount} reviews)',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    ],
  );
}

/// Jobs / experience / distance. Laid out with [Expanded] thirds so the three
/// columns stay aligned whatever the numbers are.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: _Stat(
          icon: Icons.work_outline_rounded,
          value: '${tasker.jobsDone}',
          label: AppLocalizations.of(context).homeJobsDone,
        ),
      ),
      Expanded(
        child: _Stat(
          icon: Icons.schedule_rounded,
          value: '${tasker.experienceYears} Years',
          label: AppLocalizations.of(context).homeExperience,
        ),
      ),
      Expanded(
        child: _Stat(
          icon: Icons.place_outlined,
          value: '${tasker.distanceKm.toStringAsFixed(1)} km',
          label: AppLocalizations.of(context).homeDistance,
        ),
      ),
    ],
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, size: 20, color: AppColor.primary),
      const SizedBox(height: 8),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          maxLines: 1,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColor.textPrimary,
          ),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColor.textSecondary,
        ),
      ),
    ],
  );
}

/// A heading for a block of the page, outside the profile card.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: GoogleFonts.manrope(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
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
    style: GoogleFonts.manrope(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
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
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  height: 38,
                  width: 38,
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
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    Text(
                      review.postedAgo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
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
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: GoogleFonts.manrope(
              fontSize: 13,
              height: 1.5,
              color: AppColor.textSecondary,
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
      border: Border(top: BorderSide(color: kCardBorder)),
      boxShadow: [
        BoxShadow(color: Color(0x0F7A331F), blurRadius: 18, offset: Offset(0, -6)),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: MaxWidthBox(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).homeHourlyRate,
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  Text(
                    rateLabel,
                    style: GoogleFonts.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -0.5,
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
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppShadows.primary,
                    ),
                    child: Text(
                      AppLocalizations.of(context).homeBookNow,
                      style: GoogleFonts.manrope(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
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
    height: 108,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: images.length,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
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
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 108,
            width: 140,
            child: CachedNetworkImage(
              imageUrl: images[index],
              fit: BoxFit.cover,
              placeholder: (context, url) => fallback,
              errorWidget: (context, url, error) => fallback,
            ),
          ),
        );
      },
    ),
  );
}
