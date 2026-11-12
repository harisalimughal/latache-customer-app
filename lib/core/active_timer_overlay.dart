import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/active_timer_view_model.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/session.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/locator.dart';
import 'package:provider/provider.dart';

/// Floats the running timer above every screen of the app.
///
/// While a job's clock runs, the customer can go anywhere: a small card stays
/// over the screen with the time counting, and one tap takes them back to that
/// job. It steps aside on the job's own screen, and can be dragged up or down
/// out of the way of whatever is underneath.
///
/// Put it once, around the whole app (`MaterialApp.builder`).
class ActiveTimerOverlay extends StatefulWidget {
  const ActiveTimerOverlay({
    super.key,
    required this.child,
    this.pollEvery = const Duration(seconds: 45),
    this.animate,
  });

  final Widget child;

  /// The slow beat that keeps the card right when no event has said otherwise.
  final Duration pollEvery;

  /// Whether the card pulses and slides. On by default; tests turn it off, as a
  /// repeating animation would keep them from ever settling.
  final bool? animate;

  @override
  State<ActiveTimerOverlay> createState() => _ActiveTimerOverlayState();
}

class _ActiveTimerOverlayState extends State<ActiveTimerOverlay> with WidgetsBindingObserver {
  Timer? _beat;
  Timer? _debounce;
  StreamSubscription<RealtimeEvent>? _events;
  SessionViewModel? _session;

  /// With several timers: whether the list is open.
  bool _expanded = false;
  List<ActiveTimer> _lastShown = const [];

  /// How far the customer has dragged it, up from its resting place.
  double _lifted = 0;

