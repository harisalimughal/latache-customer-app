import 'package:flutter/foundation.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Home/model/currency.dart';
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
    this.lastSeenAt,
    this.isOnline,
  });

  final String id;
  final String name;
  final String avatar;

  /// "tasker" for everything this app opens.
  final String role;
  final String phoneCountryCode;
  final String phoneNumber;

  /// When they were last connected, as `otherParty.lastSeenAt` states it —
  /// refreshed by the server every minute while they are online. Null if
  /// they have never connected, or the response did not say.
  final DateTime? lastSeenAt;

  /// `otherParty.isOnline`, once the backend sends it; null until then, which
  /// means "unknown" rather than "offline".
  final bool? isOnline;

  bool get hasPhone => phoneNumber.trim().isNotEmpty;

  String get fullPhoneNumber => hasPhone ? '$phoneCountryCode$phoneNumber' : '';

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
        lastSeenAt: DateTime.tryParse(asText(json['lastSeenAt']))?.toLocal(),
        isOnline: json['isOnline'] is bool ? json['isOnline'] as bool : null,
      );

  static ChatParticipant read(Object? value) => value is Map
      ? ChatParticipant.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// A job the two of them have together, as the chat endpoints summarise it.
///
/// A conversation can span no bookings, one, or many, so this is context on a
/// thread rather than what the thread *is*.
@immutable
class ChatBooking {
  const ChatBooking({
    required this.id,
    this.status = BookingStatus.unknown,
    this.service = const TaskerService(id: '', name: '', slug: ''),
    this.date = '',
    this.startTime = '',
    this.endTime = '',
    this.venueAddress = '',
    this.locationLabel = '',
    this.hourlyRate = 0,
    this.currency = Currency.fallback,
    this.totalChargedAmount,
    this.paymentStatus = '',
    this.pendingProposalId = '',
  });

  final String id;
  final BookingStatus status;
  final TaskerService service;

  /// "YYYY-MM-DD" and "HH:mm", as sent.
  final String date;
  final String startTime;
  final String endTime;
  final String venueAddress;
  final String locationLabel;
  final double hourlyRate;
  final Currency currency;
  final double? totalChargedAmount;
  final String paymentStatus;

  /// A time the tasker has proposed and the customer has not answered.
  final String pendingProposalId;

  String get serviceName => service.name;

  DateTime? get scheduledAt {
    final DateTime? day = DateTime.tryParse(date);
    if (day == null) return null;
    final List<String> parts = startTime.split(':');
    return DateTime(
      day.year,
      day.month,
      day.day,
      parts.isEmpty ? 0 : (int.tryParse(parts[0]) ?? 0),
      parts.length < 2 ? 0 : (int.tryParse(parts[1]) ?? 0),
    );
  }

  static ChatBooking? read(Object? value) {
    if (value is! Map) return null;
    final Map<String, dynamic> json = Map<String, dynamic>.from(value);
    final String id = asText(json['id']);
    if (id.isEmpty) return null;
    final Map<String, dynamic> schedule = _map(json['schedule']);
    final Map<String, dynamic> location = _map(json['location']);
    final Map<String, dynamic> payment = _map(json['payment']);
    final Map<String, dynamic> proposal = _map(
      json['pendingRescheduleProposal'],
    );
    return ChatBooking(
      id: id,
      status: BookingStatusX.from(asText(json['status'])),
      service: TaskerService.read(json['service']),
      date: asText(schedule['date']),
      startTime: asText(schedule['startTime']),
      endTime: asText(schedule['endTime']),
      venueAddress: asText(location['venueAddress']),
      locationLabel: asText(location['label']),
      hourlyRate: asDouble(payment['hourlyRate']),
      currency: Currency.fromCode(asText(payment['currency'])),
      totalChargedAmount: payment['totalChargedAmount'] == null
          ? null
          : asDouble(payment['totalChargedAmount']),
      paymentStatus: asText(payment['paymentStatus']),
      pendingProposalId: asText(proposal['id']),
    );
  }

  static List<ChatBooking> readAll(Object? value) => [
    if (value is List)
      for (final Object? entry in value)
        if (ChatBooking.read(entry) case final ChatBooking booking) booking,
  ];
}

/// One thread in the Messages tab.
///
/// **Keyed by the two people, not by a booking.** One conversation holds
/// everything a customer and a tasker have ever said to each other, across
/// every job — and can exist before any job does, since either side may write
/// first. [activeBooking] is the job currently in play, when there is one.
///
/// [id] is empty for a thread nobody has written in yet: the server creates
/// the row on the first message, so the app opens such a conversation by the
/// tasker's id and gets an id back when the first message is sent.
@immutable
class Conversation {
  const Conversation({
    this.id = '',
    this.otherParty = ChatParticipant.none,
    this.lastMessage,
    this.lastMessageAt,
    this.lastCall,
    this.unreadCount = 0,
    this.activeBooking,
    this.bookingHistory = const [],
  });

