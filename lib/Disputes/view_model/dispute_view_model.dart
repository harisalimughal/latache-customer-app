import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/uploads_service.dart';

enum DisputeAction { comment, withdraw, accept, reject, appeal, evidence, rate }

/// Backs one dispute's screen. Every action answers with the dispute as it
/// now stands, which replaces what is shown.
class DisputeViewModel extends ChangeNotifier {
  DisputeViewModel({
    required this.disputeId,
    DisputesService? disputes,
    UploadsService? uploads,
  }) : _api = disputes ?? DisputesService(FlutterDio()),
       _uploads = uploads ?? UploadsService(FlutterDio());

  final String disputeId;
  final DisputesService _api;
  final UploadsService _uploads;

  /// Where failures and confirmations are shown.
  void Function(String message, {bool error})? onMessage;

  Dispute? _dispute;
  Dispute? get dispute => _dispute;

  bool _loading = true;
  bool get loading => _loading && _dispute == null;

  String _loadError = '';
  String get loadError => _loadError;

  DisputeAction? _busy;
  bool isBusy(DisputeAction action) => _busy == action;
  bool get busy => _busy != null;

  bool _disposed = false;

  Future<void> load() async {
    _loading = true;
    _loadError = '';
    _notify();
    try {
      _dispute = await _api.detail(disputeId);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      if (_dispute == null) {
        _loadError = error.displayMessage.isEmpty
            ? appText.errDisputeNotLoaded
            : error.displayMessage;
      }
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<bool> _run(
    DisputeAction action,
    Future<void> Function() body, {
    required String fallback,
    String? success,
  }) async {
    if (_busy != null) return false;
    _busy = action;
    _notify();
    try {
      await body();
      if (success != null) onMessage?.call(success);
      return true;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        '${error.statusCode} ${error.displayMessage}',
        name: 'DisputeViewModel',
      );
      onMessage?.call(
        error.displayMessage.isEmpty ? fallback : error.displayMessage,
        error: true,
      );
      return false;
    } finally {
      _busy = null;
      _notify();
    }
  }

  Future<bool> comment(String message) {
    if (message.trim().isEmpty) return Future.value(false);
    return _run(
      DisputeAction.comment,
      () async => _dispute = await _api.comment(disputeId, message),
      fallback: appText.errCouldNotSendComment,
    );
  }

  Future<bool> withdraw() => _run(
    DisputeAction.withdraw,
    () async => _dispute = await _api.withdraw(disputeId),
    fallback: appText.errCouldNotWithdrawDispute,
    success: appText.okDisputeWithdrawn,
  );

  Future<bool> respondToProposal({required bool accept}) {
    final DisputeOutcome? proposal = _dispute?.proposal;
    if (proposal == null) return Future.value(false);
    return _run(
      accept ? DisputeAction.accept : DisputeAction.reject,
      () async => _dispute = await _api.respondToProposal(
        disputeId,
        resolutionId: proposal.id,
        accept: accept,
      ),
      fallback: appText.errCouldNotSendAnswer,
      success: accept
          ? appText.okResolutionAccepted
          : appText.okResolutionDeclined,
    );
  }

  Future<bool> appeal(String message) => _run(
    DisputeAction.appeal,
    () async => _dispute = await _api.appeal(disputeId, message),
    fallback: appText.errCouldNotSendAppeal,
    success: appText.okAppealSent,
  );

  /// Uploads [photos] and attaches them as evidence.
  Future<bool> addEvidence(List<PickedPhoto> photos) {
    if (photos.isEmpty) return Future.value(false);
    return _run(
      DisputeAction.evidence,
      () async {
        final List<UploadedFile> files = await Future.wait([
          for (final PickedPhoto photo in photos)
            _uploads.uploadSingle(
              bytes: photo.bytes,
              filename: photo.filename,
              mimeType: photo.mimeType,
              folder: UploadFolder.bookingAttachments,
            ),
        ]);
        _dispute = await _api.addEvidence(disputeId, files);
      },
      fallback: appText.errCouldNotAddPhotos,
      success: appText.okEvidenceAdded,
    );
  }

  Future<bool> rate(int rating, {String comment = ''}) => _run(
    DisputeAction.rate,
    () async {
      await _api.rate(disputeId, rating: rating, comment: comment);
      _dispute = await _api.detail(disputeId);
    },
    fallback: appText.errCouldNotSaveRating,
    success: appText.okThanksForFeedback,
  );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
