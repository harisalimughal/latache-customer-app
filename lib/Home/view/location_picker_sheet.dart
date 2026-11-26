import 'dart:async';

import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Utils/primary_button.dart';
import 'package:latache/services/location_service.dart';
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
  const LocationPickerSheet({
    super.key,
    this.mandatory = false,
    this.service,
    this.initial,
  });

  final bool mandatory;

  /// Where the map opens: a saved address being edited. Without it, the
  /// map opens on the app's current service location.
  final UserLocation? initial;

  /// Search, the device position and the pin's address. Injected by tests.
  final LocationService? service;

  /// Moves the map's camera in widget tests, which have no real map; null in
  /// the app.
  @visibleForTesting
  static Future<void> Function(CameraUpdate update)? cameraDriver;

  /// Shows the picker and resolves to the chosen location, or null if the user
  /// backed out (only possible when not [mandatory]).
  static Future<UserLocation?> show(
    BuildContext context, {
    bool mandatory = false,
    LocationService? service,
    UserLocation? initial,
  }) => showModalBottomSheet<UserLocation>(
    context: context,
    isScrollControlled: true,
    isDismissible: !mandatory,
    enableDrag: !mandatory,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => LocationPickerSheet(
      mandatory: mandatory,
      service: service,
      initial: initial,
    ),
  );

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => LocationPickerViewModel(service: service),
    child: _LocationPickerView(mandatory: mandatory, initial: initial),
  );
}

class _LocationPickerView extends StatefulWidget {
  const _LocationPickerView({required this.mandatory, this.initial});

  final bool mandatory;
  final UserLocation? initial;

  @override
  State<_LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<_LocationPickerView>
    implements LocationPickerView {
  late LocationPickerViewModel _provider;

  /// Where the map opens: the saved address being edited, or where the app is
  /// working now. Null on first launch, or outside the app shell.
  UserLocation? _current;

  /// The place just picked, shown on the map until the customer confirms it.
  UserLocation? _picked;

  /// True while the address of the spot under the pin is being looked up.
  bool _findingAddress = false;

  /// Counts pin moves, so the address for a spot the pin has already left is
  /// dropped rather than shown.
  int _pinMoves = 0;

  /// Bumped only when the map should fly somewhere: a search result or the
  /// device position. The customer's own dragging never bumps it, so the map
  /// stays exactly where they left it.
  int _cameraMoves = 0;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of(context, listen: false);
    _provider.init(locationPickerView: this);
    _current = widget.initial ?? context.read<HomeViewModel?>()?.location;
  }

  /// A search result or the device position goes on the map first, so the
  /// customer sees where it is before it becomes their location.
  void _preview(UserLocation location) {
    FocusScope.of(context).unfocus();
    _provider.clearQuery();
    // The search bar then says where the map is, in full.
    _provider.searchController.text = location.displayAddress;
    // An address still on its way for an earlier drag is not this place's.
    _pinMoves++;
    setState(() {
      _picked = location;
      _findingAddress = false;
      _cameraMoves++;
    });
  }

  Future<void> _pickSuggestion(UserLocation suggestion) async {
    final UserLocation? resolved = await _provider.select(suggestion);
    if (resolved == null || !mounted) return;
    _preview(resolved);
  }

  Future<void> _useCurrentLocation() async {
    final UserLocation? current = await _provider.useCurrentLocation();
    if (current == null || !mounted) return;
    _preview(current);
  }

  void _confirm() {
    final UserLocation? picked = _picked;
    if (picked != null) Navigator.of(context).pop(picked);
  }

