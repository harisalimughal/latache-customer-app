import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/signup/model/Signup_model.dart';
import 'package:latache/Authentications/signup/model/signup_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/api_response.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/signupapi_service.dart';

const Map<String, dynamic> _successBody = {
  'success': true,
  'data': {
    'user': {
      'id': 18,
      'firstName': 'Sarah',
      'lastName': 'Ahmed',
      'email': 'sarah@example1.com',
      'phoneCountryCode': '+212',
      'phoneNumber': '612345678',
      'preferredLanguage': 'en',
      'zipCode': '10001',
      'profilePicture': '',
      'role': 'customer',
      'roles': ['customer'],
      'accountStatus': 'pending_verification',
      'isVerified': false,
      'primaryRole': 'customer',
      'activeRole': 'customer',
    },
    'tokens': {
      'accessToken': 'access-token',
      'refreshToken': 'refresh-token',
      'tokenType': 'Bearer',
    },
    'verificationRequired': true,
  },
  'message': 'Customer account created. Verify the email with the six-digit OTP.',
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
  Future iSignup(String url, {data, Map<String, dynamic>? queryParameters}) async {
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
  final options = RequestOptions(path: '/api/auth/customers/register');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

const SignupRequest _request = SignupRequest(
  firstName: 'Sarah',
  lastName: 'Ahmed',
  email: 'sarah@example.com',
  phoneCountryCode: '+212',
  phoneNumber: '612345678',
  password: 'StrongPassword@123',
  zipCode: '10001',
  acceptedTermsAndPrivacyPolicy: true,
  device: 'Chrome on Windows',
  preferredLanguage: 'en',
);

void main() {
  group('SignupRequest', () {
    test('serialises exactly the fields the endpoint expects', () {
      expect(_request.toJson(), {
        'firstName': 'Sarah',
        'lastName': 'Ahmed',
        'email': 'sarah@example.com',
        'phoneCountryCode': '+212',
        'phoneNumber': '612345678',
        'password': 'StrongPassword@123',
        'zipCode': '10001',
        'acceptedTermsAndPrivacyPolicy': true,
        'device': 'Chrome on Windows',
        'preferredLanguage': 'en',
      });
    });

    test('keeps the password out of the log-safe copy', () {
      expect(_request.toRedactedJson().containsKey('password'), isFalse);
      expect(_request.toString(), isNot(contains('StrongPassword@123')));
    });
  });

  group('SignupResponse', () {
    test('parses the user, tokens and verification flag', () {
      final response = SignupResponse.fromJson(_successBody);

      expect(response.success, isTrue);
      expect(response.message, startsWith('Customer account created'));
      expect(response.verificationRequired, isTrue);

      final user = response.user!;
      expect(user.id, 18);
      expect(user.fullName, 'Sarah Ahmed');
      expect(user.email, 'sarah@example1.com');
      expect(user.fullPhoneNumber, '+212612345678');
      expect(user.roles, ['customer']);
      expect(user.isPendingVerification, isTrue);

      /// The cached copy keeps every field the server sent, not just the
      /// typed ones.
      expect(user.toJson()['activeRole'], 'customer');

      expect(response.tokens!.accessToken, 'access-token');
      expect(response.tokens!.refreshToken, 'refresh-token');
    });

    test('survives a body with no data envelope', () {
      final response = SignupResponse.fromJson({'success': false, 'message': 'nope'});
      expect(response.user, isNull);
      expect(response.tokens, isNull);
      expect(response.verificationRequired, isFalse);
    });
  });

  group('ApiResponse', () {
    test('accepts 201 Created, which is what register answers with', () {
      final result = ApiResponse().dioResponse(
        Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 201,
          data: _successBody,
        ),
      );
      expect(result, _successBody);
    });
  });

  group('ApiError', () {
    test('reads the duplicate-account envelope', () {
      final error = ApiError.from(_httpError(409, {
        'statusCode': 409,
        'code': 'ROLE_ALREADY_ENABLED',
        'message': 'Customer role is already enabled for this account.',
      }));

      expect(error.statusCode, 409);
      expect(error.code, 'ROLE_ALREADY_ENABLED');
      expect(error.displayMessage, 'Customer role is already enabled for this account.');
    });

    test('surfaces the first field message ahead of "Validation failed"', () {
      final error = ApiError.from(_httpError(400, {
        'statusCode': 400,
        'code': 'VALIDATION_ERROR',
        'message': 'Validation failed',
        'errors': [
          {
            'field': 'email',
            'messages': ['email must be an email'],
          },
        ],
      }));

      expect(error.isValidationError, isTrue);
      expect(error.fieldErrors['email'], ['email must be an email']);
      expect(error.displayMessage, 'email must be an email');
    });

    test('turns a dropped connection into a readable message', () {
      final error = ApiError.from(DioException(
        requestOptions: RequestOptions(path: '/'),
        type: DioExceptionType.connectionError,
      ));
      expect(error.displayMessage, contains('No internet connection'));
    });
  });

  group('apiLocale', () {
    test('passes through the locales the backend supports', () {
      expect(apiLocale('en'), 'en');
      expect(apiLocale('ar'), 'ar');
      expect(apiLocale('ary'), 'ary');
    });

    test('falls back to English for locales the backend rejects', () {
      /// The app also ships Urdu and Hindi; the API answers those with
      /// UNSUPPORTED_LOCALE.
      expect(apiLocale('ur'), 'en');
      expect(apiLocale('hi'), 'en');
      expect(apiLocale(null), 'en');
      expect(apiLocale('EN'), 'en');
    });
  });

  group('SignupApiService', () {
    test('posts the JSON body to the register endpoint', () async {
      final dio = _FakeDio(response: _successBody);
      final response = await SignupApiService(dio).signup(request: _request);

      expect(dio.capturedUrl, 'api/auth/customers/register');
      expect(dio.capturedData, _request.toJson());
      expect(response.user!.email, 'sarah@example1.com');
    });

    test('rethrows a rejected signup as an ApiError', () async {
      final dio = _FakeDio(
        error: _httpError(409, {
          'statusCode': 409,
          'code': 'ROLE_ALREADY_ENABLED',
          'message': 'Customer role is already enabled for this account.',
        }),
      );

      expect(
        () => SignupApiService(dio).signup(request: _request),
        throwsA(isA<ApiError>().having((e) => e.statusCode, 'statusCode', 409)),
      );
    });

    test('treats success:false as a failure even on a 2xx', () async {
      final dio = _FakeDio(response: {'success': false, 'message': 'Registration closed'});

      expect(
        () => SignupApiService(dio).signup(request: _request),
        throwsA(isA<ApiError>()
            .having((e) => e.displayMessage, 'message', 'Registration closed')),
      );
    });
  });
}
