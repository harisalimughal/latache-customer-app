import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/support_service.dart';
import 'package:latache/services/uploads_service.dart';

enum SupportAction { close, reopen, rate }

/// Backs one support request: its details and its conversation with an agent.
///
/// It joins the request's realtime room while open, so an agent's reply lands
/// without a refresh and a status change (resolved, waiting on the customer)
/// shows at once. REST stays the source of truth: a status push is a cue to
/// re-read, and a reconnect re-reads everything.
class SupportTicketViewModel extends ChangeNotifier {
  SupportTicketViewModel({
    required this.ticketId,
    SupportService? support,
    UploadsService? uploads,
    RealtimeService? realtime,
  }) : _support = support ?? SupportService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _realtime = realtime ?? RealtimeService.shared;

  final String ticketId;
  final SupportService _support;
  final UploadsService _uploads;
  final RealtimeService _realtime;

  /// Where failures and confirmations are shown.
  void Function(String message, {bool error})? onMessage;

  StreamSubscription<RealtimeEvent>? _events;
  StreamSubscription<void>? _reconnects;
  bool _disposed = false;

  SupportTicket? _ticket;
  SupportTicket? get ticket => _ticket;

  List<SupportMessage> _messages = const [];
  List<SupportMessage> get messages => _messages;

  bool _loading = true;
  bool get loading => _loading && _ticket == null;

  String _loadError = '';
  String get loadError => _loadError;

  bool _sending = false;
  bool get sending => _sending;

  SupportAction? _busy;
  bool isBusy(SupportAction action) => _busy == action;

  bool get canReply => !(_ticket?.status.isFinished ?? true);

  void init() {
    _realtime.subscribeToSupportTicket(ticketId);
    _events = _realtime.supportEvents(ticketId).listen(_onEvent);
    _reconnects = _realtime.reconnected.listen((_) => load());
    load();
  }

  Future<void> load() async {
    _loading = true;
    _loadError = '';
    _notify();
    try {
      final List<Object> results = await Future.wait<Object>([
        _support.ticket(ticketId),
        _support.messages(ticketId),
      ]);
      if (_disposed) return;
      _ticket = results[0] as SupportTicket;
      _messages = [
        ...results[1] as List<SupportMessage>,
        // Anything still sending stays on screen until its answer lands.
        ..._messages.where((m) => m.pending),
      ];
      _markRead();
    } catch (e) {
      final ApiError error = ApiError.from(e);
      if (_ticket == null) {
        _loadError = error.displayMessage.isEmpty
            ? appText.errRequestNotLoaded
            : error.displayMessage;
      }
    } finally {
      _loading = false;
      _notify();
    }
  }

  void _onEvent(RealtimeEvent event) {
    switch (event.name) {
      case RealtimeServerEvent.supportMessage:
        _addOrReplace(SupportMessage.fromJson(event.data));
        if (_messages.isNotEmpty && _messages.last.fromSupport) {
          // The reply they were writing has arrived.
          _setAgentTyping(false);
          _markRead();
        }
        _notify();
      case RealtimeServerEvent.supportTicketUpdated:
        _reloadTicket();
      case RealtimeServerEvent.supportTyping:
        // Only the support team's typing, and only what is meant for the
        // customer — never an agents-only note being drafted.
        final String role = asText(event.data['role']);
        final bool fromSupport = role != 'customer' && role != 'tasker';
        if (!fromSupport || asText(event.data['scope']) == 'internal') return;
        _setAgentTyping(event.data['isTyping'] == true);
    }
  }

  // ---------------------------------------------------------------------------
  // Typing, both ways.

  /// How long "Support is typing…" stays up without another word from them.
  static const Duration agentTypingTimeout = Duration(seconds: 6);

  bool _agentTyping = false;
  Timer? _agentTypingTimer;

  /// Whether to show "Support is typing…" under the conversation.
  bool get agentTyping => _agentTyping;

  void _setAgentTyping(bool typing) {
    _agentTypingTimer?.cancel();
    if (typing) {
      _agentTypingTimer = Timer(
        agentTypingTimeout,
        () => _setAgentTyping(false),
      );
    }
    if (_agentTyping == typing) return;
    _agentTyping = typing;
    _notify();
  }

  /// How often "still typing" is repeated while the customer keeps writing,
  /// and how long a pause ends it.
  static const Duration _typingRepeat = Duration(seconds: 3);
  static const Duration _typingIdle = Duration(seconds: 4);
  DateTime? _typingSentAt;
  Timer? _typingIdleTimer;

  /// Called as the customer types, so the agent sees "typing…" on their side.
  void onInputChanged(String text) {
    if (!canReply) return;
    if (text.trim().isEmpty) {
      _stopTyping();
      return;
    }
    final DateTime now = DateTime.now();
    if (_typingSentAt == null ||
        now.difference(_typingSentAt!) >= _typingRepeat) {
      _realtime.sendSupportTyping(ticketId: ticketId, isTyping: true);
      _typingSentAt = now;
    }
    _typingIdleTimer?.cancel();
    _typingIdleTimer = Timer(_typingIdle, _stopTyping);
  }

