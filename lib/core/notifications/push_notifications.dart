import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/core/notifications/notification_router.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/notifications_service.dart';

/// One push, reduced to what the app does with it: the data the backend
/// attached, and the words the system showed.
@immutable
class PushMessage {
  const PushMessage({this.data = const {}, this.title = '', this.body = ''});

  final Map<String, dynamic> data;
  final String title;
  final String body;

  AppNotification toNotification() =>
      AppNotification.fromPush(data, title: title, body: body);

  factory PushMessage.fromRemote(RemoteMessage message) => PushMessage(
    data: Map<String, dynamic>.from(message.data),
    title: message.notification?.title ?? '',
    body: message.notification?.body ?? '',
  );
}

/// The slice of Firebase Messaging the app uses, behind an interface so the
/// registration and routing can be tested without Firebase.
abstract class PushMessaging {
  /// Asks the user for permission. False when they refuse.
  Future<bool> requestPermission();

  /// This device's registration token, or empty when there is none.
  Future<String> token();

  /// Fires when Firebase rotates the token.
  Stream<String> get tokenRefreshes;

  /// Pushes that arrive while the app is in the foreground.
  Stream<PushMessage> get foregroundMessages;

  /// A push the user tapped while the app was in the background.
  Stream<PushMessage> get openedMessages;

  /// The push that launched the app, if it was launched by one.
  Future<PushMessage?> initialMessage();
}

/// Shows a notification while the app is in the foreground — the system does
/// not, and a message that arrives while the socket is down would otherwise
/// go unseen.
abstract class LocalNotifier {
  Future<void> prepare({
    required void Function(Map<String, dynamic> data) onTap,
  });
  Future<void> show({
    required String title,
    required String body,
    required String payload,
  });

  /// The notification the app was launched by tapping, if it was. Separate
  /// from Firebase's own launch message: one the app drew itself is a *local*
  /// notification, and Firebase knows nothing about it.
  Future<Map<String, dynamic>?> launchPayload();
}

/// Registers this device for push, and turns a tapped push into a screen.
///
/// Push is an extra delivery channel: the same notifications arrive over the
/// socket while the app is open, and the feed is the durable record. So every
/// failure here — no permission, Firebase not configured, the backend running
/// with `FCM_ENABLED=false` (it answers 503) — is logged and shrugged off.
class PushNotifications {
  PushNotifications({
    this._messaging,
    this._notifier,
    NotificationsService? api,
    RealtimeService? realtime,
    SharedPrefs? prefs,
    this.enabled = true,
  }) : _api = api ?? NotificationsService(FlutterDio()),
       _realtimeOverride = realtime,
       _prefs = prefs ?? SharedPrefs();

  /// A service that never touches Firebase — what the tests run against.
  PushNotifications.inert() : this(enabled: false);

  static PushNotifications shared = PushNotifications();

  final bool enabled;
  final PushMessaging? _messaging;
  final LocalNotifier? _notifier;
  final NotificationsService _api;
  final RealtimeService? _realtimeOverride;
  final SharedPrefs _prefs;

  RealtimeService get _realtime => _realtimeOverride ?? RealtimeService.shared;

  /// Opens what a tapped notification is about. Set once, at launch.
  NotificationRouter? router;

  StreamSubscription<String>? _refreshes;
  StreamSubscription<PushMessage>? _foreground;
  StreamSubscription<PushMessage>? _opened;

  String _token = '';

  /// The token registered with the backend, for the sign-out call.
  String get token => _token;

  bool _started = false;

