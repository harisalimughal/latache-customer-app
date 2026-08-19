import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_screen_view_model.dart';
import 'package:latache/Utils/brand_logo.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// First tab of the dashboard: greeting header with the wallet balance, a
/// service search, the category grid and the featured taskers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> implements HomeScreenView {
  final TextEditingController _searchController = TextEditingController();
  late HomeScreenViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(homeScreenView: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Everything opens inside this tab, so the nav bar stays on screen.
  void _openInTab(String title, IconData icon, String message) {
    pushScreen(
      context,
      withNavBar: true,
      screen: TabPlaceholderScreen(title: title, icon: icon, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HomeScreenViewModel model = context.watch<HomeScreenViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: RefreshIndicator(
        color: AppColor.primary,
        onRefresh: model.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _Header(model: model),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: _searchController,
                      hintText: 'What service do you need?',
                      fillColor: Colors.white,
                      borderColor: AppColor.fieldBorder,
                      borderRadius: 14,
                      textInputAction: TextInputAction.search,
                      onChanged: model.setSearchQuery,
                    ),
                    const SizedBox(height: 24),
                    if (model.categories.isNotEmpty) ...[
                      const _SectionTitle('Service Categories'),
                      const SizedBox(height: 14),
                      _CategoryGrid(
                        categories: model.categories,
                        onTap: (category) => _openInTab(
                          category.label,
                          category.icon,
                          'Taskers for ${category.label} will be listed here.',
                        ),
                      ),
                      const SizedBox(height: 26),
                    ],
                    if (model.taskers.isNotEmpty) ...[
                      Row(
                        children: [
                          const Expanded(
                            child: _SectionTitle('Featured Taskers'),
                          ),
                          GestureDetector(
                            onTap: () => _openInTab(
                              'Featured Taskers',
                              Icons.people_alt_outlined,
                              'The full tasker directory will be listed here.',
                            ),
                            child: Text(
                              'View All',
                              style: GoogleFonts.manrope(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (final tasker in model.taskers)
                        _TaskerCard(
                          tasker: tasker,
                          onTap: () => _openInTab(
                            tasker.name,
                            Icons.person_outline,
                            '${tasker.name}\'s profile and reviews will be here.',
                          ),
                        ),
                    ],
                    if (!model.hasResults && !model.loading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Nothing matches "${model.searchQuery}"',
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Terracotta panel: brand lockup, notifications, avatar, greeting, balance.
class _Header extends StatelessWidget {
  const _Header({required this.model});

  final HomeScreenViewModel model;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: AppColor.primaryGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: MaxWidthBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CamelMark(size: 44),
                  const SizedBox(width: 10),
                  const TextLogo(height: 26, color: Colors.white),
                  const Spacer(),
                  const _NotificationBell(count: 3),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                'Welcome Back ${model.userName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Here is what's happening on your trail today",
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 20),
              _BalanceCard(balance: model.balance),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(
        Icons.notifications_none_rounded,
        color: Colors.white,
        size: 26,
      ),
      if (count > 0)
        Positioned(
          right: -3,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            constraints: const BoxConstraints(minWidth: 17),
            decoration: BoxDecoration(
              color: AppColor.danger,
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.primaryDark, width: 1.5),
            ),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: AppColor.cream,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.attach_money_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Balance',
                style: GoogleFonts.manrope(
                  fontSize: 12.5,
                  color: AppColor.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                NumberFormat.currency(
                  symbol: '\$',
                  decimalDigits: 2,
                ).format(balance),
                style: GoogleFonts.manrope(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.manrope(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColor.primary,
    ),
  );
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onTap});

  final List<ServiceCategory> categories;
  final ValueChanged<ServiceCategory> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Three columns on a phone, more once there is room, and a fixed tile
      // height derived from the text size so a wrapped two-line label ("General
      // Repair") never overflows its tile.
      final double labelHeight = clampedTextScale(context) * 11.5 * 2.6;
      return GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridColumnsFor(constraints.maxWidth),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 64 + labelHeight,
        ),
        itemBuilder: (context, index) {
          final ServiceCategory category = categories[index];
          return GestureDetector(
            onTap: () => onTap(category),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColor.fieldBorder),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: AppColor.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category.icon,
                      size: 21,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      category.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _TaskerCard extends StatelessWidget {
  const _TaskerCard({required this.tasker, required this.onTap});

  final Tasker tasker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.fieldBorder),
      ),
      child: Row(
        children: [
          _TaskerAvatar(tasker: tasker),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A Wrap rather than a Row: at large text sizes the card's
                // text column gets narrow, and the Elite badge drops onto its
                // own line instead of being pushed off the card.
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
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    if (tasker.isElite)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          'Elite',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tasker.profession,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                _TaskerStats(tasker: tasker),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '\$${tasker.hourlyRate.toStringAsFixed(0)}/hr',
            maxLines: 1,
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColor.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TaskerStats extends StatelessWidget {
  const _TaskerStats({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = GoogleFonts.manrope(
      fontSize: 11.5,
      color: AppColor.textSecondary,
    );

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Icon(Icons.star_rounded, size: 14, color: AppColor.sand),
        const SizedBox(width: 3),
        Text(tasker.rating.toStringAsFixed(1), style: style),
        _Dot(style: style),
        Text('${tasker.jobsDone} jobs', style: style),
        _Dot(style: style),
        Text(
          '${tasker.distanceKm.toStringAsFixed(1)} km',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Text('•', style: style),
  );
}

class _TaskerAvatar extends StatelessWidget {
  const _TaskerAvatar({required this.tasker});

  final Tasker tasker;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      color: AppColor.primary.withValues(alpha: 0.10),
      alignment: Alignment.center,
      child: Text(
        tasker.initials,
        style: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColor.primary,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 52,
        width: 52,
        child: tasker.photoUrl.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: tasker.photoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => fallback,
                errorWidget: (context, url, error) => fallback,
              ),
      ),
    );
  }
}
