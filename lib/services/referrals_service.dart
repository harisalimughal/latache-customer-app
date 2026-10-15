import 'dart:developer';

import 'package:latache/Profile/model/referral.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The referral program: the customer's own code and what it has earned, a
/// friend's code to claim, and who has been invited.
///
/// The program is off until an admin enables it, which the overview reports as
/// `enabled: false` rather than an error.
class ReferralsService {
  ReferralsService(this._dio);

  final IDio _dio;

  /// `GET /api/referrals/me`.
  Future<ReferralOverview> overview() async =>
      ReferralOverview.fromJson(await _get(REFERRALS_ME, const {}, 'overview'));

  /// `POST /api/referrals/claim` — uses a friend's code. Allowed once, and only
  /// before the first paid booking; the server says why when it is refused
  /// (unknown code, own code, already invited, program off, limit reached).
  Future<void> claim(String code) async {
    try {
      await _dio.iPost(
        REFERRALS_CLAIM,
        data: {'code': code.trim().toUpperCase()},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'claim | catch | ReferralsService',
      );
      throw error;
    }
  }

  /// `GET /api/referrals/history?view=invites` — the friends invited.
  Future<PagedResponse<ReferralInvite>> invites({int page = 1}) async =>
      PagedResponse.fromJson(
        await _get(REFERRALS_HISTORY, {
          'view': 'invites',
          'page': page,
        }, 'invites'),
        ReferralInvite.fromJson,
      );

  /// `GET /api/referrals/history?view=rewards` — what has been earned.
  Future<PagedResponse<ReferralReward>> rewards({int page = 1}) async =>
      PagedResponse.fromJson(
        await _get(REFERRALS_HISTORY, {
          'view': 'rewards',
          'page': page,
        }, 'rewards'),
        ReferralReward.fromJson,
      );

  /// `GET /api/referrals/leaderboard` — null when the admin has not turned it
  /// on, which the server answers with a 404 rather than an empty list.
  Future<List<LeaderboardEntry>?> leaderboard() async {
    try {
      final Map<String, dynamic> body = await _get(
        REFERRALS_LEADERBOARD,
        const {'limit': 10},
        'leaderboard',
      );
      final Object? items = body['items'];
      return [
        if (items is List)
          for (final Object? item in items)
            if (item is Map)
              LeaderboardEntry.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on ApiError catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> query,
    String tag,
  ) async {
    dynamic result;
    try {
      result = await _dio.iGet(url, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: '$tag | catch | ReferralsService',
      );
      throw error;
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return Map<String, dynamic>.from(result);
  }
}
