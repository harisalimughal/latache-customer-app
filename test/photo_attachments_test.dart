import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Home/view/booking_details_screen.dart';
import 'package:latache/Home/view/booking_schedule_screen.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Messages/model/chat_message.dart';
import 'package:latache/Messages/model/conversation.dart';
import 'package:latache/Messages/view/chat_screen.dart';
import 'package:latache/Messages/view_model/chat_view_model.dart';
import 'package:latache/Messages/widgets/chat_photo_widgets.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/core/session.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

/// A real 1×1 PNG, so thumbnails and bubbles can decode it.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

PickedPhoto _photo(String name) =>
    PickedPhoto(bytes: _png, filename: name, mimeType: 'image/jpeg');

const String _messages = 'api/conversations/$chatConversationId/messages';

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

/// Every upload answers with its own file; [failOn] lists which calls (1, 2,
/// …) fail instead. Returns a counter of calls made.
List<int> _stubUploads(FakeDio dio, {Set<int> failOn = const {}}) {
  final List<int> calls = [0];
  dio.postRoutes[UPLOADS_SINGLE] = (String url, dynamic data) {
    final int n = ++calls[0];
    if (failOn.contains(n)) {
      return FakeDio.notFound(UPLOADS_SINGLE, status: 503);
    }
    return {
      'success': true,
      'data': {
        'publicId': 'latache/uploads/p$n',
        'secureUrl': 'https://res.cloudinary.com/demo/image/upload/p$n.jpg',
        'resourceType': 'image',
        'bytes': 1234,
        'format': 'jpg',
      },
    };
  };
  return calls;
}

String _folderOf(FakeDio dio) =>
    (dio.postBodies[UPLOADS_SINGLE] as FormData).fields
        .firstWhere((f) => f.key == 'folder')
        .value;

/// A thread with a booking under way: messages, photos included, can only be
/// sent while the two have an active booking.
ChatViewModel _chatOn(FakeDio dio) => chatModel(dio)
  ..openConversation(
    const Conversation(
      id: chatConversationId,
      otherParty: ChatParticipant(id: '42', name: 'Marcus Jensen'),
      activeBooking: ChatBooking(id: '234', status: BookingStatus.confirmed),
    ),
  );

BookingViewModel _bookingOn(FakeDio dio) => BookingViewModel(
  tasker: _tasker,
  serviceName: 'Plumbing',
  initialLocation: _place,
  taskerApi: TaskerApiService(dio),
  bookingApi: BookingApiService(dio),
  uploads: UploadsService(dio),
);

/// A date and slot, which is what Continue needs besides the place.
void _schedule(BookingViewModel model) {
  model.setDate(DateTime.now().add(const Duration(days: 1)));
  model.setTimeSlot(
    const AvailabilitySlot(
      id: 'slot_1',
      startTime: '10:00',
      endTime: '12:00',
      startTimeLabel: '10:00 AM',
    ),
  );
}

