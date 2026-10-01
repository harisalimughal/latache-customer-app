import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// The live side of one booking: where the tasker is, how long they have been
/// working, the proofs and codes that start and finish the job, and what the
/// job has been charged. Each comes from its own endpoint, and each is pushed
/// over the socket when it changes.

DateTime? _date(Object? value) {
  final String text = asText(value);
  if (text.isEmpty) return null;
  return DateTime.tryParse(text)?.toLocal();
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

double? _optionalDouble(Object? value) =>
    value == null ? null : double.tryParse('$value');

/// The tasker's last reported position — `booking:location`, or the
/// navigation endpoint's `latestTaskerLocation`.
@immutable
class TaskerPosition {
  const TaskerPosition({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    this.headingDegrees,
    this.capturedAt,
  });

  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final double? headingDegrees;
  final DateTime? capturedAt;

  static TaskerPosition? read(Object? value) {
    final Map<String, dynamic> json = _map(value);
    final double? lat = _optionalDouble(json['lat']);
    final double? lng = _optionalDouble(json['lng']);
    if (lat == null || lng == null) return null;
    return TaskerPosition(
      latitude: lat,
      longitude: lng,
      accuracyMeters: _optionalDouble(json['accuracyM']),
      headingDegrees: _optionalDouble(json['headingDeg']),
      capturedAt: _date(json['capturedAt']),
    );
  }
}

/// `GET /api/bookings/:id/navigation`.
///
/// Distance and ETA are deliberately absent: the backend has no routing
/// provider and does not invent them, so neither does the app.
@immutable
class BookingNavigation {
  const BookingNavigation({
    this.status = '',
    this.destinationLabel = '',
    this.destinationLatitude,
    this.destinationLongitude,
    this.venueAddress = '',
    this.tasker,
  });

  final String status;
  final String destinationLabel;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String venueAddress;
  final TaskerPosition? tasker;

  bool get hasDestination =>
      destinationLatitude != null && destinationLongitude != null;

  BookingNavigation withTasker(TaskerPosition position) => BookingNavigation(
    status: status,
    destinationLabel: destinationLabel,
    destinationLatitude: destinationLatitude,
    destinationLongitude: destinationLongitude,
    venueAddress: venueAddress,
    tasker: position,
  );

  factory BookingNavigation.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> destination = _map(json['destination']);
    return BookingNavigation(
      status: asText(json['status']),
      destinationLabel: asText(destination['label']),
      destinationLatitude: _optionalDouble(destination['lat']),
      destinationLongitude: _optionalDouble(destination['lng']),
      venueAddress: asText(destination['venueAddress']),
      tasker: TaskerPosition.read(json['latestTaskerLocation']),
    );
  }
}

/// `GET /api/bookings/:id/timer` — the billable clock the tasker runs.
///
/// The server states the elapsed time as of the moment it answered, so the
/// app counts on from when that answer arrived ([fetchedAt]) rather than
/// comparing its own clock with the server's start time — a phone whose clock
/// is a minute out would otherwise show a minute of work that never happened.
@immutable
class TaskTimer {
  const TaskTimer({
    this.status = 'not_started',
    this.elapsedSeconds = 0,
    this.startedAt,
    this.pausedAt,
    this.stoppedAt,
    this.authorizedDurationMinutes = 0,
    this.notes = '',
    required this.fetchedAt,
  });

  /// `not_started` / `running` / `paused` / `stopped`.
  final String status;
  final int elapsedSeconds;
  final DateTime? startedAt;
  final DateTime? pausedAt;
  final DateTime? stoppedAt;
  final int authorizedDurationMinutes;
  final String notes;
  final DateTime fetchedAt;

  bool get isRunning => status == 'running';
  bool get isPaused => status == 'paused';
  bool get isStopped => status == 'stopped';
  bool get hasStarted => status != 'not_started';

  /// Worked so far, ticking while the timer runs.
  Duration elapsedAt(DateTime now) {
    final int base = elapsedSeconds;
    if (!isRunning) return Duration(seconds: base);
    final int since = now.difference(fetchedAt).inSeconds;
    return Duration(seconds: base + (since < 0 ? 0 : since));
  }

  /// Past the time the customer authorised — which is what holds the final
  /// payment for the customer's review.
  bool overtimeAt(DateTime now) =>
      authorizedDurationMinutes > 0 &&
      elapsedAt(now).inSeconds > authorizedDurationMinutes * 60;

