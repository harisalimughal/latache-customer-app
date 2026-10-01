import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/model/user_profile.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';

/// The pieces the Profile screens repeat: the terracotta identity panel, the
/// settings rows under it, and the avatar with its camera badge.

/// The user's photo, with an optional camera button for the screens that can
/// change it. Named for the account rather than "profile" because `Utils`
/// already has a [ProfileAvatar] used by the auth flow.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({
    super.key,
    required this.profile,
    this.size = 74,
    this.onCameraTap,
    this.preview,
  });

  final UserProfile profile;
  final double size;

  /// A photo on its way up: drawn in place of the current one, under a
  /// spinner, so the change shows the moment it is picked rather than after
  /// the upload.
  final Uint8List? preview;

  /// When null the camera badge is left off — the Profile tab shows the photo,
  /// only the form offers to change it.
  final VoidCallback? onCameraTap;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColor.sandLight.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: size * 0.5,
        color: AppColor.primary.withValues(alpha: 0.75),
      ),
    );

    return SizedBox(
      // Room for the badge, which hangs off the bottom-right of the circle.
      width: size + 8,
      height: size + 8,
      child: Stack(
        children: [
          Container(
            height: size,
            width: size,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColor.sandLight.withValues(alpha: 0.95),
                  AppColor.sand.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: ClipOval(
              child: preview != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(preview!, fit: BoxFit.cover),
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          alignment: Alignment.center,
                          child: SizedBox(
                            height: size * 0.3,
                            width: size * 0.3,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.6,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    )
                  : profile.photoUrl.isEmpty
                  ? fallback
                  : CachedNetworkImage(
                      imageUrl: profile.photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => fallback,
                      errorWidget: (context, url, error) => fallback,
                    ),
            ),
          ),
          if (onCameraTap != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: onCameraTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The terracotta panel the Profile tab opens with: the brand lockup, the
/// heading, who the user is, and the three counts that summarise their history.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.onEdit,
    this.notificationCount = 0,
  });

  final UserProfile profile;
  final VoidCallback onEdit;
  final int notificationCount;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      boxShadow: [
        BoxShadow(color: Color(0x3D7A331F), blurRadius: 24, offset: Offset(0, 10)),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -60,
            child: SoftGlow(size: 220, color: AppColor.sand.withValues(alpha: 0.30)),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BrandBarRow(notificationCount: notificationCount),
                    const SizedBox(height: 18),
                    Text(
                      AppLocalizations.of(context).navProfile,
                      style: GoogleFonts.manrope(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.4,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Identity(profile: profile, onEdit: onEdit),
                    const SizedBox(height: 18),
                    _StatsRow(profile: profile),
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

class _Identity extends StatelessWidget {
  const _Identity({required this.profile, required this.onEdit});

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AccountAvatar(profile: profile, size: 74),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A Wrap rather than a Row: at large text sizes the pencil drops
            // onto its own line instead of squeezing the name.
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: AppColor.sandLight.withValues(alpha: 0.95),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            _ContactLine(icon: Icons.mail_outline_rounded, text: profile.email),
            const SizedBox(height: 4),
            _ContactLine(icon: Icons.phone_outlined, text: profile.phone),
          ],
        ),
      ),
    ],
  );
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.75)),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ),
    ],
  );
}

/// Tasks done / reviews / rating, in three equal columns so the numbers line up
/// however long they are.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _StatTile(
          value: '${profile.tasksDone}',
          label: AppLocalizations.of(context).profileTasksDone,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _StatTile(
          value: '${profile.reviewCount}',
          label: AppLocalizations.of(context).tasksReviews,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _StatTile(
          value: profile.averageRating.toStringAsFixed(1),
          label: AppLocalizations.of(context).tasksAvgRating,
        ),
      ),
    ],
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
    ),
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -0.4,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.80),
          ),
        ),
      ],
    ),
  );
}

