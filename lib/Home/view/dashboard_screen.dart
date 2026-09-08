import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/latache_nav_bar.dart';
import 'package:latache/Messages/view/messages_screen.dart';
import 'package:latache/Profile/view/profile_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Wallet/view/wallet_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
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
    implements HomeScreenView {
  late HomeViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // The wallet balance and the notification badge appear on tabs that are
    // not the Wallet or Profile tab, so the shell warms both rather than
    // leaving Home to show a zero until those tabs are first opened.
    context.read<WalletViewModel>().boot();
    context.read<ProfileViewModel>().boot();
    // Same reasoning: `GET /api/dashboard/overview` carries the greeting, the
    // balance and the stat tiles, and those are read by Home *and* Tasks.
    _provider.bootOverview();
    // Runs after the first frame so the dashboard is painted behind the sheet
    // rather than the app opening on a grey screen with a modal on top.
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLocation());
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// First launch has no saved location, so the user is asked for one before
  /// the dashboard is usable. Once stored, this is a no-op on every later
  /// launch — which is what keeps the picker from becoming a nag screen.
  Future<void> _ensureLocation() async {
    await _provider.loadLocation();

    // A loop rather than a single call: the sheet is not dismissible while
    // mandatory, but a failed lookup closes it empty, and the app still needs
    // an answer.
    while (_provider.needsSelection) {
      if (!mounted) return;
      final UserLocation? picked = await LocationPickerSheet.show(
        context,
        mandatory: true,
      );
      if (picked == null) continue;
      await _provider.setLocation(picked);
      if (mounted) showSuccess('Showing taskers near ${picked.label}');
    }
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
      screen: const TaskerScreen(),
      item: _item(Icons.assignment_rounded, Icons.assignment_outlined, 'Tasks'),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const MessagesScreen(),
      item: _item(
        Icons.chat_bubble_rounded,
        Icons.chat_bubble_outline,
        'Messages',
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const WalletScreen(),
      item: _item(
        Icons.account_balance_wallet_rounded,
        Icons.account_balance_wallet_outlined,
        'Wallet',
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const ProfileScreen(),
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
