import 'package:flutter/cupertino.dart';

/// A tasker shown in the "Featured Taskers" list.
class Tasker {
  const Tasker({
    required this.id,
    required this.name,
    required this.profession,
    required this.photoUrl,
    required this.rating,
    required this.jobsDone,
    required this.distanceKm,
    required this.hourlyRate,
    this.isElite = false,
  });

  final String id;
  final String name;
  final String profession;
  final String photoUrl;
  final double rating;
  final int jobsDone;
  final double distanceKm;
  final double hourlyRate;
  final bool isElite;

  factory Tasker.fromJson(Map<String, dynamic> json) => Tasker(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    profession: (json['profession'] ?? '').toString(),
    photoUrl: (json['photo'] ?? '').toString(),
    rating: double.tryParse('${json['rating']}') ?? 0,
    jobsDone: int.tryParse('${json['jobs_done']}') ?? 0,
    distanceKm: double.tryParse('${json['distance_km']}') ?? 0,
    hourlyRate: double.tryParse('${json['hourly_rate']}') ?? 0,
    isElite: json['is_elite'] == true,
  );

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