  final String id;
  final ChatParticipant otherParty;

  /// The last message whole, not just its text — the row needs to know whether
  /// it was ours to draw a read tick beside it.
  final ChatMessage? lastMessage;
  final DateTime? lastMessageAt;

  /// The most recent call that finished, from `lastCall` on the row.
  final CallRecord? lastCall;
  final int unreadCount;

  /// The job under way between these two, if any.
  final ChatBooking? activeBooking;

  /// Everything else they have done together, newest first.
  final List<ChatBooking> bookingHistory;

  /// Whether the server has a row for this thread yet.
  bool get exists => id.isNotEmpty;

  /// What the app keys a thread by before it exists — the tasker.
  String get threadKey => exists ? id : 'with:${otherParty.id}';

  /// The tasker's id, which is how a thread with no messages is addressed.
  String get taskerId => otherParty.id;

  String get name => otherParty.name;
  String get photoUrl => otherParty.avatar;
  String get firstName => otherParty.firstName;
  String get initials => otherParty.initials;

  /// The booking a call would be about, or an empty string when there is none
  /// in play. Calls are still booking-scoped.
  String get bookingId => activeBooking?.id ?? '';

  /// The status a call is allowed (or not) by.
  BookingStatus get bookingStatus =>
      activeBooking?.status ?? BookingStatus.unknown;

  /// The row's second line: the trade they are working on, or last worked on.
  String get profession {
    final String active = activeBooking?.serviceName ?? '';
    if (active.isNotEmpty) return active;
    for (final ChatBooking booking in bookingHistory) {
      if (booking.serviceName.isNotEmpty) return booking.serviceName;
    }
    return '';
  }

  /// The preview text under the name.
  String get lastMessageText => lastMessage?.body ?? '';

  bool get hasUnread => unreadCount > 0;

  /// Whether a job is under way — what decides whether calls are offered.
  bool get isActive => activeBooking != null;

  Conversation copyWith({
    String? id,
    ChatMessage? lastMessage,
    DateTime? lastMessageAt,
    CallRecord? lastCall,
    int? unreadCount,
    ChatParticipant? otherParty,
    ChatBooking? activeBooking,
    List<ChatBooking>? bookingHistory,
  }) => Conversation(
    id: id ?? this.id,
    otherParty: otherParty ?? this.otherParty,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastCall: lastCall ?? this.lastCall,
    unreadCount: unreadCount ?? this.unreadCount,
    activeBooking: activeBooking ?? this.activeBooking,
    bookingHistory: bookingHistory ?? this.bookingHistory,
  );

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: asText(json['id']),
    otherParty: ChatParticipant.read(json['otherParty']),
    lastMessage: ChatMessage.read(json['lastMessage']),
    lastMessageAt: DateTime.tryParse(asText(json['lastMessageAt']))?.toLocal(),
    lastCall: json['lastCall'] is Map
        ? CallRecord.fromJson(Map<String, dynamic>.from(json['lastCall'] as Map))
        : null,
    unreadCount: asInt(json['unreadCount']),
    activeBooking: ChatBooking.read(json['activeBooking']),
    bookingHistory: ChatBooking.readAll(json['bookingHistory']),
  );

  /// A thread the app knows about from a tasker but has not fetched yet —
  /// what "Message" opens on while the real conversation is on its way.
  factory Conversation.withTasker({
    required ChatParticipant otherParty,
    String id = '',
    ChatBooking? activeBooking,
  }) => Conversation(
    id: id,
    otherParty: otherParty,
    activeBooking: activeBooking,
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

/// One page of a thread. It repeats the other party and the booking context,
/// so opening a chat from a deep link paints its header without a second call.
@immutable
class MessagePage {
  const MessagePage({
    required this.messages,
    this.conversationId = '',
    this.otherParty = ChatParticipant.none,
    this.activeBooking,
    this.bookingHistory = const [],
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
    this.nextCursor = '',
    this.hasMore = false,
  });

  final List<ChatMessage> messages;

  /// Empty when nobody has written in this thread yet.
  final String conversationId;
  final ChatParticipant otherParty;
  final ChatBooking? activeBooking;
  final List<ChatBooking> bookingHistory;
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
      conversationId: asText(json['conversationId']),
      otherParty: ChatParticipant.read(json['otherParty']),
      activeBooking: ChatBooking.read(json['activeBooking']),
      bookingHistory: ChatBooking.readAll(json['bookingHistory']),
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
      nextCursor: asText(json['nextCursor']),
      hasMore: json['hasMore'] == true,
    );
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};
