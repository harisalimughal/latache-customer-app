import 'package:flutter/foundation.dart';
import 'package:latache/Profile/model/account_session.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/account_security_service.dart';

/// State behind Privacy & Security: the signed-in devices, and the password
/// change.
///
/// Anything that ends *this* device's session — changing the password, or
/// signing every device out — is reported through [sessionEnded] rather than
/// handled here, because only the screen above knows how to leave the account
/// (clear storage, the saved location, the navigator).
class PrivacySecurityViewModel extends ChangeNotifier {
  PrivacySecurityViewModel({AccountSecurityService? service})
    : _service = service ?? AccountSecurityService(FlutterDio());

  final AccountSecurityService _service;

  /// Set by the screen. Called once the server has ended this session.
  VoidCallback? sessionEnded;

  /// Set by the screen: shown as a toast.
  void Function(String message)? onError;
  void Function(String message)? onSuccess;

  // ---------------------------------------------------------------------------
  // Devices.

  List<AccountSession> _sessions = const [];
  List<AccountSession> get sessions => _sessions;

  bool _loadingSessions = false;
  bool get loadingSessions => _loadingSessions;

  bool _sessionsFailed = false;

  /// The list could not be read, and there is nothing older to show instead.
  bool get sessionsFailed => _sessionsFailed;

  final Set<String> _revoking = <String>{};
  bool isRevoking(String id) => _revoking.contains(id);

  bool _signingOutAll = false;
  bool get signingOutAll => _signingOutAll;

  Future<void> loadSessions() async {
    if (_loadingSessions) return;
    _loadingSessions = true;
    _sessionsFailed = false;
    notifyListeners();
    try {
      _sessions = await _service.sessions();
    } catch (e) {
      final ApiError error = ApiError.from(e);
      // The session this very screen is using was revoked from elsewhere:
      // there is no account to show any more.
      if (error.statusCode == 401) {
        _loadingSessions = false;
        notifyListeners();
        sessionEnded?.call();
        return;
      }
      _sessionsFailed = _sessions.isEmpty;
      if (_sessions.isNotEmpty) onError?.call(appText.errCouldNotLoadSessions);
    } finally {
      _loadingSessions = false;
      notifyListeners();
    }
  }

  /// Signs one device out. If that device turns out to be this one, the very
  /// next call is refused, which [loadSessions] reads as the end of the session.
  Future<void> revoke(AccountSession session) async {
    if (_revoking.contains(session.id)) return;
    _revoking.add(session.id);
    notifyListeners();
    try {
      await _service.revoke(session.id);
      _sessions = [
        for (final AccountSession s in _sessions)
          if (s.id != session.id) s,
      ];
      onSuccess?.call(appText.okDeviceSignedOut);
    } catch (e) {
      _report(e, appText.errCouldNotSignOutDevice);
    } finally {
      _revoking.remove(session.id);
      notifyListeners();
    }
    // Confirms the list against the server, and notices if that was us.
    await loadSessions();
  }

  /// Signs every device out, this one included.
  Future<void> signOutEverywhere() async {
    if (_signingOutAll) return;
    _signingOutAll = true;
    notifyListeners();
    try {
      await _service.logoutAll();
    } catch (e) {
      _signingOutAll = false;
      notifyListeners();
      _report(e, appText.errCouldNotSignOutAll);
      return;
    }
    _signingOutAll = false;
    notifyListeners();
    sessionEnded?.call();
  }

  // ---------------------------------------------------------------------------
  // Password.

  bool _changing = false;
  bool get changingPassword => _changing;

  /// Field-level complaints from the last rejected change, by the API's field
  /// name (`currentPassword`, `newPassword`).
  Map<String, String> _fieldErrors = const {};
  String? fieldError(String field) => _fieldErrors[field];

  void clearFieldErrors() {
    if (_fieldErrors.isEmpty) return;
    _fieldErrors = const {};
    notifyListeners();
  }

  /// Changes the password. Returns whether it went through; on success the
  /// server has ended every session, so [sessionEnded] fires.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_changing) return false;
    _changing = true;
    _fieldErrors = const {};
    notifyListeners();
    try {
      await _service.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _changing = false;
      if (error.fieldErrors.isNotEmpty) {
        _fieldErrors = {
          for (final MapEntry<String, List<String>> entry
              in error.fieldErrors.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value.first,
        };
      }
      notifyListeners();
      _report(
        e,
        error.statusCode == 401
            ? appText.errCurrentPasswordWrong
            : appText.errCouldNotChangePassword,
      );
      return false;
    }
    _changing = false;
    notifyListeners();
    onSuccess?.call(appText.okPasswordChanged);
    sessionEnded?.call();
    return true;
  }

  void _report(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    // A 401 on a wrong current password carries the server's English; the
    // fallback is already in the customer's language, so it wins there.
    onError?.call(
      apiError.statusCode == 401 || apiError.displayMessage.isEmpty
          ? fallback
          : apiError.displayMessage,
    );
  }
}