  /// Registers this device for the signed-in account and starts listening.
  /// Safe to call repeatedly.
  Future<void> start() async {
    if (_started) return;
    final PushMessaging? messaging = _messaging;
    if (!enabled || messaging == null) {
      // No push here, so no launch message to wait for.
      if (!_launchRead.isCompleted) _launchRead.complete();
      return;
    }
    _started = true;
    try {
      await _notifier?.prepare(onTap: _openData);
      // What launched the app is read first, before the permission prompt and
      // the token's network round trip. The dashboard asks for it as soon as
      // it is painted, which on a cold start is well before those finish —
      // reading it last is what lost Accept on a call that rang while the app
      // was closed: the app simply opened, with no call.
      await _readLaunchMessage(messaging);
      if (!await messaging.requestPermission()) {
        log('push permission refused', name: 'PushNotifications');
        // Still listen: permission can be granted later from Settings, and the
        // token is worth registering if one already exists.
      }
      _refreshes ??= messaging.tokenRefreshes.listen(_register);
      _foreground ??= messaging.foregroundMessages.listen(_onForeground);
      _opened ??= messaging.openedMessages.listen(_open);
      await _register(await messaging.token());
    } catch (e) {
      log(e.toString(), name: 'start | PushNotifications');
    } finally {
      // Whatever happened, nobody waits on the launch message forever.
      if (!_launchRead.isCompleted) _launchRead.complete();
    }
  }

  PushMessage? _pending;

  /// Completes once the launch message has been looked for, found or not.
  Completer<void> _launchRead = Completer<void>();

  /// A push the user tapped to launch the app, kept until the first screen
  /// exists to open it from.
  Future<void> _readLaunchMessage(PushMessaging messaging) async {
    try {
      final PushMessage? initial = await messaging.initialMessage();
      if (initial != null) {
        _pending = initial;
      } else {
        // Launched by tapping a notification the app drew itself — including
        // Accept on a ringing call, which is why the choice travels with it.
        final Map<String, dynamic>? launched = await _notifier?.launchPayload();
        if (launched != null) _pending = PushMessage(data: launched);
      }
    } catch (e) {
      log(e.toString(), name: '_readLaunchMessage | PushNotifications');
    } finally {
      if (!_launchRead.isCompleted) _launchRead.complete();
    }
  }

  /// How long the dashboard waits for the launch message to be read. It
  /// takes a moment on a cold start, but should never hold the app up.
  static const Duration launchReadTimeout = Duration(seconds: 10);

  /// Opens the push the app was launched from, if any. Called once the
  /// dashboard is on screen, so there is somewhere to navigate from — and
  /// waits for [start] to have read it, since on a cold start the dashboard
  /// gets here first.
  Future<void> openLaunchMessage() async {
    try {
      await _launchRead.future.timeout(launchReadTimeout);
    } on TimeoutException {
      log('launch message not read in time', name: 'PushNotifications');
    }
    final PushMessage? message = _pending;
    _pending = null;
    if (message != null) await _open(message);
  }

  Future<void> _register(String token) async {
    if (token.isEmpty || token == _token) return;
    try {
      await _api.registerPushToken(
        token: token,
        platform: _platform,
        deviceId: await _deviceId(),
      );
      _token = token;
    } catch (e) {
      // 503 means the backend has push switched off; anything else is a
      // network hiccup. Neither is worth telling the user about.
      log(e.toString(), name: '_register | PushNotifications');
    }
  }

  /// Stops pushes to this device. Runs **before** the session is cleared, as
  /// the endpoint needs the bearer token.
  Future<void> stop() async {
    final String token = _token;
    _token = '';
    _started = false;
    // The next sign-in looks for its own launch message.
    _launchRead = Completer<void>();
    _pending = null;
    await _refreshes?.cancel();
    await _foreground?.cancel();
    await _opened?.cancel();
    _refreshes = null;
    _foreground = null;
    _opened = null;
    if (token.isEmpty) return;
    try {
      await _api.removePushToken(token);
    } catch (e) {
      log(e.toString(), name: 'stop | PushNotifications');
    }
  }

  /// A push that arrived with the app open.
  ///
  /// While the socket is up the same notification is already on its way as
  /// `notification:created`, which the in-app banner shows — so this only
  /// steps in when the socket is down, to avoid showing everything twice.
  void _onForeground(PushMessage message) {
    // A call that is over stops ringing even while the app is open: the ring
    // may have been drawn before the app was brought up.
    if (CallNotifications.endsCall(message.data)) {
      CallNotifications.dismissRinging();
    }
    // The socket carries the same events, and a ringing call is already on
    // screen through it, so a second announcement would be noise.
    if (_realtime.isConnected) return;
    final AppNotification notification = message.toNotification();
    final String title = notification.title;
    if (title.isEmpty && notification.body.isEmpty) return;
    _notifier?.show(
      title: title,
      body: notification.body,
      payload: jsonEncode(message.data),
    );
  }

