import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_widgets.dart';
import 'package:latache/core/realtime/realtime_models.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

/// The customer is user 12; Marcus, the tasker, is 42.
RealtimeService _realtime() =>
    RealtimeService.inert()
      ..debugUseSession(RealtimeSession.fromJson(realtimeSessionBody()));

ChatViewModel _chat(FakeDio dio, RealtimeService realtime) => ChatViewModel(
  conversations: ConversationsService(dio),
  uploads: UploadsService(dio),
  realtime: realtime,
);

Map<String, dynamic> _incoming({
  String id = 'msg_900',
  String senderId = '42',
  String clientMessageId = 'tasker-client-1',
  String body = 'On my way now.',
}) => FakeRealtime.envelope({
  'id': id,
  'clientMessageId': clientMessageId,
  'conversationId': chatConversationId,
  'bookingId': '234',
  'senderId': senderId,
  'body': body,
  'attachments': const [],
  'readAt': null,
  'createdAt': '2026-09-05T10:05:00.000Z',
}, eventId: 'evt-$id');

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

const ChatParticipant _marcus = ChatParticipant(
  id: '42',
  name: 'Marcus Jensen',
  role: 'tasker',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the Messages tab joins the rooms of its threads', () async {
    final RealtimeService realtime = _realtime();
    final ChatViewModel chat = _chat(homeDio(), realtime);
    await chat.load();
    expect(realtime.subscribedConversations, contains(chatConversationId));
    chat.dispose();
    expect(realtime.subscribedConversations, isEmpty);
  });

  test('a message pushed to a thread not on screen bumps its row', () async {
    final RealtimeService realtime = _realtime();
    final ChatViewModel chat = _chat(homeDio(), realtime);
    await chat.load();
    final int before = chat.totalUnread;

    realtime.debugReceive('conversation:message', _incoming());
    await Future<void>.delayed(Duration.zero);

    expect(chat.conversations.first.lastMessageText, 'On my way now.');
    expect(chat.conversations.first.unreadCount, 2);
    expect(chat.totalUnread, before + 1);
    // Delivered twice, counted once.
    realtime.debugReceive('conversation:message', _incoming());
    await Future<void>.delayed(Duration.zero);
    expect(chat.totalUnread, before + 1);
    chat.dispose();
  });

  testWidgets('the open thread shows replies, typing and read receipts live', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeDio dio = homeDio();
    // Our message in the thread has not been read yet.
    final Map<String, dynamic> unreadThread = {
      ...messagesBody,
      'items': [messageItem(readAt: null), (messagesBody['items'] as List)[1]],
    };
    // Opened by tasker, so the first read goes through `with/:userId`.
    dio.stub('api/conversations/with/42/messages', unreadThread);
    dio.stub('api/conversations/$chatConversationId/messages', unreadThread);
    final RealtimeService realtime = _realtime();
    final ChatViewModel chat = _chat(dio, realtime);
    await tester.pumpWidget(
      ChangeNotifierProvider<ChatViewModel>.value(
        value: chat,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: const ChatScreen(),
        ),
      ),
    );
    chat.openWithTasker(_marcus);
    await _settle(tester);
    expect(realtime.subscribedConversations, contains(chatConversationId));

    // Marcus starts typing.
    realtime.debugReceive('conversation:typing', {
      'conversationId': chatConversationId,
      'userId': 42,
      'isTyping': true,
    });
    await tester.pump();
    await tester.pump();
    expect(chat.taskerTyping, isTrue);
    expect(find.byType(TypingBubble), findsOneWidget);

    // …and the reply replaces the bubble. Having the thread open, it is read.
    realtime.debugReceive('conversation:message', _incoming());
    await _settle(tester);
    expect(find.text('On my way now.'), findsOneWidget);
    expect(chat.taskerTyping, isFalse);
    expect(dio.postBodies['api/conversations/$chatConversationId/read'], {
      'throughMessageId': 'msg_900',
    });

    final ChatMessage ours = chat.messages.firstWhere((m) => m.isMine);
    expect(ours.isRead, isFalse);
    expect(find.byIcon(Icons.done_all_rounded), findsNothing);
    // A receipt from Marcus marks everything of ours read.
    realtime.debugReceive(
      'conversation:read',
      FakeRealtime.envelope({
        'conversationId': chatConversationId,
        'readerId': '42',
        'updated': 1,
        'readAt': '2026-09-05T10:06:00.000Z',
        'throughMessageId': null,
      }, eventId: 'evt-read'),
    );
    await tester.pump();
    await tester.pump();
    expect(chat.messages.where((m) => m.isMine).every((m) => m.isRead), isTrue);
    expect(find.byIcon(Icons.done_all_rounded), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 7));
  });

  test('typing is reported while composing, and stopped on send', () async {
    final FakeRealtime live = FakeRealtime();
    final FakeTransport transport = await live.connect();
    final ChatViewModel chat = _chat(homeDio(), live.service);
    await chat.load();
    chat.openWithTasker(_marcus);

    chat.onInputChanged('On');
    chat.onInputChanged('On my');
    expect(transport.emittedData('conversation:typing'), [
      {'conversationId': chatConversationId, 'isTyping': true},
    ]);

    chat.inputController.text = 'On my way';
    await chat.send();
    expect(transport.emittedData('conversation:typing').last, {
      'conversationId': chatConversationId,
      'isTyping': false,
    });
    chat.dispose();
    live.service.stop();
  });

  test(
    'presence says who is online, and when the rest were last seen',
    () async {
      final RealtimeService realtime = _realtime();
      final ChatViewModel chat = _chat(homeDio(), realtime);
      await chat.load();
      chat.openConversationId(chatConversationId, tasker: _marcus);
      expect(chat.taskerOnline, isFalse);

      realtime.debugReceive('presence:online', {
        'userId': '42',
        'status': 'online',
      });
      await Future<void>.delayed(Duration.zero);
      expect(chat.taskerOnline, isTrue);
      expect(chat.isOnline(chat.conversations.single), isTrue);

      realtime.debugReceive('presence:offline', {
        'userId': '42',
        'status': 'offline',
        'lastSeenAt': '2026-09-18T09:00:00.000Z',
      });
      await Future<void>.delayed(Duration.zero);
      expect(chat.taskerOnline, isFalse);
      expect(
        chat.taskerLastSeen,
        DateTime.parse('2026-09-18T09:00:00.000Z').toLocal(),
      );
      chat.dispose();
    },
  );

  test(
    'a tasker already online before the app started is not shown offline',
    () async {
      // No push will ever announce them, so the list response's own
      // `otherParty.lastSeenAt` / `isOnline` is what the app goes on.
      final FakeDio dio = homeDio();
      final Map<String, dynamic> item = Map<String, dynamic>.from(
        (conversationsBody['items'] as List).single as Map,
      );
      item['otherParty'] = {
        ...item['otherParty'] as Map,
        'lastSeenAt': '2026-09-18T08:59:30.000Z',
        'isOnline': true,
      };
      dio.stub('api/conversations', {
        ...conversationsBody,
        'items': [item],
      });

      final RealtimeService realtime = _realtime();
      final ChatViewModel chat = _chat(dio, realtime);
      await chat.load();
      chat.openConversationId(chatConversationId, tasker: _marcus);
      expect(chat.isOnline(chat.conversations.single), isTrue);
      expect(
        chat.taskerLastSeen,
        DateTime.parse('2026-09-18T08:59:30.000Z').toLocal(),
      );

      // A push is newer than the list: once one says offline, a later reload
      // of the list does not put them back online.
      realtime.debugReceive('presence:offline', {
        'userId': '42',
        'status': 'offline',
        'lastSeenAt': '2026-09-18T09:00:00.000Z',
      });
      await Future<void>.delayed(Duration.zero);
      await chat.refresh();
      expect(chat.isOnline(chat.conversations.single), isFalse);
      expect(
        chat.taskerLastSeen,
        DateTime.parse('2026-09-18T09:00:00.000Z').toLocal(),
      );
      chat.dispose();
    },
  );

  test('a stalled "typing" clears on its own', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final RealtimeService realtime = _realtime();
    final ChatViewModel chat = _chat(homeDio(), realtime);
    chat.openConversationId(chatConversationId, tasker: _marcus);
    realtime.debugReceive('conversation:typing', {
      'conversationId': chatConversationId,
      'userId': 42,
      'isTyping': true,
    });
    return Future<void>.delayed(Duration.zero).then((_) {
      expect(chat.taskerTyping, isTrue);
      chat.dispose();
    });
  });

  group('the unread sign on the Messages tab', () {
    test('shows what is waiting until the tab is opened', () async {
      final RealtimeService realtime = _realtime();
      final ChatViewModel chat = _chat(homeDio(), realtime);
      await chat.load();
      expect(chat.totalUnread, greaterThan(0));
      expect(chat.tabBadgeCount, chat.totalUnread);

      // Opening the tab clears it, even before every thread is read.
      chat.setMessagesTabOpen(true);
      expect(chat.tabBadgeCount, 0);

      // Leaving does not bring it back: those were seen.
      chat.setMessagesTabOpen(false);
      expect(chat.tabBadgeCount, 0);
      chat.dispose();
    });

    test('a message that arrives afterwards brings it back', () async {
      final RealtimeService realtime = _realtime();
      final ChatViewModel chat = _chat(homeDio(), realtime);
      await chat.load();
      chat.setMessagesTabOpen(true);
      chat.setMessagesTabOpen(false);
      expect(chat.tabBadgeCount, 0);

      realtime.debugReceive('conversation:message', _incoming());
      await Future<void>.delayed(Duration.zero);

      expect(chat.tabBadgeCount, 1);
      chat.dispose();
    });

    test('nothing shows while the customer is on the tab', () async {
      final RealtimeService realtime = _realtime();
      final ChatViewModel chat = _chat(homeDio(), realtime);
      await chat.load();
      chat.setMessagesTabOpen(true);

      realtime.debugReceive('conversation:message', _incoming());
      await Future<void>.delayed(Duration.zero);

      // They are looking at the list the message just landed in.
      expect(chat.tabBadgeCount, 0);
      chat.dispose();
    });
  });
}
