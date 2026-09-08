import 'package:flutter/material.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// One tile in the "Service Categories" grid, as `GET /api/services` returns
/// it:
///
/// ```json
/// {"id": "1", "name": "Cleaning", "description": "Home and office cleaning",
///  "icon": "sparkles", "slug": "cleaning", "isActive": true, "sortOrder": 1,
///  "rateLimits": {"minimumHourlyRate": 45, "maximumHourlyRate": 120,
///                 "currency": "USD", "symbol": "$"}}
/// ```
///
/// [slug] is the identity everything downstream works in: it is what
/// `GET /api/taskers?serviceSlug=…` filters on and what the filter sheet's
/// category chips send.
@immutable
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.label,
    required this.icon,
    this.slug = '',
    this.description = '',
    this.iconName = '',
    this.sortOrder = 0,
    this.minimumHourlyRate,
    this.maximumHourlyRate,
    this.currencyCode = '',
    this.currencySymbol = '',
  });

  final String id;

  /// The API's `name`, kept as `label` because that is what the grid prints.
  final String label;

  /// Picked locally from [iconName] / [slug] — the API sends an icon *name*
  /// ("sparkles"), not a glyph this app can draw.
  final IconData icon;

  final String slug;
  final String description;

  /// The raw icon name the backend sent, kept so a category whose slug this
  /// build does not know can still be matched on its icon.
  final String iconName;
  final int sortOrder;

  /// The going rate for this trade, when the backend states one. Null rather
  /// than zero when it does not, so the filter sheet can tell "free" apart
  /// from "not published" and fall back to the range in the results.
  final double? minimumHourlyRate;
  final double? maximumHourlyRate;
  final String currencyCode;
  final String currencySymbol;

  /// What `serviceSlug=` is sent as. Falls back to the id for a payload that
  /// omits the slug, which is still better than filtering on nothing.
  String get filterSlug => slug.isEmpty ? id : slug;

  bool get hasRateLimits =>
      minimumHourlyRate != null &&
      maximumHourlyRate != null &&
      maximumHourlyRate! > minimumHourlyRate!;

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    final String slug = asText(json['slug']);
    final String iconName = asText(json['icon']);
    final Object? rates = json['rateLimits'];
    final Map<String, dynamic> rateLimits = rates is Map
        ? Map<String, dynamic>.from(rates)
        : const {};

    return ServiceCategory(
      id: asText(json['id']),
      // `label` is kept as an accepted key so a locally built category (tests,
      // seeds) reads the same way as an API one.
      label: asText(json['name'] ?? json['label']),
      icon: iconFor(slug, iconName: iconName),
      slug: slug,
      description: asText(json['description']),
      iconName: iconName,
      sortOrder: asInt(json['sortOrder']),
      minimumHourlyRate: rateLimits.containsKey('minimumHourlyRate')
          ? asDouble(rateLimits['minimumHourlyRate'])
          : null,
      maximumHourlyRate: rateLimits.containsKey('maximumHourlyRate')
          ? asDouble(rateLimits['maximumHourlyRate'])
          : null,
      currencyCode: asText(rateLimits['currency']),
      currencySymbol: asText(rateLimits['symbol']),
    );
  }

  /// Maps a backend slug — or, failing that, its icon name — onto a Material
  /// glyph. Both are checked because the two vocabularies do not always agree:
  /// "cleaning" arrives with the icon "sparkles", and a new trade may land with
  /// a slug this build has never seen but an icon it recognises.
  static IconData iconFor(String slug, {String iconName = ''}) {
    final String key = slug.toLowerCase().replaceAll('-', '_');
    switch (key) {
      case 'electrician':
      case 'electrical':
        return Icons.bolt_rounded;
      case 'plumbing':
      case 'plumber':
        return Icons.plumbing_rounded;
      case 'painter':
      case 'painting':
        return Icons.format_paint_rounded;
      case 'carpentry':
      case 'carpenter':
        return Icons.handyman_rounded;
      case 'moving':
      case 'movers':
        return Icons.local_shipping_outlined;
      case 'gardening':
      case 'landscaping':
        return Icons.park_outlined;
      case 'general_repair':
      case 'repair':
        return Icons.home_repair_service_outlined;
      case 'cleaning':
        return Icons.auto_awesome_outlined;
      case 'handyman':
        return Icons.description_outlined;
      case 'assembly':
      case 'furniture_assembly':
        return Icons.chair_outlined;
      case 'appliance':
      case 'appliance_repair':
        return Icons.kitchen_outlined;
      case 'ac':
      case 'hvac':
      case 'air_conditioning':
        return Icons.ac_unit_rounded;
      case 'pest_control':
        return Icons.pest_control_outlined;
      case 'ceiling_fan_installation':
        return Icons.mode_fan_off_outlined;
    }
    return _iconForName(iconName);
  }

  static IconData _iconForName(String iconName) {
    switch (iconName.toLowerCase().replaceAll('-', '_')) {
      case 'sparkles':
      case 'sparkle':
        return Icons.auto_awesome_outlined;
      case 'bolt':
      case 'zap':
        return Icons.bolt_rounded;
      case 'wrench':
      case 'tool':
        return Icons.build_outlined;
      case 'fan':
        return Icons.mode_fan_off_outlined;
      case 'paint':
      case 'brush':
        return Icons.format_paint_rounded;
      case 'truck':
        return Icons.local_shipping_outlined;
      case 'leaf':
      case 'tree':
        return Icons.park_outlined;
      case 'hammer':
        return Icons.handyman_rounded;
      case 'home':
      case 'house':
        return Icons.home_repair_service_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