Widget _host(Widget child, {required FakeDio dio, ChatViewModel? chat}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => homeModel(dio)..setLocation(_place),
        ),
        ChangeNotifierProvider(create: (_) => walletModel(dio)),
        ChangeNotifierProvider(create: (_) => profileModel(dio)),
        ChangeNotifierProvider<ChatViewModel>(
          create: (_) => chat ?? chatModel(dio),
        ),
        ChangeNotifierProvider<TaskerViewModel>(
          create: (_) => taskerModel(dio),
        ),
        ChangeNotifierProvider<SessionViewModel>(
          create: (_) => memberSession(dio),
        ),
      ],
      child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      home: child),
    );

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('UploadedFile', () {
    test('fills in what the upload answer left out, for both shapes', () {
      final UploadedFile file = UploadedFile.fromJson({
        'publicId': 'p1',
        'secureUrl': 'https://x/p1.webp',
      }).filledFrom(filename: 'sink.jpg', mimeType: 'image/jpeg', bytes: 2048);

      // Every field here is required by the message endpoint.
      expect(file.toConversationAttachment(), {
        'publicId': 'p1',
        'secureUrl': 'https://x/p1.webp',
        'resourceType': 'image',
        'bytes': 2048,
        'originalFileName': 'sink.jpg',
        'mimeType': 'image/jpeg',
      });
      // The booking endpoint's own names for the same file.
      expect(file.toBookingAttachment(), {
        'name': 'sink.jpg',
        'size': 2048,
        'type': 'image/jpeg',
        'publicId': 'p1',
        'secureUrl': 'https://x/p1.webp',
      });
    });

    test('what the upload did say wins over the guess', () {
      final UploadedFile file = UploadedFile.fromJson({
        'publicId': 'p1',
        'secureUrl': 'https://x/p1.webp',
        'bytes': 900,
        'mimeType': 'image/webp',
        'originalFileName': 'a.webp',
        'format': 'webp',
        'resourceType': 'image',
      }).filledFrom(filename: 'b.jpg', mimeType: 'image/jpeg', bytes: 5);

      expect(file.bytes, 900);
      expect(file.mimeType, 'image/webp');
      expect(file.originalFileName, 'a.webp');
      expect(file.toConversationAttachment()['format'], 'webp');
    });
  });

  group('sending photos in a chat', () {
    test('they upload to the chat folder, then go as the attachments', () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final ChatViewModel chat = _chatOn(dio);

      chat.addPhotos([_photo('a.jpg'), _photo('b.jpg')]);
      // A photo needs no caption to be sendable.
      expect(chat.canSend, isTrue);
      await chat.send();

      expect(dio.posts.where((url) => url == UPLOADS_SINGLE), hasLength(2));
      expect(_folderOf(dio), 'conversation-attachments');
      final Map body = dio.postBodies[_messages] as Map;
      // No caption, so no empty body sent alongside the photos.
      expect(body.containsKey('body'), isFalse);
      final List attachments = body['attachments'] as List;
      expect(attachments, hasLength(2));
      expect(attachments.first, containsPair('originalFileName', 'a.jpg'));
      expect(attachments.first, containsPair('mimeType', 'image/jpeg'));
      expect(attachments.first, containsPair('resourceType', 'image'));

      expect(chat.draftPhotos, isEmpty);
      final ChatMessage sent = chat.messages.last;
      expect(sent.status, MessageStatus.sent);
      // The local copies stay, so the bubble does not blink.
      expect(sent.imageCount, 2);
    });

    test('a caption travels as the message body', () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final ChatViewModel chat = _chatOn(dio);

      chat.addPhotos([_photo('a.jpg')]);
      chat.inputController.text = 'This is the leak';
      chat.onInputChanged('This is the leak');
      await chat.send();

      expect((dio.postBodies[_messages] as Map)['body'], 'This is the leak');
    });

    test('the bubble shows the photos the moment send is tapped', () async {
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 20);
      _stubUploads(dio);
      final ChatViewModel chat = _chatOn(dio);

      chat.addPhotos([_photo('a.jpg')]);
      final Future<void> sending = chat.send();

      expect(chat.messages.last.isPending, isTrue);
      expect(chat.messages.last.localImages, [_png]);
      await sending;
      expect(chat.messages.last.isPending, isFalse);
    });

    test('a failed photo marks it not sent; retry redoes only that one',
        () async {
      final FakeDio dio = homeDio();
      final List<int> calls = _stubUploads(dio, failOn: {2});
      final ChatViewModel chat = _chatOn(dio);

      chat.addPhotos([_photo('a.jpg'), _photo('b.jpg')]);
      await chat.send();

      expect(chat.messages.last.hasFailed, isTrue);
      expect(dio.posts, isNot(contains(_messages)));
      expect(calls.first, 2);

      await chat.retry(chat.messages.last);

      // The one that landed is not uploaded again.
      expect(calls.first, 3);
      expect(chat.messages.last.status, MessageStatus.sent);
      expect((dio.postBodies[_messages] as Map)['attachments'], hasLength(2));
    });

    test('no more than five photos to a message', () {
      final ChatViewModel chat = _chatOn(homeDio());
      chat.addPhotos([for (int i = 0; i < 7; i++) _photo('$i.jpg')]);

      expect(chat.draftPhotos, hasLength(ChatViewModel.maxPhotosPerMessage));
      expect(chat.photoSlotsLeft, 0);
    });

    test('photos picked in one thread do not follow into another', () {
      final ChatViewModel chat = _chatOn(homeDio());
      chat.addPhotos([_photo('a.jpg')]);

      chat.openWithTasker(const ChatParticipant(id: '43', name: 'Omar'));

      expect(chat.draftPhotos, isEmpty);
    });
  });

  group('the chat screen', () {
    testWidgets('photos go in a tray, then send as one message', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final ChatViewModel chat = _chatOn(dio);
      int? askedFor;
      await tester.pumpWidget(
        _host(
          ChatScreen(
            pickPhotos: (source, limit) async {
              askedFor = limit;
              return [_photo('a.jpg'), _photo('b.jpg')];
            },
          ),
          dio: dio,
          chat: chat,
        ),
      );
      await _settle(tester);

      await tester.tap(find.byTooltip('Send photos'));
      await tester.pumpAndSettle();
      expect(find.text('Send photos'), findsOneWidget);
      await tester.tap(find.text('Choose photos'));
      await _settle(tester);

      expect(askedFor, ChatViewModel.maxPhotosPerMessage);
      expect(find.byType(ChatPhotoTray), findsOneWidget);
      expect(find.textContaining('2 of 5 photos'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Under the sink');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await _settle(tester);

      expect(find.byType(ChatPhotoTray), findsNothing);
      expect(find.byType(MessagePhotos), findsOneWidget);
      expect(find.text('Under the sink'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a message that did not go says so, and a tap resends it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      _stubUploads(dio, failOn: {1});
      final ChatViewModel chat = _chatOn(dio);
      await tester.pumpWidget(
        _host(
          ChatScreen(pickPhotos: (_, _) async => [_photo('a.jpg')]),
          dio: dio,
          chat: chat,
        ),
      );
      await _settle(tester);

      await tester.tap(find.byTooltip('Send photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose photos'));
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await _settle(tester);

      // It used to look exactly like a sent one.
      expect(find.text('Not sent · Tap to retry'), findsOneWidget);

      await tester.tap(find.text('Not sent · Tap to retry'));
      await _settle(tester);

      expect(find.text('Not sent · Tap to retry'), findsNothing);
      expect(chat.messages.last.status, MessageStatus.sent);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a sent photo opens full screen; a file shows as a chip', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final ChatViewModel chat = _chatOn(dio);
      await tester.pumpWidget(
        _host(
          ChatScreen(pickPhotos: (_, _) async => [_photo('a.jpg')]),
          dio: dio,
          chat: chat,
        ),
      );
      await _settle(tester);

      // The thread's earlier messages carry a PDF: that is a chip to open,
      // not a broken photo.
      expect(find.byType(AttachmentChip), findsWidgets);

      await tester.tap(find.byTooltip('Send photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose photos'));
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await _settle(tester);

      await tester.tap(find.byType(MessagePhotos));
      await tester.pumpAndSettle();
      expect(find.byType(ChatPhotoViewer), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatPhotoViewer), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('photos of the job, in a booking', () {
    test('the request carries them in the endpoint\'s own shape', () {
      final BookingDraft draft = BookingDraft(
        tasker: _tasker,
        serviceName: 'Plumbing',
        date: DateTime(2026, 10, 1),
        timeSlot: '10:00 AM',
        address: 'Dubai Marina, Dubai',
        notes: 'The kitchen tap drips',
        photos: const [
          UploadedFile(
            secureUrl: 'https://x/p1.jpg',
            publicId: 'p1',
            bytes: 2048,
            originalFileName: 'sink.jpg',
            mimeType: 'image/jpeg',
            resourceType: 'image',
          ),
        ],
      );

      final Map<String, dynamic> json = BookingRequest.fromDraft(
        draft,
        serviceSlug: 'plumbing',
        paymentSource: PaymentSource.wallet,
      ).toJson();
      final Map details = json['bookingDetails'] as Map;

      expect(details['description'], 'The kitchen tap drips');
      expect(details['attachments'], [
        {
          'name': 'sink.jpg',
          'size': 2048,
          'type': 'image/jpeg',
          'publicId': 'p1',
          'secureUrl': 'https://x/p1.jpg',
        },
      ]);
    });

    test('they upload the moment they are added, to the booking folder',
        () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio);
      final BookingViewModel booking = _bookingOn(dio);

      booking.addTaskPhotos([_photo('a.jpg'), _photo('b.jpg')]);
      expect(booking.taskPhotos.every((p) => p.isUploading), isTrue);
      await pumpEventQueue();

      expect(booking.taskPhotos.every((p) => p.isReady), isTrue);
      expect(_folderOf(dio), 'booking-attachments');
    });

    test('a failed photo can be retried on its own', () async {
      final FakeDio dio = homeDio();
      final List<int> calls = _stubUploads(dio, failOn: {1});
      final BookingViewModel booking = _bookingOn(dio);

      booking.addTaskPhotos([_photo('a.jpg')]);
      await pumpEventQueue();
      expect(booking.taskPhotos.single.failed, isTrue);

      booking.retryTaskPhoto(booking.taskPhotos.single.id);
      await pumpEventQueue();

      expect(booking.taskPhotos.single.isReady, isTrue);
      expect(calls.first, 2);
    });

    test('Continue waits for photos still going up, and takes them along',
        () async {
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 30);
      _stubUploads(dio);
      final BookingViewModel booking = _bookingOn(dio);
      _schedule(booking);

      booking.addTaskPhotos([_photo('a.jpg')]);
      final BookingDraft? draft = await booking.continueToPayment();

      expect(draft, isNotNull);
      expect(draft!.photos, hasLength(1));
      expect(draft.photos.single.originalFileName, 'a.jpg');
    });

    test('a photo that did not upload stops Continue before pricing',
        () async {
      final FakeDio dio = homeDio();
      _stubUploads(dio, failOn: {1});
      final BookingViewModel booking = _bookingOn(dio);
      _schedule(booking);

      booking.addTaskPhotos([_photo('a.jpg')]);
      await pumpEventQueue();

      expect(await booking.continueToPayment(), isNull);
      expect(dio.posts, isNot(contains('api/bookings/quote')));
    });

    test('a photo removed mid-upload is not waited for, or sent', () async {
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 30);
      _stubUploads(dio);
      final BookingViewModel booking = _bookingOn(dio);
      _schedule(booking);

      booking.addTaskPhotos([_photo('a.jpg')]);
      booking.removeTaskPhoto(booking.taskPhotos.single.id);
      final BookingDraft? draft = await booking.continueToPayment();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(booking.taskPhotos, isEmpty);
      expect(draft?.photos, isEmpty);
    });

    testWidgets('the photos are on screen without scrolling, and the venue opens on tap', (
      tester,
    ) async {
      // A small phone: the page has to fit the venue, the description and the
      // photos without the customer scrolling to reach them.
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(
        _host(BookingDetailsScreen(model: _bookingOn(dio)), dio: dio),
      );
      await _settle(tester);

      final Rect add = tester.getRect(find.text('Add photos'));
      expect(add.center.dy, lessThan(740 - 30), reason: 'the add button starts on screen');
      expect(find.text('Venue address'), findsOneWidget);

      // Collapsed to a line, which still says there is an apartment / suite
      // to add; tapping opens the two fields.
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Apartment / Suite'), findsOneWidget);
      await tester.tap(find.text('Change'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.text('Apartment / Suite'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a tall phone both address fields are showing from the start', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(
        _host(BookingDetailsScreen(model: _bookingOn(dio)), dio: dio),
      );
      await _settle(tester);

      // Venue address, Apartment / Suite and the description.
      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.text('Venue address'), findsOneWidget);
      expect(find.text('Apartment / Suite'), findsOneWidget);
      expect(find.text('Add photos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Task Details step adds photos and shows them landing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      _stubUploads(dio);
      await tester.pumpWidget(
        _host(
          BookingDetailsScreen(
            model: _bookingOn(dio),
            pickPhotos: (_, _) async => [_photo('a.jpg')],
          ),
          dio: dio,
        ),
      );
      await _settle(tester);

      expect(find.text('Task Details'), findsOneWidget);
      expect(find.text('Optional · up to 5'), findsOneWidget);

      await tester.ensureVisible(find.text('Add photos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add photos'));
      await tester.pumpAndSettle();
      expect(find.text('Photos of the job'), findsOneWidget);
      await tester.tap(find.text('Choose photos'));
      await _settle(tester);

      expect(find.text('1 of 5'), findsOneWidget);
      // Uploaded: the tile carries its tick.
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(_folderOf(dio), 'booking-attachments');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
