import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Disputes/model/dispute.dart';
import 'package:latache/Support/model/support_ticket.dart';
import 'package:latache/core/realtime/realtime_service.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/services/disputes_service.dart';
import 'package:latache/services/support_service.dart';

/// Backs the Help & Support hub: the customer's support requests and their
/// disputes, in one place.
class SupportViewModel extends ChangeNotifier {
  SupportViewModel({
    SupportService? support,
    DisputesService? disputes,
    RealtimeService? realtime,
  }) : _support = support ?? SupportService(FlutterDio()),
       _disputes = disputes ?? DisputesService(FlutterDio()),
       _realtime = realtime ?? RealtimeService.shared;

  final SupportService _support;
  final DisputesService _disputes;
  final RealtimeService _realtime;

  StreamSubscription<void>? _reconnects;
  bool _disposed = false;

  List<SupportTicket> _tickets = const [];
  List<SupportTicket> get tickets => _tickets;

  List<Dispute> _disputeList = const [];
  List<Dispute> get disputes => _disputeList;

  bool _loading = true;
  bool get loading => _loading && _tickets.isEmpty && _disputeList.isEmpty;

  String _loadError = '';
  String get loadError => _loadError;

  void init() {
    _reconnects = _realtime.reconnected.listen((_) => load());
    load();
  }

  /// Both lists at once. Disputes failing to load costs that section only.
  Future<void> load() async {
    _loading = true;
    _loadError = '';
    _notify();
    try {
      final List<Object> results = await Future.wait<Object>([
        _support.tickets(),
        _disputes.mine().catchError((Object e) {
          log(
            ApiError.from(e).displayMessage,
            name: 'disputes | SupportViewModel',
          );
          return _disputeList;
        }),
      ]);
      _tickets = results[0] as List<SupportTicket>;
      _disputeList = results[1] as List<Dispute>;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      _loadError = error.displayMessage.isEmpty
          ? appText.errSupportRequestsNotLoaded
          : error.displayMessage;
    } finally {
      _loading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnects?.cancel();
    super.dispose();
  }
}
