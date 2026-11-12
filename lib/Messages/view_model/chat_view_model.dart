import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Messages/chat_policy.dart';
import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Calls/model/call_record.dart';
import 'package:latache/Calls/widgets/call_notice.dart';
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
/// **Threads are keyed by the pair, not by a booking.** One conversation holds
/// everything a customer and a tasker have said across every job, and it can
/// exist before any job does — so a chat is opened either by its conversation
/// id ([openConversation], [openConversationId]) or by the tasker
/// ([openWithTasker]), which is the only way in before the first message has
/// created the row.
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
  // conversation's room. The tab joins the rooms of the threads it lists, and
  // the open thread's, so a reply lands in the thread, moves its row to the
  // top and bumps the badge without a refresh.

  final RealtimeService? _realtimeOverride;
  RealtimeService get _realtime => _realtimeOverride ?? RealtimeService.shared;

  StreamSubscription<RealtimeEvent>? _liveEvents;
  StreamSubscription<void>? _liveReconnects;
  Set<String> _watched = const {};

  /// How long a "typing" stays up without another word from the tasker —
  /// their app may be closed mid-sentence and never send the "stopped".
  static const Duration typingTimeout = Duration(seconds: 6);

  /// The conversations whose other party is typing right now.
  final Set<String> _typingIn = {};
  final Map<String, Timer> _typingTimers = {};

  /// Taskers the socket has reported online. Presence is pushed, never
  /// fetched, so somebody stays off the list until they connect.
  final Set<String> _onlineUsers = {};
  final Map<String, DateTime> _lastSeen = {};

  void _listenLive() {
    _liveEvents ??= _realtime.events.listen(_onLiveEvent);
    _liveReconnects ??= _realtime.reconnected.listen((_) => _catchUp());
  }

  /// Joins the rooms of the listed threads and the open one; leaves the rest.
  /// A thread nobody has written in yet has no room to join.
  void _syncRooms() {
    final Set<String> next = {
      for (final Conversation c in _conversations)
        if (c.exists) c.id,
      if (_active?.exists ?? false) _active!.id,
    };
    final Set<String> joined = _realtime.subscribedConversations;
    for (final String id in next) {
      if (!_watched.contains(id) || !joined.contains(id)) {
        _realtime.subscribeToConversation(id);
      }
    }
    for (final String id in _watched.difference(next)) {
      _realtime.unsubscribeFromConversation(id);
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
      case RealtimeServerEvent.presenceOnline:
      case RealtimeServerEvent.presenceOffline:
        _receivePresence(event);
      case RealtimeServerEvent.callState:
        // A call finished: it joins the thread, and the row.
        _loadCalls();
    }
  }

  /// People whose status the socket has reported since the app started. A push
  /// is newer than any list response, so a response never overrides one.
  final Set<String> _heardLive = {};

  /// The status the conversation responses carry for the other party.
  ///
  /// Pushes only arrive when someone connects or disconnects, so a tasker who
  /// was already online when this app started is never announced. The REST
  /// `otherParty.lastSeenAt` (refreshed every minute while they are connected)
  /// fills that gap with "last seen …", and `otherParty.isOnline` — once the
  /// backend sends it — with the dot itself.
  void _seedPresence(Iterable<ChatParticipant> people) {
    for (final ChatParticipant person in people) {
      if (person.id.isEmpty) continue;
      final DateTime? at = person.lastSeenAt;
      if (at != null) {
        final DateTime? known = _lastSeen[person.id];
        if (known == null || at.isAfter(known)) _lastSeen[person.id] = at;
      }
      final bool? online = person.isOnline;
      if (online != null && !_heardLive.contains(person.id)) {
        if (online) {
          _onlineUsers.add(person.id);
        } else {
          _onlineUsers.remove(person.id);
        }
      }
    }
  }

  /// Who is online right now, and when the rest were last seen. The server
  /// pushes this for the people the customer has bookings with.
  void _receivePresence(RealtimeEvent event) {
    final String userId = asText(event.data['userId']);
    if (userId.isEmpty) return;
    _heardLive.add(userId);
    if (event.name == RealtimeServerEvent.presenceOnline) {
      _onlineUsers.add(userId);
    } else {
      _onlineUsers.remove(userId);
      final DateTime? at = DateTime.tryParse(asText(event.data['lastSeenAt']))
          ?.toLocal();
      if (at != null) _lastSeen[userId] = at;
    }
    notifyListeners();
  }

  void _receiveLive(RealtimeEvent event) {
    final String conversationId = event.conversationId;
    if (conversationId.isEmpty) return;
    final String senderId = asText(event.data['senderId']);
    final String clientId = asText(event.data['clientMessageId']);
    final List<ChatMessage> thread = _threads[conversationId] ?? const [];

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
    if (!_conversations.any((c) => c.id == conversationId)) {
      _reloadListQuietly();
    }
    if (!mine) _stopTyping(conversationId);

    if (_threads.containsKey(conversationId)) {
      _threads[conversationId] = [...thread, message];
    }
    final bool reading = _active?.id == conversationId && hasView;
    _conversations = _conversations
        .map(
          (c) => c.id == conversationId
              ? c.copyWith(
                  lastMessage: message,
                  lastMessageAt: message.createdAt,
                  unreadCount: mine || reading
                      ? c.unreadCount
                      : c.unreadCount + 1,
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
    final String conversationId = event.conversationId;
    final String readerId = asText(event.data['readerId']);
    // A receipt for what *we* read changes nothing on our bubbles.
    if (conversationId.isEmpty ||
        (readerId.isNotEmpty && readerId == _myUserId)) {
      return;
    }
    final DateTime readAt =
        DateTime.tryParse(asText(event.data['readAt']))?.toLocal() ??
        DateTime.now();
    final String through = asText(event.data['throughMessageId']);
    final List<ChatMessage> thread = _threads[conversationId] ?? const [];
    if (thread.isEmpty) return;

    // Everything of ours up to the boundary — the whole thread when none is
    // named.
    int last = thread.length - 1;
    if (through.isNotEmpty) {
      final int at = thread.indexWhere((m) => m.id == through);
      if (at >= 0) last = at;
    }
    _threads[conversationId] = [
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
    final String conversationId = event.conversationId;
    final String userId = asText(event.data['userId']);
    if (conversationId.isEmpty || (userId.isNotEmpty && userId == _myUserId)) {
      return;
    }
    if (event.data['isTyping'] == true) {
      _typingIn.add(conversationId);
      _typingTimers[conversationId]?.cancel();
      _typingTimers[conversationId] = Timer(typingTimeout, () {
        _stopTyping(conversationId);
        notifyListeners();
      });
    } else {
      _stopTyping(conversationId);
    }
    notifyListeners();
  }

  void _stopTyping(String conversationId) {
    _typingIn.remove(conversationId);
    _typingTimers.remove(conversationId)?.cancel();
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
      _seedPresence(page.conversations.map((c) => c.otherParty));
      _page = page.page;
      _totalPages = page.totalPages;
      await refreshUnreadCount();
      _syncRooms();
      notifyListeners();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_reloadListQuietly | ChatViewModel',
      );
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
    // Nothing to type into until the conversation exists on the server.
    if (conversation == null || !conversation.exists) return;
    if (value.trim().isEmpty) {
      _sendStoppedTyping();
      return;
    }
    final DateTime now = DateTime.now();
    if (_typingSentAt == null ||
        now.difference(_typingSentAt!) >= _typingRepeat) {
      _realtime.sendTyping(conversationId: conversation.id, isTyping: true);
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
    _realtime.sendTyping(conversationId: conversation.id, isTyping: false);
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
    log(
      '${apiError.statusCode} ${apiError.displayMessage}',
      name: 'ChatViewModel',
    );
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

  // ---------------------------------------------------------------------------
  // The badge on the Messages tab icon.
  //
  // It says "something new has come in since you last looked", not "this many
  // threads are unread" — the list itself shows that, row by row. So opening
  // the tab clears it even before every thread is read, and it comes back
  // only when another message arrives.

  bool _onMessagesTab = false;

  /// How much of [totalUnread] the customer has already seen on the tab.
  int _acknowledgedUnread = 0;

  /// The number on the Messages tab icon; 0 hides it.
  int get tabBadgeCount {
    final int total = totalUnread;
    // Reading a thread anywhere lowers the total. Following it down means a
    // message that arrives afterwards is counted, not swallowed by an old
    // acknowledgement that is now larger than the total.
    if (_acknowledgedUnread > total) _acknowledgedUnread = total;
    if (_onMessagesTab) return 0;
    return total - _acknowledgedUnread;
  }

  /// Told by the dashboard as the customer moves between tabs. Opening the
  /// Messages tab counts as having seen what is waiting; leaving it does too,
  /// so only what arrives after they leave brings the badge back.
  void setMessagesTabOpen(bool open) {
    if (_onMessagesTab == open && _acknowledgedUnread == totalUnread) return;
    _onMessagesTab = open;
    _acknowledgedUnread = totalUnread;
    notifyListeners();
  }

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
      _seedPresence(page.conversations.map((c) => c.otherParty));
      _page = page.page;
      _totalPages = page.totalPages;
      _syncRooms();
    } catch (e) {
      _conversations = const [];
      _showApiError(e, appText.errCouldNotLoadMessages);
    }
  }

  Future<void> refresh() => load();

  /// `GET /api/conversations/unread-count` — the badge on its own.
  Future<void> refreshUnreadCount() async {
    try {
      _reportedUnread = await _api.unreadCount();
    } catch (e) {
      // The badge is not worth a toast; the count stays as it was.
      log(
        ApiError.from(e).displayMessage,
        name: 'refreshUnreadCount | catch | ChatViewModel',
      );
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
      _seedPresence(page.conversations.map((c) => c.otherParty));
      _page = page.page;
      _totalPages = page.totalPages;
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadMoreMessages);
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // The open thread.
  //
  // Threads are kept per conversation so switching between two chats — or
  // closing the booking sheet and reopening it — does not lose what was said.
  // A thread the server has no row for yet is held under its tasker until the
  // first message creates one.

  final Map<String, List<ChatMessage>> _threads = {};

  Conversation? _active;
  Conversation? get active => _active;

  List<ChatMessage> get messages =>
      _active == null ? const [] : (_threads[_active!.threadKey] ?? const []);

  /// Calls that have finished with the tasker in the open thread, shown in it
  /// between the messages (missed, cancelled, declined, or how long it lasted).
  final Map<String, CallRecord> _calls = {};
  String _callsFor = '';

  List<CallRecord> get calls => _callsFor == _active?.threadKey
      ? (_calls.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt)))
      : const [];

  /// Reads the call history of the jobs this thread covers. Failures are
  /// ignored: the thread reads fine without it.
  Future<void> _loadCalls() async {
    final Conversation? conversation = _active;
    if (conversation == null) return;
    final String key = conversation.threadKey;
    final Set<String> bookingIds = {
      if (conversation.activeBooking != null) conversation.activeBooking!.id,
      for (final ChatBooking b in conversation.bookingHistory.take(3)) b.id,
    }..remove('');
    if (_callsFor != key) {
      _calls.clear();
      _callsFor = key;
    }
    bool changed = false;
    for (final String id in bookingIds) {
      try {
        for (final CallRecord call in await _api.callHistory(id)) {
          if (!callIsHistory(call)) continue;
          if (_calls[call.id]?.status != call.status) changed = true;
          _calls[call.id] = call;
        }
      } catch (_) {
        // Not fatal; see above.
      }
    }
    if (changed && _active?.threadKey == key) notifyListeners();
  }

  bool _threadLoading = false;
  bool get threadLoading => _threadLoading;

  String _threadCursor = '';
  bool _threadHasMore = false;

  /// Whether there is older history to page back into.
  bool get threadHasMore => _threadHasMore;

  /// Whether the tasker in the open thread is online, as the socket reports
  /// it. False until they connect — presence is pushed, never fetched, so a
  /// silent server means "not known to be online", never an optimistic yes.
  bool get taskerOnline =>
      _active != null && _onlineUsers.contains(_active!.taskerId);

  /// When they were last seen, for the header line under a tasker who is not
  /// online. Null when the socket has not said.
  DateTime? get taskerLastSeen =>
      _active == null ? null : _lastSeen[_active!.taskerId];

  /// Whether [conversation]'s tasker is online — for the list rows.
  bool isOnline(Conversation conversation) =>
      _onlineUsers.contains(conversation.taskerId);

  /// Whether to show the "…" bubble: the other party in the open thread is
  /// typing, as the socket reports it.
  bool get taskerTyping => _active != null && _typingIn.contains(_active!.id);

  final TextEditingController inputController = TextEditingController();

  bool _canSend = false;

  /// Something to send: typed text, or photos waiting in the tray (a photo
  /// needs no caption).
  bool get canSend =>
      (_canSend || _draftPhotos.isNotEmpty) && _active != null && canMessage;

  /// Whether the open thread can take a new message: only while the two of
  /// them have an active booking, the same rule as calls ([ChatPolicy]).
  /// Earlier messages stay readable either way.
  bool get canMessage => ChatPolicy.allows(
    _active?.activeBooking?.status,
    realtime: _realtime,
  );

  /// Why the open thread cannot take a message, or null when it can.
  String? messagingBlockedReason(AppLocalizations text) =>
      _active == null
      ? null
      : ChatPolicy.blockedReason(
          text,
          name: _active!.firstName,
          status: _active!.activeBooking?.status,
          realtime: _realtime,
        );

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
      _showError(appText.uiUpToPhotosPerMessage(maxPhotosPerMessage));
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

  /// Opens a thread by its id — how a notification about a message opens it.
  void openConversationId(String conversationId, {ChatParticipant? tasker}) {
    if (conversationId.isEmpty) return;
    final Conversation conversation = _conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => Conversation(
        id: conversationId,
        otherParty: tasker ?? ChatParticipant.none,
      ),
    );
    openConversation(conversation);
  }

  /// Opens the thread with one tasker — how the Tasks tab, a task's details,
  /// the confirmation screen and the booking sheet start a chat.
  ///
  /// Works whether or not they have ever spoken: the row is created by the
  /// server on the first message. [tasker] paints the header immediately;
  /// `GET /api/conversations/with/:userId` replaces it with the server's copy
  /// a moment later, along with the job in play.
  void openWithTasker(ChatParticipant tasker, {ChatBooking? activeBooking}) {
    if (tasker.id.isEmpty) return;
    final Conversation conversation = _conversations.firstWhere(
      (c) => c.taskerId == tasker.id,
      orElse: () => Conversation.withTasker(
        otherParty: tasker,
        activeBooking: activeBooking,
      ),
    );
    if (!_conversations.any((c) => c.taskerId == tasker.id)) {
      _conversations = [..._conversations, conversation];
    }
    _activate(conversation);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadThread());
  }

  /// Sets the active thread synchronously so the first build already has the
  /// header, and clears its unread badge — opening a chat is reading it.
  void _activate(Conversation conversation) {
    if (_active?.threadKey != conversation.threadKey) _sendStoppedTyping();
    // Read from here on. The active copy is written back over the list row
    // when the thread loads, so it must carry the cleared count too — or the
    // badge returns the moment the messages arrive.
    _active = conversation.copyWith(unreadCount: 0);
    _threadLoading = !_threads.containsKey(conversation.threadKey);
    _threadCursor = '';
    _threadHasMore = false;
    inputController.clear();
    _canSend = false;
    // Photos picked for one tasker must not ride along into another thread.
    _draftPhotos = const [];
    _conversations = _conversations
        .map(
          (c) => c.threadKey == conversation.threadKey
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
    if (conversation == null) return;
    if (!conversation.exists && conversation.taskerId.isEmpty) return;

    try {
      _threadLoading = true;
      notifyListeners();

      // By id where there is one; by the tasker before anyone has written,
      // which is the only address such a thread has.
      final MessagePage page = conversation.exists
          ? await _api.messages(conversation.id)
          : await _api.messagesWithUser(conversation.taskerId);
      // The messages page repeats the other party and the job context, so it
      // is the better source than whatever the caller seeded — and it names
      // the conversation, which a thread opened by tasker did not know yet.
      final Conversation loaded = conversation.copyWith(
        id: page.conversationId.isEmpty ? conversation.id : page.conversationId,
        otherParty: page.otherParty.id.isEmpty ? null : page.otherParty,
        activeBooking: page.activeBooking,
        bookingHistory: page.bookingHistory,
      );
      // Oldest first: the API returns them in order and the list renders
      // downwards, so a page is used as sent. Filed under the thread's real
      // key, so the screen reading [messages] finds them.
      if (loaded.threadKey != conversation.threadKey) {
        _threads.remove(conversation.threadKey);
      }
      _threads[loaded.threadKey] = page.messages;
      _seedPresence([page.otherParty]);
      _threadCursor = page.nextCursor;
      _threadHasMore = page.canLoadMore;
      _replaceActive(loaded, previousKey: conversation.threadKey);
      _loadCalls();
      await _markThreadRead();
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadConversation);
    } finally {
      _threadLoading = false;
      notifyListeners();
    }
  }

  /// Pages backwards into older history.
  Future<void> loadOlderMessages() async {
    final Conversation? conversation = _active;
    if (conversation == null || _threadLoading || !_threadHasMore) return;
    if (!conversation.exists) return;
    try {
      final MessagePage page = await _api.messages(
        conversation.id,
        cursor: _threadCursor,
        page: 2,
      );
      _threads[conversation.threadKey] = [
        ...page.messages,
        ...(_threads[conversation.threadKey] ?? const []),
      ];
      _threadCursor = page.nextCursor;
      _threadHasMore = page.canLoadMore;
      notifyListeners();
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadOlderMessages);
    }
  }

  /// `POST /api/conversations/:conversationId/read`, through the newest
  /// message the user has now seen. Silent: a failed receipt is not something
  /// to interrupt a conversation for.
  Future<void> _markThreadRead() async {
    final Conversation? conversation = _active;
    if (conversation == null || !conversation.exists) return;
    final List<ChatMessage> thread =
        _threads[conversation.threadKey] ?? const [];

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
      await _api.markRead(conversation.id, throughMessageId: newestId);
      await refreshUnreadCount();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_markThreadRead | catch | ChatViewModel',
      );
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
    // The composer is locked when messaging is closed; this is the backstop.
    if (_active != null && !canMessage) {
      final String? reason = messagingBlockedReason(appText);
      if (reason != null) _showError(reason);
      return;
    }
    final Conversation? conversation = _active;
    if (conversation == null) return;
    if (!conversation.exists && conversation.taskerId.isEmpty) return;
    final String text = inputController.text.trim();
    final List<PickedPhoto> photos = _draftPhotos;
    if (text.isEmpty && photos.isEmpty) return;

    final String clientMessageId = ConversationsService.newClientMessageId();
    _sentClientIds.add(clientMessageId);
    _sendStoppedTyping();
    final ChatMessage pending = ChatMessage.pending(
      clientMessageId: clientMessageId,
      conversationId: conversation.id,
      body: text,
      localImages: [for (final PickedPhoto photo in photos) photo.bytes],
    );
    if (photos.isNotEmpty) _photoJobs[clientMessageId] = _PhotoJob(photos);

    inputController.clear();
    _canSend = false;
    _draftPhotos = const [];
    _appendLocally(conversation.threadKey, pending);

    await _deliver(conversation.threadKey, pending);
  }

  /// Retries a bubble that failed, reusing its client id so the backend can
  /// recognise it as the same message rather than a second one. Photos that
  /// already uploaded are not uploaded again.
  Future<void> retry(ChatMessage message) async {
    final Conversation? conversation = _active;
    if (conversation == null || !message.hasFailed) return;

    final ChatMessage sending = message.copyWith(status: MessageStatus.sending);
    _replaceMessage(conversation.threadKey, message.clientMessageId, sending);
    await _deliver(conversation.threadKey, sending);
  }

  /// Uploads the message's photos, if it has any, then sends it.
  ///
  /// [threadKey] is the conversation's id, or the tasker's when the server has
  /// no row yet — in which case the send is what creates it, and the id it
  /// answers with is adopted here.
  Future<void> _deliver(String threadKey, ChatMessage pending) async {
    final String id = pending.clientMessageId;
    final Conversation? conversation = _active;
    final bool creating = conversation != null && !conversation.exists;
    try {
      final List<Map<String, dynamic>> attachments = await _uploadPhotos(id);
      final ChatMessage sent = creating
          ? await _api.sendToUser(
              conversation.taskerId,
              clientMessageId: id,
              body: pending.body,
              attachments: attachments,
            )
          : await _api.send(
              threadKey,
              clientMessageId: id,
              body: pending.body,
              attachments: attachments,
            );
      _photoJobs.remove(id);
      // The local copies stay with the delivered message, so its photos do not
      // blink out while the uploaded ones load.
      _replaceMessage(
        threadKey,
        id,
        sent.copyWith(localImages: pending.localImages),
      );
      // The first message created the conversation: take its id, so the room,
      // the read receipts and the next send all address it properly.
      if (creating && sent.conversationId.isNotEmpty) {
        _adoptConversationId(threadKey, sent.conversationId);
      }
    } catch (e) {
      _replaceMessage(
        threadKey,
        id,
        pending.copyWith(status: MessageStatus.failed),
      );
      _showApiError(
        e,
        pending.localImages.isEmpty
            ? appText.errCouldNotSendMessage
            : appText.errCouldNotSendPhotos(pending.localImages.length),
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

  /// The thread now has a server id: its messages, its row and its room move
  /// over from the placeholder the tasker's id stood in as.
  void _adoptConversationId(String previousKey, String conversationId) {
    final Conversation? conversation = _active;
    if (conversation == null || conversation.exists) return;
    final List<ChatMessage>? thread = _threads.remove(previousKey);
    if (thread != null) _threads[conversationId] = thread;
    _replaceActive(
      conversation.copyWith(id: conversationId),
      previousKey: previousKey,
    );
    // New row, so the list can show it and the socket can push into it.
    _reloadListQuietly();
  }

  void _appendLocally(String threadKey, ChatMessage message) {
    _threads[threadKey] = [...(_threads[threadKey] ?? const []), message];
    _touchConversation(threadKey, message);
    notifyListeners();
  }

  /// Swaps the optimistic bubble for whatever came back, matched on the client
  /// id the server echoed.
  void _replaceMessage(
    String threadKey,
    String clientMessageId,
    ChatMessage message,
  ) {
    _threads[threadKey] = (_threads[threadKey] ?? const <ChatMessage>[])
        .map((m) => m.clientMessageId == clientMessageId ? message : m)
        .toList();
    _touchConversation(threadKey, message);
    notifyListeners();
  }

  /// The list row has to agree with the thread, so the preview and its
  /// timestamp move with every message.
  void _touchConversation(String threadKey, ChatMessage message) {
    _conversations = _conversations
        .map(
          (c) => c.threadKey == threadKey
              ? c.copyWith(
                  lastMessage: message,
                  lastMessageAt: message.createdAt,
                  unreadCount: message.isMine ? 0 : c.unreadCount + 1,
                )
              : c,
        )
        .toList();
  }

  /// Swaps the active thread for a fuller copy of itself — the server's
  /// header, or the id it has just been given. [previousKey] is what the row
  /// was filed under before, which is how a thread that has just been created
  /// is found in the list.
  void _replaceActive(Conversation conversation, {String previousKey = ''}) {
    _active = conversation;
    final String was = previousKey.isEmpty
        ? conversation.threadKey
        : previousKey;
    _conversations = _conversations
        .map((c) => c.threadKey == was ? conversation : c)
        .toList();
    _syncRooms();
  }

  /// Appends a message straight into a thread — used by the tests and by any
  /// caller holding a message the socket did not deliver.
  void receive(ChatMessage message) {
    final String key = message.conversationId.isEmpty
        ? (_active?.threadKey ?? '')
        : message.conversationId;
    if (key.isEmpty) return;
    _appendLocally(key, message);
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
      _realtime.unsubscribeFromConversation(id);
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
