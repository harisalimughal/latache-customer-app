import 'package:flutter/material.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/uploads_service.dart';

/// A booking the customer started and left before sending, kept on the
/// device so it can be picked up again from Home.
///
/// What the customer chose is kept: the tasker, the service, the urgency, the
/// day, the time, the job description and the photos. A photo is kept as its
/// upload (each one goes up the moment it is picked), never as the image; one
/// still uploading when the customer left is not kept. Nothing here is trusted
/// on the way back in: the day and the time are checked again against the
/// tasker's calendar when the booking reopens.
@immutable
class SavedBookingDraft {
  const SavedBookingDraft({
    required this.tasker,
    required this.serviceName,
    required this.savedAt,
    this.urgency = ServiceUrgency.normal,
    this.date,
    this.slotId = '',
    this.timeLabel = '',
    this.customStart = '',
    this.notes = '',
    this.photos = const [],
  });

  /// The tasker as they were drawn when the booking started. Enough to show
  /// the resume card and reopen the flow; the calendar is fetched afresh.
  final Tasker tasker;
  final String serviceName;
  final DateTime savedAt;
  final ServiceUrgency urgency;
  final DateTime? date;

  /// The chosen slot, or empty for none or a custom time.
  final String slotId;

  /// "10:00 AM", as the booking screens print the time.
  final String timeLabel;

  /// A time the customer asked for off the calendar, as 24-hour "HH:mm".
  final String customStart;
  final String notes;

  /// The job's photos, as their uploads.
  final List<UploadedFile> photos;

  /// How long a draft is worth offering back.
  static const Duration keepFor = Duration(days: 14);

  bool get isExpired => DateTime.now().difference(savedAt) > keepFor;

  /// The day is only worth restoring while it is still to come.
  DateTime? get upcomingDate {
    final DateTime? day = date;
    if (day == null) return null;
    return day.isBefore(DateUtils.dateOnly(DateTime.now())) ? null : day;
  }

  Map<String, dynamic> toJson() => {
    'tasker': {
      'id': tasker.id,
      'name': tasker.name,
      'profession': tasker.profession,
      'photoUrl': tasker.photoUrl,
      'rating': tasker.rating,
      'jobsDone': tasker.jobsDone,
      'hourlyRate': tasker.hourlyRate,
      'isElite': tasker.isElite,
      'eliteBadgeVisible': tasker.eliteBadgeVisible,
      'serviceSlug': tasker.serviceSlug,
      'currency': tasker.currency.code,
    },
    'serviceName': serviceName,
    'savedAt': savedAt.toIso8601String(),
    'urgency': urgency.name,
    if (date != null) 'date': date!.toIso8601String(),
    'slotId': slotId,
    'timeLabel': timeLabel,
    'customStart': customStart,
    'notes': notes,
    'photos': [for (final UploadedFile photo in photos) photo.toJson()],
  };

  /// Null for anything unreadable, so a draft written by an older build is
  /// dropped rather than reopening a broken booking.
  static SavedBookingDraft? read(Object? value) {
    if (value is! Map) return null;
    final Map<String, dynamic> json = Map<String, dynamic>.from(value);
    final Object? rawTasker = json['tasker'];
    final DateTime? savedAt = DateTime.tryParse(asText(json['savedAt']));
    if (rawTasker is! Map || savedAt == null) return null;
    final Map<String, dynamic> t = Map<String, dynamic>.from(rawTasker);
    final String id = asText(t['id']);
    if (id.isEmpty) return null;
    return SavedBookingDraft(
      tasker: Tasker(
        id: id,
        name: asText(t['name']),
        profession: asText(t['profession']),
        photoUrl: asText(t['photoUrl']),
        rating: asDouble(t['rating']),
        jobsDone: asInt(t['jobsDone']),
        distanceKm: 0,
        hourlyRate: asDouble(t['hourlyRate']),
        isElite: t['isElite'] == true,
        eliteBadgeVisible: t['eliteBadgeVisible'] == true,
        serviceSlug: asText(t['serviceSlug']),
        currency: Currency.fromCode(asText(t['currency'])),
      ),
      serviceName: asText(json['serviceName']),
      savedAt: savedAt,
      urgency: ServiceUrgency.values.firstWhere(
        (u) => u.name == asText(json['urgency']),
        orElse: () => ServiceUrgency.normal,
      ),
      date: DateTime.tryParse(asText(json['date'])),
      slotId: asText(json['slotId']),
      timeLabel: asText(json['timeLabel']),
      customStart: asText(json['customStart']),
      notes: asText(json['notes']),
      photos: [
        if (json['photos'] is List)
          for (final Object? photo in json['photos'] as List)
            if (photo is Map)
              UploadedFile.fromJson(Map<String, dynamic>.from(photo)),
      ].where((p) => p.publicId.isNotEmpty && p.secureUrl.isNotEmpty).toList(),
    );
  }
}
