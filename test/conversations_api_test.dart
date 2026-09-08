import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

void main() {
  // `openConversation` defers its fetch to after the frame, which needs a
  // binding even in a plain `test()`.
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Conversation', () {
    test('is keyed by booking, and reads its parts', () {
      final Conversation thread = ConversationPage.fromJson(
        conversationsBody,
      ).conversations.single;

      expect(thread.bookingId, '234');
      // The thread's identity is the booking's.
      expect(thread.id, '234');
      expect(thread.name, 'Marcus Jensen');
      expect(thread.taskerId, '42');
      expect(thread.profession, 'Ceiling Fan Installation');
      expect(thread.otherParty.fullPhoneNumber, '+971500000000');
      expect(thread.otherParty.hasPhone, isTrue);
      expect(thread.bookingStatus, BookingStatus.confirmed);
      expect(thread.isActive, isTrue);
      expect(thread.unreadCount, 1);
      expect(thread.hasUnread, isTrue);
      expect(thread.lastMessageText, 'I will be there at 10 AM tomorrow.');
      // The last message is kept whole, so the row knows whose it was.
      expect(thread.lastMessage!.isMine, isFalse);
    });

    test('a finished booking keeps its history but is no longer active', () {
      final Conversation thread = Conversation.fromJson({
        ...conversationBody,
        'bookingStatus': 'completed',
      });
      expect(thread.isActive, isFalse);
      expect(thread.lastMessageText, isNotEmpty);
    });
  });

  group('ChatMessage', () {
    test('parses a message and its attachment', () {
      final MessagePage page = MessagePage.fromJson(messagesBody);
      final ChatMessage mine = page.messages.first;

      expect(mine.id, 'msg_001');
      expect(mine.clientMessageId, '01JCHAT9A4R7X2K6M8Q5T3V1Z0');
      expect(mine.isMine, isTrue);
      expect(mine.body, 'Hello, just confirming the parking details.');
      expect(mine.isRead, isTrue);
      expect(mine.hasAttachments, isTrue);
      expect(mine.attachments.single.fileName, 'booking-details.pdf');
      expect(mine.attachments.single.sizeLabel, '240 KB');
      expect(mine.status, MessageStatus.sent);

      expect(page.messages.last.isMine, isFalse);
      expect(page.otherParty.name, 'Marcus Jensen');
      expect(page.canLoadMore, isFalse);
    });

    test('a pending bubble carries its client id as its key', () {
      final ChatMessage pending = ChatMessage.pending(
        clientMessageId: 'local-1',
        bookingId: '234',
        body: 'On my way',
      );

      expect(pending.id, 'local-1');
      expect(pending.isMine, isTrue);
      expect(pending.isPending, isTrue);
      expect(pending.copyWith(status: MessageStatus.failed).hasFailed, isTrue);
    });
  });

  group('ConversationsService', () {
    test('lists conversations, and searches', () async {
      final FakeDio dio = homeDio();
      final ConversationsService service = ConversationsService(dio);

      await service.conversations();
      expect(dio.gets.single.url, CONVERSATIONS);
      expect(dio.gets.single.query, {'page': 1, 'limit': 30});

      await service.conversations(search: 'marcus');
      expect(dio.gets.last.query!['search'], 'marcus');
    });

    test('reads the badge count', () async {
      final FakeDio dio = homeDio();
      expect(await ConversationsService(dio).unreadCount(), 3);
      expect(dio.gets.single.url, CONVERSATIONS_UNREAD_COUNT);
    });

    test('reads one thread header', () async {
      final FakeDio dio = homeDio();
      final Conversation thread = await ConversationsService(
        dio,
      ).conversation('234');

      expect(dio.gets.single.url, 'api/conversations/234');
      expect(thread.bookingId, '234');
      expect(thread.lastMessageText, 'Thanks, I have the details.');
    });

    test('pages a thread by cursor, as the docs recommend', () async {
      final FakeDio dio = homeDio();
      await ConversationsService(dio).messages('234', cursor: 'abc');

      expect(dio.gets.single.url, 'api/conversations/234/messages');
      expect(dio.gets.single.query!['cursor'], 'abc');
      expect(dio.gets.single.query!['limit'], 50);
    });

    test('sends with the client id the caller minted', () async {
      final FakeDio dio = homeDio();
      final ChatMessage sent = await ConversationsService(dio).send(
        '234',
        clientMessageId: 'local-1',
        body: 'On my way',
      );

      expect(dio.posts.single, 'api/conversations/234/messages');
      expect(dio.postBodies['api/conversations/234/messages'], {
        'clientMessageId': 'local-1',
        'body': 'On my way',
      });
      // The server echoes the client id back, which is what the optimistic
      // bubble is matched on.
      expect(sent.clientMessageId, 'local-1');
      expect(sent.body, 'On my way');
    });

    test('refuses an empty message before it reaches the network', () async {
      final FakeDio dio = homeDio();
      await expectLater(
        ConversationsService(dio).send('234', clientMessageId: 'x', body: '  '),
        throwsA(isA<ApiError>()),
      );
      expect(dio.posts, isEmpty);
    });

    test('marks a thread read through a message', () async {
      final FakeDio dio = homeDio();
      final int updated = await ConversationsService(
        dio,
      ).markRead('234', throughMessageId: 'msg_002');

      expect(dio.posts.single, 'api/conversations/234/read');
      expect(dio.postBodies['api/conversations/234/read'], {
        'throughMessageId': 'msg_002',
      });
      expect(updated, 1);
    });

    test('client ids are unique per message', () {
      expect(
        ConversationsService.newClientMessageId(),
        isNot(ConversationsService.newClientMessageId()),
      );
    });
  });

  group('ChatViewModel', () {
    test('loads the list and the backend\'s unread total', () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);
      await model.load();

      expect(model.conversations, hasLength(1));
      // The backend's number, not a sum of the rows on screen.
      expect(model.totalUnread, 3);
      expect(dio.gets.map((g) => g.url), contains(CONVERSATIONS_UNREAD_COUNT));
    });

    test('opening a thread loads it and marks it read', () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);
      await model.load();

      model.openConversation(model.conversations.first);
      await model.loadThread();

      expect(model.messages, hasLength(2));
      // Read through the newest message from the other party — never one of
      // ours, and never an optimistic bubble with no server id.
      expect(dio.postBodies['api/conversations/234/read'], {
        'throughMessageId': 'msg_002',
      });
      // The header is taken from the messages page, which repeats it.
      expect(model.active!.otherParty.name, 'Marcus Jensen');
    });

    test('sending is optimistic and the server\'s message replaces it',
        () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);
      await model.load();
      model.openConversation(model.conversations.first);
      await model.loadThread();

      final int before = model.messages.length;
      model.inputController.text = 'See you at 10!';
      await model.send();

      // One new bubble, not two — the echoed client id matched them up.
      expect(model.messages, hasLength(before + 1));
      final ChatMessage sent = model.messages.last;
      expect(sent.body, 'See you at 10!');
      expect(sent.status, MessageStatus.sent);
      expect(sent.id, 'msg_003');
      // The list row follows the thread, so the preview is never stale.
      expect(model.conversations.first.lastMessageText, 'See you at 10!');
    });

    test('a failed send keeps the bubble, marked failed, and retries it',
        () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);
      await model.load();
      model.openConversation(model.conversations.first);
      await model.loadThread();

      dio.postRoutes['api/conversations/234/messages'] =
          FakeDio.notFound('/api/conversations/234/messages', status: 500);

      model.inputController.text = 'Are you close?';
      await model.send();

      final ChatMessage failed = model.messages.last;
      expect(failed.hasFailed, isTrue);
      // What the user typed is not thrown away.
      expect(failed.body, 'Are you close?');

      // Retrying reuses the client id, so the backend sees one message.
      dio.postRoutes.remove('api/conversations/234/messages');
      await model.retry(failed);
      expect(model.messages.last.status, MessageStatus.sent);
      expect(
        dio.postBodies['api/conversations/234/messages']['clientMessageId'],
        failed.clientMessageId,
      );
    });

    test('opening by booking seeds the header before the call lands', () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);

      model.openForBooking(
        '234',
        seed: Conversation.forBooking(
          bookingId: '234',
          otherParty: const ChatParticipant(id: '42', name: 'Marcus Jensen'),
        ),
      );

      // Painted immediately, before any network answer.
      expect(model.active!.name, 'Marcus Jensen');
      await model.loadThread();
      expect(model.messages, hasLength(2));
    });

    test('search re-queries rather than filtering what is loaded', () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);
      await model.load();

      await model.setSearch('marcus');
      expect(
        dio.gets.lastWhere((g) => g.url == CONVERSATIONS).query!['search'],
        'marcus',
      );
    });

    test('a failed list is reported, and leaves nothing stale', () async {
      final FakeDio dio = homeDio();
      dio.stub(
        'api/conversations',
        FakeDio.notFound('/api/conversations', status: 500),
      );
      final ChatViewModel model = chatModel(dio);
      await model.load();

      expect(model.conversations, isEmpty);
    });

    test('presence is not claimed, because nothing reports it', () async {
      final ChatViewModel model = chatModel(homeDio());
      expect(model.taskerOnline, isFalse);
      expect(model.taskerTyping, isFalse);
    });
  });
}
