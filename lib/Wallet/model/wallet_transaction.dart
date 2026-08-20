import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Where a transaction got to. Anything not [completed] is still shown, so a
/// pending top-up does not look like money that vanished.
enum TransactionStatus { completed, pending, failed }

extension TransactionStatusX on TransactionStatus {
  String get label => switch (this) {
    TransactionStatus.completed => 'Completed',
    TransactionStatus.pending => 'Pending',
    TransactionStatus.failed => 'Failed',
  };
}

/// One line in "Recent Transactions".
///
/// The sign of [amount] is the single source of truth for direction: it picks
/// the arrow, the colour and the leading + or -, so a credit can never be
/// drawn as a debit.
@immutable
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.createdAt,
    this.status = TransactionStatus.completed,
  });

  final String id;
  final String title;

  /// Positive for money in, negative for money out.
  final double amount;
  final DateTime createdAt;
  final TransactionStatus status;

  bool get isCredit => amount >= 0;

  String get formattedAmount {
    final String money = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    ).format(amount.abs());
    return '${isCredit ? '+' : '-'}$money';
  }

  String get formattedDate => DateFormat('MMMM dd, yyyy').format(createdAt);

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        amount: double.tryParse('${json['amount']}') ?? 0,
        createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
        status: TransactionStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => TransactionStatus.completed,
        ),
      );
}
