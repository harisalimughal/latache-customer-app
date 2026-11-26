import 'package:latache/Utils/app_spinner.dart';
import 'package:latache/Utils/glass.dart';
import 'package:latache/Utils/app_fonts.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show Factory, visibleForTesting;
import 'package:flutter/gestures.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latache/core/map_markers.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';

/// The pieces of a task's details screen that move on their own: the stepper,
/// the live map, the billable clock and the six-digit codes.

/// Rebuilds [builder] every second while [active], and not at all otherwise —
/// a clock that ticks only while something on screen is actually counting.
class Ticking extends StatefulWidget {
  const Ticking({super.key, required this.active, required this.builder});

  final bool active;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<Ticking> createState() => _TickingState();
}

class _TickingState extends State<Ticking> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(Ticking oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!widget.active) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

/// "01:05:09" / "05:09".
String clockLabel(Duration duration) {
  final int hours = duration.inHours;
  final String minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
  final String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}

/// "2h 30m" / "45m".
String minutesLabel(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final int rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60}h' : '${minutes ~/ 60}h ${rest}m';
}

// -----------------------------------------------------------------------------
// The stepper.

/// Requested → Accepted → On the way → Arrived → Working → Done, with the
/// current step lit.
class TaskProgressSteps extends StatelessWidget {
  const TaskProgressSteps({super.key, required this.status});

  final BookingStatus status;

  static List<(String, IconData)> _stepsIn(AppLocalizations text) =>
      <(String, IconData)>[
        (text.uiStepRequested, Icons.send_rounded),
        (text.uiStepAccepted, Icons.handshake_outlined),
        (text.uiStepOnTheWay, Icons.directions_car_filled_outlined),
        (text.uiStepArrived, Icons.door_front_door_outlined),
        (text.uiStepWorking, Icons.handyman_outlined),
        (text.uiStepDone, Icons.task_alt_rounded),
      ];

  int get _reached => switch (status) {
    BookingStatus.pending => 0,
    BookingStatus.awaitingPayment ||
    BookingStatus.confirmed ||
    BookingStatus.unknown => 1,
    BookingStatus.enRoute => 2,
    BookingStatus.arrived => 3,
    BookingStatus.inProgress => 4,
    BookingStatus.awaitingApproval => 4,
    BookingStatus.completed => 5,
    BookingStatus.cancelled || BookingStatus.disputed => -1,
  };

