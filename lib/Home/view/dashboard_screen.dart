import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/latache_nav_bar.dart';
import 'package:latache/Messages/view/messages_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/view/profile_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Tasker/view/tasker_screen.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Wallet/view/wallet_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/Navigation/router.dart' as routes;
import 'package:latache/core/account_boot.dart';
import 'package:latache/core/notifications/push_notifications.dart';
import 'package:latache/core/session.dart';
import 'package:latache/core/sign_in_gate.dart';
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
  late SessionViewModel _session;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // The wallet balance and the notification badge appear on tabs that are
    // not the Wallet or Profile tab, so the shell warms both rather than
    // leaving Home to show a zero until those tabs are first opened.
    // A guest signing in comes *back* to this screen rather than getting a new
    // one, so the account data has to be fetched when the session changes,
    // not only when the shell is built.
    _session = context.read<SessionViewModel>();
    _session.addListener(_onSessionChanged);
    // Tabs are also switched from inside the app — the header avatar opens
    // Profile, a booking confirmation opens Tasks — so those go through the
    // same gate as the nav bar.
    _provider.tabGuard = _mayOpen;
    _loadAccountData();
    // Runs after the first frame so the dashboard is painted behind the sheet
    // rather than the app opening on a grey screen with a modal on top.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureLocation();
      // The app may have been opened by tapping a notification. The dashboard
      // is the first screen that can be navigated away from, so this is where
      // that push is followed.
      if (_session.isMember) PushNotifications.shared.openLaunchMessage();
    });
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    if (_provider.tabGuard == _mayOpen) _provider.tabGuard = null;
    _provider.detach(this);
    super.dispose();
  }

  /// Fetches what belongs to an account, once there is one.
  ///
  /// Skipped entirely for a guest: these are account calls, and a guest would
  /// be firing them to be told 401 for data no screen of theirs can reach.
  /// The view models' own `boot()` guards make this safe to call again.
  void _loadAccountData() {
    // Told before anything is asked for, so the Home and Tasks tabs — built by
    // the tab view whether or not a guest can open them — do not fire the
    // overview either.
    _provider.readsAccount = _session.isMember;
    // The four account tabs. A guest does reach them: the gate bounces them
    // off, but the tab view builds the screen first, and each screen asks to
    // load from `initState`. Telling them here keeps those calls from going
    // out, and signing in re-boots any tab the guest touched — see
    // [AccountBoot].
    for (final AccountBoot tab in <AccountBoot>[
      context.read<TaskerViewModel>(),
      context.read<ChatViewModel>(),
      context.read<WalletViewModel>(),
      context.read<ProfileViewModel>(),
    ]) {
      tab.readsAccount = _session.isMember;
    }
    if (!_session.isMember) return;
    // The wallet balance and the notification badge appear on tabs that are
    // not the Wallet or Profile tab, so the shell warms both rather than
    // leaving Home to show a zero until those tabs are first opened.
    context.read<WalletViewModel>().boot();
    context.read<ProfileViewModel>().boot();
    // `GET /api/dashboard/overview` carries the greeting, the balance and the
    // stat tiles, and those are read by Home *and* Tasks.
    _provider.bootOverview();
  }

  void _onSessionChanged() {
    if (mounted) _loadAccountData();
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
      // First run: this is the customer's only location, so it is kept on the
      // account as their default address rather than only on this device.
      await _provider.setLocation(picked, save: true);
      if (mounted) {
        showSuccess(
          AppLocalizations.of(context).uiShowingTaskersNear(picked.label),
        );
      }
    }
  }

  /// What each tab beyond Home needs an account for, or empty when it is open
  /// to everyone.
  ///
  /// Home is the catalogue and stays public. The other four are a person's
  /// own bookings, messages, money and account — a guest has none of them, so
  /// the tab would open on an empty screen and a 401 rather than on anything
  /// worth showing.
  static List<String> _tabNeeds(AppLocalizations text) => <String>[
    '',
    text.uiSeeYourTasks,
    text.uiMessageYourTaskers,
    text.uiUseYourWallet,
    text.uiSeeYourProfile,
  ];

  /// Whether [index] may be opened — asked *before* the tab switches.
  ///
  /// A member may open anything, and anyone may open Home. A guest tapping an
  /// account tab is shown what they would be signing in for, and the tab does
  /// not change underneath them.
  ///
  /// It used to be asked afterwards: the tab view switched, the gate bounced
  /// the guest back to Home, and the sheet explained why. But switching is
  /// what builds a tab's screen, so by the time the guest was bounced its
  /// `initState` had already fired that tab's account calls — and the tab
  /// visibly flashed in on the way. Deciding first means the screen is never
  /// built for someone who cannot use it.
  bool _mayOpen(int index) {
    final List<String> needs_ = _tabNeeds(AppLocalizations.of(context));
    final String needs = index < needs_.length ? needs_[index] : '';
    if (needs.isEmpty || _session.isMember) return true;
    SignInGate.require(context, reason: needs);
    return false;
  }

  /// Keeps the view model's idea of the current tab in step with the tab
  /// view. Only reached for a tab [_mayOpen] allowed.
  void _onTabChanged(int index) => _provider.setTabIndex(index);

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

  List<PersistentTabConfig> _tabs(AppLocalizations text) => [
    PersistentTabConfig(
      screen: const HomeScreen(),
      item: _item(Icons.home_rounded, Icons.home_outlined, text.navHome),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const TaskerScreen(),
      item: _item(Icons.assignment_rounded, Icons.assignment_outlined, text.navTasks),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const MessagesScreen(),
      item: _item(
        Icons.chat_bubble_rounded,
        Icons.chat_bubble_outline,
        text.navMessages,
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const WalletScreen(),
      item: _item(
        Icons.account_balance_wallet_rounded,
        Icons.account_balance_wallet_outlined,
        text.navWallet,
      ),
      navigatorConfig: _navigatorConfig,
    ),
    PersistentTabConfig(
      screen: const ProfileScreen(),
      item: _item(Icons.person_rounded, Icons.person_outline, text.navProfile),
      navigatorConfig: _navigatorConfig,
    ),
  ];

  @override
  Widget build(BuildContext context) => PersistentTabView(
    controller: _provider.tabController,
    tabs: _tabs(AppLocalizations.of(context)),
    backgroundColor: AppColor.cream,
    handleAndroidBackButtonPress: true,
    stateManagement: true,
    onTabChanged: _onTabChanged,
    navBarBuilder: (navBarConfig) => LatacheNavBar(
      // Taps are vetted before the tab view hears about them, so a refused
      // tab is never switched to, and so never built.
      navBarConfig: navBarConfig.copyWith(
        onItemSelected: (index) {
          if (_mayOpen(index)) navBarConfig.onItemSelected(index);
        },
      ),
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
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}
