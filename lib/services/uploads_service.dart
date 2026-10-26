import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// Where on Cloudinary an upload is filed. The backend checks the folder
/// against the account's role, so a customer may only use the customer ones.
enum UploadFolder {
  customerProfiles('customer-profiles'),

  /// Photos of the job, sent with a booking request.
  bookingAttachments('booking-attachments'),

  /// Photos sent in a chat.
  conversationAttachments('conversation-attachments'),

  /// Screenshots and photos sent to Latache support.
  supportAttachments('support-attachments');

  const UploadFolder(this.value);

  /// What the endpoint's `folder` field takes.
  final String value;
}

/// A file the backend has put on Cloudinary.
@immutable
class UploadedFile {
  const UploadedFile({
    required this.secureUrl,
    this.publicId = '',
    this.bytes = 0,
    this.resourceType = '',
    this.format = '',
    this.originalFileName = '',
    this.mimeType = '',
  });

  /// The https URL — what `PATCH /api/auth/me` takes as `profilePicture`.
  final String secureUrl;
  final String publicId;
  final int bytes;

  /// `image` or `raw`, as Cloudinary files it.
  final String resourceType;

  /// `webp`, `jpg` — what Cloudinary stored it as.
  final String format;
  final String originalFileName;
  final String mimeType;

  bool get isImage => resourceType == 'image' || mimeType.startsWith('image/');

  factory UploadedFile.fromJson(Map<String, dynamic> json) => UploadedFile(
    secureUrl: asText(json['secureUrl']),
    publicId: asText(json['publicId']),
    bytes: asInt(json['bytes']),
    resourceType: asText(json['resourceType']),
    format: asText(json['format']),
    originalFileName: asText(json['originalFileName']),
    mimeType: asText(json['mimeType']),
  );

  /// The same file with any detail the upload answer left out taken from what
  /// was sent. Both attachment shapes below require every one of these, so a
  /// terse answer must not become a rejected message or booking.
  UploadedFile filledFrom({
    required String filename,
    required String mimeType,
    required int bytes,
  }) => UploadedFile(
    secureUrl: secureUrl,
    publicId: publicId,
    bytes: this.bytes > 0 ? this.bytes : bytes,
    resourceType: resourceType.isNotEmpty
        ? resourceType
        : (mimeType.startsWith('image/') ? 'image' : 'raw'),
    format: format,
    originalFileName: originalFileName.isNotEmpty ? originalFileName : filename,
    mimeType: this.mimeType.isNotEmpty ? this.mimeType : mimeType,
  );

  /// Everything [UploadedFile.fromJson] reads back, for keeping a reference to
  /// an upload on the device (an unfinished booking's photos).
  Map<String, dynamic> toJson() => {
    'secureUrl': secureUrl,
    'publicId': publicId,
    'bytes': bytes,
    'resourceType': resourceType,
    'format': format,
    'originalFileName': originalFileName,
    'mimeType': mimeType,
  };

  /// One entry of `attachments` on `POST /api/conversations/:bookingId/messages`
  /// (`ConversationAttachmentDto`).
  Map<String, dynamic> toConversationAttachment() => {
    'publicId': publicId,
    'secureUrl': secureUrl,
    'resourceType': resourceType,
    'bytes': bytes,
    'originalFileName': originalFileName,
    'mimeType': mimeType,
    if (format.isNotEmpty) 'format': format,
  };

  /// One entry of `attachments` on `POST /api/support/tickets` and
  /// `POST /api/support/tickets/:id/messages` (`SupportAttachmentDto`). That
  /// DTO rejects any field it does not know (`format`), an empty name, zero
  /// bytes and a type other than these, so each optional field is sent only
  /// when it will pass.
  Map<String, dynamic> toSupportAttachment() => {
    'publicId': publicId,
    'secureUrl': secureUrl,
    if (resourceType.isNotEmpty) 'resourceType': resourceType,
    if (originalFileName.isNotEmpty)
      'originalFileName': originalFileName.length > 255
          ? originalFileName.substring(0, 255)
          : originalFileName,
    if (_supportMimeTypes.contains(mimeType)) 'mimeType': mimeType,
    if (bytes > 0) 'bytes': bytes,
  };

  static const Set<String> _supportMimeTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
    'application/pdf',
  };

  /// One entry of `bookingDetails.attachments` on `POST /api/bookings`
  /// (`FileMetadataDto`) — the same file under that endpoint's own names.
  Map<String, dynamic> toBookingAttachment() => {
    'name': originalFileName,
    'size': bytes,
    'type': mimeType,
    'publicId': publicId,
    'secureUrl': secureUrl,
  };
}

/// `POST /api/uploads/single` — one file up to Cloudinary, through the API.
///
/// The API also offers a signed direct-to-Cloudinary route, which its own
/// documentation prefers for full-size phone photos: this route passes the
/// file through the server, and a serverless host caps the size of that. The
/// app stays on this simpler route by sending small files only — a profile
/// photo is shrunk on the device before it gets here (see
/// [ProfileViewModel.changePhoto]), to a few hundred kilobytes at most.
class UploadsService {
  UploadsService(this._dio);

  final IDio _dio;

  Future<UploadedFile> uploadSingle({
    required List<int> bytes,
    required String filename,
    required String mimeType,
    required UploadFolder folder,
  }) async {
    if (bytes.isEmpty) {
      throw ApiError(message: appText.errFileEmpty);
    }

    final List<String> type = mimeType.split('/');
    final FormData form = FormData.fromMap({
      'folder': folder.value,
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        // Sent explicitly: the backend checks the MIME type against what the
        // folder allows, and a part with none is refused as the wrong kind.
        contentType: type.length == 2 ? DioMediaType(type[0], type[1]) : null,
      ),
    });

    dynamic result;
    try {
      result = await _dio.iPost(UPLOADS_SINGLE, data: form);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'uploadSingle | catch | UploadsService',
      );
      throw ApiError(
        statusCode: error.statusCode,
        message: switch (error.statusCode) {
          // The server's own wording for these is written for developers
          // ("MIME type is not allowed for the selected folder").
          413 => appText.errPhotoTooLarge,
          415 => appText.errFileTypeUnsupported,
          _ =>
            error.displayMessage.isEmpty
                ? appText.errPhotoNotUploadedDot
                : error.displayMessage,
        },
      );
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    final Map<String, dynamic> body = Map<String, dynamic>.from(result);
    final Object? data = body['data'];
    final UploadedFile file = UploadedFile.fromJson(
      data is Map ? Map<String, dynamic>.from(data) : body,
    ).filledFrom(filename: filename, mimeType: mimeType, bytes: bytes.length);
    // A 2xx with no URL is a failure — there is nothing to point the profile
    // at, and saving an empty picture would clear the one the account has.
    if (file.secureUrl.isEmpty) {
      throw ApiError(message: appText.errPhotoNotUploadedDot);
    }
    return file;
  }

  /// `DELETE /api/uploads`: removes one of the account's own uploads, by
  /// its Cloudinary public id (never the URL).
  Future<void> delete(UploadedFile file) async {
    if (file.publicId.isEmpty) return;
    try {
      await _dio.iDelete(
        UPLOADS,
        data: {
          'publicId': file.publicId,
          'resourceType': file.resourceType.isEmpty
              ? 'image'
              : file.resourceType,
        },
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'delete | catch | UploadsService',
      );
      rethrow;
    }
  }
}
