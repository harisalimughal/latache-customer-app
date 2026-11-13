import 'package:latache/Utils/glass.dart';
import 'package:latache/core/theme/appearance_sheet.dart';
import 'package:latache/core/theme/theme_controller.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/saved_taskers_screen.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/view/my_reviews_screen.dart';
import 'package:latache/Profile/view/personal_information_screen.dart';
import 'package:latache/Profile/view/language_screen.dart';
import 'package:latache/Profile/view/privacy_security_screen.dart';
// Invite Friends row is hidden for now; uncomment with it.
// import 'package:latache/Profile/view/referrals_screen.dart';
import 'package:latache/core/rate_app.dart';
import 'package:latache/Profile/view/saved_addresses_screen.dart';
import 'package:latache/Profile/view/user_manual_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Support/view/support_screen.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/locale_controller.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Utils/app_dialog.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view/payment_methods_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:latache/core/session.dart';
import 'package:provider/provider.dart';
import 'package:latache/Navigation/router_path.dart' as routes;

/// Fifth tab: who the user is, and every door out to the settings that belong
/// to their account.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    implements HomeScreenView {
  late ProfileViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    _provider.boot();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// Everything opens inside this tab, so the nav bar stays on screen.
  void _open(Widget screen) =>
      pushScreen(context, withNavBar: true, screen: screen);

  void _openPlaceholder(String title, IconData icon, String message) =>
      _open(TabPlaceholderScreen(title: title, icon: icon, message: message));

  /// Signing out clears the stored session and the saved service location, so
  /// the next user is asked where they are rather than inheriting this one's
  /// neighbourhood.
  Future<void> _confirmLogOut() async {
    final bool confirmed = await _askToLogOut();
    if (!confirmed || !mounted) return;
    await _signOut();
  }

  /// "Rate the App": the store page, or a plain explanation while the app has
  /// no listing to point at.
  Future<void> _rateApp() async {
    final AppLocalizations text = AppLocalizations.of(context);
    if (!RateApp.isAvailable) {
      _toast(text.rateAppUnavailable, error: false);
      return;
    }
    if (!await RateApp.open() && mounted) {
      _toast(text.rateAppCouldNotOpen, error: true);
    }
  }

  void _toast(String message, {required bool error}) => ToastMessages.showToast(
    context: context,
    bgColor: error ? AppColor.danger : AppColor.brand,
    icon: Icon(
      error ? Icons.error_outline : Icons.star_rounded,
      color: Colors.white,
    ),
    text: message,
  );

  /// Leaves the account: ends the session, clears what is stored and lands on
  /// the login screen. Also what Privacy & Security calls once the server has
  /// ended this device's session by itself (a password change, or signing out
  /// everywhere), where no confirmation is wanted.
  Future<void> _signOut() async {
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final HomeViewModel home = context.read<HomeViewModel>();
    final SessionViewModel session = context.read<SessionViewModel>();
    // Before the token goes: telling the backend to stop pushing to this
    // device is an authenticated call.
    await session.leavingAccount();
    await _provider.logOut();
    await home.clearLocation();
    // Back to browsing rather than dead-ending on a login screen: the
    // catalogue is public, and someone who has just left their account is
    // exactly who might look around before deciding to come back. The login
    // screen is still where they land — they asked to sign out — but a guest
    // token is waiting behind it, so "Keep browsing" works.
    await session.signedOut();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(routes.Login, (route) => false);
  }

  /// "3 saved", or — before anyone is saved — how to start, so the row
  /// explains itself instead of reading "0".
  String _savedTaskersSummary(HomeViewModel home) {
    final AppLocalizations text = AppLocalizations.of(context);
    if (!home.savedLoaded) return text.uiYourFavouriteTaskers;
    final int count = home.savedTaskerCount;
    if (count == 0) return text.uiTapHeartToSave;
    return text.uiSavedCount(count);
  }

  Future<bool> _askToLogOut() => showConfirmDialog(
    context,
    icon: Icons.logout_rounded,
    title: AppLocalizations.of(context).profileLogOutQuestion,
    message: AppLocalizations.of(context).profileLogOutBody,
    confirmLabel: AppLocalizations.of(context).profileLogOut,
    cancelLabel: AppLocalizations.of(context).uiStaySignedIn,
    destructive: true,
  );

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();
    final WalletViewModel wallet = context.watch<WalletViewModel>();
    // The saved taskers live on Home's view model, which already loaded them
    // for the hearts — so the count here is free, and moves with every heart.
    final HomeViewModel home = context.watch<HomeViewModel>();
    // Optional: the app always provides one, but a screen should not fall
    // over in a harness that has not. Its only use here is the subtitle.
    final LocaleController? locales = context.watch<LocaleController?>();
    final AppLocalizations text = AppLocalizations.of(context);
    final ThemeController? themes = context.watch<ThemeController?>();

    return Scaffold(
      backgroundColor: AppColor.page,
      body: GlassPage(child: RefreshIndicator(
        color: AppColor.primary,
        onRefresh: model.refresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ProfileHeader(
              profile: model.profile,
              onEdit: () => _open(const PersonalInformationScreen()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MemberCard(
                      tier: model.profile.tier,
                      since: model.profile.memberSinceLabel,
                    ),
                    const SizedBox(height: 18),
                    AccountDetailsCard(profile: model.profile),
                    const SizedBox(height: 28),
                    SettingsGroup(
                      label: text.profileAccount,
                      children: [
                        SettingsRow(
                          flat: true,
                          icon: Icons.person_outline_rounded,
                          title: text.profilePersonalInformation,
                          subtitle: text.profilePersonalInformationSubtitle,
                          onTap: () => _open(const PersonalInformationScreen()),
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.place_outlined,
                          title: text.profileSavedAddresses,
                          subtitle: model.addressSummary,
                          onTap: () => _open(const SavedAddressesScreen()),
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.star_outline_rounded,
                          title: text.myReviewsTitle,
                          subtitle: text.myReviewsRowSubtitle,
                          onTap: () => _open(const MyReviewsScreen()),
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.favorite_border_rounded,
                          title: text.profileSavedTaskers,
                          subtitle: _savedTaskersSummary(home),
                          onTap: () => _open(const SavedTaskersScreen()),
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.credit_card_rounded,
                          title: text.profilePaymentMethods,
                          subtitle: wallet.cardSummary,
                          onTap: () => _open(const PaymentMethodsScreen()),
                        ),
                        // Invite Friends is hidden for now. The backend and the
                        // screen (ReferralsScreen) are ready; uncomment this row
                        // to bring it back.
                        // SettingsRow(
                        //   flat: true,
                        //   icon: Icons.card_giftcard_rounded,
                        //   title: text.referralTitle,
                        //   subtitle: text.referralRowSubtitle,
                        //   onTap: () => _open(const ReferralsScreen()),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    SettingsGroup(
                      label: text.profilePreferences,
                      children: [
                        SettingsRow(
                          flat: true,
                          icon: Icons.translate_rounded,
                          title: text.languageName,
                          subtitle: (locales?.current ?? AppLocale.fallback)
                              .nativeName,
                          onTap: () => _open(const LanguageScreen()),
                        ),
                        // Hidden until every screen follows the theme; see
                        // docs/DARK_THEME.md.
                        if (kDarkModeReady && themes != null)
                          SettingsRow(
                            flat: true,
                            icon: Icons.dark_mode_outlined,
                            title: text.appearanceTitle,
                            subtitle: appearanceLabel(text, themes.preference),
                            onTap: () => showAppearanceSheet(context),
                          ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.shield_outlined,
                          title: text.profilePrivacy,
                          subtitle: text.profilePrivacySubtitle,
                          onTap: () => _open(
                            PrivacySecurityScreen(onSessionEnded: _signOut),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    SettingsGroup(
                      label: text.profileSupport,
                      children: [
                        SettingsRow(
                          flat: true,
                          icon: Icons.menu_book_rounded,
                          title: text.manualRowTitle,
                          subtitle: text.manualRowSubtitle,
                          onTap: () => _open(const UserManualScreen()),
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.star_outline_rounded,
                          title: text.profileRateApp,
                          subtitle: text.profileRateAppSubtitle,
                          onTap: _rateApp,
                        ),
                        SettingsRow(
                          flat: true,
                          icon: Icons.support_agent_rounded,
                          title: text.profileHelp,
                          subtitle: text.profileHelpSubtitle,
                          onTap: () => _open(const SupportScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    _LogOutButton(
                      label: text.profileLogOut,
                      onTap: _confirmLogOut,
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'Latache v1.0.0',
                        style: AppFonts.body(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      )),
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

/// Sign out: an outlined red pill on its own, apart from the settings, since
/// it is an action rather than a doorway.
class _LogOutButton extends StatelessWidget {
  const _LogOutButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColor.danger.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColor.danger.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 19, color: AppColor.danger),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