/// The membership card under the header: how long they have been with Latache,
/// and which tier they are on.
class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.tier, required this.since});

  final String tier;
  final String since;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColor.sand.withValues(alpha: 0.22),
          AppColor.primary.withValues(alpha: 0.10),
        ],
      ),
      border: Border.all(color: AppColor.sand.withValues(alpha: 0.35)),
    ),
    child: Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.workspace_premium_outlined,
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
                AppLocalizations.of(context).uiLatacheMember,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: AppColor.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                since,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColor.sand.withValues(alpha: 0.5)),
          ),
          child: Text(
            tier,
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The small uppercase label that opens each group of settings rows.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
    child: Text(
      label.toUpperCase(),
      style: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: AppColor.textSecondary,
      ),
    ),
  );
}

/// One tappable settings row. [danger] paints the destructive variant used by
/// Log Out, which drops the chevron since it is an action, not a doorway.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle = '',
    this.danger = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color accent = danger ? AppColor.danger : AppColor.primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SoftCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        radius: 16,
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: softTint(accent, radius: 12),
              child: Icon(icon, size: 19, color: accent),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                      color: danger ? AppColor.danger : AppColor.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (trailing == null && !danger) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.keyboard_arrow_right_rounded,
                size: 22,
                color: AppColor.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The tinted note at the foot of a screen that explains what the list above
/// is for. Quieter than a card, louder than body text.
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.message, this.icon = Icons.place_outlined});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColor.primary.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColor.primary.withValues(alpha: 0.12)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 17, color: AppColor.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The dashed "add another one" tile that closes a list of saved things.
class DashedAddTile extends StatelessWidget {
  const DashedAddTile({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColor.primary.withValues(alpha: 0.35),
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: softTint(AppColor.primary, radius: 17),
            child: const Icon(Icons.add_rounded, size: 20, color: AppColor.primary),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Label above a form field, in the form's own quieter weight.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColor.textPrimary,
      ),
    ),
  );
}

/// The account facts the login response carries that the header has no room
/// for: whether the email is verified, the role, the zip code and the birthday.
///
/// Rows with nothing behind them are dropped rather than shown blank, so a
/// sparse account gets a short card instead of a list of dashes.
class AccountDetailsCard extends StatelessWidget {
  const AccountDetailsCard({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [
      if (profile.email.isNotEmpty)
        _DetailRow(
          icon: Icons.mail_outline_rounded,
          label: AppLocalizations.of(context).profileEmail,
          value: profile.email,
          trailing: profile.isVerified ? const _VerifiedPill() : null,
        ),
      if (profile.phone.isNotEmpty)
        _DetailRow(
          icon: Icons.phone_outlined,
          label: AppLocalizations.of(context).profilePhone,
          value: profile.phone,
        ),
      if (profile.roleLabel.isNotEmpty)
        _DetailRow(
          icon: Icons.badge_outlined,
          label: AppLocalizations.of(context).profileAccountType,
          value: profile.roleLabel,
        ),
      if (profile.zipCode.isNotEmpty)
        _DetailRow(
          icon: Icons.markunread_mailbox_outlined,
          label: AppLocalizations.of(context).authZipCode,
          value: profile.zipCode,
        ),
      if (profile.formattedDateOfBirth.isNotEmpty)
        _DetailRow(
          icon: Icons.cake_outlined,
          label: AppLocalizations.of(context).profileDateOfBirth,
          value: profile.formattedDateOfBirth,
        ),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              const Divider(height: 1, thickness: 1, color: AppColor.fieldBorder),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: Row(
      children: [
        Icon(icon, size: 17, color: AppColor.primary.withValues(alpha: 0.8)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    ),
  );
}

/// Green tick against the email, straight off the account's `isVerified`.
class _VerifiedPill extends StatelessWidget {
  const _VerifiedPill();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AppColor.success.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.verified_rounded, size: 13, color: AppColor.success),
        const SizedBox(width: 4),
        Text(
          AppLocalizations.of(context).uiVerified,
          style: GoogleFonts.manrope(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: AppColor.success,
          ),
        ),
      ],
    ),
  );
}
