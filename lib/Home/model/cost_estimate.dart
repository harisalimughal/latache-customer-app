import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/booking_quote.dart';
import 'package:latache/Home/model/currency.dart';

/// The money side of a booking: what the tasker earns, what the platform takes
/// and what the user is charged.
///
/// Every figure on the Cost Estimate screen comes off this one object, so the
/// total and the lines above it can never disagree.
///
/// It is built two ways:
///
/// * [CostEstimate.fromQuote] — the real one, from `POST /api/bookings/quote`.
///   Only the backend knows the tasker's commission tier, the market's tax
///   rate and the minimum billable time, so its numbers are taken as sent and
///   never recomputed here.
/// * [CostEstimate.derived] — the offline fallback, the same arithmetic this
///   app used before the endpoint existed. It keeps the screen usable when the
///   quote call fails, and the screen says so when it is in force.
@immutable
class CostEstimate {
  const CostEstimate({
    required this.hourlyRate,
    required this.serviceTotal,
    required this.platformFee,
    required this.tax,
    required this.total,
    this.surcharge = 0,
    this.tip = 0,
    this.donation = 0,
    this.taxPercent = 0,
    this.timeLabel = '',
    this.currency = Currency.fallback,
    this.fromQuote = false,
    this.minimumBillingApplied = false,
    this.taxInclusive = false,
  });

  final double hourlyRate;
  final double serviceTotal;
  final double platformFee;

  /// An urgency or out-of-hours uplift the backend applied. Zero on an
  /// ordinary booking, and the row is hidden when it is.
  final double surcharge;
  final double tax;
  final double tip;
  final double donation;

  /// What the user will be charged.
  final double total;

  /// Drives the "Tax (10%)" label. Zero means the market charges none, in
  /// which case the row is dropped rather than printed as a zero.
  final double taxPercent;

  /// "2 hours" / "90 minutes", already worded — the backend quotes billable
  /// time in minutes, and not every booking is a whole number of hours.
  final String timeLabel;

  final Currency currency;

  /// True when these figures came from the backend. The screen shows a notice
  /// when they did not, so an estimate is never passed off as a quote.
  final bool fromQuote;

  /// The slot was shorter than the tasker's minimum, so the bill covers time
  /// that was not booked. Worth saying out loud.
  final bool minimumBillingApplied;

  /// The tax is already inside the service price rather than added on top.
  final bool taxInclusive;

  bool get hasSurcharge => surcharge > 0;
  bool get hasTax => tax > 0 || taxPercent > 0;
  bool get hasTip => tip > 0;
  bool get hasDonation => donation > 0;

  /// "10" for a 10% rate, "8.5" for a fractional one — no trailing ".0".
  String get taxPercentLabel {
    if (taxPercent == taxPercent.roundToDouble()) {
      return taxPercent.toStringAsFixed(0);
    }
    return taxPercent.toStringAsFixed(1);
  }

  String money(double amount) => currency.formatExact(amount);

  /// The backend's quote, taken as given.
  factory CostEstimate.fromQuote(BookingQuote quote) {
    final QuoteAmounts amounts = quote.amounts;
    return CostEstimate(
      hourlyRate: quote.hourlyRate,
      serviceTotal: amounts.service,
      platformFee: amounts.platformFee,
      surcharge: amounts.serviceSurcharge,
      tax: amounts.tax,
      tip: amounts.tip,
      donation: amounts.donation,
      // Never re-added from the lines above: a rounding rule only the backend
      // knows about must not make the pay button disagree with the invoice.
      total: amounts.estimatedTotal,
      taxPercent: quote.pricingPolicy.taxRatePercent,
      timeLabel: quote.billableTimeLabel,
      currency: quote.currency,
      fromQuote: true,
      minimumBillingApplied: quote.minimumBillingApplied,
      taxInclusive: quote.pricingPolicy.taxInclusive,
    );
  }

  /// The local fallback: a flat platform fee on the service, and tax on the
  /// two together. This is an estimate, not a price — [fromQuote] is false so
  /// the screen can say as much.
  factory CostEstimate.derived({
    required double hourlyRate,
    required int hours,
    double platformFeeRate = 0.10,
    double taxRate = 0.10,
    Currency currency = Currency.fallback,
  }) {
    final double serviceTotal = hourlyRate * hours;
    final double platformFee = serviceTotal * platformFeeRate;
    // Tax is charged on the whole invoice — the service and the platform's cut
    // alike — so it is taken after the fee, not alongside it.
    final double tax = (serviceTotal + platformFee) * taxRate;
    return CostEstimate(
      hourlyRate: hourlyRate,
      serviceTotal: serviceTotal,
      platformFee: platformFee,
      tax: tax,
      total: serviceTotal + platformFee + tax,
      taxPercent: taxRate * 100,
      timeLabel: '$hours hour${hours == 1 ? '' : 's'}',
      currency: currency,
    );
  }
}
