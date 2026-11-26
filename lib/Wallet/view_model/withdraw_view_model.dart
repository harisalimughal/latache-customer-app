import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latache/Wallet/model/wallet_withdrawal.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/wallet_service.dart';

/// Backs the Withdraw screen: past requests, and sending a new one.
class WithdrawViewModel extends ChangeNotifier {
  WithdrawViewModel({WalletService? service})
    : _service = service ?? WalletService(FlutterDio());

  final WalletService _service;

  List<WalletWithdrawal> _history = const [];
  List<WalletWithdrawal> get history => _history;

  bool _loading = false;
  bool get loading => _loading;

  bool _sending = false;
  bool get sending => _sending;

  /// The backend has withdrawals switched off (503
  /// WALLET_WITHDRAWAL_EXECUTION_NOT_CONFIGURED).
  bool _unavailable = false;
  bool get unavailable => _unavailable;

  /// One key per attempt: a retry after a dropped connection reuses it, so the
  /// money is never held twice. A new attempt gets a new one.
  String _attemptKey = _newKey();

  static String _newKey() =>
      'withdrawal-${DateTime.now().microsecondsSinceEpoch}-'
      '${math.Random().nextInt(1 << 32).toRadixString(16)}';

  bool _disposed = false;

  Future<void> load() async {
    _loading = true;
    _notify();
    try {
      _history = await _service.withdrawals();
    } catch (_) {
      // The form still works without the history.
    } finally {
      _loading = false;
      _notify();
    }
  }

  /// Sends the request. Returns null when it went through, else what to show.
  Future<String?> submit(WithdrawalRequest request) async {
    if (_sending) return null;
    _sending = true;
    _notify();
    try {
      final WalletWithdrawal made = await _service.requestWithdrawal(
        request,
        idempotencyKey: _attemptKey,
      );
      _history = [made, ..._history.where((w) => w.id != made.id)];
      _attemptKey = _newKey();
      return null;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      if (error.statusCode == 503 ||
          error.code == 'WALLET_WITHDRAWAL_EXECUTION_NOT_CONFIGURED') {
        _unavailable = true;
      } else {
        // The backend refused this one: a corrected attempt is a new one.
        if ((error.statusCode ?? 0) >= 400 && (error.statusCode ?? 0) < 500) {
          _attemptKey = _newKey();
        }
      }
      return error.displayMessage;
    } finally {
      _sending = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
