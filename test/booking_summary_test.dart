import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/booking_summary_message.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/booking_confirmed_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/core/session.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/conversations_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

const Tasker _tasker = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Plumbing',
  photoUrl: '',
  rating: 4.8,
  jobsDone: 52,
  distanceKm: 2,
  hourlyRate: 45,
  serviceSlug: 'plumbing',
);

const UserLocation _place = UserLocation(
  label: 'Dubai Marina',
  address: 'Dubai Marina, Dubai',
  latitude: 25.08,
  longitude: 55.14,
);

/// Chat is kept per customer–tasker pair, so the summary is written to the
/// thread with the tasker — addressed by their id, which is what creates the
/// thread if they have never spoken.
const String _chat = 'api/conversations/with/42/messages';

BookingDraft _draft({
  ServiceUrgency urgency = ServiceUrgency.sameDay,
  String notes = 'The kitchen tap drips',
}) => BookingDraft(
  tasker: _tasker,
  serviceName: 'Plumbing',
  urgency: urgency,
  date: DateTime(2026, 9, 15),
  timeSlot: '10:00 AM',
  address: 'Dubai Marina, Dubai',
  notes: notes,
  startTime: '10:00',
  endTime: '12:00',
);

/// Uploads answer in turn; [failOn] lists which calls (1, 2, …) fail.
List<int> _stubUploads(FakeDio dio, {Set<int> failOn = const {}}) {
  final List<int> calls = [0];
  dio.postRoutes[UPLOADS_SINGLE] = (String url, dynamic data) {
    final int n = ++calls[0];
    if (failOn.contains(n)) return FakeDio.notFound(UPLOADS_SINGLE, status: 503);
    return {
      'success': true,
      'data': {
        'publicId': 'latache/uploads/p$n',
        'secureUrl': 'https://res.cloudinary.com/demo/image/upload/p$n.jpg',
        'resourceType': 'image',
        'bytes': 1234,
      },
    };
  };
  return calls;
}

/// A booking flow with a date, a slot, task details and one photo, priced
/// and with a way to pay picked — one tap from sending.
Future<BookingViewModel> _readyToSend(FakeDio dio) async {
  dio.postRoutes['api/bookings/quote'] = quoteBody;
  dio.postRoutes['api/bookings'] = createdBookingBody;
  final BookingViewModel booking = BookingViewModel(
    tasker: _tasker,
    serviceName: 'Plumbing',
    initialLocation: _place,
    taskerApi: TaskerApiService(dio),
    bookingApi: BookingApiService(dio),
    uploads: UploadsService(dio),
    conversations: ConversationsService(dio),
  );
  booking.setDate(DateTime.now().add(const Duration(days: 1)));
  booking.setTimeSlot(
    const AvailabilitySlot(
      id: 'slot_1',
      startTime: '10:00',
      endTime: '12:00',
      startTimeLabel: '10:00 AM',
    ),
  );
  booking.notesController.text = 'The kitchen tap drips';
  booking.addTaskPhotos([
    PickedPhoto(bytes: _png, filename: 'sink.jpg', mimeType: 'image/jpeg'),
  ]);
  await pumpEventQueue();
  expect(await booking.continueToPayment(), isNotNull);
  await booking.loadEstimate();
  return booking;
}

