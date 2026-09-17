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
      case 'conversation_call':
        if (bookingId.isEmpty) return const FeedTarget();
        // Only a ring can still be answered; a missed call goes to the chat.
        return type.startsWith('missed_')
            ? ChatTarget(bookingId)
            : CallTarget(bookingId: bookingId, callId: id);
      case 'reschedule_proposal':
        return bookingId.isEmpty
            ? const FeedTarget()
            : TaskTarget(bookingId, proposalId: id);
      case 'dispute':
        return id.isEmpty ? const FeedTarget() : DisputeTarget(id);
      case 'booking':
        if (bookingId.isEmpty) return const FeedTarget();
        // A message about a booking opens its thread; everything else about
        // it — accepted, on the way, arrived, codes, completion, payment —
        // opens the task.
        return type == 'booking_message' || meta.containsKey('messageId')
            ? ChatTarget(bookingId)
            : TaskTarget(bookingId);
      case 'payment_transaction' || 'customer_wallet' || 'customer':
        return bookingId.isNotEmpty ? TaskTarget(bookingId) : const WalletTarget();
      case 'review':
        return bookingId.isNotEmpty
            ? TaskTarget(bookingId)
            : const FeedTarget();
    }
    if (type.startsWith('wallet_') || notification.category == NotificationCategory.wallet) {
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

final class ChatTarget extends NotificationTarget {
  const ChatTarget(this.bookingId);
  final String bookingId;

  @override
  bool operator ==(Object other) =>
      other is ChatTarget && other.bookingId == bookingId;
  @override
  int get hashCode => bookingId.hashCode;
}

/// A call that may still be ringing.
final class CallTarget extends NotificationTarget {
  const CallTarget({required this.bookingId, required this.callId});
  final String bookingId;
  final String callId;

  @override
  bool operator ==(Object other) =>
      other is CallTarget && other.bookingId == bookingId && other.callId == callId;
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
