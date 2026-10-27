import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Profile/view/notifications_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/core/notifications/call_notifications.dart';
import 'package:latache/core/notifications/in_app_notifications.dart';
import 'package:latache/core/notifications/notification_router.dart';
import 'package:latache/core/notifications/notification_target.dart';
import 'package:latache/core/notifications/push_notifications.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/core/session.dart';
import 'package:latache/services/notifications_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

/// One notification, as the API and the socket send it.
Map<String, dynamic> notification({
  String id = 'n1',
  String category = 'tasks',
  String type = 'task_confirmed',
  String entityType = 'booking',
  String entityId = '234',
  Map<String, dynamic> metadata = const {},
  String title = 'Booking confirmed',
  String body = 'Marcus accepted your request.',
  bool isRead = false,
}) => {
  'id': id,
  'audienceRole': 'customer',
  'category': category,
  'type': type,
  'title': title,
  'body': body,
  'entityType': entityType,
  'entityId': entityId,
  'metadata': metadata,
  'isRead': isRead,
  'readAt': null,
  'createdAt': '2026-09-18T09:00:00.000Z',
  'templateKey': type,
  'templateParams': null,
  'renderedLocale': 'en',
  'translationFallback': false,
};

AppNotification read(Map<String, dynamic> json) =>
    AppNotification.fromJson(json);

/// Records what it was asked to open instead of navigating.
class RecordingRouter extends NotificationRouter {
  RecordingRouter() : super(navigatorKey: GlobalKey<NavigatorState>());

  final List<AppNotification> opened = [];

  /// Whether each was opened as "already answered" — Accept on a ringing call.
  final List<bool> answered = [];

  @override
  Future<void> open(
    AppNotification notification, {
    bool answerCall = false,
  }) async {
    opened.add(notification);
    answered.add(answerCall);
  }
}

class FakeMessaging implements PushMessaging {
  FakeMessaging({this.granted = true, this.initial});

  final bool granted;
  PushMessage? initial;
  String current = 'token-1';
  final StreamController<String> refreshes =
      StreamController<String>.broadcast();
  final StreamController<PushMessage> foreground =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> opened =
      StreamController<PushMessage>.broadcast();
  bool asked = false;

  @override
  Future<bool> requestPermission() async {
    asked = true;
    return granted;
  }

  @override
  Future<String> token() async => current;

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;

  @override
  Stream<PushMessage> get foregroundMessages => foreground.stream;

  @override
  Stream<PushMessage> get openedMessages => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => initial;
}

class FakeNotifier implements LocalNotifier {
  FakeNotifier({this.launched});

  final List<({String title, String body, String payload})> shown = [];
  void Function(Map<String, dynamic> data)? tap;

  /// A notification the app was launched by tapping, if any.
  Map<String, dynamic>? launched;

  @override
  Future<void> prepare({
    required void Function(Map<String, dynamic> data) onTap,
  }) async => tap = onTap;

  @override
  Future<Map<String, dynamic>?> launchPayload() async => launched;

