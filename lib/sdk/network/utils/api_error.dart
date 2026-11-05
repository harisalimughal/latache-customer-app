import 'package:latache/core/locale/app_text.dart';
import 'package:dio/dio.dart';

/// The error envelope the Latache backend returns for a failed call, e.g.
///
/// ```json
/// {"statusCode":409,"code":"ROLE_ALREADY_ENABLED",
///  "message":"Customer role is already enabled for this account."}
/// ```
///
/// A 400 additionally carries per-field validation messages:
///
/// ```json
/// {"statusCode":400,"code":"VALIDATION_ERROR","message":"Validation failed",
///  "errors":[{"field":"email","messages":["email must be an email"]}]}
/// ```
class ApiError {
  final int? statusCode;
  final String? code;
  final String message;
  final Map<String, List<String>> fieldErrors;

  ApiError({
    this.statusCode,
    this.code,
    required this.message,
    this.fieldErrors = const {},
  });

  bool get isValidationError =>
      code == 'VALIDATION_ERROR' || fieldErrors.isNotEmpty;

  /// The message to put in front of the user: the first field-level complaint
  /// when there is one (it is far more actionable than "Validation failed"),
  /// otherwise the envelope message.
  String get displayMessage {
    for (final messages in fieldErrors.values) {
      if (messages.isNotEmpty) return messages.first;
    }
    return message;
  }

  /// The API words a rejected phone number in its own field names and in
  /// English ("phoneNumber is not a valid number for the given
  /// phoneCountryCode"), so the customer gets a sentence they can act on.
  static String _readable(String field, String message) =>
      field == 'phoneNumber' && message.startsWith('phoneNumber ')
      ? appText.errInvalidPhoneNumber
      : message;

  static ApiError fromJson(Map<String, dynamic> json) {
    final Map<String, List<String>> fields = {};
    final errors = json['errors'];
    if (errors is List) {
      for (final entry in errors) {
        if (entry is Map) {
          final field = entry['field']?.toString();
          final messages = entry['messages'];
          if (field != null && messages is List) {
            fields[field] = messages
                .map((m) => _readable(field, m.toString()))
                .toList();
          }
        }
      }
    }

    final int? status = json['statusCode'] is int
        ? json['statusCode']
        : int.tryParse('${json['statusCode']}');
    final String? code = json['code']?.toString();
    // The limiter answers in English and in the server's own words; the
    // customer gets one in their language that says what to do.
    final bool limited = status == 429 || code == 'RATE_LIMITED';
    return ApiError(
      statusCode: status,
      code: code,
      message: limited
          ? appText.errTooManyAttempts
          : (json['message']?.toString() ?? appText.errSomethingWentWrong),
      fieldErrors: fields,
    );
  }

  /// Pulls the envelope out of whatever the network layer threw. Anything we
  /// cannot recognise (socket drops, timeouts, HTML error pages) still comes
  /// back as an [ApiError] so callers only ever deal with one type.
  static ApiError from(Object error) {
    if (error is ApiError) return error;

    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        return ApiError.fromJson(Map<String, dynamic>.from(data));
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiError(
            statusCode: error.response?.statusCode,
            message: appText.errServerTookTooLong,
          );
        case DioExceptionType.connectionError:
          return ApiError(message: appText.errNoInternet);
        default:
          return ApiError(
            statusCode: error.response?.statusCode,
            message: error.message ?? appText.errSomethingWentWrongTryAgain,
          );
      }
    }

    final text = error.toString();
    if (text.contains('SocketException')) {
      return ApiError(message: appText.errNoInternet);
    }
    return ApiError(
      message: text.isEmpty ? appText.errSomethingWentWrong : text,
    );
  }
}
