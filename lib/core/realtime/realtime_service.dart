import 'dart:async';
import 'dart:collection';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_transport.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/realtime_api_service.dart';

/// Whether the live connection is up.
enum RealtimeStatus { disconnected, connecting, connected }

/// The app's one Socket.IO connection to `/realtime`.
///
/// **REST stays the source of truth.** The socket only tells the app that
/// something changed — a booking moved on, a message arrived, the timer
/// paused — and every screen still reads the state itself from the API. That
/// is why a dropped connection is survivable: [reconnected] fires when the
/// socket comes back, and whoever is listening refetches what they show.
///
/// One connection for the whole app, shared through [shared], because the
/// server scopes rooms to a socket: the Tasks tab, a task's details and its
/// chat all watch the same booking, and three sockets would mean three sets of
/// rooms and three copies of every event.
class RealtimeService {
  RealtimeService({
    RealtimeApiService? api,
    RealtimeTransportFactory? transport,
    Future<String> Function()? accessToken,
    this.enabled = true,
    this.retryBase = const Duration(seconds: 2),
  }) : _api = api ?? RealtimeApiService(FlutterDio()),
       _openTransport = transport ?? SocketIoTransport.open,
       _accessToken = accessToken ?? _storedToken;

  /// A service that never connects — what the tests run against, so no test
  /// reaches for the network by constructing a view model.
  RealtimeService.inert() : this(enabled: false);

  /// The connection every view model defaults to.
  static RealtimeService shared = RealtimeService();

  /// False for [RealtimeService.inert]: [start] does nothing, and events
  /// arrive only through [debugReceive].
  final bool enabled;

  /// The first wait before this service reconnects by itself; it doubles on
  /// each failure, up to [_retryMax].
  final Duration retryBase;
  static const Duration _retryMax = Duration(seconds: 30);
  Timer? _retryTimer;
  int _retryAttempt = 0;

  /// The wait only goes back to [retryBase] once a connection has stayed up
  /// this long. The server accepts a socket and only then refuses a bad token,
  /// so "connected" alone does not mean the retries worked.
  static const Duration _stableAfter = Duration(seconds: 20);
  Timer? _stableTimer;

  final RealtimeApiService _api;
  final RealtimeTransportFactory _openTransport;
  final Future<String> Function() _accessToken;

  RealtimeTransport? _transport;
  RealtimeSession? _session;
  RealtimeSession? get session => _session;

  /// What a call may do. The defaults until a session has been fetched say
  /// calls are off, so no call button is offered on a guess.
  RealtimeCallPolicy get callPolicy =>
      _session?.calls ?? const RealtimeCallPolicy();

  final ValueNotifier<RealtimeStatus> status = ValueNotifier(
    RealtimeStatus.disconnected,
  );
  bool get isConnected => status.value == RealtimeStatus.connected;

  final StreamController<RealtimeEvent> _events =
      StreamController<RealtimeEvent>.broadcast();

  /// Every push, unwrapped and with repeats removed.
  Stream<RealtimeEvent> get events => _events.stream;

  /// Only the pushes about one booking: its status, the tasker's position and
  /// the timer.
  Stream<RealtimeEvent> bookingEvents(String bookingId) =>
      events.where((event) => event.bookingId == bookingId);

  /// Only the pushes about one conversation: its messages, read receipts and
  /// typing.
  Stream<RealtimeEvent> conversationEvents(String conversationId) =>
      events.where((event) => event.conversationId == conversationId);

  /// Only the pushes about one support ticket: replies, status and reads.
  Stream<RealtimeEvent> supportEvents(String ticketId) =>
      events.where((event) => event.ticketId == ticketId);

  /// Every `call:*` push.
  Stream<RealtimeEvent> get callEvents => events.where((event) => event.isCall);

  final StreamController<void> _reconnected =
      StreamController<void>.broadcast();

  /// Fires when the socket comes back after dropping. Anything pushed while
  /// it was down is gone, so listeners refetch rather than trust what they
  /// hold.
  Stream<void> get reconnected => _reconnected.stream;

  /// Whether the app wants a connection — true between [start] and [stop].
  /// A resumed app reconnects only if this is set.
  bool _wanted = false;
  bool _connectedOnce = false;
  Future<void>? _starting;

  /// Bumped whenever the connection is torn down, so a connect still waiting
  /// on the session contract can tell it has been overtaken and step aside.
  int _generation = 0;
  int _startingGeneration = -1;
  AppLifecycleListener? _lifecycle;

