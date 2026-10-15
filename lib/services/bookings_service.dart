import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// One page of one bucket, plus the bucket the backend says it answered for.
///
/// The echoed [bucket] is worth keeping: it is how a late response from a
/// bucket the user has since switched away from can be recognised and dropped
/// instead of being rendered under the wrong tab.
class BookingPage {
  const BookingPage({
    required this.bookings,
    required this.bucket,
    this.page = 1,
    this.totalItems = 0,
    this.totalPages = 1,
  });

  final List<Booking> bookings;
  final BookingBucket bucket;
  final int page;
  final int totalItems;
  final int totalPages;

  bool get hasMore => page < totalPages;
  bool get isEmpty => bookings.isEmpty;

  static BookingPage empty(BookingBucket bucket) =>
      BookingPage(bookings: const [], bucket: bucket);
}

/// The customer's bookings: the three buckets behind the Tasks tab, and the
/// single next booking behind its reminder card.
///
/// Both take the customer bearer token, which [IDio] reads from storage.
class BookingsService {
  BookingsService(this._dio);

  final IDio _dio;

  /// `GET /api/bookings?bucket=…&page=…&limit=…`
  ///
  /// The bucket is the whole query: `booked` is what is coming, `ongoing` is
  /// what is happening now, `history` is what is done.
  Future<BookingPage> bookings(
    BookingBucket bucket, {
    int page = 1,
    int limit = BOOKINGS_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> query = {
      'bucket': bucket.value,
      'page': page,
      'limit': limit,
    };
    log('query....$query', name: 'bookings | BookingsService');

    dynamic result;
    try {
      result = await _dio.iGet(BOOKINGS, queryParameters: query);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'bookings | catch | BookingsService',
      );
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final Map<String, dynamic> body = Map<String, dynamic>.from(result);
    final PagedResponse<Booking> paged = PagedResponse.fromJson(
      body,
      Booking.fromJson,
    );

    return BookingPage(
      bookings: paged.items,
      // Trust the echo when there is one: it is the backend's own statement of
      // which list this page belongs to.
      bucket: _bucketFrom(asText(body['bucket'])) ?? bucket,
      page: paged.page,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// `POST /api/bookings/:id/reminder` — tells the tasker the customer is
  /// waiting. Throws an [ApiError]; a repeat inside the cooldown arrives as 429
  /// with code `BOOKING_REMINDER_COOLDOWN`.
  Future<void> sendReminder(String bookingId) async {
    try {
      await _dio.iPost(bookingReminder(bookingId));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed.... ', name: 'sendReminder | catch | BookingsService');
      throw error;
    }
  }

  /// `GET /api/bookings/next` — the soonest upcoming booking, or null.
  ///
  /// A customer with nothing booked is the ordinary case, not an error: an
  /// empty body, a null, or a 404 all come back as null so the reminder card
  /// simply does not render.
  Future<Booking?> nextBooking() async {
    dynamic result;
    try {
      result = await _dio.iGet(NEXT_BOOKING);
    } catch (e) {
      final ApiError error = ApiError.from(e);
      if (error.statusCode == 404) {
        log('no next booking', name: 'nextBooking | BookingsService');
        return null;
      }
      log(
        'failed....${error.statusCode} ${error.displayMessage}',
        name: 'nextBooking | catch | BookingsService',
      );
      throw error;
    }

    if (result is! Map) return null;
    final Map<String, dynamic> body = Map<String, dynamic>.from(result);
    // Some backends answer "nothing next" with `{}` or `{"data": null}` rather
    // than a 404, so an id is what decides whether there is a booking here.
    if (asText(body['id']).isEmpty) return null;
    return Booking.fromJson(body);
  }

  static BookingBucket? _bucketFrom(String value) {
    for (final BookingBucket bucket in BookingBucket.values) {
      if (bucket.value == value) return bucket;
    }
    return null;
  }
}
