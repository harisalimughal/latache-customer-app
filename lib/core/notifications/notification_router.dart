import 'dart:async';

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/incoming_call_watcher.dart';
import 'package:latache/Calls/view/call_screen.dart';
import 'package:latache/Calls/view_model/call_view_model.dart';
import 'package:latache/Disputes/view/dispute_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/view/notifications_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Support/view/support_ticket_screen.dart';
import 'package:latache/Tasker/view/task_details_screen.dart';
import 'package:latache/core/notifications/notification_target.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:provider/provider.dart';

/// Opens what a notification is about — from the feed, an in-app banner, or a
/// system push the customer tapped.
///
/// Works from the app's root navigator, so it can be called from anywhere,
/// including before any screen of the dashboard has a context of its own.
class NotificationRouter {
  NotificationRouter({
    required this._navigatorKey,
    this._realtime,
    this._conversations,
  });

  /// The app's router, set once at launch, so the feed and the banners can
  /// reach it without threading it through every screen.
  static NotificationRouter? shared;

  final GlobalKey<NavigatorState> _navigatorKey;
  final RealtimeService? _realtime;
  final ConversationsService? _conversations;

  /// Position of the Wallet tab in the dashboard's nav bar.
  static const int walletTabIndex = 3;

  Future<void> open(
    AppNotification notification, {
    bool answerCall = false,
  }) async {
    final NavigatorState? navigator = _navigatorKey.currentState;
    final BuildContext? context = _navigatorKey.currentContext;
    if (navigator == null || context == null) return;

    // Opening it is reading it.
    if (notification.id.isNotEmpty && !notification.read) {
      context.read<ProfileViewModel?>()?.markRead(notification);
    }

    final NotificationTarget target = NotificationTarget.of(notification);
    switch (target) {
      case TaskTarget(:final String bookingId, :final String proposalId):
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                TaskDetailsScreen(bookingId: bookingId, proposalId: proposalId),
          ),
        );
      case ChatTarget(:final String conversationId):
        final ChatViewModel? chat = context.read<ChatViewModel?>();
        if (chat == null) return;
        chat.openConversationId(conversationId);
        await navigator.push(
          MaterialPageRoute<void>(builder: (_) => const ChatScreen()),
        );
      case CallTarget(:final String bookingId, :final String callId):
        await _openCall(
          navigator,
          context,
          bookingId,
          callId,
          answer: answerCall,
        );
      case DisputeTarget(:final String disputeId):
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => DisputeScreen(disputeId: disputeId),
          ),
        );
      case SupportTarget(:final String ticketId):
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => SupportTicketScreen(ticketId: ticketId),
          ),
        );
      case WalletTarget():
        navigator.popUntil((route) => route.isFirst);
        context.read<HomeViewModel?>()?.goToTab(walletTabIndex);
      case FeedTarget():
        await navigator.push(
          MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
        );
    }
  }

  /// A call push can be tapped long after it rang, so the call is looked up
  /// first: still ringing opens the answer screen, anything else the chat
  /// with whoever called.
  Future<void> _openCall(
    NavigatorState navigator,
    BuildContext context,
    String bookingId,
    String callId, {
    bool answer = false,
  }) async {
    final RealtimeService realtime = _realtime ?? RealtimeService.shared;
    // This call is being opened from its notification. The socket replays
    // `call:incoming` as it connects after a cold start, and that must not
    // put a second, still-ringing screen on top.
    IncomingCallWatcher.claim(callId);
    Call? call;
    try {
      // Accepting goes over the socket, and on a cold start from the push it
      // is still connecting — an accept sent now is dropped, and the call
      // screen then reports the call as ended. So when the customer has
      // already pressed Accept, the connection is waited for first, and the
      // call read after that, so its state is not stale by the wait.
      if (answer) {
        await realtime.waitForConnection();
      } else {
        unawaited(realtime.start());
      }
      try {
        call = await (_conversations ?? ConversationsService(FlutterDio()))
            .call(bookingId, callId);
      } catch (e) {
        log(e.toString(), name: '_openCall | NotificationRouter');
      }
      if (call != null && call.status == CallStatus.ringing) {
        await navigator.push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => CallScreen(
              args: CallArgs.incoming(
                call!,
                myUserId: realtime.session?.userId ?? '',
                autoAccept: answer,
              ),
              realtime: realtime,
            ),
          ),
        );
        return;
      }
    } finally {
      IncomingCallWatcher.release(callId);
    }
    if (!context.mounted) return;
    final ChatViewModel? chat = context.read<ChatViewModel?>();
    final CallParty? caller = call?.otherPartyFor(
      realtime.session?.userId ?? '',
    );
    if (chat == null || caller == null || caller.id.isEmpty) {
      // Nothing to address a chat by: the task has a way into it.
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => TaskDetailsScreen(bookingId: bookingId),
        ),
      );
      return;
    }
    chat.openWithTasker(
      ChatParticipant(
        id: caller.id,
        name: caller.name,
        avatar: caller.avatar,
        role: 'tasker',
      ),
    );
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => const ChatScreen()),
    );
  }
}