Widget _host(Widget child, {required FakeDio dio}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(create: (_) => homeModel(dio)),
    ChangeNotifierProvider<TaskerViewModel>(create: (_) => taskerModel(dio)),
    ChangeNotifierProvider(create: (_) => walletModel(dio)),
    ChangeNotifierProvider(create: (_) => profileModel(dio)),
    ChangeNotifierProvider<ChatViewModel>(create: (_) => chatModel(dio)),
    ChangeNotifierProvider<SessionViewModel>.value(value: memberSession(dio)),
  ],
  child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('BookingSummaryMessage', () {
    test('says what was asked for, when, where, for how much', () {
      final String text = BookingSummaryMessage.build(
        draft: _draft(),
        reference: '#TK-2026-0901',
        estimate: '\$115.80',
        payment: 'Latache Wallet',
        photosAttached: true,
      );

      expect(text, startsWith('New booking request · #TK-2026-0901'));
      expect(text, contains('Service: Plumbing'));
      expect(
        text,
        contains('When: Tuesday, 15 September 2026, 10:00 AM – 12:00 PM'),
      );
      expect(text, contains('Where: Dubai Marina, Dubai'));
      expect(text, contains('Urgency: ${ServiceUrgency.sameDay.label}'));
      expect(text, contains('Estimate: \$115.80'));
      expect(text, contains('Payment: Latache Wallet'));
      expect(text, contains('Task details:\nThe kitchen tap drips'));
      expect(text, endsWith('Photos of the job are attached.'));
    });

    test('leaves out what there is nothing to say about', () {
      final String text = BookingSummaryMessage.build(
        draft: _draft(urgency: ServiceUrgency.normal, notes: ''),
      );
      expect(text, isNot(contains('Urgency:')));
      expect(text, isNot(contains('Task details')));
      expect(text, isNot(contains('Estimate:')));
      expect(text, isNot(contains('Photos')));
    });

    test('photos that could not come along are said to be on the request', () {
      expect(
        BookingSummaryMessage.build(draft: _draft(), photosOnRequest: 2),
        endsWith('2 photos of the job are on the booking request.'),
      );
    });

    test('long task details give way to stay within the limit', () {
      final String text = BookingSummaryMessage.build(
        draft: _draft(notes: 'x' * 9000),
        estimate: '\$115.80',
        photosAttached: true,
      );
      expect(text.length, lessThanOrEqualTo(BookingSummaryMessage.maxLength));
      expect(text, contains('Service: Plumbing'));
      expect(text, contains('…'));
      expect(text, endsWith('Photos of the job are attached.'));
    });

    test('one booking always gets the same message id', () {
      expect(
        BookingSummaryMessage.clientMessageIdFor('901'),
        BookingSummaryMessage.clientMessageIdFor('901'),
      );
      expect(BookingSummaryMessage.clientMessageIdFor('901'), 'booking-summary-901');
    });
  });

  group('sending a request', () {
    test('posts the summary, with the photos, into the booking chat',
        () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final BookingViewModel booking = await _readyToSend(dio);

      final BookingConfirmation? sent = await booking.sendRequest();

      expect(sent, isNotNull);
      expect(sent!.detailsSentToChat, isTrue);
      final Map body = dio.postBodies[_chat] as Map;
      expect(body['clientMessageId'], 'booking-summary-901');
      expect(body['body'], contains('Service: Plumbing'));
      expect(body['body'], contains('The kitchen tap drips'));
      expect(body['body'], contains('Photos of the job are attached.'));
      expect(body['attachments'], hasLength(1));
      // Uploaded again into the chat's own folder, as the endpoint requires.
      expect(
        (dio.postBodies[UPLOADS_SINGLE] as FormData).fields
            .firstWhere((f) => f.key == 'folder')
            .value,
        'conversation-attachments',
      );
    });

    test('photos that will not upload to the chat do not stop the words',
        () async {
      final FakeDio dio = homeDio();
      // The first upload is the booking's photo; the second, its chat copy.
      _stubUploads(dio, failOn: {2});
      final BookingViewModel booking = await _readyToSend(dio);

      final BookingConfirmation? sent = await booking.sendRequest();

      expect(sent!.detailsSentToChat, isTrue);
      final Map body = dio.postBodies[_chat] as Map;
      expect(body.containsKey('attachments'), isFalse);
      expect(body['body'], contains('1 photo of the job is on the booking request.'));
    });

    test('a chat that will not take it does not fail the booking', () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final BookingViewModel booking = await _readyToSend(dio);
      dio.postRoutes['api/conversations/'] = FakeDio.notFound(_chat, status: 500);

      final BookingConfirmation? sent = await booking.sendRequest();

      // The request stands; only the note on the next screen is left off.
      expect(sent, isNotNull);
      expect(sent!.bookingId, '901');
      expect(sent.detailsSentToChat, isFalse);
    });
  });

  group('the confirmation screen', () {
    Future<void> open(WidgetTester tester, {required bool sent}) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final FakeDio dio = homeDio();
      dio.stub('api/bookings/901', createdBookingBody);
      await tester.pumpWidget(
        _host(
          BookingConfirmedScreen(
            confirmation: BookingConfirmation(
              taskId: '#TK-2026-0901',
              bookingId: '901',
              draft: _draft(),
              totalPaid: 115.80,
              detailsSentToChat: sent,
            ),
            bookingApi: BookingApiService(dio),
          ),
          dio: dio,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('says the details went to the tasker, when they did', (
      tester,
    ) async {
      await open(tester, sent: true);
      expect(
        find.text('Your booking details were sent to Marcus in chat.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('says nothing of the kind when they did not', (tester) async {
      await open(tester, sent: false);
      expect(find.textContaining('sent to Marcus in chat'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
