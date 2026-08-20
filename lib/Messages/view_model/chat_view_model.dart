import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';

/// The one view model behind every conversation in the app: the Messages tab,
/// the full chat thread, and the chat sheet the booking screens pull up.
///
/// Those three are the same conversation seen from different places — asking a
/// tasker a question mid-booking has to land in the Messages tab, and replying
/// from the tab has to be the same thread. One view model holding the threads
/// is what makes that true without either screen syncing with the other.
///
/// Messages are seeded and echoed locally for now. When the socket lands,
/// [send] posts and the incoming stream appends through [receive] — neither
/// the sheet nor the screen changes.
class ChatViewModel extends ChangeNotifier {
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

  /// Drives the badge on the Messages tab.
  int get totalUnread =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  Future<void> load() async {
    try {
      _loading = true;
      notifyListeners();
      _conversations = await _fetchConversations();
    } catch (e) {
      log(e.toString(), name: 'load | catch | ChatViewModel');
      _showError('Could not load your messages');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  // ---------------------------------------------------------------------------
  // The open thread.
  //
  // Threads are kept per conversation so switching between two chats — or
  // closing the booking sheet and reopening it — does not lose what was said.

  final Map<String, List<ChatMessage>> _threads = {};

  Conversation? _active;
  Conversation? get active => _active;

  List<ChatMessage> get messages =>
      _active == null ? const [] : (_threads[_active!.id] ?? const []);

  bool _threadLoading = false;
  bool get threadLoading => _threadLoading;

  /// Whether to show the "…" bubble at the end of the thread. Presence arrives
  /// with the socket; until then it mirrors the seeded state of the thread.
  bool _taskerTyping = false;
  bool get taskerTyping => _taskerTyping;

  final TextEditingController inputController = TextEditingController();

  bool _canSend = false;
  bool get canSend => _canSend;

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

  /// Opens the thread for a tasker — how the booking screens start a chat,
  /// knowing the tasker but not whether a conversation already exists. An
  /// existing thread is reused so the sheet shows the real history.
  void openForTasker(Tasker tasker) {
    final Conversation conversation = _conversations.firstWhere(
      (c) => c.taskerId == tasker.id,
      orElse: () => Conversation.forTasker(tasker),
    );
    if (!_conversations.any((c) => c.id == conversation.id)) {
      _conversations = [..._conversations, conversation];
    }
    _activate(conversation);
    WidgetsBinding.instance.addPostFrameCallback((_) => loadThread());
  }

  /// Sets the active thread synchronously so the first build already has the
  /// header, and clears its unread badge — opening a chat is reading it.
  void _activate(Conversation conversation) {
    _active = conversation;
    _threadLoading = !_threads.containsKey(conversation.id);
    _taskerTyping = false;
    inputController.clear();
    _canSend = false;
    _conversations = _conversations
        .map((c) => c.id == conversation.id ? c.copyWith(unreadCount: 0) : c)
        .toList();
  }

  /// Leaves the thread. Called when the screen or sheet closes so a later
  /// `send` cannot post into a chat the user has walked away from.
  void closeConversation() {
    _active = null;
    _taskerTyping = false;
    inputController.clear();
    _canSend = false;
  }

  Future<void> loadThread() async {
    final Conversation? conversation = _active;
    if (conversation == null) return;
    try {
      if (_threads.containsKey(conversation.id)) {
        _threadLoading = false;
        notifyListeners();
        return;
      }
      _threadLoading = true;
      notifyListeners();
      _threads[conversation.id] = await _fetchMessages(conversation);
      _taskerTyping = _isTaskerReplying(conversation);
    } catch (e) {
      log(e.toString(), name: 'loadThread | catch | ChatViewModel');
      _showError('Could not load this conversation');
    } finally {
      _threadLoading = false;
      notifyListeners();
    }
  }

  /// Stands in for real presence: an online tasker whose message is the last
  /// one in the thread is shown as still typing.
  bool _isTaskerReplying(Conversation conversation) {
    final List<ChatMessage> thread = _threads[conversation.id] ?? const [];
    return conversation.online && thread.isNotEmpty && !thread.last.fromMe;
  }

  void send() {
    final Conversation? conversation = _active;
    if (conversation == null) return;
    final String text = inputController.text.trim();
    if (text.isEmpty) return;
    inputController.clear();
    _canSend = false;
    receive(
      ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        fromMe: true,
        sentAt: DateTime.now(),
      ),
    );
  }

  /// Appends a bubble to the open thread — used by [send] today and by the
  /// incoming stream once the backend is wired.
  void receive(ChatMessage message) {
    final Conversation? conversation = _active;
    if (conversation == null) return;
    _threads[conversation.id] = [
      ...(_threads[conversation.id] ?? const []),
      message,
    ];
    // The user answering means they are no longer waiting on a reply.
    if (message.fromMe) _taskerTyping = false;
    // The list row has to agree with the thread, so the preview and its
    // timestamp move with every message.
    _conversations = _conversations
        .map(
          (c) => c.id == conversation.id
              ? c.copyWith(
                  lastMessage: message.text,
                  lastMessageAt: message.sentAt,
                  unreadCount: message.fromMe ? 0 : c.unreadCount + 1,
                )
              : c,
        )
        .toList();
    notifyListeners();
  }

  /// Attachments need the media endpoint, which is not built yet. The buttons
  /// stay in the composer so the screen is complete, and say so honestly.
  void attach() => _showError('Attachments arrive with the media endpoint');

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Seed data, to be replaced by API calls.

  Future<List<Conversation>> _fetchConversations() async {
    final DateTime now = DateTime.now();
    return [
      Conversation(
        id: 'c1',
        taskerId: '1',
        name: 'Marcus Jensen',
        profession: 'Electrician',
        photoUrl: 'https://i.pravatar.cc/150?img=12',
        lastMessage: "I'll be there at 10 AM tomorrow!",
        lastMessageAt: now.subtract(const Duration(minutes: 2)),
        unreadCount: 2,
        online: true,
      ),
      Conversation(
        id: 'c2',
        taskerId: '4',
        name: 'Sarah Thompson',
        profession: 'Painter',
        photoUrl: 'https://i.pravatar.cc/150?img=45',
        lastMessage: 'What colors would you prefer for the walls?',
        lastMessageAt: now.subtract(const Duration(hours: 3)),
        unreadCount: 1,
        online: true,
      ),
      Conversation(
        id: 'c3',
        taskerId: '2',
        name: 'Daniel Rivera',
        profession: 'Plumbing',
        photoUrl: 'https://i.pravatar.cc/150?img=33',
        lastMessage: 'The leak is fixed — let me know how it holds up.',
        lastMessageAt: now.subtract(const Duration(days: 1)),
        online: false,
      ),
      Conversation(
        id: 'c4',
        taskerId: '3',
        name: 'Omar Haddad',
        profession: 'Painter',
        photoUrl: 'https://i.pravatar.cc/150?img=15',
        lastMessage: 'Thanks for the review!',
        lastMessageAt: now.subtract(const Duration(days: 3)),
        online: false,
      ),
    ];
  }

  Future<List<ChatMessage>> _fetchMessages(Conversation conversation) async {
    final DateTime now = DateTime.now();
    return [
      ChatMessage(
        id: '1',
        text: 'Hello! I saw your task request for ${conversation.profession}.',
        fromMe: false,
        sentAt: now.subtract(const Duration(hours: 5)),
      ),
      ChatMessage(
        id: '2',
        text: 'Great — when could you start?',
        fromMe: true,
        sentAt: now.subtract(const Duration(hours: 4)),
      ),
      ChatMessage(
        id: '3',
        text: conversation.lastMessage.isEmpty
            ? 'I can be there tomorrow morning.'
            : conversation.lastMessage,
        fromMe: false,
        sentAt:
            conversation.lastMessageAt ??
            now.subtract(const Duration(hours: 3)),
      ),
    ];
  }
}