  void _stopTyping() {
    _typingIdleTimer?.cancel();
    _typingIdleTimer = null;
    if (_typingSentAt == null) return;
    _typingSentAt = null;
    _realtime.sendSupportTyping(ticketId: ticketId, isTyping: false);
  }

  Future<void> _reloadTicket() async {
    try {
      _ticket = await _support.ticket(ticketId);
      _notify();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_reloadTicket | SupportTicketViewModel',
      );
    }
  }

  /// A message arriving twice — its own send's answer and its push — is
  /// shown once; a pending copy is swapped for the real one.
  void _addOrReplace(SupportMessage message) {
    if (message.id.isEmpty) return;
    final List<SupportMessage> next = [..._messages];
    final int byId = next.indexWhere((m) => m.id == message.id);
    final int byClientId = message.clientMessageId.isEmpty
        ? -1
        : next.indexWhere((m) => m.clientMessageId == message.clientMessageId);
    final int at = byId >= 0 ? byId : byClientId;
    if (at >= 0) {
      next[at] = message.senderName.isEmpty && next[at].senderName.isNotEmpty
          ? SupportMessage(
              id: message.id,
              clientMessageId: message.clientMessageId,
              senderRole: message.senderRole,
              senderName: next[at].senderName,
              body: message.body,
              attachments: message.attachments,
              readAt: message.readAt,
              createdAt: message.createdAt,
            )
          : message;
    } else {
      next.add(message);
    }
    _messages = next;
  }

  void _markRead() {
    if (!_messages.any((m) => m.fromSupport && m.readAt == null)) return;
    _support.markRead(ticketId).catchError((Object e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_markRead | SupportTicketViewModel',
      );
    });
  }

  /// Sends a reply, shown at once and confirmed when the server answers.
  Future<bool> send(String text, {List<PickedPhoto> photos = const []}) async {
    if (_sending || !canReply) return false;
    if (text.trim().isEmpty && photos.isEmpty) return false;
    _stopTyping();
    final String clientMessageId = SupportService.newKey('msg');
    _sending = true;
    _messages = [
      ..._messages,
      SupportMessage(
        id: '',
        clientMessageId: clientMessageId,
        senderRole: 'customer',
        body: text.trim(),
        createdAt: DateTime.now(),
        pending: true,
      ),
    ];
    _notify();
    try {
      final List<UploadedFile> files = await Future.wait([
        for (final PickedPhoto photo in photos)
          _uploads.uploadSingle(
            bytes: photo.bytes,
            filename: photo.filename,
            mimeType: photo.mimeType,
            folder: UploadFolder.supportAttachments,
          ),
      ]);
      final SupportMessage sent = await _support.send(
        ticketId,
        clientMessageId: clientMessageId,
        body: text,
        attachments: files,
      );
      _addOrReplace(sent);
      return true;
    } catch (e) {
      _messages = _messages
          .where((m) => m.clientMessageId != clientMessageId || !m.pending)
          .toList();
      final ApiError error = ApiError.from(e);
      onMessage?.call(
        error.displayMessage.isEmpty
            ? appText.errMessageNotSent
            : error.displayMessage,
        error: true,
      );
      return false;
    } finally {
      _sending = false;
      _notify();
    }
  }

  Future<bool> close() => _run(
    SupportAction.close,
    () async => _ticket = await _support.close(ticketId),
    fallback: appText.errCouldNotCloseRequest,
    success: appText.okRequestClosed,
  );

  Future<bool> reopen() => _run(
    SupportAction.reopen,
    () async => _ticket = await _support.reopen(ticketId),
    fallback: appText.errCouldNotReopenRequest,
    success: appText.okRequestReopened,
  );

  Future<bool> rate(int score, {String comment = ''}) => _run(
    SupportAction.rate,
    () async {
      await _support.rate(ticketId, score: score, comment: comment);
      _ticket = await _support.ticket(ticketId);
    },
    fallback: appText.errCouldNotSaveRating,
    success: appText.okThanksForFeedback,
  );

  Future<bool> _run(
    SupportAction action,
    Future<void> Function() body, {
    required String fallback,
    String? success,
  }) async {
    if (_busy != null) return false;
    _busy = action;
    _notify();
    try {
      await body();
      if (success != null) onMessage?.call(success);
      return true;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      onMessage?.call(
        error.displayMessage.isEmpty ? fallback : error.displayMessage,
        error: true,
      );
      return false;
    } finally {
      _busy = null;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _events?.cancel();
    _reconnects?.cancel();
    _stopTyping();
    _agentTypingTimer?.cancel();
    _realtime.unsubscribeFromSupportTicket(ticketId);
    super.dispose();
  }
}