  factory TaskTimer.fromJson(Map<String, dynamic> json, {DateTime? fetchedAt}) =>
      TaskTimer(
        status: asText(json['status']).isEmpty
            ? 'not_started'
            : asText(json['status']),
        elapsedSeconds: asInt(json['elapsedSeconds']),
        startedAt: _date(json['startedAt']),
        pausedAt: _date(json['pausedAt']),
        stoppedAt: _date(json['stoppedAt']),
        authorizedDurationMinutes: asInt(json['authorizedDurationMinutes']),
        notes: asText(json['notes']),
        fetchedAt: fetchedAt ?? DateTime.now(),
      );
}

/// A photo the tasker attached as proof: at the front door on arrival, or of
/// the finished work.
@immutable
class WorkProof {
  const WorkProof({required this.url, this.kind = '', this.capturedAt});

  final String url;
  final String kind;
  final DateTime? capturedAt;

  static WorkProof? read(Object? value) {
    final Map<String, dynamic> json = _map(value);
    final String url = asText(json['secureUrl']);
    if (url.isEmpty) return null;
    return WorkProof(
      url: url,
      kind: asText(json['kind']),
      capturedAt: _date(json['capturedAt']),
    );
  }
}

/// `GET /api/bookings/:id/work-verification` — the proof-and-code handshake
/// that starts and finishes a verified job.
///
/// 1. The tasker arrives and photographs the front door.
/// 2. The customer checks it and generates a start code, which they read out;
///    the tasker enters it and the billable timer starts.
/// 3. The tasker photographs the finished work, which stops the timer.
/// 4. The customer checks it and generates a completion code; the tasker
///    enters it and the job completes.
@immutable
class WorkVerificationState {
  const WorkVerificationState({
    this.required = false,
    this.status = '',
    this.frontDoor,
    this.startVerifiedAt,
    this.startCodePending = false,
    this.completionProof,
    this.completionCodePending = false,
    this.completionVerifiedAt,
    this.timerStatus = '',
  });

  final bool required;
  final String status;
  final WorkProof? frontDoor;
  final DateTime? startVerifiedAt;

  /// A start code was generated and not used yet. The code itself is only
  /// ever returned once, to the call that generated it.
  final bool startCodePending;
  final WorkProof? completionProof;
  final bool completionCodePending;
  final DateTime? completionVerifiedAt;
  final String timerStatus;

  static const WorkVerificationState none = WorkVerificationState();

  /// The start code can be generated: the tasker is at the door and has
  /// proved it, and work has not started.
  bool get canIssueStartCode =>
      required &&
      status == 'arrived' &&
      frontDoor != null &&
      startVerifiedAt == null;

  /// The completion code can be generated: the finished work is photographed
  /// (which stopped the timer), and the job is not yet signed off.
  bool get canIssueCompletionCode =>
      required &&
      status == 'in_progress' &&
      completionProof != null &&
      timerStatus == 'stopped' &&
      completionVerifiedAt == null;

  factory WorkVerificationState.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> timer = _map(json['timer']);
    return WorkVerificationState(
      required: json['required'] == true,
      status: asText(json['status']),
      frontDoor: WorkProof.read(json['frontDoor']),
      startVerifiedAt: _date(json['startVerifiedAt']),
      startCodePending: json['startCodePending'] == true,
      completionProof: WorkProof.read(json['completionProof']),
      completionCodePending: json['completionCodePending'] == true,
      completionVerifiedAt: _date(json['completionVerifiedAt']),
      timerStatus: asText(timer['status']),
    );
  }
}

/// Which of the two codes.
enum WorkCodePurpose { start, completion }

/// A six-digit code the customer reads out to the tasker. Valid until
/// [expiresAt]; shown once, so it is kept only as long as the screen is open.
@immutable
class WorkCode {
  const WorkCode({
    required this.purpose,
    required this.code,
    required this.expiresAt,
  });

  final WorkCodePurpose purpose;
  final String code;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  Duration remainingAt(DateTime now) {
    final Duration left = expiresAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  factory WorkCode.fromJson(
    Map<String, dynamic> json, {
    required WorkCodePurpose purpose,
  }) => WorkCode(
    purpose: purpose,
    code: asText(json['code']),
    expiresAt:
        _date(json['expiresAt']) ??
        DateTime.now().add(const Duration(minutes: 15)),
  );
}

/// A tasker's request for more time on a job in progress, waiting on the
/// customer.
///
/// The tasker asking does **not** add the minutes: the request sits pending
/// until the customer approves it, which is what raises the time they are
/// billed for. Arrives on the booking as `pendingExtensionRequest`, and live
/// as a `booking:updated` with reason `extension_requested`.
@immutable
class ExtensionRequest {
  const ExtensionRequest({
    required this.id,
    this.minutes = 0,
    this.note = '',
    this.status = '',
    this.requestedByRole = '',
    this.createdAt,
  });

  final String id;

