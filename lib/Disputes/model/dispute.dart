import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// What a dispute is about. The API's categories, in the order the form
/// offers them, with the words the customer reads.
enum DisputeCategory {
  poorQuality('poor_quality', 'Poor quality work'),
  missedAppointment('missed_appointment', 'Tasker didn\'t show up'),
  overcharged('overcharged', 'I was overcharged'),
  unprofessional('unprofessional', 'Unprofessional behaviour'),
  misbehaved('misbehaved', 'Misconduct'),
  safety('safety', 'Safety concern'),
  scopeChange('scope_change', 'Job was different from agreed'),
  payment('payment', 'Payment problem'),
  other('other', 'Something else');

  const DisputeCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static DisputeCategory parse(String value) =>
      DisputeCategory.values.firstWhere(
        (c) => c.apiValue == value,
        orElse: () => DisputeCategory.other,
      );
}

DateTime? _date(Object? value) => DateTime.tryParse(asText(value))?.toLocal();

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> _maps(Object? value) => [
  if (value is List)
    for (final Object? entry in value)
      if (entry is Map) Map<String, dynamic>.from(entry),
];

/// A file attached to a dispute as evidence.
@immutable
class DisputeEvidence {
  const DisputeEvidence({
    required this.id,
    required this.url,
    this.name = '',
    this.mimeType = '',
    this.createdAt,
  });

  final String id;
  final String url;
  final String name;
  final String mimeType;
  final DateTime? createdAt;

  bool get isImage => mimeType.isEmpty || mimeType.startsWith('image/');

  factory DisputeEvidence.fromJson(Map<String, dynamic> json) =>
      DisputeEvidence(
        id: asText(json['id']),
        url: asText(json['secureUrl']),
        name: asText(json['name']),
        mimeType: asText(json['mimeType']),
        createdAt: _date(json['createdAt']),
      );
}

/// Support asking one side for more evidence.
@immutable
class EvidenceRequest {
  const EvidenceRequest({
    required this.id,
    this.message = '',
    this.status = '',
    this.dueAt,
  });

  final String id;
  final String message;

  /// `pending` / `overdue` / `fulfilled` / `expired`.
  final String status;
  final DateTime? dueAt;

  bool get isOpen => status == 'pending' || status == 'overdue';

  factory EvidenceRequest.fromJson(Map<String, dynamic> json) =>
      EvidenceRequest(
        id: asText(json['id']),
        message: asText(json['message']),
        status: asText(json['status']),
        dueAt: _date(json['dueAt']),
      );
}

/// A note on the dispute's thread, from either side.
@immutable
class DisputeComment {
  const DisputeComment({
    required this.id,
    required this.body,
    this.authorName = '',
    this.authorRole = '',
    this.mine = false,
    this.createdAt,
  });

  final String id;
  final String body;
  final String authorName;
  final String authorRole;
  final bool mine;
  final DateTime? createdAt;

  factory DisputeComment.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> author = _map(json['author']);
    return DisputeComment(
      id: asText(json['id']),
      body: asText(json['body']),
      authorName: asText(author['name']),
      authorRole: asText(author['role']),
      mine: author['isCurrentUser'] == true,
      createdAt: _date(json['createdAt']),
    );
  }
}

/// What support proposes, or finally decided.
@immutable
class DisputeOutcome {
  const DisputeOutcome({
    this.id = '',
    this.status = '',
    this.type = '',
    this.refundAmount,
    this.currency = Currency.fallback,
    this.summary = '',
    this.responseDueAt,
    this.myResponse = '',
    this.refundStatus = '',
    this.appliedAt,
  });

  final String id;
  final String status;

  /// `full_refund` / `partial_refund` / `no_refund` / `warning`…
  final String type;
  final double? refundAmount;
  final Currency currency;
  final String summary;
  final DateTime? responseDueAt;

  /// `accept_proposal` / `reject_proposal`, once the customer has answered.
  final String myResponse;

  /// Where the refund of a final decision has got to: Stripe's `pending` /
  /// `succeeded` / `failed`…, or `manual_transfer_confirmed` for a refund
  /// paid outside the card. Empty when nothing was refunded.
  final String refundStatus;

  /// When the final decision was applied.
  final DateTime? appliedAt;

  String get typeLabel => switch (type) {
    'full_refund' => 'Full refund',
    'partial_refund' => 'Partial refund',
    'no_refund' || 'no_action' => 'No refund',
    'warning' => 'Warning issued',
    _ => type.replaceAll('_', ' '),
  };

