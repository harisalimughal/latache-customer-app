import 'package:flutter/foundation.dart';
import 'package:latache/Wallet/model/payment_record.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/payment_history_service.dart';

/// State behind the payment history: one kind at a time, a page at a time.
class PaymentHistoryViewModel extends ChangeNotifier {
  PaymentHistoryViewModel({PaymentHistoryService? service})
    : _service = service ?? PaymentHistoryService(FlutterDio());

  final PaymentHistoryService _service;

  PaymentKind _kind = PaymentKind.all;
  PaymentKind get kind => _kind;

  List<PaymentRecord> _records = const [];
  List<PaymentRecord> get records => _records;

  int _page = 0;
  bool _hasMore = false;
  bool get hasMore => _hasMore;

  bool _loading = false;
  bool get loading => _loading;

  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  /// The first page could not be read and there is nothing older to show.
  bool _failed = false;
  bool get failed => _failed;

  /// A later page could not be read; the list so far is still good.
  bool _moreFailed = false;
  bool get moreFailed => _moreFailed;

  /// Bumped on every reload, so an answer for a filter the customer has since
  /// switched away from is dropped rather than drawn under the wrong chip.
  int _generation = 0;

  Future<void> load() async {
    final int generation = ++_generation;
    _loading = true;
    _failed = false;
    _moreFailed = false;
    notifyListeners();
    try {
      final page = await _service.records(kind: _kind);
      if (generation != _generation) return;
      _records = page.items;
      _page = page.page;
      _hasMore = page.hasMore;
    } catch (_) {
      if (generation != _generation) return;
      _failed = _records.isEmpty;
      _moreFailed = _records.isNotEmpty;
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    final int generation = _generation;
    _loadingMore = true;
    _moreFailed = false;
    notifyListeners();
    try {
      final page = await _service.records(kind: _kind, page: _page + 1);
      if (generation != _generation) return;
      _records = [..._records, ...page.items];
      _page = page.page;
      _hasMore = page.hasMore;
    } catch (_) {
      if (generation != _generation) return;
      _moreFailed = true;
    } finally {
      if (generation == _generation) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> setKind(PaymentKind kind) {
    if (kind == _kind) return Future<void>.value();
    _kind = kind;
    _records = const [];
    _hasMore = false;
    return load();
  }
}
