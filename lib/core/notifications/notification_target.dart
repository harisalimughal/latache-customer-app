import 'package:flutter/foundation.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Where tapping a notification takes the customer.
///
/// Decided from the notification alone — its `entityType`, `entityId`, `type`
/// and metadata — so a row in the feed, an in-app banner and a system push all
/// open the same place.
@immutable
sealed class NotificationTarget {
  const NotificationTarget();

  static NotificationTarget of(AppNotification notification) {
    final String entity = notification.entityType;
    final String id = notification.entityId;
    final String type = notification.type;
    final Map<String, dynamic> meta = notification.metadata;
    final String bookingId = notification.bookingId;

    switch (entity) {
      case 'conversation':
        // A message: chat is kept per customer–tasker pair, so the
        // notification names the conversation rather than a booking.
        return id.isEmpty ? const FeedTarget() : ChatTarget(id);
      case 'conversation_call':
        if (bookingId.isEmpty) return const FeedTarget();
        // The call is looked up on tap: one still ringing can be answered,
        // anything else — missed, ended — opens the chat with that tasker.
        return CallTarget(bookingId: bookingId, callId: id);
      case 'reschedule_proposal':
        return bookingId.isEmpty
            ? const FeedTarget()
            : TaskTarget(bookingId, proposalId: id);
      case 'dispute':
        return id.isEmpty ? const FeedTarget() : DisputeTarget(id);
      case 'support_ticket':
        // An agent replied, or the request was resolved.
        return id.isEmpty ? const FeedTarget() : SupportTarget(id);
      case 'booking':
        // Accepted, on the way, arrived, codes, completion, payment — the
        // task. (A message notification from before chat moved to
        // conversations lands here too; the task has a way into the chat.)
        return bookingId.isEmpty ? const FeedTarget() : TaskTarget(bookingId);
      case 'payment_transaction' || 'customer_wallet' || 'customer':
        return bookingId.isNotEmpty
            ? TaskTarget(bookingId)
            : const WalletTarget();
      case 'review':
        return bookingId.isNotEmpty
            ? TaskTarget(bookingId)
            : const FeedTarget();
    }
    if (type.startsWith('wallet_') ||
        notification.category == NotificationCategory.wallet) {
      return const WalletTarget();
    }
    if (bookingId.isNotEmpty && asText(meta['bookingId']).isNotEmpty) {
      return TaskTarget(bookingId);
    }
    return const FeedTarget();
  }
}

/// A task's details, optionally with a reschedule proposal to answer.
final class TaskTarget extends NotificationTarget {
  const TaskTarget(this.bookingId, {this.proposalId = ''});
  final String bookingId;
  final String proposalId;

  @override
  bool operator ==(Object other) =>
      other is TaskTarget &&
      other.bookingId == bookingId &&
      other.proposalId == proposalId;
  @override
  int get hashCode => Object.hash(bookingId, proposalId);
}

/// One conversation, by its id.
final class ChatTarget extends NotificationTarget {
  const ChatTarget(this.conversationId);
  final String conversationId;

  @override
  bool operator ==(Object other) =>
      other is ChatTarget && other.conversationId == conversationId;
  @override
  int get hashCode => conversationId.hashCode;
}

/// A call that may still be ringing.
final class CallTarget extends NotificationTarget {
  const CallTarget({required this.bookingId, required this.callId});
  final String bookingId;
  final String callId;

  @override
  bool operator ==(Object other) =>
      other is CallTarget &&
      other.bookingId == bookingId &&
      other.callId == callId;
  @override
  int get hashCode => Object.hash(bookingId, callId);
}

final class DisputeTarget extends NotificationTarget {
  const DisputeTarget(this.disputeId);
  final String disputeId;

  @override
  bool operator ==(Object other) =>
      other is DisputeTarget && other.disputeId == disputeId;
  @override
  int get hashCode => disputeId.hashCode;
}

final class WalletTarget extends NotificationTarget {
  const WalletTarget();
  @override
  bool operator ==(Object other) => other is WalletTarget;
  @override
  int get hashCode => 1;
}

/// Nowhere more specific than the notification feed itself.
final class FeedTarget extends NotificationTarget {
  const FeedTarget();
  @override
  bool operator ==(Object other) => other is FeedTarget;
  @override
  int get hashCode => 0;
}

/// One support request's conversation.
final class SupportTarget extends NotificationTarget {
  const SupportTarget(this.ticketId);
  final String ticketId;

  @override
  bool operator ==(Object other) =>
      other is SupportTarget && other.ticketId == ticketId;

  @override
  int get hashCode => ticketId.hashCode;
}