  @override
  Widget build(BuildContext context) {
    final int reached = _reached;
    final List<(String, IconData)> steps = _stepsIn(
      AppLocalizations.of(context),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= reached
                        ? AppColor.surface
                        : Colors.white.withValues(alpha: 0.18),
                    border: i == reached
                        ? Border.all(color: AppColor.sandLight, width: 2.5)
                        : null,
                  ),
                  child: Icon(
                    steps[i].$2,
                    size: 15,
                    color: i <= reached
                        ? AppColor.primary
                        : Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  steps[i].$1,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppFonts.body(
                    fontSize: 9.5,
                    height: 1.15,
                    fontWeight: i == reached
                        ? FontWeight.w800
                        : FontWeight.w600,
                    color: Colors.white.withValues(
                      alpha: i <= reached ? 1 : 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// A titled card for one stage of the job.

class StageCard extends StatelessWidget {
  const StageCard({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.color,
    this.children = const [],
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Color? color;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color color = this.color ?? AppColor.primary;
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                icon: icon,
                size: 40,
                iconSize: 20,
                radius: 12,
                color: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppFonts.body(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    if (message != null && message!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        message!,
                        style: AppFonts.body(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          if (children.isNotEmpty) ...[const SizedBox(height: 14), ...children],
        ],
      ),
    );
  }
}

/// White button with a terracotta outline, for the secondary action beside a
/// [PrimaryButton].
class OutlineAction extends StatelessWidget {
  const OutlineAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.loading = false,
    this.height = 46,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Color color = this.color ?? AppColor.primary;
    final bool enabled = onTap != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedOpacity(
          opacity: enabled || loading ? 1 : 0.5,
          duration: const Duration(milliseconds: 150),
          child: GlassContainer(
            radius: 14,
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColor.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color, width: 1.3),
            ),
            child: loading
                ? SizedBox(
                    height: 18,
                    width: 18,
                    child: AppSpinner(color: color),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 17, color: color),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// The map.

/// Where the tasker is, and where they are going.
///
/// A Google map (the key is in the Android manifest). The tasker is a disc with
/// their initials and the customer's address a house pin, with a dotted line
/// between them and the straight-line distance on a chip.
///
/// The line is a pointer, not a route, and the distance is as the crow flies:
/// the backend has no routing provider and says so, so no ETA is shown and
/// nothing here pretends to know the roads.
///
/// The camera keeps both pins in view as `booking:location` moves the tasker,
/// until the customer drags or zooms the map themselves; the "show both" button
/// then brings it back.
class LiveTrackingMap extends StatefulWidget {
  const LiveTrackingMap({
    super.key,
    required this.navigation,
    required this.taskerInitials,
    this.showTiles = true,
    this.height = 300,
    this.minimizedHeight = 120,
    this.autoMinimize = false,
    @visibleForTesting this.cameraDriver,
  });

  final BookingNavigation navigation;
  final String taskerInitials;

  /// True once the map has done its job for now (the tasker has arrived and
  /// shared the photo of the door): it folds down to a strip to leave room for
  /// the photo and the code, until the customer opens it again.
  final bool autoMinimize;
  final double minimizedHeight;

  /// Kept for callers and tests; Google draws the map itself, so there are no
  /// tiles to turn off any more.
  final bool showTiles;
  final double height;

  /// Moves the camera; tests record the moves, as there is no real map there.
  final Future<void> Function(CameraUpdate update)? cameraDriver;

  @override
  State<LiveTrackingMap> createState() => _LiveTrackingMapState();
}

class _LiveTrackingMapState extends State<LiveTrackingMap> {
  /// Closer than this the tasker is, for all purposes, at the door.
  static const double _atAddressMetres = 50;

  /// Closer than this the two are framed at a fixed zoom: fitting the camera to
  /// them would zoom in to a few metres of road.
  static const double _closeMetres = 150;

  GoogleMapController? _map;
  BitmapDescriptor? _taskerIcon;
  BitmapDescriptor? _homeIcon;
  bool _drawing = false;

  /// True until the customer moves the map; then the camera stops chasing.
  bool _following = true;

  late bool _minimized = widget.autoMinimize;

  /// Once the customer has opened or folded the map themselves, it is theirs:
  /// it no longer folds or opens on its own.
  bool _chosen = false;

  bool get _ready => _map != null || widget.cameraDriver != null;

  @override
  void initState() {
    super.initState();
    // A test has no map to report itself created; the camera is ready at once.
    if (widget.cameraDriver != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showBoth();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_drawing) return;
    _drawing = true;
    _drawMarkers(MediaQuery.devicePixelRatioOf(context));
  }

  Future<void> _drawMarkers(double ratio) async {
    final List<BitmapDescriptor> icons = await Future.wait([
      MapMarkers.tasker(
        initials: widget.taskerInitials,
        color: AppColor.primary,
        pixelRatio: ratio,
      ),
      MapMarkers.home(color: AppColor.primaryDark, pixelRatio: ratio),
    ]);
    if (!mounted) return;
    setState(() {
      _taskerIcon = icons[0];
      _homeIcon = icons[1];
    });
  }

  Future<void> _move(CameraUpdate update) async {
    final Future<void> Function(CameraUpdate)? driver = widget.cameraDriver;
    if (driver != null) return driver(update);
    try {
      await _map?.animateCamera(update);
    } catch (_) {
      // The map was not laid out yet or has just closed; "show both" tries
      // again.
    }
  }

  void _setMinimized(bool value, {bool byCustomer = false}) {
    if (byCustomer) _chosen = true;
    setState(() {
      _minimized = value;
      _following = true;
    });
    // Frame both again once the map has its new size.
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _ready) _showBoth();
    });
  }

  LatLng? get _tasker {
    final TaskerPosition? position = widget.navigation.tasker;
    return position == null
        ? null
        : LatLng(position.latitude, position.longitude);
  }

  LatLng? get _destination => widget.navigation.hasDestination
      ? LatLng(
          widget.navigation.destinationLatitude!,
          widget.navigation.destinationLongitude!,
        )
      : null;

  static double _between(LatLng a, LatLng b) => Geolocator.distanceBetween(
    a.latitude,
    a.longitude,
    b.latitude,
    b.longitude,
  );

  double? get _metres {
    final LatLng? tasker = _tasker;
    final LatLng? destination = _destination;
    if (tasker == null || destination == null) return null;
    return _between(tasker, destination);
  }

  /// Both pins in view, or the one there is.
  void _showBoth() {
    final LatLng? tasker = _tasker;
    final LatLng? destination = _destination;
    if (tasker != null && destination != null) {
      if (_between(tasker, destination) < _closeMetres) {
        _move(
          CameraUpdate.newLatLngZoom(
            LatLng(
              (tasker.latitude + destination.latitude) / 2,
              (tasker.longitude + destination.longitude) / 2,
            ),
            17,
          ),
        );
        return;
      }
      _move(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              math.min(tasker.latitude, destination.latitude),
              math.min(tasker.longitude, destination.longitude),
            ),
            northeast: LatLng(
              math.max(tasker.latitude, destination.latitude),
              math.max(tasker.longitude, destination.longitude),
            ),
          ),
          64,
        ),
      );
    } else if (tasker ?? destination case final LatLng only) {
      _move(CameraUpdate.newLatLngZoom(only, 16));
    }
  }

  @override
  void didUpdateWidget(LiveTrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.taskerInitials != widget.taskerInitials) {
      _drawMarkers(MediaQuery.devicePixelRatioOf(context));
    }
    if (!_chosen &&
        oldWidget.autoMinimize != widget.autoMinimize &&
        _minimized != widget.autoMinimize) {
      _setMinimized(widget.autoMinimize);
    }
    if (_ready &&
        _following &&
        oldWidget.navigation.tasker != widget.navigation.tasker) {
      _showBoth();
    }
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  void _zoom(double by) {
    setState(() => _following = false);
    _move(CameraUpdate.zoomBy(by));
  }

  String _distanceLabel(AppLocalizations text, double metres) {
    if (metres < _atAddressMetres) return text.uiMapAtAddress;
    final String distance = metres < 1000
        ? '${(metres / 10).round() * 10} m'
        : '${(metres / 1000).toStringAsFixed(1)} km';
    return text.uiMapAway(distance);
  }

  Set<Marker> _markers(LatLng? tasker, LatLng? destination, bool atAddress) => {
    if (destination != null)
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        icon: _homeIcon ?? BitmapDescriptor.defaultMarker,
        anchor: const Offset(0.5, 1),
        consumeTapEvents: true,
      ),
    if (tasker != null)
      Marker(
        markerId: const MarkerId('tasker'),
        position: tasker,
        icon:
            _taskerIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        // At the door the two would sit on top of each other, so the tasker
        // rides above the house pin.
        anchor: atAddress ? const Offset(0.5, 1.3) : const Offset(0.5, 0.5),
        zIndexInt: 2,
        consumeTapEvents: true,
      ),
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final LatLng? tasker = _tasker;
    final LatLng? destination = _destination;
    final LatLng center = tasker ?? destination ?? const LatLng(0, 0);
    final bool both =
        tasker != null && destination != null && tasker != destination;
    final double? metres = _metres;
    final bool atAddress = metres != null && metres < _atAddressMetres;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
        height: _minimized ? widget.minimizedHeight : widget.height,
        child: Stack(
          children: [
            Listener(
              // The customer took the map: stop moving it for them.
              onPointerDown: (_) {
                if (_following) setState(() => _following = false);
              },
              child: GoogleMap(
                initialCameraPosition: CameraPosition(target: center, zoom: 16),
                // Keeps the pins and Google's logo clear of the chip and the
                // buttons on top.
                padding: const EdgeInsets.only(top: 48, right: 56),
                markers: _markers(tasker, destination, atAddress),
                polylines: {
                  if (both) ...[
                    Polyline(
                      polylineId: const PolylineId('border'),
                      points: [tasker, destination],
                      color: Colors.white,
                      width: 8,
                      patterns: [PatternItem.dot, PatternItem.gap(10)],
                    ),
                    Polyline(
                      polylineId: const PolylineId('way'),
                      points: [tasker, destination],
                      color: AppColor.primary.withValues(alpha: 0.85),
                      width: 5,
                      zIndex: 1,
                      patterns: [PatternItem.dot, PatternItem.gap(10)],
                    ),
                  ],
                },
                onMapCreated: (controller) {
                  _map = controller;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _showBoth();
                  });
                },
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
            if (metres != null)
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _DistanceChip(label: _distanceLabel(text, metres)),
              ),
            // Fold the map down, or open it up again.
            PositionedDirectional(
              top: 10,
              end: 12,
              child: _MapButton(
                icon: _minimized
                    ? Icons.open_in_full_rounded
                    : Icons.close_fullscreen_rounded,
                tooltip: _minimized ? text.uiMapExpand : text.uiMapMinimize,
                onTap: () => _setMinimized(!_minimized, byCustomer: true),
              ),
            ),
            if (!_minimized)
              PositionedDirectional(
                end: 12,
                bottom: 36,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MapButton(icon: Icons.add_rounded, onTap: () => _zoom(1)),
                    const SizedBox(height: 8),
                    _MapButton(
                      icon: Icons.remove_rounded,
                      onTap: () => _zoom(-1),
                    ),
                    const SizedBox(height: 8),
                    _MapButton(
                      icon: Icons.my_location_rounded,
                      tooltip: text.uiMapRecenter,
                      highlighted: !_following,
                      onTap: () {
                        setState(() => _following = true);
                        _showBoth();
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A round white button floating over the map.
class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.highlighted = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  /// The camera has been let go of; this is the way back.
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: highlighted ? AppColor.brand : AppColor.surface,
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 21,
          color: highlighted ? Colors.white : AppColor.primary,
        ),
      ),
    ),
  );
}

/// How far the tasker is, in a pill on the map's corner.
class _DistanceChip extends StatelessWidget {
  const _DistanceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => GlassContainer(
    radius: 20,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: AppColor.surface,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.near_me_rounded, size: 16, color: AppColor.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppFonts.body(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColor.textPrimary,
          ),
        ),
      ],
    ),
  );
}

