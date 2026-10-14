import 'package:latache/Utils/app_fonts.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latlong2/latlong.dart';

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
                        ? Colors.white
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
    this.color = AppColor.primary,
    this.children = const [],
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Color color;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SoftCard(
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

/// White button with a terracotta outline, for the secondary action beside a
/// [PrimaryButton].
class OutlineAction extends StatelessWidget {
  const OutlineAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = AppColor.primary,
    this.loading = false,
    this.height = 46,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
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
          child: Container(
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color, width: 1.3),
            ),
            child: loading
                ? SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: color,
                    ),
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
/// OpenStreetMap tiles through `flutter_map`, so there is no key to provision.
/// The camera follows the tasker as `booking:location` moves them. No route
/// line or ETA is drawn: the backend has no routing provider and says so, and
/// a straight line labelled as a route would be a guess.
class LiveTrackingMap extends StatefulWidget {
  const LiveTrackingMap({
    super.key,
    required this.navigation,
    required this.taskerInitials,
    this.showTiles = true,
    this.height = 220,
  });

  final BookingNavigation navigation;
  final String taskerInitials;

  /// Off in tests, which have no network to fetch tiles from.
  final bool showTiles;
  final double height;

  @override
  State<LiveTrackingMap> createState() => _LiveTrackingMapState();
}

class _LiveTrackingMapState extends State<LiveTrackingMap> {
  final MapController _controller = MapController();
  bool _ready = false;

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

  @override
  void didUpdateWidget(LiveTrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final LatLng? tasker = _tasker;
    if (_ready &&
        tasker != null &&
        oldWidget.navigation.tasker != widget.navigation.tasker) {
      _controller.move(tasker, _controller.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LatLng? tasker = _tasker;
    final LatLng? destination = _destination;
    final LatLng center = tasker ?? destination ?? const LatLng(0, 0);
    final bool both =
        tasker != null && destination != null && tasker != destination;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 15,
            initialCameraFit: both
                ? CameraFit.coordinates(
                    coordinates: [tasker, destination],
                    padding: const EdgeInsets.all(48),
                    maxZoom: 16,
                  )
                : null,
            backgroundColor: AppColor.fieldFill,
            onMapReady: () => _ready = true,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            if (widget.showTiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.latache',
              ),
            MarkerLayer(
              markers: [
                if (destination != null)
                  Marker(
                    point: destination,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 44,
                      color: AppColor.primary,
                    ),
                  ),
                if (tasker != null)
                  Marker(
                    point: tasker,
                    width: 46,
                    height: 46,
                    child: _TaskerPin(initials: widget.taskerInitials),
                  ),
              ],
            ),
            if (widget.showTiles)
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskerPin extends StatelessWidget {
  const _TaskerPin({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: AppColor.primaryGradient,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: AppShadows.primary,
    ),
    alignment: Alignment.center,
    child: Text(
      initials,
      style: AppFonts.body(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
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
      'paused' => (text.uiTimerPaused, const Color(0xFF9A6B21)),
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
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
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
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < code.code.length; i++) ...[
                    if (i == 3) const SizedBox(width: 10),
                    Container(
                      width: 40,
                      height: 52,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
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
            const SizedBox(height: 10),
            if (expired)
              OutlineAction(
                label: AppLocalizations.of(context).taskNewCode,
                icon: Icons.refresh_rounded,
                loading: regenerating,
                onTap: onRegenerate,
              )
            else
              Text(
                AppLocalizations.of(context)
                    .uiExpiresIn(clockLabel(code.remainingAt(now))),
                style: AppFonts.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: AppColor.primaryDark,
                ),
              ),
          ],
        ),
      );
    },
  );
}

// -----------------------------------------------------------------------------
// Proof photos.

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