  // ---------------------------------------------------------------------------
  // Connecting.

  /// Starts the connection if needed and waits for it to be up — call
  /// actions only go over the socket, and one sent before it connects is
  /// dropped. True once connected, false if it is not up within [timeout].
  Future<bool> waitForConnection({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (!enabled) return false;
    if (isConnected) return true;
    unawaited(start());
    final Completer<bool> connected = Completer<bool>();
    void check() {
      if (isConnected && !connected.isCompleted) connected.complete(true);
    }

    status.addListener(check);
    check();
    try {
      return await connected.future.timeout(timeout, onTimeout: () => false);
    } finally {
      status.removeListener(check);
    }
  }

  /// Connects for the signed-in account. Safe to call repeatedly.
  Future<void> start() {
    if (!enabled) return Future.value();
    _wanted = true;
    _listenToLifecycle();
    final Future<void>? inFlight = _starting;
    if (inFlight != null && _startingGeneration == _generation) return inFlight;
    final int generation = _generation;
    _startingGeneration = generation;
    final Future<void> attempt = _connect(generation);
    _starting = attempt;
    attempt.whenComplete(() {
      if (identical(_starting, attempt)) _starting = null;
    });
    return attempt;
  }

  /// Someone has signed in: a fresh connection on their token.
  ///
  /// The rooms screens have already asked for are kept — a Tasks tab built a
  /// moment before this runs must not lose its subscriptions — and joined on
  /// the new connection. Signing out ([stop]) is what forgets them.
  Future<void> restart() {
    _teardown();
    return start();
  }

  Future<void> _connect(int generation) async {
    if (_transport != null) return;
    final String token = await _accessToken();
    if (token.isEmpty || !_wanted || generation != _generation) return;

    status.value = RealtimeStatus.connecting;
    try {
      final RealtimeSession session = await _api.session();
      // Signed out, or restarted, while the contract was on its way.
      if (!_wanted || generation != _generation) return;
      if (!session.enabled) {
        status.value = RealtimeStatus.disconnected;
        return;
      }
      _session = session;
      // Read again: fetching the session is a REST call, and a 401 on it
      // renews the access token — the socket must carry the new one.
      final String current = await _accessToken();
      if (!_wanted || generation != _generation) return;
      final RealtimeTransport transport = _openTransport(
        session,
        current.isEmpty ? token : current,
      );
      _transport = transport;
      _bind(transport);
      transport.connect();
    } catch (e) {
      // The app works without the socket — every screen still loads over REST
      // and can be pulled to refresh — so a failure here is logged, not shown.
      log(e.toString(), name: 'start | RealtimeService');
      status.value = RealtimeStatus.disconnected;
      // Offline at launch, or the API briefly down: nothing else would try
      // again until the app is next brought to the foreground.
      if (generation == _generation) _scheduleRetry();
    }
  }

  /// Opens a fresh connection after a wait, for the drops Socket.IO does not
  /// recover from itself. A fresh connection re-reads the access token, which
  /// the library's own reconnects never do.
  void _scheduleRetry() {
    if (!_wanted || !enabled) return;
    _retryTimer?.cancel();
    final int factor = 1 << (_retryAttempt < 5 ? _retryAttempt : 5);
    final Duration wait = retryBase * factor > _retryMax
        ? _retryMax
        : retryBase * factor;
    _retryAttempt++;
    log('reconnecting in ${wait.inMilliseconds}ms', name: 'RealtimeService');
    _retryTimer = Timer(wait, () {
      if (!_wanted) return;
      _teardown();
      // Pushes sent while it was down are gone: announce the new connection
      // as a reconnect, so screens refetch what they show.
      _connectedOnce = true;
      start();
    });
  }

  void _bind(RealtimeTransport transport) {
    transport.onConnect(() {
      if (!identical(transport, _transport)) return;
      status.value = RealtimeStatus.connected;
      _retryTimer?.cancel();
      _stableTimer?.cancel();
      _stableTimer = Timer(_stableAfter, () => _retryAttempt = 0);
      // Rooms do not survive a reconnect, so each is joined again.
      for (final String bookingId in _bookings.keys) {
        transport.emit(
          RealtimeClientEvent.bookingSubscribe,
          _bookingBody(bookingId),
        );
      }
      for (final String conversationId in _conversations.keys) {
        transport.emit(RealtimeClientEvent.conversationSubscribe, {
          'conversationId': conversationId,
        });
      }
      for (final String ticketId in _supportTickets.keys) {
        transport.emit(
          RealtimeClientEvent.supportSubscribe,
          _supportBody(ticketId),
        );
      }
      if (_connectedOnce && !_reconnected.isClosed) _reconnected.add(null);
      _connectedOnce = true;
    });
    transport.onDisconnect((reason) {
      if (!identical(transport, _transport)) return;
      _stableTimer?.cancel();
      status.value = RealtimeStatus.disconnected;
      // Socket.IO reconnects by itself after a network drop, but never after
      // the server closed the socket — which is how the backend refuses a
      // token or restarts a connection. Without this the app stayed offline
      // until it was next backgrounded and resumed.
      if (reason == 'io server disconnect') _scheduleRetry();
    });
    transport.onConnectError((error) {
      if (!identical(transport, _transport)) return;
      log('$error', name: 'connectError | RealtimeService');
      status.value = RealtimeStatus.disconnected;
    });
    for (final String name in RealtimeServerEvent.all) {
      transport.on(name, (payload) {
        if (identical(transport, _transport)) _receive(name, payload);
      });
    }
  }

  /// A phone that slept may have been dropped without the library noticing
  /// in time to retry, so coming back to the foreground reconnects from
  /// scratch — and says so, so screens refetch.
  void _listenToLifecycle() {
    if (_lifecycle != null) return;
    try {
      _lifecycle = AppLifecycleListener(onResume: _onResume);
    } catch (e) {
      // No binding (a plain unit test): nothing to resume from.
      log(e.toString(), name: 'lifecycle | RealtimeService');
    }
  }

  void _onResume() {
    if (!_wanted) return;
    // `isConnected` cannot be trusted here: the OS can drop the underlying
    // socket while the app is suspended in the background, and no
    // `onDisconnect` fires to update it, because nothing in this isolate
    // runs while suspended. So on resume this status flag can still read
    // "connected" for a socket that has actually been dead for minutes — the
    // very bug this reconnects around. Rather than ask a flag that lies, this
    // always tears down whatever is there and opens a fresh connection.
    // Cheap when the old one was fine (one extra round trip that reconnects
    // instantly); the only path that actually fixes the stale case.
    _teardown();
    // Screens still hold what they fetched before the phone slept; treat the
    // fresh connection as a reconnect so they refetch the moment it is back.
    _connectedOnce = true;
    start();
  }

  /// Signed out: no more pushes, and no rooms, for that account.
  void stop() {
    _wanted = false;
    _retryAttempt = 0;
    _teardown();
    _bookings.clear();
    _conversations.clear();
    _supportTickets.clear();
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _teardown() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _stableTimer?.cancel();
    _generation++;
    final RealtimeTransport? transport = _transport;
    _transport = null;
    transport?.dispose();
    _session = null;
    _seen.clear();
    _seenOrder.clear();
    _connectedOnce = false;
    status.value = RealtimeStatus.disconnected;
  }

  // ---------------------------------------------------------------------------
  // Receiving.

  /// Persisted events can arrive more than once. Bounded, since the app may
  /// stay open for a long time.
  static const int _rememberedEvents = 300;
  final Queue<String> _seenOrder = Queue<String>();
  final Set<String> _seen = <String>{};

  void _receive(String name, Object? payload) {
    if (name == RealtimeServerEvent.authSessionInvalid) {
      // The session was revoked. REST will answer 401 on the next call, which
      // is where signing out is handled; the socket just stops.
      log('session invalidated', name: 'RealtimeService');
      stop();
      return;
    }
    final RealtimeEvent event = RealtimeEvent.fromPayload(name, payload);
    if (name == RealtimeServerEvent.realtimeError) {
      log('server reported: ${event.data}', name: 'RealtimeService');
    }
    if (event.eventId.isNotEmpty) {
      if (!_seen.add(event.eventId)) return;
      _seenOrder.addLast(event.eventId);
      while (_seenOrder.length > _rememberedEvents) {
        _seen.remove(_seenOrder.removeFirst());
      }
    }
    if (!_events.isClosed) _events.add(event);
  }

  /// Delivers [payload] as though the server had pushed it.
  @visibleForTesting
  void debugReceive(String name, Object? payload) => _receive(name, payload);

  @visibleForTesting
  void debugUseSession(RealtimeSession session) => _session = session;

  /// Simulates the app coming back to the foreground, for a test — there is
  /// no `AppLifecycleListener` to drive in a widget-less unit test.
  @visibleForTesting
  void debugResume() => _onResume();

  // ---------------------------------------------------------------------------
  // Rooms.

  /// How many screens are watching each booking. A room is left only when the
  /// last of them stops, so closing a task's details does not silence the
  /// Tasks tab behind it.
  final Map<String, int> _bookings = {};

  /// The bookings currently joined.
  Set<String> get subscribedBookings => Set.unmodifiable(_bookings.keys);

  /// Joins a booking's room: status changes, the tasker's live location, the
  /// timer, and — for a participant — its chat.
  void subscribeToBooking(String bookingId) {
    if (bookingId.isEmpty) return;
    final int watchers = _bookings[bookingId] ?? 0;
    _bookings[bookingId] = watchers + 1;
    if (watchers == 0) {
      _transport?.emit(
        RealtimeClientEvent.bookingSubscribe,
        _bookingBody(bookingId),
      );
    }
  }

  void unsubscribeFromBooking(String bookingId) {
    final int? watchers = _bookings[bookingId];
    if (watchers == null) return;
    if (watchers > 1) {
      _bookings[bookingId] = watchers - 1;
      return;
    }
    _bookings.remove(bookingId);
    _transport?.emit(
      RealtimeClientEvent.bookingUnsubscribe,
      _bookingBody(bookingId),
    );
  }

  /// The server validates a positive integer; it is sent as one when it reads
  /// as one.
  static Map<String, dynamic> _bookingBody(String bookingId) => {
    'bookingId': int.tryParse(bookingId) ?? bookingId,
  };

  // ---------------------------------------------------------------------------
  // Chat rooms.
  //
  // Chat is scoped to the customer–tasker pair, so its rooms are joined by
  // conversation id — separately from the booking rooms that carry a job's
  // status, timer and location.

  final Map<String, int> _conversations = {};

  /// The conversations currently joined.
  Set<String> get subscribedConversations =>
      Set.unmodifiable(_conversations.keys);

  /// Joins a conversation's room: its messages, read receipts and typing.
  void subscribeToConversation(String conversationId) {
    if (conversationId.isEmpty) return;
    final int watchers = _conversations[conversationId] ?? 0;
    _conversations[conversationId] = watchers + 1;
    if (watchers == 0) {
      _transport?.emit(RealtimeClientEvent.conversationSubscribe, {
        'conversationId': conversationId,
      });
    }
  }

  void unsubscribeFromConversation(String conversationId) {
    final int? watchers = _conversations[conversationId];
    if (watchers == null) return;
    if (watchers > 1) {
      _conversations[conversationId] = watchers - 1;
      return;
    }
    _conversations.remove(conversationId);
    _transport?.emit(RealtimeClientEvent.conversationUnsubscribe, {
      'conversationId': conversationId,
    });
  }

  /// Transient: nothing is lost if it is dropped while the socket is down.
  /// Only reaches the other side once the conversation's room has been joined.
  void sendTyping({required String conversationId, required bool isTyping}) {
    if (conversationId.isEmpty) return;
    _transport?.emit(RealtimeClientEvent.conversationTyping, {
      'conversationId': conversationId,
      'isTyping': isTyping,
    });
  }

  // ---------------------------------------------------------------------------
  // Support rooms: one per ticket, for agent replies and status changes.

  final Map<String, int> _supportTickets = {};

  Set<String> get subscribedSupportTickets =>
      Set.unmodifiable(_supportTickets.keys);

  void subscribeToSupportTicket(String ticketId) {
    if (ticketId.isEmpty) return;
    final int watchers = _supportTickets[ticketId] ?? 0;
    _supportTickets[ticketId] = watchers + 1;
    if (watchers == 0) {
      _transport?.emit(
        RealtimeClientEvent.supportSubscribe,
        _supportBody(ticketId),
      );
    }
  }

  void unsubscribeFromSupportTicket(String ticketId) {
    final int? watchers = _supportTickets[ticketId];
    if (watchers == null) return;
    if (watchers > 1) {
      _supportTickets[ticketId] = watchers - 1;
      return;
    }
    _supportTickets.remove(ticketId);
    _transport?.emit(
      RealtimeClientEvent.supportUnsubscribe,
      _supportBody(ticketId),
    );
  }

  /// Tells the support agent on a live chat that the customer is writing.
  /// Transient: dropped while the socket is down, and only delivered once the
  /// ticket's room has been joined. Always the public scope — internal typing
  /// is for agents only.
  void sendSupportTyping({required String ticketId, required bool isTyping}) {
    if (ticketId.isEmpty) return;
    _transport?.emit(RealtimeClientEvent.supportTyping, {
      ..._supportBody(ticketId),
      'isTyping': isTyping,
      'scope': 'public',
    });
  }

  /// The gateway validates `ticketId` as a positive integer.
  Map<String, dynamic> _supportBody(String ticketId) => {
    'ticketId': int.tryParse(ticketId) ?? ticketId,
  };

  // ---------------------------------------------------------------------------
  // Calls. The lifecycle runs over the socket; the media goes peer to peer.

  static const Duration _ackTimeout = Duration(seconds: 12);

  /// Places a call. Answers with the call record, or null when the socket is
  /// down, the server refused (a `call:error` says why) or nothing came back.
  Future<Map<String, dynamic>?> initiateCall({
    required String bookingId,
    required String type,
    required String clientRequestId,
  }) => _emitWithAck(RealtimeClientEvent.callInitiate, {
    ..._bookingBody(bookingId),
    'type': type,
    'clientRequestId': clientRequestId,
  });

  Future<Map<String, dynamic>?> acceptCall(String callId) =>
      _emitWithAck(RealtimeClientEvent.callAccept, {'callId': callId});

  Future<Map<String, dynamic>?> rejectCall(
    String callId, {
    String reason = 'declined',
  }) => _emitWithAck(RealtimeClientEvent.callReject, {
    'callId': callId,
    'reason': reason,
  });

  Future<Map<String, dynamic>?> cancelCall(String callId) =>
      _emitWithAck(RealtimeClientEvent.callCancel, {'callId': callId});

  Future<Map<String, dynamic>?> endCall(String callId) =>
      _emitWithAck(RealtimeClientEvent.callEnd, {'callId': callId});

  void sendOffer(String callId, Map<String, dynamic> description) =>
      _transport?.emit(RealtimeClientEvent.callOffer, {
        'callId': callId,
        'description': description,
      });

  void sendAnswer(String callId, Map<String, dynamic> description) =>
      _transport?.emit(RealtimeClientEvent.callAnswer, {
        'callId': callId,
        'description': description,
      });

  void sendIceCandidate(String callId, Map<String, dynamic> candidate) =>
      _transport?.emit(RealtimeClientEvent.callIceCandidate, {
        'callId': callId,
        'candidate': candidate,
      });

  void sendMediaState(
    String callId, {
    bool? microphoneEnabled,
    bool? cameraEnabled,
  }) {
    if (microphoneEnabled == null && cameraEnabled == null) return;
    _transport?.emit(RealtimeClientEvent.callMediaState, {
      'callId': callId,
      'microphoneEnabled': ?microphoneEnabled,
      'cameraEnabled': ?cameraEnabled,
    });
  }

  /// The message from the last refused socket action, in the server's own
  /// words. Read by the call screen when an action comes back with nothing.
  String lastActionError = '';

  Future<Map<String, dynamic>?> _emitWithAck(
    String event,
    Map<String, dynamic> data,
  ) async {
    final RealtimeTransport? transport = _transport;
    if (transport == null || !isConnected) return null;
    lastActionError = '';
    try {
      final Object? reply = await transport
          .emitWithAck(event, data)
          .timeout(_ackTimeout);
      if (reply is! Map) return null;
      final Map<String, dynamic> body = Map<String, dynamic>.from(reply);
      // A refused action is acknowledged with an error rather than left to
      // time out — as `{error: {statusCode, message}}`, or as the bare
      // `{statusCode, message}` body of the exception.
      final Object? error = body['error'];
      final bool bareError =
          body['id'] == null && asInt(body['statusCode']) >= 400;
      if (error is Map || bareError) {
        final Map<String, dynamic> detail = error is Map
            ? Map<String, dynamic>.from(error)
            : body;
        lastActionError = asText(detail['message']);
        log('$event refused: $lastActionError', name: 'RealtimeService');
        return null;
      }
      return body;
    } catch (e) {
      log('$event failed: $e', name: 'RealtimeService');
      return null;
    }
  }

  static Future<String> _storedToken() async {
    try {
      if (await SharedPrefs().getIsGuest()) return '';
      return ((await SharedPrefs().getAccessCode()) ?? '').toString();
    } catch (e) {
      log(e.toString(), name: '_storedToken | RealtimeService');
      return '';
    }
  }
}
