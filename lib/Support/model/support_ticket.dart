import 'package:flutter/material.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What a support request is about. The backend's categories, less the ones
/// only a tasker has a use for (verification, elite, appeal).
enum SupportCategory {
  booking('booking', 'A booking', Icons.event_note_rounded),
  payment(
    'payment',
    'Payments & wallet',
    Icons.account_balance_wallet_outlined,
  ),
  account('account', 'My account', Icons.person_outline_rounded),
  profile('profile', 'My profile', Icons.badge_outlined),
  technical('technical', 'App not working', Icons.build_outlined),
  other('other', 'Something else', Icons.help_outline_rounded);

  const SupportCategory(this.apiValue, this.label, this.icon);

  final String apiValue;
  final String label;
  final IconData icon;

  static SupportCategory parse(String value) =>
      SupportCategory.values.firstWhere(
        (c) => c.apiValue == value,
        orElse: () => SupportCategory.other,
      );
}

/// Where a request stands, as `status` names it.
enum SupportStatus {
  open('open', 'Open'),

  /// Support asked the customer something; replying moves it back to open.
  waiting('waiting', 'Needs your reply'),
  inProgress('in_progress', 'In progress'),
  escalated('escalated', 'Escalated'),
  resolved('resolved', 'Resolved'),
  closed('closed', 'Closed');

  const SupportStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Resolved or closed: replying needs a reopen first.
  bool get isFinished => this == resolved || this == closed;

  static SupportStatus parse(String value) => SupportStatus.values.firstWhere(
    (s) => s.apiValue == value,
    orElse: () => SupportStatus.open,
  );
}

DateTime? _date(Object? value) => DateTime.tryParse(asText(value))?.toLocal();

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

/// One support request, from the list or its detail.
@immutable
class SupportTicket {
  const SupportTicket({
    required this.id,
    this.reference = '',
    this.subject = '',
    this.category = SupportCategory.other,
    this.status = SupportStatus.open,
    this.description = '',
    this.agentName = '',
    this.unreadCount = 0,
    this.resolutionSummary = '',
    this.bookingId = '',
    this.bookingServiceName = '',
    this.feedbackScore = 0,
    this.lastMessageAt,
    this.createdAt,
    this.isLiveChat = false,
  });

  /// The numeric id every endpoint is addressed by.
  final String id;

  /// "TKT-0042" — what the customer quotes.
  final String reference;
  final String subject;
  final SupportCategory category;
  final SupportStatus status;

  /// Only on the detail.
  final String description;

  /// Empty until an agent picks it up.
  final String agentName;
  final int unreadCount;
  final String resolutionSummary;

  /// The booking the request is about, when there is one (detail only).
  final String bookingId;
  final String bookingServiceName;

  /// 1–5 once the customer rated the help; 0 before.
  final int feedbackScore;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  /// Opened as a live chat (`channel: live_chat`) rather than a ticket. The
  /// same request underneath; the app treats it as a conversation.
  final bool isLiveChat;

  bool get canRate => status.isFinished && feedbackScore == 0;

  SupportTicket copyWith({SupportStatus? status, int? unreadCount}) =>
      SupportTicket(
        id: id,
        reference: reference,
        subject: subject,
        category: category,
        status: status ?? this.status,
        description: description,
        agentName: agentName,
        unreadCount: unreadCount ?? this.unreadCount,
        resolutionSummary: resolutionSummary,
        bookingId: bookingId,
        bookingServiceName: bookingServiceName,
        feedbackScore: feedbackScore,
        lastMessageAt: lastMessageAt,
        createdAt: createdAt,
        isLiveChat: isLiveChat,
      );

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> agent = _map(json['assignedAgent']);
    final Map<String, dynamic> booking = _map(json['booking']);
    final Map<String, dynamic> feedback = _map(json['feedback']);
    return SupportTicket(
      id: asText(json['id']),
      reference: asText(json['ticketId']),
      subject: asText(json['subject']),
      category: SupportCategory.parse(asText(json['category'])),
      status: SupportStatus.parse(asText(json['status'])),
      description: asText(json['description']),
      agentName: asText(agent['name']),
      unreadCount: asInt(json['unreadCount']),
      resolutionSummary: asText(json['resolutionSummary']),
      bookingId: asText(booking['id']),
      bookingServiceName: asText(_map(booking['service'])['name']),
      feedbackScore: asInt(feedback['score']),
      lastMessageAt: _date(json['lastMessageAt']),
      createdAt: _date(json['createdAt']),
      isLiveChat: asText(json['channel']) == 'live_chat',
    );
  }
}

/// A file on a support message.
@immutable
class SupportAttachment {
  const SupportAttachment({
    required this.url,
    this.name = '',
    this.mimeType = '',
  });

  final String url;
  final String name;
  final String mimeType;

  bool get isImage => mimeType.isEmpty || mimeType.startsWith('image/');

  factory SupportAttachment.fromJson(Map<String, dynamic> json) =>
      SupportAttachment(
        url: asText(json['secureUrl'] ?? json['url']),
        name: asText(json['originalFileName']),
        mimeType: asText(json['mimeType']),
      );
}

/// One message in a request's conversation — the customer's, or an agent's.
@immutable
class SupportMessage {
  const SupportMessage({
    required this.id,
    this.clientMessageId = '',
    this.senderRole = '',
    this.senderName = '',
    this.body = '',
    this.attachments = const [],
    this.readAt,
    this.createdAt,
    this.pending = false,
  });

  final String id;
  final String clientMessageId;

  /// `customer` for this app's user; `admin` / `super_admin` for support.
  final String senderRole;
  final String senderName;
  final String body;
  final List<SupportAttachment> attachments;
  final DateTime? readAt;
  final DateTime? createdAt;

  /// Shown straight away while the send is in flight.
  final bool pending;

  bool get fromSupport => senderRole == 'admin' || senderRole == 'super_admin';

  /// The REST shape nests the sender; the `support:message` push names only
  /// its role. Both are read here.
  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> sender = _map(json['sender']);
    return SupportMessage(
      id: asText(json['id']),
      clientMessageId: asText(json['clientMessageId']),
      senderRole: asText(sender['role']).isNotEmpty
          ? asText(sender['role'])
          : asText(json['senderRole']),
      senderName: asText(sender['name']),
      body: asText(json['body']),
      attachments: [
        if (json['attachments'] is List)
          for (final Object? entry in json['attachments'] as List)
            if (entry is Map)
              SupportAttachment.fromJson(Map<String, dynamic>.from(entry)),
      ],
      readAt: _date(json['readAt']),
      createdAt: _date(json['createdAt']),
    );
  }
}
