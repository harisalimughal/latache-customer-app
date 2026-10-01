import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_skeletons.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/Wallet/view/add_payment_method_screen.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Wallet/widgets/wallet_widgets.dart';
import 'package:latache/core/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

/// Every way the user can pay, reached from the Wallet tab and from Profile.
///
/// One screen for both entry points: the cards live in the wallet, and Profile
/// only borrows the view rather than keeping a second copy of the list.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen>
    implements HomeScreenView {
  late WalletViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Reachable from Profile without the Wallet tab ever having been opened,
    // so the screen cannot assume the wallet has already loaded.
    _provider.boot();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  void _addCard() => pushScreen(
    context,
    withNavBar: true,
    screen: const AddPaymentMethodScreen(),
  );

  Future<void> _confirmDelete(SavedPaymentMethod card) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppLocalizations.of(context).uiRemoveCard,
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        content: Text(
          '${card.label} will no longer be available at checkout.',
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
              AppLocalizations.of(context).uiKeep,
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              AppLocalizations.of(context).uiRemove,
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w800,
                color: AppColor.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) _provider.deleteCard(card);
  }

  @override
  Widget build(BuildContext context) {
    final WalletViewModel model = context.watch<WalletViewModel>();
    // The card face shows whose card it is, and the payments endpoint does not
    // carry a name — the account holder's is the right one.
    final String holder = context.watch<ProfileViewModel>().profile.name;

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(
            title: AppLocalizations.of(context).walletPaymentMethods,
            trailing: _AddButton(onTap: _addCard),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GroupLabel(AppLocalizations.of(context).uiYourCards),
                      if (model.loading)
                        const CardListSkeleton()
                      else ...[
                        for (final SavedPaymentMethod card in model.cards)
                          CreditCardTile(
                            card: card,
                            holder: holder,
                            onLongPress: () => model.makePrimary(card),
                            onTap: () => _confirmDelete(card),
                          ),
                        if (model.cards.isEmpty)
                          EmptyStateBox(
                            icon: Icons.credit_card_off_outlined,
                            message: AppLocalizations.of(context).walletNoCards,
                          ),
                      ],
                      const SizedBox(height: 2),
                      DashedAddTile(
                        label: AppLocalizations.of(context).walletAddCard,
                        onTap: _addCard,
                      ),
                      const SizedBox(height: 20),
                      InfoNote(
                        icon: Icons.info_outline_rounded,
                        message:
                            AppLocalizations.of(context).uiCardsHint,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      height: 34,
      width: 34,
      decoration: softTint(AppColor.primary, radius: 11),
      child: const Icon(Icons.add_rounded, size: 20, color: AppColor.primary),
    ),
  );
}
