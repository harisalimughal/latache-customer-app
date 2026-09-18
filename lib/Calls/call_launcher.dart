import 'package:flutter/material.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/toast_message.dart';

/// Places a call about a booking — from the chat header or a task's details —
/// after checking it can be placed at all.
///
/// Calls are only possible over a live connection, and only while the booking
/// is in a state the server allows them in (accepted and not yet finished).
/// Saying why up front beats a call screen that rings and fails.
class CallLauncher {
  const CallLauncher._();

  /// Whether [status] allows a call, per the server's policy.
  static bool allows(BookingStatus status, {RealtimeService? realtime}) {
    final RealtimeService live = realtime ?? RealtimeService.shared;
    return live.callPolicy.allowsCallDuring(status.apiValue);
  }

  static Future<void> start(
    BuildContext context, {
    required String bookingId,
    required BookingStatus status,
    required CallParty party,
    required CallType type,
    String serviceName = '',
    RealtimeService? realtime,
  }) async {
    final RealtimeService live = realtime ?? RealtimeService.shared;
    final String name = party.firstName.isEmpty ? 'your tasker' : party.firstName;
    final String? blocked = !live.isConnected
        ? 'Calls need a live connection. Check your internet and try again.'
        : bookingId.isEmpty
        // Chat spans every job with a tasker, but a call is about one: with
        // nothing booked there is nothing to call about yet.
        ? 'You can call $name once you have a booking with them.'
        : !live.callPolicy.enabled
        ? 'Calls are not available right now.'
        : status == BookingStatus.pending
        ? 'You can call $name once they accept the booking.'
        : status.isClosed || status == BookingStatus.awaitingApproval
        ? 'Calls are only available while the job is booked or under way.'
        : !live.callPolicy.allowsCallDuring(status.apiValue)
        ? 'Calls are not available for this booking right now.'
        : null;
    if (blocked != null) {
      ToastMessages.showToast(
        context: context,
        bgColor: AppColor.danger,
        icon: const Icon(Icons.phone_disabled_rounded, color: Colors.white),
        text: blocked,
      );
      return;
    }
    await CallScreen.open(
      context,
      CallArgs.outgoing(
        bookingId: bookingId,
        party: party,
        type: type,
        serviceName: serviceName,
      ),
      realtime: realtime,
    );
  }
}
