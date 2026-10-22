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

enum DisputeFilter { all, active, closed }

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

  DisputeFilter _disputeFilter = DisputeFilter.all;
  DisputeFilter get disputeFilter => _disputeFilter;

  /// The disputes the chosen filter lets through: still being handled, or
  /// finished (resolved, closed, withdrawn).
  List<Dispute> get visibleDisputes => switch (_disputeFilter) {
    DisputeFilter.all => _disputeList,
    DisputeFilter.active => _disputeList.where((d) => d.isActive).toList(),
    DisputeFilter.closed => _disputeList.where((d) => !d.isActive).toList(),
  };

  void filterDisputes(DisputeFilter filter) {
    if (_disputeFilter == filter) return;
    _disputeFilter = filter;
    _notify();
  }

  bool _loading = true;
  bool get loading => _loading && _tickets.isEmpty && _disputeList.isEmpty;

  String _loadError = '';
  String get loadError => _loadError;

  // ---------------------------------------------------------------------------
  // Live chat with the support team.

  /// Whether an admin has live chat switched on. Assumed on until the backend
  /// says otherwise — it refuses a live chat itself when it is off, so the
  /// worst a wrong guess costs is that refusal.
  bool _liveChatEnabled = true;
  bool get liveChatEnabled => _liveChatEnabled;

  bool _startingChat = false;
  bool get startingChat => _startingChat;

  /// The customer's live chat that is still going, to return to rather than
  /// opening a second one. The list is newest first.
  SupportTicket? get activeLiveChat {
    for (final SupportTicket ticket in _tickets) {
      if (ticket.isLiveChat && !ticket.status.isFinished) return ticket;
    }
    return null;
  }

  /// Opens a live chat whose first message is [message]. Null, with
  /// [startError] set, when it could not be opened.
  Future<SupportTicket?> startLiveChat(
    String message, {
    required String subject,
  }) async {
    final String text = message.trim();
    if (_startingChat || text.isEmpty) return null;
    _startingChat = true;
    _startError = '';
    _notify();
    try {
      final SupportTicket ticket = await _support.create(
        category: SupportCategory.other,
        subject: subject,
        description: text,
        liveChat: true,
      );
      _tickets = [ticket, ..._tickets.where((t) => t.id != ticket.id)];
      return ticket;
    } catch (e) {
      final ApiError error = ApiError.from(e);
      // Switched off since the screen opened: say so, and stop offering it.
      if (error.statusCode == 409) _liveChatEnabled = false;
      _startError = error.displayMessage.isEmpty
          ? appText.errLiveChatNotStarted
          : error.displayMessage;
      return null;
    } finally {
      _startingChat = false;
      _notify();
    }
  }

  String _startError = '';
  String get startError => _startError;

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
      // Whether live chat is on is a nicety: failing to read it leaves the
      // last answer standing rather than failing the screen.
      _support
          .liveChatEnabled()
          .then((bool enabled) {
            _liveChatEnabled = enabled;
            _notify();
          })
          .catchError((Object e) {
            log(
              ApiError.from(e).displayMessage,
              name: 'liveChatEnabled | SupportViewModel',
            );
          });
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
