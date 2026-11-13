import 'dart:developer';
import 'dart:io';
import 'dart:math' show Random;
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Who this install is, for the account's "Signed-in devices" list.
///
/// [id] is a random UUID made once on first launch and kept: it survives
/// logout and login, so the server can tell that the same phone signing in
/// again is the same device, and show one row for it. It is new after an
/// uninstall or "clear data". It is never read from the hardware.
/// [name] is the phone's model and OS, e.g. "Samsung SM-A546E · Android 14".
class DeviceIdentity {
  DeviceIdentity._();

  static const String _key = 'device_id';

  static String? _id;
  static String? _name;

  /// The install's id, created and stored on first use. Null only when
  /// storage is unavailable (then nothing is sent and sign-in goes on as before).
  static Future<String?> id() async {
    if (_id != null) return _id;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? stored = prefs.getString(_key);
      if (stored == null || stored.length < 16) {
        stored = newUuid();
        await prefs.setString(_key, stored);
      }
      return _id = stored;
    } catch (e) {
      log(e.toString(), name: 'id | DeviceIdentity');
      return null;
    }
  }

  /// "Samsung SM-A546E · Android 14", "iPhone15,2 · iOS 17.4"; empty if unknown.
  static Future<String> name() async {
    final String? known = _name;
    if (known != null) return known;
    try {
      final DeviceInfoPlugin plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final AndroidDeviceInfo info = await plugin.androidInfo;
        final String maker = _capitalise(info.manufacturer);
        final String model = info.model;
        final String phone = model.toLowerCase().startsWith(maker.toLowerCase()) ? model : '$maker $model';
        return _name = _trim('${phone.trim()} · Android ${info.version.release}');
      }
      if (Platform.isIOS) {
        final IosDeviceInfo info = await plugin.iosInfo;
        return _name = _trim('${info.utsname.machine} · iOS ${info.systemVersion}');
      }
    } catch (e) {
      log(e.toString(), name: 'name | DeviceIdentity');
    }
    return _name = '';
  }

  /// The two fields as the API takes them, left out when unknown.
  static Future<Map<String, String>> fields() async {
    final String? id = await DeviceIdentity.id();
    final String name = await DeviceIdentity.name();
    return {
      if (id != null) 'deviceId': id,
      if (name.isNotEmpty) 'deviceName': name,
    };
  }

  /// A random (version 4) UUID.
  static String newUuid([Random? random]) {
    final Random r = random ?? Random.secure();
    final List<int> b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    String hex(int from, int to) => b.sublist(from, to).map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  static String _capitalise(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static String _trim(String s) => s.length > 255 ? s.substring(0, 255) : s;

  @visibleForTesting
  static void resetForTest() {
    _id = null;
    _name = null;
  }
}

/// Adds [DeviceIdentity] to the sign-in style requests, and takes it back off if
/// the server (not yet updated) refuses the fields, so login never breaks over
/// them.
class DeviceIdentityInterceptor extends Interceptor {
  DeviceIdentityInterceptor(this._dio);

  final Dio _dio;

  static const String _sentFlag = 'deviceIdentitySent';

  /// Set on the second try, so the fields are not put back.
  static const String _skipFlag = 'deviceIdentitySkip';

  /// The requests that open a session. Every one of them takes `device` today.
  static final RegExp _paths = RegExp(
    r'auth/(login|customers/register|taskers/register|verify-email|resend-verification-email|switch-role|social/(google|apple))$',
  );

  bool _applies(RequestOptions options) =>
      options.method.toUpperCase() == 'POST' && options.data is Map && _paths.hasMatch(options.path.split('?').first);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_applies(options) && options.extra[_skipFlag] != true) {
      final Map<String, String> extra = await DeviceIdentity.fields();
      if (extra.isNotEmpty) {
        options.data = {...(options.data as Map), ...extra};
        options.extra[_sentFlag] = true;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions request = err.requestOptions;
    final bool refused = err.response?.statusCode == 400 &&
        request.extra[_sentFlag] == true &&
        '${err.response?.data}'.contains('deviceId');
    if (!refused) return handler.next(err);
    try {
      final Map data = Map.of(request.data as Map)
        ..remove('deviceId')
        ..remove('deviceName');
      request.extra[_sentFlag] = false;
      request.extra[_skipFlag] = true;
      handler.resolve(await _dio.fetch<dynamic>(request.copyWith(data: data)));
    } catch (_) {
      handler.next(err);
    }
  }
}
