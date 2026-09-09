import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Home/widgets/brand_top_bar.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Profile/widgets/profile_widgets.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// The places a booking can be sent to.
///
/// Choosing a default here also points the app-wide service location at it, so
/// the tasker search on Home and the address on the booking form follow the
/// user's choice without them having to set it twice.
class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen>
    implements HomeScreenView {
  late ProfileViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(view: this);
    // Re-read the list every time the screen opens, rather than trusting the
    // copy the Profile tab fetched at launch. An address can be added from
    // outside this screen — the Home tab keeps a first-run location as one —
    // and the account is shared with other devices, so what this view model
    // last saw is not necessarily what the account now holds.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _provider.refreshAddresses(),
    );
  }

  @override
  void dispose() {
    _provider.detach(this);
    super.dispose();
  }

  /// New addresses come from the same picker the rest of the app uses, so a
  /// saved address always carries a real, resolvable place.
  Future<void> _addAddress() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null) return;
    await _provider.addAddress(location: picked);
  }

  /// Tapping a row makes it the default, here and app-wide. The service
  /// location only moves once the backend has accepted the change, so the
  /// tasker search is never pointed at an address that failed to save.
  Future<void> _makeDefault(SavedAddress address) async {
    if (address.isDefault) return;
    final HomeViewModel home = context.read<HomeViewModel>();
    final UserLocation? location = await _provider.setDefaultAddress(address);
    if (location != null) await home.setLocation(location);
  }

  Future<void> _rename(SavedAddress address) async {
    final TextEditingController controller = TextEditingController(
      text: address.label,
    );
    final String? label = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Rename address',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColor.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Home, Office, Mum’s place…',
            hintStyle: GoogleFonts.manrope(
              fontSize: 14,
              color: AppColor.textSecondary,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColor.primary, width: 1.4),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(
              'Save',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w800,
                color: AppColor.primary,
              ),
            ),
          ),
        ],
      ),
    );
    controller.dispose();
    if (label != null && label.isNotEmpty) {
      await _provider.renameAddress(address, label);
    }
  }

  Future<void> _confirmDelete(SavedAddress address) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove ${address.label}?',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        content: Text(
          address.fullAddress,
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
              'Keep',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Remove',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w800,
                color: AppColor.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // Whether the app is currently sending taskers here has to be read before
    // the row goes, while there is still something to compare against.
    final HomeViewModel home = context.read<HomeViewModel>();
    final bool wasServiceLocation = address.matches(home.location);

    if (!await _provider.deleteAddress(address)) return;
    if (!wasServiceLocation) return;

    // The app was pointed at the address just deleted. Left alone it would go
    // on showing it — and outlive a restart, since `loadLocation()` prefers
    // the stored copy over the account. Move to whatever is now the default,
    // or ask again when nothing is left.
    final SavedAddress? next = _provider.defaultAddress;
    if (next != null) {
      await home.setLocation(next.toUserLocation());
      return;
    }

    // Nothing left to fall back to. The app cannot show taskers, price a job
    // or send anyone anywhere without a location, so it asks now rather than
    // carrying on in a state it cannot serve.
    await home.forgetLocation();
    if (mounted) await _askForLocation(home);
  }

  /// Asks until there is an answer — the same mandatory loop the dashboard
  /// runs on first launch, because the app is in the same state: it has
  /// nowhere to work.
  ///
  /// The sheet is not dismissible while mandatory, but a failed lookup closes
  /// it empty, which is why this loops rather than asking once.
  Future<void> _askForLocation(HomeViewModel home) async {
    while (mounted && home.needsSelection) {
      final UserLocation? picked = await LocationPickerSheet.show(
        context,
        mandatory: true,
      );
      if (picked == null) continue;
      // Their first address again, so it is kept on the account rather than
      // only on this device — otherwise deleting the last one would quietly
      // put them back to having none.
      await home.setLocation(picked, save: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: AppColor.cream,
      body: Column(
        children: [
          BrandTopBar(
            title: 'Saved Addresses',
            trailing: _AddButton(onTap: _addAddress),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                MaxWidthBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final SavedAddress address in model.addresses)
                        _AddressCard(
                          address: address,
                          onTap: () => _makeDefault(address),
                          onRename: () => _rename(address),
                          onDelete: () => _confirmDelete(address),
                        ),
                      if (model.addresses.isEmpty && !model.addressesLoading)
                        const EmptyStateBox(
                          icon: Icons.place_outlined,
                          message: 'No saved addresses yet.',
                        ),
                      const SizedBox(height: 4),
                      DashedAddTile(
                        label: 'Add New Address',
                        onTap: _addAddress,
                      ),
                      const SizedBox(height: 20),
                      const InfoNote(
                        message:
                            'We use your saved addresses to help taskers find '
                            'your location quickly. You can set a default '
                            'address for a faster booking experience.',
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

/// One saved place: what it is called, where it is, and the two things that
/// can be done to it.
class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final SavedAddress address;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      radius: 16,
      borderColor: address.isDefault
          ? AppColor.primary.withValues(alpha: 0.35)
          : kCardBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: softTint(AppColor.primary, radius: 13),
            child: Icon(address.kind.icon, size: 20, color: AppColor.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A Wrap rather than a Row: at large text sizes the badge drops
                // onto its own line instead of being pushed off the card.
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      address.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    if (address.isDefault) const _DefaultBadge(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  address.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
                if (address.city.isNotEmpty)
                  Text(
                    address.city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            children: [
              _IconAction(
                icon: Icons.edit_outlined,
                color: AppColor.primary,
                onTap: onRename,
              ),
              const SizedBox(height: 6),
              _IconAction(
                icon: Icons.delete_outline_rounded,
                color: AppColor.danger,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _DefaultBadge extends StatelessWidget {
  const _DefaultBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColor.primary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      'DEFAULT',
      maxLines: 1,
      style: GoogleFonts.manrope(
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: AppColor.primary,
      ),
    ),
  );
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Icon(icon, size: 18, color: color),
    ),
  );
}
