/// The three summary tiles under the balance card on the Tasks tab.
class TaskStats {
  const TaskStats({
    required this.totalBookings,
    required this.averageRating,
    required this.completionRate,
  });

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
