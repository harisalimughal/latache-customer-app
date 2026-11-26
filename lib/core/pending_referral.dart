import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How claiming a saved referral code went.
enum ReferralClaimResult {
  /// No code was waiting.
  none,

  /// The code now counts for this account.
  applied,

  /// The backend refused it for good (unknown code, the customer's own,
  /// already referred, program off…). It is dropped, with
  /// [PendingReferral.lastReason].
  rejected,

  /// Could not reach the backend; tried again next time.
  later,
}

/// A referral code typed at sign-up. The backend only accepts a claim from a
/// signed-in account (`POST /referrals/claim`), so the code waits on the phone
/// until the customer is signed in, then is claimed once.
class PendingReferral {
  const PendingReferral._();

  static const String _key = 'pending_referral_code';

  /// Why the last claim was refused, in the backend's words.
  static String lastReason = '';

  static Future<void> save(String code) async {
    final String trimmed = code.trim().toUpperCase();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (trimmed.isEmpty) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, trimmed);
      }
    } catch (_) {
      // Losing an optional code is no reason to stop signing up.
    }
  }

  static Future<String?> read() async {
    try {
      final String? code = (await SharedPreferences.getInstance()).getString(
        _key,
      );
      return code == null || code.isEmpty ? null : code;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_key);
    } catch (_) {}
  }

  /// Claims a waiting code with [claim]. A refusal from the backend drops the
  /// code; a network failure keeps it for next time.
  static Future<ReferralClaimResult> claimSaved(
    Future<void> Function(String code) claim,
  ) async {
    final String? code = await read();
    if (code == null) return ReferralClaimResult.none;
    try {
      await claim(code);
      await clear();
      return ReferralClaimResult.applied;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      final int status = error.statusCode ?? 0;
      if (status >= 400 && status < 500 && status != 401 && status != 429) {
        lastReason = error.displayMessage;
        await clear();
        return ReferralClaimResult.rejected;
      }
      return ReferralClaimResult.later;
    }
  }
}
