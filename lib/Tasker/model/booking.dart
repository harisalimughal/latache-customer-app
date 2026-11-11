import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Which list `GET /api/bookings?bucket=…` is being asked for.
///
/// The backend splits a customer's bookings three ways; the Tasks tab shows
/// [booked] and [ongoing] together under "Booked Tasks" — a job in progress is
/// certainly not history — and [history] under its own segment.
enum BookingBucket { booked, ongoing, history }

extension BookingBucketX on BookingBucket {
  /// The exact `bucket=` value. The backend validates it, so these strings are
  /// the contract.
  String get value => name;
}

/// The `status` of one booking. The API's own vocabulary, kept verbatim so a
/// new state is visible rather than silently folded into an existing one.
enum BookingStatus {
  pending,

  /// The tasker accepted (`awaiting_payment`). The customer now chooses card,
  /// wallet or cash; paying (or choosing cash) confirms it, and the tasker
  /// cannot set off until then.
  awaitingPayment,
  confirmed,

  /// The tasker has set off (`en_route`). Their live position is shared from
  /// here until they arrive.
  enRoute,

  /// At the door (`arrived`). With work verification on, the tasker attaches
  /// a front-door photo and the customer hands over the start code.
  arrived,
  inProgress,

  /// The tasker submitted the job as done (`awaiting_customer_approval`); it
  /// completes when the customer approves, or on its own after the window.
  awaitingApproval,
  completed,
  cancelled,
  disputed,
  unknown,
}

extension BookingStatusX on BookingStatus {
  /// What the chip on a task card reads.
  String get label => switch (this) {
    BookingStatus.pending => 'Pending',
    BookingStatus.awaitingPayment => 'Payment Due',
    BookingStatus.confirmed => 'Booked',
    BookingStatus.enRoute => 'On the Way',
    BookingStatus.arrived => 'Arrived',
    BookingStatus.inProgress => 'In Progress',
    BookingStatus.awaitingApproval => 'Awaiting Approval',
    BookingStatus.completed => 'Completed',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.disputed => 'Disputed',
    BookingStatus.unknown => 'Booked',
  };

  /// Whether the job is still ahead of the customer, which is what decides
  /// whether it can be edited and whether it can drive the reminder card.
  bool get isUpcoming =>
      this == BookingStatus.pending ||
      this == BookingStatus.awaitingPayment ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.unknown;

  /// Under way: the tasker is travelling, at the door, working, or waiting for
  /// the customer to sign the job off. What the backend calls `ongoing`.
  bool get isActive =>
      this == BookingStatus.enRoute ||
      this == BookingStatus.arrived ||
      this == BookingStatus.inProgress ||
      this == BookingStatus.awaitingApproval;

  /// Finished one way or the other; nothing more will happen on it.
  bool get isClosed =>
      this == BookingStatus.completed || this == BookingStatus.cancelled;

  /// The API's own word for the status — what `booking:updated` carries and
  /// what the call policy's allowed statuses are written in.
  String get apiValue => switch (this) {
    BookingStatus.awaitingPayment => 'awaiting_payment',
    BookingStatus.enRoute => 'en_route',
    BookingStatus.inProgress => 'in_progress',
    BookingStatus.awaitingApproval => 'awaiting_customer_approval',
    _ => name,
  };

  static BookingStatus from(String value) =>
      switch (value.toLowerCase().replaceAll('-', '_')) {
        'pending' => BookingStatus.pending,
        'awaiting_payment' => BookingStatus.awaitingPayment,
        'confirmed' || 'booked' || 'accepted' => BookingStatus.confirmed,
        'en_route' => BookingStatus.enRoute,
        'arrived' => BookingStatus.arrived,
        'awaiting_customer_approval' => BookingStatus.awaitingApproval,
        'in_progress' || 'ongoing' || 'started' => BookingStatus.inProgress,
        'completed' || 'complete' || 'finished' => BookingStatus.completed,
        'cancelled' || 'canceled' => BookingStatus.cancelled,
        'disputed' => BookingStatus.disputed,
        _ => BookingStatus.unknown,
      };
}