// -----------------------------------------------------------------------------
// The clock.

/// The billable timer: worked so far against what was authorised.
class TaskTimerPanel extends StatelessWidget {
  const TaskTimerPanel({super.key, required this.timer});

  final TaskTimer timer;

  @override
  Widget build(BuildContext context) => Ticking(
    active: timer.isRunning,
    builder: (context, now) {
      final Duration elapsed = timer.elapsedAt(now);
      final int authorised = timer.authorizedDurationMinutes;
      final double progress = authorised <= 0
          ? 0
          : (elapsed.inSeconds / (authorised * 60)).clamp(0, 1).toDouble();
      final bool over = timer.overtimeAt(now);
      final Color accent = over ? AppColor.danger : AppColor.primary;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                clockLabel(elapsed),
                key: const ValueKey('task-timer-clock'),
                style: AppFonts.body(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: _TimerStatusChip(timer: timer),
              ),
            ],
          ),
          if (authorised > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: accent,
                backgroundColor: accent.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              over
                  ? AppLocalizations.of(context)
                        .uiPastAuthorised(minutesLabel(authorised))
                  : AppLocalizations.of(context)
                        .uiMinutesAuthorised(minutesLabel(authorised)),
              style: AppFonts.body(
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: over ? AppColor.danger : AppColor.textSecondary,
              ),
            ),
          ],
        ],
      );
    },
  );
}

