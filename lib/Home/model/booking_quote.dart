import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// A named thing the quote refers to — the tasker, the service, or the service
/// option it was priced under: `{"id": "7", "name": "…", "slug": "…"}`.
///
/// One shape for all three because the backend sends all three that way; only
/// the tasker adds a picture and a rating.
@immutable
class QuoteRef {
  const QuoteRef({
    this.id = '',
    this.name = '',
    this.slug = '',
    this.imageUrl = '',
    this.rating = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String imageUrl;
  final double rating;

  bool get isEmpty => id.isEmpty && name.isEmpty;

  static const QuoteRef none = QuoteRef();

  factory QuoteRef.fromJson(Map<String, dynamic> json) => QuoteRef(
    id: asText(json['id']),
    name: asText(json['name']),
    slug: asText(json['slug']),
    imageUrl: asText(json['profilePicture'] ?? json['avatar']),
    rating: asDouble(json['rating']),
  );

  static QuoteRef read(Object? value) => value is Map
      ? QuoteRef.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// The `amounts` block — every line of the cost breakdown, priced by the
/// backend rather than derived on the client.
@immutable
class QuoteAmounts {
  const QuoteAmounts({
    this.service = 0,
    this.platformFee = 0,
    this.serviceSurcharge = 0,
    this.tax = 0,
    this.tip = 0,
    this.donation = 0,
    this.estimatedTotal = 0,
  });

  final double service;
  final double platformFee;

  /// An urgency or out-of-hours uplift. Zero on an ordinary booking, which is
  /// why the screen only shows the row when it is not.
  final double serviceSurcharge;
  final double tax;
  final double tip;
  final double donation;

  /// What the user will be charged. Taken as sent — never re-added from the
  /// lines above, so a rounding rule only the backend knows about cannot make
  /// the button disagree with the invoice.
  final double estimatedTotal;

  static const QuoteAmounts empty = QuoteAmounts();

  factory QuoteAmounts.fromJson(Map<String, dynamic> json) => QuoteAmounts(
    service: asDouble(json['service']),
    platformFee: asDouble(json['platformFee']),
    serviceSurcharge: asDouble(json['serviceSurcharge']),
    tax: asDouble(json['tax']),
    tip: asDouble(json['tip']),
    donation: asDouble(json['donation']),
    estimatedTotal: asDouble(json['estimatedTotal']),
  );

  static QuoteAmounts read(Object? value) => value is Map
      ? QuoteAmounts.fromJson(Map<String, dynamic>.from(value))
      : empty;
}

/// The `pricingPolicy` block: why the amounts came out the way they did.
///
/// The screen does not print most of this, but two flags are worth telling the
/// user about — a minimum task price that lifted the bill, and an elite
/// commission perk that lowered it — and the rest belongs in the logs when a
/// customer queries a total.
@immutable
class PricingPolicy {
  const PricingPolicy({
    this.taskerTierCode = '',
    this.eliteCommissionPerkApplied = false,
    this.rawServiceAmount = 0,
    this.minimumTaskPrice = 0,
    this.minimumTaskPriceApplied = false,
    this.commissionRatePercent = 0,
    this.taxRatePercent = 0,
    this.taxInclusive = false,
  });

  final String taskerTierCode;
  final bool eliteCommissionPerkApplied;

  /// What the time alone came to, before any minimum was applied.
  final double rawServiceAmount;
  final double minimumTaskPrice;
  final bool minimumTaskPriceApplied;

  final double commissionRatePercent;

  /// Drives the "Tax (10%)" label. The backend can quote 0%, in which case the
  /// row is dropped rather than printed as a zero.
  final double taxRatePercent;

  /// True when the tax is already inside the service price rather than added
  /// on top — worth saying, since the breakdown otherwise implies it was added.
  final bool taxInclusive;

  static const PricingPolicy empty = PricingPolicy();

  factory PricingPolicy.fromJson(Map<String, dynamic> json) => PricingPolicy(
    taskerTierCode: asText(json['taskerTierCode']),
    eliteCommissionPerkApplied: json['eliteCommissionPerkApplied'] == true,
    rawServiceAmount: asDouble(json['rawServiceAmount']),
    minimumTaskPrice: asDouble(json['minimumTaskPrice']),
    minimumTaskPriceApplied: json['minimumTaskPriceApplied'] == true,
    commissionRatePercent: asDouble(json['commissionRatePercent']),
    taxRatePercent: asDouble(json['taxRatePercent']),
    taxInclusive: json['taxInclusive'] == true,
  );

  static PricingPolicy read(Object? value) => value is Map
      ? PricingPolicy.fromJson(Map<String, dynamic>.from(value))
      : empty;
}

/// The answer to `POST /api/bookings/quote`: what this booking will cost and
/// how the backend arrived at it.
///
/// This is the authority for every figure on the Cost Estimate screen. The
/// client's own arithmetic is only a fallback for when the call fails, because
/// only the backend knows the tasker's commission tier, the market's tax rate
/// and the minimum billable time.
@immutable
class BookingQuote {
  const BookingQuote({
    this.currency = Currency.fallback,
    this.tasker = QuoteRef.none,
    this.service = QuoteRef.none,
    this.serviceOption = QuoteRef.none,
    this.hourlyRate = 0,
    this.selectedSlotMinutes = 0,
    this.minimumBillableMinutes = 0,
    this.estimatedBillableMinutes = 0,
    this.amounts = QuoteAmounts.empty,
    this.pricingPolicy = PricingPolicy.empty,
    this.chargeTiming = '',
  });

  final Currency currency;
  final QuoteRef tasker;
  final QuoteRef service;

  /// Which variant of the service was priced ("Standard Installation").
  final QuoteRef serviceOption;

  final double hourlyRate;

  /// How long the chosen slot runs, what the tasker bills as a minimum, and
  /// what the quote was actually calculated on. They differ when a short slot
  /// is lifted to the minimum, which is a thing worth being able to explain.
  final int selectedSlotMinutes;
  final int minimumBillableMinutes;
  final int estimatedBillableMinutes;

  final QuoteAmounts amounts;
  final PricingPolicy pricingPolicy;

  /// When the card is actually charged, e.g.
  /// `after_customer_approval_or_undisputed_auto_completion`. Rendered as the
  /// escrow note, so the promise on screen is the backend's, not a hard-coded
  /// sentence that could drift from it.
  final String chargeTiming;

  bool get isEmpty => amounts.estimatedTotal <= 0 && hourlyRate <= 0;

  /// Billable time in hours, for the "Estimated Time" row. Minutes are what
  /// the backend speaks; hours are what the design shows.
  double get billableHours => estimatedBillableMinutes / 60;

  /// "2 hours" / "90 minutes" — anything that is not a whole number of hours
  /// reads better in minutes than as "1.5 hours".
  String get billableTimeLabel {
    final int minutes = estimatedBillableMinutes;
    if (minutes <= 0) return '—';
    if (minutes % 60 != 0) return '$minutes minutes';
    final int hours = minutes ~/ 60;
    return '$hours hour${hours == 1 ? '' : 's'}';
  }

  /// True when the slot was shorter than the tasker's minimum, so the user is
  /// paying for time they did not book. Said out loud on the screen.
  bool get minimumBillingApplied =>
      minimumBillableMinutes > 0 &&
      selectedSlotMinutes > 0 &&
      estimatedBillableMinutes > selectedSlotMinutes;

  factory BookingQuote.fromJson(Map<String, dynamic> json) => BookingQuote(
    // A bare code here, not the {code, symbol} object the tasker endpoints
    // send — see [Currency.fromCode].
    currency: Currency.fromCode(asText(json['currency'])),
    tasker: QuoteRef.read(json['tasker']),
    service: QuoteRef.read(json['service']),
    serviceOption: QuoteRef.read(json['serviceOption']),
    hourlyRate: asDouble(json['hourlyRate']),
    selectedSlotMinutes: asInt(json['selectedSlotMinutes']),
    minimumBillableMinutes: asInt(json['minimumBillableMinutes']),
    estimatedBillableMinutes: asInt(json['estimatedBillableMinutes']),
    amounts: QuoteAmounts.read(json['amounts']),
    pricingPolicy: PricingPolicy.read(json['pricingPolicy']),
    chargeTiming: asText(json['chargeTiming']),
  );
}
