/// One bubble in a conversation — in the full Messages thread and in the chat
/// sheet the booking screens pull up, which render the same messages.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.fromMe,
    required this.sentAt,
  });

  final String id;
  final String text;

  /// Drives which side the bubble sits on and its colour: the user's messages
  /// are terracotta on the right, the tasker's cream on the left.
  final bool fromMe;
  final DateTime sentAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: (json['id'] ?? '').toString(),
    text: (json['text'] ?? '').toString(),
    fromMe: json['from_me'] == true,
    sentAt: DateTime.tryParse('${json['sent_at']}') ?? DateTime.now(),
  );
}
