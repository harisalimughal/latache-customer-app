import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// The form behind "Add New Card": connect a one-tap provider, or type a card.
class AddPaymentMethodScreen extends StatefulWidget {
  const AddPaymentMethodScreen({super.key});

  @override
  State<AddPaymentMethodScreen> createState() => _AddPaymentMethodScreenState();
}

class _AddPaymentMethodScreenState extends State<AddPaymentMethodScreen>
    implements HomeScreenView {
  late WalletViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Clears whatever a previous visit left in the fields, so a half-typed
    // card never turns up on someone else's next attempt.
    _provider.beginAddCard();
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  Future<void> _save() async {
    final bool saved = await _provider.saveCard();
    if (saved && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final WalletViewModel model = context.watch<WalletViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(title: AppLocalizations.of(context).walletAddPaymentMethod),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.credit_card_rounded,
                            size: 21,
                            color: AppColor.primary,
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              AppLocalizations.of(context).uiCreditDebitCard,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FieldLabel(
                        AppLocalizations.of(context).uiCardholderName,
                      ),
                      AppTextField(
                        controller: model.holderController,
                        hintText: 'John Doe',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.creditCardName],
                        onChanged: (_) => model.onFormChanged(),
                      ),
                      const SizedBox(height: 18),
                      FieldLabel(AppLocalizations.of(context).uiCardDetails),
                      // Stripe's own field, not ours: the number, expiry and
                      // CVC are typed into a native view the app cannot read,
                      // so the card goes straight to Stripe. It is dressed in
                      // the same fill, border and radius as the field above.
                      //
                      // `expensiveAndroidView` is hybrid composition, and it
                      // is not optional here: under the default strategy the
                      // native view is composited into a texture, the Android
                      // keyboard never attaches to it, and the field takes a
                      // cursor but no typing.
                      CardField(
                        androidPlatformViewRenderType:
                            AndroidPlatformViewRenderType.expensiveAndroidView,
                        onCardChanged: (details) =>
                            model.onCardChanged(details?.complete ?? false),
                        enablePostalCode: false,
                        cursorColor: AppColor.primary,
                        numberHintText: '0000 0000 0000 0000',
                        expirationHintText: 'MM/YY',
                        cvcHintText: 'CVC',
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppColor.fieldFill,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          hintStyle: GoogleFonts.manrope(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: AppColor.textSecondary,
                          ),
                          border: _cardBorder(AppColor.fieldBorder),
                          enabledBorder: _cardBorder(AppColor.fieldBorder),
                          focusedBorder: _cardBorder(AppColor.primary, 1.4),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoNote(
                        icon: Icons.shield_outlined,
                        message:
                            AppLocalizations.of(context).uiPaymentSecurityNote,
                      ),
                      const SizedBox(height: 24),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        // Dimmed while the form is incomplete, but still
                        // tappable: tapping is how the user finds out what is
                        // missing.
                        opacity: model.canSaveCard ? 1 : 0.65,
                        child: PrimaryButton(
                          label: AppLocalizations.of(context).uiSavePaymentMethod,
                          height: 54,
                          loading: model.savingCard,
                          onPressed: _save,
                        ),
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

/// The card field's border, in the same shape the text fields use.
OutlineInputBorder _cardBorder(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