  @override
  Future<void> show({
    required String title,
    required String body,
    required String payload,
  }) async => shown.add((title: title, body: body, payload: payload));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('where a notification leads', () {
    test('a booking notification opens the task', () {
      expect(
        NotificationTarget.of(read(notification())),
        const TaskTarget('234'),
      );
    });

    test('a message opens the conversation it names', () {
      // Chat is kept per customer–tasker pair, so a message notification
      // names the conversation, not a booking.
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'messages',
              type: 'booking_message',
              entityType: 'conversation',
              entityId: 'conv_42',
              metadata: const {'messageId': 'msg_9'},
            ),
          ),
        ),
        const ChatTarget('conv_42'),
      );
    });

    test('an old booking-keyed message notification opens the task', () {
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'messages',
              type: 'booking_message',
              metadata: const {'messageId': 'msg_9'},
            ),
          ),
        ),
        const TaskTarget('234'),
      );
    });

    test('a proposed time opens the task with the proposal', () {
      expect(
        NotificationTarget.of(
          read(
            notification(
              type: 'reschedule_proposal_created',
              entityType: 'reschedule_proposal',
              entityId: 'prop-1',
              metadata: const {'bookingId': '234'},
            ),
          ),
        ),
        const TaskTarget('234', proposalId: 'prop-1'),
      );
    });

    test('a call is looked up on tap, ringing or missed', () {
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'messages',
              type: 'incoming_voice_call',
              entityType: 'conversation_call',
              entityId: 'call-1',
              metadata: const {'bookingId': '234', 'callType': 'voice'},
            ),
          ),
        ),
        const CallTarget(bookingId: '234', callId: 'call-1'),
      );
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'messages',
              type: 'missed_voice_call',
              entityType: 'conversation_call',
              entityId: 'call-1',
              metadata: const {'bookingId': '234'},
            ),
          ),
        ),
        // Missed: the router finds who called and opens the chat with them.
        const CallTarget(bookingId: '234', callId: 'call-1'),
      );
    });

    test('a dispute, the wallet, and anything else', () {
      expect(
        NotificationTarget.of(
          read(
            notification(
              type: 'dispute_opened',
              entityType: 'dispute',
              entityId: 'dsp-1',
            ),
          ),
        ),
        const DisputeTarget('dsp-1'),
      );
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'wallet',
              type: 'wallet_topup_succeeded',
              entityType: 'customer_wallet',
              entityId: '12',
            ),
          ),
        ),
        const WalletTarget(),
      );
      expect(
        NotificationTarget.of(
          read(
            notification(
              category: 'system',
              type: 'referral_qualified',
              entityType: 'referral',
              entityId: 'r1',
            ),
          ),
        ),
        const FeedTarget(),
      );
    });

    test('a push payload reads the same way', () {
      // FCM data values are strings, and the metadata is flattened in.
      final AppNotification pushed = AppNotification.fromPush(
        const {
          'notificationId': 'n9',
          'entityType': 'conversation',
          'entityId': 'conv_42',
          'type': 'booking_message',
          'category': 'messages',
          'messageId': 'msg_9',
        },
        title: 'New message from your tasker',
        body: 'On my way.',
      );
      expect(pushed.id, 'n9');
      expect(pushed.title, 'New message from your tasker');
      // `type` and `category` now ride on the push, as on the feed.
      expect(pushed.type, 'booking_message');
      expect(pushed.category, NotificationCategory.messages);
      expect(NotificationTarget.of(pushed), const ChatTarget('conv_42'));
    });
  });

  group('push registration', () {
    test('registers this device, and re-registers a rotated token', () async {
      final FakeDio dio = homeDio();
      final FakeMessaging messaging = FakeMessaging();
      final PushNotifications push = PushNotifications(
        messaging: messaging,
        notifier: FakeNotifier(),
        api: NotificationsService(dio),
        realtime: RealtimeService.inert(),
      );

      await push.start();
      expect(messaging.asked, isTrue);
      final Map body = dio.postBodies['api/notifications/push-tokens'] as Map;
      expect(body['token'], 'token-1');
      expect(body['platform'], isIn(['android', 'ios', 'web']));
      expect(body['deviceId'], isNotEmpty);

      messaging.refreshes.add('token-2');
      await Future<void>.delayed(Duration.zero);
      expect(
        (dio.postBodies['api/notifications/push-tokens'] as Map)['token'],
        'token-2',
      );

      await push.stop();
      expect(dio.deletes, contains('api/notifications/push-tokens'));
    });

    test('a backend with push switched off is not an error', () async {
      final FakeDio dio = homeDio();
      dio.postRoutes['api/notifications/push-tokens'] = FakeDio.notFound(
        'api/notifications/push-tokens',
        status: 503,
      );
      final PushNotifications push = PushNotifications(
        messaging: FakeMessaging(),
        notifier: FakeNotifier(),
        api: NotificationsService(dio),
        realtime: RealtimeService.inert(),
      );
      await push.start();
      expect(push.token, isEmpty);
    });

    test('a foreground push only shows while the socket is down', () async {
      final FakeRealtime live = FakeRealtime();
      final FakeTransport transport = await live.connect();
      final FakeMessaging messaging = FakeMessaging();
      final FakeNotifier notifier = FakeNotifier();
      final PushNotifications push = PushNotifications(
        messaging: messaging,
        notifier: notifier,
        api: NotificationsService(homeDio()),
        realtime: live.service,
      );
      await push.start();

      final PushMessage message = PushMessage(
        data: const {
          'notificationId': 'n1',
          'entityType': 'booking',
          'entityId': '234',
        },
        title: 'Booking confirmed',
        body: 'Marcus accepted your request.',
      );
      messaging.foreground.add(message);
      await Future<void>.delayed(Duration.zero);
      // The socket is up, so the in-app banner has it covered.
      expect(notifier.shown, isEmpty);

      transport.serverDrops();
      messaging.foreground.add(message);
      await Future<void>.delayed(Duration.zero);
      expect(notifier.shown.single.title, 'Booking confirmed');

      // Tapping the shown notification routes by its payload.
      final RecordingRouter router = RecordingRouter();
      push.router = router;
      notifier.tap!(
        Map<String, dynamic>.from(
          jsonDecode(notifier.shown.single.payload) as Map,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(router.opened.single.bookingId, '234');
      live.service.stop();
    });

    test(
      'a push the app was launched from opens once there is a screen',
      () async {
        final RecordingRouter router = RecordingRouter();
        final PushNotifications push = PushNotifications(
          messaging: FakeMessaging(
            initial: const PushMessage(
              data: {
                'notificationId': 'n1',
                'entityType': 'dispute',
                'entityId': 'dsp-1',
              },
            ),
          ),
          notifier: FakeNotifier(),
          api: NotificationsService(homeDio()),
          realtime: RealtimeService.inert(),
        )..router = router;

        await push.start();
        expect(router.opened, isEmpty);
        await push.openLaunchMessage();
        expect(router.opened.single.entityId, 'dsp-1');
      },
    );

    test('a notification the app drew itself still opens on launch', () async {
      // Firebase knows nothing about a locally drawn notification, so its
      // own launch message is null and this is the only way back to it.
      final RecordingRouter router = RecordingRouter();
      final PushNotifications push = PushNotifications(
        messaging: FakeMessaging(),
        notifier: FakeNotifier(
          launched: {
            'notificationId': 'n9',
            'entityType': 'conversation_call',
            'entityId': 'call-1',
            'bookingId': '234',
            CallNotifications.acceptedKey: true,
          },
        ),
        api: NotificationsService(homeDio()),
        realtime: RealtimeService.inert(),
      )..router = router;

      await push.start();
      await push.openLaunchMessage();

      expect(router.opened.single.entityId, 'call-1');
      // Accept was the way in, so the call screen picks up rather than
      // asking again.
      expect(router.answered.single, isTrue);
    });

    test(
      'Accept from a closed app opens the call even before setup finishes',
      () async {
        // The cold start that lost the call: the splash signs in and moves on
        // without waiting, so the dashboard asks for the launch message while
        // push setup is still on the permission prompt and the token.
        final RecordingRouter router = RecordingRouter();
        final _SlowPermissionMessaging messaging = _SlowPermissionMessaging();
        final PushNotifications push = PushNotifications(
          messaging: messaging,
          notifier: FakeNotifier(
            launched: {
              'notificationId': 'n9',
              'entityType': 'conversation_call',
              'entityId': 'call-1',
              'bookingId': '234',
              CallNotifications.acceptedKey: true,
            },
          ),
          api: NotificationsService(homeDio()),
          realtime: RealtimeService.inert(),
        )..router = router;

        final Future<void> starting = push.start();
        await push.openLaunchMessage();

        expect(router.opened.single.entityId, 'call-1');
        expect(router.answered.single, isTrue);
        // The rest of setup carries on behind it.
        messaging.grant.complete(true);
        await starting;
      },
    );

    test('with no push at all, the dashboard is not kept waiting', () async {
      final RecordingRouter router = RecordingRouter();
      final PushNotifications push = PushNotifications(
        notifier: FakeNotifier(),
        api: NotificationsService(homeDio()),
        realtime: RealtimeService.inert(),
      )..router = router;

      await push.start();
      await push.openLaunchMessage().timeout(const Duration(seconds: 1));
      expect(router.opened, isEmpty);
    });

    test('signing in registers, and leaving unregisters', () async {
      final FakeDio dio = homeDio();
      final PushNotifications push = PushNotifications(
        messaging: FakeMessaging(),
        notifier: FakeNotifier(),
        api: NotificationsService(dio),
        realtime: RealtimeService.inert(),
      );
      final SessionViewModel session = SessionViewModel(
        realtime: RealtimeService.inert(),
        push: push,
      );
      await session.signedIn();
      await Future<void>.delayed(Duration.zero);
      expect(dio.posts, contains('api/notifications/push-tokens'));

      await session.leavingAccount();
      expect(dio.deletes, contains('api/notifications/push-tokens'));
    });
  });

  group('the feed and the bell, live', () {
    test('a notification pushed over the socket reaches the feed', () async {
      final RealtimeService realtime = RealtimeService.inert();
      final FakeDio dio = homeDio();
      final ProfileViewModel profile = profileModel(dio, realtime: realtime);
      await profile.loadNotifications();
      final int before = profile.unreadCount;

      realtime.debugReceive(
        'notification:created',
        FakeRealtime.envelope(notification(id: 'live-1'), eventId: 'e1'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(profile.notifications.first.id, 'live-1');
      expect(profile.unreadCount, before + 1);

      // Read on another device.
      realtime.debugReceive(
        'notification:read',
        FakeRealtime.envelope({
          'id': 'live-1',
          'readAt': '2026-09-18T09:05:00.000Z',
        }, eventId: 'e2'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(profile.notifications.first.read, isTrue);
      expect(profile.unreadCount, before);

      realtime.debugReceive(
        'notifications:read_all',
        FakeRealtime.envelope({'updated': 3}, eventId: 'e3'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(profile.notifications.every((n) => n.read), isTrue);
      expect(profile.unreadCount, 0);
      profile.dispose();
    });
  });

  group('the in-app banner', () {
    final InAppNotificationWatcher watcher = InAppNotificationWatcher(
      navigatorKey: GlobalKey<NavigatorState>(),
      router: RecordingRouter(),
      realtime: RealtimeService.inert(),
    );

    test('a ringing call is left to the call screen', () {
      expect(
        watcher.shouldShow(
          read(
            notification(
              type: 'incoming_video_call',
              entityType: 'conversation_call',
              entityId: 'call-1',
              metadata: const {'bookingId': '234'},
            ),
          ),
        ),
        isFalse,
      );
    });

    test('a message in the open chat is already on screen', () {
      final AppNotification message = read(
        notification(
          category: 'messages',
          type: 'booking_message',
          entityType: 'conversation',
          entityId: 'conv_42',
          metadata: const {'messageId': 'm1'},
        ),
      );
      expect(watcher.shouldShow(message, openChat: 'conv_42'), isFalse);
      expect(watcher.shouldShow(message, openChat: 'conv_other'), isTrue);
    });

    test('everything else interrupts', () {
      expect(watcher.shouldShow(read(notification())), isTrue);
    });
  });

  testWidgets('tapping a row in the feed marks it read and opens it', (
    tester,
  ) async {
    final FakeDio dio = homeDio();
    dio.stub('api/notifications', {
      'page': 1,
      'limit': 30,
      'totalItems': 1,
      'totalPages': 1,
      'unreadCount': 1,
      'nextCursor': null,
      'hasMore': false,
      'items': [notification()],
    });
    final RecordingRouter router = RecordingRouter();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => profileModel(dio)),
          ChangeNotifierProvider(create: (_) => homeModel(dio)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: NotificationsScreen(router: router),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Booking confirmed'));
    await tester.pump();

    expect(router.opened.single.bookingId, '234');
    expect(dio.patches, contains('api/notifications/n1/read'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });
}

/// [FakeMessaging] whose permission prompt stays up until [grant] completes.
class _SlowPermissionMessaging extends FakeMessaging {
  final Completer<bool> grant = Completer<bool>();

  @override
  Future<bool> requestPermission() {
    asked = true;
    return grant.future;
  }
}
