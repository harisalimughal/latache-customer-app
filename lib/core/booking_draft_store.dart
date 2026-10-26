import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/saved_booking_draft.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The one booking the customer left unfinished, kept on this device.
///
/// The backend has no draft endpoint, so the draft lives in local storage,
/// keyed by account so a shared phone never offers one person's booking to
/// another. Signing out clears local storage, and the draft with it.
///
/// One draft at a time: starting another booking and leaving it replaces the
/// last, which is the one the customer most likely means to come back to.
///
/// The draft's photos are already on Cloudinary, so a draft that goes away —
/// discarded, expired, or replaced — takes its photos with it
/// (`DELETE /api/uploads`). A sent booking keeps them: it points at them.
class BookingDraftStore extends ChangeNotifier {
  BookingDraftStore({
    Future<String> Function()? userId,
    Future<void> Function(UploadedFile photo)? deletePhoto,
  }) : _userId = userId ?? _signedInUserId,
       _deletePhoto = deletePhoto ?? UploadsService(FlutterDio()).delete;

  static final BookingDraftStore shared = BookingDraftStore();

  final Future<String> Function() _userId;
  final Future<void> Function(UploadedFile photo) _deletePhoto;

  SavedBookingDraft? _draft;

  /// The draft to offer back, or null.
  SavedBookingDraft? get draft => _draft;

  static Future<String> _signedInUserId() async =>
      '${await SharedPrefs().getUserID() ?? ''}';

  static String _key(String userId) => 'booking_draft_$userId';

  Future<SavedBookingDraft?> _stored(SharedPreferences prefs, String userId) {
    final String? raw = prefs.getString(_key(userId));
    if (raw == null) return Future.value();
    try {
      return Future.value(SavedBookingDraft.read(jsonDecode(raw)));
    } catch (e) {
      log('unreadable draft: $e', name: 'BookingDraftStore');
      return Future.value();
    }
  }

  /// Reads the signed-in account's draft. An expired one is removed, photos
  /// and all, instead of offered.
  Future<void> load() async {
    final String userId = await _userId();
    SavedBookingDraft? found;
    if (userId.isNotEmpty) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      found = await _stored(prefs, userId);
      if (found != null && found.isExpired) {
        _deletePhotos(found.photos);
        found = null;
      }
      if (found == null) await prefs.remove(_key(userId));
    }
    _draft = found;
    notifyListeners();
  }

  /// Keeps [draft], replacing the one before. Photos the old draft had and
  /// this one does not — another booking's, or ones the customer took out —
  /// are deleted.
  Future<void> save(SavedBookingDraft draft) async {
    final String userId = await _userId();
    if (userId.isEmpty) return;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SavedBookingDraft? previous = _draft ?? await _stored(prefs, userId);
    _draft = draft;
    notifyListeners();
    await prefs.setString(_key(userId), jsonEncode(draft.toJson()));
    if (previous != null) {
      final Set<String> kept = {for (final p in draft.photos) p.publicId};
      _deletePhotos([
        for (final UploadedFile photo in previous.photos)
          if (!kept.contains(photo.publicId)) photo,
      ]);
    }
  }

  /// Drops the draft. Its photos are deleted too, unless [keepPhotos] — set
  /// when the booking was sent, which now carries them.
  Future<void> clear({bool keepPhotos = false}) async {
    final String userId = await _userId();
    if (userId.isEmpty) {
      _draft = null;
      notifyListeners();
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SavedBookingDraft? previous = _draft ?? await _stored(prefs, userId);
    _draft = null;
    notifyListeners();
    await prefs.remove(_key(userId));
    if (!keepPhotos && previous != null) _deletePhotos(previous.photos);
  }

  /// Best effort: a photo that cannot be deleted now is left on Cloudinary
  /// rather than holding the draft back.
  void _deletePhotos(List<UploadedFile> photos) {
    for (final UploadedFile photo in photos) {
      _deletePhoto(photo).catchError((Object e) {
        log('photo not deleted: $e', name: 'BookingDraftStore');
      });
    }
  }
}
