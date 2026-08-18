import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/latache_nav_bar.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/Navigation/router.dart' as routes;
import 'package:provider/provider.dart';

/// Shell that hosts the five bottom-nav tabs. Each tab keeps its own navigator
/// stack, so pushing inside a tab does not lose the other tabs' state.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    implements DashboardView {
  late HomeViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(dashboardView: this);
  }

  /// Every tab gets its own navigator fed by the app's `generateRoute`, so a
  /// `Navigator.of(context).pushNamed(...)` from inside a tab pushes *within*
  /// that tab and keeps the nav bar on screen.
  NavigatorConfig get _navigatorConfig =>
      NavigatorConfig(onGenerateRoute: routes.generateRoute);

  /// Active tabs use the filled icon, inactive ones the outline — the shape
  /// change reads faster than color alone.
  ItemConfig _item(IconData activeIcon, IconData inactiveIcon, String title) =>
      ItemConfig(
        icon: Icon(activeIcon),
        inactiveIcon: Icon(inactiveIcon),
        title: title,
        iconSize: 24,
        activeForegroundColor: AppColor.primary,
        inactiveForegroundColor: AppColor.textSecondary,
        // Becomes the pill behind the selected tab: a warm terracotta wash
        // that stays legible on the white bar.
        activeColorSecondary: AppColor.primary.withValues(alpha: 0.10),
        textStyle: GoogleFonts.manrope(
          fontSize: 11,
          height: 1.1,
          letterSpacing: 0.1,
        ),
      );

  List<PersistentTabConfig> _tabs() => [
    PersistentTabConfig(
      screen: const HomeScreen(),
      item: _item(Icons.home_rounded, Icons.home_outlined, 'Home'),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const TabPlaceholderScreen(
        title: 'Tasks',
        icon: Icons.assignment_outlined,
        message: 'Your task list will live here.',
      ),
      item: _item(Icons.assignment_rounded, Icons.assignment_outlined, 'Tasks'),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const TabPlaceholderScreen(
        title: 'Messages',
        icon: Icons.chat_bubble_outline,
        message: 'Conversations will live here.',
      ),
      item: _item(
        Icons.chat_bubble_rounded,
        Icons.chat_bubble_outline,
        'Messages',
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const TabPlaceholderScreen(
        title: 'Wallet',
        icon: Icons.account_balance_wallet_outlined,
        message: 'Balance, payouts and transaction history will live here.',
      ),
      item: _item(
        Icons.account_balance_wallet_rounded,
        Icons.account_balance_wallet_outlined,
        'Wallet',
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const TabPlaceholderScreen(
        title: 'Profile',
        icon: Icons.person_outline,
        message: 'Account details and settings will live here.',
      ),
      item: _item(Icons.person_rounded, Icons.person_outline, 'Profile'),
      navigatorConfig: _navigatorConfig,
    ),
  ];

  @override
  Widget build(BuildContext context) => PersistentTabView(
    controller: _provider.tabController,
    tabs: _tabs(),
    backgroundColor: AppColor.cream,
    handleAndroidBackButtonPress: true,
    stateManagement: true,
    onTabChanged: _provider.setTabIndex,
    navBarBuilder: (navBarConfig) => LatacheNavBar(
      navBarConfig: navBarConfig,
      height: 68,
      navBarDecoration: const NavBarDecoration(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
    ),
  );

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