  /// How many more minutes the tasker is asking for.
  final int minutes;

  /// Why, in their words. Often empty.
  final String note;

  /// `pending` / `approved` / `rejected` / `cancelled` / `expired`.
  final String status;
  final String requestedByRole;
  final DateTime? createdAt;

  bool get isPending => status == 'pending';

  /// "30 minutes" / "1 hour".
  String get minutesLabel {
    if (minutes <= 0) return '';
    if (minutes % 60 != 0) return '$minutes minutes';
    final int hours = minutes ~/ 60;
    return '$hours hour${hours == 1 ? '' : 's'}';
  }

  factory ExtensionRequest.fromJson(Map<String, dynamic> json) =>
      ExtensionRequest(
        id: asText(json['id']),
        minutes: asInt(json['minutes']),
        note: asText(json['note']),
        status: asText(json['status']),
        requestedByRole: asText(json['requestedByRole']),
        createdAt: _date(json['createdAt']),
      );

  static ExtensionRequest? read(Object? value) {
    if (value is! Map) return null;
    final ExtensionRequest request = ExtensionRequest.fromJson(
      Map<String, dynamic>.from(value),
    );
    return request.id.isEmpty ? null : request;
  }
}

/// A new time the tasker proposed. Nothing about the booking changes until
/// the customer accepts it.
@immutable
class RescheduleProposal {
  const RescheduleProposal({
    required this.id,
    this.bookingId = '',
    this.proposedDate = '',
    this.proposedTime = '',
    this.note = '',
    this.status = '',
    this.createdAt,
  });

  final String id;
  final String bookingId;

  /// "YYYY-MM-DD" and "HH:mm", as sent.
  final String proposedDate;
  final String proposedTime;
  final String note;

  /// `pending` / `accepted` / `rejected`.
  final String status;
  final DateTime? createdAt;

  bool get isPending => status == 'pending';

  DateTime? get proposedAt {
    final DateTime? day = DateTime.tryParse(proposedDate);
    if (day == null) return null;
    final List<String> parts = proposedTime.split(':');
    return DateTime(
      day.year,
      day.month,
      day.day,
      parts.isEmpty ? 0 : (int.tryParse(parts[0]) ?? 0),
      parts.length < 2 ? 0 : (int.tryParse(parts[1]) ?? 0),
    );
  }

  factory RescheduleProposal.fromJson(Map<String, dynamic> json) =>
      RescheduleProposal(
        id: asText(json['id']),
        bookingId: asText(json['bookingId']),
        proposedDate: asText(json['proposedDate']),
        proposedTime: asText(json['proposedTime']),
        note: asText(json['note']),
        status: asText(json['status']),
        createdAt: _date(json['createdAt']),
      );
}

/// `GET /api/payments/bookings/:id` — where the final charge for a completed
/// job stands.
@immutable
class BookingPaymentState {
  const BookingPaymentState({
    this.status = '',
    this.source = '',
    this.currency = Currency.fallback,
    this.totalChargedAmount,
    this.tipAmount = 0,
    this.failureReason = '',
    this.paidAt,
    this.durationReview,
  });

  /// `ready` / `processing` / `paid` / `failed` / `requires_action` /
  /// `on_hold_dispute` / `review_required_duration_exceeded` /
  /// `cash_confirmation_required` / `cash_confirmed` / `refunded`…
  final String status;

  /// `stripe` / `wallet` / `cash`.
  final String source;
  final Currency currency;
  final double? totalChargedAmount;
  final double tipAmount;
  final String failureReason;
  final DateTime? paidAt;

  /// What approving the overtime costs, priced by the server. Non-null only
  /// while [needsDurationReview], which is the only moment it means anything.
  final DurationReview? durationReview;

  bool get isPaid =>
      status == 'paid' || status == 'cash_confirmed' || status == 'refunded' ||
      status == 'partially_refunded';

  /// The charge failed or the bank wants the customer — retry can fix it.
  bool get canRetry => status == 'failed' || status == 'requires_action';

  /// The work is done and owed for, but there is nothing to take it with: an
  /// empty wallet, or a card booking with no saved card. Often how a bill
  /// grown by approved extra time lands. The customer has to act — top up, or
  /// add a card — and the charge can then be retried.
  bool get needsPaymentMethod => status == 'payment_method_required';

  /// Whether the final charge is waiting on the customer at all.
  bool get needsCustomer =>
      canRetry || needsPaymentMethod || needsDurationReview;

  /// The job ran past the time the customer authorised, and nothing is
  /// charged until they approve the extra time.
  bool get needsDurationReview =>
      status == 'review_required_duration_exceeded';

  /// Tip and donation can change until the money has moved.
  bool get canChangeTip => !isPaid && status != 'processing';

