import 'package:flutter/material.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/location_picker_sheet.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

/// Where the taskers are being searched around, with a way to change it: pick
/// one of the saved addresses, or search and pin a new place on the map.
///
/// Changing it is the app-wide service location, the same as the header on
/// Home, so the list below follows and so does everything booked next.
class ServiceLocationBar extends StatelessWidget {
  const ServiceLocationBar({super.key});

  Future<void> _change(BuildContext context) async {
    final HomeViewModel home = context.read<HomeViewModel>();
    final ProfileViewModel? profile = context.read<ProfileViewModel?>();
    final _Pick? pick = await showModalBottomSheet<_Pick>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SavedAddressesSheet(current: home.resultsLocation),
    );
    if (pick == null) return;
    final SavedAddress? saved = pick.saved;
    if (saved == null) {
      // A place found on the map: these results only. Going back returns to
      // the app's own location.
      await home.searchAround(pick.location);
      return;
    }
    // A saved address becomes the app's default: kept for the next search and
    // the next launch, not only for this screen.
    if (profile != null) await profile.setDefaultAddress(saved);
    await home.setLocation(pick.location);
    await home.searchAround(null);
  }

  @override
  Widget build(BuildContext context) {
    final HomeViewModel home = context.watch<HomeViewModel>();
    final AppLocalizations text = AppLocalizations.of(context);
    return Material(
      color: AppColor.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _change(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kCardBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, size: 22, color: AppColor.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.uiServiceLocation,
                      style: AppFonts.body(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textSecondary,
                      ),
                    ),
                    Text(
                      home.resultsLocation?.displayAddress ?? home.locationLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                text.uiChange,
                style: AppFonts.body(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the sheet hands back: the place, and the saved address it came from
/// (null for a place found on the map).
class _Pick {
  const _Pick(this.location, {this.saved});

  final UserLocation location;
  final SavedAddress? saved;
}

/// The saved addresses to choose from, and the way on to the map.
class _SavedAddressesSheet extends StatefulWidget {
  const _SavedAddressesSheet({required this.current});

  final UserLocation? current;

  @override
  State<_SavedAddressesSheet> createState() => _SavedAddressesSheetState();
}

class _SavedAddressesSheetState extends State<_SavedAddressesSheet> {
  @override
  void initState() {
    super.initState();
    // The list is normally already loaded by the Profile tab; fetch it when it
    // is not, so the sheet is not empty for someone who never opened Profile.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ProfileViewModel? profile = context.read<ProfileViewModel?>();
      if (profile != null && profile.addresses.isEmpty) profile.loadAddresses();
    });
  }

  Future<void> _onMap() async {
    final UserLocation? picked = await LocationPickerSheet.show(context);
    if (picked != null && mounted) Navigator.of(context).pop(_Pick(picked));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final ProfileViewModel? profile = context.watch<ProfileViewModel?>();
    final List<SavedAddress> addresses = profile?.addresses ?? const [];
    final bool loading = profile?.addressesLoading ?? false;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        decoration: BoxDecoration(
          color: AppColor.cream,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.textSecondary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              text.serviceChooseTitle,
              style: AppFonts.heading(fontSize: 22, color: AppColor.textPrimary),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: addresses.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: loading
                          ? const Center(child: CircularProgressIndicator())
                          : Text(
                              text.serviceNoSavedAddresses,
                              style: AppFonts.body(
                                fontSize: 13.5,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final SavedAddress address in addresses)
                          _AddressRow(
                            address: address,
                            selected: address.matches(widget.current),
                            defaultTag: text.serviceDefaultTag,
                            onTap: () => Navigator.of(context).pop(
                              _Pick(address.toUserLocation(), saved: address),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _onMap,
              icon: const Icon(Icons.map_outlined),
              label: Text(text.servicePickOnMap),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.primary,
                side: BorderSide(color: AppColor.primary),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.address,
    required this.selected,
    required this.defaultTag,
    required this.onTap,
  });

  final SavedAddress address;
  final bool selected;
  final String defaultTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: AppColor.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColor.primary : kCardBorder,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(address.kind.icon, size: 22, color: AppColor.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            address.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.body(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Text(
                            defaultTag,
                            style: AppFonts.body(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.fullAddress,
                      maxLines: 2,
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
              if (selected) Icon(Icons.check_circle_rounded, color: AppColor.primary),
            ],
          ),
        ),
      ),
    ),
  );
}
