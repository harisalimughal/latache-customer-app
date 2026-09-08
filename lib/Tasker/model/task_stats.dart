import 'package:latache/Home/model/dashboard_overview.dart';

/// The three summary tiles under the balance card on the Tasks tab.
///
/// Built two ways: from [DashboardMetrics] when
/// `GET /api/dashboard/overview` has answered, and derived from the booking
/// buckets when it has not — see `TaskerViewModel.stats`.
class TaskStats {
  const TaskStats({
    required this.totalBookings,
    required this.averageRating,
    required this.completionRate,
  });

  /// The backend's own figures, which is what the three tiles were always
  /// meant to show.
  ///
  /// In particular `averageRatingGiven` is the average of the ratings this
  /// customer has *given* — the reading the "/5.0" implies. The derived
  /// fallback can only offer the average rating of the taskers they hired,
  /// which is a different number.
  factory TaskStats.fromMetrics(DashboardMetrics metrics) => TaskStats(
    // The tile is captioned "Active", and this is the count of active tasks.
    totalBookings: metrics.activeTasks,
    averageRating: metrics.averageRatingGiven,
    completionRate: metrics.completionPercentRounded,
  );

  final int totalBookings;
  final double averageRating;

  /// Whole percent, e.g. `85` renders as "85%".
  final int completionRate;

  static const TaskStats empty = TaskStats(
    totalBookings: 0,
    averageRating: 0,
    completionRate: 0,
  );

  factory TaskStats.fromJson(Map<String, dynamic> json) => TaskStats(
    totalBookings: int.tryParse('${json['total_bookings']}') ?? 0,
    averageRating: double.tryParse('${json['average_rating']}') ?? 0,
    completionRate: int.tryParse('${json['completion_rate']}') ?? 0,
  );
}
