import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/email_verification_service.dart';

/// Records what was posted and replays a canned body or error.
class _FakeDio implements IDio {
  _FakeDio({this.response, this.error});

  final dynamic response;
  final Object? error;
  String? url;
  Map<String, dynamic>? data;

  @override
  Future iForgetPassword(String url, {data, Map<String, dynamic>? queryParameters}) async {
    this.url = url;
    this.data = Map<String, dynamic>.from(data as Map);
    if (error != null) throw error!;
    return response;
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
  test('verifying posts the email and code to verify-email', () async {
    final _FakeDio dio = _FakeDio(response: {
      'success': true,
      'message': 'Email verified successfully.',
      'data': {
        'user': {'id': 12, 'email': 'sarah@example.com', 'isVerified': true},
        'tokens': {'accessToken': 'a', 'refreshToken': 'r', 'tokenType': 'Bearer'},
      },
    });
    final response = await EmailVerificationService(dio)
        .verifyEmail(email: ' sarah@example.com ', otp: '123456');

    expect(dio.url, 'api/auth/verify-email');
    expect(dio.data!['email'], 'sarah@example.com');
    expect(dio.data!['otp'], '123456');
    expect(response.user?.isVerified, isTrue);
  });

  test('a wrong code surfaces the server message', () async {
    final _FakeDio dio = _FakeDio(
      error: _http(400, {
        'statusCode': 400,
        'message': 'Invalid or expired code',
      }),
    );
    await expectLater(
      EmailVerificationService(dio).verifyEmail(email: 'a@b.co', otp: '000000'),
      throwsA(isA<ApiError>().having((e) => e.statusCode, 'status', 400)),
    );
  });

  test('resending posts to resend-verification-email', () async {
    final _FakeDio dio = _FakeDio(response: {
      'success': true,
      'data': {'delivery': 'OTP_SENT_IF_ELIGIBLE'},
      'message': 'If an unverified account exists, a verification code has been sent.',
    });
    final response =
        await EmailVerificationService(dio).resendVerification(email: 'a@b.co');
    expect(dio.url, 'api/auth/resend-verification-email');
    expect(dio.data!['email'], 'a@b.co');
    expect(response.success, isTrue);
  });
}
