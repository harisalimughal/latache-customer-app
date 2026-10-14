import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Who the dashboard is greeting.
@immutable
class DashboardCustomer {
  const DashboardCustomer({
    this.id = '',
    this.firstName = '',
    this.photoUrl = '',
    this.accountStatus = '',
  });

  final String id;

  /// The greeting is on first-name terms — "Welcome Back, Sarah" — which is
  /// the only name this endpoint sends.
  final String firstName;
  final String photoUrl;

  /// "active", "suspended", … Not shown yet; kept so a restricted account can
  /// be told it is restricted rather than silently failing its next booking.
  final String accountStatus;

  bool get isActive => accountStatus.isEmpty || accountStatus == 'active';

  static const DashboardCustomer none = DashboardCustomer();

  factory DashboardCustomer.fromJson(Map<String, dynamic> json) =>
      DashboardCustomer(
        id: asText(json['id']),
        firstName: asText(json['firstName']),
        photoUrl: asText(json['profilePicture']),
        accountStatus: asText(json['accountStatus']),
      );

  static DashboardCustomer read(Object? value) => value is Map
      ? DashboardCustomer.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// The balance behind the "Current Balance" card.
@immutable
class DashboardWallet {
  const DashboardWallet({
    this.availableBalance = 0,
    this.currency = Currency.fallback,
  });

  final double availableBalance;
  final Currency currency;

  /// "$1,245.50" — grouped and to the cent, the way the card prints it.
  String get balanceLabel => NumberFormat.currency(
    symbol: currency.symbol,
    decimalDigits: 2,
  ).format(availableBalance);

  static const DashboardWallet none = DashboardWallet();

  factory DashboardWallet.fromJson(Map<String, dynamic> json) =>
      DashboardWallet(
        availableBalance: asDouble(json['availableBalance']),
        currency: Currency.fromCode(asText(json['currency'])),
      );

  static DashboardWallet read(Object? value) => value is Map
      ? DashboardWallet.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// The headline numbers: what the Tasks tab's three tiles state.
///
/// These are the backend's own figures. The Tasks tab used to derive its tiles
/// from the booking buckets, which meant "Avg. Rating" was really the average
/// rating *of the taskers hired* — the closest thing available at the time.
/// [averageRatingGiven] is the number that tile was always meant to show.
@immutable
class DashboardMetrics {
  const DashboardMetrics({
    this.activeTasks = 0,
    this.completedTasks = 0,
    this.favoriteTaskers = 0,
    this.averageRatingGiven = 0,
    this.taskCompletionPercent = 0,
  });

  final int activeTasks;
  final int completedTasks;
  final int favoriteTaskers;

  /// The average of the ratings this customer has *given*, out of five.
  final double averageRatingGiven;

  /// Whole or fractional percent, e.g. `92.3`.
  final double taskCompletionPercent;

  /// Whether the backend actually reported anything. An all-zero block is
  /// indistinguishable from a missing one, so a brand-new account and a failed
  /// call both fall back to the locally derived figures.
  bool get isEmpty =>
      activeTasks == 0 &&
      completedTasks == 0 &&
      favoriteTaskers == 0 &&
      averageRatingGiven == 0 &&
      taskCompletionPercent == 0;

  /// "92%" — the tile has no room for a decimal.
  int get completionPercentRounded => taskCompletionPercent.round();

  static const DashboardMetrics none = DashboardMetrics();

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) =>
      DashboardMetrics(
        activeTasks: asInt(json['activeTasks']),
        completedTasks: asInt(json['completedTasks']),
        favoriteTaskers: asInt(json['favoriteTaskers']),
        averageRatingGiven: asDouble(json['averageRatingGiven']),
        taskCompletionPercent: asDouble(json['taskCompletionPercent']),
      );

  static DashboardMetrics read(Object? value) => value is Map
      ? DashboardMetrics.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// The next booking, as the dashboard summarises it.
///
/// A flatter shape than the [Booking] `GET /api/bookings/next` returns — no
/// verification, timing or payment breakdown — so the two are kept as separate
/// types rather than one pretending to be the other. The Tasks tab's reminder
/// card uses the richer one; this is here for anything on the dashboard that
/// only needs the headline.
@immutable
class DashboardNextTask {
  const DashboardNextTask({
    this.id = '',
    this.status = BookingStatus.unknown,
    this.date = '',
    this.startTime = '',
    this.endTime = '',
    this.service = const TaskerService(id: '', name: '', slug: ''),
    this.taskerId = '',
    this.taskerName = '',
    this.taskerPhotoUrl = '',
    this.taskerRating = 0,
    this.paymentStatus = '',
  });

  final String id;
  final BookingStatus status;

  /// "YYYY-MM-DD" and "HH:mm", as sent.
  final String date;
  final String startTime;
  final String endTime;

  final TaskerService service;

