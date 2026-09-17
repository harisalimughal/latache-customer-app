import 'dart:developer';
import 'dart:math' as math;

import 'package:latache/Calls/model/call.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// Chat, scoped to a booking.
///
/// Every endpoint here is addressed by `:bookingId` — there is no way to reach
/// a thread by tasker, because a conversation only exists once a booking does.
class ConversationsService {
  ConversationsService(this._dio);

  final IDio _dio;

  /// `GET /api/conversations` — the Messages tab.
  Future<ConversationPage> conversations({
    String search = '',
    int page = 1,
    int limit = FEED_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    if (search.trim().isNotEmpty) query['search'] = search.trim();

    final Map<String, dynamic> body = await _get(
      CONVERSATIONS,
      query,
      tag: 'conversations',
    );
    return ConversationPage.fromJson(body);
  }

  /// `GET /api/conversations/unread-count` — the badge on the Messages tab.
  Future<int> unreadCount() async {
    final Map<String, dynamic> body = await _get(
      CONVERSATIONS_UNREAD_COUNT,
      const {},
      tag: 'unreadCount',
    );
    return asInt(body['unreadCount']);
  }

  /// `GET /api/conversations/:bookingId` — one thread's header, without its
  /// messages. What "Message Tasker" opens on before the history lands.
  Future<Conversation> conversation(String bookingId) async {
    final Map<String, dynamic> body = await _get(
      conversationById(bookingId),
      const {},
      tag: 'conversation',
    );
    return Conversation.fromJson(body);
  }

  /// `GET /api/conversations/:bookingId/messages`
  ///
  /// The endpoint pages two ways — a page number and an opaque cursor. The
  /// cursor is what the docs recommend for a long chat, so pass [cursor] to
  /// read further back; otherwise [page] is used.
  Future<MessagePage> messages(
    String bookingId, {
    String cursor = '',
    int page = 1,
    int limit = MESSAGES_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    if (cursor.isNotEmpty) query['cursor'] = cursor;

    final Map<String, dynamic> body = await _get(
      conversationMessages(bookingId),
      query,
      tag: 'messages',
    );
    return MessagePage.fromJson(body);
  }

  /// `POST /api/conversations/:bookingId/messages`
  ///
  /// [clientMessageId] is the caller's own id for the message, echoed back in
  /// the response. It is what lets an optimistic bubble be matched to the real
  /// one instead of the thread showing both — and what stops a retry from
  /// posting the same message twice.
  Future<ChatMessage> send(
    String bookingId, {
    required String clientMessageId,
    required String body,
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    if (body.trim().isEmpty && attachments.isEmpty) {
      throw ApiError(message: 'Write something to send.');
    }

    dynamic result;
    try {
      result = await _dio.iPost(
        conversationMessages(bookingId),
        data: {
          'clientMessageId': clientMessageId,
          // Left out rather than sent empty for a photo with no caption: the
          // attachments are the message.
          if (body.trim().isNotEmpty) 'body': body,
          if (attachments.isNotEmpty) 'attachments': attachments,
        },
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'send | catch | ConversationsService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }
    return ChatMessage.fromJson(Map<String, dynamic>.from(result));
  }

  /// `POST /api/conversations/:bookingId/read` — marks the thread read up to
  /// and including [throughMessageId]. Answers with how many it changed.
  Future<int> markRead(String bookingId, {required String throughMessageId}) async {
    dynamic result;
    try {
      result = await _dio.iPost(
        conversationRead(bookingId),
        data: {'throughMessageId': throughMessageId},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'markRead | catch | ConversationsService');
      throw error;
    }
    return result is Map ? asInt(result['updated']) : 0;
  }

  /// `GET /api/conversations/:bookingId/calls/:callId` — one call as the
  /// server has it. What settles a call action whose socket reply was lost.
  Future<Call> call(String bookingId, String callId) async =>
      Call.fromJson(
        await _get(conversationCall(bookingId, callId), const {}, tag: 'call'),
      );

  /// A client id for one outgoing message.
  ///
  /// The documented examples are ULIDs; what matters is only that it is unique
  /// per message and sortable, so time plus randomness does the job without
  /// pulling in a dependency for it.
  static String newClientMessageId() {
    final int now = DateTime.now().microsecondsSinceEpoch;
    final int noise = math.Random().nextInt(1 << 32);
    return 'msg-$now-${noise.toRadixString(16)}';
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> query, {
    required String tag,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(url, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: '$tag | catch | ConversationsService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }
    return Map<String, dynamic>.from(result);
  }
}
