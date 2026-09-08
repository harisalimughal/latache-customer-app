import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/ForgotPassword/model/auth_message_response.dart';
import 'package:latache/Authentications/ForgotPassword/model/forgot_password_request.dart';
import 'package:latache/Authentications/ForgotPassword/model/reset_password_request.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/password_reset_service.dart';

const Map<String, dynamic> _forgotBody = {
  'success': true,
  'data': null,
  'message': 'If an eligible account exists, password reset instructions have been sent.',
};

const Map<String, dynamic> _resetBody = {
  'success': true,
  'data': null,
  'message': 'Password has been reset successfully.',
};

/// Stands in for the network layer: records what was posted to which endpoint
/// and replays a canned body, or throws whatever the backend would have thrown.
class _FakeDio implements IDio {
  final dynamic response;
  final Object? error;
  String? capturedUrl;
  dynamic capturedData;

  _FakeDio({this.response, this.error});

  @override
  Future iForgetPassword(String url, {data, Map<String, dynamic>? queryParameters}) =>
      _record(url, data);

  @override
  Future iResetPassword(String url, {data, Map<String, dynamic>? queryParameters}) =>
      _record(url, data);

  Future<dynamic> _record(String url, dynamic data) async {
    capturedUrl = url;
    capturedData = data;
    if (error != null) throw error!;
    return response;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used by these tests');
}

DioException _httpError(String path, int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

const ResetPasswordRequest _resetRequest = ResetPasswordRequest(
  email: 'user@example.com',
  otp: '334018',
  newPassword: 'NewPassword@123',
);

void main() {
  group('ForgotPasswordRequest', () {
    test('serialises just the email', () {
      expect(
        const ForgotPasswordRequest(email: 'user@example.com').toJson(),
        {'email': 'user@example.com'},
      );
    });
  });

  group('ResetPasswordRequest', () {
    test('serialises exactly the fields the endpoint expects', () {
      expect(_resetRequest.toJson(), {
        'email': 'user@example.com',
        'otp': '334018',
        'newPassword': 'NewPassword@123',
      });
    });

    test('keeps the new password out of the log-safe copy', () {
      expect(_resetRequest.toRedactedJson().containsKey('newPassword'), isFalse);
      expect(_resetRequest.toString(), isNot(contains('NewPassword@123')));
    });
  });

  group('AuthMessageResponse', () {
    test('parses the envelope even though data is null', () {
      final response = AuthMessageResponse.fromJson(_forgotBody);
      expect(response.success, isTrue);
      expect(response.message, startsWith('If an eligible account exists'));
    });

    test('survives a body with no message', () {
      final response = AuthMessageResponse.fromJson({'success': false});
      expect(response.success, isFalse);
      expect(response.message, '');
    });
  });

  group('PasswordResetService.forgotPassword', () {
    test('posts the email to the forgot-password endpoint', () async {
      final dio = _FakeDio(response: _forgotBody);
      final response = await PasswordResetService(dio).forgotPassword(
        request: const ForgotPasswordRequest(email: 'user@example.com'),
      );

      expect(dio.capturedUrl, 'api/auth/forgot-password');
      expect(dio.capturedData, {'email': 'user@example.com'});

      /// The reply is deliberately vague so an unknown address cannot be told
      /// apart from a known one — pass it through untouched.
      expect(response.message, startsWith('If an eligible account exists'));
    });

    test('surfaces a malformed email as an ApiError', () async {
      final dio = _FakeDio(
        error: _httpError('/api/auth/forgot-password', 400, {
          'statusCode': 400,
          'code': 'VALIDATION_ERROR',
          'message': 'Validation failed',
          'errors': [
            {
              'field': 'email',
              'messages': ['email must be an email'],
            },
          ],
        }),
      );

      expect(
        () => PasswordResetService(dio)
            .forgotPassword(request: const ForgotPasswordRequest(email: 'nope')),
        throwsA(isA<ApiError>()
            .having((e) => e.displayMessage, 'message', 'email must be an email')),
      );
    });
  });

  group('PasswordResetService.resetPassword', () {
    test('posts the code and the new password to the reset endpoint', () async {
      final dio = _FakeDio(response: _resetBody);
      final response =
          await PasswordResetService(dio).resetPassword(request: _resetRequest);

      expect(dio.capturedUrl, 'api/auth/reset-password');
      expect(dio.capturedData, _resetRequest.toJson());
      expect(response.success, isTrue);
    });

    test('surfaces a wrong or expired code', () async {
      final dio = _FakeDio(
        error: _httpError('/api/auth/reset-password', 400, {
          'statusCode': 400,
          'code': 'BAD_REQUEST',
          'message': 'Invalid or expired password reset OTP',
          'error': 'Bad Request',
        }),
      );

      expect(
        () => PasswordResetService(dio).resetPassword(request: _resetRequest),
        throwsA(isA<ApiError>()
            .having((e) => e.code, 'code', 'BAD_REQUEST')
            .having((e) => e.displayMessage, 'message',
                'Invalid or expired password reset OTP')),
      );
    });

    test('reports a weak password against the newPassword field', () async {
      final dio = _FakeDio(
        error: _httpError('/api/auth/reset-password', 400, {
          'statusCode': 400,
          'code': 'VALIDATION_ERROR',
          'message': 'Validation failed',
          'errors': [
            {
              'field': 'newPassword',
              'messages': [
                'newPassword must contain a letter, a number, and a special character',
                'newPassword must be longer than or equal to 8 characters',
              ],
            },
          ],
        }),
      );

      try {
        await PasswordResetService(dio).resetPassword(request: _resetRequest);
        fail('expected an ApiError');
      } on ApiError catch (error) {
        expect(error.isValidationError, isTrue);
        expect(error.fieldErrors['newPassword'], hasLength(2));
        expect(error.displayMessage,
            'newPassword must contain a letter, a number, and a special character');
      }
    });

    test('reports a malformed code against the otp field', () async {
      final dio = _FakeDio(
        error: _httpError('/api/auth/reset-password', 400, {
          'statusCode': 400,
          'code': 'VALIDATION_ERROR',
          'message': 'Validation failed',
          'errors': [
            {
              'field': 'otp',
              'messages': ['otp must contain exactly 6 digits'],
            },
          ],
        }),
      );

      try {
        await PasswordResetService(dio).resetPassword(request: _resetRequest);
        fail('expected an ApiError');
      } on ApiError catch (error) {
        expect(error.fieldErrors['otp'], ['otp must contain exactly 6 digits']);
      }
    });

    test('treats success:false as a failure even on a 2xx', () async {
      final dio = _FakeDio(response: {'success': false, 'message': 'Reset is disabled'});

      expect(
        () => PasswordResetService(dio).resetPassword(request: _resetRequest),
        throwsA(isA<ApiError>()
            .having((e) => e.displayMessage, 'message', 'Reset is disabled')),
      );
    });

    test('falls back to a readable message when the body says nothing', () async {
      final dio = _FakeDio(response: {'success': false});

      expect(
        () => PasswordResetService(dio).resetPassword(request: _resetRequest),
        throwsA(isA<ApiError>().having((e) => e.displayMessage, 'message',
            'We could not reset your password. Please try again.')),
      );
    });

    test('turns a dropped connection into a readable message', () async {
      final dio = _FakeDio(
        error: DioException(
          requestOptions: RequestOptions(path: '/api/auth/reset-password'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => PasswordResetService(dio).resetPassword(request: _resetRequest),
        throwsA(isA<ApiError>().having(
            (e) => e.displayMessage, 'message', contains('No internet connection'))),
      );
    });
  });
}
