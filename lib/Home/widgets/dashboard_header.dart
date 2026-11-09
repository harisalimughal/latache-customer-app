import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Home/widgets/home_skeletons.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';

/// The terracotta panel both dashboard tabs open with.
///
/// Home and Tasks used to carry a copy of this each, which is how they drifted
/// apart. One widget now owns the greeting (over the shared [BrandBarRow]
/// lockup); each tab only supplies what hangs below the greeting through
/// [children] (the balance card, and on Tasks the stat tiles too).
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.userName,
    required this.subtitle,
    this.loading = false,
    this.notificationCount,
    this.children = const <Widget>[],
  });

  final String userName;
  final String subtitle;

  /// True while `GET /api/dashboard/overview` is still in flight. The greeting
  /// shimmers rather than printing the name cached at sign-in, which would
  /// read as a finished greeting for an account we have not confirmed yet.
  final bool loading;

  /// Overrides the live unread count. Left null on real screens — the bell
  /// reads the notification feed itself.
  final int? notificationCount;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: AppColor.bandGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      boxShadow: [
        BoxShadow(
          color: Color(0x3D7A331F),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Stack(
        children: [
          // Two washes behind the gradient so the panel has some depth instead
          // of reading as one flat sheet of terracotta.
          Positioned(
            top: -70,
            right: -60,
            child: SoftGlow(
              size: 220,
              color: AppColor.sand.withValues(alpha: 0.30),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: SoftGlow(
              size: 240,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BrandBarRow(
                      notificationCount: notificationCount,
                      showLanguage: true,
                    ),
                    const SizedBox(height: 24),
                    if (loading)
                      const GreetingSkeleton()
                    else ...[
                      Text(
                        // A guest has no name, and a member's can fail to
                        // load. "Welcome back, " with nothing after it reads
                        // as a bug, so the name is dropped rather than the
                        // sentence being left half-finished.
                        userName.trim().isEmpty
                            ? AppLocalizations.of(context).uiWelcomeToLatache
                            : AppLocalizations.of(context)
                                  .uiWelcomeBackName(userName),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.heading(
                          fontSize: 29,
                          height: 1.15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 2,
                              end: 6,
                            ),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: AppColor.sandLight.withValues(alpha: 0.9),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              subtitle,
                              style: AppFonts.body(
                                fontSize: 13,
                                height: 1.35,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    ...children,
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

/// The wallet summary that sits at the bottom of the header on both tabs.
/// [trailing] is where Tasks hangs its hand-off into the Wallet tab; Home
/// leaves it off.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    this.label,
    this.trailing,
  });

  final double balance;

  /// The balance already formatted in the currency the backend reported.
  /// Passed once `GET /api/dashboard/overview` has landed; until then the card
  /// formats [balance] itself in dollars, which is what the Wallet tab's own
  /// figure is quoted in.
  final String? label;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      // By night frosted glass on the terracotta rather than a black slab.
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppColor.isDark
            ? [
                Colors.white.withValues(alpha: 0.12),
                Colors.white.withValues(alpha: 0.05),
              ]
            : [AppColor.surface, AppColor.cream],
      ),
      border: AppColor.isDark
          ? Border.all(color: Colors.white.withValues(alpha: 0.14))
          : null,
      boxShadow: AppColor.isDark ? null : AppShadows.onHeader,
    ),
    child: Row(
      children: [
        const IconBadge(
          icon: Icons.account_balance_wallet_rounded,
          solid: true,
          size: 44,
          iconSize: 21,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).uiCurrentBalance,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: AppColor.isDark
                      ? Colors.white.withValues(alpha: 0.75)
                      : AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label ??
                      NumberFormat.currency(
                        symbol: '\$',
                        decimalDigits: 2,
                      ).format(balance),
                  maxLines: 1,
                  style: AppFonts.heading(
                    fontSize: 28,
                    height: 1.1,
                    color: AppColor.isDark ? Colors.white : AppColor.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    ),
  );
}

/// The current service location, shown under the greeting and tappable to
/// change it. Sits inside the header rather than in the page body so it reads
/// as a property of the whole dashboard, not of one list on it.
class LocationChip extends StatelessWidget {
  const LocationChip({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback onTap;

  /// True while the stored location is still being read, so the chip shows a
  /// neutral placeholder instead of "Set your location" for a frame.
  final bool loading;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.place_outlined, size: 17, color: Colors.white),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).uiServiceLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    height: 1.2,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                Text(
                  loading ? 'Locating…' : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).uiChange,
            style: AppFonts.body(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColor.sandLight,
            ),
          ),
          Icon(
            Icons.keyboard_arrow_right_rounded,
            size: 18,
            color: AppColor.sandLight,
          ),
        ],
      ),
    ),
  );
}
