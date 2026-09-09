import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/booking_quote.dart';
import 'package:latache/Home/model/booking_quote_request.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Home/model/cost_estimate.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_availability.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/Wallet/model/saved_payment_method.dart';
import 'package:latache/services/booking_api_service.dart';
import 'package:latache/services/favorites_service.dart';
import 'package:latache/services/payments_service.dart';
import 'package:latache/services/service_catalog_service.dart';
import 'package:latache/services/tasker_api_service.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

void main() {
  group('TaskerQuery', () {
    test('sends only the filters the user actually set', () {
      const TaskerQuery query = TaskerQuery(latitude: 33.5, longitude: 73.1);
      final Map<String, dynamic> params = query.toQueryParameters();

      expect(params, {
        'page': 1,
        'limit': 9,
        'sort': 'nearest',
        'radius': 15,
        'lat': 33.5,
        'lng': 73.1,
      });
      // No neutral values for filters nobody touched.
      expect(params.containsKey('isElite'), isFalse);
      expect(params.containsKey('minPrice'), isFalse);
      expect(params.containsKey('date'), isFalse);
    });

    test('falls back to the guide coordinates before a location is picked', () {
      final Map<String, dynamic> params =
          const TaskerQuery().toQueryParameters();
      expect(params['lat'], FALLBACK_LATITUDE);
      expect(params['lng'], FALLBACK_LONGITUDE);
    });

    test('builds the guide\'s fully filtered call', () {
      final TaskerQuery query = TaskerQuery(
        serviceSlug: 'cleaning',
        latitude: 33.56977786588841,
        longitude: 73.15366804582803,
        radiusKm: 15,
        sort: TaskerSort.nearest,
        isElite: true,
        minPrice: 10,
        maxPrice: 100,
        date: DateTime(2026, 9, 12),
        startTime: '10:00',
        endTime: '12:00',
      );

      expect(query.toQueryParameters(), {
        'page': 1,
        'limit': 9,
        'sort': 'nearest',
        'radius': 15,
        'lat': 33.56977786588841,
        'lng': 73.15366804582803,
        'serviceSlug': 'cleaning',
        'isElite': true,
        'minPrice': 10,
        'maxPrice': 100,
        'date': '2026-09-12',
        'startTime': '10:00',
        'endTime': '12:00',
      });
    });

    test('never sends a time window without the date it belongs to', () {
      const TaskerQuery query = TaskerQuery(
        startTime: '10:00',
        endTime: '12:00',
      );
      final Map<String, dynamic> params = query.toQueryParameters();
      expect(params.containsKey('startTime'), isFalse);
      expect(params.containsKey('endTime'), isFalse);
    });

    test('an end time without a start is dropped', () {
      final TaskerQuery query = TaskerQuery(
        date: DateTime(2026, 9, 12),
        endTime: '12:00',
      );
      final Map<String, dynamic> params = query.toQueryParameters();
      expect(params['date'], '2026-09-12');
      expect(params.containsKey('endTime'), isFalse);
    });

    test('the rating filter is applied here, not sent', () {
      const TaskerQuery query = TaskerQuery(minRating: 4.5);
      expect(query.toQueryParameters().containsKey('minRating'), isFalse);
      expect(query.toQueryParameters().containsKey('rating'), isFalse);

      const Tasker good = Tasker(
        id: '1',
        name: 'A',
        profession: '',
        photoUrl: '',
        rating: 4.6,
        jobsDone: 0,
        distanceKm: 0,
        hourlyRate: 0,
      );
      const Tasker poor = Tasker(
        id: '2',
        name: 'B',
        profession: '',
        photoUrl: '',
        rating: 4.0,
        jobsDone: 0,
        distanceKm: 0,
        hourlyRate: 0,
      );
      expect(query.matches(good), isTrue);
      expect(query.matches(poor), isFalse);
    });

    test('clearing the date clears the window it hung on', () {
      final TaskerQuery query = TaskerQuery(
        availability: AvailabilityChoice.today,
        date: DateTime(2026, 9, 12),
        startTime: '10:00',
        endTime: '12:00',
      ).copyWith(clearDate: true);

      expect(query.date, isNull);
      expect(query.startTime, isEmpty);
      expect(query.availability, AvailabilityChoice.flexible);
    });

    test('reset keeps the trade and the sort, drops the rest', () {
      final TaskerQuery query = TaskerQuery(
        serviceSlug: 'cleaning',
        sort: TaskerSort.ratingDesc,
        isElite: true,
        minPrice: 30,
        minRating: 4.5,
        radiusKm: 40,
        date: DateTime(2026, 9, 12),
      ).reset();

      expect(query.serviceSlug, 'cleaning');
      expect(query.sort, TaskerSort.ratingDesc);
      expect(query.isFiltered, isFalse);
      expect(query.radiusKm, DEFAULT_SEARCH_RADIUS_KM);
    });
  });

  group('ServiceCatalogService', () {
    test('parses the catalogue and orders it by sortOrder', () async {
      final FakeDio dio = FakeDio(routes: {'api/services': servicesBody});
      final PagedResponse<ServiceCategory> page =
          await ServiceCatalogService(dio).services();

      expect(dio.gets.single.url, SERVICES);
      expect(dio.gets.single.query, {'page': 1, 'limit': 9});
      // Electrician has sortOrder 1 and arrives second in the payload.
      expect(page.items.map((c) => c.label), ['Electrician', 'Cleaning']);
      expect(page.totalItems, 2);

      final ServiceCategory cleaning = page.items.last;
      expect(cleaning.slug, 'cleaning');
      expect(cleaning.filterSlug, 'cleaning');
      expect(cleaning.minimumHourlyRate, 45);
      expect(cleaning.maximumHourlyRate, 120);
      expect(cleaning.hasRateLimits, isTrue);
      // A category with no published range must not claim one.
      expect(page.items.first.hasRateLimits, isFalse);
    });

    test('turns a failure into an ApiError carrying the server message',
        () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/services': FakeDio.notFound('/api/services', status: 500),
        },
      );

      await expectLater(
        ServiceCatalogService(dio).services(),
        throwsA(
          isA<ApiError>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('TaskerApiService', () {
    test('parses a results page and carries the page currency down', () async {
      final FakeDio dio = FakeDio(routes: {'api/taskers': taskersBody});
      final TaskerPage page = await TaskerApiService(dio).taskers(
        const TaskerQuery(serviceSlug: 'cleaning'),
      );

      expect(dio.gets.single.url, TASKERS);
      expect(dio.gets.single.query!['serviceSlug'], 'cleaning');
      expect(page.taskers, hasLength(2));
      expect(page.currency.symbol, '\$');

      final Tasker marcus = page.taskers.first;
      expect(marcus.name, 'Marcus Jensen');
      expect(marcus.photoUrl, 'https://example.test/marcus.webp');
      expect(marcus.jobsDone, 52);
      expect(marcus.reviewCount, 37);
      expect(marcus.hourlyRate, 45);
      expect(marcus.rateLabel, '\$45');
      expect(marcus.distanceKm, 2.3);
      expect(marcus.experienceYears, 5);
      expect(marcus.location.displayName, 'Maarif, Casablanca');
      expect(marcus.showsEliteBadge, isTrue);
      // The tier arrives without a name in the list payload, so the badge
      // title-cases the code rather than printing "gold".
      expect(marcus.eliteTier.label, 'Gold');
      // The search slug wins over the tasker's own primary trade.
      expect(marcus.serviceSlug, 'cleaning');
      expect(marcus.profession, 'Cleaning');
    });

    test('retries a nearby search once at the wider radius', () async {
      const Map<String, dynamic> emptyBody = {
        'items': [],
        'page': 1,
        'totalItems': 0,
        'totalPages': 1,
      };
      final FakeDio dio = FakeDio(routes: {'api/taskers': emptyBody});
      await TaskerApiService(dio).taskers(const TaskerQuery());

      expect(dio.gets, hasLength(2));
      expect(dio.gets.first.query!['radius'], DEFAULT_SEARCH_RADIUS_KM);
      expect(dio.gets.last.query!['radius'], WIDE_SEARCH_RADIUS_KM);
    });

    test('does not widen when the first page came back full', () async {
      final FakeDio dio = FakeDio(routes: {'api/taskers': taskersBody});
      await TaskerApiService(dio).taskers(const TaskerQuery());
      expect(dio.gets, hasLength(1));
    });

    test('applies the unsupported rating filter to the returned page',
        () async {
      final FakeDio dio = FakeDio(routes: {'api/taskers': taskersBody});
      final TaskerPage page = await TaskerApiService(dio).taskers(
        const TaskerQuery(minRating: 4.5),
        widenIfEmpty: false,
      );

      expect(dio.gets.single.query!.containsKey('rating'), isFalse);
      expect(page.taskers.map((t) => t.name), ['Marcus Jensen']);
    });

    test('parses one profile, priced by the searched trade', () async {
      final FakeDio dio = FakeDio(routes: {'api/taskers/42': taskerDetailBody});
      final Tasker tasker = await TaskerApiService(dio).tasker(
        '42',
        serviceSlug: 'ceiling-fan-installation',
      );

      expect(dio.gets.single.url, 'api/taskers/42');
      expect(dio.gets.single.query, {'serviceSlug': 'ceiling-fan-installation'});
      expect(tasker.profession, 'Ceiling Fan Installation');
      expect(tasker.hourlyRate, 45);
      // aboutMe wins over bio on the profile.
      expect(tasker.about, 'Reliable professional.');
      expect(tasker.skills, ['Electrical', 'Installation']);
      expect(tasker.workImages, hasLength(1));
      expect(tasker.eliteTier.label, 'Gold');
      expect(tasker.primaryService?.slug, 'ceiling-fan-installation');
    });

    test('merges the profile over the card without losing distance or heart',
        () async {
      final FakeDio dio = FakeDio(routes: {'api/taskers/42': taskerDetailBody});
      final TaskerPage page = await TaskerApiService(
        FakeDio(routes: {'api/taskers': taskersBody}),
      ).taskers(const TaskerQuery(), widenIfEmpty: false);

      final Tasker card = page.taskers.first.copyWith(isFavorite: true);
      final Tasker detail = await TaskerApiService(dio).tasker('42');
      final Tasker merged = card.mergeDetail(detail);

      // The detail endpoint knows nothing about either of these.
      expect(merged.distanceKm, 2.3);
      expect(merged.isFavorite, isTrue);
      // But it is the authority on the long-form profile.
      expect(merged.about, 'Reliable professional.');
      expect(merged.skills, ['Electrical', 'Installation']);
    });

    test('parses reviews and derives the "posted ago" wording', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/taskers/42/reviews': reviewsBody},
      );
      final TaskerReviewPage page = await TaskerApiService(dio).reviews('42');

      expect(dio.gets.single.url, 'api/taskers/42/reviews');
      expect(page.averageRating, 4.8);
      // The total, not the page size — the profile heading quotes this.
      expect(page.totalItems, 37);
      expect(page.hasMore, isTrue);

      final TaskerReview review = page.reviews.single;
      expect(review.authorName, 'Sarah Al-Mansouri');
      expect(review.rating, 5);
      expect(review.comment, 'Excellent work.');
      expect(review.authorInitials, 'SA');
      expect(review.createdAt, isNotNull);
      expect(review.postedAgo, isNotEmpty);
    });

    test('parses availability and answers per day', () async {
      final String date = availabilityDate;
      final FakeDio dio = FakeDio(
        routes: {'api/taskers/42/availability': availabilityBody(date: date)},
      );
      final TaskerAvailability availability =
          await TaskerApiService(dio).availability('42');

      expect(availability.timezone, 'Africa/Casablanca');
      expect(availability.bookableDays, hasLength(1));

      final DateTime day = DateTime.parse(date);
      expect(availability.slotsOn(day), hasLength(2));
      // A day the tasker does not work has nothing on it, rather than
      // borrowing another day's times.
      expect(
        availability.slotsOn(day.add(const Duration(days: 3))),
        isEmpty,
      );

      final slot = availability.slotsOn(day).first;
      expect(slot.id, '101');
      expect(slot.startTime, '09:00');
      expect(slot.label, '9:00 AM');
      expect(slot.rangeLabel, '9:00 AM – 11:00 AM');
    });
  });

  group('BookingQuoteRequest', () {
    test('sends the endpoint\'s exact body', () {
      const BookingQuoteRequest request = BookingQuoteRequest(
        taskerId: '42',
        serviceSlug: 'ceiling-fan-installation',
        date: '2026-09-12',
        time: '10:00',
        tipAmount: 10,
        donationAmount: 5,
      );

      expect(request.toJson(), {
        'taskerId': '42',
        'serviceSlug': 'ceiling-fan-installation',
        'date': '2026-09-12',
        'time': '10:00',
        'tipAmount': 10.0,
        'donationAmount': 5.0,
      });
      expect(request.isValid, isTrue);
    });

    test('omits a zero tip and donation rather than sending them', () {
      const BookingQuoteRequest request = BookingQuoteRequest(
        taskerId: '42',
        serviceSlug: 'cleaning',
        date: '2026-09-12',
        time: '10:00',
      );
      expect(request.toJson().containsKey('tipAmount'), isFalse);
      expect(request.toJson().containsKey('donationAmount'), isFalse);
    });

    test('is invalid without a tasker, a trade or a moment', () {
      expect(
        const BookingQuoteRequest(
          taskerId: '',
          serviceSlug: 'cleaning',
          date: '2026-09-12',
          time: '10:00',
        ).isValid,
        isFalse,
      );
      expect(
        const BookingQuoteRequest(
          taskerId: '42',
          serviceSlug: 'cleaning',
          date: '2026-09-12',
          time: '',
        ).isValid,
        isFalse,
      );
    });
  });

  group('BookingDraft', () {
    test('reads a slot caption back into the 24-hour time the API wants', () {
      expect(BookingDraft.to24Hour('10:00 AM'), '10:00');
      expect(BookingDraft.to24Hour('1:00 PM'), '13:00');
      expect(BookingDraft.to24Hour('12:00 AM'), '00:00');
      expect(BookingDraft.to24Hour('12:30 PM'), '12:30');
      // Already 24-hour, or not a time — left alone rather than mangled.
      expect(BookingDraft.to24Hour('09:00'), '09:00');
      expect(BookingDraft.to24Hour('On request'), 'On request');
    });

    test('prefers the slot\'s own start over its caption', () {
      final BookingDraft draft = BookingDraft(
        tasker: const Tasker(
          id: '42',
          name: 'Marcus',
          profession: '',
          photoUrl: '',
          rating: 0,
          jobsDone: 0,
          distanceKm: 0,
          hourlyRate: 0,
        ),
        serviceName: 'Cleaning',
        urgency: ServiceUrgency.normal,
        date: DateTime(2026, 9, 12),
        timeSlot: '9:00 AM',
        address: 'somewhere',
        slotId: '101',
        startTime: '09:00',
        endTime: '11:00',
      );
      expect(draft.apiDate, '2026-09-12');
      expect(draft.apiTime, '09:00');
    });
  });

  group('BookingRequest', () {
    const Tasker marcus = Tasker(
      id: '42',
      name: 'Marcus',
      profession: '',
      photoUrl: '',
      rating: 0,
      jobsDone: 0,
      distanceKm: 0,
      hourlyRate: 0,
    );

    BookingDraft draftWith({String notes = '', String address = '12 Olaya St'}) =>
        BookingDraft(
          tasker: marcus,
          serviceName: 'Cleaning',
          urgency: ServiceUrgency.normal,
          date: DateTime(2026, 9, 12),
          timeSlot: '9:00 AM',
          address: address,
          notes: notes,
          slotId: '101',
          startTime: '09:00',
          endTime: '11:00',
          serviceSlug: 'cleaning',
        );

    test('never sends slotId — the endpoint rejects the property', () {
      // The draft carries one, because the time strip picked a real slot. It
      // reaches the endpoint as the date and time it resolved to, and not as
      // an id: `POST /api/bookings` answers 400 "property slotId should not
      // exist".
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.stripe,
      ).toJson();

      expect(body.containsKey('slotId'), isFalse);
      expect(body['date'], '2026-09-12');
      expect(body['time'], '09:00');
    });

    test('sends the schema the endpoint documents', () {
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(notes: 'Ring the bell twice'),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.stripe,
        serviceOptionId: '7',
        stripePaymentMethodId: 'pm_123',
        location: const UserLocation(
          label: 'Home',
          address: '12 Olaya St, Riyadh',
          latitude: 24.7136,
          longitude: 46.6753,
        ),
        tipAmount: 10,
        donationAmount: 5,
      ).toJson();

      expect(body['taskerId'], '42');
      expect(body['serviceSlug'], 'cleaning');
      expect(body['serviceOptionId'], '7');
      expect(body['paymentSource'], 'stripe');
      expect(body['stripePaymentMethodId'], 'pm_123');
      expect(body['tipAmount'], 10);
      expect(body['donationAmount'], 5);
      // `lat`/`lng` here, not the `latitude`/`longitude` the tasker and
      // address endpoints use.
      expect(body['location'], {
        'label': '12 Olaya St, Riyadh',
        'lat': 24.7136,
        'lng': 46.6753,
      });
      expect(body['bookingDetails'], {
        'venueAddress': '12 Olaya St',
        'description': 'Ring the bell twice',
        'attachments': <Map<String, dynamic>>[],
      });
    });

    test('an empty notes field falls back to the service being booked', () {
      // The endpoint rejects a `bookingDetails` without a description —
      // "description must be longer than or equal to 1 characters" — but
      // "Additional notes" is optional on the schedule screen, so most
      // bookings have none.
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.wallet,
      ).toJson();

      final Map<String, dynamic> details = Map<String, dynamic>.from(
        body['bookingDetails'] as Map,
      );
      expect(details['description'], 'Cleaning');
      expect((details['description'] as String).length, greaterThanOrEqualTo(1));
    });

    test('bookingDetails is never sent without a description', () {
      // A venue address on its own cannot travel: the object would fail the
      // endpoint's validation, so it is dropped rather than sent incomplete.
      const BookingDetailsRequest addressOnly = BookingDetailsRequest(
        venueAddress: '12 Olaya St',
      );
      expect(addressOnly.isEmpty, isTrue);

      final Map<String, dynamic> body = BookingRequest(
        taskerId: '42',
        serviceSlug: 'cleaning',
        date: '2026-09-12',
        time: '09:00',
        paymentSource: PaymentSource.wallet,
        details: addressOnly,
      ).toJson();

      expect(body.containsKey('bookingDetails'), isFalse);
    });

    test('the notes field travels as bookingDetails.description', () {
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(notes: '  Gate code 4321  '),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.cash,
      ).toJson();

      final Map<String, dynamic> details = Map<String, dynamic>.from(
        body['bookingDetails'] as Map,
      );
      expect(details['description'], 'Gate code 4321');
      expect(body.containsKey('notes'), isFalse);
    });

    test('a card is only named when the card is what pays', () {
      Map<String, dynamic> bodyFor(PaymentSource source) =>
          BookingRequest.fromDraft(
            draftWith(),
            serviceSlug: 'cleaning',
            paymentSource: source,
            stripePaymentMethodId: 'pm_123',
          ).toJson();

      expect(bodyFor(PaymentSource.stripe)['stripePaymentMethodId'], 'pm_123');
      expect(
        bodyFor(PaymentSource.wallet).containsKey('stripePaymentMethodId'),
        isFalse,
      );
      expect(
        bodyFor(PaymentSource.cash).containsKey('stripePaymentMethodId'),
        isFalse,
      );
    });

    test('a draft with no pin still sends the address it does have', () {
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.stripe,
      ).toJson();

      expect(body['location'], {'label': '12 Olaya St'});
    });

    test('sends no property outside the documented schema', () {
      // `POST /api/bookings` rejects unknown properties outright — that is how
      // `slotId` surfaced, as 400 "property slotId should not exist". So the
      // body is pinned to the published field list rather than merely spot
      // checked: a field invented here fails this test instead of production.
      const Set<String> allowed = {
        'taskerId',
        'serviceSlug',
        'serviceOptionId',
        'paymentSource',
        'stripePaymentMethodId',
        'tipAmount',
        'donationAmount',
        'donationDropoffRequested',
        'location',
        'date',
        'time',
        'bookingDetails',
      };
      const Set<String> allowedLocation = {'label', 'lat', 'lng', 'city', 'area'};
      const Set<String> allowedDetails = {
        'venueAddress',
        'apartmentSuite',
        'description',
        'attachments',
      };

      // Everything populated, so no field can slip past by being omitted.
      final Map<String, dynamic> body = BookingRequest(
        taskerId: '42',
        serviceSlug: 'cleaning',
        serviceOptionId: '7',
        date: '2026-09-12',
        time: '09:00',
        paymentSource: PaymentSource.stripe,
        stripePaymentMethodId: 'pm_123',
        location: const BookingLocation(
          label: '12 Olaya St',
          latitude: 24.7136,
          longitude: 46.6753,
          city: 'Riyadh',
          area: 'Olaya',
        ),
        details: const BookingDetailsRequest(
          venueAddress: '12 Olaya St',
          apartmentSuite: 'Apt 4B',
          description: 'Ring the bell twice',
        ),
        tipAmount: 10,
        donationAmount: 5,
        donationDropoffRequested: true,
      ).toJson();

      expect(body.keys.toSet().difference(allowed), isEmpty);
      expect(
        Map<String, dynamic>.from(body['location'] as Map)
            .keys
            .toSet()
            .difference(allowedLocation),
        isEmpty,
      );
      expect(
        Map<String, dynamic>.from(body['bookingDetails'] as Map)
            .keys
            .toSet()
            .difference(allowedDetails),
        isEmpty,
      );
    });

    test('an empty extra is left out rather than sent as zero', () {
      final Map<String, dynamic> body = BookingRequest.fromDraft(
        draftWith(address: ''),
        serviceSlug: 'cleaning',
        paymentSource: PaymentSource.stripe,
      ).toJson();

      expect(body.containsKey('tipAmount'), isFalse);
      expect(body.containsKey('donationAmount'), isFalse);
      expect(body.containsKey('donationDropoffRequested'), isFalse);
      expect(body.containsKey('serviceOptionId'), isFalse);
      // No address at all, so no location object to send.
      expect(body.containsKey('location'), isFalse);
      // The details survive without one: the description still describes the
      // job, and it is the field the endpoint insists on.
      expect(Map<String, dynamic>.from(body['bookingDetails'] as Map), {
        'description': 'Cleaning',
        'attachments': <Map<String, dynamic>>[],
      });
    });
  });

  group('BookingApiService', () {
    test('parses the quote and takes the total as sent', () async {
      final FakeDio dio = FakeDio(routes: {'api/bookings/quote': quoteBody});
      final BookingQuote quote = await BookingApiService(dio).quote(
        const BookingQuoteRequest(
          taskerId: '42',
          serviceSlug: 'ceiling-fan-installation',
          date: '2026-09-12',
          time: '10:00',
          tipAmount: 10,
          donationAmount: 5,
        ),
      );

      expect(dio.posts.single, BOOKING_QUOTE);
      // A bare currency code here, not the {code, symbol} object the tasker
      // endpoints send.
      expect(quote.currency.code, 'USD');
      expect(quote.currency.symbol, '\$');
      expect(quote.tasker.name, 'Marcus Jensen');
      expect(quote.service.slug, 'ceiling-fan-installation');
      expect(quote.serviceOption.name, 'Standard Installation');
      expect(quote.hourlyRate, 45);
      expect(quote.estimatedBillableMinutes, 120);
      expect(quote.billableTimeLabel, '2 hours');
      expect(quote.amounts.platformFee, 10.8);
      expect(quote.amounts.tip, 10);
      expect(quote.amounts.estimatedTotal, 115.8);
      expect(quote.pricingPolicy.commissionRatePercent, 12);
      expect(quote.pricingPolicy.eliteCommissionPerkApplied, isTrue);
      expect(
        quote.chargeTiming,
        'after_customer_approval_or_undisputed_auto_completion',
      );
    });

    test('refuses to call at all without the fields the endpoint needs',
        () async {
      final FakeDio dio = FakeDio(routes: {'api/bookings/quote': quoteBody});

      await expectLater(
        BookingApiService(dio).quote(
          const BookingQuoteRequest(
            taskerId: '42',
            serviceSlug: '',
            date: '2026-09-12',
            time: '10:00',
          ),
        ),
        throwsA(isA<ApiError>()),
      );
      // Nothing left the device.
      expect(dio.posts, isEmpty);
    });

    test('treats a priceless quote as a failure, not a free booking', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/bookings/quote': {
            'currency': 'USD',
            'hourlyRate': 0,
            'amounts': {'estimatedTotal': 0},
          },
        },
      );

      await expectLater(
        BookingApiService(dio).quote(
          const BookingQuoteRequest(
            taskerId: '42',
            serviceSlug: 'cleaning',
            date: '2026-09-12',
            time: '10:00',
          ),
        ),
        throwsA(isA<ApiError>()),
      );
    });
  });

  group('CostEstimate', () {
    test('takes every line from the quote, and the total verbatim', () {
      final CostEstimate estimate = CostEstimate.fromQuote(
        BookingQuote.fromJson(quoteBody),
      );

      expect(estimate.fromQuote, isTrue);
      expect(estimate.hourlyRate, 45);
      expect(estimate.serviceTotal, 90);
      expect(estimate.platformFee, 10.8);
      expect(estimate.tip, 10);
      expect(estimate.donation, 5);
      expect(estimate.total, 115.8);
      expect(estimate.money(estimate.total), '\$115.80');
      expect(estimate.timeLabel, '2 hours');
      // A 0% tax rate means no tax row at all.
      expect(estimate.hasTax, isFalse);
      // The lines do not have to add up to the total — only the backend knows
      // its own rounding, so the total is never recomputed here.
      expect(
        estimate.serviceTotal + estimate.platformFee,
        isNot(estimate.total),
      );
    });

    test('flags a quote that billed more time than the slot runs', () {
      final Map<String, dynamic> body = {
        ...quoteBody,
        'selectedSlotMinutes': 60,
        'minimumBillableMinutes': 120,
        'estimatedBillableMinutes': 120,
      };
      final CostEstimate estimate = CostEstimate.fromQuote(
        BookingQuote.fromJson(body),
      );
      expect(estimate.minimumBillingApplied, isTrue);
    });

    test('the local fallback is marked as an estimate, not a price', () {
      final CostEstimate estimate = CostEstimate.derived(
        hourlyRate: 45,
        hours: 2,
      );
      expect(estimate.fromQuote, isFalse);
      expect(estimate.serviceTotal, 90);
      expect(estimate.platformFee, 9);
      expect(estimate.tax, 9.9);
      expect(estimate.total, 108.9);
      expect(estimate.taxPercentLabel, '10');
    });
  });

  group('PaymentsService', () {
    test('parses the bare array this endpoint answers with', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/payments/methods': paymentMethodsBody},
      );
      final List<SavedPaymentMethod> methods =
          await PaymentsService(dio).methods();

      expect(dio.gets.single.url, PAYMENT_METHODS);
      final SavedPaymentMethod card = methods.single;
      expect(card.id, 'pm_123');
      expect(card.isCard, isTrue);
      expect(card.label, 'Visa •••• 4242');
      expect(card.expiryLabel, 'Expires 12/28');
      expect(card.isDefault, isTrue);
      expect(card.toPaymentMethod().subtitle, 'Expires 12/28 · Default');
    });

    test('puts the default method first', () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/methods': [
            {'id': 'pm_1', 'type': 'card', 'brand': 'visa', 'last4': '1111'},
            {
              'id': 'pm_2',
              'type': 'card',
              'brand': 'mastercard',
              'last4': '2222',
              'isDefault': true,
            },
          ],
        },
      );
      final List<SavedPaymentMethod> methods =
          await PaymentsService(dio).methods();
      expect(methods.map((m) => m.id), ['pm_2', 'pm_1']);
    });

    test('an account with no saved cards is an empty list, not an error',
        () async {
      final FakeDio dio = FakeDio(routes: {'api/payments/methods': <Object>[]});
      expect(await PaymentsService(dio).methods(), isEmpty);
    });

    test('an envelope is accepted too, in case it is normalised later',
        () async {
      final FakeDio dio = FakeDio(
        routes: {
          'api/payments/methods': {'items': paymentMethodsBody},
        },
      );
      expect(await PaymentsService(dio).methods(), hasLength(1));
    });
  });

  group('FavoritesService', () {
    test('unwraps the saved taskers and marks them hearted', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/favorites/taskers': favoritesBody},
      );
      final Set<String> ids = await FavoritesService(dio).favoriteIds();

      expect(dio.gets.single.url, FAVORITE_TASKERS);
      expect(ids, {'42'});
    });

    test('posts and deletes against the tasker id', () async {
      final FakeDio dio = FakeDio(
        routes: {'api/favorites/taskers': favoritesBody},
      );
      final FavoritesService favorites = FavoritesService(dio);

      await favorites.add('42');
      await favorites.remove('42');

      expect(dio.posts, ['api/favorites/taskers/42']);
      expect(dio.deletes, ['api/favorites/taskers/42']);
    });
  });
}
