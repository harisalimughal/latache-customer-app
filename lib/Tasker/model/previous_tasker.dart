import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// A row in the "Previously Hired" card.
class PreviousTasker {
  const PreviousTasker({
    required this.id,
    required this.name,
    required this.profession,
    required this.hiredOn,
    this.photoUrl = '',
  });

  final String id;
  final String name;

  /// The chip on the right of the row: "Electrician", "Plumber", …
  final String profession;
  final DateTime hiredOn;
  final String photoUrl;

  factory PreviousTasker.fromJson(Map<String, dynamic> json) => PreviousTasker(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    profession: (json['profession'] ?? '').toString(),
    hiredOn: DateTime.tryParse('${json['hired_on']}') ?? DateTime.now(),
    photoUrl: (json['photo'] ?? '').toString(),
  );

  /// "01/02/2025 · Saturday"
  String get formattedHiredOn =>
      '${DateFormat('dd/MM/yyyy').format(hiredOn)} · '
      '${DateFormat('EEEE').format(hiredOn)}';

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
