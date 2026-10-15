import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';
import 'dart:math' as math;

import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/uploads_service.dart';

/// Disputes on the customer's bookings:
///
/// * `POST /api/bookings/:bookingId/disputes` — report a problem
/// * `GET /api/disputes` (optionally `?bookingId=`) and `GET /api/disputes/:id`
/// * `POST /api/disputes/:id/evidence` — answer a request for evidence
/// * `POST /api/disputes/:id/actions` — comment, withdraw, respond to a
///   proposed settlement, appeal
/// * `POST /api/disputes/:id/satisfaction` — rate how it was handled
class DisputesService {
  DisputesService(this._dio);

  final IDio _dio;

  Future<List<Dispute>> forBooking(String bookingId) =>
      _list({'bookingId': int.tryParse(bookingId) ?? bookingId}, 'forBooking');

  /// Every dispute the customer has opened, on any booking.
  Future<List<Dispute>> mine() => _list(const {}, 'mine');

  Future<List<Dispute>> _list(Map<String, dynamic> filter, String tag) async {
    dynamic result;
    try {
      result = await _dio.iGet(
        DISPUTES,
        queryParameters: {...filter, 'status': 'all', 'limit': 30},
      );
    } catch (e) {
      throw _failed(e, tag);
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return PagedResponse<Dispute>.fromJson(
      Map<String, dynamic>.from(result),
      Dispute.fromJson,
    ).items;
  }

  Future<Dispute> detail(String id) async {
    dynamic result;
    try {
      result = await _dio.iGet(disputeById(id));
    } catch (e) {
      throw _failed(e, 'detail');
    }
    return _read(result);
  }

  /// Opens a dispute. Returns its id; the full case is read with [detail].
  ///
  /// Carries an `Idempotency-Key`, so a retry on a bad connection returns the
  /// dispute already opened rather than failing as a duplicate.
  Future<String> open(
    String bookingId, {
    required DisputeCategory category,
    required String description,
    List<UploadedFile> photos = const [],
    String? idempotencyKey,
  }) async {
    dynamic result;
    try {
      result = await _dio.iPost(
        bookingDisputes(bookingId),
        data: {
          'category': category.apiValue,
          'description': description.trim(),
          if (photos.isNotEmpty)
            'attachments': [
              for (final UploadedFile photo in photos)
                {
                  'publicId': photo.publicId,
                  'secureUrl': photo.secureUrl,
                  'resourceType': photo.resourceType,
                  'originalFileName': photo.originalFileName,
                  'bytes': photo.bytes,
                  'mimeType': photo.mimeType,
                },
            ],
        },
        headers: {'Idempotency-Key': idempotencyKey ?? newRequestKey()},
      );
    } catch (e) {
      throw _failed(e, 'open');
    }
    final String id = result is Map ? asText(result['id']) : '';
    if (id.isEmpty) {
      throw ApiError(message: appText.uiProblemNotReported);
    }
    return id;
  }

  Future<Dispute> addEvidence(String id, List<UploadedFile> files) async =>
      _post(disputeEvidence(id), 'addEvidence', {
        'evidence': [
          for (final UploadedFile file in files)
            {
              'name': file.originalFileName.isEmpty
                  ? 'Photo'
                  : file.originalFileName,
              'publicId': file.publicId,
              'secureUrl': file.secureUrl,
              'resourceType': file.resourceType,
              'bytes': file.bytes,
              'mimeType': file.mimeType,
            },
        ],
      });

  Future<Dispute> comment(String id, String message) =>
      _action(id, 'comment', message: message);

  Future<Dispute> withdraw(String id) => _action(id, 'withdraw');

  Future<Dispute> respondToProposal(
    String id, {
    required String resolutionId,
    required bool accept,
    String message = '',
  }) => _action(
    id,
    accept ? 'accept_proposal' : 'reject_proposal',
    resolutionId: resolutionId,
    message: message,
  );

  Future<Dispute> appeal(String id, String message) =>
      _action(id, 'appeal', message: message);

  Future<void> rate(
    String id, {
    required int rating,
    String comment = '',
  }) async {
    try {
      await _dio.iPost(
        disputeSatisfaction(id),
        data: {
          'rating': rating,
          if (comment.trim().isNotEmpty) 'comment': comment.trim(),
        },
      );
    } catch (e) {
      throw _failed(e, 'rate');
    }
  }

  Future<Dispute> _action(
    String id,
    String action, {
    String? resolutionId,
    String message = '',
  }) => _post(disputeActions(id), action, {
    'action': action,
    'resolutionId': ?resolutionId,
    if (message.trim().isNotEmpty) 'message': message.trim(),
  });

  Future<Dispute> _post(
    String url,
    String tag,
    Map<String, dynamic> data,
  ) async {
    dynamic result;
    try {
      result = await _dio.iPost(url, data: data);
    } catch (e) {
      throw _failed(e, tag);
    }
    return _read(result);
  }

  Dispute _read(Object? result) {
    if (result is! Map || asText(result['id']).isEmpty) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Dispute.fromJson(Map<String, dynamic>.from(result));
  }

  static String newRequestKey() {
    final int now = DateTime.now().microsecondsSinceEpoch;
    final int noise = math.Random().nextInt(1 << 32);
    return 'dispute-$now-${noise.toRadixString(16)}';
  }

  ApiError _failed(Object e, String tag) {
    final ApiError error = ApiError.from(e);
    log(
      'failed....${error.statusCode} ${error.displayMessage}',
      name: '$tag | catch | DisputesService',
    );
    return error;
  }
}
