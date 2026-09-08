import 'package:flutter/material.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One trade a tasker offers, as it appears inside `GET /api/taskers/:id`:
///
/// ```json
/// {"id": "7", "name": "Ceiling Fan Installation",
///  "slug": "ceiling-fan-installation", "icon": "fan", "hourlyRate": 45}
/// ```
///
/// The profile screen prints these as the tasker's trades, and the one whose
/// [slug] matches the search picks the rate the booking is quoted at.
@immutable
class TaskerService {
  const TaskerService({
    required this.id,
    required this.name,
    required this.slug,
    this.iconName = '',
    this.hourlyRate = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String iconName;
  final double hourlyRate;

  /// Reuses the category grid's slug-to-glyph table so a trade is drawn with
  /// the same icon wherever it appears.
  IconData get icon => ServiceCategory.iconFor(slug, iconName: iconName);

  factory TaskerService.fromJson(Map<String, dynamic> json) => TaskerService(
    id: asText(json['id']),
    name: asText(json['name']),
    slug: asText(json['slug']),
    iconName: asText(json['icon']),
    hourlyRate: asDouble(json['hourlyRate']),
  );

  /// One service block, from wherever a payload carries a single one — a
  /// booking's `service` or `serviceOption`, say.
  static TaskerService read(Object? value) => value is Map
      ? TaskerService.fromJson(Map<String, dynamic>.from(value))
      : const TaskerService(id: '', name: '', slug: '');

  static List<TaskerService> listFrom(Object? value) {
    if (value is! List) return const [];
    return [
      for (final entry in value)
        if (entry is Map)
          TaskerService.fromJson(Map<String, dynamic>.from(entry)),
    ];
  }
}
