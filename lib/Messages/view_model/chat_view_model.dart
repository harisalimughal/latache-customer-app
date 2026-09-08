import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/conversations_service.dart';

/// The one view model behind every conversation in the app: the Messages tab,
/// the full chat thread, and the chat sheet the booking screens pull up.
///
/// Those three are the same conversation seen from different places — asking a
/// tasker a question has to land in the Messages tab, and replying from the tab
/// has to be the same thread. One view model holding the threads is what makes
/// that true without either screen syncing with the other.
///
/// **Threads are keyed by booking.** Every endpoint is addressed by
/// `:bookingId`, so a conversation cannot be opened for a tasker alone — see
/// [openForBooking].
class ChatViewModel extends ChangeNotifier {
  /// The service is injected so tests can hand in a fake [IDio] without a
  /// network; in the app it is built on the shared [FlutterDio], which is what
  /// attaches the bearer token.
  ChatViewModel({ConversationsService? conversations})
    : _api = conversations ?? ConversationsService(FlutterDio());

  final ConversationsService _api;

  // ---------------------------------------------------------------------------
  // Attached views. The list, the thread screen and the sheet each attach on
  // init and detach on dispose; errors surface on whichever is on top.

  final List<HomeScreenView> _views = [];

  void init({required HomeScreenView view}) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(HomeScreenView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  /// Every network failure ends here: the API's own message when it sent one,
  /// and the screen's fallback when it did not.
  void _showApiError(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    log('${apiError.statusCode} ${apiError.displayMessage}',
        name: 'ChatViewModel');
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
  }

  /// Called from the Messages tab's `initState`. Deferred to after the frame
  /// because the first `notifyListeners` would otherwise land mid-build.
  void boot() {
    if (_booted) return;
    _booted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  bool _booted = false;

  // ---------------------------------------------------------------------------
  // The conversation list.

  bool _loading = true;
  bool get loading => _loading;

  List<Conversation> _conversations = const [];

  /// Newest first, so an incoming message pulls its thread to the top.
  List<Conversation> get conversations {
    final List<Conversation> list = List<Conversation>.from(_conversations);
    list.sort((a, b) {
      final DateTime aAt = a.lastMessageAt ?? DateTime(0);
      final DateTime bAt = b.lastMessageAt ?? DateTime(0);
      return bAt.compareTo(aAt);
    });
    return list;
  }

  int? _reportedUnread;

  /// Drives the badge on the Messages tab. The backend's own total, which
  /// counts threads this page has not loaded; falls back to summing what is on
  /// screen when the server has not stated one.
  int get totalUnread =>
      _reportedUnread ??
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  String _search = '';
  String get search => _search;

  int _page = 1;
  int _totalPages = 1;
  bool _loadingMore = false;

  bool get hasMoreConversations => _page < _totalPages;
  bool get loadingMoreConversations => _loadingMore;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    // Two independent calls: a failed badge should not blank the list.
    await Future.wait([_loadConversations(), refreshUnreadCount()]);
    _loading = false;
    notifyListeners();
  }

  Future<void> _loadConversations() async {
    try {
      final ConversationPage page = await _api.conversations(search: _search);
      _conversations = page.conversations;
      _page = page.page;
      _totalPages = page.totalPages;
    } catch (e) {
      _conversations = const [];
      _showApiError(e, 'Could not load your messages');
    }
  }

  Future<void> refresh() => load();

  /// `GET /api/conversations/unread-count` — the badge on its own.
  Future<void> refreshUnreadCount() async {
    try {
      _reportedUnread = await _api.unreadCount();
    } catch (e) {
      // The badge is not worth a toast; the count stays as it was.
      log(ApiError.from(e).displayMessage,
          name: 'refreshUnreadCount | catch | ChatViewModel');
    }
  }

  /// Narrows the list. Re-queries rather than filtering what is loaded — the
  /// backend holds more threads than one page does.
  Future<void> setSearch(String value) async {
    final String trimmed = value.trim();
    if (trimmed == _search) return;
    _search = trimmed;
    _loading = true;
    notifyListeners();
    await _loadConversations();
    _loading = false;
    notifyListeners();
  }

  /// Appends the next page of threads.
  Future<void> loadMoreConversations() async {
    if (_loadingMore || _loading || !hasMoreConversations) return;
    try {
      _loadingMore = true;
      notifyListeners();
      final ConversationPage page = await _api.conversations(
        search: _search,
        page: _page + 1,
      );
      _conversations = [..._conversations, ...page.conversations];
      _page = page.page;
      _totalPages = page.totalPages;
    } catch (e) {
      _showApiError(e, 'Could not load more messages');
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // The open thread.
  //
  // Threads are kept per booking so switching between two chats — or closing
  // the booking sheet and reopening it — does not lose what was said.

  final Map<String, List<ChatMessage>> _threads = {};

  Conversation? _active;
  Conversation? get active => _active;

  List<ChatMessage> get messages => _active == null
      ? const []
      : (_threads[_active!.bookingId] ?? const []);

  bool _threadLoading = false;
  bool get threadLoading => _threadLoading;

  String _threadCursor = '';
  bool _threadHasMore = false;

  /// Whether there is older history to page back into.
  bool get threadHasMore => _threadHasMore;

  /// Presence is not reported by any endpoint, so the "online" dot stays off
  /// until a socket or a presence call exists. False rather than an optimistic
  /// true: telling a user someone is online when nothing said so is worse than
  /// saying nothing.
  bool get taskerOnline => false;

  /// Whether to show the "…" bubble. Also presence, so also off for now.
  bool get taskerTyping => false;

  final TextEditingController inputController = TextEditingController();

  bool _canSend = false;
  bool get canSend => _canSend && _active != null;

  /// The send button lights up only once there is something to send, so the
  /// composer never posts an empty bubble.
  void onInputChanged(String value) {
    final bool next = value.trim().isNotEmpty;
    if (next == _canSend) return;
    _canSend = next;
    notifyListeners();
  }

  /// Opens a thread from the Messages tab.
  void openConversation(Conversation conversation) {
    _activate(conversation);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadThread());
  }

  /// Opens the thread for a booking — how the confirmation screen and the
  /// Tasks tab start a chat.
  ///
  /// [seed] paints the header immediately when the caller already knows who
  /// the tasker is; `GET /api/conversations/:bookingId` then replaces it with
  /// the server's version.
  void openForBooking(String bookingId, {Conversation? seed}) {
    final Conversation conversation =
        _conversations.firstWhere(
          (c) => c.bookingId == bookingId,
          orElse: () =>
              seed ?? Conversation(bookingId: bookingId),
        );
    if (!_conversations.any((c) => c.bookingId == bookingId)) {
      _conversations = [..._conversations, conversation];
    }
    _activate(conversation);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadThread());
  }

  /// Sets the active thread synchronously so the first build already has the
  /// header, and clears its unread badge — opening a chat is reading it.
  void _activate(Conversation conversation) {
    _active = conversation;
    _threadLoading = !_threads.containsKey(conversation.bookingId);
    _threadCursor = '';
    _threadHasMore = false;
    inputController.clear();
    _canSend = false;
    _conversations = _conversations
        .map(
          (c) => c.bookingId == conversation.bookingId
              ? c.copyWith(unreadCount: 0)
              : c,
        )
        .toList();
  }

  /// Leaves the thread. Called when the screen or sheet closes so a later
  /// [send] cannot post into a chat the user has walked away from.
  void closeConversation() {
    _active = null;
    inputController.clear();
    _canSend = false;
  }

  Future<void> loadThread() async {
    final Conversation? conversation = _active;
    if (conversation == null || conversation.bookingId.isEmpty) return;

    try {
      _threadLoading = true;
      notifyListeners();

      final MessagePage page = await _api.messages(conversation.bookingId);
      // Oldest first: the API returns them in order and the list renders
      // downwards, so a page is used as sent.
      _threads[conversation.bookingId] = page.messages;
      _threadCursor = page.nextCursor;
      _threadHasMore = page.canLoadMore;

      // The header the list row carried may be a stub — the messages page
      // repeats the other party, so it is the better source.
      if (page.otherParty.id.isNotEmpty) {
        _replaceActive(
          Conversation(
            bookingId: conversation.bookingId,
            otherParty: page.otherParty,
            service: conversation.service,
            bookingStatus: conversation.bookingStatus,
            lastMessage: conversation.lastMessage,
            lastMessageAt: conversation.lastMessageAt,
          ),
        );
      }
      await _markThreadRead();
    } catch (e) {
      _showApiError(e, 'Could not load this conversation');
    } finally {
      _threadLoading = false;
      notifyListeners();
    }
  }

  /// Pages backwards into older history.
  Future<void> loadOlderMessages() async {
    final Conversation? conversation = _active;
    if (conversation == null || _threadLoading || !_threadHasMore) return;
    try {
      final MessagePage page = await _api.messages(
        conversation.bookingId,
        cursor: _threadCursor,
        page: 2,
      );
      _threads[conversation.bookingId] = [
        ...page.messages,
        ...(_threads[conversation.bookingId] ?? const []),
      ];
      _threadCursor = page.nextCursor;
      _threadHasMore = page.canLoadMore;
      notifyListeners();
    } catch (e) {
      _showApiError(e, 'Could not load older messages');
    }
  }

  /// `POST /api/conversations/:bookingId/read`, through the newest message the
  /// user has now seen. Silent: a failed receipt is not something to interrupt
  /// a conversation for.
  Future<void> _markThreadRead() async {
    final Conversation? conversation = _active;
    if (conversation == null) return;
    final List<ChatMessage> thread = _threads[conversation.bookingId] ?? const [];

    // The newest message from the other party, scanning backwards. Only theirs
    // can be marked read, and only a real server id can be sent — an
    // optimistic bubble of our own has neither.
    String? newestId;
    for (int i = thread.length - 1; i >= 0; i--) {
      final ChatMessage message = thread[i];
      if (!message.isMine &&
          message.status == MessageStatus.sent &&
          message.id.isNotEmpty) {
        newestId = message.id;
        break;
      }
    }
    if (newestId == null) return;

    try {
      await _api.markRead(
        conversation.bookingId,
        throughMessageId: newestId,
      );
      await refreshUnreadCount();
    } catch (e) {
      log(ApiError.from(e).displayMessage,
          name: '_markThreadRead | catch | ChatViewModel');
    }
  }

  /// Sends what is in the composer.
  ///
  /// Optimistic: the bubble appears at once with a client id, and the server's
  /// reply replaces it — matched on that id, so the message never appears
  /// twice. A failure marks the bubble failed rather than dropping what the
  /// user typed.
  Future<void> send() async {
    final Conversation? conversation = _active;
    if (conversation == null || conversation.bookingId.isEmpty) return;
    final String text = inputController.text.trim();
    if (text.isEmpty) return;

    final String clientMessageId = ConversationsService.newClientMessageId();
    final ChatMessage pending = ChatMessage.pending(
      clientMessageId: clientMessageId,
      bookingId: conversation.bookingId,
      body: text,
    );

    inputController.clear();
    _canSend = false;
    _appendLocally(conversation.bookingId, pending);

    try {
      final ChatMessage sent = await _api.send(
        conversation.bookingId,
        clientMessageId: clientMessageId,
        body: text,
      );
      _replaceMessage(conversation.bookingId, clientMessageId, sent);
    } catch (e) {
      _replaceMessage(
        conversation.bookingId,
        clientMessageId,
        pending.copyWith(status: MessageStatus.failed),
      );
      _showApiError(e, 'Could not send that message');
    }
  }

  /// Retries a bubble that failed, reusing its client id so the backend can
  /// recognise it as the same message rather than a second one.
  Future<void> retry(ChatMessage message) async {
    final Conversation? conversation = _active;
    if (conversation == null || !message.hasFailed) return;

    _replaceMessage(
      conversation.bookingId,
      message.clientMessageId,
      message.copyWith(status: MessageStatus.sending),
    );
    try {
      final ChatMessage sent = await _api.send(
        conversation.bookingId,
        clientMessageId: message.clientMessageId,
        body: message.body,
      );
      _replaceMessage(conversation.bookingId, message.clientMessageId, sent);
    } catch (e) {
      _replaceMessage(
        conversation.bookingId,
        message.clientMessageId,
        message.copyWith(status: MessageStatus.failed),
      );
      _showApiError(e, 'Could not send that message');
    }
  }

  void _appendLocally(String bookingId, ChatMessage message) {
    _threads[bookingId] = [
      ...(_threads[bookingId] ?? const []),
      message,
    ];
    _touchConversation(bookingId, message);
    notifyListeners();
  }

  /// Swaps the optimistic bubble for whatever came back, matched on the client
  /// id the server echoed.
  void _replaceMessage(
    String bookingId,
    String clientMessageId,
    ChatMessage message,
  ) {
    _threads[bookingId] = (_threads[bookingId] ?? const <ChatMessage>[])
        .map((m) => m.clientMessageId == clientMessageId ? message : m)
        .toList();
    _touchConversation(bookingId, message);
    notifyListeners();
  }

  /// The list row has to agree with the thread, so the preview and its
  /// timestamp move with every message.
  void _touchConversation(String bookingId, ChatMessage message) {
    _conversations = _conversations
        .map(
          (c) => c.bookingId == bookingId
              ? c.copyWith(
                  lastMessage: message,
                  lastMessageAt: message.createdAt,
                  unreadCount: message.isMine ? 0 : c.unreadCount + 1,
                )
              : c,
        )
        .toList();
  }

  void _replaceActive(Conversation conversation) {
    _active = conversation;
    _conversations = _conversations
        .map((c) => c.bookingId == conversation.bookingId ? conversation : c)
        .toList();
  }

  /// Appends an incoming message — for the socket, once it lands.
  void receive(ChatMessage message) {
    final String bookingId = message.bookingId.isEmpty
        ? (_active?.bookingId ?? '')
        : message.bookingId;
    if (bookingId.isEmpty) return;
    _appendLocally(bookingId, message);
  }

  /// Attachments need the media endpoint that produces a `secureUrl`; the
  /// message endpoint takes the uploaded file, not the file itself. The
  /// buttons stay in the composer so the screen is complete, and say so.
  void attach() => _showError('Attachments arrive with the media endpoint');

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }
}
