import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/Wallet/model/wallet_card.dart';
import 'package:latache/Wallet/view_model/wallet_view_model.dart';
import 'package:latache/Wallet/widgets/wallet_widgets.dart';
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
          const BrandTopBar(title: 'Add Payment Method'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Connect',
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _QuickConnectRow(
                        connections: model.connections,
                        onTap: model.toggleConnection,
                      ),
                      const SizedBox(height: 28),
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
                              'Credit or Debit Card',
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
                      const FieldLabel('Cardholder Name'),
                      AppTextField(
                        controller: model.holderController,
                        hintText: 'John Doe',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.creditCardName],
                        onChanged: (_) => model.onFormChanged(),
                      ),
                      const SizedBox(height: 18),
                      const FieldLabel('Card Number'),
                      AppTextField(
                        controller: model.numberController,
                        hintText: '0000 0000 0000 0000',
                        keyboardType: TextInputType.number,
                        inputFormatters: const [CardNumberFormatter()],
                        onChanged: (_) => model.onFormChanged(),
                        // The detected network replaces the generic icon as
                        // soon as the first digit says which card this is.
                        prefix: _BrandMark(
                          brand: model.typedBrand,
                          empty: model.numberController.text.isEmpty,
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Two halves of one line: expiry and CVV are read off the
                      // same card and are short enough to share a row.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const FieldLabel('Expiry Date'),
                                AppTextField(
                                  controller: model.expiryController,
                                  hintText: 'MM/YY',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: const [ExpiryFormatter()],
                                  onChanged: (_) => model.onFormChanged(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const FieldLabel('CVV'),
                                AppTextField(
                                  controller: model.cvvController,
                                  hintText: '•••',
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                  ],
                                  onChanged: (_) => model.onFormChanged(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const InfoNote(
                        icon: Icons.shield_outlined,
                        message:
                            'Your payment information is processed securely. '
                            'We do not store full card details on our servers '
                            'to ensure your privacy and safety.',
                      ),
                      const SizedBox(height: 24),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        // Dimmed while the form is incomplete, but still
                        // tappable: tapping is how the user finds out what is
                        // missing.
                        opacity: model.canSaveCard ? 1 : 0.65,
                        child: PrimaryButton(
                          label: 'Save Payment Method',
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
      bgColor: AppColor.success,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: msg,
    );
  }
}

/// Apple Pay / Google Pay side by side, stacking when the text scale leaves no
/// room for two across.
class _QuickConnectRow extends StatelessWidget {
  const _QuickConnectRow({required this.connections, required this.onTap});

  final List<WalletConnection> connections;
  final ValueChanged<WalletConnection> onTap;

  @override
  Widget build(BuildContext context) {
    if (connections.isEmpty) return const SizedBox.shrink();

    // Apple Pay and Google Pay are the two offered on the form; stc pay is
    // managed from the Payment Methods screen where it has room.
    final List<WalletConnection> offered = connections
        .where((c) => c.id != 'stc_pay')
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool stacked =
            constraints.maxWidth < 300 * clampedTextScale(context);
        final List<Widget> tiles = [
          for (final WalletConnection connection in offered)
            ConnectionTile(
              connection: connection,
              onTap: () => onTap(connection),
            ),
        ];

        if (stacked) {
          return Column(
            children: [
              for (final Widget tile in tiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: tile,
                ),
            ],
          );
        }
        return Row(
          children: [
            for (int i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: tiles[i]),
            ],
          ],
        );
      },
    );
  }
}

/// The detected network, shown inside the card number field.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.brand, required this.empty});

  final CardBrand brand;

  /// Before the first digit there is nothing to detect, so the field shows the
  /// generic card icon rather than guessing Visa.
  final bool empty;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 16, right: 12),
    child: empty
        ? const Icon(
            Icons.credit_card_rounded,
            size: 20,
            color: AppColor.textSecondary,
          )
        : Text(
            brand.label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              color: AppColor.primary,
            ),
          ),
  );
}
