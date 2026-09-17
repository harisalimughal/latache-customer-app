import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/core/account_boot.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/uploads_service.dart';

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
class ChatViewModel extends ChangeNotifier with AccountBoot {
  /// The service is injected so tests can hand in a fake [IDio] without a
  /// network; in the app it is built on the shared [FlutterDio], which is what
  /// attaches the bearer token.
  ChatViewModel({
    ConversationsService? conversations,
    UploadsService? uploads,
    RealtimeService? realtime,
  }) : _api = conversations ?? ConversationsService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio()),
       _realtimeOverride = realtime;

  final ConversationsService _api;

  // ---------------------------------------------------------------------------
  // Live.
  //
  // Messages, read receipts and typing arrive over the socket, scoped to each
  // booking's room. The tab joins the rooms of the threads it lists, and the
  // open thread's, so a reply lands in the thread, moves its row to the top
  // and bumps the badge without a refresh.

  final RealtimeService? _realtimeOverride;
  RealtimeService get _realtime => _realtimeOverride ?? RealtimeService.shared;

  StreamSubscription<RealtimeEvent>? _liveEvents;
  StreamSubscription<void>? _liveReconnects;
  Set<String> _watched = const {};

  /// How long a "typing" stays up without another word from the tasker —
  /// their app may be closed mid-sentence and never send the "stopped".
  static const Duration typingTimeout = Duration(seconds: 6);

  /// The bookings whose other party is typing right now.
  final Set<String> _typingIn = {};
  final Map<String, Timer> _typingTimers = {};

  void _listenLive() {
    _liveEvents ??= _realtime.events.listen(_onLiveEvent);
    _liveReconnects ??= _realtime.reconnected.listen((_) => _catchUp());
  }

  /// Joins the rooms of the listed threads and the open one; leaves the rest.
  void _syncRooms() {
    final Set<String> next = {
      for (final Conversation c in _conversations)
        if (c.bookingId.isNotEmpty && c.isActive) c.bookingId,
      if (_active != null && _active!.bookingId.isNotEmpty) _active!.bookingId,
    };
    final Set<String> joined = _realtime.subscribedBookings;
    for (final String id in next) {
      if (!_watched.contains(id) || !joined.contains(id)) {
        _realtime.subscribeToBooking(id);
      }
    }
    for (final String id in _watched.difference(next)) {
      _realtime.unsubscribeFromBooking(id);
    }
    _watched = next;
    _listenLive();
  }

  /// The id the server knows the signed-in user by, from the realtime
  /// session. Empty before the socket has connected.
  String get _myUserId => _realtime.session?.userId ?? '';

  void _onLiveEvent(RealtimeEvent event) {
    switch (event.name) {
      case RealtimeServerEvent.conversationMessage:
        _receiveLive(event);
      case RealtimeServerEvent.conversationRead:
        _receiveReceipt(event);
      case RealtimeServerEvent.conversationTyping:
        _receiveTyping(event);
    }
  }

  void _receiveLive(RealtimeEvent event) {
    final String bookingId = event.bookingId;
    if (bookingId.isEmpty) return;
    final String senderId = asText(event.data['senderId']);
    final String clientId = asText(event.data['clientMessageId']);
    final List<ChatMessage> thread = _threads[bookingId] ?? const [];

    // Our own message echoing back — already on screen from the send.
    final bool known = thread.any(
      (m) =>
          m.id == asText(event.data['id']) ||
          (clientId.isNotEmpty && m.clientMessageId == clientId),
    );
    if (known) return;

    final bool mine =
        (_myUserId.isNotEmpty && senderId == _myUserId) ||
        _sentClientIds.contains(clientId);
    final ChatMessage message = ChatMessage.fromJson(event.data, mine: mine);

    // Someone started a thread this list has not loaded — fetch it.
    if (!_conversations.any((c) => c.bookingId == bookingId)) {
      _reloadListQuietly();
    }
    if (!mine) _stopTyping(bookingId);

    if (_threads.containsKey(bookingId)) {
      _threads[bookingId] = [...thread, message];
    }
    final bool reading = _active?.bookingId == bookingId && hasView;
    _conversations = _conversations
        .map(
          (c) => c.bookingId == bookingId
              ? c.copyWith(
                  lastMessage: message,
                  lastMessageAt: message.createdAt,
                  unreadCount: mine || reading ? c.unreadCount : c.unreadCount + 1,
                )
              : c,
        )
        .toList();
    if (!mine && !reading && _reportedUnread != null) {
      _reportedUnread = _reportedUnread! + 1;
    }
    notifyListeners();
    // Open on screen: it has been seen, so say so.
    if (reading && !mine) _markThreadRead();
  }

  void _receiveReceipt(RealtimeEvent event) {
    final String bookingId = event.bookingId;
    final String readerId = asText(event.data['readerId']);
    // A receipt for what *we* read changes nothing on our bubbles.
    if (bookingId.isEmpty || (readerId.isNotEmpty && readerId == _myUserId)) {
      return;
    }
    final DateTime readAt =
        DateTime.tryParse(asText(event.data['readAt']))?.toLocal() ??
        DateTime.now();
    final String through = asText(event.data['throughMessageId']);
    final List<ChatMessage> thread = _threads[bookingId] ?? const [];
    if (thread.isEmpty) return;

    // Everything of ours up to the boundary — the whole thread when none is
    // named.
    int last = thread.length - 1;
    if (through.isNotEmpty) {
      final int at = thread.indexWhere((m) => m.id == through);
      if (at >= 0) last = at;
    }
    _threads[bookingId] = [
      for (int i = 0; i < thread.length; i++)
        if (i <= last &&
            thread[i].isMine &&
            thread[i].status == MessageStatus.sent &&
            thread[i].readAt == null)
          thread[i].copyWith(readAt: readAt)
        else
          thread[i],
    ];
    notifyListeners();
  }

  void _receiveTyping(RealtimeEvent event) {
    final String bookingId = event.bookingId;
    final String userId = asText(event.data['userId']);
    if (bookingId.isEmpty || (userId.isNotEmpty && userId == _myUserId)) return;
    if (event.data['isTyping'] == true) {
      _typingIn.add(bookingId);
      _typingTimers[bookingId]?.cancel();
      _typingTimers[bookingId] = Timer(typingTimeout, () {
        _stopTyping(bookingId);
        notifyListeners();
      });
    } else {
      _stopTyping(bookingId);
    }
    notifyListeners();
  }

  void _stopTyping(String bookingId) {
    _typingIn.remove(bookingId);
    _typingTimers.remove(bookingId)?.cancel();
  }

  /// After the socket was down: whatever was said meanwhile is fetched.
  Future<void> _catchUp() async {
    await _reloadListQuietly();
    if (_active != null && hasView) await loadThread();
  }

  Future<void> _reloadListQuietly() async {
    try {
      final ConversationPage page = await _api.conversations(search: _search);
      _conversations = page.conversations;
      _page = page.page;
      _totalPages = page.totalPages;
      await refreshUnreadCount();
      _syncRooms();
      notifyListeners();
    } catch (e) {
      log(ApiError.from(e).displayMessage,
          name: '_reloadListQuietly | ChatViewModel');
    }
  }

  // Our own typing.

  /// How often "still typing" is re-sent while the user keeps typing, and how
  /// long a pause counts as having stopped.
  static const Duration _typingRepeat = Duration(seconds: 3);
  static const Duration _typingIdle = Duration(seconds: 4);
  DateTime? _typingSentAt;
  Timer? _typingIdleTimer;

  void _reportTyping(String value) {
    final Conversation? conversation = _active;
    if (conversation == null || conversation.bookingId.isEmpty) return;
    if (value.trim().isEmpty) {
      _sendStoppedTyping();
      return;
    }
    final DateTime now = DateTime.now();
    if (_typingSentAt == null || now.difference(_typingSentAt!) >= _typingRepeat) {
      _realtime.sendTyping(bookingId: conversation.bookingId, isTyping: true);
      _typingSentAt = now;
    }
    _typingIdleTimer?.cancel();
    _typingIdleTimer = Timer(_typingIdle, _sendStoppedTyping);
  }

  void _sendStoppedTyping() {
    _typingIdleTimer?.cancel();
    _typingIdleTimer = null;
    final Conversation? conversation = _active;
    if (_typingSentAt == null || conversation == null) return;
    _typingSentAt = null;
    _realtime.sendTyping(bookingId: conversation.bookingId, isTyping: false);
  }

  /// Client ids of messages sent from this device, so their echo is never
  /// taken for the other side's message even before the session names us.
  final Set<String> _sentClientIds = {};

  /// Puts a photo on Cloudinary, which is what gives the message endpoint the
  /// `secureUrl` it takes: it is sent references to uploaded files, never the
  /// files themselves.
  final UploadsService _uploads;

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

  @override
  bool get hasView => _views.isNotEmpty;

  @override
  void settleWithoutAccount() {
    _loading = false;
    notifyListeners();
  }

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

  @override
  Future<void> load() async {
    markBooted();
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
      _syncRooms();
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

  /// Whether to show the "…" bubble: the other party in the open thread is
  /// typing, as the socket reports it.
  bool get taskerTyping =>
      _active != null && _typingIn.contains(_active!.bookingId);

  final TextEditingController inputController = TextEditingController();

  bool _canSend = false;
  /// Something to send: typed text, or photos waiting in the tray (a photo
  /// needs no caption).
  bool get canSend => (_canSend || _draftPhotos.isNotEmpty) && _active != null;

  // ---------------------------------------------------------------------------
  // Photos.

  /// The most photos one message carries — the message endpoint's own limit.
  static const int maxPhotosPerMessage = 5;

  List<PickedPhoto> _draftPhotos = const [];

  /// Photos picked for the next message, shown in a tray above the composer
  /// so they can be checked, dropped, and captioned before sending.
  List<PickedPhoto> get draftPhotos => _draftPhotos;

  int get photoSlotsLeft => maxPhotosPerMessage - _draftPhotos.length;

  void addPhotos(List<PickedPhoto> photos) {
    if (photos.isEmpty) return;
    final int room = photoSlotsLeft;
    if (photos.length > room) {
      _showError('Up to $maxPhotosPerMessage photos per message');
    }
    if (room <= 0) return;
    _draftPhotos = [..._draftPhotos, ...photos.take(room)];
    notifyListeners();
  }

  void removeDraftPhoto(int index) {
    if (index < 0 || index >= _draftPhotos.length) return;
    _draftPhotos = [..._draftPhotos]..removeAt(index);
    notifyListeners();
  }

  /// A photo message's pictures and how far their upload has got, kept until
  /// the message is sent. A retry then uploads only the ones that failed,
  /// rather than every photo again.
  final Map<String, _PhotoJob> _photoJobs = {};

  /// The send button lights up only once there is something to send, so the
  /// composer never posts an empty bubble.
  void onInputChanged(String value) {
    _reportTyping(value);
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
    if (_active?.bookingId != conversation.bookingId) _sendStoppedTyping();
    _active = conversation;
    _threadLoading = !_threads.containsKey(conversation.bookingId);
    _threadCursor = '';
    _threadHasMore = false;
    inputController.clear();
    _canSend = false;
    // Photos picked for one tasker must not ride along into another thread.
    _draftPhotos = const [];
    _conversations = _conversations
        .map(
          (c) => c.bookingId == conversation.bookingId
              ? c.copyWith(unreadCount: 0)
              : c,
        )
        .toList();
    _syncRooms();
  }

  /// Leaves the thread. Called when the screen or sheet closes so a later
  /// [send] cannot post into a chat the user has walked away from.
  void closeConversation() {
    _sendStoppedTyping();
    _active = null;
    _syncRooms();
    inputController.clear();
    _canSend = false;
    _draftPhotos = const [];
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

  /// Sends what is in the composer — the text, the photos in the tray, or
  /// both (the text becomes the photos' caption).
  ///
  /// Optimistic: the bubble appears at once with a client id — photos
  /// included, from the copies on this device — and the server's reply
  /// replaces it, matched on that id, so the message never appears twice. A
  /// failure marks the bubble failed rather than dropping what the user
  /// typed or picked; tapping it retries.
  Future<void> send() async {
    final Conversation? conversation = _active;
    if (conversation == null || conversation.bookingId.isEmpty) return;
    final String text = inputController.text.trim();
    final List<PickedPhoto> photos = _draftPhotos;
    if (text.isEmpty && photos.isEmpty) return;

    final String clientMessageId = ConversationsService.newClientMessageId();
    _sentClientIds.add(clientMessageId);
    _sendStoppedTyping();
    final ChatMessage pending = ChatMessage.pending(
      clientMessageId: clientMessageId,
      bookingId: conversation.bookingId,
      body: text,
      localImages: [for (final PickedPhoto photo in photos) photo.bytes],
    );
    if (photos.isNotEmpty) _photoJobs[clientMessageId] = _PhotoJob(photos);

    inputController.clear();
    _canSend = false;
    _draftPhotos = const [];
    _appendLocally(conversation.bookingId, pending);

    await _deliver(conversation.bookingId, pending);
  }

  /// Retries a bubble that failed, reusing its client id so the backend can
  /// recognise it as the same message rather than a second one. Photos that
  /// already uploaded are not uploaded again.
  Future<void> retry(ChatMessage message) async {
    final Conversation? conversation = _active;
    if (conversation == null || !message.hasFailed) return;

    final ChatMessage sending = message.copyWith(status: MessageStatus.sending);
    _replaceMessage(conversation.bookingId, message.clientMessageId, sending);
    await _deliver(conversation.bookingId, sending);
  }

  /// Uploads the message's photos, if it has any, then sends it.
  Future<void> _deliver(String bookingId, ChatMessage pending) async {
    final String id = pending.clientMessageId;
    try {
      final List<Map<String, dynamic>> attachments = await _uploadPhotos(id);
      final ChatMessage sent = await _api.send(
        bookingId,
        clientMessageId: id,
        body: pending.body,
        attachments: attachments,
      );
      _photoJobs.remove(id);
      // The local copies stay with the delivered message, so its photos do not
      // blink out while the uploaded ones load.
      _replaceMessage(
        bookingId,
        id,
        sent.copyWith(localImages: pending.localImages),
      );
    } catch (e) {
      _replaceMessage(
        bookingId,
        id,
        pending.copyWith(status: MessageStatus.failed),
      );
      _showApiError(
        e,
        pending.localImages.isEmpty
            ? 'Could not send that message'
            : 'Could not send ${pending.localImages.length == 1 ? 'that photo' : 'those photos'}',
      );
    }
  }

  /// Every photo of message [id] on Cloudinary, as the message endpoint's
  /// attachments. Uploads run side by side; each one that lands is kept even
  /// if another fails, so a retry only redoes the failures.
  Future<List<Map<String, dynamic>>> _uploadPhotos(String id) async {
    final _PhotoJob? job = _photoJobs[id];
    if (job == null) return const [];
    await Future.wait([
      for (int i = 0; i < job.photos.length; i++)
        if (job.uploaded[i] == null)
          _uploads
              .uploadSingle(
                bytes: job.photos[i].bytes,
                filename: job.photos[i].filename,
                mimeType: job.photos[i].mimeType,
                folder: UploadFolder.conversationAttachments,
              )
              .then((UploadedFile file) => job.uploaded[i] = file),
    ]);
    return [
      for (final UploadedFile? file in job.uploaded)
        file!.toConversationAttachment(),
    ];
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


  @override
  void dispose() {
    _liveEvents?.cancel();
    _liveReconnects?.cancel();
    _typingIdleTimer?.cancel();
    for (final Timer timer in _typingTimers.values) {
      timer.cancel();
    }
    for (final String id in _watched) {
      _realtime.unsubscribeFromBooking(id);
    }
    inputController.dispose();
    super.dispose();
  }
}

/// One photo message's pictures, and which of them are already uploaded.
class _PhotoJob {
  _PhotoJob(this.photos)
    : uploaded = List<UploadedFile?>.filled(photos.length, null);

  final List<PickedPhoto> photos;
  final List<UploadedFile?> uploaded;
}