class _TimerStatusChip extends StatelessWidget {
  const _TimerStatusChip({required this.timer});

  final TaskTimer timer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, Color color) = switch (timer.status) {
      'running' => (text.uiTimerRunning, AppColor.success),
      'paused' => (text.uiTimerPaused, AppColor.pending),
      'stopped' => (text.uiTimerStoppedWord, AppColor.textSecondary),
      _ => (text.uiTimerNotStarted, AppColor.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: softTint(color, radius: 20, alpha: 0.12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 7,
            width: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppFonts.body(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// The codes.

/// The six digits the customer reads out, big enough to read across a
/// doorway, with how long they stay valid.
class WorkCodePanel extends StatelessWidget {
  const WorkCodePanel({
    super.key,
    required this.code,
    required this.taskerName,
    required this.onRegenerate,
    this.regenerating = false,
  });

  final WorkCode code;
  final String taskerName;
  final VoidCallback onRegenerate;
  final bool regenerating;

  @override
  Widget build(BuildContext context) => Ticking(
    active: !code.isExpiredAt(DateTime.now()),
    builder: (context, now) {
      final bool expired = code.isExpiredAt(now);
      return GlassContainer(
        radius: 16,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: AppColor.cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.sand.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Text(
              expired
                  ? AppLocalizations.of(context).uiCodeExpired
                  : AppLocalizations.of(context).uiReadCodeTo(taskerName),
              style: AppFonts.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < code.code.length; i++) ...[
                    if (i == 3) const SizedBox(width: 10),
                    Container(
                      width: 40,
                      height: 48,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColor.surface,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: kCardBorder),
                      ),
                      child: Text(
                        code.code[i],
                        style: AppFonts.body(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: expired
                              ? AppColor.textSecondary
                              : AppColor.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (expired)
              OutlineAction(
                label: AppLocalizations.of(context).taskNewCode,
                icon: Icons.refresh_rounded,
                loading: regenerating,
                onTap: onRegenerate,
              )
            else
              // How long it has left, and the way to copy it, on one line.
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)
                          .uiExpiresIn(clockLabel(code.remainingAt(now))),
                      style: AppFonts.body(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: AppColor.primaryDark,
                      ),
                    ),
                  ),
                  _CopyCodeButton(code: code.code),
                ],
              ),
          ],
        ),
      );
    },
  );
}

