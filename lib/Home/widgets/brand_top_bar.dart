import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/view/notifications_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/locale/language_sheet.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/core/theme/theme_toggle_button.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// The brand lockup every dashboard surface opens with, and the compact
/// terracotta strip the pushed screens wear instead of the tall greeting panel.
///
/// The full [DashboardHeader] and these inner screens share [BrandBarRow], so
/// the camel, the bell and the avatar sit in exactly the same place whether the
/// user is on a tab root or five screens into a booking.

/// Logo on the left, bell and avatar on the right.
///
/// The bell counts the unread notifications and opens the feed, and the avatar
/// jumps to the Profile tab, on every screen that shows this row. Both read
/// their state from the providers rather than from each caller, so a screen
/// only has to place the row to get the live badge and the working taps.
class BrandBarRow extends StatelessWidget {
  const BrandBarRow({
    super.key,
    this.notificationCount,
    this.compact = false,
    this.onNotificationsTap,
    this.onAvatarTap,
    this.showAvatar = true,
    this.showLanguage = false,
  });

  /// Overrides the live unread count. Left null on real screens; passed only
  /// where a fixed number is wanted.
  final int? notificationCount;

  /// Shrinks the lockup for the pushed screens, where the strip is a bar
  /// rather than the page's opening panel.
  final bool compact;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onAvatarTap;

  /// Off on the Profile tab, where the avatar would only repeat the large
  /// photo below it and link to the tab already open.
  final bool showAvatar;

  /// On the Home tab only: the first screen anyone sees, signed in or not, so
  /// the language can be changed before anything else.
  final bool showLanguage;

  /// Position of the Profile tab in the dashboard's nav bar.
  static const int profileTabIndex = 4;

  @override
  Widget build(BuildContext context) {
    // Nullable lookups: this row also appears inside sheets and tests that do
    // not carry the whole provider stack, and a missing provider should cost
    // the badge, not the screen.
    final ProfileViewModel? profile = context.watch<ProfileViewModel?>();
    final HomeViewModel? home = context.read<HomeViewModel?>();
    final int count = notificationCount ?? profile?.unreadCount ?? 0;
    final ThemeController? themes = showLanguage
        ? context.read<ThemeController?>()
        : null;
    final AppLocalizations? text = showLanguage
        ? AppLocalizations.of(context)
        : null;

    return Row(
      children: [
        CamelMark(size: compact ? 38 : 44),
        const SizedBox(width: 10),
        TextLogo(height: compact ? 23 : 26, color: Colors.white),
        const Spacer(),
        if (showLanguage) ...[
          LanguageChip(compact: compact),
          SizedBox(width: compact ? 8 : 10),
        ],
        if (themes != null) ...[
          ThemeToggleButton(
            controller: themes,
            size: compact ? 34 : 38,
            radius: compact ? 11 : 13,
            semanticLabelDark: text!.themeSwitchToDark,
            semanticLabelLight: text.themeSwitchToLight,
          ),
          SizedBox(width: compact ? 8 : 10),
        ],
        GestureDetector(
          onTap: onNotificationsTap ?? () => _openNotifications(context),
          behavior: HitTestBehavior.opaque,
          child: NotificationBell(count: count, compact: compact),
        ),
        if (showAvatar) ...[
          SizedBox(width: compact ? 10 : 12),
          GestureDetector(
            onTap:
                onAvatarTap ??
                (home == null ? null : () => home.goToTab(profileTabIndex)),
            behavior: HitTestBehavior.opaque,
            child: HeaderAvatar(
              radius: compact ? 15 : 17,
              photoUrl: profile?.profile.photoUrl ?? '',
            ),
          ),
        ],
      ],
    );
  }

  /// Opens inside the current tab so the nav bar stays on screen.
  void _openNotifications(BuildContext context) => pushScreen(
    context,
    withNavBar: true,
    screen: const NotificationsScreen(),
  );
}

/// Terracotta strip at the top of a pushed screen: the brand row, and directly
/// under it the cream title bar with the back arrow.
class BrandTopBar extends StatelessWidget {
  const BrandTopBar({
    super.key,
    required this.title,
    this.notificationCount,
    this.onBack,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final int? notificationCount;
  final VoidCallback? onBack;

  /// Action on the right of the title bar ("Mark all as read", an add button).
  final Widget? trailing;

  /// Off on the tab roots, which have nothing to go back to.
  final bool showBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: AppColor.bandGradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: MaxWidthBox(
              child: BrandBarRow(
                notificationCount: notificationCount,
                compact: true,
              ),
            ),
          ),
        ),
      ),
      ScreenTitleBar(
        title: title,
        onBack: onBack,
        trailing: trailing,
        showBack: showBack,
      ),
    ],
  );
}

/// Back arrow plus screen title, on the page's cream ground.
class ScreenTitleBar extends StatelessWidget {
  const ScreenTitleBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) => GlassBar(
    edgeAtBottom: true,
    child: Padding(
    padding: EdgeInsets.fromLTRB(showBack ? 8 : 20, 10, 16, 12),
    child: MaxWidthBox(
      child: Row(
        children: [
          if (showBack)
            IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              splashRadius: 22,
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: AppColor.primary,
              ),
            ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: AppColor.primary,
              ),
            ),
          ),
          // Flexible so a wordy action ("Mark all as read") at a large text
          // scale shrinks alongside the title instead of running off the bar.
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Flexible(child: trailing!),
          ],
        ],
      ),
    ),
    ),
  );
}

/// Globe in the same glass chip as the bell; opens the language list.
class LanguageChip extends StatelessWidget {
  const LanguageChip({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 34 : 38;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).languageName,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => showLanguageSheet(context),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(compact ? 11 : 13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Icon(
            Icons.language_rounded,
            color: Colors.white,
            size: compact ? 19 : 21,
          ),
        ),
      ),
    );
  }
}

/// Bell in a translucent glass chip, with the unread count riding its corner.
class NotificationBell extends StatelessWidget {
  const NotificationBell({
    super.key,
    required this.count,
    this.compact = false,
  });

  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 34 : 38;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(compact ? 11 : 13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: compact ? 19 : 21,
          ),
        ),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              constraints: const BoxConstraints(minWidth: 18),
              decoration: BoxDecoration(
                color: AppColor.danger,
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.primaryDark, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: AppFonts.body(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The signed-in user's avatar, ringed in gold so it reads on the terracotta.
class HeaderAvatar extends StatelessWidget {
  const HeaderAvatar({super.key, this.radius = 17, this.photoUrl = ''});

  final double radius;

  /// Empty until the account has a photo, which is the common case today —
  /// the silhouette is the resting state, not an error state.
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = CircleAvatar(
      radius: radius,
      backgroundColor: AppColor.primaryDark.withValues(alpha: 0.55),
      child: Icon(Icons.person, color: Colors.white, size: radius + 2),
    );

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColor.sandLight.withValues(alpha: 0.95),
            AppColor.sand.withValues(alpha: 0.75),
          ],
        ),
      ),
      child: photoUrl.isEmpty
          ? fallback
          : ClipOval(
              child: SizedBox(
                height: radius * 2,
                width: radius * 2,
                child: CachedNetworkImage(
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
