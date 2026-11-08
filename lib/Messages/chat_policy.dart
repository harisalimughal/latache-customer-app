import 'package:flutter/material.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/toast_message.dart';
import 'package:latache/l10n/app_localizations.dart';

/// When a customer and a tasker may message each other: only while they have
/// an active booking together, exactly when they may call. A request nobody
/// has accepted, or a job that has finished, opens nothing.
///
/// The active states are the server's call policy
/// (`calls.allowedBookingStatuses`: accepted, on the way, arrived, working),
/// so calls and messages can never disagree. Earlier messages stay readable.
class ChatPolicy {
  const ChatPolicy._();

  /// Whether a booking in [status] lets the two of them message.
  static bool allows(BookingStatus? status, {RealtimeService? realtime}) {
    if (status == null) return false;
    final RealtimeService live = realtime ?? RealtimeService.shared;
    return live.callPolicy.allowedBookingStatuses.contains(status.apiValue);
  }

  /// Why messaging is closed for a booking in [status], or null when it is
  /// open. [name] is the tasker's first name.
  static String? blockedReason(
    AppLocalizations text, {
    required String name,
    required BookingStatus? status,
    RealtimeService? realtime,
  }) {
    if (allows(status, realtime: realtime)) return null;
    final String who = name.isEmpty ? text.uiYourTaskerLower : name;
    if (status == null || status == BookingStatus.unknown) {
      return text.chatLockedNoBooking(who);
    }
    if (status == BookingStatus.pending ||
        status == BookingStatus.awaitingPayment) {
      return text.chatLockedPending(who);
    }
    return text.chatLockedEnded(who);
  }

  /// For a button that opens a chat about one booking: true when it may
  /// open; otherwise says why, the way the call button does, and returns false.
  static bool guard(
    BuildContext context, {
    required String name,
    required BookingStatus status,
  }) {
    final String? blocked = blockedReason(
      AppLocalizations.of(context),
      name: name,
      status: status,
    );
    if (blocked == null) return true;
    ToastMessages.showToast(
      context: context,
      bgColor: AppColor.danger,
      icon: const Icon(Icons.speaker_notes_off_outlined, color: Colors.white),
      text: blocked,
    );
    return false;
  }
}
