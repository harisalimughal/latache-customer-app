import 'package:latache/Utils/app_fonts.dart';

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Calls/call_media.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/Tasker/widgets/task_live_widgets.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:provider/provider.dart';

/// A voice or video call with the tasker, full screen.
///
/// Placing a call shows who is being rung and a hang-up; an incoming one
/// offers Accept and Decline; a connected call shows the other side (their
/// video, or their picture on a voice call), the duration, and the controls.
/// When the call ends the screen says how, briefly, and closes itself.
class CallScreen extends StatelessWidget {
  const CallScreen({
    super.key,
    required this.args,
    this.realtime,
    this.media,
    this.autoAccept = false,
    this.closeDelay = const Duration(milliseconds: 1600),
  });

  final CallArgs args;

  /// Injected by tests.
  final RealtimeService? realtime;
  final CallMedia? media;

  /// Answers as soon as the screen opens — the customer already said yes, on
  /// the ringing notification, and should not be asked again.
  final bool autoAccept;

  /// How long "Call ended" stays up before the screen closes.
  final Duration closeDelay;

  /// Full screen, above the tab bar.
  static Future<void> open(
    BuildContext context,
    CallArgs args, {
    RealtimeService? realtime,
    CallMedia? media,
  }) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => CallScreen(args: args, realtime: realtime, media: media),
    ),
  );

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<CallViewModel>(
    create: (_) {
      final CallViewModel model = CallViewModel(
        args: args,
        realtime: realtime,
        media: media,
      );
      // Answering needs the ringing call in hand, which start() is what
      // fetches; a call that has since been cancelled simply is not accepted.
      model.start().then((_) {
        if (autoAccept && model.awaitingAnswer) model.accept();
      });
      return model;
    },
    child: _CallBody(closeDelay: closeDelay),
  );
}

class _CallBody extends StatefulWidget {
  const _CallBody({required this.closeDelay});

  final Duration closeDelay;

  @override
  State<_CallBody> createState() => _CallBodyState();
}

class _CallBodyState extends State<_CallBody> {
  Timer? _closeTimer;

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  void _closeWhenOver(CallViewModel model) {
    if (!model.status.isOver || _closeTimer != null) return;
    _closeTimer = Timer(widget.closeDelay, () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final CallViewModel model = context.watch<CallViewModel>();
    _closeWhenOver(model);
    final bool showRemoteVideo =
        model.isVideo &&
        model.status.isLive &&
        model.remoteMediaFlowing &&
        model.remoteCameraOn;

    return PopScope(
      // Back ends the call rather than leaving it running behind the app.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !model.status.isOver) model.hangUp();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1512),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (showRemoteVideo)
              model.media.remoteView()
            else
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColor.primaryDark, Color(0xFF1E1512)],
                  ),
                ),
              ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  if (!showRemoteVideo) ...[
                    const Spacer(flex: 2),
                    _PartyAvatar(
                      party: model.args.party,
                      pulsing: model.status == CallStatus.ringing,
                    ),
                    const SizedBox(height: 22),
                  ],
                  _Heading(model: model, compact: showRemoteVideo),
                  const Spacer(flex: 3),
                  if (model.awaitingAnswer)
                    _AnswerRow(model: model)
                  else if (!model.status.isOver)
                    _Controls(model: model),
                  const SizedBox(height: 28),
                ],
              ),
            ),
            if (model.isVideo &&
                model.cameraOn &&
                !model.status.isOver &&
                !model.awaitingAnswer)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 14,
                right: 14,
                width: 104,
                height: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColoredBox(
                    color: Colors.black26,
                    child: model.media.localView(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.model, required this.compact});

  final CallViewModel model;
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      children: [
        Text(
          model.args.party.name.isEmpty
              ? AppLocalizations.of(context).uiYourTasker
              : model.args.party.name,
          textAlign: TextAlign.center,
          style: AppFonts.body(
            fontSize: compact ? 18 : 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: Colors.white,
            shadows: compact
                ? const [Shadow(blurRadius: 8, color: Colors.black54)]
                : null,
          ),
        ),
        const SizedBox(height: 6),
        if (model.status.isLive && model.connectedAt != null)
          Ticking(
            active: true,
            builder: (context, now) => Text(
              model.remoteMediaFlowing
                  ? clockLabel(now.difference(model.connectedAt!))
                  : model.statusLabel,
              style: _subtitleStyle,
            ),
          )
        else
          Text(
            model.statusLabel,
            textAlign: TextAlign.center,
            style: _subtitleStyle.copyWith(
              color: model.status == CallStatus.failed
                  ? const Color(0xFFFFB4A6)
                  : null,
            ),
          ),
        if (model.args.serviceName.isNotEmpty && !compact) ...[
          const SizedBox(height: 4),
          Text(
            model.args.serviceName,
            style: AppFonts.body(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
        if (model.status.isLive && !model.remoteMicrophoneOn) ...[
          const SizedBox(height: 8),
          Text(
            '${model.args.party.firstName} is muted',
            style: AppFonts.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColor.sandLight,
            ),
          ),
        ],
      ],
    ),
  );

  TextStyle get _subtitleStyle => AppFonts.body(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: Colors.white.withValues(alpha: 0.8),
  );
}

