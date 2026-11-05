import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/saved_booking_draft.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/view_model/booking_view_model.dart';
import 'package:latache/core/booking_draft_store.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

const Tasker _tasker = Tasker(
  id: '42',
  name: 'Marcus Jensen',
  profession: 'Electrician',
  photoUrl: '',
  rating: 4.9,
  jobsDone: 234,
  distanceKm: 2.3,
  hourlyRate: 45,
  serviceSlug: 'electrician',
);

/// Photos the store asked Cloudinary to delete, by public id.
final List<String> _deleted = [];

BookingDraftStore _store([String userId = '20']) => BookingDraftStore(
  userId: () async => userId,
  deletePhoto: (photo) async => _deleted.add(photo.publicId),
);

UploadedFile _photo(String name) => UploadedFile(
  secureUrl: 'https://example.test/$name.jpg',
  publicId: 'latache/booking-attachments/customer/20/$name',
  bytes: 8,
  resourceType: 'image',
  originalFileName: '$name.jpg',
  mimeType: 'image/jpeg',
);

SavedBookingDraft _draftWith(List<UploadedFile> photos, {DateTime? savedAt}) =>
    SavedBookingDraft(
      tasker: _tasker,
      serviceName: 'Electrician',
      savedAt: savedAt ?? DateTime.now(),
      photos: photos,
    );

DateTime get _tomorrow =>
    DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));

BookingViewModel _booking(
  BookingDraftStore drafts, {
  SavedBookingDraft? resume,
  FakeDio? dio,
}) => BookingViewModel(
  tasker: _tasker,
  serviceName: 'Electrician',
  taskerApi: TaskerApiService(dio ?? homeDio()),
  uploads: UploadsService(dio ?? homeDio()),
  drafts: drafts,
  resume: resume,
  downloadPhoto: (url) async => Uint8List.fromList([1, 2, 3]),
);