  factory BookingPaymentState.fromJson(Map<String, dynamic> json) =>
      BookingPaymentState(
        status: asText(json['status']),
        source: asText(json['source']),
        currency: Currency.fromCode(asText(json['currency'])),
        totalChargedAmount: _optionalDouble(json['totalChargedAmount']),
        tipAmount: asDouble(json['tipAmount']),
        failureReason: asText(json['failureReason']),
        paidAt: _date(json['paidAt']),
        durationReview: DurationReview.read(json['durationReview']),
      );
}

/// What the customer is agreeing to when they approve a job that ran over.
///
/// Priced by the server from the persisted timer, so this is the charge
/// itself rather than an estimate of it: approving takes exactly
/// [remainingAmount], the part of [proposedTotal] not already prepaid.
@immutable
class DurationReview {
  const DurationReview({
    this.actualMinutes = 0,
    this.authorizedMinutes = 0,
    this.additionalMinutes = 0,
    this.additionalAmount = 0,
    this.currentTotal = 0,
    this.proposedTotal = 0,
    this.alreadyPaid = 0,
    this.remainingAmount = 0,
    this.currency = Currency.fallback,
  });

  /// Worked, and what the customer had authorised, in minutes.
  final int actualMinutes;
  final int authorizedMinutes;
  final int additionalMinutes;

  /// What the extra time adds to the job's price.
  final double additionalAmount;

  /// The job priced at the authorised time, and at the time really worked.
  final double currentTotal;
  final double proposedTotal;

  /// Taken at acceptance already — zero for cash, or when nothing was prepaid.
  final double alreadyPaid;

  /// What approving actually charges now.
  final double remainingAmount;
  final Currency currency;

  String get additionalLabel => currency.formatExact(additionalAmount);
  String get remainingLabel => currency.formatExact(remainingAmount);

  /// "25 minutes" / "1 hour" — read as a sentence, not as a chip.
  String get additionalMinutesLabel {
    if (additionalMinutes <= 0) return '';
    if (additionalMinutes % 60 != 0) return '$additionalMinutes minutes';
    final int hours = additionalMinutes ~/ 60;
    return '$hours hour${hours == 1 ? '' : 's'}';
  }

  factory DurationReview.fromJson(Map<String, dynamic> json) => DurationReview(
    actualMinutes: asInt(json['actualMinutes']),
    authorizedMinutes: asInt(json['authorizedMinutes']),
    additionalMinutes: asInt(json['additionalMinutes']),
    additionalAmount: asDouble(json['additionalAmount']),
    currentTotal: asDouble(json['currentTotal']),
    proposedTotal: asDouble(json['proposedTotal']),
    alreadyPaid: asDouble(json['alreadyPaid']),
    remainingAmount: asDouble(json['remainingAmount']),
    currency: Currency.fromCode(asText(json['currency'])),
  );

  static DurationReview? read(Object? value) => value is Map
      ? DurationReview.fromJson(Map<String, dynamic>.from(value))
      : null;
}

/// What paying for an accepted booking answered with.
@immutable
class AcceptancePayment {
  const AcceptancePayment({this.confirmed = false, this.clientSecret = ''});

  /// The money was taken and the booking is now confirmed.
  final bool confirmed;

  /// Set when the bank wants the customer to approve the charge (3-D Secure).
  final String clientSecret;

  bool get needsCustomerAction => !confirmed && clientSecret.isNotEmpty;

  /// `POST /api/bookings/:id/complete-payment` answers either
  /// `{bookingId, status: "confirmed", …}` or `{requiresAction, clientSecret}`.
  static AcceptancePayment read(Object? value) {
    final Map<String, dynamic> json = _map(value);
    return AcceptancePayment(
      confirmed: asText(json['status']) == 'confirmed',
      clientSecret: json['requiresAction'] == true
          ? asText(json['clientSecret'])
          : '',
    );
  }
}

/// What a completion, approval or payment retry answered with: the payment's
/// new status, and — when the bank wants the customer to confirm — the
/// secret Stripe's confirmation step needs.
@immutable
class PaymentAttempt {
  const PaymentAttempt({
    this.status = '',
    this.paymentIntentId = '',
    this.clientSecret = '',
  });

  final String status;
  final String paymentIntentId;
  final String clientSecret;

  bool get needsCustomerAction =>
      status == 'requires_action' && clientSecret.isNotEmpty;

  static PaymentAttempt read(Object? value) {
    final Map<String, dynamic> json = _map(value);
    return PaymentAttempt(
      status: asText(json['status']),
      paymentIntentId: asText(json['paymentIntentId']),
      clientSecret: asText(json['clientSecret']),
    );
  }
}