  /// The customer dragged the map to put the pin on a spot of their own.
  Future<void> _pinMoved(LatLng spot) async {
    final int move = ++_pinMoves;
    setState(() => _findingAddress = true);
    final UserLocation place = await _provider.pinnedAt(
      spot.latitude,
      spot.longitude,
    );
    if (!mounted || move != _pinMoves) return;
    // The search bar follows the pin, so the address written there is always
    // the one the map is on.
    _provider.searchController.text = place.displayAddress;
    setState(() {
      _picked = place;
      _findingAddress = false;
    });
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
            child: GlassBar(
              solidity: 0.88,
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
                  Expanded(child: _body(model)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Search results while typing; otherwise the map, on the place just
  /// picked or the one the app is using now.
  Widget _body(LocationPickerViewModel model) {
    final UserLocation? shown = _picked ?? _current;
    if (model.hasQuery || shown == null || !shown.hasCoordinates) {
      return _Results(model: model, onSelect: _pickSuggestion);
    }
    return _MapPreview(
      location: shown,
      isNew: _picked != null,
      startCaption: widget.initial != null
          ? AppLocalizations.of(context).locationMapSaved
          : AppLocalizations.of(context).locationMapCurrent,
      findingAddress: _findingAddress,
      cameraMoves: _cameraMoves,
      onPinMoved: _pinMoved,
      onConfirm: _confirm,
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
    decoration: BoxDecoration(gradient: AppColor.bandGradient),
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
                  style: AppFonts.body(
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
                  style: AppFonts.body(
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
      color: AppColor.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: kCardBorder),
      boxShadow: AppShadows.card,
    ),
    child: Row(
      children: [
        Icon(Icons.search_rounded, size: 20, color: AppColor.primary),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            style: AppFonts.body(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              hintText: AppLocalizations.of(context).homeSearchAddress,
              hintStyle: AppFonts.body(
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
            child: Padding(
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
                  style: AppFonts.body(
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
                  style: AppFonts.body(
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
            SizedBox(
              height: 18,
              width: 18,
              child: AppSpinner(color: AppColor.primary),
            )
          else
            Icon(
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
      return Center(
        child: AppSpinner(color: AppColor.primary),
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
        message: AppLocalizations.of(context)
            .uiNothingMatchesQuery(model.query),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              radius: 14,
              child: Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: softTint(AppColor.primary, radius: 11),
                    child: Icon(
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
                          style: AppFonts.body(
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
                          style: AppFonts.body(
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

/// The place on a map: its name on a card in the corner, a pin on the spot,
/// and zoom and recenter buttons. Under it, [onConfirm] once a new place has
/// been picked — the map shows where it is before it becomes the location.
class _MapPreview extends StatefulWidget {
  const _MapPreview({
    required this.location,
    required this.isNew,
    required this.findingAddress,
    required this.cameraMoves,
    required this.startCaption,
    required this.onPinMoved,
    required this.onConfirm,
  });

  final UserLocation location;

  /// Just picked, so not yet the app's location: it needs confirming.
  final bool isNew;

  /// The pin has moved and its address is being looked up.
  final bool findingAddress;

  /// The camera flies to [location] when this changes, and only then — an
  /// update from the customer's own dragging leaves the map where it is.
  final int cameraMoves;

  /// What the place the map opened on is: "Your current location", or
  /// "Saved address" when editing one.
  final String startCaption;

  /// The customer dragged the map, leaving the pin over a new spot.
  final ValueChanged<LatLng> onPinMoved;
  final VoidCallback onConfirm;

  @override
  State<_MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends State<_MapPreview> {
  static const double _zoom = 15;

  /// How long the map has to be still before the spot under the pin is looked
  /// up, so dragging across town is one lookup rather than dozens.
  static const Duration _settle = Duration(milliseconds: 600);

  /// Closer than this to the place already shown is the same place — a pinch
  /// zoom nudges the centre a little, and that is not a new spot to look up.
  static const double _minMoveMetres = 10;

  GoogleMapController? _map;
  Timer? _settleTimer;

  /// A finger has been on the map since the app last moved it, so where the
  /// map comes to rest is the customer's choice. The zoom and recenter buttons
  /// and the app's own camera moves do not count.
  bool _touched = false;

  /// The middle of the map right now: the spot under the pin.
  LatLng? _middle;

  LatLng get _point =>
      LatLng(widget.location.latitude!, widget.location.longitude!);

  Future<void> _move(CameraUpdate update) async {
    final Future<void> Function(CameraUpdate)? driver =
        LocationPickerSheet.cameraDriver;
    if (driver != null) return driver(update);
    try {
      await _map?.animateCamera(update);
    } catch (_) {
      // The map was not laid out yet or has just closed.
    }
  }

  @override
  void didUpdateWidget(_MapPreview old) {
    super.didUpdateWidget(old);
    if (old.cameraMoves != widget.cameraMoves) {
      // A place picked from search or the device: the map flies to it, and a
      // drag still waiting to be looked up is no longer wanted.
      _settleTimer?.cancel();
      _touched = false;
      _move(CameraUpdate.newLatLngZoom(_point, _zoom));
    }
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    _map?.dispose();
    super.dispose();
  }

  /// Only the customer's own dragging moves the pin; the zoom and recenter
  /// buttons do not. The spot is looked up once the map has settled, and only
  /// if the pin actually left the place already shown.
  void _onCameraIdle() {
    if (!_touched) return;
    _settleTimer?.cancel();
    _settleTimer = Timer(_settle, () {
      final LatLng? spot = _middle;
      if (spot == null) return;
      if (Geolocator.distanceBetween(
            spot.latitude,
            spot.longitude,
            _point.latitude,
            _point.longitude,
          ) <
          _minMoveMetres) {
        return;
      }
      widget.onPinMoved(spot);
    });
  }

  void _zoomBy(double delta) {
    _touched = false;
    _move(CameraUpdate.zoomBy(delta));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: MaxWidthBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Listener(
                      onPointerDown: (_) {
                        _touched = true;
                        _settleTimer?.cancel();
                      },
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _point,
                          zoom: _zoom,
                        ),
                        onMapCreated: (controller) => _map = controller,
                        onCameraMove: (position) => _middle = position.target,
                        onCameraIdle: _onCameraIdle,
                        // The map sits in a sheet: a drag on it moves the map.
                        gestureRecognizers: {
                          Factory<OneSequenceGestureRecognizer>(
                            EagerGestureRecognizer.new,
                          ),
                        },
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                        rotateGesturesEnabled: false,
                        tiltGesturesEnabled: false,
                        compassEnabled: false,
                      ),
                    ),
                    // The pin stays in the middle; the map moves under it.
                    const IgnorePointer(child: Center(child: _Pin())),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 30,
                      child: IgnorePointer(
                        child: Center(
                          child: _HintPill(text: text.locationMapDragHint),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 12,
                      start: 12,
                      // Room left for the buttons on the other side.
                      end: 68,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _PlaceCard(
                          name: widget.location.label.isEmpty
                              ? widget.location.displayAddress
                              : widget.location.label,
                          caption: widget.findingAddress
                              ? text.locationMapFinding
                              : widget.isNew
                              ? text.locationMapSelected
                              : widget.startCaption,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 12,
                      end: 12,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MapButton(
                            icon: Icons.add_rounded,
                            label: text.locationMapZoomIn,
                            onTap: () => _zoomBy(1),
                          ),
                          const SizedBox(height: 10),
                          _MapButton(
                            icon: Icons.remove_rounded,
                            label: text.locationMapZoomOut,
                            onTap: () => _zoomBy(-1),
                          ),
                          const SizedBox(height: 10),
                          _MapButton(
                            icon: Icons.center_focus_strong_rounded,
                            label: text.locationMapRecenter,
                            onTap: () {
                              _touched = false;
                              _move(CameraUpdate.newLatLngZoom(_point, _zoom));
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.isNew) ...[
              const SizedBox(height: 14),
              PrimaryButton(
                label: text.locationMapConfirm,
                icon: Icons.check_rounded,
                height: 52,
                // The address of the spot is still on its way.
                loading: widget.findingAddress,
                onPressed: widget.findingAddress ? null : widget.onConfirm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The place's name on a white card in the map's corner.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.name, required this.caption});

  final String name;
  final String caption;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 16, 10),
    decoration: BoxDecoration(
      color: AppColor.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x26000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.place_rounded, size: 22, color: AppColor.primary),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.body(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primaryDark,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                caption,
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
      ],
    ),
  );
}

/// A round white button floating over the map.
class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColor.surface,
            boxShadow: [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, size: 24, color: AppColor.primaryDark),
        ),
      ),
    ),
  );
}

/// The spot: a terracotta disc ringed in white, with a pin on it.
class _Pin extends StatelessWidget {
  const _Pin();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColor.brand,
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: const Icon(Icons.location_on_rounded, size: 26, color: Colors.white),
  );
}

/// "Move the map to place the pin", along the map's bottom edge.
class _HintPill extends StatelessWidget {
  const _HintPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: AppFonts.body(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );
}
