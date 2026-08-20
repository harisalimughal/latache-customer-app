import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/tasker.dart';

/// One thread in the Messages tab: who it is with, and enough of the last
/// message to decide whether to open it.
///
/// A conversation is keyed by [taskerId] rather than by its own id, because the
/// booking screens open a chat knowing only the tasker — that is what lets the
/// sheet and the Messages tab land in the same thread.
@immutable
class Conversation {
  const Conversation({
    required this.id,
    required this.taskerId,
    required this.name,
    required this.profession,
    this.photoUrl = '',
    this.lastMessage = '',
    this.lastMessageAt,
    this.unreadCount = 0,
    this.online = false,
  });

  final String id;
  final String taskerId;
  final String name;
  final String profession;
  final String photoUrl;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool online;

  /// Opens a thread for a tasker the user has not messaged before — the case
  /// the booking flow hits the first time someone taps the chat nudge.
  factory Conversation.forTasker(Tasker tasker) => Conversation(
    id: 'tasker-${tasker.id}',
    taskerId: tasker.id,
    name: tasker.name,
    profession: tasker.profession,
    photoUrl: tasker.photoUrl,
    // Presence comes from the socket once it lands; until then the tasker is
    // shown as reachable, which is what the booking screens promise.
    online: true,
  );

  /// First name only, for the sheet header where the full name would wrap.
  String get firstName => name.split(' ').first;

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Conversation copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? online,
  }) => Conversation(
    id: id,
    taskerId: taskerId,
    name: name,
    profession: profession,
    photoUrl: photoUrl,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    unreadCount: unreadCount ?? this.unreadCount,
    online: online ?? this.online,
  );

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: (json['id'] ?? '').toString(),
    taskerId: (json['tasker_id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    profession: (json['profession'] ?? '').toString(),
    photoUrl: (json['photo'] ?? '').toString(),
    lastMessage: (json['last_message'] ?? '').toString(),
    lastMessageAt: DateTime.tryParse('${json['last_message_at']}'),
    unreadCount: int.tryParse('${json['unread_count']}') ?? 0,
    online: json['online'] == true,
  );
}
