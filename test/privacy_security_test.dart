import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Profile/view/privacy_security_screen.dart';
import 'package:latache/Profile/view_model/privacy_security_view_model.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/rate_app.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/account_security_service.dart';

/// Replays canned sessions and records every call, keyed "VERB url".
class _FakeDio implements IDio {
  _FakeDio({List<Map<String, dynamic>>? sessions, this.failOn = const {}})
    : sessions = sessions ?? <Map<String, dynamic>>[];

  final List<Map<String, dynamic>> sessions;
  final Map<String, DioException> failOn;
  final List<String> calls = <String>[];
  Map<String, dynamic>? lastBody;

  Future<dynamic> _run(String key, [dynamic data]) async {
    calls.add(key);
    if (data is Map) lastBody = Map<String, dynamic>.from(data);
    final DioException? error = failOn[key];
    if (error != null) throw error;
    return <String, dynamic>{'success': true, 'data': null};
  }

  @override
  Future iGet(String url, {Map<String, dynamic>? queryParameters}) async {
    calls.add('GET $url');
    final DioException? error = failOn['GET $url'];
    if (error != null) throw error;
    return <String, dynamic>{
      'success': true,
      'data': {'sessions': sessions},
    };
  }

  @override
  Future iPatch(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _run('PATCH $url', data);

  @override
  Future iDelete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) => _run('DELETE $url', data);

  @override
  Future iPost(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _run('POST $url', data);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used here');
}

DioException _http(int status, [Map<String, dynamic>? body]) {
  final RequestOptions options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: body ?? {'statusCode': status, 'message': 'x'},
    ),
  );
}

Map<String, dynamic> _session(int id, String device, String lastUsed) => {
  'id': id,
  'device': device,
  'ipAddress': '10.0.0.$id',
  'lastUsedAt': lastUsed,
  'createdAt': lastUsed,
};

PrivacySecurityViewModel _model(_FakeDio dio) =>
    PrivacySecurityViewModel(service: AccountSecurityService(dio));

