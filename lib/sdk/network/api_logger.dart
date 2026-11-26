import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs every request, response and failure that leaves the app.
///
/// It sits on the Dio instances rather than in [FlutterDio], so one place
/// covers every verb and every path — including login, signup and password
/// reset, which use their own instances and used to log nothing.
///
/// **Debug only.** In a release build it does nothing: request bodies carry
/// passwords, card details and Stripe secrets, and device logs are readable by
/// other software on the phone.
///
/// Even in debug, the values below are redacted rather than printed — a token
/// pasted into a bug report is a live credential.
class ApiLogger extends Interceptor {
  const ApiLogger();

  /// Header names whose values are never printed, lower-cased for matching.
  static const Set<String> _secretHeaders = {
    'authorization',
    'x-api-key',
    'cookie',
    'set-cookie',
  };

  /// Body fields whose values are never printed.
  static const Set<String> _secretFields = {
    'password',
    'newpassword',
    'currentpassword',
    'confirmpassword',
    'token',
    'accesstoken',
    'refreshtoken',
    'clientsecret',
    // What lets the payment sheet read a customer's saved cards — a live
    // credential for that customer until it expires. `secret` covers the key
    // arriving as Stripe's whole ephemeral-key object rather than its value.
    'ephemeralkey',
    'ephemeralkeysecret',
    'customerephemeralkeysecret',
    'customersessionclientsecret',
    'secret',
    'cvv',
    'cardnumber',
    'number',
  };

  /// Bodies longer than this are cut — a page of taskers is not worth
  /// scrolling past to find the request under it.
  static const int _maxBodyChars = 2000;

  /// Headers are off by default: they are the same three lines on every call
  /// and only add noise. Flip this to `true` while debugging auth or headers.
  static const bool logHeaders = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final String query = options.queryParameters.isEmpty
          ? ''
          : '\n  query   : ${formatBody(options.queryParameters)}';
      final String body = options.data == null
          ? ''
          : '\n  body    : ${formatBody(options.data)}';
      final String headers = logHeaders
          ? '\n  headers : ${formatBody(redactHeaders(options.headers))}'
          : '';

      log(
        '──▶ ${options.method} ${fullUrl(options)}'
        '$headers'
        '$query'
        '$body',
        name: 'API',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      log(
        '◀── ${response.statusCode} ${response.requestOptions.method} '
        '${fullUrl(response.requestOptions)}'
        '\n  body    : ${formatBody(response.data)}',
        name: 'API',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final int? status = err.response?.statusCode;
      log(
        '✖── ${status ?? err.type.name} ${err.requestOptions.method} '
        '${fullUrl(err.requestOptions)}'
        '\n  message : ${err.message ?? '(none)'}'
        '\n  body    : ${formatBody(err.response?.data)}',
        name: 'API',
      );
    }
    handler.next(err);
  }

  /// The full URL, so a logged line can be pasted straight into a client.
  @visibleForTesting
  String fullUrl(RequestOptions options) {
    final String base = options.baseUrl.endsWith('/')
        ? options.baseUrl.substring(0, options.baseUrl.length - 1)
        : options.baseUrl;
    final String path = options.path.startsWith('/')
        ? options.path
        : '/${options.path}';
    return '$base$path';
  }

  /// Header values that are credentials come back masked.
  @visibleForTesting
  Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) => {
    for (final MapEntry<String, dynamic> entry in headers.entries)
      entry.key: _secretHeaders.contains(entry.key.toLowerCase())
          ? _redacted(entry.value)
          : entry.value,
  };

  /// Keeps the shape of a secret without revealing it: a bearer token still
  /// reads as "Bearer ***(214)", which is enough to tell "signed in" from
  /// "signed out" while debugging.
  String _redacted(Object? value) {
    final String text = '$value';
    if (text.toLowerCase().startsWith('bearer ')) {
      final String token = text.substring(7);
      return token.isEmpty ? 'Bearer (empty)' : 'Bearer ***(${token.length})';
    }
    return text.isEmpty ? '(empty)' : '***(${text.length})';
  }

  /// JSON, indented, with secret fields masked at any depth.
  @visibleForTesting
  String formatBody(Object? value) {
    if (value == null) return '(none)';
    // A downloaded file (a PDF, say) is not worth thousands of log lines.
    if (value is List<int>) return '<${value.length} bytes>';
    try {
      final Object? masked = _mask(value);
      // FormData and streams are not JSON; they print as themselves.
      if (masked is! Map && masked is! List) return masked.toString();
      final String encoded = const JsonEncoder.withIndent('  ').convert(masked);
      return encoded.length > _maxBodyChars
          ? '${encoded.substring(0, _maxBodyChars)}… (${encoded.length} chars)'
          : encoded;
    } catch (_) {
      // Anything that will not encode is still worth seeing.
      final String text = value.toString();
      return text.length > _maxBodyChars
          ? '${text.substring(0, _maxBodyChars)}…'
          : text;
    }
  }

  Object? _mask(Object? value) {
    if (value is Map) {
      return {
        for (final MapEntry<Object?, Object?> entry in value.entries)
          '${entry.key}': _secretFields.contains('${entry.key}'.toLowerCase())
              ? _redacted(entry.value)
              : _mask(entry.value),
      };
    }
    if (value is List) return value.map(_mask).toList();
    if (value is num || value is bool || value is String) return value;
    return value?.toString();
  }
}