class _PartyAvatar extends StatefulWidget {
  const _PartyAvatar({required this.party, required this.pulsing});

  final CallParty party;
  final bool pulsing;

  @override
  State<_PartyAvatar> createState() => _PartyAvatarState();
}

class _PartyAvatarState extends State<_PartyAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulsing) _pulse.repeat();
  }

  @override
  void didUpdateWidget(_PartyAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulsing && !_pulse.isAnimating) _pulse.repeat();
    if (!widget.pulsing && _pulse.isAnimating) _pulse.stop();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double size = 124;
    final Widget face = Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColor.primaryLight, AppColor.primary],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 3,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: widget.party.avatar.isEmpty
          ? Text(
              widget.party.initials,
              style: AppFonts.body(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            )
          : CachedNetworkImage(
              imageUrl: widget.party.avatar,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorWidget: (_, _, _) => Text(
                widget.party.initials,
                style: AppFonts.body(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
    );
    return SizedBox(
      height: size + 60,
      width: size + 60,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.pulsing)
              for (final double offset in const [0.0, 0.5])
                Builder(
                  builder: (context) {
                    final double t = (_pulse.value + offset) % 1;
                    return Container(
                      height: size + 60 * t,
                      width: size + 60 * t,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.sand.withValues(alpha: 0.28 * (1 - t)),
                      ),
                    );
                  },
                ),
            child!,
          ],
        ),
        child: face,
      ),
    );
  }
}

/// Decline and Accept, for a call ringing on this phone.
class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.model});

  final CallViewModel model;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _RoundButton(
        icon: Icons.call_end_rounded,
        label: AppLocalizations.of(context).callDecline,
        color: AppColor.danger,
        size: 70,
        onTap: model.decline,
      ),
      _RoundButton(
        icon: model.isVideo ? Icons.videocam_rounded : Icons.call_rounded,
        label: AppLocalizations.of(context).callAccept,
        color: AppColor.success,
        size: 70,
        loading: model.busy,
        onTap: model.accept,
      ),
    ],
  );
}

class _Controls extends StatelessWidget {
  const _Controls({required this.model});

  final CallViewModel model;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 14,
          children: [
            _RoundButton(
              icon: model.microphoneOn
                  ? Icons.mic_rounded
                  : Icons.mic_off_rounded,
              label: model.microphoneOn
                  ? AppLocalizations.of(context).uiMute
                  : AppLocalizations.of(context).uiUnmute,
              selected: !model.microphoneOn,
              onTap: model.toggleMicrophone,
            ),
            _RoundButton(
              icon: model.speakerOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_down_rounded,
              label: AppLocalizations.of(context).callSpeaker,
              selected: model.speakerOn,
              onTap: model.toggleSpeaker,
            ),
            if (model.isVideo) ...[
              _RoundButton(
                icon: model.cameraOn
                    ? Icons.videocam_rounded
                    : Icons.videocam_off_rounded,
                label: model.cameraOn
                    ? AppLocalizations.of(context).uiCameraOn
                    : AppLocalizations.of(context).uiCameraOff,
                selected: !model.cameraOn,
                onTap: model.toggleCamera,
              ),
              _RoundButton(
                icon: Icons.cameraswitch_rounded,
                label: AppLocalizations.of(context).callFlip,
                onTap: model.switchCamera,
              ),
            ],
          ],
        ),
        const SizedBox(height: 26),
        _RoundButton(
          icon: Icons.call_end_rounded,
          label: model.status == CallStatus.ringing
              ? AppLocalizations.of(context).actionCancel
              : AppLocalizations.of(context).uiEndCall,
          color: AppColor.danger,
          size: 70,
          onTap: model.hangUp,
        ),
      ],
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.size = 58,
    this.selected = false,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double size;
  final bool selected;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Color fill =
        color ??
        (selected ? Colors.white : Colors.white.withValues(alpha: 0.16));
    final Color iconColor = color != null
        ? Colors.white
        : (selected ? AppColor.primaryDark : Colors.white);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: loading ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: size,
              width: size,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: loading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Icon(icon, size: size * 0.42, color: iconColor),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: AppFonts.body(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
