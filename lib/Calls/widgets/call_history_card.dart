import 'package:latache/Utils/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/conversations_service.dart';

/// The calls made on one booking, under its details.
///
/// Secondary information, so it never gets in the way: while it loads, when the
/// booking has no calls, and when the list cannot be read, it draws nothing at
/// all rather than a spinner or an error on a screen that is about something
/// else.
class CallHistoryCard extends StatefulWidget {
  const CallHistoryCard({
    super.key,
    required this.bookingId,
    this.service,
    this.refreshKey,
  });

  final String bookingId;

  /// For tests; the app builds its own on the shared network layer.
  final ConversationsService? service;

  /// Changing it reads the list again — a call placed from this screen should
  /// appear without leaving it.
  final Object? refreshKey;

  @override
  State<CallHistoryCard> createState() => _CallHistoryCardState();
}

class _CallHistoryCardState extends State<CallHistoryCard> {
  /// Built only when the caller did not hand one in, and then kept.
  ConversationsService? _own;
  ConversationsService get _service =>
      widget.service ?? (_own ??= ConversationsService(FlutterDio()));

  List<CallRecord> _calls = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(CallHistoryCard old) {
    super.didUpdateWidget(old);
    if (old.bookingId != widget.bookingId) {
      // Another booking's calls must not linger while this one's load — or if
      // they never do.
      setState(() => _calls = const []);
      _load();
    } else if (old.refreshKey != widget.refreshKey) {
      _load();
    }
  }

  Future<void> _load() async {
    if (widget.bookingId.isEmpty) return;
    try {
      final List<CallRecord> calls = await _service.callHistory(
        widget.bookingId,
      );
      if (mounted) setState(() => _calls = calls);
    } catch (_) {
      // Left as it was: a history that will not load is not worth a message.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_calls.isEmpty) return const SizedBox.shrink();
    final AppLocalizations text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SoftCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(title: text.callHistoryTitle),
            const SizedBox(height: 10),
            for (final CallRecord call in _calls) _CallRow(call: call),
          ],
        ),
      ),
    );
  }
}

class _CallRow extends StatelessWidget {
  const _CallRow({required this.call});

  final CallRecord call;

  /// What happened, from this customer's side of it.
  String _outcome(AppLocalizations text) => switch (call.status) {
    CallStatus.ended =>
      call.durationSeconds > 0
          ? '${text.okCallEnded} · ${call.durationLabel}'
          : text.okCallEnded,
    CallStatus.rejected => text.okCallDeclined,
    CallStatus.cancelled =>
      call.isInitiator ? text.okCallCancelled : text.okMissedCall,
    CallStatus.missed =>
      call.isInitiator ? text.callNoAnswer : text.okMissedCall,
    CallStatus.failed => text.errCallFailed,
    CallStatus.ringing => text.callRinging,
    CallStatus.accepted => text.callConnected,
  };

  bool get _unanswered =>
      call.status == CallStatus.missed ||
      call.status == CallStatus.rejected ||
      call.status == CallStatus.failed ||
      (call.status == CallStatus.cancelled && !call.isInitiator);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final String title = call.isInitiator
        ? (call.isVideo ? text.callOutgoingVideo : text.callOutgoingVoice)
        : (call.isVideo ? text.callIncomingVideo : text.callIncomingVoice);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            call.isVideo
                ? Icons.videocam_outlined
                : call.isInitiator
                ? Icons.call_made_rounded
                : Icons.call_received_rounded,
            size: 20,
            color: _unanswered ? AppColor.danger : AppColor.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _outcome(text),
                  style: AppFonts.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _unanswered
                        ? AppColor.danger
                        : AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            DateFormat.MMMd(locale).add_jm().format(call.createdAt),
            style: AppFonts.body(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