void main() {
  group('the devices list', () {
    test('lists the newest activity first', () async {
      final _FakeDio dio = _FakeDio(
        sessions: [
          _session(1, 'Old phone', '2026-01-01T10:00:00.000Z'),
          _session(2, 'New phone', '2026-06-01T10:00:00.000Z'),
        ],
      );
      final PrivacySecurityViewModel model = _model(dio);
      await model.loadSessions();
      expect(model.sessions.map((s) => s.device), ['New phone', 'Old phone']);
    });

    test('signing one device out removes it and re-reads the list', () async {
      final _FakeDio dio = _FakeDio(
        sessions: [_session(7, 'Tablet', '2026-06-01T10:00:00.000Z')],
      );
      final PrivacySecurityViewModel model = _model(dio);
      await model.loadSessions();
      await model.revoke(model.sessions.single);
      expect(dio.calls, contains('DELETE api/auth/sessions/7'));
      // Once to show it, once to confirm after the revoke.
      expect(dio.calls.where((c) => c == 'GET api/auth/sessions').length, 2);
    });

    test('a 401 on the list means this session was ended elsewhere', () async {
      final _FakeDio dio = _FakeDio(failOn: {'GET api/auth/sessions': _http(401)});
      final PrivacySecurityViewModel model = _model(dio);
      int ended = 0;
      model.sessionEnded = () => ended++;
      await model.loadSessions();
      expect(ended, 1);
    });

    test('a failed first load offers a retry rather than an empty list', () async {
      final _FakeDio dio = _FakeDio(failOn: {'GET api/auth/sessions': _http(500)});
      final PrivacySecurityViewModel model = _model(dio);
      await model.loadSessions();
      expect(model.sessionsFailed, isTrue);
    });

    test('signing out everywhere ends this session too', () async {
      final _FakeDio dio = _FakeDio();
      final PrivacySecurityViewModel model = _model(dio);
      int ended = 0;
      model.sessionEnded = () => ended++;
      await model.signOutEverywhere();
      expect(dio.calls, ['POST api/auth/sessions/logout-all']);
      expect(ended, 1);
    });
  });

  group('changing the password', () {
    test('sends both passwords, then ends the session', () async {
      final _FakeDio dio = _FakeDio();
      final PrivacySecurityViewModel model = _model(dio);
      int ended = 0;
      model.sessionEnded = () => ended++;

      final bool ok = await model.changePassword(
        currentPassword: 'old-pass',
        newPassword: 'new-pass',
      );

      expect(ok, isTrue);
      expect(dio.calls, ['PATCH api/auth/change-password']);
      expect(dio.lastBody, {
        'currentPassword': 'old-pass',
        'newPassword': 'new-pass',
      });
      // The server has revoked every session, this one included.
      expect(ended, 1);
    });

    test('a wrong current password keeps the customer signed in', () async {
      final _FakeDio dio = _FakeDio(
        failOn: {'PATCH api/auth/change-password': _http(401)},
      );
      final PrivacySecurityViewModel model = _model(dio);
      int ended = 0;
      String? shown;
      model.sessionEnded = () => ended++;
      model.onError = (String m) => shown = m;

      final bool ok = await model.changePassword(
        currentPassword: 'wrong',
        newPassword: 'new-pass',
      );

      expect(ok, isFalse);
      expect(ended, 0);
      expect(shown, isNotNull);
    });

    test('a rejected new password paints its own field', () async {
      final _FakeDio dio = _FakeDio(
        failOn: {
          'PATCH api/auth/change-password': _http(400, {
            'statusCode': 400,
            'code': 'VALIDATION_ERROR',
            'message': 'Validation failed',
            'errors': [
              {
                'field': 'newPassword',
                'messages': ['newPassword must contain a letter'],
              },
            ],
          }),
        },
      );
      final PrivacySecurityViewModel model = _model(dio);
      model.onError = (_) {};
      await model.changePassword(currentPassword: 'a', newPassword: 'b');
      expect(model.fieldError('newPassword'), isNotNull);
    });
  });

  group('the screen', () {
    Future<void> pump(WidgetTester tester, _FakeDio dio, VoidCallback onEnded) {
      return tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocale.supportedLocales,
          home: PrivacySecurityScreen(
            onSessionEnded: onEnded,
            viewModel: _model(dio),
          ),
        ),
      );
    }

    testWidgets('refuses mismatched passwords without calling the server', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final _FakeDio dio = _FakeDio();
      int ended = 0;
      await pump(tester, dio, () => ended++);
      await tester.pumpAndSettle();

      final Finder fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'current-pw');
      await tester.enterText(fields.at(1), 'new-pw-1');
      await tester.enterText(fields.at(2), 'new-pw-2');
      await tester.tap(find.text('Change password').last);
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(dio.calls.where((c) => c.startsWith('PATCH')), isEmpty);
      expect(ended, 0);
    });

    testWidgets('a matching change calls the server and signs out', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final _FakeDio dio = _FakeDio();
      int ended = 0;
      await pump(tester, dio, () => ended++);
      await tester.pumpAndSettle();

      final Finder fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'current-pw');
      await tester.enterText(fields.at(1), 'new-pw-1');
      await tester.enterText(fields.at(2), 'new-pw-1');
      await tester.tap(find.text('Change password').last);
      await tester.pumpAndSettle();

      expect(dio.calls, contains('PATCH api/auth/change-password'));
      expect(ended, 1);
      // Let the "Password changed" toast run out its timer.
      await tester.pump(const Duration(seconds: 10));
    });
  });

  group('Rate the App', () {
    test('has nowhere to go until the app has a listing', () {
      expect(
        RateApp.storeUriFor(
          platform: TargetPlatform.android,
          appStoreId: '',
          playPackage: '',
        ),
        isNull,
      );
      expect(
        RateApp.storeUriFor(
          platform: TargetPlatform.iOS,
          appStoreId: '',
          playPackage: 'com.latache.app',
        ),
        isNull,
      );
    });

    test('points each platform at its own store', () {
      expect(
        RateApp.storeUriFor(
          platform: TargetPlatform.android,
          appStoreId: '123',
          playPackage: 'com.latache.app',
        )?.toString(),
        'https://play.google.com/store/apps/details?id=com.latache.app',
      );
      expect(
        RateApp.storeUriFor(
          platform: TargetPlatform.iOS,
          appStoreId: '123',
          playPackage: 'com.latache.app',
        )?.toString(),
        'https://apps.apple.com/app/id123?action=write-review',
      );
    });
  });
}