/// "Copy code": puts the digits on the clipboard and says so.
class _CopyCodeButton extends StatelessWidget {
  const _CopyCodeButton({required this.code});

  final String code;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.toastSuccess,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      text: AppLocalizations.of(context).taskCodeCopied,
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).taskCopyCode,
    child: GlassMaterial(
      radius: 22,
      child: InkWell(
        onTap: () => _copy(context),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColor.primary.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.copy_rounded, size: 17, color: AppColor.primary),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).taskCopyCode,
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
    ),
  );
}

// -----------------------------------------------------------------------------
// Proof photos.

/// The proof photo as a small picture with a tick on it, for the corner of a
/// card whose job is now the next step. Tapping it opens it full screen; the
/// caption (what it is, and when) is its spoken label.
class ProofThumbnail extends StatelessWidget {
  const ProofThumbnail({
    super.key,
    required this.proof,
    required this.caption,
    this.size = 64,
  });

  final WorkProof proof;
  final String caption;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: caption,
    child: GestureDetector(
      onTap: () =>
          ChatPhotoViewer.show(context, [ChatPhoto(url: proof.url)], 0),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ChatPhoto(url: proof.url).build(),
              ),
            ),
            PositionedDirectional(
              end: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColor.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A photo the tasker attached as proof, tappable to view full screen.
class ProofPhoto extends StatelessWidget {
  const ProofPhoto({super.key, required this.proof, required this.caption});

  final WorkProof proof;
  final String caption;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => ChatPhotoViewer.show(context, [ChatPhoto(url: proof.url)], 0),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: ChatPhoto(url: proof.url).build(),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 9),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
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

// -----------------------------------------------------------------------------
// The job under way, as one warm card (the same design as the tasker's).

/// The clock at the heart of a card: who and where across the top, the notes and
/// a complaint a tap away, the elapsed time big in the middle, and the one thing
/// the customer can do here: add time, once the booked time is used up.
class WorkTimerHero extends StatelessWidget {
  const WorkTimerHero({
    super.key,
    required this.timer,
    required this.serviceName,
    required this.address,
    required this.onComplaint,
    this.onNotes,
  });

  final TaskTimer timer;
  final String serviceName;
  final String address;
  final VoidCallback onComplaint;

  /// Opens what the tasker wrote about the work; null when there are no notes.
  final VoidCallback? onNotes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // The tasker's own colours for this card: the same two tans.
          colors: [AppColor.tanLight, AppColor.blush],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColor.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A994328),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _HeroTag(icon: Icons.timer_outlined, label: text.uiTaskTimerTag),
              if (onNotes != null)
                _HeroChip(
                  icon: Icons.edit_note_rounded,
                  label: text.uiTaskNotes,
                  onTap: onNotes!,
                ),
              _HeroChip(
                icon: Icons.warning_amber_rounded,
                label: text.uiFileComplaint,
                filled: true,
                onTap: onComplaint,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            serviceName,
            style: AppFonts.heading(fontSize: 24, color: AppColor.primaryDark),
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: AppColor.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(
                      fontSize: 13,
                      height: 1.35,
                      color: AppColor.primaryDark.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Ticking(
            active: timer.isRunning,
            builder: (context, now) {
              final Duration elapsed = timer.elapsedAt(now);
              final bool over = timer.overtimeAt(now);
              final int authorised = timer.authorizedDurationMinutes;
              final double progress = authorised <= 0
                  ? 0
                  : (elapsed.inSeconds / (authorised * 60))
                        .clamp(0, 1)
                        .toDouble();
              final Color accent = over
                  ? AppColor.danger
                  : (timer.isRunning
                        ? AppColor.primary
                        : AppColor.textSecondary);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      clockLabel(elapsed),
                      key: const ValueKey('task-timer-clock'),
                      style: AppFonts.heading(fontSize: 66, color: accent)
                          .copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text.uiElapsedTime,
                    textAlign: TextAlign.center,
                    style: AppFonts.body(
                      fontSize: 14,
                      color: AppColor.primaryDark.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(child: _HeroStatus(timer: timer)),
                  if (authorised > 0) ...[
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.14),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      over
                          ? text.uiPastAuthorised(minutesLabel(authorised))
                          : text.uiMinutesAuthorised(minutesLabel(authorised)),
                      textAlign: TextAlign.center,
                      style: AppFonts.body(
                        fontSize: 12.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: over
                            ? AppColor.danger
                            : AppColor.primaryDark.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          if (!timer.isStopped) ...[
            const SizedBox(height: 16),
            // Nobody adds time during the job any more: the tasker keeps
            // working, and the customer approves the overtime at the end.
            Ticking(
              active: timer.isRunning,
              builder: (context, now) => _OvertimeNote(timer: timer, now: now),
            ),
          ],
        ],
      ),
    );
  }
}

/// The card's one big action, in the same dark terracotta as the tasker's
/// "Mark as Completed".
class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColor.headerDark,
    borderRadius: BorderRadius.circular(29),
    child: InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(29),
      child: SizedBox(
        height: 58,
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: AppSpinner(color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 21, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: AppFonts.body(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}

/// "TASK TIMER": the card's name, as a solid pill.
class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: AppColor.tanBorder,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppFonts.body(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}

/// A pill that does something: outlined (notes) or solid (the complaint).
class _HeroChip extends StatelessWidget {
  const _HeroChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? Colors.white : AppColor.primary;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? AppColor.brand : AppColor.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: filled ? Colors.transparent : AppColor.tanBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: AppFonts.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Work is underway.", "Paused", or "The timer has stopped.", with its icon.
class _HeroStatus extends StatelessWidget {
  const _HeroStatus({required this.timer});

  final TaskTimer timer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final (String label, IconData icon, Color color) = switch (timer.status) {
      'paused' => (
        text.uiTimerPaused,
        Icons.pause_circle_outline_rounded,
        AppColor.pending,
      ),
      'stopped' => (
        text.uiTimerStoppedLine,
        Icons.task_alt_rounded,
        AppColor.success,
      ),
      _ => (text.uiWorkUnderway, Icons.schedule_rounded, AppColor.primaryDark),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppFonts.body(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// What happens if the job runs long: before the booked time is up, a quiet
/// line; once it is over, a warning panel with the overtime so far. Either way
/// the customer approves extra time once, when the job is finished.
class _OvertimeNote extends StatelessWidget {
  const _OvertimeNote({required this.timer, required this.now});

  final TaskTimer timer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final Duration booked = Duration(minutes: timer.authorizedDurationMinutes);
    final Duration worked = timer.elapsedAt(now);
    if (booked <= Duration.zero || worked <= booked) {
      return Text(
        text.taskOvertimeLater,
        textAlign: TextAlign.center,
        style: AppFonts.body(
          fontSize: 12.5,
          height: 1.4,
          color: AppColor.primaryDark.withValues(alpha: 0.7),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColor.warningLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.more_time_rounded, size: 20, color: AppColor.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.taskOvertimeRunning(
                    minutesLabel((worked - booked).inMinutes),
                  ),
                  style: AppFonts.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.warning,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text.taskOvertimeApproveAtEnd,
                  style: AppFonts.body(fontSize: 12.5, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
