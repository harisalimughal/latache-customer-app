import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';

/// The pieces every tasker-facing surface repeats: the avatar, the Elite
/// badge, the star row, the skill tags and the summary card that heads the
/// booking screens. Kept in one place so the Home list, the profile, the
/// schedule step and the confirmation all describe a tasker identically.

/// Tasker photo in its gold-to-terracotta ring. [circle] switches between the
/// rounded square used in lists and the round portrait used on the profile.
class TaskerAvatar extends StatelessWidget {
  const TaskerAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    this.size = 52,
    this.circle = false,
  });

  TaskerAvatar.of(
    Tasker tasker, {
    super.key,
    this.size = 52,
    this.circle = false,
  }) : photoUrl = tasker.photoUrl,
       initials = tasker.initials;

  final String photoUrl;
  final String initials;
  final double size;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final double outerRadius = circle ? size : size * 0.33;
    final double innerRadius = circle ? size : size * 0.27;

    final Widget fallback = Container(
      color: AppColor.primary.withValues(alpha: 0.10),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.manrope(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(outerRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColor.sand.withValues(alpha: 0.55),
            AppColor.primary.withValues(alpha: 0.20),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: SizedBox(
          height: size,
          width: size,
          child: photoUrl.isEmpty
              ? fallback
              : CachedNetworkImage(
                  imageUrl: photoUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => fallback,
                  errorWidget: (context, url, error) => fallback,
                ),
        ),
      ),
    );
  }
}

/// Gold badge on the taskers the marketplace is promoting. [label] carries
/// the tier the backend named ("Gold"), falling back to a plain "Elite".
class EliteBadge extends StatelessWidget {
  const EliteBadge({super.key, this.label = 'Elite'});

  EliteBadge.of(Tasker tasker, {super.key}) : label = tasker.eliteTier.label;

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(7, 3, 9, 3),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [AppColor.sand, Color(0xFFC98A3E)]),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.verified_rounded, size: 11, color: Colors.white),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Filled star row for a rating out of five.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 15});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List<Widget>.generate(
      5,
      (index) => Icon(
        // A half-filled star reads as a smudge at this size, so the fifth
        // star only lights up once the rating has actually reached it.
        index < rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
        size: size,
        color: AppColor.sand,
      ),
    ),
  );
}

/// One skill tag ("Wiring"). Sand-tinted chips on the result cards, plain
/// cream on the profile where they appear in bulk.
class SkillTag extends StatelessWidget {
  const SkillTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColor.fieldFill,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: kCardBorder),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.manrope(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: AppColor.textPrimary,
      ),
    ),
  );
}

/// The "who you are booking" card that heads the schedule screen: photo, name,
/// trade and rate on one line.
class TaskerSummaryCard extends StatelessWidget {
  const TaskerSummaryCard({super.key, required this.tasker, this.margin});

  final Tasker tasker;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => SoftCard(
    margin: margin,
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        TaskerAvatar.of(tasker, size: 52, circle: true),
        const SizedBox(width: 12),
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
              const SizedBox(height: 3),
              Text(
                tasker.profession,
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
        const SizedBox(width: 8),
        HourlyRate(label: tasker.rateLabel),
      ],
    ),
  );
}

/// The hourly rate, stacked so the number carries and the unit stays quiet.
class HourlyRate extends StatelessWidget {
  const HourlyRate({
    super.key,
    required this.label,
    this.size = 22,
    this.alignment = CrossAxisAlignment.end,
  });

  /// Already formatted, in the currency the tasker's page was priced in —
  /// `Tasker.rateLabel`. The widget does not assume dollars.
  final String label;
  final double size;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignment,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        maxLines: 1,
        style: GoogleFonts.manrope(
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1.05,
          letterSpacing: -0.5,
          color: AppColor.primary,
        ),
      ),
      Text(
        AppLocalizations.of(context).uiPerHourShort,
        maxLines: 1,
        style: GoogleFonts.manrope(
          fontSize: size * 0.5,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: AppColor.textSecondary,
        ),
      ),
    ],
  );
}
