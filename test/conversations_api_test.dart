import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_text.dart';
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
    test('is keyed by the pair, and carries the job in play', () {
      final Conversation thread = ConversationPage.fromJson(
        conversationsBody,
      ).conversations.single;

      // The thread's identity is its own — the pair's — not a booking's.
      expect(thread.id, chatConversationId);
      expect(thread.exists, isTrue);
      expect(thread.threadKey, chatConversationId);
      // The booking a call would be about comes from the job in play.
      expect(thread.bookingId, '234');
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

    test('with no job in play it is still a thread, named by past jobs', () {
      final Conversation thread = Conversation.fromJson({
        ...conversationBody,
        'activeBooking': null,
        'bookingHistory': [chatBookingSummary(status: 'completed')],
      });
      expect(thread.isActive, isFalse);
      expect(thread.bookingId, isEmpty);
      expect(thread.profession, 'Ceiling Fan Installation');
      expect(thread.lastMessageText, isNotEmpty);
    });

    test('a thread nobody has written in has no id yet', () {
      final Conversation thread = Conversation.fromJson({
        ...conversationBody,
        'id': null,
        'lastMessage': null,
        'lastMessageAt': null,
      });
      expect(thread.exists, isFalse);
      // Kept under the tasker until the first message creates it.
      expect(thread.threadKey, 'with:42');
    });

    test('the job in play carries a proposal waiting on the customer', () {
      final Conversation thread = Conversation.fromJson({
        ...conversationBody,
        'activeBooking': chatBookingSummary(
          pendingProposal: {
            'id': 'prop-1',
            'proposedByRole': 'tasker',
            'proposedDate': '2026-12-20',
            'proposedTime': '14:00',
            'note': null,
            'createdAt': '2026-09-17T10:00:00.000Z',
          },
        ),
      });
      expect(thread.activeBooking!.pendingProposalId, 'prop-1');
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
        conversationId: chatConversationId,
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
      ).conversation(chatConversationId);

      expect(dio.gets.single.url, 'api/conversations/$chatConversationId');
      expect(thread.id, chatConversationId);
      expect(thread.lastMessageText, 'Thanks, I have the details.');
    });

    test('reads the thread with a tasker by their user id', () async {
      final FakeDio dio = homeDio();
      final ConversationsService service = ConversationsService(dio);

      final Conversation thread = await service.conversationWithUser('42');
      expect(dio.gets.last.url, 'api/conversations/with/42');
      expect(thread.taskerId, '42');

      await service.messagesWithUser('42');
      expect(dio.gets.last.url, 'api/conversations/with/42/messages');
    });

    test('writes to a tasker by their user id', () async {
      final FakeDio dio = homeDio();
      await ConversationsService(dio).sendToUser(
        '42',
        clientMessageId: 'local-2',
        body: 'Are you free on Friday?',
      );
      expect(dio.posts.single, 'api/conversations/with/42/messages');
      expect(dio.postBodies['api/conversations/with/42/messages'], {
        'clientMessageId': 'local-2',
        'body': 'Are you free on Friday?',
      });
    });

    test('pages a thread by cursor, as the docs recommend', () async {
      final FakeDio dio = homeDio();
      await ConversationsService(dio).messages(chatConversationId, cursor: 'abc');

      expect(
        dio.gets.single.url,
        'api/conversations/$chatConversationId/messages',
      );
      expect(dio.gets.single.query!['cursor'], 'abc');
      expect(dio.gets.single.query!['limit'], 50);
    });

    test('sends with the client id the caller minted', () async {
      final FakeDio dio = homeDio();
      final ChatMessage sent = await ConversationsService(dio).send(
        chatConversationId,
        clientMessageId: 'local-1',
        body: 'On my way',
      );

      expect(dio.posts.single, 'api/conversations/$chatConversationId/messages');
      expect(dio.postBodies['api/conversations/$chatConversationId/messages'], {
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
        ConversationsService(
          dio,
        ).send(chatConversationId, clientMessageId: 'x', body: '  '),
        throwsA(isA<ApiError>()),
      );
      expect(dio.posts, isEmpty);
    });

    test('marks a thread read through a message', () async {
      final FakeDio dio = homeDio();
      final int updated = await ConversationsService(
        dio,
      ).markRead(chatConversationId, throughMessageId: 'msg_002');

      expect(dio.posts.single, 'api/conversations/$chatConversationId/read');
      expect(dio.postBodies['api/conversations/$chatConversationId/read'], {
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
      expect(dio.postBodies['api/conversations/$chatConversationId/read'], {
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

      dio.postRoutes['api/conversations/$chatConversationId/messages'] =
          FakeDio.notFound('/api/conversations/x/messages', status: 500);

      model.inputController.text = 'Are you close?';
      await model.send();

      final ChatMessage failed = model.messages.last;
      expect(failed.hasFailed, isTrue);
      // What the user typed is not thrown away.
      expect(failed.body, 'Are you close?');

      // Retrying reuses the client id, so the backend sees one message.
      dio.postRoutes.remove('api/conversations/$chatConversationId/messages');
      await model.retry(failed);
      expect(model.messages.last.status, MessageStatus.sent);
      expect(
        dio.postBodies['api/conversations/$chatConversationId/messages']['clientMessageId'],
        failed.clientMessageId,
      );
    });

    test('opening by tasker seeds the header before the call lands', () async {
      final FakeDio dio = homeDio();
      final ChatViewModel model = chatModel(dio);

      model.openWithTasker(
        const ChatParticipant(id: '42', name: 'Marcus Jensen'),
      );

      // Painted immediately, before any network answer.
      expect(model.active!.name, 'Marcus Jensen');
      await model.loadThread();
      expect(
        dio.gets.map((g) => g.url),
        contains('api/conversations/with/42/messages'),
      );
      expect(model.messages, hasLength(2));
      // The page named the conversation, so the thread now has its id.
      expect(model.active!.id, chatConversationId);
      expect(model.active!.bookingId, '234');
    });

    test('with no active booking nothing is sent, and the reason is given', () async {
      for (final Map<String, dynamic>? booking in [
        null,
        chatBookingSummary(status: 'pending'),
        chatBookingSummary(status: 'completed'),
      ]) {
        final FakeDio dio = homeDio();
        dio.stub('api/conversations/with/99/messages', {
          ...messagesBody,
          'conversationId': null,
          'otherParty': {'id': '99', 'name': 'Priya Nair', 'role': 'tasker'},
          'activeBooking': booking,
          'totalItems': 0,
          'items': const [],
        });
        final ChatViewModel model = chatModel(dio);
        model.openWithTasker(const ChatParticipant(id: '99', name: 'Priya Nair'));
        await model.loadThread();

        expect(model.canMessage, isFalse, reason: '$booking');
        expect(model.messagingBlockedReason(appText), contains('Priya'));
        model.inputController.text = 'Hello?';
        model.onInputChanged('Hello?');
        expect(model.canSend, isFalse);
        await model.send();
        expect(dio.posts, isNot(contains('api/conversations/with/99/messages')));
      }
    });

    test('the first message to a tasker creates the conversation', () async {
      final FakeDio dio = homeDio();
      // Never spoken: the thread has no id and no messages.
      dio.stub('api/conversations/with/99/messages', {
        ...messagesBody,
        'conversationId': null,
        'otherParty': {'id': '99', 'name': 'Priya Nair', 'role': 'tasker'},
        // Just booked: never spoken, but a job is under way.
        'activeBooking': chatBookingSummary(id: '501'),
        'totalItems': 0,
        'items': const [],
      });
      dio.postRoutes['api/conversations/with/99/messages'] =
          (String url, dynamic data) => messageItem(
            id: 'msg_first',
            clientMessageId: (data as Map)['clientMessageId'] as String,
            body: 'Hi Priya, are you free on Friday?',
            conversationId: 'conv_new',
          );
      final ChatViewModel model = chatModel(dio);

      model.openWithTasker(const ChatParticipant(id: '99', name: 'Priya Nair'));
      await model.loadThread();
      expect(model.active!.exists, isFalse);

      model.inputController.text = 'Hi Priya, are you free on Friday?';
      await model.send();

      expect(dio.posts, contains('api/conversations/with/99/messages'));
      // The server made the row; the thread takes its id and keeps its message.
      expect(model.active!.id, 'conv_new');
      expect(model.messages.single.id, 'msg_first');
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
