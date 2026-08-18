import 'package:flutter/material.dart';

/// One tile in the "Service Categories" grid.
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;

  /// Icons are picked locally by [id] so the API only has to send the slug.
  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    final String id = (json['id'] ?? '').toString();
    return ServiceCategory(
      id: id,
      label: (json['label'] ?? '').toString(),
      icon: iconFor(id),
    );
  }

  static IconData iconFor(String id) {
    switch (id) {
      case 'electrician':
        return Icons.bolt_rounded;
      case 'plumbing':
        return Icons.plumbing_rounded;
      case 'painter':
        return Icons.format_paint_rounded;
      case 'carpentry':
        return Icons.handyman_rounded;
      case 'moving':
        return Icons.local_shipping_outlined;
      case 'gardening':
        return Icons.park_outlined;
      case 'general_repair':
        return Icons.home_repair_service_outlined;
      case 'cleaning':
        return Icons.auto_awesome_outlined;
      case 'handyman':
        return Icons.description_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
