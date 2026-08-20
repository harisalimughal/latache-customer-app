import 'package:flutter/cupertino.dart';

/// A tasker, used by the Home tab list, the "Available Taskers" results, the
/// profile screen and every booking step after it.
///
/// The list screens only need the top half of these fields; the profile screen
/// is what fills in [about], [experienceYears], [skills] and [certifications].
/// They are optional so a lightweight list payload still maps cleanly, and the
/// profile view model can enrich the same object later.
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
    this.title = '',
    this.reviewCount = 0,
    this.availability = '',
    this.experienceYears = 0,
    this.about = '',
    this.skills = const <String>[],
    this.certifications = const <String>[],
    this.isFavorite = false,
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

  /// Long-form job title shown on the profile ("Master Electrician"). Falls
  /// back to [profession] through [displayTitle] when the API omits it.
  final String title;

  /// How many of [jobsDone] left a written review.
  final int reviewCount;

  /// Next free slot, pre-formatted by the backend ("Today 3:00 PM").
  final String availability;
  final int experienceYears;
  final String about;
  final List<String> skills;
  final List<String> certifications;

  /// Client-side only: whether the user has hearted this tasker.
  final bool isFavorite;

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
    title: (json['title'] ?? '').toString(),
    reviewCount: int.tryParse('${json['review_count']}') ?? 0,
    availability: (json['availability'] ?? '').toString(),
    experienceYears: int.tryParse('${json['experience_years']}') ?? 0,
    about: (json['about'] ?? '').toString(),
    skills: _stringList(json['skills']),
    certifications: _stringList(json['certifications']),
    isFavorite: json['is_favorite'] == true,
  );

  static List<String> _stringList(Object? value) => value is List
      ? value.map((e) => e.toString()).toList(growable: false)
      : const <String>[];

  /// Only the fields the UI can change on its own are worth copying today;
  /// the rest come back from the API on the next fetch.
  Tasker copyWith({bool? isFavorite}) => Tasker(
    id: id,
    name: name,
    profession: profession,
    photoUrl: photoUrl,
    rating: rating,
    jobsDone: jobsDone,
    distanceKm: distanceKm,
    hourlyRate: hourlyRate,
    isElite: isElite,
    title: title,
    reviewCount: reviewCount,
    availability: availability,
    experienceYears: experienceYears,
    about: about,
    skills: skills,
    certifications: certifications,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  String get displayTitle => title.isEmpty ? profession : title;

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
