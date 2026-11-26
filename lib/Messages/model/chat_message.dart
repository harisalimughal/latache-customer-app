import 'package:flutter/foundation.dart';
import 'package:latache/Messages/model/activity_card.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Where a message got to.
///
/// Only [sent] comes from the server. The other two are local: a bubble is
/// drawn the moment the user hits send, and it has to be able to say whether
/// it actually arrived.
enum MessageStatus { sending, sent, failed }

/// One bubble in a conversation, as
/// `GET /api/conversations/:conversationId/messages`
/// returns it.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.body,
    required this.isMine,
    required this.createdAt,
    this.clientMessageId = '',
    this.conversationId = '',
    this.bookingId = '',
    this.senderId = '',
    this.attachments = const [],
    this.localImages = const [],
    this.readAt,
    this.status = MessageStatus.sent,
    this.activity,
  });

  final String id;

  /// The id the client minted before sending. The server echoes it back, which
  /// is how an optimistic bubble is matched to the real message rather than
  /// appearing twice.
  final String clientMessageId;

  /// The thread this belongs to. Empty only on a bubble drawn before the
  /// server has created the conversation.
  final String conversationId;

  /// The job it was sent about, when the backend could tie it to one. A
  /// conversation spans many bookings, so this is often empty.
  final String bookingId;
  final String senderId;

  /// The API's `body`.
  final String body;

  /// The API's `isMine` — drives which side the bubble sits on and its colour:
  /// the user's messages are terracotta on the right, the tasker's cream on
  /// the left. Trusted over comparing [senderId] to the signed-in user, since
  /// only the server knows who is asking.
  final bool isMine;

  /// Files sent with the message. Same shape as a booking's attachments.
  final List<BookingAttachment> attachments;

  /// The photos as picked, on this device. Set on a photo message the user is
  /// sending, so the bubble shows them the instant send is tapped — not after
  /// the upload — and kept once the server answers, so the bubble does not
  /// blink while the uploaded copies load. Never read from the API.
  final List<Uint8List> localImages;

  /// When the other party read it. Null while unread.
  final DateTime? readAt;

  final DateTime createdAt;
  final MessageStatus status;

  /// Set when this is an automatic booking-activity card (payment, the
  /// tasker on the way, job completed, invoice…) rather than something a
  /// person typed. It is drawn as a card, never as the customer's bubble.
  final ActivityCard? activity;

  bool get isActivity => activity != null;

  bool get isRead => readAt != null;
  bool get hasAttachments => attachments.isNotEmpty;

  /// How many photos the bubble draws: the local copies while they are the
  /// only ones, the uploaded ones after.
  int get imageCount => localImages.isNotEmpty
      ? localImages.length
      : attachments.where((a) => a.isImage).length;
  bool get isPending => status == MessageStatus.sending;
  bool get hasFailed => status == MessageStatus.failed;

  /// What the older screens called the bubble's text.
  String get text => body;

  /// What the older screens called [isMine].
  bool get fromMe => isMine;

  /// What the older screens called [createdAt].
  DateTime get sentAt => createdAt;

  ChatMessage copyWith({
    MessageStatus? status,
    DateTime? readAt,
    List<Uint8List>? localImages,
  }) => ChatMessage(
    id: id,
    body: body,
    isMine: isMine,
    createdAt: createdAt,
    clientMessageId: clientMessageId,
    conversationId: conversationId,
    bookingId: bookingId,
    senderId: senderId,
    attachments: attachments,
    localImages: localImages ?? this.localImages,
    readAt: readAt ?? this.readAt,
    status: status ?? this.status,
    activity: activity,
  );

  /// [mine] decides the side for a payload that does not say — a
  /// `conversation:message` push carries the sender's id, not `isMine`.
  factory ChatMessage.fromJson(Map<String, dynamic> json, {bool? mine}) {
    final Object? files = json['attachments'];
    return ChatMessage(
      id: asText(json['id']),
      clientMessageId: asText(json['clientMessageId']),
      conversationId: asText(json['conversationId']),
      bookingId: asText(json['bookingId']),
      senderId: asText(json['senderId']),
      body: asText(json['body']),
      isMine: json.containsKey('isMine')
          ? json['isMine'] == true
          : (mine ?? false),
      attachments: [
        if (files is List)
          for (final entry in files)
            if (entry is Map)
              BookingAttachment.fromJson(Map<String, dynamic>.from(entry)),
      ],
      readAt: DateTime.tryParse(asText(json['readAt']))?.toLocal(),
      // A bubble with no timestamp sorts to now rather than breaking the day
      // separators above it.
      createdAt:
          DateTime.tryParse(asText(json['createdAt']))?.toLocal() ??
          DateTime.now(),
      activity: ActivityCard.fromMessage(json),
    );
  }

  static ChatMessage? read(Object? value) => value is Map
      ? ChatMessage.fromJson(Map<String, dynamic>.from(value))
      : null;

  /// The bubble drawn the instant the user hits send, before the server has
  /// answered. [clientMessageId] is what the real message is matched on when
  /// it comes back.
  factory ChatMessage.pending({
    required String clientMessageId,
    required String conversationId,
    required String body,
    List<Uint8List> localImages = const [],
  }) => ChatMessage(
    // No server id yet; the client id stands in so the list has a stable key.
    id: clientMessageId,
    clientMessageId: clientMessageId,
    conversationId: conversationId,
    body: body,
    isMine: true,
    localImages: localImages,
    createdAt: DateTime.now(),
    status: MessageStatus.sending,
  );
}
