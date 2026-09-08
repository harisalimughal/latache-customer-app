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

  bool get isValidationError => code == 'VALIDATION_ERROR' || fieldErrors.isNotEmpty;

  /// The message to put in front of the user: the first field-level complaint
  /// when there is one (it is far more actionable than "Validation failed"),
  /// otherwise the envelope message.
  String get displayMessage {
    for (final messages in fieldErrors.values) {
      if (messages.isNotEmpty) return messages.first;
    }
    return message;
  }

  static ApiError fromJson(Map<String, dynamic> json) {
    final Map<String, List<String>> fields = {};
    final errors = json['errors'];
    if (errors is List) {
      for (final entry in errors) {
        if (entry is Map) {
          final field = entry['field']?.toString();
          final messages = entry['messages'];
          if (field != null && messages is List) {
            fields[field] = messages.map((m) => m.toString()).toList();
          }
        }
      }
    }

    return ApiError(
      statusCode: json['statusCode'] is int
          ? json['statusCode']
          : int.tryParse('${json['statusCode']}'),
      code: json['code']?.toString(),
      message: json['message']?.toString() ?? 'Something went wrong',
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
            message: 'The server took too long to respond. Please try again.',
          );
        case DioExceptionType.connectionError:
          return ApiError(
            message: 'No internet connection. Please check your network and try again.',
          );
        default:
          return ApiError(
            statusCode: error.response?.statusCode,
            message: error.message ?? 'Something went wrong. Please try again.',
          );
      }
    }

    final text = error.toString();
    if (text.contains('SocketException')) {
      return ApiError(
        message: 'No internet connection. Please check your network and try again.',
      );
    }
    return ApiError(message: text.isEmpty ? 'Something went wrong' : text);
  }
}