/// Lets the fire-and-forget save on dispose reach storage.
Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _deleted.clear();
  });

  test('a draft is kept per account and read back whole', () async {
    final SavedBookingDraft draft = SavedBookingDraft(
      tasker: _tasker,
      serviceName: 'Electrician',
      savedAt: DateTime.now(),
      date: _tomorrow,
      slotId: '101',
      timeLabel: '9:00 AM',
      notes: 'Ceiling fan wobbles',
    );
    await _store().save(draft);

    final BookingDraftStore again = _store();
    await again.load();
    expect(again.draft!.tasker.name, 'Marcus Jensen');
    expect(again.draft!.date, _tomorrow);
    expect(again.draft!.slotId, '101');
    expect(again.draft!.notes, 'Ceiling fan wobbles');

    // Another account on the same phone does not see it.
    final BookingDraftStore other = _store('21');
    await other.load();
    expect(other.draft, isNull);

    await again.clear();
    await again.load();
    expect(again.draft, isNull);
  });

  test('an old draft is dropped instead of offered', () async {
    await _store().save(
      SavedBookingDraft(
        tasker: _tasker,
        serviceName: 'Electrician',
        savedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    );
    final BookingDraftStore store = _store();
    await store.load();
    expect(store.draft, isNull);
  });

  test('leaving a booking after choosing something saves it', () async {
    final BookingDraftStore drafts = _store();
    final BookingViewModel booking = _booking(drafts);
    await booking.loadSlots();
    booking.setTimeSlot(booking.slots.first);
    booking.notesController.text = 'Bring a ladder';
    booking.dispose();
    await _flush();

    await drafts.load();
    expect(drafts.draft!.slotId, '101');
    expect(drafts.draft!.timeLabel, isNotEmpty);
    expect(drafts.draft!.notes, 'Bring a ladder');
  });

  test('opening a booking and backing straight out saves nothing', () async {
    final BookingDraftStore drafts = _store();
    final BookingViewModel booking = _booking(drafts);
    // The calendar fills in a first free day on its own; that is not a choice.
    await booking.loadSlots();
    booking.dispose();
    await _flush();

    await drafts.load();
    expect(drafts.draft, isNull);
  });

  test(
    'a resumed draft picks its day and time again if still offered',
    () async {
      final BookingDraftStore drafts = _store();
      final BookingViewModel booking = _booking(
        drafts,
        resume: SavedBookingDraft(
          tasker: _tasker,
          serviceName: 'Electrician',
          savedAt: DateTime.now(),
          date: _tomorrow,
          slotId: '102',
          timeLabel: '11:00 AM',
          notes: 'Ceiling fan wobbles',
        ),
      );
      expect(booking.notesController.text, 'Ceiling fan wobbles');
      await booking.loadSlots();
      expect(booking.date, _tomorrow);
      expect(booking.slot?.id, '102');
      booking.dispose();
    },
  );

  test('a draft saved when urgency still existed reads back', () {
    final SavedBookingDraft? draft = SavedBookingDraft.read({
      'tasker': {'id': '42', 'name': 'Marcus Jensen'},
      'serviceName': 'Electrician',
      'savedAt': DateTime(2026, 11, 1).toIso8601String(),
      'urgency': 'emergency',
      'notes': 'Ceiling fan wobbles',
    });
    expect(draft?.serviceName, 'Electrician');
    expect(draft?.notes, 'Ceiling fan wobbles');
  });

  test('a resumed draft for a day gone by keeps the rest, not the day', () {
    final DateTime yesterday = DateUtils.dateOnly(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    final BookingViewModel booking = _booking(
      _store(),
      resume: SavedBookingDraft(
        tasker: _tasker,
        serviceName: 'Electrician',
        savedAt: DateTime.now(),
        date: yesterday,
        slotId: '101',
        notes: 'Ceiling fan wobbles',
      ),
    );
    expect(booking.date, isNull);
    expect(booking.timeSlot, isNull);
    expect(booking.notesController.text, 'Ceiling fan wobbles');
    booking.dispose();
  });

  group('photos', () {
    test('are kept with the draft and read back', () async {
      await _store().save(_draftWith([_photo('fan'), _photo('wire')]));
      final BookingDraftStore again = _store();
      await again.load();
      expect(again.draft!.photos.map((p) => p.publicId), [
        'latache/booking-attachments/customer/20/fan',
        'latache/booking-attachments/customer/20/wire',
      ]);
    });

    test('are deleted when the draft is discarded', () async {
      final BookingDraftStore store = _store();
      await store.save(_draftWith([_photo('fan'), _photo('wire')]));
      await store.clear();
      await _flush();
      expect(_deleted, [
        'latache/booking-attachments/customer/20/fan',
        'latache/booking-attachments/customer/20/wire',
      ]);
    });

    test('are kept when the booking was sent, which carries them', () async {
      final BookingDraftStore store = _store();
      await store.save(_draftWith([_photo('fan')]));
      await store.clear(keepPhotos: true);
      await _flush();
      expect(_deleted, isEmpty);
    });

    test(
      'a replaced draft loses only the photos the new one dropped',
      () async {
        final BookingDraftStore store = _store();
        await store.save(_draftWith([_photo('fan'), _photo('wire')]));
        await store.save(_draftWith([_photo('fan'), _photo('socket')]));
        await _flush();
        expect(_deleted, ['latache/booking-attachments/customer/20/wire']);
      },
    );

    test('an expired draft is deleted with its photos', () async {
      await _store().save(
        _draftWith([
          _photo('fan'),
        ], savedAt: DateTime.now().subtract(const Duration(days: 15))),
      );
      _deleted.clear();
      final BookingDraftStore store = _store();
      await store.load();
      await _flush();
      expect(store.draft, isNull);
      expect(_deleted, ['latache/booking-attachments/customer/20/fan']);
    });

    test('a photo added to a booking is saved with the draft', () async {
      final FakeDio dio = homeDio();
      dio.postRoutes['api/uploads/single'] = _photo('fan').toJson();
      final BookingDraftStore drafts = _store();
      final BookingViewModel booking = _booking(drafts, dio: dio);
      booking.addTaskPhotos([
        PickedPhoto(
          bytes: Uint8List.fromList([1, 2, 3]),
          filename: 'fan.jpg',
          mimeType: 'image/jpeg',
        ),
      ]);
      // Left while the photo is still going up: it is waited for.
      booking.dispose();
      await _flush();

      await drafts.load();
      expect(drafts.draft!.photos.single.publicId, _photo('fan').publicId);
    });

    test('a resumed draft brings its photos back, ready to send', () async {
      final BookingDraftStore drafts = _store();
      final BookingViewModel booking = _booking(
        drafts,
        resume: _draftWith([_photo('fan'), _photo('wire')]),
      );
      await _flush();
      expect(booking.taskPhotos, hasLength(2));
      expect(booking.taskPhotos.every((p) => p.isReady), isTrue);

      // Taking one out and leaving deletes it from the cloud.
      booking.removeTaskPhoto(booking.taskPhotos.last.id);
      await drafts.save(_draftWith([_photo('fan'), _photo('wire')]));
      _deleted.clear();
      booking.dispose();
      await _flush();
      expect(_deleted, ['latache/booking-attachments/customer/20/wire']);
      expect(drafts.draft!.photos.single.publicId, _photo('fan').publicId);
    });

    test('a photo that cannot be fetched again stays in the draft', () async {
      final BookingDraftStore drafts = _store();
      final BookingViewModel booking = BookingViewModel(
        tasker: _tasker,
        serviceName: 'Electrician',
        taskerApi: TaskerApiService(homeDio()),
        drafts: drafts,
        resume: _draftWith([_photo('fan')]),
        downloadPhoto: (url) async => throw Exception('offline'),
      );
      await drafts.save(_draftWith([_photo('fan')]));
      await _flush();
      expect(booking.taskPhotos, isEmpty);
      booking.dispose();
      await _flush();
      expect(_deleted, isEmpty);
      expect(drafts.draft!.photos.single.publicId, _photo('fan').publicId);
    });
  });
}
