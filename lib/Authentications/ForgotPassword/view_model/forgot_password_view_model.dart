import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/ForgotPassword/model/forgot_password_request.dart';
import 'package:latache/Authentications/ForgotPassword/model/reset_password_request.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/password_reset_service.dart';

/// Drives both halves of "I forgot my password": requesting the emailed code,
/// then trading it for a new password.
class ForgotPasswordViewModel extends ChangeNotifier {
  late final PasswordResetService _service = PasswordResetService(FlutterDio());

  // Both steps are separate screens over one view model, so there is a stack:
  // each screen attaches on init and detaches on dispose, and messages surface
  // on whichever screen is on top.
  final List<ForgotPasswordView> _views = [];

  void init({required ForgotPasswordView view}) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(ForgotPasswordView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  void _showSuccess(String msg) {
    if (_views.isNotEmpty) _views.last.showSuccess(msg);
  }

  bool _sendingOtp = false;

  bool get sendingOtp => _sendingOtp;

  bool _resetting = false;

  bool get resetting => _resetting;

  /// The address the code was sent to, so the second screen can title itself
  /// with it and the resend button knows what to re-request.
  String _email = '';

  String get email => _email;

  /// Field-level complaints from the last rejected call, keyed by the API's
  /// field name (`otp`, `newPassword`). The form paints these under the
  /// offending inputs instead of relying on the toast alone.
  Map<String, String> _fieldErrors = {};

  Map<String, String> get fieldErrors => _fieldErrors;

  void clearFieldErrors() {
    if (_fieldErrors.isEmpty) return;
    _fieldErrors = {};
    notifyListeners();
  }

  void _setSendingOtp(bool loading) {
    _sendingOtp = loading;
    notifyListeners();
  }

  void _setResetting(bool loading) {
    _resetting = loading;
    notifyListeners();
  }

  /// Requests the emailed reset code. Returns true when the caller should move
  /// on to the code screen.
  ///
  /// [silent] is for the resend button, which is already on the code screen and
  /// wants its own wording rather than the server's "instructions have been
  /// sent" line a second time.
  Future<bool> sendResetOtp(String email, {bool silent = false}) async {
    if (_sendingOtp) return false;

    clearFieldErrors();
    _setSendingOtp(true);
    _email = email.trim();

    try {
      final response = await _service.forgotPassword(
        request: ForgotPasswordRequest(email: _email),
      );

      _setSendingOtp(false);
      if (!silent) {
        _showSuccess(
          response.message.isEmpty
              ? appText.okResetCodeOnWay
              : response.message,
        );
      }
      return true;
    } catch (e) {
      _setSendingOtp(false);
      _handle(e, tag: 'sendResetOtp');
      return false;
    }
  }

  /// Redeems the code. Returns true when the password was actually changed.
  Future<bool> resetPassword({
    required String otp,
    required String newPassword,
  }) async {
    if (_resetting) return false;

    clearFieldErrors();
    _setResetting(true);

    try {
      final response = await _service.resetPassword(
        request: ResetPasswordRequest(
          email: _email,
          otp: otp,
          newPassword: newPassword,
        ),
      );

      _setResetting(false);
      _showSuccess(
        response.message.isEmpty ? appText.okPasswordReset : response.message,
      );
      return true;
    } catch (e) {
      _setResetting(false);
      _handle(e, tag: 'resetPassword');
      return false;
    }
  }

  /// The email is only good for the one flow it was requested in — dropping it
  /// stops a stale address leaking into the next attempt.
  void reset() {
    _email = '';
    _fieldErrors = {};
  }

  void _handle(Object e, {required String tag}) {
    final error = ApiError.from(e);
    log(
      "failed....${error.statusCode} ${error.code}",
      name: "$tag | ForgotPasswordViewModel",
    );

    if (error.fieldErrors.isNotEmpty) {
      _fieldErrors = {
        for (final entry in error.fieldErrors.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.first,
      };
      notifyListeners();
    }

    _showError(error.displayMessage);
  }
}
