import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Tasker/model/booked_task.dart';
import 'package:latache/Tasker/model/previous_tasker.dart';
import 'package:latache/Tasker/model/task_reminder.dart';
import 'package:latache/Tasker/model/task_review.dart';
import 'package:latache/Tasker/model/task_stats.dart';
import 'package:latache/core/shared_prefs.dart';

/// The three segments under the reminder card.
enum TaskSegment { booked, history, reviews }

/// Backs the Tasks tab: header stats, the next-task reminder, the
/// booked/history/reviews segments and the previously-hired list.
///
/// The data is seeded locally for now. When the endpoints land, swap the
/// bodies of the `_fetch*` methods for API calls — the view does not change.
class TaskerViewModel extends ChangeNotifier {
  late TaskerView _taskerView;
  final SharedPrefs _sharedPrefs = SharedPrefs();

  void init({required TaskerView taskerView}) {
    taskerView.setViewModel(this);
    _taskerView = taskerView;
    // `init` runs from the view's `initState`, so the first `notifyListeners`
    // would land mid-build. Deferring to after the frame keeps the loading
    // state honest without marking the provider dirty while it is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  bool _loading = true;
  bool get loading => _loading;

  void setLoading(bool loading) {
    _loading = loading;
    notifyListeners();
  }

  String _userName = '';
  String get userName => _userName;

  double _balance = 0;
  double get balance => _balance;

  TaskStats _stats = TaskStats.empty;
  TaskStats get stats => _stats;

  TaskReminder? _reminder;
  TaskReminder? get reminder => _reminder;

  List<BookedTask> _tasks = const [];
  List<TaskReview> _reviews = const [];
  List<PreviousTasker> _previousTaskers = const [];

  List<TaskReview> get reviews => _reviews;
  List<PreviousTasker> get previousTaskers => _previousTaskers;

  /// Upcoming bookings — the "Booked Tasks" segment.
  List<BookedTask> get bookedTasks =>
      _tasks.where((t) => t.isUpcoming).toList();

  /// Everything already finished or cancelled — the "History" segment.
  List<BookedTask> get historyTasks =>
      _tasks.where((t) => !t.isUpcoming).toList();

  /// The list the currently selected segment should render. Reviews have
  /// their own shape, so that segment is handled separately in the view.
  List<BookedTask> get visibleTasks =>
      _segment == TaskSegment.history ? historyTasks : bookedTasks;

  TaskSegment _segment = TaskSegment.booked;
  TaskSegment get segment => _segment;

  void setSegment(TaskSegment segment) {
    if (segment == _segment) return;
    _segment = segment;
    notifyListeners();
  }

  Future<void> load() async {
    try {
      setLoading(true);
      _userName = await _greetingName();
      _balance = await _fetchBalance();
      _stats = await _fetchStats();
      _tasks = await _fetchTasks();
      _reminder = _nextReminder();
      _reviews = await _fetchReviews();
      _previousTaskers = await _fetchPreviousTaskers();
    } catch (e) {
      log(e.toString(), name: 'load | catch | TaskerViewModel');
      _taskerView.showError('Could not load your tasks');
    } finally {
      setLoading(false);
    }
  }

  /// The greeting is cosmetic, so a storage hiccup falls back to a neutral
  /// name instead of taking the whole screen down with it.
  Future<String> _greetingName() async {
    try {
      // Bounded so a stalled storage read cannot hold the screen in its
      // loading state indefinitely.
      final Object? stored = await _sharedPrefs.getSignInName().timeout(
        const Duration(seconds: 5),
      );
      final String name = (stored ?? '').toString();
      return name.isEmpty ? 'there' : name;
    } catch (e) {
      log(e.toString(), name: '_greetingName | catch');
      return 'there';
    }
  }

  /// Pull-to-refresh on the Tasks tab.
  Future<void> refresh() => load();

  /// The soonest upcoming booking drives the reminder card, so it stays
  /// correct as bookings are added or completed.
  TaskReminder? _nextReminder() {
    final List<BookedTask> upcoming = bookedTasks
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    if (upcoming.isEmpty) return null;
    final BookedTask next = upcoming.first;
    return TaskReminder(
      taskId: next.id,
      taskerName: next.taskerName.split(' ').first,
      service: next.service,
      scheduledAt: next.scheduledAt,
    );
  }

  /// Actions on the reminder card. They only report back for now; wire them
  /// to chat / tracking / notification endpoints when those exist.
  Future<void> sendReminder() async {
    final TaskReminder? current = _reminder;
    if (current == null) return;
    _taskerView.showSuccess('Reminder sent to ${current.taskerName}');
  }

  Future<double> _fetchBalance() async => 1245.50;

  Future<TaskStats> _fetchStats() async => const TaskStats(
    totalBookings: 12,
    averageRating: 4.8,
    completionRate: 85,
  );

  Future<List<BookedTask>> _fetchTasks() async => [
    BookedTask(
      id: '1',
      service: 'Electrician',
      taskerName: 'Marcus Jensen',
      scheduledAt: DateTime(2025, 2, 6, 10, 0),
    ),
    BookedTask(
      id: '2',
      service: 'Plumbing',
      taskerName: 'Ahmed Al-Farsi',
      scheduledAt: DateTime(2025, 5, 6, 14, 0),
    ),
    BookedTask(
      id: '3',
      service: 'Cleaning',
      taskerName: 'Sarah Thompson',
      scheduledAt: DateTime(2025, 8, 6, 9, 0),
    ),
    BookedTask(
      id: '4',
      service: 'Painting',
      taskerName: 'Carlos Rivera',
      scheduledAt: DateTime(2025, 12, 6, 11, 0),
    ),
    BookedTask(
      id: '5',
      service: 'Carpentry',
      taskerName: 'Omar Haddad',
      scheduledAt: DateTime(2024, 11, 18, 15, 30),
      status: TaskStatus.completed,
    ),
    BookedTask(
      id: '6',
      service: 'Gardening',
      taskerName: 'Daniel Rivera',
      scheduledAt: DateTime(2024, 10, 2, 8, 0),
      status: TaskStatus.cancelled,
    ),
  ];

  Future<List<TaskReview>> _fetchReviews() async => [
    TaskReview(
      id: '1',
      taskerName: 'Omar Haddad',
      service: 'Carpentry',
      rating: 5,
      comment:
          'Turned up on time, cleaned up after himself and the shelves are '
          'perfectly level. Would book again.',
      createdAt: DateTime(2024, 11, 19),
    ),
    TaskReview(
      id: '2',
      taskerName: 'Marcus Jensen',
      service: 'Electrician',
      rating: 4.5,
      comment: 'Quick diagnosis on the fuse box and fair on the price.',
      createdAt: DateTime(2024, 9, 8),
    ),
  ];

  Future<List<PreviousTasker>> _fetchPreviousTaskers() async => [
    PreviousTasker(
      id: '1',
      name: 'Marcus Jensen',
      profession: 'Electrician',
      hiredOn: DateTime(2025, 2, 1),
      photoUrl: 'https://i.pravatar.cc/150?img=12',
    ),
    PreviousTasker(
      id: '2',
      name: 'Ahmed Al-Farsi',
      profession: 'Plumber',
      hiredOn: DateTime(2025, 1, 15),
      photoUrl: 'https://i.pravatar.cc/150?img=33',
    ),
    PreviousTasker(
      id: '3',
      name: 'Sarah Thompson',
      profession: 'Cleaner',
      hiredOn: DateTime(2024, 12, 20),
      photoUrl: 'https://i.pravatar.cc/150?img=45',
    ),
    PreviousTasker(
      id: '4',
      name: 'Carlos Rivera',
      profession: 'Painter',
      hiredOn: DateTime(2024, 12, 5),
      photoUrl: 'https://i.pravatar.cc/150?img=15',
    ),
  ];
}
