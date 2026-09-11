import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/sdk/network/api_logger.dart';
import 'package:latache/sdk/network/dio_instance.dart';

void main() {
  const ApiLogger logger = ApiLogger();

  group('what it prints', () {
    test('the full URL, ready to paste into a client', () {
      expect(
        logger.fullUrl(
          RequestOptions(baseUrl: 'https://example.test/', path: 'api/services'),
        ),
        'https://example.test/api/services',
      );
      // A leading slash on the path must not double up.
      expect(
        logger.fullUrl(
          RequestOptions(baseUrl: 'https://example.test', path: '/api/services'),
        ),
        'https://example.test/api/services',
      );
    });

    test('the request body, as readable JSON', () {
      final String body = logger.formatBody({
        'taskerId': '42',
        'amount': 100,
        'nested': {'ok': true},
      });

      expect(body, contains('"taskerId": "42"'));
      expect(body, contains('"amount": 100'));
      expect(body, contains('"ok": true'));
    });

    test('an absent body reads as none rather than "null"', () {
      expect(logger.formatBody(null), '(none)');
    });

    test('a long body is cut, and says how long it was', () {
      final String body = logger.formatBody({
        'items': List<String>.filled(500, 'a long-ish value'),
      });
      expect(body, endsWith('chars)'));
      expect(body.length, lessThan(2100));
    });

    test('something that will not encode still prints', () {
      // A FormData upload is not JSON; it must not swallow the log line.
      expect(logger.formatBody(FormData()), isNotEmpty);
    });
  });

  group('what it refuses to print', () {
    test('a bearer token, keeping only its shape', () {
      final Map<String, dynamic> headers = logger.redactHeaders({
        'Authorization': 'Bearer eyJhbGciOiJIUzI1NiJ9.super-secret',
        'x-api-key': 'live_key_abcdef',
        'Content-Type': 'application/json',
      });

      // The length is the token's, so the mask still tells a short token from
      // a long one without revealing either.
      expect(headers['Authorization'], 'Bearer ***(33)');
      expect('${headers['Authorization']}', isNot(contains('super-secret')));
      expect('${headers['x-api-key']}', isNot(contains('abcdef')));
      // Everything else is printed as sent.
      expect(headers['Content-Type'], 'application/json');
    });

    test('a signed-out bearer is distinguishable from a signed-in one', () {
      expect(
        logger.redactHeaders({'Authorization': 'Bearer '})['Authorization'],
        'Bearer (empty)',
      );
    });

    test('a password, at any depth', () {
      final String body = logger.formatBody({
        'email': 'sarah@example.com',
        'password': 'hunter2',
        'wrapper': {'confirmPassword': 'hunter2'},
      });

      expect(body, isNot(contains('hunter2')));
      // The field is still visible, so its presence can be debugged.
      expect(body, contains('"password"'));
      expect(body, contains('"email": "sarah@example.com"'));
    });

    test('Stripe secrets and card details', () {
      final String body = logger.formatBody({
        'clientSecret': 'seti_123_secret_example',
        'cardNumber': '4242424242424242',
        'cvv': '123',
        'accessToken': 'abc.def.ghi',
      });

      expect(body, isNot(contains('seti_123_secret_example')));
      expect(body, isNot(contains('4242424242424242')));
      expect(body, isNot(contains('123')));
      expect(body, isNot(contains('abc.def.ghi')));
    });

    test('the keys that unlock a customer\'s saved cards', () {
      final String body = logger.formatBody({
        'customerId': 'cus_123',
        'ephemeralKey': 'ek_test_flat',
        'customerSessionClientSecret': 'cuss_secret_example',
        // Stripe's sample servers send the whole key object.
        'customer': {
          'ephemeralKey': {'id': 'ephkey_1', 'secret': 'ek_test_nested'},
        },
      });

      expect(body, isNot(contains('ek_test_flat')));
      expect(body, isNot(contains('cuss_secret_example')));
      expect(body, isNot(contains('ek_test_nested')));
      // The customer id is an identifier, not a credential — still readable.
      expect(body, contains('cus_123'));
    });

    test('secrets inside a list of objects', () {
      final String body = logger.formatBody([
        {'password': 'one'},
        {'password': 'two'},
      ]);
      expect(body, isNot(contains('one')));
      expect(body, isNot(contains('two')));
    });
  });

  group('it never changes what is sent', () {
    test('a request passes through untouched', () {
      final RequestOptions options = RequestOptions(
        baseUrl: 'https://example.test/',
        path: 'api/auth/login',
        method: 'POST',
        data: {'email': 'a@b.c', 'password': 'hunter2'},
        headers: {'Authorization': 'Bearer abc123'},
      );

      logger.onRequest(options, RequestInterceptorHandler());

      expect(options.data, {'email': 'a@b.c', 'password': 'hunter2'});
      expect(options.headers['Authorization'], 'Bearer abc123');
    });

    test('a response passes through untouched', () {
      final Response<dynamic> response = Response<dynamic>(
        requestOptions: RequestOptions(path: 'api/services'),
        statusCode: 200,
        data: {'items': <Object>[]},
      );

      logger.onResponse(response, ResponseInterceptorHandler());
      expect(response.statusCode, 200);
      expect(response.data, {'items': <Object>[]});
    });
  });

  test('every Dio instance the app builds carries it', () {
    final List<Dio> instances = <Dio>[
      dioInstance('token'),
      loginDioInstance(),
      signupDioInstance(),
      forgetPassDioInstance(),
    ];

    for (final Dio dio in instances) {
      expect(
        dio.interceptors.whereType<ApiLogger>(),
        isNotEmpty,
        reason: 'an unlogged instance is a call nobody can debug',
      );
    }
  });
}
