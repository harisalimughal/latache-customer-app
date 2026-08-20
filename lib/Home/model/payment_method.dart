import 'package:flutter/material.dart';

/// One row in the "Payment Method" picker on the cost estimate screen.
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    this.enabled = true,
  });

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;

  /// A method the user has not set up yet still shows in the list, greyed and
  /// unselectable, so they can see it exists.
  final bool enabled;
}