  static DisputeOutcome? read(Object? value) {
    if (value is! Map) return null;
    final Map<String, dynamic> json = Map<String, dynamic>.from(value);
    return DisputeOutcome(
      id: asText(json['id']),
      status: asText(json['status']),
      type: asText(json['type']),
      refundAmount: json['refundAmount'] == null
          ? null
          : asDouble(json['refundAmount']),
      currency: Currency.fromCode(asText(json['currency'])),
      summary: asText(json['summary']),
      responseDueAt: _date(json['responseDueAt']),
      myResponse: asText(json['myResponse']),
      refundStatus: asText(json['providerRefundStatus']),
      appliedAt: _date(json['appliedAt']),
    );
  }
}

/// A dispute on one of the customer's bookings — `GET /api/disputes/:id`, or
/// a row of `GET /api/disputes`.
@immutable
class Dispute {
  const Dispute({
    required this.id,
    this.bookingId = '',
    this.serviceName = '',
    this.bookingDate = '',
    this.category = DisputeCategory.other,
    this.description = '',
    this.status = '',
    this.priority = '',
    this.filedByMe = false,
    this.slaDueAt,
    this.evidenceRequests = const [],
    this.myEvidence = const [],
    this.comments = const [],
    this.proposal,
    this.resolution,
    this.satisfactionRating = 0,
    this.satisfactionComment = '',
    this.actions = const [],
    this.canRate = false,
    this.createdAt,
    this.resolvedAt,
  });

  final String id;
  final String bookingId;
  final String serviceName;
  final String bookingDate;
  final DisputeCategory category;
  final String description;

  /// `open` / `under_investigation` / `escalated` / `resolved` / `dismissed`
  /// / `withdrawn`.
  final String status;
  final String priority;
  final bool filedByMe;
  final DateTime? slaDueAt;
  final List<EvidenceRequest> evidenceRequests;
  final List<DisputeEvidence> myEvidence;
  final List<DisputeComment> comments;
  final DisputeOutcome? proposal;
  final DisputeOutcome? resolution;
  final int satisfactionRating;

  /// What the customer wrote with their rating, if anything.
  final String satisfactionComment;

  /// What the server says the customer may do now: `comment`, `withdraw`,
  /// `accept_proposal`, `reject_proposal`, `appeal`.
  final List<String> actions;
  final bool canRate;
  final DateTime? createdAt;
  final DateTime? resolvedAt;

  bool get isActive =>
      status == 'open' ||
      status == 'under_investigation' ||
      status == 'escalated';

  bool can(String action) => actions.contains(action);

  String get statusLabel => switch (status) {
    'open' => 'Open',
    'under_investigation' => 'Under review',
    'escalated' => 'Escalated',
    'resolved' => 'Resolved',
    'dismissed' => 'Closed',
    'withdrawn' => 'Withdrawn',
    _ => status,
  };

  List<EvidenceRequest> get openRequests =>
      evidenceRequests.where((r) => r.isOpen).toList(growable: false);

  factory Dispute.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> booking = _map(json['booking']);
    final Map<String, dynamic> service = _map(booking['service']);
    final Map<String, dynamic> satisfaction = _map(json['satisfaction']);
    return Dispute(
      id: asText(json['id']),
      bookingId: asText(booking['id']).isNotEmpty
          ? asText(booking['id'])
          : asText(json['bookingId']),
      serviceName: asText(service['name']),
      bookingDate: asText(booking['bookingDate']),
      category: DisputeCategory.parse(asText(json['category'])),
      description: asText(json['description']),
      status: asText(json['status']),
      priority: asText(json['priority']),
      filedByMe: json['filedByCurrentUser'] == true,
      slaDueAt: _date(json['slaDueAt']),
      evidenceRequests: [
        for (final Map<String, dynamic> r in _maps(json['evidenceRequests']))
          EvidenceRequest.fromJson(r),
      ],
      myEvidence: [
        for (final Map<String, dynamic> e in _maps(json['myEvidence']))
          DisputeEvidence.fromJson(e),
      ],
      comments: [
        for (final Map<String, dynamic> c in _maps(json['comments']))
          DisputeComment.fromJson(c),
      ],
      proposal: DisputeOutcome.read(json['settlementProposal']),
      resolution: DisputeOutcome.read(json['finalResolution']),
      satisfactionRating: asInt(satisfaction['rating']),
      satisfactionComment: asText(satisfaction['comment']),
      actions: asStringList(json['availableParticipantActions']),
      canRate: json['canSubmitSatisfaction'] == true,
      createdAt: _date(json['createdAt']),
      resolvedAt: _date(json['resolvedAt']),
    );
  }
}
