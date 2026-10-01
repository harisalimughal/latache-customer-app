import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Profile/model/app_notification.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/Support/view/new_support_request_screen.dart';
import 'package:latache/Support/view/support_screen.dart';
import 'package:latache/Support/view/support_ticket_screen.dart';
import 'package:latache/Support/view_model/support_ticket_view_model.dart';
import 'package:latache/Support/view_model/support_view_model.dart';
import 'package:latache/core/notifications/notification_target.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/support_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/dispute_fixtures.dart';
import 'support/fake_dio.dart';
import 'support/fake_realtime.dart';

/// One ticket, as `GET /api/support/tickets/:id` answers it.
Map<String, dynamic> ticketBody({
  String id = '7',
  String status = 'open',
  String subject = 'Charged twice',
  int unread = 0,
  String agent = '',
  Map<String, dynamic>? feedback,
}) => {
  'id': id,
  'ticketId': 'TKT-000$id',
  'channel': 'ticket',
  'subject': subject,
  'category': 'payment',
  'priority': 'normal',
  'status': status,
  'assignedAgent': agent.isEmpty
      ? null
      : {'id': '3', 'name': agent, 'profilePicture': ''},
  'unreadCount': unread,
  'resolutionSummary': status == 'resolved' ? 'Refunded the extra charge.' : null,
  'lastMessageAt': '2026-09-20T10:00:00.000Z',
  'createdAt': '2026-09-20T09:00:00.000Z',
  'description': 'I was charged twice for booking 234.',
  'booking': null,
  'feedback': feedback,
};

Map<String, dynamic> messageBody({
  String id = 'm1',
  String role = 'customer',
  String name = 'Sarah Al-Mansouri',
  String body = 'I was charged twice for booking 234.',
  String clientMessageId = '',
  String? readAt,
}) => {
  'id': id,
  'clientMessageId': clientMessageId.isEmpty ? null : clientMessageId,
  'ticketId': 'TKT-0007',
  'sender': {'id': '12', 'name': name, 'role': role, 'profilePicture': ''},
  'body': body,
  'attachments': const [],
  'internalNote': false,
  'readAt': readAt,
  'createdAt': '2026-09-20T09:00:00.000Z',
};

Map<String, dynamic> page(List<Map<String, dynamic>> items) => {
  'page': 1,
  'limit': 50,
  'totalItems': items.length,
  'totalPages': 1,
  'items': items,
};

