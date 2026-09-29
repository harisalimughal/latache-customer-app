// Bodies for the live-job endpoints, in the shapes the backend serialises.

Map<String, dynamic> navigationBody({
  String status = 'en_route',
  double? taskerLat = 25.2,
  double? taskerLng = 55.27,
}) => {
  'bookingId': '234',
  'status': status,
  'destination': {
    'label': '123 Main St',
    'lat': 25.2048,
    'lng': 55.2708,
    'venueAddress': '123 Main St',
  },
  'latestTaskerLocation': taskerLat == null
      ? null
      : {
          'lat': taskerLat,
          'lng': taskerLng,
          'accuracyM': 8,
          'headingDeg': 90,
          'capturedAt': '2026-09-17T10:00:00.000Z',
        },
  'routeMetrics': null,
};

Map<String, dynamic> timerBody({
  String status = 'running',
  int elapsedSeconds = 600,
  int authorizedDurationMinutes = 120,
}) => {
  'bookingId': '234',
  'status': status,
  'elapsedSeconds': elapsedSeconds,
  'startedAt': status == 'not_started' ? null : '2026-09-17T10:00:00.000Z',
  'pausedAt': status == 'paused' ? '2026-09-17T10:10:00.000Z' : null,
  'stoppedAt': status == 'stopped' ? '2026-09-17T12:00:00.000Z' : null,
  'notes': '',
  'authorizedDurationMinutes': authorizedDurationMinutes,
};

Map<String, dynamic> workVerificationBody({
  String status = 'arrived',
  bool required = true,
  bool frontDoor = true,
  bool started = false,
  bool completionProof = false,
  String timerStatus = '',
  bool completionVerified = false,
}) => {
  'bookingId': '234',
  'required': required,
  'status': status,
  'frontDoor': frontDoor
      ? {
          'id': 'proof-1',
          'kind': 'front_door',
          'publicId': 'latache/booking-attachments/tasker/42/door',
          'secureUrl': 'https://example.test/door.jpg',
          'mimeType': 'image/jpeg',
          'bytes': 1000,
          'capturedAt': '2026-09-17T09:58:00.000Z',
        }
      : null,
  'frontDoorVerifiedAt': frontDoor ? '2026-09-17T09:58:00.000Z' : null,
  'startVerifiedAt': started ? '2026-09-17T10:00:00.000Z' : null,
  'startCodePending': false,
  'completionProof': completionProof
      ? {
          'id': 'proof-2',
          'kind': 'completion',
          'publicId': 'latache/booking-attachments/tasker/42/done',
          'secureUrl': 'https://example.test/done.jpg',
          'mimeType': 'image/jpeg',
          'bytes': 1000,
          'capturedAt': '2026-09-17T12:00:00.000Z',
        }
      : null,
  'completionProofAt': completionProof ? '2026-09-17T12:00:00.000Z' : null,
  'completionCodePending': false,
  'completionVerifiedAt': completionVerified ? '2026-09-17T12:05:00.000Z' : null,
  'completionVerifiedByRole': null,
  'timer': timerStatus.isEmpty
      ? null
      : {
          'status': timerStatus,
          'startedAt': '2026-09-17T10:00:00.000Z',
          'stoppedAt': timerStatus == 'stopped' ? '2026-09-17T12:00:00.000Z' : null,
        },
};

Map<String, dynamic> codeBody({String code = '482193'}) => {
  'bookingId': '234',
  'code': code,
  'expiresAt': DateTime.now()
      .add(const Duration(minutes: 15))
      .toUtc()
      .toIso8601String(),
};

Map<String, dynamic> proposalBody({
  String id = 'prop-1',
  String status = 'pending',
  String date = '2026-12-20',
  String time = '14:00',
}) => {
  'id': id,
  'bookingId': '234',
  'proposedByRole': 'tasker',
  'proposedDate': date,
  'proposedTime': time,
  'note': 'Running long on the job before.',
  'status': status,
  'createdAt': '2026-09-17T10:00:00.000Z',
};

/// The server's pricing of a job that ran past its authorised time, as
/// `payment.durationReview`. Approving charges exactly [remaining].
Map<String, dynamic> durationReviewBody({
  int actualMinutes = 145,
  int authorizedMinutes = 120,
  double additional = 22.50,
  double proposedTotal = 131.20,
  double alreadyPaid = 108.70,
  double remaining = 22.50,
}) => {
  'actualMinutes': actualMinutes,
  'authorizedMinutes': authorizedMinutes,
  'additionalMinutes': actualMinutes - authorizedMinutes,
  'current': {'total': proposedTotal - additional},
  'proposed': {'total': proposedTotal},
  'additionalAmount': additional,
  'currentTotal': proposedTotal - additional,
  'proposedTotal': proposedTotal,
  'alreadyPaid': alreadyPaid,
  'remainingAmount': remaining,
  'currency': 'USD',
  'commissionRatePercent': 10,
  'taxRatePercent': 0,
  'calculatedAt': '2026-09-17T12:05:00.000Z',
};

Map<String, dynamic> paymentStateBody({
  String status = 'paid',
  String source = 'stripe',
  double? total = 90,
  String? failureReason,
  Map<String, dynamic>? durationReview,
}) => {
  'bookingId': '234',
  'source': source,
  'status': status,
  'currency': 'USD',
  'paymentMethodId': 'pm_1',
  'paymentIntentId': 'pi_1',
  'serviceAmount': 80,
  'platformFeeAmount': 10,
  'commissionRatePercent': 10,
  'taxAmount': 0,
  'taxRatePercent': 0,
  'taxInclusive': false,
  'serviceSurchargeAmount': 0,
  'tipAmount': 0,
  'donationAmount': 0,
  'referralDiscountAmount': 0,
  'referralDiscountPercent': 0,
  'totalChargedAmount': total,
  'failureReason': failureReason,
  'paidAt': status == 'paid' ? '2026-09-17T12:10:00.000Z' : null,
  'durationReview': durationReview,
};
