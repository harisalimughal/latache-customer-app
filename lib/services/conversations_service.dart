import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';
import 'dart:math' as math;

import 'package:latache/Calls/model/call.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// Chat, scoped to the customer–tasker pair.
///
/// A conversation holds everything the two have said across every job, and
/// exists independently of any booking: either side may write first, and the
/// server creates the row on the first message. So a thread is addressed
/// either by its `:conversationId` or — before it exists — by the other
/// party's user id through `with/:userId`.
class ConversationsService {
  ConversationsService(this._dio);

  final IDio _dio;

  /// `GET /api/conversations` — the Messages tab. One row per tasker, with
  /// the job in play (if any) and the ones before it.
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

  /// `GET /api/conversations/:conversationId` — one thread's header.
  Future<Conversation> conversation(String conversationId) async {
    final Map<String, dynamic> body = await _get(
      conversationById(conversationId),
      const {},
      tag: 'conversation',
    );
    return Conversation.fromJson(body);
  }

  /// `GET /api/conversations/with/:userId` — the thread with one tasker,
  /// whether or not anything has been said yet. A thread nobody has written
  /// in comes back with an empty id; the row is created on the first message.
  Future<Conversation> conversationWithUser(String userId) async {
    final Map<String, dynamic> body = await _get(
      conversationWith(userId),
      const {},
      tag: 'conversationWithUser',
    );
    return Conversation.fromJson(body);
  }

  /// `GET /api/conversations/:conversationId/messages`
  ///
  /// The endpoint pages two ways — a page number and an opaque cursor. The
  /// cursor is what the docs recommend for a long chat, so pass [cursor] to
  /// read further back; otherwise [page] is used.
  Future<MessagePage> messages(
    String conversationId, {
    String cursor = '',
    int page = 1,
    int limit = MESSAGES_PAGE_LIMIT,
  }) => _messages(
    conversationMessages(conversationId),
    cursor: cursor,
    page: page,
    limit: limit,
  );

  /// The same page, for a thread addressed by the tasker rather than by id.
  Future<MessagePage> messagesWithUser(
    String userId, {
    String cursor = '',
    int page = 1,
    int limit = MESSAGES_PAGE_LIMIT,
  }) => _messages(
    conversationWithMessages(userId),
    cursor: cursor,
    page: page,
    limit: limit,
  );

  Future<MessagePage> _messages(
    String url, {
    required String cursor,
    required int page,
    required int limit,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    if (cursor.isNotEmpty) query['cursor'] = cursor;
    return MessagePage.fromJson(await _get(url, query, tag: 'messages'));
  }

  /// `POST /api/conversations/:conversationId/messages`
  ///
  /// [clientMessageId] is the caller's own id for the message, echoed back in
  /// the response. It is what lets an optimistic bubble be matched to the real
  /// one instead of the thread showing both — and what stops a retry from
  /// posting the same message twice.
  Future<ChatMessage> send(
    String conversationId, {
    required String clientMessageId,
    required String body,
    List<Map<String, dynamic>> attachments = const [],
  }) => _send(
    conversationMessages(conversationId),
    clientMessageId: clientMessageId,
    body: body,
    attachments: attachments,
  );

  /// `POST /api/conversations/with/:userId/messages` — writes to a tasker the
  /// customer has no thread with yet, which is what creates it.
  Future<ChatMessage> sendToUser(
    String userId, {
    required String clientMessageId,
    required String body,
    List<Map<String, dynamic>> attachments = const [],
  }) => _send(
    conversationWithMessages(userId),
    clientMessageId: clientMessageId,
    body: body,
    attachments: attachments,
  );

  Future<ChatMessage> _send(
    String url, {
    required String clientMessageId,
    required String body,
    required List<Map<String, dynamic>> attachments,
  }) async {
    if (body.trim().isEmpty && attachments.isEmpty) {
      throw ApiError(message: appText.errWriteSomething);
    }

    dynamic result;
    try {
      result = await _dio.iPost(
        url,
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
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'send | catch | ConversationsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return ChatMessage.fromJson(Map<String, dynamic>.from(result));
  }

  /// `POST /api/conversations/:conversationId/read` — marks the thread read up
  /// to and including [throughMessageId]. Answers with how many it changed.
  Future<int> markRead(
    String conversationId, {
    required String throughMessageId,
  }) async {
    dynamic result;
    try {
      result = await _dio.iPost(
        conversationRead(conversationId),
        data: {'throughMessageId': throughMessageId},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'markRead | catch | ConversationsService',
      );
      throw error;
    }
    return result is Map ? asInt(result['updated']) : 0;
  }

  /// `GET /api/conversations/:bookingId/calls/:callId` — one call as the
  /// server has it. What settles a call action whose socket reply was lost.
  /// Calls are still booking-scoped.
  Future<Call> call(String bookingId, String callId) async => Call.fromJson(
    await _get(conversationCall(bookingId, callId), const {}, tag: 'call'),
  );

  /// `GET /api/conversations/:bookingId/calls` — the calls made on this
  /// booking, newest first. One page: a single job rarely has more than a
  /// handful.
  Future<List<CallRecord>> callHistory(String bookingId) async {
    final Map<String, dynamic> body = await _get(
      conversationCalls(bookingId),
      const {'limit': 30},
      tag: 'callHistory',
    );
    return PagedResponse.fromJson(body, CallRecord.fromJson).items;
  }

  /// Declines a ringing call. The REST twin of the socket's `call:reject`,
  /// for a Decline tapped while the app is closed: no socket to open, and no
  /// handshake to lose on a weak network.
  Future<void> rejectCall(
    String bookingId,
    String callId, {
    String reason = 'declined',
  }) async {
    try {
      await _dio.iPost(
        conversationCallReject(bookingId, callId),
        data: {'reason': reason},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'rejectCall | catch | ConversationsService',
      );
      throw error;
    }
  }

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
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | ConversationsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
