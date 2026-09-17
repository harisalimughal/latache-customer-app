import 'dart:developer';

import 'dart:math' as math;

import 'package:latache/Home/model/booking_confirmation.dart';
import 'package:latache/Home/model/booking_draft.dart';
import 'package:latache/Home/model/booking_quote.dart';
import 'package:latache/Home/model/booking_quote_request.dart';
import 'package:latache/Home/model/booking_request.dart';
import 'package:latache/Tasker/model/booking.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The booking endpoints behind the request flow:
///
/// * `POST /api/bookings/quote` — what the job will cost
/// * `POST /api/bookings` — send the request; reserves the slot, charges
///   nothing
/// * `GET /api/bookings/:id` — has the tasker accepted yet?
/// * `POST /api/bookings/:id/cancel` — withdraw it
///
/// Accepting is the *tasker* app's call (`POST /api/bookings/:id/confirm`),
/// which is why there is no method for it here.
class BookingApiService {
  BookingApiService(this._dio);

  final IDio _dio;

  /// `POST /api/bookings/quote` — what this booking will cost.
  ///
  /// Guest-safe, so it works before the user has signed in; the bearer token
  /// is sent anyway when there is one, which is what lets the backend apply
  /// account-level pricing.
  ///
  /// Throws an [ApiError] for anything that is not a usable body, so the
  /// caller has one message it can show the user rather than a screen full of
  /// blank prices.
  Future<BookingQuote> quote(BookingQuoteRequest request) async {
    if (!request.isValid) {
      throw ApiError(
        message: 'Pick a date and a time before we can price this booking.',
      );
    }
    log('body....${request.toJson()}', name: 'quote | BookingApiService');

    dynamic result;
    try {
      result = await _dio.iPost(BOOKING_QUOTE, data: request.toJson());
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'quote | catch | BookingApiService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }

    final BookingQuote quote = BookingQuote.fromJson(
      Map<String, dynamic>.from(result),
    );
    // A quote with no money in it is not something to put a "Confirm & Pay"
    // button under, so it is treated as a failure rather than shown as zero.
    if (quote.isEmpty) {
      throw ApiError(
        message: 'We could not price this booking. Please try another slot.',
      );
    }
    return quote;
  }

  /// `POST /api/bookings` — sends the request to the tasker.
  ///
  /// **This takes no money.** The endpoint reserves the tasker's slot and
  /// records the payment source; the card is charged only once the work is
  /// finished and approved. What comes back is a booking sitting at `pending`
  /// until the tasker confirms it.
  ///
  /// Carries an `Idempotency-Key`, so a retry on a flaky connection cannot
  /// book the same slot twice.
  Future<BookingConfirmation> create(
    BookingRequest request, {
    required BookingDraft draft,
    double fallbackTotal = 0,
    String? idempotencyKey,
  }) async {
    if (!request.isValid) {
      throw ApiError(
        message: 'Pick a date and a time before sending this request.',
      );
    }

    dynamic result;
    try {
      result = await _dio.iPost(
        BOOKINGS,
        data: request.toJson(),
        headers: {'Idempotency-Key': idempotencyKey ?? newRequestKey()},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'create | catch | BookingApiService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }
    final BookingConfirmation booking = BookingConfirmation.fromJson(
      Map<String, dynamic>.from(result),
      draft: draft,
      fallbackTotal: fallbackTotal,
    );
    // Without an id there is no chat, no status to poll and nothing to cancel,
    // so a body that carries none is a failure however healthy its status code.
    if (booking.bookingId.isEmpty) {
      throw ApiError(
        message: 'The booking was not created. Please try again.',
      );
    }
    return booking;
  }

  /// `GET /api/bookings/:id` — the current status, which is how the customer
  /// finds out the tasker accepted.
  Future<BookingStatus> status(String bookingId) async {
    dynamic result;
    try {
      result = await _dio.iGet(bookingById(bookingId));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'status | catch | BookingApiService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }
    final Object? nested = result['booking'] ?? result['data'];
    final Map<String, dynamic> body = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(result);
    return BookingStatusX.from('${body['status'] ?? ''}');
  }

  /// `GET /api/bookings/:id` — the whole booking, for a screen that holds only
  /// its id: a wallet transaction that paid for one, say.
  Future<Booking> booking(String bookingId) async {
    dynamic result;
    try {
      result = await _dio.iGet(bookingById(bookingId));
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'booking | catch | BookingApiService');
      throw error;
    }

    if (result is! Map) {
      throw ApiError(message: 'Unexpected response from the server.');
    }
    // The same envelope tolerance as [status]: bare, or under `booking` or
    // `data`.
    final Object? nested = result['booking'] ?? result['data'];
    final Map<String, dynamic> body = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(result);
    if ('${body['id'] ?? ''}'.isEmpty) {
      throw ApiError(message: 'That booking could not be found.');
    }
    return Booking.fromJson(body);
  }

  /// `POST /api/bookings/:id/cancel` — withdraws the request. The endpoint
  /// requires a reason, so one is always sent.
  Future<void> cancel(String bookingId, {required String reason}) async {
    try {
      await _dio.iPost(
        bookingCancel(bookingId),
        data: {'reason': reason.trim().isEmpty ? 'Changed my mind.' : reason},
      );
    } catch (e) {
      final ApiError error = ApiError.from(e);
      log('failed....${error.statusCode} ${error.displayMessage}',
          name: 'cancel | catch | BookingApiService');
      throw error;
    }
  }

  /// Unique to one attempt at sending this request, so a retry of *the same*
  /// request is recognised as such and a new one is not.
  static String newRequestKey() {
    final int now = DateTime.now().microsecondsSinceEpoch;
    final int noise = math.Random().nextInt(1 << 32);
    return 'booking-$now-${noise.toRadixString(16)}';
  }
}
