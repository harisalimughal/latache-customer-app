// Sign-in style requests carry this install's id (and phone model); a server
// that does not know the fields yet does not break login.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/device_identity.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers every request; records what was sent.
class _Adapter implements HttpClientAdapter {
  _Adapter({this.refuseDeviceFields = false});

  final bool refuseDeviceFields;
  final List<Map<String, dynamic>> bodies = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final Map<String, dynamic> body = Map<String, dynamic>.from(options.data as Map);
    bodies.add(body);
    if (refuseDeviceFields && body.containsKey('deviceId')) {
      return ResponseBody.fromString(
        jsonEncode({'message': ['property deviceId should not exist']}),
        400,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Adapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(DeviceIdentityInterceptor(dio));
  return dio;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DeviceIdentity.resetForTest();
  });

  test('the install id is a version 4 UUID, made once and then kept', () async {
    final String? first = await DeviceIdentity.id();
    expect(first, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    DeviceIdentity.resetForTest(); // a new launch of the app
    expect(await DeviceIdentity.id(), first, reason: 'read back from storage, not made again');
  });

  test('login carries the id; other requests are left alone', () async {
    final _Adapter adapter = _Adapter();
    final Dio dio = _dio(adapter);

    await dio.post('api/auth/login', data: {'email': 'a@b.c', 'device': 'Latache'});
    expect(adapter.bodies.last['deviceId'], await DeviceIdentity.id());
    expect(adapter.bodies.last['email'], 'a@b.c');
    expect(adapter.bodies.last['device'], 'Latache', reason: 'the existing field is untouched');

    await dio.post('api/bookings', data: {'note': 'x'});
    expect(adapter.bodies.last.containsKey('deviceId'), isFalse);
  });

  test('every sign-in style route is covered', () async {
    final _Adapter adapter = _Adapter();
    final Dio dio = _dio(adapter);
    for (final String path in [
      'api/auth/customers/register',
      'api/auth/taskers/register',
      'api/auth/verify-email',
      'api/auth/resend-verification-email',
      'api/auth/social/google',
      'api/auth/social/apple',
      'api/auth/switch-role',
    ]) {
      await dio.post(path, data: {'x': 1});
      expect(adapter.bodies.last.containsKey('deviceId'), isTrue, reason: path);
    }
    await dio.post('api/auth/refresh', data: {'refreshToken': 't'});
    expect(adapter.bodies.last.containsKey('deviceId'), isFalse, reason: 'refresh is unchanged');
  });

  test('a server that refuses the new fields gets the login again without them', () async {
    final _Adapter adapter = _Adapter(refuseDeviceFields: true);
    final Dio dio = _dio(adapter);

    final Response<dynamic> response = await dio.post('api/auth/login', data: {'email': 'a@b.c'});
    expect(response.statusCode, 200);
    expect(adapter.bodies, hasLength(2));
    expect(adapter.bodies.first.containsKey('deviceId'), isTrue);
    expect(adapter.bodies.last.containsKey('deviceId'), isFalse);
    expect(adapter.bodies.last['email'], 'a@b.c');
  });
}
