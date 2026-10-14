import 'package:flutter/foundation.dart';
import 'package:latache/Profile/model/referral.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/referrals_service.dart';

/// State behind the Invite Friends screen.
///
/// The overview decides everything: with the program off there is nothing else
/// to read, so the lists are only fetched when it is on. The lists themselves
/// are secondary — a failure there leaves the screen up with what it has.
class ReferralsViewModel extends ChangeNotifier {
  ReferralsViewModel({ReferralsService? service})
    : _service = service ?? ReferralsService(FlutterDio());

  final ReferralsService _service;

  /// Set by the screen; shown as toasts.
  void Function(String message)? onError;
  void Function(String message)? onSuccess;

  ReferralOverview? _overview;
  ReferralOverview? get overview => _overview;

  List<ReferralInvite> _invites = const [];
  List<ReferralInvite> get invites => _invites;

  List<ReferralReward> _rewards = const [];
  List<ReferralReward> get rewards => _rewards;

  /// Null when the leaderboard is off.
  List<LeaderboardEntry>? _leaderboard;
  List<LeaderboardEntry>? get leaderboard => _leaderboard;

  bool _loading = false;
  bool get loading => _loading;

  /// The overview could not be read and there is nothing to show instead.
  bool _failed = false;
  bool get failed => _failed;

  bool _claiming = false;
  bool get claiming => _claiming;

  String _claimError = '';

  /// Why the last claim was refused, to sit under the code field.
  String get claimError => _claimError;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      _overview = await _service.overview();
    } catch (e) {
      _failed = _overview == null;
      if (_overview != null) onError?.call(appText.errCouldNotLoadReferrals);
      _loading = false;
      notifyListeners();
      return;
    }
    _loading = false;
    notifyListeners();
    if (_overview!.enabled) await _loadLists();
  }

  Future<void> _loadLists() async {
    final results = await Future.wait<Object?>([
      _service.invites().then<Object?>((p) => p.items, onError: (_) => null),
      _service.rewards().then<Object?>((p) => p.items, onError: (_) => null),
      _service.leaderboard().then<Object?>((l) => l, onError: (_) => null),
    ]);
    if (results[0] is List<ReferralInvite>) {
      _invites = results[0]! as List<ReferralInvite>;
    }
    if (results[1] is List<ReferralReward>) {
      _rewards = results[1]! as List<ReferralReward>;
    }
    _leaderboard = results[2] is List<LeaderboardEntry>
        ? results[2]! as List<LeaderboardEntry>
        : null;
    notifyListeners();
  }

  void clearClaimError() {
    if (_claimError.isEmpty) return;
    _claimError = '';
    notifyListeners();
  }

  /// Uses a friend's code. Returns whether it was accepted; when it is not, the
  /// reason is kept in [claimError] for the field to show.
  Future<bool> claim(String code) async {
    final String trimmed = code.trim();
    if (_claiming) return false;
    if (trimmed.length < 8) {
      _claimError = appText.errReferralCodeShort;
      notifyListeners();
      return false;
    }
    _claiming = true;
    _claimError = '';
    notifyListeners();
    try {
      await _service.claim(trimmed);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _claiming = false;
      _claimError = switch (error.statusCode) {
        404 => appText.errReferralCodeNotFound,
        // The server's reason — own code, already invited, program off, limit
        // reached — is the useful part, so it is passed through.
        _ =>
          error.displayMessage.isEmpty
              ? appText.errCouldNotClaimReferral
              : error.displayMessage,
      };
      notifyListeners();
      return false;
    }
    _claiming = false;
    notifyListeners();
    onSuccess?.call(appText.okReferralClaimed);
    await load();
    return true;
  }
}
