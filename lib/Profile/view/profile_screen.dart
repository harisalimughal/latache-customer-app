import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/view/tab_placeholder_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/view/personal_information_screen.dart';
import 'package:latache/Profile/view/saved_addresses_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Wallet/view/payment_methods_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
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

    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final HomeViewModel home = context.read<HomeViewModel>();
    await _provider.logOut();
    await home.clearLocation();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(routes.Login, (route) => false);
  }

  Future<bool> _askToLogOut() async {
    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Log out?',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        content: Text(
          'You will need to sign in again to book a tasker.',
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            height: 1.45,
            color: AppColor.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Log out',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w800,
                color: AppColor.danger,
              ),
            ),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();
    final WalletViewModel wallet = context.watch<WalletViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: RefreshIndicator(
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
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: MaxWidthBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MemberCard(
                      tier: model.profile.tier,
                      since: model.profile.memberSinceLabel,
                    ),
                    const SizedBox(height: 24),
                    const GroupLabel('Account'),
                    SettingsRow(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Information',
                      subtitle: 'Update your details',
                      onTap: () => _open(const PersonalInformationScreen()),
                    ),
                    SettingsRow(
                      icon: Icons.place_outlined,
                      title: 'Saved Addresses',
                      subtitle: model.addressSummary,
                      onTap: () => _open(const SavedAddressesScreen()),
                    ),
                    SettingsRow(
                      icon: Icons.credit_card_rounded,
                      title: 'Payment Methods',
                      subtitle: wallet.cardSummary,
                      onTap: () => _open(const PaymentMethodsScreen()),
                    ),
                    const SizedBox(height: 18),
                    const GroupLabel('Preferences'),
                    SettingsRow(
                      icon: Icons.shield_outlined,
                      title: 'Privacy & Security',
                      subtitle: 'Password, 2FA',
                      onTap: () => _openPlaceholder(
                        'Privacy & Security',
                        Icons.shield_outlined,
                        'Password changes and two-factor authentication will '
                        'live here.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const GroupLabel('Support'),
                    SettingsRow(
                      icon: Icons.star_outline_rounded,
                      title: 'Rate the App',
                      subtitle: 'Share your feedback',
                      onTap: () => _openPlaceholder(
                        'Rate the App',
                        Icons.star_outline_rounded,
                        'The store review prompt will open from here.',
                      ),
                    ),
                    SettingsRow(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & FAQ',
                      subtitle: 'Get help',
                      onTap: () => _openPlaceholder(
                        'Help & FAQ',
                        Icons.help_outline_rounded,
                        'Answers and a way to reach support will live here.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SettingsRow(
                      icon: Icons.logout_rounded,
                      title: 'Log Out',
                      danger: true,
                      onTap: _confirmLogOut,
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'Latache v1.0.0',
                        style: GoogleFonts.manrope(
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
