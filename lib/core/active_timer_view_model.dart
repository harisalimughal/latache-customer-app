import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/Tasker/model/task_live.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/services/task_service.dart';

/// A job whose clock is running (or paused) right now, as the floating timer
/// shows it: enough to say which one, and to count on from.
@immutable
class ActiveTimer {
  const ActiveTimer({
    required this.bookingId,
    required this.serviceName,
    required this.taskerName,
    required this.photoUrl,
    required this.initials,
    required this.timer,
  });

  final String bookingId;
  final String serviceName;
  final String taskerName;
  final String photoUrl;
  final String initials;
  final TaskTimer timer;
}

/// Which of the customer's jobs has its timer running, wherever they are in the
/// app, so a floating timer can say so and take them back to it.
///
/// Read from `GET /api/bookings?bucket=ongoing`, then `GET .../timer` for the
/// job in progress. It is refreshed on a slow beat, when a booking notification
/// arrives and when the app comes back; the clock itself is counted on the
/// phone between those.
class ActiveTimerViewModel extends ChangeNotifier {
  ActiveTimerViewModel({BookingsService? bookings, TaskService? tasks})
    : _bookings = bookings ?? BookingsService(FlutterDio()),
      _tasks = tasks ?? TaskService(FlutterDio());

  final BookingsService _bookings;
  final TaskService _tasks;

  /// Every job whose clock is running or paused, in the order the server gives
  /// them. A customer can have more than one at a time.
  List<ActiveTimer> _timers = const [];
  List<ActiveTimer> get timers => _timers;

  /// The first of them, or null.
  ActiveTimer? get current => _timers.isEmpty ? null : _timers.first;

  /// The job whose own screen is open: the floating timer has nothing to add
  /// there, so it steps aside.
  String? _viewing;
  String? get viewing => _viewing;

  /// The timers worth floating: all of them but the one whose own screen is
  /// open.
  List<ActiveTimer> get visibleTimers => [
    for (final ActiveTimer timer in _timers)
      if (timer.bookingId != _viewing) timer,
  ];

  /// The floating timer is shown: there is a running job that is not the one on
  /// screen.
  bool get visible => visibleTimers.isNotEmpty;

  void setViewing(String? bookingId) {
    if (_viewing == bookingId) return;
    _viewing = bookingId;
    notifyListeners();
  }

  bool _busy = false;

  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final BookingPage page = await _bookings.bookings(
        BookingBucket.ongoing,
        limit: 5,
      );
      final List<Booking> running = _running(page.bookings);
      if (running.isEmpty) {
        _set(const []);
        return;
      }
      // Each job's clock is read on its own, together: one slow answer does not
      // hold the others back.
      final List<ActiveTimer> found = await Future.wait([
        for (final Booking booking in running)
          _tasks.timer(booking.id).then(
            (TaskTimer timer) => ActiveTimer(
              bookingId: booking.id,
              serviceName: booking.serviceName,
              taskerName: booking.counterparty.name,
              photoUrl: booking.counterparty.photoUrl,
              initials: booking.counterparty.initials,
              timer: timer,
            ),
          ),
      ]);
      _set(found);
    } catch (e) {
      // A missed refresh keeps what is shown; the next one corrects it.
      log(e.toString(), name: 'refresh | ActiveTimerViewModel');
    } finally {
      _busy = false;
    }
  }

  static List<Booking> _running(List<Booking> bookings) => [
    for (final Booking booking in bookings)
      if (booking.status == BookingStatus.inProgress &&
          (booking.timing.timerStatus == 'running' ||
              booking.timing.timerStatus == 'paused'))
        booking,
  ];

  void _set(List<ActiveTimer> value) {
    _timers = value;
    notifyListeners();
  }

  /// Signed out: nothing to show.
  void clear() {
    if (_timers.isEmpty) return;
    _set(const []);
  }
}
