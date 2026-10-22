import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';
import 'dart:math' as math;

import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/uploads_service.dart';

/// Asking Latache for help:
///
/// * `GET/POST /api/support/tickets` — the customer's requests, and a new one
/// * `GET /api/support/tickets/capabilities` — whether live chat is on
/// * `GET /api/support/tickets/unread-count` — replies not yet seen
/// * `GET /api/support/tickets/:id` — one request
/// * `GET/POST /api/support/tickets/:id/messages` — its conversation
/// * `POST /api/support/tickets/:id/read` — replies seen
/// * `POST /api/support/tickets/:id/actions` — close or reopen
/// * `POST /api/support/tickets/:id/feedback` — rate the help, once finished
class SupportService {
  SupportService(this._dio);

  final IDio _dio;

  Future<List<SupportTicket>> tickets() async {
    final Map<String, dynamic> body = await _get(
      SUPPORT_TICKETS,
      'tickets',
      query: {'limit': 50},
    );
    return PagedResponse<SupportTicket>.fromJson(
      body,
      SupportTicket.fromJson,
    ).items;
  }

  /// `GET /api/support/tickets/capabilities` — whether live chat is switched
  /// on. An admin can turn it off, in which case opening one is refused.
  Future<bool> liveChatEnabled() async {
    final Map<String, dynamic> body = await _get(
      SUPPORT_CAPABILITIES,
      'capabilities',
    );
    return body['liveChatEnabled'] != false;
  }


  Future<int> unreadCount() async =>
      asInt((await _get(SUPPORT_UNREAD, 'unreadCount'))['unreadCount']);

  Future<SupportTicket> ticket(String id) async =>
      _ticket(await _get(supportTicketById(id), 'ticket'));

  /// Opens a request. [clientRequestId] makes a retry return the same one.
  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String description,
    String bookingId = '',
    List<UploadedFile> attachments = const [],
    String? clientRequestId,
    bool liveChat = false,
  }) async => _ticket(
    await _post(SUPPORT_TICKETS, 'create', {
      'clientRequestId': clientRequestId ?? newKey('ticket'),
      // The same request either way; `live_chat` is what puts it in the
      // support team's live-chat queue and gives it chat semantics.
      'channel': liveChat ? 'live_chat' : 'ticket',
      'category': category.apiValue,
      'subject': subject.trim(),
      'description': description.trim(),
      if (int.tryParse(bookingId) != null) 'bookingId': int.parse(bookingId),
      if (attachments.isNotEmpty)
        'attachments': [
          for (final UploadedFile file in attachments)
            file.toSupportAttachment(),
        ],
    }),
  );

  /// The latest page of the conversation, oldest first.
  Future<List<SupportMessage>> messages(String id) async {
    final Map<String, dynamic> body = await _get(
      supportTicketMessages(id),
      'messages',
      query: {'limit': 100},
    );
    return PagedResponse<SupportMessage>.fromJson(
      body,
      SupportMessage.fromJson,
    ).items;
  }

  Future<SupportMessage> send(
    String id, {
    required String clientMessageId,
    String body = '',
    List<UploadedFile> attachments = const [],
  }) async {
    final Map<String, dynamic> result = await _post(
      supportTicketMessages(id),
      'send',
      {
        'clientMessageId': clientMessageId,
        if (body.trim().isNotEmpty) 'body': body.trim(),
        if (attachments.isNotEmpty)
          'attachments': [
            for (final UploadedFile file in attachments)
              file.toSupportAttachment(),
          ],
      },
    );
    return SupportMessage.fromJson(result);
  }

  Future<void> markRead(String id) async {
    await _post(supportTicketRead(id), 'markRead', const {});
  }

  Future<SupportTicket> close(String id) async => _ticket(
    await _post(supportTicketActions(id), 'close', {'action': 'close'}),
  );

  Future<SupportTicket> reopen(String id) async => _ticket(
    await _post(supportTicketActions(id), 'reopen', {'action': 'reopen'}),
  );

  Future<void> rate(
    String id, {
    required int score,
    String comment = '',
  }) async {
    await _post(supportTicketFeedback(id), 'rate', {
      'score': score,
      if (comment.trim().isNotEmpty) 'comment': comment.trim(),
    });
  }

  /// 8–80 characters, as the backend requires of both idempotency ids.
  static String newKey(String kind) {
    final int now = DateTime.now().microsecondsSinceEpoch;
    final int noise = math.Random().nextInt(1 << 32);
    return 'support-$kind-$now-${noise.toRadixString(16)}';
  }

  SupportTicket _ticket(Map<String, dynamic> body) {
    if (asText(body['id']).isEmpty) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return SupportTicket.fromJson(body);
  }

  Future<Map<String, dynamic>> _get(
    String url,
    String tag, {
    Map<String, dynamic>? query,
  }) async {
    dynamic result;
    try {
      result = await _dio.iGet(url, queryParameters: query);
    } catch (e) {
      throw _failed(e, tag);
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> _post(
    String url,
    String tag,
    Map<String, dynamic> data,
  ) async {
    dynamic result;
    try {
      result = await _dio.iPost(url, data: data);
    } catch (e) {
      throw _failed(e, tag);
    }
    return result is Map ? Map<String, dynamic>.from(result) : const {};
  }

  ApiError _failed(Object e, String tag) {
    final ApiError error = ApiError.from(e);
    log(
      'failed....${error.statusCode} ${error.displayMessage}',
      name: '$tag | catch | SupportService',
    );
    return error;
  }
}