/// The other person on the booking — for a customer, the tasker.
@immutable
class BookingCounterparty {
  const BookingCounterparty({
    this.id = '',
    this.name = '',
    this.photoUrl = '',
    this.phone = '',
    this.rating = 0,
    this.reviewsCount = 0,
    this.completedTasks = 0,
    this.isElite = false,
  });

  final String id;
  final String name;
  final String photoUrl;

  /// Only sent on a confirmed booking, which is the point at which the two
  /// sides are allowed to reach each other.
  final String phone;
  final double rating;
  final int reviewsCount;
  final int completedTasks;
  final bool isElite;

  bool get hasPhone => phone.trim().isNotEmpty;

  /// The first name, which is how the reminder card and the chat refer to them.
  String get firstName {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static const BookingCounterparty none = BookingCounterparty();

  factory BookingCounterparty.fromJson(Map<String, dynamic> json) =>
      BookingCounterparty(
        id: asText(json['id']),
        name: asText(json['name']),
        photoUrl: asText(json['profilePicture'] ?? json['avatar']),
        phone: asText(json['phone']),
        rating: asDouble(json['rating']),
        reviewsCount: asInt(json['reviewsCount']),
        completedTasks: asInt(json['completedTasks']),
        isElite: json['isElite'] == true,
      );

  static BookingCounterparty read(Object? value) => value is Map
      ? BookingCounterparty.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// Where the job happens.
@immutable
class BookingLocation {
  const BookingLocation({
    this.label = '',
    this.latitude,
    this.longitude,
    this.city = '',
    this.area = '',
  });

  final String label;
  final double? latitude;
  final double? longitude;
  final String city;
  final String area;

  bool get hasCoordinates => latitude != null && longitude != null;

  /// "123 Main St, Business Bay, Dubai" — whatever parts were sent, no stray
  /// commas for the ones that were not.
  String get displayAddress =>
      [label, area, city].where((part) => part.trim().isNotEmpty).join(', ');

  static const BookingLocation none = BookingLocation();

  factory BookingLocation.fromJson(Map<String, dynamic> json) =>
      BookingLocation(
        label: asText(json['label']),
        latitude: json.containsKey('lat') ? asDouble(json['lat']) : null,
        longitude: json.containsKey('lng') ? asDouble(json['lng']) : null,
        city: asText(json['city']),
        area: asText(json['area']),
      );

  static BookingLocation read(Object? value) => value is Map
      ? BookingLocation.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// A file the customer attached when they booked.
@immutable
class BookingAttachment {
  const BookingAttachment({
    this.publicId = '',
    this.url = '',
    this.resourceType = '',
    this.fileName = '',
    this.bytes = 0,
    this.mimeType = '',
  });

  final String publicId;
  final String url;
  final String resourceType;
  final String fileName;
  final int bytes;
  final String mimeType;

  /// A photo, whichever way the file was described: by Cloudinary's resource
  /// type, by its MIME type, or — when the booking only kept the name, size and
  /// type it was sent with — by what the address itself says.
  bool get isImage {
    if (resourceType == 'image' || mimeType.startsWith('image/')) return true;
    if (resourceType.isNotEmpty || mimeType.isNotEmpty) return false;
    final String address = url.toLowerCase().split('?').first;
    return address.contains('/image/upload/') ||
        RegExp(r'\.(jpe?g|png|gif|webp|heic|heif)$').hasMatch(address);
  }

  /// "240 KB" / "3.4 MB" — one unit, no decimals below a megabyte.
  String get sizeLabel {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  factory BookingAttachment.fromJson(Map<String, dynamic> json) =>
      BookingAttachment(
        publicId: asText(json['publicId']),
        url: asText(json['secureUrl']),
        resourceType: asText(json['resourceType']),
        // The booking is written with name / size / type and may be read back
        // the same way, or in the upload's own words: both are understood.
        fileName: asText(json['originalFileName'] ?? json['name']),
        bytes: asInt(json['bytes'] ?? json['size']),
        mimeType: asText(json['mimeType'] ?? json['type']),
      );
}

/// What the customer told the tasker when they booked.
@immutable
class BookingDetails {
  const BookingDetails({
    this.venueAddress = '',
    this.apartmentSuite = '',
    this.description = '',
    this.attachments = const [],
  });

  final String venueAddress;
  final String apartmentSuite;
  final String description;
  final List<BookingAttachment> attachments;

  /// The address as one line, apartment included.
  String get fullAddress => [
    venueAddress,
    apartmentSuite,
  ].where((part) => part.trim().isNotEmpty).join(', ');

  static const BookingDetails none = BookingDetails();

  factory BookingDetails.fromJson(Map<String, dynamic> json) {
    final Object? files = json['attachments'];
    return BookingDetails(
      venueAddress: asText(json['venueAddress']),
      apartmentSuite: asText(json['apartmentSuite']),
      description: asText(json['description']),
      attachments: [
        if (files is List)
          for (final entry in files)
            if (entry is Map)
              BookingAttachment.fromJson(Map<String, dynamic>.from(entry)),
      ],
    );
  }

  static BookingDetails read(Object? value) => value is Map
      ? BookingDetails.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// The chain of proofs a job has to pass through: the tasker arriving, work
/// starting, and completion being proved and then approved.
@immutable
class WorkVerification {
  const WorkVerification({
    this.required = false,
    this.frontDoorVerifiedAt,
    this.startWorkVerifiedAt,
    this.completionProofAt,
    this.completionVerifiedAt,
    this.completionVerifiedByRole = '',
    this.stateEndpoint = '',
  });

  final bool required;
  final DateTime? frontDoorVerifiedAt;
  final DateTime? startWorkVerifiedAt;
  final DateTime? completionProofAt;
  final DateTime? completionVerifiedAt;
  final String completionVerifiedByRole;

  /// Where the live verification state is polled, given by the backend rather
  /// than assembled on the client — so a change of route does not need an app
  /// release.
  final String stateEndpoint;

  bool get taskerArrived => frontDoorVerifiedAt != null;
  bool get workStarted => startWorkVerifiedAt != null;
  bool get completionProved => completionProofAt != null;
  bool get completionApproved => completionVerifiedAt != null;

  /// How far along the chain this booking is, 0–4. What a progress bar on a
  /// live job would read.
  int get completedSteps => [
    taskerArrived,
    workStarted,
    completionProved,
    completionApproved,
  ].where((done) => done).length;

  static const WorkVerification none = WorkVerification();

  factory WorkVerification.fromJson(Map<String, dynamic> json) =>
      WorkVerification(
        required: json['required'] == true,
        frontDoorVerifiedAt: _date(json['frontDoorVerifiedAt']),
        startWorkVerifiedAt: _date(json['startWorkVerifiedAt']),
        completionProofAt: _date(json['completionProofAt']),
        completionVerifiedAt: _date(json['completionVerifiedAt']),
        completionVerifiedByRole: asText(json['completionVerifiedByRole']),
        stateEndpoint: asText(json['stateEndpoint']),
      );

  static WorkVerification read(Object? value) => value is Map
      ? WorkVerification.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// How long the job is authorised to run, and where its completion sits in the
/// approval window.
@immutable
class BookingTiming {
  const BookingTiming({
    this.estimatedDurationMinutes = 0,
    this.extensionMinutes = 0,
    this.authorizedDurationMinutes = 0,
    this.timerStatus = '',
    this.completionSubmittedAt,
    this.completionApprovalDueAt,
    this.completionApprovedAt,
    this.completionApprovedByRole = '',
    this.completionAutoApprovedAt,
  });

  final int estimatedDurationMinutes;

  /// Extra time agreed after the job started.
  final int extensionMinutes;
  final int authorizedDurationMinutes;

  /// "not_started" / "running" / "paused" / "stopped".
  final String timerStatus;

  final DateTime? completionSubmittedAt;

  /// When the customer's approval window closes and the job auto-approves.
  /// This is what a "you have N hours to approve" countdown reads.
  final DateTime? completionApprovalDueAt;
  final DateTime? completionApprovedAt;
  final String completionApprovedByRole;
  final DateTime? completionAutoApprovedAt;

  bool get timerRunning => timerStatus == 'running';
  bool get awaitingApproval =>
      completionSubmittedAt != null && completionApprovedAt == null;

  /// "2 hours" / "90 minutes" — anything that is not a whole number of hours
  /// reads better in minutes.
  String get durationLabel {
    final int minutes = authorizedDurationMinutes > 0
        ? authorizedDurationMinutes
        : estimatedDurationMinutes;
    if (minutes <= 0) return '';
    if (minutes % 60 != 0) return '$minutes minutes';
    final int hours = minutes ~/ 60;
    return '$hours hour${hours == 1 ? '' : 's'}';
  }

  static const BookingTiming none = BookingTiming();

  factory BookingTiming.fromJson(Map<String, dynamic> json) => BookingTiming(
    estimatedDurationMinutes: asInt(json['estimatedDurationMinutes']),
    extensionMinutes: asInt(json['extensionMinutes']),
    authorizedDurationMinutes: asInt(json['authorizedDurationMinutes']),
    timerStatus: asText(json['timerStatus']),
    completionSubmittedAt: _date(json['completionSubmittedAt']),
    completionApprovalDueAt: _date(json['completionApprovalDueAt']),
    completionApprovedAt: _date(json['completionApprovedAt']),
    completionApprovedByRole: asText(json['completionApprovedByRole']),
    completionAutoApprovedAt: _date(json['completionAutoApprovedAt']),
  );

  static BookingTiming read(Object? value) => value is Map
      ? BookingTiming.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// What was charged, and where it sits with the processor.
@immutable
class BookingPayment {
  const BookingPayment({
    this.source = '',
    this.status = '',
    this.currency = Currency.fallback,
    this.serviceAmount = 0,
    this.platformFeeAmount = 0,
    this.commissionRatePercent = 0,
    this.taxAmount = 0,
    this.taxRatePercent = 0,
    this.taxInclusive = false,
    this.serviceSurchargeAmount = 0,
    this.tipAmount = 0,
    this.donationAmount = 0,
    this.donationDropoffRequested = false,
    this.referralDiscountAmount = 0,
    this.referralDiscountPercent = 0,
    this.totalChargedAmount = 0,
    this.amountDue,
    this.estimate,
  });

  final String source;
  final String status;
  final Currency currency;
  final double serviceAmount;
  final double platformFeeAmount;
  final double commissionRatePercent;
  final double taxAmount;
  final double taxRatePercent;
  final bool taxInclusive;
  final double serviceSurchargeAmount;
  final double tipAmount;
  final double donationAmount;
  final bool donationDropoffRequested;
  final double referralDiscountAmount;
  final double referralDiscountPercent;

  /// What actually left the customer's account.
  final double totalChargedAmount;

  /// What paying an accepted booking takes now, when the backend states it
  /// (`payment.amountDue`). Null until it does — the app never guesses it,
  /// because it includes fees and tax only the backend can price.
  final double? amountDue;

  /// What the job is priced at before it is finished (`payment.estimate`).
  ///
  /// The booking's own line items stay empty until the final charge is made —
  /// the server writes them from the time actually worked — so up to that
  /// point this is the only real breakdown there is.
  final BookingEstimate? estimate;

  String get amountDueLabel =>
      amountDue == null ? '' : currency.formatExact(amountDue!);

  bool get hasTotal => totalChargedAmount > 0;

  /// What to bill each line against: the settled figures once the job has
  /// been charged, and the estimate until then. The booking's own line items
  /// are empty before the final charge, so reading them too early would print
  /// a total of nothing.
  double get lineServiceAmount =>
      hasSettled ? serviceAmount : estimate?.serviceAmount ?? 0;
  double get linePlatformFeeAmount =>
      hasSettled ? platformFeeAmount : estimate?.platformFeeAmount ?? 0;
  double get lineSurchargeAmount => hasSettled
      ? serviceSurchargeAmount
      : estimate?.serviceSurchargeAmount ?? 0;
  double get lineTaxAmount => hasSettled ? taxAmount : estimate?.taxAmount ?? 0;
  bool get lineTaxInclusive =>
      hasSettled ? taxInclusive : estimate?.taxInclusive ?? false;

  /// Whether the server has priced the work that was actually done. Before
  /// that the breakdown is an estimate, however the screen labels it.
  bool get hasSettled => serviceAmount > 0;

  /// The total, or the sum of the lines when the backend has not settled one
  /// yet. Read leniently on purpose: this field arrives as a string in some
  /// responses.
  double get displayTotal {
    if (hasTotal) return totalChargedAmount;
    final BookingEstimate? quoted = estimate;
    if (!hasSettled && quoted != null) {
      return quoted.total - referralDiscountAmount;
    }
    return serviceAmount +
        platformFeeAmount +
        serviceSurchargeAmount +
        (taxInclusive ? 0 : taxAmount) +
        tipAmount +
        donationAmount -
        referralDiscountAmount;
  }

  String get totalLabel => currency.formatExact(displayTotal);

  static const BookingPayment none = BookingPayment();

  factory BookingPayment.fromJson(Map<String, dynamic> json) => BookingPayment(
    source: asText(json['source']),
    status: asText(json['status']),
    currency: Currency.fromCode(asText(json['currency'])),
    serviceAmount: asDouble(json['serviceAmount']),
    platformFeeAmount: asDouble(json['platformFeeAmount']),
    commissionRatePercent: asDouble(json['commissionRatePercent']),
    taxAmount: asDouble(json['taxAmount']),
    taxRatePercent: asDouble(json['taxRatePercent']),
    taxInclusive: json['taxInclusive'] == true,
    serviceSurchargeAmount: asDouble(json['serviceSurchargeAmount']),
    tipAmount: asDouble(json['tipAmount']),
    donationAmount: asDouble(json['donationAmount']),
    donationDropoffRequested: json['donationDropoffRequested'] == true,
    referralDiscountAmount: asDouble(json['referralDiscountAmount']),
    referralDiscountPercent: asDouble(json['referralDiscountPercent']),
    // Sent as a string in some responses ("sample-value"), so it is coerced
    // rather than cast — an unreadable total becomes 0 and [displayTotal]
    // falls back to the lines.
    totalChargedAmount: asDouble(json['totalChargedAmount']),
    amountDue: json['amountDue'] == null ? null : asDouble(json['amountDue']),
    estimate: BookingEstimate.read(json['estimate']),
  );

  static BookingPayment read(Object? value) => value is Map
      ? BookingPayment.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// `payment.estimate` — what the job is priced at on its booked terms, before
/// the work is done and the real duration is known.
@immutable
class BookingEstimate {
  const BookingEstimate({
    this.billableMinutes = 0,
    this.serviceAmount = 0,
    this.platformFeeAmount = 0,
    this.serviceSurchargeAmount = 0,
    this.taxAmount = 0,
    this.taxInclusive = false,
    this.donationAmount = 0,
    this.total = 0,
  });

  /// What is actually billed for: the booked time, or the platform's minimum
  /// where that is longer.
  final int billableMinutes;
  final double serviceAmount;
  final double platformFeeAmount;
  final double serviceSurchargeAmount;
  final double taxAmount;
  final bool taxInclusive;
  final double donationAmount;
  final double total;

  factory BookingEstimate.fromJson(Map<String, dynamic> json) =>
      BookingEstimate(
        billableMinutes: asInt(json['billableMinutes']),
        serviceAmount: asDouble(json['serviceAmount']),
        platformFeeAmount: asDouble(json['platformFeeAmount']),
        serviceSurchargeAmount: asDouble(json['serviceSurchargeAmount']),
        taxAmount: asDouble(json['taxAmount']),
        taxInclusive: json['taxInclusive'] == true,
        donationAmount: asDouble(json['donationAmount']),
        total: asDouble(json['total']),
      );

  static BookingEstimate? read(Object? value) => value is Map
      ? BookingEstimate.fromJson(Map<String, dynamic>.from(value))
      : null;
}

/// Badge counts on a booking.
@immutable
class BookingCounts {
  const BookingCounts({
    this.messages = 0,
    this.complaints = 0,
    this.reviews = 0,
  });

  final int messages;
  final int complaints;
  final int reviews;

  bool get hasUnreviewed => reviews == 0;

  static const BookingCounts none = BookingCounts();

  factory BookingCounts.fromJson(Map<String, dynamic> json) => BookingCounts(
    messages: asInt(json['messages']),
    complaints: asInt(json['complaints']),
    reviews: asInt(json['reviews']),
  );

  static BookingCounts read(Object? value) => value is Map
      ? BookingCounts.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// One booking, as `GET /api/bookings` and `GET /api/bookings/next` return it.
///
/// The same shape backs every row of the Tasks tab and the "Next Task
/// Reminder" card above them, which is why the list and the reminder can be
/// built from one model rather than two that must be kept in step.
@immutable
class Booking {
  const Booking({
    required this.id,
    this.status = BookingStatus.unknown,
    this.viewerRole = '',
    this.service = const TaskerService(id: '', name: '', slug: ''),
    this.serviceOption = const TaskerService(id: '', name: '', slug: ''),
    this.counterparty = BookingCounterparty.none,
    this.hourlyRate = 0,
    this.currency = Currency.fallback,
    this.date = '',
    this.startTime = '',
    this.endTime = '',
    this.location = BookingLocation.none,
    this.details = BookingDetails.none,
    this.workVerification = WorkVerification.none,
    this.timing = BookingTiming.none,
    this.payment = BookingPayment.none,
    this.counts = BookingCounts.none,
    this.cancelledByRole = '',
    this.cancellationReason = '',
    this.pendingRescheduleProposal = const {},
    this.pendingExtensionRequest = const {},
    this.paymentDueAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final BookingStatus status;

  /// "customer" for everything this app fetches. Kept so a shared model can
  /// tell the two sides apart if the tasker app ever reuses it.
  final String viewerRole;

  final TaskerService service;
  final TaskerService serviceOption;
  final BookingCounterparty counterparty;

  /// `hourlyRate.amount`, in [currency] (`hourlyRate.currency`).
  final double hourlyRate;
  final Currency currency;

  /// "YYYY-MM-DD" and "HH:mm", as sent. [scheduledAt] is the two combined.
  final String date;
  final String startTime;
  final String endTime;

  final BookingLocation location;
  final BookingDetails details;
  final WorkVerification workVerification;
  final BookingTiming timing;
  final BookingPayment payment;
  final BookingCounts counts;

  /// Who called it off — `customer`, `tasker` or `system` (a request nobody
  /// answered in time) — and why. Empty unless [status] is cancelled.
  final String cancelledByRole;
  final String cancellationReason;

  /// A new time the tasker proposed that is waiting on the customer — the
  /// raw object, read by `RescheduleProposal.fromJson`. Empty when there is
  /// none. Sent on the booking so an app opened after the push can still
  /// find and answer it.
  final Map<String, dynamic> pendingRescheduleProposal;

  /// A tasker's request for more time that is waiting on the customer — the
  /// raw object, read by `ExtensionRequest.read`. Empty when there is none,
  /// and only ever set while the job is in progress.
  final Map<String, dynamic> pendingExtensionRequest;

  /// Only while [BookingStatus.awaitingPayment]: pay by then, or the booking
  /// is cancelled automatically and the slot goes back to the tasker.
  final DateTime? paymentDueAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The date and start time as one moment.
  ///
  /// Falls back to [createdAt], then to now, so a row can always be sorted and
  /// dated — a booking with an unreadable date should sink in the list, not
  /// crash it.
  DateTime get scheduledAt {
    final DateTime? day = DateTime.tryParse(date);
    if (day == null) return createdAt ?? DateTime.now();
    final List<String> parts = startTime.split(':');
    final int hour = parts.isEmpty ? 0 : (int.tryParse(parts[0]) ?? 0);
    final int minute = parts.length < 2 ? 0 : (int.tryParse(parts[1]) ?? 0);
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  DateTime? get endsAt {
    final DateTime? day = DateTime.tryParse(date);
    if (day == null || endTime.isEmpty) return null;
    final List<String> parts = endTime.split(':');
    final int hour = parts.isEmpty ? 0 : (int.tryParse(parts[0]) ?? 0);
    final int minute = parts.length < 2 ? 0 : (int.tryParse(parts[1]) ?? 0);
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  /// When a completed job was finished: approved by the customer, approved on
  /// its own when the window ran out, or, failing those, submitted as done.
  ///
  /// Null for any other status, and when none of these was sent. [updatedAt]
  /// is deliberately not a fallback: a later review or payout moves it, so it
  /// would show a date the job was not finished on.
  DateTime? get completedAt {
    if (status != BookingStatus.completed) return null;
    return timing.completionApprovedAt ??
        timing.completionAutoApprovedAt ??
        workVerification.completionVerifiedAt ??
        timing.completionSubmittedAt ??
        workVerification.completionProofAt;
  }

  /// "5 Sep 2026", or empty when [completedAt] is null.
  String get completedOnLabel {
    final DateTime? finished = completedAt;
    return finished == null ? '' : DateFormat('d MMM yyyy').format(finished);
  }

  /// What the row calls this job: the trade ("Ceiling Fan Installation"),
  /// falling back to the option when a payload carries only that. The option
  /// ("Standard Installation") qualifies the trade rather than replacing it,
  /// so it is shown beside this rather than instead of it.
  String get serviceName =>
      service.name.isEmpty ? serviceOption.name : service.name;

  /// The variant, when it says something the trade name does not already.
  String get serviceOptionName =>
      serviceOption.name == service.name ? '' : serviceOption.name;

  String get taskerName => counterparty.name;

  bool get isUpcoming => status.isUpcoming;
  bool get isActive => status.isActive;

  /// Only a job that has not started can still be rescheduled.
  bool get canEdit => isUpcoming;

  String get rateLabel => currency.format(hourlyRate);

  /// How the customer chose to pay — `stripe`, `wallet` or `cash` — or empty
  /// until they choose, which is after the tasker accepts.
  String get paymentSource => payment.source;

  /// "06/02/2025" — the format the booking rows show.
  String get formattedDate => DateFormat('dd/MM/yyyy').format(scheduledAt);

  /// "10:00 AM"
  String get formattedTime => DateFormat('hh:mm a').format(scheduledAt);

  /// "06" — the big line of the date badge on a task card.
  String get dayOfMonth => DateFormat('dd').format(scheduledAt);

  /// "Feb 2025" — the small line under it.
  String get monthAndYear => DateFormat('MMM yyyy').format(scheduledAt);

  /// "Thursday"
  String get weekday => DateFormat('EEEE').format(scheduledAt);

  /// "10:00 AM – 12:00 PM", for the row's meta line.
  String get timeRangeLabel {
    final DateTime? end = endsAt;
    if (end == null) return formattedTime;
    return '$formattedTime – ${DateFormat('hh:mm a').format(end)}';
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    final Object? rate = json['hourlyRate'];
    final Map<String, dynamic> hourlyRate = rate is Map
        ? Map<String, dynamic>.from(rate)
        : const {};

    return Booking(
      id: asText(json['id']),
      status: BookingStatusX.from(asText(json['status'])),
      viewerRole: asText(json['viewerRole']),
      service: TaskerService.read(json['service']),
      serviceOption: TaskerService.read(json['serviceOption']),
      counterparty: BookingCounterparty.read(json['counterparty']),
      hourlyRate: asDouble(hourlyRate['amount']),
      currency: Currency.fromCode(asText(hourlyRate['currency'])),
      date: asText(json['date']),
      startTime: asText(json['startTime']),
      endTime: asText(json['endTime']),
      location: BookingLocation.read(json['location']),
      details: BookingDetails.read(json['bookingDetails']),
      workVerification: WorkVerification.read(json['workVerification']),
      timing: BookingTiming.read(json['timing']),
      payment: BookingPayment.read(json['payment']),
      counts: BookingCounts.read(json['counts']),
      cancelledByRole: asText(json['cancelledByRole']),
      cancellationReason: asText(json['cancellationReason']),
      pendingRescheduleProposal: json['pendingRescheduleProposal'] is Map
          ? Map<String, dynamic>.from(json['pendingRescheduleProposal'] as Map)
          : const {},
      pendingExtensionRequest: json['pendingExtensionRequest'] is Map
          ? Map<String, dynamic>.from(json['pendingExtensionRequest'] as Map)
          : const {},
      paymentDueAt: _date(json['paymentDueAt']),
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }
}

/// The API stamps every timestamp as ISO-8601 UTC. Anything unparseable — an
/// absent field, or the literal "sample-value" the docs use as a placeholder —
/// comes back null rather than as a wrong date.
DateTime? _date(Object? value) {
  final String text = asText(value);
  if (text.isEmpty) return null;
  return DateTime.tryParse(text)?.toLocal();
}
