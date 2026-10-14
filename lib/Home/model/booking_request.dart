import 'package:flutter/foundation.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/user_location.dart';

/// How a booking is settled, as the booking endpoints name them. Chosen after
/// the tasker accepts, on the task's screen — not when the request is sent.
enum PaymentSource {
  /// A saved Stripe card.
  stripe,

  /// The Latache wallet balance.
  wallet,

  /// Handed to the tasker in person. Never enters the wallet, and the tasker
  /// confirms collection afterwards.
  cash,
}

/// Where the tasker is being sent, as the `location` object on the booking
/// endpoints.
///
/// Note the short keys: the endpoint takes `lat` / `lng`, not the
/// `latitude` / `longitude` that `/api/taskers` and `/api/addresses` use.
@immutable
class BookingLocation {
  const BookingLocation({
    required this.label,
    this.latitude,
    this.longitude,
    this.city = '',
    this.area = '',
  });

  /// The printed address — "123 Main St, Apt 4B, Dubai".
  final String label;

  final double? latitude;
  final double? longitude;
  final String city;
  final String area;

  bool get isEmpty => label.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    'label': label.trim(),
    if (latitude != null) 'lat': latitude,
    if (longitude != null) 'lng': longitude,
    if (city.isNotEmpty) 'city': city,
    if (area.isNotEmpty) 'area': area,
  };

  /// The picker speaks [UserLocation]; the endpoint speaks this. It hands over
  /// one formatted line rather than a broken-out city and area, so those two
  /// are left for the backend to derive from the coordinates.
  factory BookingLocation.from(UserLocation location) => BookingLocation(
    label: location.displayAddress,
    latitude: location.latitude,
    longitude: location.longitude,
  );
}

/// What the tasker needs to find the door and know the job, as the
/// `bookingDetails` object on `POST /api/bookings`.
@immutable
class BookingDetailsRequest {
  const BookingDetailsRequest({
    this.venueAddress = '',
    this.apartmentSuite = '',
    this.description = '',
    this.attachments = const [],
  });

  final String venueAddress;

  /// "Apt 4B". Nothing on the booking form collects one yet, so it is normally
  /// absent — the whole address arrives on [venueAddress] instead.
  final String apartmentSuite;

  /// What the job is. Taken from "Additional notes" when the customer wrote
  /// something, and otherwise from the service being booked — see [isEmpty].
  final String description;

  /// Photos of the job the customer added, already on Cloudinary.
  final List<UploadedFile> attachments;

  /// The endpoint requires a description of at least one character whenever
  /// `bookingDetails` is present:
  ///
  /// ```
  /// description must be longer than or equal to 1 characters
  /// ```
  ///
  /// So an object without one is not a partial object, it is an unsendable
  /// one — which is what this reports. A venue address on its own cannot
  /// travel; the caller has to supply a description for it to travel with.
  bool get isEmpty => description.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    if (venueAddress.trim().isNotEmpty) 'venueAddress': venueAddress.trim(),
    if (apartmentSuite.trim().isNotEmpty)
      'apartmentSuite': apartmentSuite.trim(),
    // Unconditional: see [isEmpty]. Nothing calls this on an empty object.
    'description': description.trim(),
    // Always sent — empty when there are no photos — in the endpoint's own
    // `FileMetadataDto` shape.
    'attachments': [
      for (final UploadedFile file in attachments) file.toBookingAttachment(),
    ],
  };
}