  void _openData(Map<String, dynamic> data) => _open(PushMessage(data: data));

  Future<void> _open(PushMessage message) async => router?.open(
    message.toNotification(),
    // Accept on a ringing call: the customer has already answered, so the
    // call screen picks up rather than asking them a second time.
    answerCall: message.data[CallNotifications.acceptedKey] == true,
  );

  String get _platform {
    try {
      if (Platform.isIOS || Platform.isMacOS) return 'ios';
      if (Platform.isAndroid) return 'android';
    } catch (e) {
      log(e.toString(), name: '_platform | PushNotifications');
    }
    return 'web';
  }

  Future<String> _deviceId() async {
    try {
      return await _prefs.deviceId();
    } catch (e) {
      return '';
    }
  }
}

/// [PushMessaging] on `firebase_messaging`.
class FirebasePushMessaging implements PushMessaging {
  const FirebasePushMessaging();

  @override
  Future<bool> requestPermission() async {
    final NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission();
    // iOS shows a push while the app is open only if asked to; the app draws
    // its own banner instead, so notifications are left to the system only
    // when it is in the background.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: true,
          sound: false,
        );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String> token() async {
    try {
      return await FirebaseMessaging.instance.getToken() ?? '';
    } catch (e) {
      // No APNs token yet (simulator, or before the device registers).
      log(e.toString(), name: 'token | FirebasePushMessaging');
      return '';
    }
  }

  @override
  Stream<String> get tokenRefreshes =>
      FirebaseMessaging.instance.onTokenRefresh;

  @override
  Stream<PushMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(PushMessage.fromRemote);

  @override
  Stream<PushMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp.map(PushMessage.fromRemote);

  @override
  Future<PushMessage?> initialMessage() async {
    final RemoteMessage? message = await FirebaseMessaging.instance
        .getInitialMessage();
    return message == null ? null : PushMessage.fromRemote(message);
  }
}

/// [LocalNotifier] on `flutter_local_notifications`.
class SystemNotifier implements LocalNotifier {
  SystemNotifier();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Must match `com.google.firebase.messaging.default_notification_channel_id`
  /// in the Android manifest, so a push and a locally shown notification land
  /// in the same channel.
  static const AndroidNotificationChannel channel =
      CallNotifications.defaultChannel;

  bool _ready = false;

  @override
  Future<void> prepare({
    required void Function(Map<String, dynamic> data) onTap,
  }) async {
    if (_ready) return;
    _ready = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            // Firebase asks for these; asking twice would show two prompts.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final Map<String, dynamic>? data = CallNotifications.payloadOf(
            response,
          );
          if (data != null) onTap(data);
        },
        onDidReceiveBackgroundNotificationResponse:
            onBackgroundNotificationAction,
      );
      await CallNotifications.prepareChannels();
    } catch (e) {
      log(e.toString(), name: 'prepare | SystemNotifier');
    }
  }

  /// Tapping a notification the app drew itself launches through this plugin,
  /// not through Firebase, so this is the only place that tap is recoverable.
  @override
  Future<Map<String, dynamic>?> launchPayload() async {
    try {
      final NotificationAppLaunchDetails? details = await _plugin
          .getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      final NotificationResponse? response = details.notificationResponse;
      return response == null ? null : CallNotifications.payloadOf(response);
    } catch (e) {
      log(e.toString(), name: 'launchPayload | SystemNotifier');
      return null;
    }
  }

  @override
  Future<void> show({
    required String title,
    required String body,
    required String payload,
  }) async {
    try {
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: payload,
      );
    } catch (e) {
      log(e.toString(), name: 'show | SystemNotifier');
    }
  }
}
