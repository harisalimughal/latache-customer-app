import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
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
          BrandTopBar(
            title: AppLocalizations.of(context).walletAddPaymentMethod,
          ),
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
                              style: AppFonts.body(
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
                      FieldLabel(AppLocalizations.of(context).uiCardholderName),
                      AppTextField(
                        controller: model.holderController,
                        hintText: 'John Doe',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.creditCardName],
                        onChanged: (_) => model.onFormChanged(),
                      ),
                      const SizedBox(height: 18),
                      FieldLabel(AppLocalizations.of(context).uiCardDetails),
                      // Stripe's own form, not ours: the number on its own
                      // row, expiry and CVC below it. They are typed into a
                      // native view the app cannot read, so the card goes
                      // straight to Stripe. The colours, border and radius
                      // match the field above; the font is Stripe's own, as
                      // the native view takes no font.
                      //
                      // Needs flutter_stripe 14.2.0 or later: earlier versions
                      // did not hand the Android keyboard to this native view
                      // once a Flutter field (the name above) had held it.
                      CardFormField(
                        onCardChanged: (details) =>
                            model.onCardChanged(details?.complete ?? false),
                        // Must stay on. Stripe's Android form only counts the
                        // card as complete once the postal code is valid for
                        // the chosen country, even when that field is hidden,
                        // so hiding it made the card impossible to complete.
                        // Stripe hides it for countries without postal codes.
                        enablePostalCode: true,
                        numberHintText: '0000 0000 0000 0000',
                        expirationHintText: 'MM/YY',
                        cvcHintText: 'CVC',
                        style: CardFormStyle(
                          backgroundColor: AppColor.fieldFill,
                          borderColor: AppColor.fieldBorder,
                          borderWidth: 1,
                          borderRadius: 16,
                          cursorColor: AppColor.primary,
                          textColor: AppColor.textPrimary,
                          placeholderColor: AppColor.textSecondary,
                          textErrorColor: AppColor.danger,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoNote(
                        icon: Icons.shield_outlined,
                        message: AppLocalizations.of(context)
                            .uiPaymentSecurityNote,
                      ),
                      const SizedBox(height: 24),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        // Dimmed while the form is incomplete, but still
                        // tappable: tapping is how the user finds out what is
                        // missing.
                        opacity: model.canSaveCard ? 1 : 0.65,
                        child: PrimaryButton(
                          label: AppLocalizations.of(context)
                              .uiSavePaymentMethod,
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
