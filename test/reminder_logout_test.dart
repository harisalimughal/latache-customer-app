import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/bookings_service.dart';
import 'package:latache/services/logout_service.dart';

/// Records the endpoint posted to, and throws [error] when given one.
class _FakeDio implements IDio {
  _FakeDio({this.error});

  final Object? error;
  final List<String> posted = <String>[];

  @override
  Future iPost(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    posted.add(url);
    if (error != null) throw error!;
    return <String, dynamic>{'success': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used here');
}

DioException _http(int status, Map<String, dynamic> body) {
  final RequestOptions options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('the reminder button', () {
    test('posts to the booking\'s reminder endpoint', () async {
      final _FakeDio dio = _FakeDio();
      await BookingsService(dio).sendReminder('42');
      expect(dio.posted, <String>['api/bookings/42/reminder']);
    });

    test('a repeat inside the cooldown surfaces its code', () async {
      final _FakeDio dio = _FakeDio(
        error: _http(429, {
          'statusCode': 429,
          'code': 'BOOKING_REMINDER_COOLDOWN',
          'message': 'A reminder was already sent recently',
        }),
      );
      await expectLater(
        BookingsService(dio).sendReminder('42'),
        throwsA(
          isA<ApiError>().having(
            (ApiError e) => e.code,
            'code',
            'BOOKING_REMINDER_COOLDOWN',
          ),
        ),
      );
    });
  });

  group('signing out', () {
    test('ends the session on the server', () async {
      final _FakeDio dio = _FakeDio();
      await LogoutService(dio).logout();
      expect(dio.posted, <String>['api/auth/logout']);
    });

    test('still lets the customer leave when the call fails', () async {
      final _FakeDio dio = _FakeDio(error: _http(500, {'message': 'down'}));
      // Offline or a server error must not trap someone in their account.
      await LogoutService(dio).logout();
      expect(dio.posted, <String>['api/auth/logout']);
    });
  });
}