/// The body of `POST /api/bookings` — the request the tasker accepts or
/// declines, which is why the booking comes back `pending` rather than
/// `confirmed`.
///
/// The fields are the endpoint's published schema. Two of them are worth
/// knowing where they come from:
///
/// * `serviceOptionId` — the variant the **quote** priced, read back off the
///   quote response. The client does not pick it; the backend resolved it when
///   it priced the job, and sending a different one would book something other
///   than what was quoted.
/// * `paymentSource` — normally absent: the customer chooses how to pay only
///   once the tasker accepts, and the backend stores it as not yet chosen.
///
/// There is deliberately **no `slotId`**: the endpoint reserves on `date` +
/// `time` and rejects the property outright. The chosen slot still supplies
/// those two, it just does not travel as an id of its own.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.taskerId,
    required this.serviceSlug,
    required this.date,
    required this.time,
    this.paymentSource,
    this.serviceOptionId = '',
    this.stripePaymentMethodId = '',
    this.location,
    this.details = const BookingDetailsRequest(),
    this.tipAmount = 0,
    this.donationAmount = 0,
    this.donationDropoffRequested = false,
  });

  final String taskerId;
  final String serviceSlug;

  /// Which variant of the service is being booked, as the quote resolved it.
  final String serviceOptionId;

  /// "YYYY-MM-DD".
  final String date;

  /// "HH:mm", the slot's 24-hour start.
  final String time;

  /// Null — not chosen yet — for a request sent from the app.
  final PaymentSource? paymentSource;

  /// Only with a Stripe [paymentSource].
  final String stripePaymentMethodId;

  final BookingLocation? location;
  final BookingDetailsRequest details;

  final double tipAmount;
  final double donationAmount;

  /// Whether the donation goes to a drop-off rather than the default cause.
  /// Nothing on screen sets it yet.
  final bool donationDropoffRequested;

  bool get isValid =>
      taskerId.isNotEmpty &&
      serviceSlug.isNotEmpty &&
      date.isNotEmpty &&
      time.isNotEmpty;

  Map<String, dynamic> toJson() {
    final BookingLocation? place = location;

    return {
      'taskerId': taskerId,
      'serviceSlug': serviceSlug,
      if (serviceOptionId.isNotEmpty) 'serviceOptionId': serviceOptionId,
      'date': date,
      'time': time,
      if (paymentSource != null) 'paymentSource': paymentSource!.name,
      if (paymentSource == PaymentSource.stripe &&
          stripePaymentMethodId.isNotEmpty)
        'stripePaymentMethodId': stripePaymentMethodId,
      if (place != null && !place.isEmpty) 'location': place.toJson(),
      if (!details.isEmpty) 'bookingDetails': details.toJson(),
      if (tipAmount > 0) 'tipAmount': tipAmount,
      if (donationAmount > 0) 'donationAmount': donationAmount,
      if (donationDropoffRequested) 'donationDropoffRequested': true,
    };
  }

  /// Everything comes off the draft the two booking screens filled in.
  factory BookingRequest.fromDraft(
    BookingDraft draft, {
    required String serviceSlug,
    PaymentSource? paymentSource,
    String serviceOptionId = '',
    String stripePaymentMethodId = '',
    UserLocation? location,
    double tipAmount = 0,
    double donationAmount = 0,
    bool donationDropoffRequested = false,
  }) => BookingRequest(
    taskerId: draft.tasker.id,
    serviceSlug: draft.serviceSlug.isEmpty ? serviceSlug : draft.serviceSlug,
    serviceOptionId: serviceOptionId,
    date: draft.apiDate,
    time: draft.apiTime,
    paymentSource: paymentSource,
    stripePaymentMethodId: stripePaymentMethodId,
    // The picked place when the flow still holds one, otherwise the address
    // the draft was built with — a deep link into payment has the text but no
    // pin.
    location: location != null
        ? BookingLocation.from(location)
        : (draft.address.isEmpty
              ? null
              : BookingLocation(label: draft.address)),
    details: BookingDetailsRequest(
      venueAddress: draft.address,
      // "Additional notes" is optional on the schedule screen, but the
      // endpoint insists on a description. The service being booked is the
      // honest fallback — it is what the job is, and it is what the customer
      // chose — rather than a placeholder that says nothing to the tasker.
      description: draft.notes.trim().isEmpty
          ? draft.serviceName.trim()
          : draft.notes.trim(),
      attachments: draft.photos,
    ),
    tipAmount: tipAmount,
    donationAmount: donationAmount,
    donationDropoffRequested: donationDropoffRequested,
  );
}