FakeDio _dio({String status = 'open'}) => FakeDio(
  routes: {
    'api/support/tickets': page([ticketBody(unread: 1)]),
    'api/support/tickets/7': ticketBody(status: status),
    'api/support/tickets/7/messages': page([messageBody()]),
    'api/disputes': disputesBody([disputeItem()]),
  },
  postRoutes: {'api/support/tickets/7/read': {'updated': 1}},
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('SupportViewModel', () {
    test('lists the requests and every dispute together', () async {
      final FakeDio dio = _dio();
      final SupportViewModel model = SupportViewModel(
        support: SupportService(dio),
        disputes: DisputesService(dio),
        realtime: RealtimeService.inert(),
      );
      await model.load();

      expect(model.tickets.single.subject, 'Charged twice');
      expect(model.tickets.single.reference, 'TKT-0007');
      expect(model.tickets.single.unreadCount, 1);
      expect(model.tickets.single.category, SupportCategory.payment);
      // Every dispute, not only one booking's.
      final call = dio.gets.firstWhere((g) => g.url == 'api/disputes');
      expect(call.query!.containsKey('bookingId'), isFalse);
      expect(model.disputes, hasLength(1));
      model.dispose();
    });
  });

  group('SupportTicketViewModel', () {
    test('an agent reply arrives live and is marked read', () async {
      final FakeDio dio = _dio();
      final RealtimeService realtime = RealtimeService.inert();
      final SupportTicketViewModel model = SupportTicketViewModel(
        ticketId: '7',
        support: SupportService(dio),
        realtime: realtime,
      )..init();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(realtime.subscribedSupportTickets, contains('7'));
      expect(model.messages, hasLength(1));

      final Map<String, dynamic> reply = {
        'id': 'm2',
        'ticketId': 7,
        'senderId': 3,
        'senderRole': 'admin',
        'clientMessageId': null,
        'body': 'We are refunding the second charge.',
        'attachments': const [],
        'internalNote': false,
        'readAt': null,
        'createdAt': '2026-09-20T10:00:00.000Z',
      };
      realtime.debugReceive(
        'support:message',
        FakeRealtime.envelope(reply, eventId: 'e1'),
      );
      // The same push twice is still one message.
      realtime.debugReceive(
        'support:message',
        FakeRealtime.envelope(reply, eventId: 'e2'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(model.messages, hasLength(2));
      expect(model.messages.last.fromSupport, isTrue);
      expect(dio.posts, contains('api/support/tickets/7/read'));

      model.dispose();
      expect(realtime.subscribedSupportTickets, isNot(contains('7')));
    });

    test('a status push re-reads the request', () async {
      final FakeDio dio = _dio();
      final RealtimeService realtime = RealtimeService.inert();
      final SupportTicketViewModel model = SupportTicketViewModel(
        ticketId: '7',
        support: SupportService(dio),
        realtime: realtime,
      )..init();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(model.canReply, isTrue);

      dio.stub('api/support/tickets/7', ticketBody(status: 'resolved'));
      realtime.debugReceive(
        'support:ticket_updated',
        FakeRealtime.envelope({'ticketId': 7, 'status': 'resolved'}, eventId: 'e3'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(model.ticket!.status, SupportStatus.resolved);
      expect(model.canReply, isFalse);
      model.dispose();
    });

    test('a reply is sent with an idempotency id and shown once', () async {
      final FakeDio dio = _dio();
      final RealtimeService realtime = RealtimeService.inert();
      dio.postRoutes['api/support/tickets/7/messages'] = (String url, dynamic data) {
        final Map body = data as Map;
        return messageBody(
          id: 'm9',
          body: body['body'] as String,
          clientMessageId: body['clientMessageId'] as String,
        );
      };
      final SupportTicketViewModel model = SupportTicketViewModel(
        ticketId: '7',
        support: SupportService(dio),
        realtime: realtime,
      )..init();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(await model.send('  Any update?  '), isTrue);
      final Map body = dio.postBodies['api/support/tickets/7/messages'] as Map;
      expect(body['body'], 'Any update?');
      expect((body['clientMessageId'] as String).length, inInclusiveRange(8, 80));
      expect(model.messages.where((m) => m.body == 'Any update?'), hasLength(1));
      expect(model.messages.last.pending, isFalse);
      model.dispose();
    });

    test('a finished request can be rated and reopened', () async {
      final FakeDio dio = _dio(status: 'resolved');
      dio.postRoutes['api/support/tickets/7/feedback'] = {'submitted': true, 'score': 5};
      dio.postRoutes['api/support/tickets/7/actions'] = ticketBody();
      final SupportTicketViewModel model = SupportTicketViewModel(
        ticketId: '7',
        support: SupportService(dio),
        realtime: RealtimeService.inert(),
      );
      await model.load();
      expect(model.ticket!.canRate, isTrue);

      await model.rate(5);
      expect(dio.postBodies['api/support/tickets/7/feedback'], {'score': 5});

      await model.reopen();
      expect(dio.postBodies['api/support/tickets/7/actions'], {'action': 'reopen'});
      expect(model.canReply, isTrue);
      model.dispose();
    });
  });

  test('support rooms are joined by numeric id and rejoined after a reconnect', () async {
    final FakeRealtime realtime = FakeRealtime();
    final FakeTransport transport = await realtime.connect();
    realtime.service.subscribeToSupportTicket('7');
    expect(transport.emittedData('support:subscribe'), [
      {'ticketId': 7},
    ]);
    transport.serverDrops();
    transport.serverConnects();
    expect(transport.emittedData('support:subscribe'), hasLength(2));
    realtime.service.unsubscribeFromSupportTicket('7');
    expect(transport.emittedData('support:unsubscribe'), [
      {'ticketId': 7},
    ]);
    realtime.service.stop();
  });

  test('an agent-reply notification opens that request', () {
    final AppNotification notification = AppNotification.fromJson({
      'id': 'n9',
      'category': 'system',
      'type': 'support_agent_reply',
      'title': 'TKT-0007 has a new support reply',
      'body': 'We are refunding the second charge.',
      'entityType': 'support_ticket',
      'entityId': '7',
      'metadata': const {},
      'isRead': false,
      'createdAt': '2026-09-20T10:00:00.000Z',
    });
    expect(NotificationTarget.of(notification), const SupportTarget('7'));
  });

  testWidgets('a request is sent from the form and opens its conversation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final FakeDio dio = _dio();
    dio.postRoutes['api/support/tickets'] = ticketBody();

    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        home: NewSupportRequestScreen(
          bookingId: '234',
          bookingLabel: 'Electrician · 12/09/2026',
          support: SupportService(dio),
          uploads: UploadsService(dio),
          realtime: RealtimeService.inert(),
        ),
      ),
    );
    await _settle(tester);

    // Opened from a booking, the category is already "A booking".
    expect(find.text('About your booking: Electrician · 12/09/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Charged twice');
    await tester.enterText(
      find.byType(TextField).at(1),
      'I was charged twice for booking 234.',
    );
    await tester.pump();
    await tester.tap(find.text('Send to support'));
    await _settle(tester);

    final Map body = dio.postBodies['api/support/tickets'] as Map;
    expect(body['category'], 'booking');
    expect(body['channel'], 'ticket');
    expect(body['subject'], 'Charged twice');
    expect(body['bookingId'], 234);
    expect(body['clientRequestId'], isNotEmpty);
    expect(find.byType(SupportTicketScreen), findsOneWidget);
    expect(find.text('I was charged twice for booking 234.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the hub shows requests and disputes, and a resolved one offers a rating', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final FakeDio dio = _dio(status: 'resolved');

    await tester.pumpWidget(
      MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      
        home: SupportScreen(
          support: SupportService(dio),
          disputes: DisputesService(dio),
          uploads: UploadsService(dio),
          realtime: RealtimeService.inert(),
        ),
      ),
    );
    await _settle(tester);
    expect(find.text('Charged twice'), findsOneWidget);
    expect(find.text('1 new'), findsOneWidget);
    expect(find.text('Your disputes'), findsOneWidget);

    await tester.tap(find.text('Charged twice'));
    await _settle(tester);
    expect(find.text('Refunded the extra charge.'), findsOneWidget);
    expect(find.text('How did support do?'), findsOneWidget);
    expect(find.text('Still need help? Reopen'), findsOneWidget);
    // Finished: no composer until it is reopened.
    expect(find.text('Write to support'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });
}
