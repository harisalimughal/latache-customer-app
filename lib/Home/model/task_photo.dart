import 'package:flutter/foundation.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/services/uploads_service.dart';

/// A photo of the job the customer is adding to a booking request, and how
/// far its upload has got.
///
/// Photos go up the moment they are picked, rather than all at once when the
/// request is sent, so by the time the customer reaches payment they are
/// usually already there — and a failure shows on the one photo it happened
/// to, with its own retry, instead of failing the whole request.
@immutable
class TaskPhoto {
  const TaskPhoto({
    required this.id,
    required this.photo,
    this.uploaded,
    this.failed = false,
  });

  /// Local only — which tile this is while the list changes around it.
  final int id;

  /// The picked copy, which the tile draws.
  final PickedPhoto photo;

  /// Set once the upload lands; this is what the booking sends.
  final UploadedFile? uploaded;

  final bool failed;

  bool get isUploading => uploaded == null && !failed;
  bool get isReady => uploaded != null;

  TaskPhoto copyWith({UploadedFile? uploaded, bool? failed}) => TaskPhoto(
    id: id,
    photo: photo,
    uploaded: uploaded ?? this.uploaded,
    failed: failed ?? this.failed,
  );
}
