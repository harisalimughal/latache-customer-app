import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// A request to send wallet money to the customer's bank
/// (`/payments/wallet/withdrawals`). Latache reviews each one before the
/// transfer is made.
class WalletWithdrawal {
  const WalletWithdrawal({
    required this.id,
    required this.amount,
    required this.status,
    this.destination = '',
    this.failureReason = '',
    this.requestedAt,
    this.processedAt,
  });

  final String id;
  final Money amount;

  /// pending_review | processing | paid | failed | rejected | cancelled.
  final String status;

  /// The bank account, masked ("MA64 •••• 1234").
  final String destination;
  final String failureReason;
  final DateTime? requestedAt;
  final DateTime? processedAt;

  bool get isPaid => status == 'paid';
  bool get isWaiting => status == 'pending_review' || status == 'processing';
  bool get isUnsuccessful =>
      status == 'failed' || status == 'rejected' || status == 'cancelled';

  factory WalletWithdrawal.fromJson(Map<String, dynamic> json) =>
      WalletWithdrawal(
        id: asText(json['id']),
        amount: Money.read(json['amount']),
        status: asText(json['status']),
        destination: asText(json['destination']),
        failureReason: asText(json['failureReason']),
        requestedAt: DateTime.tryParse(asText(json['requestedAt']))?.toLocal(),
        processedAt: DateTime.tryParse(asText(json['processedAt']))?.toLocal(),
      );
}

/// What the customer typed to withdraw.
class WithdrawalRequest {
  const WithdrawalRequest({
    required this.amount,
    required this.accountHolderName,
    required this.iban,
    this.bankName = '',
  });

  final double amount;
  final String accountHolderName;

  /// IBAN, or a 24-digit Moroccan RIB, without spaces.
  final String iban;
  final String bankName;

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'accountHolderName': accountHolderName.trim(),
    'iban': iban,
    if (bankName.trim().isNotEmpty) 'bankName': bankName.trim(),
  };

  /// Spaces and dashes dropped, letters upper-cased: how banks print it is not
  /// how the API wants it.
  static String clean(String raw) =>
      raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  /// An IBAN (two letters, two check digits, up to 30 more) or a Moroccan RIB
  /// (24 digits). The backend checks it properly; this catches typos early.
  static bool looksValid(String raw) {
    final String v = clean(raw);
    return RegExp(r'^\d{24}$').hasMatch(v) ||
        RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$').hasMatch(v);
  }
}
