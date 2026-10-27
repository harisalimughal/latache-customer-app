import 'package:latache/Utils/app_fonts.dart';

import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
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
    this.ring = true,
  });

  final UserProfile profile;
  final double size;

  /// The thin gold ring round the photo. Off where the caller draws its own.
  final bool ring;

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

    // Room for the badge, which hangs off the bottom-right of the circle —
    // only when there is one, so a photo without it stays centred.
    final double box = onCameraTap == null ? size : size + 8;
    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        children: [
          Container(
            height: size,
            width: size,
            padding: EdgeInsets.all(ring ? 2.5 : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: ring
                  ? LinearGradient(
                      colors: [
                        AppColor.sandLight.withValues(alpha: 0.95),
                        AppColor.sand.withValues(alpha: 0.7),
                      ],
                    )
                  : null,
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

/// The terracotta panel the Profile tab opens with: the brand lockup, then the
/// person — a large photo, their name in the display serif, how to reach them —
/// and the three counts that summarise their history on a frosted strip.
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
                    BrandBarRow(
                      notificationCount: notificationCount,
                      showAvatar: false,
                    ),
                    const SizedBox(height: 22),
                    _Identity(profile: profile, onEdit: onEdit),
                    const SizedBox(height: 20),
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

/// The person, centred: photo with the edit button on it, name, contact lines.
class _Identity extends StatelessWidget {
  const _Identity({required this.profile, required this.onEdit});

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Stack(
        clipBehavior: Clip.none,
        children: [
          // One clean white ring and a soft shadow lifting the photo off the
          // terracotta.
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: AccountAvatar(profile: profile, size: 96, ring: false),
          ),
          PositionedDirectional(
            end: -2,
            bottom: 2,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context).profilePersonalInformation,
              child: GestureDetector(
                onTap: onEdit,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.15),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: AppColor.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        profile.name,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.heading(
          fontSize: 30,
          height: 1.12,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 8),
      _ContactLine(icon: Icons.mail_outline_rounded, text: profile.email),
      const SizedBox(height: 4),
      _ContactLine(icon: Icons.phone_outlined, text: profile.phone),
    ],
  );
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.75)),
      const SizedBox(width: 7),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.body(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ),
    ],
  );
}

/// Tasks done / reviews / rating on one frosted strip, in three equal columns
/// so the numbers line up however long they are.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});

  final UserProfile profile;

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
              child: _StatTile(
                value: '${profile.tasksDone}',
                label: text.profileTasksDone,
              ),
            ),
            rule(),
            Expanded(
              child: _StatTile(
                value: '${profile.reviewCount}',
                label: text.tasksReviews,
              ),
            ),
            rule(),
            Expanded(
              child: _StatTile(
                value: profile.averageRating.toStringAsFixed(1),
                label: text.profileAvgRating,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: AppFonts.heading(
              fontSize: 28,
              height: 1.1,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppFonts.body(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    ),
  );
}

/// The membership card under the header: how long they have been with Latache,
/// and which tier they are on. Deep terracotta with gold type, like a card
/// that came in the post.
class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.tier, required this.since});

  final String tier;
  final String since;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColor.primaryDark, Color(0xFFB4562F)],
      ),
      boxShadow: AppShadows.primary,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The medal, huge and faint, as a watermark rather than a thing to
          // read.
          PositionedDirectional(
            end: -14,
            top: -22,
            child: Icon(
              Icons.workspace_premium_rounded,
              size: 96,
              color: AppColor.sand.withValues(alpha: 0.18),
            ),
          ),
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColor.goldGradient,
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 23,
                  color: AppColor.primaryDark,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).uiLatacheMember,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.heading(
                        fontSize: 19,
                        height: 1.15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      since,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: AppColor.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tier,
                  maxLines: 1,
                  style: AppFonts.body(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
      style: AppFonts.body(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: AppColor.textSecondary,
      ),
    ),
  );
}

/// A group of settings rows in one white card with a hairline between them,
/// under a serif title — rather than a stack of separate cards.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.label, required this.children});

  final String label;

  /// [SettingsRow]s, built with `flat: true` so they sit inside this card.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
        child: Text(
          label,
          style: AppFonts.heading(
            fontSize: 23,
            height: 1.15,
            color: AppColor.textPrimary,
          ),
        ),
      ),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kCardBorder),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 68),
                  child: Container(height: 1, color: kCardBorder),
                ),
              children[i],
            ],
          ],
        ),
      ),
    ],
  );
}

/// One tappable settings row. [danger] paints the destructive variant used by
/// Log Out, which drops the chevron since it is an action, not a doorway.
/// [flat] draws it without a card of its own, for use inside a [SettingsGroup].
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle = '',
    this.danger = false,
    this.flat = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;
  final bool flat;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color accent = danger ? AppColor.danger : AppColor.primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SoftCard(
        margin: flat ? EdgeInsets.zero : const EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: flat ? 12 : 13),
        radius: flat ? 0 : 16,
        color: flat ? Colors.transparent : Colors.white,
        borderColor: flat ? null : kCardBorder,
        shadows: flat ? const [] : AppShadows.card,
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: softTint(accent, radius: 20),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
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
                      style: AppFonts.body(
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
  const InfoNote({
    super.key,
    required this.message,
    this.icon = Icons.place_outlined,
  });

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
            style: AppFonts.body(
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
            child: const Icon(
              Icons.add_rounded,
              size: 20,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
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
      style: AppFonts.body(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColor.textPrimary,
      ),
    ),
  );
}

/// The account facts the login response carries that the header has no room
/// for: whether the email is verified, the role, and the zip code.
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
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      radius: 24,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColor.fieldBorder,
              ),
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
        Container(
          height: 34,
          width: 34,
          decoration: softTint(AppColor.primary, radius: 17, alpha: 0.08),
          child: Icon(icon, size: 16, color: AppColor.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppFonts.body(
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
                style: AppFonts.body(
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
          style: AppFonts.body(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: AppColor.success,
          ),
        ),
      ],
    ),
  );
}