  bool get _animated => widget.animate ?? !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _beat = Timer.periodic(widget.pollEvery, (_) => _refresh());
    // A booking notification (the work started, finished, the time was added)
    // is the moment to look again, sooner than the beat.
    _events = RealtimeService.shared.events.listen((event) {
      if (event.name == RealtimeServerEvent.notificationCreated ||
          event.name == RealtimeServerEvent.bookingUpdated ||
          event.name == RealtimeServerEvent.bookingTimer) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 800), _refresh);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The customer is often signed in a moment after the app opens (the splash
    // decides it): look the moment they are, not on the next beat.
    final SessionViewModel? session = context.read<SessionViewModel?>();
    if (!identical(session, _session)) {
      _session?.removeListener(_refresh);
      _session = session;
      _session?.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _session?.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    _beat?.cancel();
    _debounce?.cancel();
    _events?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  /// Only for a signed-in customer; a guest has no jobs.
  void _refresh() {
    if (!mounted) return;
    final ActiveTimerViewModel? model = context.read<ActiveTimerViewModel?>();
    if (model == null) return;
    final SessionViewModel? session = context.read<SessionViewModel?>();
    if (session != null && !session.isMember) {
      model.clear();
      return;
    }
    model.refresh();
  }

  void _open(ActiveTimer timer) {
    rootNavigator?.push(
      MaterialPageRoute<void>(builder: (_) => TaskDetailsScreen(bookingId: timer.bookingId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ActiveTimerViewModel? model = context.watch<ActiveTimerViewModel?>();
    final List<ActiveTimer> timers = model?.visibleTimers ?? const [];
    final bool visible = timers.isNotEmpty;
    final MediaQueryData media = MediaQuery.of(context);
    // Above the tab bar, which is about this tall.
    const double resting = 92;

    // The last shown timers stay drawn while the card slides away, so it leaves
    // with its content and does not blink empty.
    if (visible) _lastShown = timers;
    final List<ActiveTimer> shown = visible ? timers : _lastShown;
    // With one left there is nothing to expand.
    if (shown.length < 2 && _expanded) _expanded = false;

    return Stack(
      children: [
        widget.child,
        if (shown.isNotEmpty)
          Positioned(
            left: 12,
            right: 12,
            bottom: media.padding.bottom + resting + _lifted,
            child: IgnorePointer(
              ignoring: !visible,
              child: AnimatedSlide(
                duration: _animated ? const Duration(milliseconds: 320) : Duration.zero,
                curve: Curves.easeOutCubic,
                offset: visible ? Offset.zero : const Offset(0, 1.6),
                child: AnimatedOpacity(
                  duration: _animated ? const Duration(milliseconds: 220) : Duration.zero,
                  opacity: visible ? 1 : 0,
                  child: GestureDetector(
                    // Out of the way of whatever is underneath: drag it up or down.
                    onVerticalDragUpdate: (details) => setState(() {
                      _lifted = (_lifted - details.delta.dy).clamp(
                        -(resting - 8),
                        media.size.height - media.padding.top - media.padding.bottom - resting - 90,
                      );
                    }),
                    child: shown.length == 1
                        ? ActiveTimerCard(timer: shown.first, animate: _animated, onTap: () => _open(shown.first))
                        : ActiveTimerStack(
                            timers: shown,
                            expanded: _expanded,
                            animate: _animated,
                            onToggle: () => setState(() => _expanded = !_expanded),
                            onOpen: (ActiveTimer timer) {
                              setState(() => _expanded = false);
                              _open(timer);
                            },
                          ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// More than one clock running at once: a single card with the count on it, and
/// a second and third peeking out behind, that opens into the whole list. Tapping
/// a card in the list goes to that job; "Hide" folds it back.
class ActiveTimerStack extends StatelessWidget {
  const ActiveTimerStack({
    super.key,
    required this.timers,
    required this.expanded,
    required this.onToggle,
    required this.onOpen,
    this.animate = true,
  });

  final List<ActiveTimer> timers;
  final bool expanded;
  final VoidCallback onToggle;
  final void Function(ActiveTimer timer) onOpen;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final Widget body = expanded
        ? Column(
            key: const ValueKey('active-timer-list'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final ActiveTimer timer in timers) ...[
                ActiveTimerCard(timer: timer, animate: animate, onTap: () => onOpen(timer)),
                const SizedBox(height: 8),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: _HidePill(label: text.activeTimersHide, onTap: onToggle),
              ),
            ],
          )
        : _Folded(
            key: const ValueKey('active-timer-folded'),
            timers: timers,
            animate: animate,
            onTap: onToggle,
          );
    // A zero-length AnimatedSize re-dirties its own layout: not animated, not wrapped.
    if (!animate) return body;
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: body,
    );
  }
}

/// The folded stack: the first card in front, the next two as edges behind it,
/// and "2 timers running" on the front card.
class _Folded extends StatelessWidget {
  const _Folded({super.key, required this.timers, required this.animate, required this.onTap});

  final List<ActiveTimer> timers;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final int behind = (timers.length - 1).clamp(0, 2);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Edges peeking out below and narrower, deepest first.
        for (int i = behind; i >= 1; i--)
          Positioned(
            left: 10.0 * i,
            right: 10.0 * i,
            bottom: -7.0 * i,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Color.lerp(AppColor.brand, AppColor.headerDark, 0.4 + 0.15 * i),
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
              ),
            ),
          ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ActiveTimerCard(
              timer: timers.first,
              animate: animate,
              onTap: onTap,
              headline: text.activeTimersCount(timers.length),
            ),
          ],
        ),
      ],
    );
  }
}

class _HidePill extends StatelessWidget {
  const _HidePill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColor.surface,
    borderRadius: BorderRadius.circular(20),
    elevation: 3,
    shadowColor: const Color(0x44000000),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColor.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppFonts.body(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColor.primary),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The floating card: who and what is being timed, the clock counting, and a
/// way back to it.
class ActiveTimerCard extends StatelessWidget {
  const ActiveTimerCard({super.key, required this.timer, required this.onTap, this.animate = true, this.headline});

  final ActiveTimer timer;
  final VoidCallback onTap;
  final bool animate;

  /// Said in place of the card's status when it stands for several timers ("2 timers running").
  final String? headline;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        label: text.activeTimerOpen,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColor.brand, AppColor.headerDark],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 24, offset: Offset(0, 10))],
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              child: Ticking(
                active: timer.timer.isRunning,
                builder: (context, now) {
                  final bool paused = timer.timer.isPaused;
                  final bool over = timer.timer.overtimeAt(now);
                  final String label = headline ?? (paused
                      ? text.activeTimerPaused
                      : over
                      ? text.activeTimerOver
                      : text.activeTimerRunning);
                  return Row(
                    children: [
                      _Avatar(timer: timer, paused: paused, animate: animate),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                _LiveDot(paused: paused, over: over, animate: animate),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    label.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.body(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [timer.serviceName, timer.taskerName.split(' ').first]
                                  .where((part) => part.isNotEmpty)
                                  .join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.body(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        clockLabel(timer.timer.elapsedAt(now)),
                        key: const ValueKey('active-timer-clock'),
                        style: AppFonts.body(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: over ? const Color(0xFFFFC9B8) : Colors.white,
                        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, color: Colors.white.withValues(alpha: 0.8)),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tasker's picture with a ring, so it reads as a person and not a widget.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.timer, required this.paused, required this.animate});

  final ActiveTimer timer;
  final bool paused;
  final bool animate;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
    ),
    child: ChatAvatar(photoUrl: timer.photoUrl, initials: timer.initials, size: 38),
  );
}

/// A small dot that keeps blinking while the clock runs.
class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.paused, required this.over, required this.animate});

  final bool paused;
  final bool over;
  final bool animate;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  bool get _blinking => widget.animate && !widget.paused;

  @override
  void initState() {
    super.initState();
    if (_blinking) _blink.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_LiveDot old) {
    super.didUpdateWidget(old);
    if (_blinking && !_blink.isAnimating) {
      _blink.repeat(reverse: true);
    } else if (!_blinking && _blink.isAnimating) {
      _blink
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.paused
        ? const Color(0xFFFFD27A)
        : widget.over
        ? const Color(0xFFFF9E85)
        : const Color(0xFF6FE3A5);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.25, end: 1).animate(_blink),
      child: Container(
        key: const ValueKey('active-timer-dot'),
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
