import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/SignIn/Model/LoginResponse.dart';
import 'package:latache/Authentications/SignIn/Model/login_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/sign_in_service.dart';

const Map<String, dynamic> _successBody = {
  'success': true,
  'data': {
    'user': {
      'id': 20,
      'firstName': 'atif',
      'lastName': 'mehmood',
      'email': 'atifmehmood255@gmail.com',
      'phoneCountryCode': '+92',
      'phoneNumber': '3125970968',
      'preferredLanguage': 'en',
      'zipCode': '44000',
      'profilePicture': '',
      'role': 'customer',
      'roles': ['customer'],
      'accountStatus': 'active',
      'isVerified': true,
      'primaryRole': 'customer',
      'activeRole': 'customer',
    },
    'tokens': {
      'accessToken': 'access-token',
      'refreshToken': 'refresh-token',
      'tokenType': 'Bearer',
    },
  },
  'message': 'Login successful.',
};

/// Stands in for the network layer: records what was posted and replays a
/// canned body, or throws whatever the backend would have thrown.
class _FakeDio implements IDio {
  final dynamic response;
  final Object? error;
  String? capturedUrl;
  dynamic capturedData;

  _FakeDio({this.response, this.error});

  @override
  Future iLogin(String url, {data, Map<String, dynamic>? queryParameters}) async {
    capturedUrl = url;
    capturedData = data;
    if (error != null) throw error!;
    return response;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used by these tests');
}

DioException _httpError(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/api/auth/login');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

const LoginRequest _request = LoginRequest(
  email: 'atifmehmood255@gmail.com',
  password: 'S12345678.',
  expectedRole: 'customer',
  device: 'Chrome on Windows',
);

void main() {
  group('LoginRequest', () {
    test('serialises exactly the fields the endpoint expects', () {
      expect(_request.toJson(), {
        'email': 'atifmehmood255@gmail.com',
        'password': 'S12345678.',
        'expectedRole': 'customer',
        'device': 'Chrome on Windows',
      });
    });

    test('signs in as a customer unless told otherwise', () {
      const request = LoginRequest(email: 'a@b.com', password: 'x', device: 'd');
      expect(request.toJson()['expectedRole'], 'customer');
    });

    test('keeps the password out of the log-safe copy', () {
      expect(_request.toRedactedJson().containsKey('password'), isFalse);
      expect(_request.toString(), isNot(contains('S12345678.')));
    });
  });

  group('LoginResponse', () {
    test('parses the user and the tokens', () {
      final response = LoginResponse.fromJson(_successBody);

      expect(response.success, isTrue);
      expect(response.message, 'Login successful.');
      expect(response.hasSession, isTrue);
      expect(response.verificationRequired, isFalse);

      final user = response.user!;
      expect(user.id, 20);
      expect(user.fullName, 'atif mehmood');
      expect(user.email, 'atifmehmood255@gmail.com');
      expect(user.fullPhoneNumber, '+923125970968');
      expect(user.role, 'customer');
      expect(user.isVerified, isTrue);

      /// The cached copy keeps every field the server sent, not just the
      /// typed ones.
      expect(user.toJson()['activeRole'], 'customer');

      expect(response.tokens!.accessToken, 'access-token');
      expect(response.tokens!.refreshToken, 'refresh-token');
      expect(response.tokens!.tokenType, 'Bearer');
    });

    test('flags an account that has not cleared its OTP', () {
      final body = {
        'success': true,
        'message': 'Login successful.',
        'data': {
          'user': {
            'id': 21,
            'email': 'new@example.com',
            'isVerified': false,
            'accountStatus': 'pending_verification',
          },
          'tokens': {'accessToken': 'a', 'refreshToken': 'r'},
        },
      };
      expect(LoginResponse.fromJson(body).verificationRequired, isTrue);
    });

    test('a body with no tokens is not a usable session', () {
      final response = LoginResponse.fromJson({
        'success': true,
        'message': 'Login successful.',
        'data': {'user': _successBody['data']['user']},
      });
      expect(response.tokens, isNull);
      expect(response.hasSession, isFalse);
    });

    test('survives a body with no data envelope', () {
      final response = LoginResponse.fromJson({'success': false, 'message': 'nope'});
      expect(response.user, isNull);
      expect(response.tokens, isNull);
      expect(response.hasSession, isFalse);
      expect(response.verificationRequired, isFalse);
    });
  });

  group('SignInApiService', () {
    test('posts the JSON body to the login endpoint', () async {
      final dio = _FakeDio(response: _successBody);
      final response = await SignInApiService(dio).login(request: _request);

      expect(dio.capturedUrl, 'api/auth/login');
      expect(dio.capturedData, _request.toJson());
      expect(response.user!.email, 'atifmehmood255@gmail.com');
    });

    test('rethrows wrong credentials as an ApiError', () async {
      final dio = _FakeDio(
        error: _httpError(401, {
          'statusCode': 401,
          'code': 'INVALID_CREDENTIALS',
          'message': 'Invalid email or password.',
        }),
      );

      expect(
        () => SignInApiService(dio).login(request: _request),
        throwsA(isA<ApiError>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.displayMessage, 'message', 'Invalid email or password.')),
      );
    });

    test('rethrows a role mismatch as an ApiError', () async {
      final dio = _FakeDio(
        error: _httpError(403, {
          'statusCode': 403,
          'code': 'ROLE_NOT_ENABLED',
          'message': 'Customer role is not enabled for this account.',
        }),
      );

      expect(
        () => SignInApiService(dio).login(request: _request),
        throwsA(isA<ApiError>().having((e) => e.statusCode, 'statusCode', 403)),
      );
    });

    test('treats success:false as a failure even on a 2xx', () async {
      final dio = _FakeDio(response: {'success': false, 'message': 'Account locked'});

      expect(
        () => SignInApiService(dio).login(request: _request),
        throwsA(isA<ApiError>()
            .having((e) => e.displayMessage, 'message', 'Account locked')),
      );
    });

    test('turns a dropped connection into a readable message', () async {
      final dio = _FakeDio(
        error: DioException(
          requestOptions: RequestOptions(path: '/api/auth/login'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => SignInApiService(dio).login(request: _request),
        throwsA(isA<ApiError>().having(
            (e) => e.displayMessage, 'message', contains('No internet connection'))),
      );
    });
  });
}
