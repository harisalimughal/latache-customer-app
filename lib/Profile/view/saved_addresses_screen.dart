import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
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
  ///
  /// The address just added becomes the default and the app moves to it. It
  /// used to be saved and nothing more, so the app went on working from the
  /// old place, and the customer had no way to tell they also had to tap it.
  Future<void> _addAddress() async {
    final HomeViewModel home = context.read<HomeViewModel>();
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked == null) return;
    final SavedAddress? saved = await _provider.addAddress(location: picked);
    if (saved == null) return;
    // As with a tap, the app only moves once the backend has the new default.
    final UserLocation? location = saved.isDefault
        ? saved.toUserLocation()
        : await _provider.setDefaultAddress(saved);
    if (location != null) await home.setLocation(location);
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

  /// A new name, a new place on the map, or both. Moving the default address
  /// moves the app with it, as choosing a new default does.
  Future<void> _edit(SavedAddress address) async {
    final HomeViewModel home = context.read<HomeViewModel>();
    final _AddressEdit? edit = await showDialog<_AddressEdit>(
      context: context,
      builder: (_) => _EditAddressDialog(address: address),
    );
    if (edit == null) return;
    final SavedAddress? saved = await _provider.updateAddress(
      address,
      label: edit.label,
      location: edit.location,
    );
    if (saved != null && saved.isDefault && edit.location != null) {
      await home.setLocation(saved.toUserLocation());
    }
  }

  Future<void> _confirmDelete(SavedAddress address) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        backgroundColor: AppColor.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove ${address.label}?',
          style: AppFonts.body(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
        content: Text(
          address.fullAddress,
          style: AppFonts.body(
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
              style: AppFonts.body(
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              AppLocalizations.of(context).uiRemove,
              style: AppFonts.body(
                fontWeight: FontWeight.w800,
                color: AppColor.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Whether the app is currently sending taskers here has to be read before
    // the row goes, while there is still something to compare against.
    final HomeViewModel home = context.read<HomeViewModel>();
    // Read before the row goes. The text comparison alone was not enough: the
    // first-run location and the saved row can spell the same place
    // differently, so deleting the only address sometimes went unnoticed and
    // the app carried on with no saved address and nothing asking for one.
    final bool wasServiceLocation =
        address.matches(home.location) || _samePlace(address, home.location);

    if (!await _provider.deleteAddress(address)) return;

    // Nothing left. The app cannot show taskers, price a job or send anyone
    // anywhere without a place, so it asks now — whatever the app happened to
    // be pointed at — rather than carrying on in a state it cannot serve.
    if (_provider.addresses.isEmpty) {
      await home.forgetLocation();
      if (mounted) await _askForLocation(home);
      return;
    }
    if (!wasServiceLocation) return;

    // The app was pointed at the address just deleted: move to the new
    // default, so it does not go on working from a place the customer removed.
    final SavedAddress? next = _provider.defaultAddress;
    if (next != null) await home.setLocation(next.toUserLocation());
  }

  /// Whether [address] is where [location] points, by its pin: within about
  /// ten metres. The same place is often spelled differently by the picker and
  /// by the saved row, so the text alone misses it.
  static bool _samePlace(SavedAddress address, UserLocation? location) {
    final double? lat = location?.latitude;
    final double? lng = location?.longitude;
    if (!address.hasCoordinates || lat == null || lng == null) return false;
    return (address.latitude! - lat).abs() < 0.0001 &&
        (address.longitude! - lng).abs() < 0.0001;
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
      // put them back to having none. Added through this screen's own list so
      // it shows up here at once, as the default.
      final SavedAddress? saved = await _provider.addAddress(location: picked);
      await home.setLocation(saved?.toUserLocation() ?? picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel model = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: AppColor.page,
      body: Column(
        children: [
          BrandTopBar(
            title: AppLocalizations.of(context).profileSavedAddresses,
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
                          onEdit: () => _edit(address),
                          onDelete: () => _confirmDelete(address),
                        ),
                      if (model.addresses.isEmpty && !model.addressesLoading)
                        EmptyStateBox(
                          icon: Icons.place_outlined,
                          message: AppLocalizations.of(context)
                              .profileNoAddresses,
                        ),
                      const SizedBox(height: 4),
                      DashedAddTile(
                        label: AppLocalizations.of(context).profileAddAddress,
                        onTap: _addAddress,
                      ),
                      const SizedBox(height: 20),
                      InfoNote(
                        message: AppLocalizations.of(context).uiAddressesHint,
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
      child: Icon(Icons.add_rounded, size: 20, color: AppColor.primary),
    ),
  );
}

/// One saved place: what it is called, where it is, and the two things that
/// can be done to it.
class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedAddress address;
  final VoidCallback onTap;
  final VoidCallback onEdit;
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
                      style: AppFonts.body(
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
                  style: AppFonts.body(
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
                    style: AppFonts.body(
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
                onTap: onEdit,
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
      style: AppFonts.body(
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

/// "Edit address": its name, and its place on the map.
///
/// A widget of its own rather than an `AlertDialog` built inline, because the
/// text controller has to outlive the pop. Disposing it as soon as
/// `showDialog` returned killed it while the dialog was still animating out
/// and the field it belongs to was still mounted and rebuilding, which threw
/// "A TextEditingController was used after being disposed" mid-build and left
/// the half-built subtree to fail its own teardown a frame later with
/// `'_dependents.isEmpty': is not true`. Owned here, the controller goes when
/// the field does.
class _EditAddressDialog extends StatefulWidget {
  const _EditAddressDialog({required this.address});

  final SavedAddress address;

  @override
  State<_EditAddressDialog> createState() => _EditAddressDialogState();
}

/// What the edit dialog closes with: the name, and the new place if the
/// customer moved it on the map.
typedef _AddressEdit = ({String label, UserLocation? location});

class _EditAddressDialogState extends State<_EditAddressDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.address.label,
  );

  /// The place picked on the map, if the customer changed it.
  UserLocation? _location;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The same picker the rest of the app uses, opening on this address.
  Future<void> _changeOnMap() async {
    final UserLocation? picked = await LocationPickerSheet.show(
      context,
      initial: _location ?? widget.address.toUserLocation(),
    );
    if (picked != null && mounted) setState(() => _location = picked);
  }

  void _save() {
    final String label = _controller.text.trim();
    // An empty name would leave the row with nothing to call itself, so it
    // keeps the one it has.
    Navigator.of(context).pop<_AddressEdit>((
      label: label.isEmpty ? widget.address.label : label,
      location: _location,
    ));
  }

  @override
  Widget build(BuildContext context) => GlassAlertDialog(
    backgroundColor: AppColor.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
    contentPadding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
    actionsPadding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
    title: Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: softTint(AppColor.primary, radius: 12),
          child: Icon(
            widget.address.kind.icon,
            size: 19,
            color: AppColor.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLocalizations.of(context).uiEditAddress,
            style: AppFonts.body(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColor.textPrimary,
            ),
          ),
        ),
      ],
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          cursorColor: AppColor.primary,
          style: AppFonts.body(
            fontSize: 15,
            fontWeight: FontWeight.w700,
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
            hintText: AppLocalizations.of(context).uiAddressLabelHint,
            hintStyle: AppFonts.body(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: AppColor.textSecondary,
            ),
            border: _fieldBorder(AppColor.fieldBorder),
            enabledBorder: _fieldBorder(AppColor.fieldBorder),
            focusedBorder: _fieldBorder(AppColor.primary, 1.4),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          AppLocalizations.of(context).uiAddressLocationLabel,
          style: AppFonts.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppColor.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          decoration: BoxDecoration(
            color: AppColor.fieldFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _location == null
                  ? AppColor.fieldBorder
                  : AppColor.primary,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.place_rounded,
                size: 20,
                color: AppColor.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _location?.displayAddress ?? widget.address.fullAddress,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: _changeOnMap,
            icon: const Icon(Icons.map_outlined, size: 18),
            label: Text(
              AppLocalizations.of(context).uiChangeOnMap,
              style: AppFonts.body(fontSize: 13.5, fontWeight: FontWeight.w800),
            ),
            style: TextButton.styleFrom(foregroundColor: AppColor.primary),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          AppLocalizations.of(context).actionCancel,
          style: AppFonts.body(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColor.textSecondary,
          ),
        ),
      ),
      TextButton(
        onPressed: _save,
        style: TextButton.styleFrom(
          backgroundColor: AppColor.brand,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          AppLocalizations.of(context).actionSave,
          style: AppFonts.body(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

/// The rounded field outline the rest of the app's inputs use.
OutlineInputBorder _fieldBorder(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