  /// Flattened here rather than nested, because this payload's `tasker` block
  /// carries only these four fields.
  final String taskerId;
  final String taskerName;
  final String taskerPhotoUrl;
  final double taskerRating;

  final String paymentStatus;

  bool get isEmpty => id.isEmpty;

  /// The date and start time as one moment, or null when either is missing.
  DateTime? get scheduledAt {
    final DateTime? day = DateTime.tryParse(date);
    if (day == null) return null;
    final List<String> parts = startTime.split(':');
    final int hour = parts.isEmpty ? 0 : (int.tryParse(parts[0]) ?? 0);
    final int minute = parts.length < 2 ? 0 : (int.tryParse(parts[1]) ?? 0);
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  String get taskerFirstName {
    final String trimmed = taskerName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static const DashboardNextTask none = DashboardNextTask();

  factory DashboardNextTask.fromJson(Map<String, dynamic> json) {
    final Object? rawTasker = json['tasker'];
    final Map<String, dynamic> tasker = rawTasker is Map
        ? Map<String, dynamic>.from(rawTasker)
        : const {};

    return DashboardNextTask(
      id: asText(json['id']),
      status: BookingStatusX.from(asText(json['status'])),
      date: asText(json['date']),
      startTime: asText(json['startTime']),
      endTime: asText(json['endTime']),
      service: TaskerService.read(json['service']),
      taskerId: asText(tasker['id']),
      taskerName: asText(tasker['name']),
      taskerPhotoUrl: asText(tasker['profilePicture']),
      taskerRating: asDouble(tasker['rating']),
      paymentStatus: asText(json['paymentStatus']),
    );
  }

  static DashboardNextTask? read(Object? value) {
    if (value is! Map) return null;
    final DashboardNextTask task = DashboardNextTask.fromJson(
      Map<String, dynamic>.from(value),
    );
    return task.isEmpty ? null : task;
  }
}

/// One bar of the spend history: `{"month": "2026-02", "amount": 108.9,
/// "currency": "USD"}`.
@immutable
class MonthlySpend {
  const MonthlySpend({
    this.month = '',
    this.amount = 0,
    this.currency = Currency.fallback,
  });

  /// "YYYY-MM", as sent.
  final String month;
  final double amount;
  final Currency currency;

  /// "Feb 2026" — the month read back for an axis label. Falls back to the raw
  /// value for anything that is not a month.
  String get label {
    final DateTime? parsed = DateTime.tryParse('$month-01');
    if (parsed == null) return month;
    return DateFormat('MMM yyyy').format(parsed);
  }

  String get amountLabel => currency.formatExact(amount);

  factory MonthlySpend.fromJson(Map<String, dynamic> json) => MonthlySpend(
    month: asText(json['month']),
    amount: asDouble(json['amount']),
    currency: Currency.fromCode(asText(json['currency'])),
  );
}

/// The answer to `GET /api/dashboard/overview` — everything the dashboard
/// needs about the customer in one call.
///
/// It replaces three local sources on the Home tab: the greeting name read out
/// of shared preferences, the seeded wallet balance, and the Tasks tab's
/// derived stat tiles.
@immutable
class DashboardOverview {
  const DashboardOverview({
    this.customer = DashboardCustomer.none,
    this.wallet = DashboardWallet.none,
    this.metrics = DashboardMetrics.none,
    this.nextTask,
    this.recentBookings = const [],
    this.monthlySpend = const [],
  });

  final DashboardCustomer customer;
  final DashboardWallet wallet;
  final DashboardMetrics metrics;

  /// Null when the customer has nothing coming up.
  final DashboardNextTask? nextTask;

  /// Parsed when the backend sends booking objects. The documented sample
  /// sends `["sample-value"]` — a placeholder rather than a shape — so
  /// anything that is not an object is skipped instead of guessed at, and this
  /// list is simply empty against that payload.
  final List<Booking> recentBookings;

  final List<MonthlySpend> monthlySpend;

  /// Total spent across the reported months, for a "this year" reading.
  double get totalSpend =>
      monthlySpend.fold(0, (sum, month) => sum + month.amount);

  static const DashboardOverview empty = DashboardOverview();

  factory DashboardOverview.fromJson(Map<String, dynamic> json) {
    final Object? bookings = json['recentBookings'];
    final Object? spend = json['monthlySpend'];

    return DashboardOverview(
      customer: DashboardCustomer.read(json['customer']),
      wallet: DashboardWallet.read(json['wallet']),
      metrics: DashboardMetrics.read(json['metrics']),
      nextTask: DashboardNextTask.read(json['nextTask']),
      recentBookings: [
        if (bookings is List)
          for (final entry in bookings)
            if (entry is Map)
              Booking.fromJson(Map<String, dynamic>.from(entry)),
      ],
      monthlySpend: [
        if (spend is List)
          for (final entry in spend)
            if (entry is Map)
              MonthlySpend.fromJson(Map<String, dynamic>.from(entry)),
      ],
    );
  }
}
