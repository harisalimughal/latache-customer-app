import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';

/// Whether a finished call connected: talked to each other, rather than
/// missed, cancelled or declined.
bool callConnected(CallRecord call) =>
    call.status == CallStatus.ended && call.durationSeconds > 0;

/// Whether a call belongs in a thread or a row: only ones that are over, and
/// not a failed attempt.
bool callIsHistory(CallRecord call) =>
    call.status.isOver && call.status != CallStatus.failed;

/// A finished call in words: "Missed voice call", "Video call cancelled", or
/// "Voice call · 2:05" when it connected.
String callSummaryText(AppLocalizations text, CallRecord call) {
  final bool video = call.isVideo;
  switch (call.status) {
    case CallStatus.missed:
      // The person who rang hears "no answer"; the one rung, "missed".
      return call.isInitiator
          ? (video ? text.callPillNoAnswerVideo : text.callPillNoAnswerVoice)
          : (video ? text.callPillMissedVideo : text.callPillMissedVoice);
    case CallStatus.cancelled:
      return video ? text.callPillCancelledVideo : text.callPillCancelledVoice;
    case CallStatus.rejected:
      return video ? text.callPillDeclinedVideo : text.callPillDeclinedVoice;
    default:
      final String kind = video ? text.uiVideoCall : text.uiVoiceCall;
      return callConnected(call) ? '$kind · ${call.durationLabel}' : kind;
  }
}

/// The icon that goes with [callSummaryText].
IconData callIcon(CallRecord call) {
  if (callConnected(call)) {
    return call.isVideo ? Icons.videocam_outlined : Icons.call_outlined;
  }
  return call.isVideo ? Icons.videocam_off_outlined : Icons.phone_missed_rounded;
}

/// A call that is over, as a centred line in the thread: red when it did not
/// connect (missed, cancelled, declined), quiet with its length when it did.
class CallNotice extends StatelessWidget {
  const CallNotice({super.key, required this.call});

  final CallRecord call;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final bool failed = !callConnected(call);
    final Color ink = failed ? AppColor.danger : AppColor.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: failed ? AppColor.dangerLight : AppColor.fieldFill,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(callIcon(call), size: 18, color: ink),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  callSummaryText(text, call),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                DateFormat.jm(locale).format(call.createdAt),
                style: AppFonts.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
