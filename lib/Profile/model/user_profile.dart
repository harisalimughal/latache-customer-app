import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// The signed-in user, as the Profile tab and the Personal Information form
/// describe them.
///
/// Immutable: editing produces a new profile through [copyWith], so a form the
/// user abandons never leaves half its edits behind on the shared object.
@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl = '',
    this.dateOfBirth,
    this.tasksDone = 0,
    this.reviewCount = 0,
    this.averageRating = 0,
    this.memberSince,
    this.tier = 'Standard',
  });

  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final DateTime? dateOfBirth;

  /// The three tiles under the identity block.
  final int tasksDone;
  final int reviewCount;
  final double averageRating;

  final DateTime? memberSince;

  /// Membership level, printed on the member card ("Standard", "Gold").
  final String tier;

  static const UserProfile empty = UserProfile(name: '', email: '', phone: '');

  String get memberSinceLabel => memberSince == null
      ? ''
      : 'Member since ${DateFormat('MMMM yyyy').format(memberSince!)}';

  String get formattedDateOfBirth =>
      dateOfBirth == null ? '' : DateFormat('MMMM dd, yyyy').format(dateOfBirth!);

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    DateTime? dateOfBirth,
  }) => UserProfile(
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    photoUrl: photoUrl ?? this.photoUrl,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    tasksDone: tasksDone,
    reviewCount: reviewCount,
    averageRating: averageRating,
    memberSince: memberSince,
    tier: tier,
  );

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: (json['name'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    phone: (json['phone'] ?? '').toString(),
    photoUrl: (json['photo'] ?? '').toString(),
    dateOfBirth: DateTime.tryParse('${json['date_of_birth']}'),
    tasksDone: int.tryParse('${json['tasks_done']}') ?? 0,
    reviewCount: int.tryParse('${json['review_count']}') ?? 0,
    averageRating: double.tryParse('${json['average_rating']}') ?? 0,
    memberSince: DateTime.tryParse('${json['member_since']}'),
    tier: (json['tier'] ?? 'Standard').toString(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'photo': photoUrl,
    'date_of_birth': dateOfBirth?.toIso8601String(),
  };
}
