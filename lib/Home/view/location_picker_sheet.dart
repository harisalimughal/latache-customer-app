import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view_model/location_picker_view_model.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/Utils/responsive.dart';
import 'package:latache/core/toast_message.dart';
import 'package:provider/provider.dart';

/// "Where do you need help?" — search for an address or drop onto the device's
/// own position.
///
/// Opened two ways, and the difference is [mandatory]: on first launch the user
/// has to choose before the dashboard is usable, so the sheet cannot be
/// dismissed; when changing location later it closes like any other sheet.
class LocationPickerSheet extends StatelessWidget {
  const LocationPickerSheet({super.key, this.mandatory = false});

  final bool mandatory;

  /// Shows the picker and resolves to the chosen location, or null if the user
  /// backed out (only possible when not [mandatory]).
  static Future<UserLocation?> show(
    BuildContext context, {
    bool mandatory = false,
  }) => showModalBottomSheet<UserLocation>(
    context: context,
    isScrollControlled: true,
    isDismissible: !mandatory,
    enableDrag: !mandatory,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => LocationPickerSheet(mandatory: mandatory),
  );

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => LocationPickerViewModel(),
    child: _LocationPickerView(mandatory: mandatory),
  );
}

class _LocationPickerView extends StatefulWidget {
  const _LocationPickerView({required this.mandatory});

  final bool mandatory;

  @override
  State<_LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<_LocationPickerView>
    implements LocationPickerView {
  late LocationPickerViewModel _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(locationPickerView: this);
  }

  Future<void> _pickSuggestion(UserLocation suggestion) async {
    final NavigatorState navigator = Navigator.of(context);
    final UserLocation? resolved = await _provider.select(suggestion);
    if (resolved == null || !mounted) return;
    navigator.pop(resolved);
  }

  Future<void> _useCurrentLocation() async {
    final NavigatorState navigator = Navigator.of(context);
    final UserLocation? current = await _provider.useCurrentLocation();
    if (current == null || !mounted) return;
    navigator.pop(current);
  }

  @override
  Widget build(BuildContext context) {
    final LocationPickerViewModel model = context
        .watch<LocationPickerViewModel>();
    final MediaQueryData media = MediaQuery.of(context);

    return PopScope(
      // On first launch there is nothing behind this to go back to, so the
      // system back gesture must not skip the choice.
      canPop: !widget.mandatory,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: media.size.height * 0.82,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: Container(
              color: AppColor.cream,
              child: Column(
                children: [
                  _PickerHeader(dismissible: !widget.mandatory),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: MaxWidthBox(
                      child: Column(
                        children: [
                          _SearchField(
                            controller: model.searchController,
                            onChanged: model.onQueryChanged,
                            onClear: model.clearQuery,
                            hasQuery: model.query.isNotEmpty,
                          ),
                          const SizedBox(height: 12),
                          _CurrentLocationTile(
                            busy: model.resolving,
                            onTap: model.resolving ? null : _useCurrentLocation,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _Results(
                      model: model,
                      onSelect: _pickSuggestion,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
}

class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.dismissible});

  final bool dismissible;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(gradient: AppColor.primaryGradient),
    padding: const EdgeInsets.fromLTRB(20, 18, 12, 20),
    child: MaxWidthBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: const Icon(
              Icons.place_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).uiWhereHelp,
                  style: GoogleFonts.manrope(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).uiLocationWhy,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    height: 1.35,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          if (dismissible)
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              splashRadius: 20,
              icon: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
        ],
      ),
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.hasQuery,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool hasQuery;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: kCardBorder),
      boxShadow: AppShadows.card,
    ),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, size: 20, color: AppColor.primary),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            style: GoogleFonts.manrope(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              hintText: AppLocalizations.of(context).homeSearchAddress,
              hintStyle: GoogleFonts.manrope(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ),
        if (hasQuery)
          GestureDetector(
            onTap: onClear,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsetsDirectional.only(start: 6),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColor.textSecondary,
              ),
            ),
          ),
      ],
    ),
  );
}

/// The shortcut most people will take, so it sits above the results rather
/// than at the bottom of them.
class _CurrentLocationTile extends StatelessWidget {
  const _CurrentLocationTile({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      radius: 14,
      child: Row(
        children: [
          const IconBadge(
            icon: Icons.my_location_rounded,
            solid: true,
            size: 40,
            iconSize: 19,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).uiUseCurrentLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).uiFastestWay,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (busy)
            const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColor.primary,
              ),
            )
          else
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: AppColor.primary,
            ),
        ],
      ),
    ),
  );
}

/// Suggestions, or the message that explains why there are none yet.
class _Results extends StatelessWidget {
  const _Results({required this.model, required this.onSelect});

  final LocationPickerViewModel model;
  final ValueChanged<UserLocation> onSelect;

  @override
  Widget build(BuildContext context) {
    if (!model.isConfigured) {
      return EmptyStateBox(
        icon: Icons.key_off_outlined,
        message: AppLocalizations.of(context).uiAddressSearchOff,
      );
    }
    if (model.searching && model.suggestions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.primary),
      );
    }
    if (!model.hasQuery) {
      return EmptyStateBox(
        icon: Icons.travel_explore_outlined,
        message: AppLocalizations.of(context).homeAddressHint,
      );
    }
    if (model.suggestions.isEmpty) {
      return EmptyStateBox(
        icon: Icons.search_off_rounded,
        message: AppLocalizations.of(context).uiNothingMatchesQuery(model.query),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: model.suggestions.length,
      itemBuilder: (context, index) {
        final UserLocation suggestion = model.suggestions[index];
        return GestureDetector(
          onTap: model.resolving ? null : () => onSelect(suggestion),
          child: MaxWidthBox(
            child: SoftCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              radius: 14,
              child: Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: softTint(AppColor.primary, radius: 11),
                    child: const Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestion.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColor.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          suggestion.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
