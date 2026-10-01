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

/// Paying the tasker in person. Nothing is charged in the app: the tasker's
/// acceptance confirms the booking straight away, with no payment step.
///
/// Its words stay English here and are translated where the row is drawn: a
/// payment method is built by view models that have no `BuildContext`, and
/// one held as a constant cannot carry a translation.
const PaymentMethod cashPaymentMethod = PaymentMethod(
  id: 'cash',
  label: 'Cash',
  subtitle: 'Pay your tasker in person when the job is done',
  icon: Icons.payments_outlined,
);
