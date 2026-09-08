import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// The other person in a conversation — for a customer, the tasker.
///
/// Its phone fields only arrive once the two sides are allowed to reach each
/// other, which is why [hasPhone] gates the call button rather than the screen
/// assuming there is a number.
@immutable
class ChatParticipant {
  const ChatParticipant({
    this.id = '',
    this.name = '',
    this.avatar = '',
    this.role = '',
    this.phoneCountryCode = '',
    this.phoneNumber = '',
  });

  final String id;
  final String name;
  final String avatar;

  /// "tasker" for everything this app opens.
  final String role;
  final String phoneCountryCode;
  final String phoneNumber;

  bool get hasPhone => phoneNumber.trim().isNotEmpty;

  String get fullPhoneNumber =>
      hasPhone ? '$phoneCountryCode$phoneNumber' : '';

  String get firstName {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static const ChatParticipant none = ChatParticipant();

  factory ChatParticipant.fromJson(Map<String, dynamic> json) =>
      ChatParticipant(
        id: asText(json['id']),
        name: asText(json['name']),
        avatar: asText(json['avatar'] ?? json['profilePicture']),
        role: asText(json['role']),
        phoneCountryCode: asText(json['phoneCountryCode']),
        phoneNumber: asText(json['phoneNumber']),
      );

  static ChatParticipant read(Object? value) => value is Map
      ? ChatParticipant.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// One thread in the Messages tab.
///
/// **Keyed by booking.** A conversation exists because a booking does — the
/// API scopes every message endpoint to a `:bookingId`, and there is no way to
/// address a thread by tasker. That is what decides where a chat can be opened
/// from: after a booking exists, not before it.
@immutable
class Conversation {
  const Conversation({
    required this.bookingId,
    this.otherParty = ChatParticipant.none,
    this.service = const TaskerService(id: '', name: '', slug: ''),
    this.bookingStatus = BookingStatus.unknown,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String bookingId;
  final ChatParticipant otherParty;
  final TaskerService service;
  final BookingStatus bookingStatus;

  /// The last message whole, not just its text — the row needs to know whether
  /// it was ours to draw a read tick beside it.
  final ChatMessage? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  /// The thread's identity, which is the booking's.
  String get id => bookingId;

  /// The tasker's id, for screens that reach for the person rather than the job.
  String get taskerId => otherParty.id;

  String get name => otherParty.name;
  String get photoUrl => otherParty.avatar;
  String get firstName => otherParty.firstName;
  String get initials => otherParty.initials;

  /// The row's second line: the trade this booking is for.
  String get profession => service.name;

  /// The preview text under the name.
  String get lastMessageText => lastMessage?.body ?? '';

  bool get hasUnread => unreadCount > 0;

  /// Whether the thread is still live. A completed or cancelled booking keeps
  /// its history but is no longer somewhere to start a conversation.
  bool get isActive =>
      bookingStatus.isUpcoming || bookingStatus == BookingStatus.inProgress;

  Conversation copyWith({
    ChatMessage? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) => Conversation(
    bookingId: bookingId,
    otherParty: otherParty,
    service: service,
    bookingStatus: bookingStatus,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    bookingId: asText(json['bookingId']),
    otherParty: ChatParticipant.read(json['otherParty']),
    service: TaskerService.read(json['service']),
    bookingStatus: BookingStatusX.from(asText(json['bookingStatus'])),
    lastMessage: ChatMessage.read(json['lastMessage']),
    lastMessageAt: DateTime.tryParse(asText(json['lastMessageAt']))?.toLocal(),
    unreadCount: asInt(json['unreadCount']),
  );

  /// A thread the app knows about from a booking but has not fetched yet —
  /// what "Message Tasker" on the confirmation screen opens while the real
  /// conversation is on its way.
  factory Conversation.forBooking({
    required String bookingId,
    required ChatParticipant otherParty,
    TaskerService? service,
    BookingStatus status = BookingStatus.confirmed,
  }) => Conversation(
    bookingId: bookingId,
    otherParty: otherParty,
    service: service ?? const TaskerService(id: '', name: '', slug: ''),
    bookingStatus: status,
  );
}

/// The conversations envelope.
@immutable
class ConversationPage {
  const ConversationPage({
    required this.conversations,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<Conversation> conversations;
  final int page;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;

  static const ConversationPage empty = ConversationPage(conversations: []);

  factory ConversationPage.fromJson(Map<String, dynamic> json) {
    final PagedResponse<Conversation> paged = PagedResponse.fromJson(
      json,
      Conversation.fromJson,
    );
    return ConversationPage(
      conversations: paged.items,
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }
}

/// One page of a thread. It repeats the other party, so opening a chat from a
/// deep link paints its header without a second call.
@immutable
class MessagePage {
  const MessagePage({
    required this.messages,
    this.bookingId = '',
    this.otherParty = ChatParticipant.none,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
    this.nextCursor = '',
    this.hasMore = false,
  });

  final List<ChatMessage> messages;
  final String bookingId;
  final ChatParticipant otherParty;
  final int page;
  final int totalItems;
  final int totalPages;

  /// Cursor for the page *before* this one — a chat pages backwards into its
  /// history, unlike a feed.
  final String nextCursor;
  final bool hasMore;

  bool get canLoadMore => hasMore || page < totalPages;

  static const MessagePage empty = MessagePage(messages: []);

  factory MessagePage.fromJson(Map<String, dynamic> json) {
    final PagedResponse<ChatMessage> paged = PagedResponse.fromJson(
      json,
      ChatMessage.fromJson,
    );
    return MessagePage(
      messages: paged.items,
      bookingId: asText(json['bookingId']),
      otherParty: ChatParticipant.read(json['otherParty']),
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
      nextCursor: asText(json['nextCursor']),
      hasMore: json['hasMore'] == true,
    );
  }
}
