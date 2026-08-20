/// The money side of a booking: what the tasker earns, what the platform takes
/// and what the user is charged.
///
/// Every figure on the Cost Estimate screen is derived here so the total and
/// the lines above it can never disagree.
class CostEstimate {
  const CostEstimate({
    required this.hourlyRate,
    required this.hours,
    this.platformFeeRate = 0.10,
    this.taxRate = 0.10,
  });

  final double hourlyRate;
  final int hours;

  /// Share of the service total the marketplace keeps.
  final double platformFeeRate;
  final double taxRate;

  double get serviceTotal => hourlyRate * hours;
  double get platformFee => serviceTotal * platformFeeRate;

  /// Tax is charged on the whole invoice — the service and the platform's cut
  /// alike — so it is taken after the fee, not alongside it.
  double get tax => (serviceTotal + platformFee) * taxRate;
  double get total => serviceTotal + platformFee + tax;

  int get taxPercent => (taxRate * 100).round();
}
