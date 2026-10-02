import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

DateTime? _date(Object? value) => DateTime.tryParse(asText(value))?.toLocal();

/// Where an invitation has got to: `claimed` once a friend uses the code,
/// `qualified` after their first paid booking, `rewarded` once it has paid out.
enum ReferralStatus {
  claimed,
  qualified,
  rewarded,
  expired,
  revoked;

  static ReferralStatus parse(String value) => ReferralStatus.values.firstWhere(
    (ReferralStatus s) => s.name == value,
    orElse: () => ReferralStatus.claimed,
  );
}

/// Where a reward got to.
enum RewardStatus {
  pending,
  settled,
  reversed,
  cancelled;

  static RewardStatus parse(String value) => RewardStatus.values.firstWhere(
    (RewardStatus s) => s.name == value,
    orElse: () => RewardStatus.pending,
  );
}

/// What a friend gets and what the customer earns, as the program is set up
/// right now. Only what a person needs to read — never internal policy.
@immutable
class ReferralPolicy {
  const ReferralPolicy({
    this.referrerBonus = 0,
    this.friendDiscountPercent = 0,
    this.minimumBookingAmount = 0,
    this.rewardClearanceDays = 0,
    this.expiryDays = 0,
    this.maximumReferrals = 0,
    this.currency = Currency.fallback,
  });

  /// Credited to the customer once a friend's first paid booking settles.
  final double referrerBonus;

  /// Off the friend's first booking.
  final double friendDiscountPercent;

  /// How big that first booking must be to count.
  final double minimumBookingAmount;
  final int rewardClearanceDays;
  final int expiryDays;

  /// Zero means no limit.
  final int maximumReferrals;
  final Currency currency;

  bool get hasLimit => maximumReferrals > 0;

  factory ReferralPolicy.fromJson(Map<String, dynamic> json) {
    final Object? referred = json['referredBonus'];
    return ReferralPolicy(
      referrerBonus: asDouble(json['referrerBonus']),
      friendDiscountPercent: referred is Map
          ? asDouble(referred['discountPercent'])
          : 0,
      minimumBookingAmount: asDouble(json['minimumQualifyingBookingAmount']),
      rewardClearanceDays: asInt(json['rewardClearanceDays']),
      expiryDays: asInt(json['referralExpiryDays']),
      maximumReferrals: asInt(json['maximumReferrals']),
      currency: Currency.fromCode(asText(json['currency'])),
    );
  }
}

/// The code the customer was invited with, if they used one.
@immutable
class ReceivedReferral {
  const ReceivedReferral({
    required this.status,
    this.referrerName = '',
    this.createdAt,
  });

  final ReferralStatus status;
  final String referrerName;
  final DateTime? createdAt;

  factory ReceivedReferral.fromJson(Map<String, dynamic> json) =>
      ReceivedReferral(
        status: ReferralStatus.parse(asText(json['status'])),
        referrerName: asText(json['referrerDisplayName']),
        createdAt: _date(json['createdAt']),
      );
}

/// `GET /api/referrals/me`.
@immutable
class ReferralOverview {
  const ReferralOverview({
    required this.code,
    this.enabled = false,
    this.policy = const ReferralPolicy(),
    this.received,
    this.invitedCount = 0,
    this.qualifiedCount = 0,
    this.settledRewards = 0,
    this.reversedRewards = 0,
    this.currency = Currency.fallback,
  });

  final String code;

  /// Programs are off until an admin turns them on; while off there is nothing
  /// to share or claim.
  final bool enabled;
  final ReferralPolicy policy;
  final ReceivedReferral? received;
  final int invitedCount;
  final int qualifiedCount;
  final double settledRewards;
  final double reversedRewards;
  final Currency currency;

  /// What has actually been earned and kept.
  double get netRewards => settledRewards - reversedRewards;

  bool get wasInvited => received != null;

  factory ReferralOverview.fromJson(Map<String, dynamic> json) {
    final Object? summary = json['summary'];
    final Map<String, dynamic> totals = summary is Map
        ? Map<String, dynamic>.from(summary)
        : const {};
    final Object? policy = json['policy'];
    final Object? received = json['receivedReferral'];
    return ReferralOverview(
      code: asText(json['code']),
      enabled: json['enabled'] == true,
      policy: policy is Map
          ? ReferralPolicy.fromJson(Map<String, dynamic>.from(policy))
          : const ReferralPolicy(),
      received: received is Map
          ? ReceivedReferral.fromJson(Map<String, dynamic>.from(received))
          : null,
      invitedCount: asInt(totals['invitedCount']),
      qualifiedCount: asInt(totals['qualifiedCount']),
      settledRewards: asDouble(totals['settledRewards']),
      reversedRewards: asDouble(totals['reversedRewards']),
      currency: Currency.fromCode(asText(totals['currency'])),
    );
  }
}

/// One friend the customer invited.
@immutable
class ReferralInvite {
  const ReferralInvite({
    required this.id,
    required this.status,
    this.friendName = '',
    this.createdAt,
  });

  final String id;
  final ReferralStatus status;

  /// Masked by the server — "Sara K." — so a friend's full name is never shown.
  final String friendName;
  final DateTime? createdAt;

  factory ReferralInvite.fromJson(Map<String, dynamic> json) {
    final Object? friend = json['referredUser'];
    return ReferralInvite(
      id: asText(json['id']),
      status: ReferralStatus.parse(asText(json['status'])),
      friendName: friend is Map ? asText(friend['displayName']) : '',
      createdAt: _date(json['createdAt']),
    );
  }
}

/// One reward earned or pending.
@immutable
class ReferralReward {
  const ReferralReward({
    required this.id,
    required this.status,
    required this.amount,
    this.kind = '',
    this.createdAt,
    this.availableAt,
  });

  final String id;
  final RewardStatus status;
  final Money amount;

  /// `customer_referrer_credit` and friends, kept verbatim.
  final String kind;
  final DateTime? createdAt;

  /// When a pending reward clears.
  final DateTime? availableAt;

  /// A discount on the friend's own booking, as opposed to credit paid out.
  bool get isDiscount => kind == 'referred_customer_discount';

  factory ReferralReward.fromJson(Map<String, dynamic> json) => ReferralReward(
    id: asText(json['id']),
    status: RewardStatus.parse(asText(json['status'])),
    amount: Money.read(json['amount']),
    kind: asText(json['kind']),
    createdAt: _date(json['createdAt']),
    availableAt: _date(json['availableAt']),
  );
}

/// One place on the leaderboard.
@immutable
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.referrals,
    this.isMe = false,
  });

  final int rank;
  final String name;
  final int referrals;
  final bool isMe;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        rank: asInt(json['rank']),
        name: asText(json['displayName']),
        referrals: asInt(json['successfulReferrals']),
        isMe: json['isCurrentUser'] == true,
      );
}
