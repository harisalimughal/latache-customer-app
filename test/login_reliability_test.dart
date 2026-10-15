import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/SignIn/viewmodel/signin_viewmodel.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/core/locale/app_text.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';
import 'package:latache/services/sign_in_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, dynamic> _ok = {
  'success': true,
  'data': {
    'user': {
      'id': 1,
      'email': 'a@b.co',
      'role': 'customer',
      'isVerified': true,
      'accountStatus': 'active',
    },
    'tokens': {'accessToken': 'a', 'refreshToken': 'r', 'tokenType': 'Bearer'},
  },
  'message': 'Login successful.',
};

/// Answers each login attempt from [script], in order: a map is a response,
/// anything else is thrown.
class _ScriptedDio implements IDio {
  _ScriptedDio(this.script);

  final List<Object> script;
  int calls = 0;

  @override
  Future iLogin(
    String url, {
    data,
    Map<String, dynamic>? queryParameters,
  }) async {
    final Object next =
        script[calls < script.length ? calls : script.length - 1];
    calls++;
    if (next is Map) return next;
    throw next;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not used here');
}

class _View implements LoginView {
  final List<String> errors = [];
  final List<String> screens = [];

  /// A screen the customer has already left refuses every call.
  bool gone = false;

  @override
  showError(String msg) {
    if (gone) throw StateError('This widget has been unmounted');
    errors.add(msg);
  }

  @override
  showSuccess(String msg) {
    if (gone) throw StateError('This widget has been unmounted');
  }

  @override
  gotoScreen(String goto, String routeType) {
    if (gone) throw StateError('This widget has been unmounted');
    screens.add(goto);
  }

  @override
  setViewModel(t) {}
}

DioException _http(int status, [Map<String, dynamic>? body]) {
  final RequestOptions options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data:
          body ??
          {'statusCode': status, 'message': 'Invalid email or password'},
    ),
  );
}

DioException get _offline => DioException(
  requestOptions: RequestOptions(path: '/'),
  type: DioExceptionType.connectionError,
  error: const SocketException('no route'),
);

SignInViewModel _model(_ScriptedDio dio, _View view) {
  final SignInViewModel model = SignInViewModel()..retryDelay = Duration.zero;
  model.init(loginView: view, service: SignInApiService(dio));
  return model;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    useAppTextLocale(AppLocale.english);
  });

  test('refused credentials end the stored session', () async {
    final _View view = _View();
    await _model(
      _ScriptedDio([_http(401)]),
      view,
    ).doLogin(userEmail: 'a@b.co', userPass: 'wrong', type: 'm');
    expect(view.errors, isNotEmpty);
    expect(await SharedPrefs().getLogoutOk(), isTrue);
  });

  test('a dropped connection does not end the stored session', () async {
    final _View view = _View();
    await SharedPrefs().isLogoutOk(isOK: false);
    await _model(
      _ScriptedDio([_offline]),
      view,
    ).doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');
    expect(view.errors, isNotEmpty);
    // Still signed in as far as the next launch is concerned.
    expect(await SharedPrefs().getLogoutOk(), isFalse);
  });

  test(
    'a silent re-login that hits a bad connection tries once more',
    () async {
      final _View view = _View();
      final _ScriptedDio dio = _ScriptedDio([_offline, _ok]);
      await _model(
        dio,
        view,
      ).doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 's');
      expect(dio.calls, 2);
      expect(view.errors, isEmpty);
      expect(view.screens, isNotEmpty);
    },
  );

  test('a silent re-login does not retry forever', () async {
    final _View view = _View();
    final _ScriptedDio dio = _ScriptedDio([_offline]);
    await _model(
      dio,
      view,
    ).doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 's');
    expect(dio.calls, 2);
    expect(view.errors, hasLength(1));
  });

  test('a rejected silent re-login is not retried', () async {
    // Retrying a wrong password would only count toward the account lockout.
    final _View view = _View();
    final _ScriptedDio dio = _ScriptedDio([_http(401)]);
    await _model(
      dio,
      view,
    ).doLogin(userEmail: 'a@b.co', userPass: 'stale', type: 's');
    expect(dio.calls, 1);
    expect(await SharedPrefs().getLogoutOk(), isTrue);
  });

  test(
    'being rate limited says to wait, in the customer\'s language',
    () async {
      final _View view = _View();
      await _model(
        _ScriptedDio([
          _http(429, {
            'statusCode': 429,
            'code': 'RATE_LIMITED',
            'message': 'ThrottlerException: Too Many Requests',
          }),
        ]),
        view,
      ).doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');
      expect(view.errors.single, appText.errTooManyAttempts);
      expect(view.errors.single, isNot(contains('Throttler')));
    },
  );

  test(
    'a screen that has closed does not turn a good login into a failure',
    () async {
      final _View view = _View()..gone = true;
      await SharedPrefs().isLogoutOk(isOK: false);

      // Must neither throw nor treat the answered login as refused.
      await _model(
        _ScriptedDio([_ok]),
        view,
      ).doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');

      expect(await SharedPrefs().getLogoutOk(), isFalse);
      expect(view.errors, isEmpty);
    },
  );

  test('a closed screen cannot break the error report either', () async {
    final _View view = _View()..gone = true;
    await _model(
      _ScriptedDio([_http(401)]),
      view,
    ).doLogin(userEmail: 'a@b.co', userPass: 'bad', type: 'm');
    expect(await SharedPrefs().getLogoutOk(), isTrue);
  });

  test('signing out keeps the phone\'s language', () async {
    SharedPreferences.setMockInitialValues({'LangCode': 'fr', 'email': 'x'});
    await SharedPrefs().clearSharedPreData();
    expect(await SharedPrefs().getLangCode(), 'fr');
    expect(await SharedPrefs().getLogoutOk(), isTrue);
  });

  // Sign-up and email verification can bring the user back to a second Login
  // on top of the first. The view model used to keep only the newest screen,
  // so once that one closed a successful login was told to a dead screen and
  // the user stayed on the login screen.
  group('more than one login screen', () {
    test('when the newer screen closes, the older one is told', () async {
      final _View first = _View();
      final _View second = _View();
      final SignInViewModel model = _model(_ScriptedDio([_ok]), first);
      model.init(
        loginView: second,
        service: SignInApiService(_ScriptedDio([_ok])),
      );

      second.gone = true;
      model.detach(second);

      await model.doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');
      expect(first.screens, ['Homescreen']);
      expect(second.screens, isEmpty);
    });

    test('the newest open screen is the one told', () async {
      final _View first = _View();
      final _View second = _View();
      final SignInViewModel model = _model(_ScriptedDio([_ok]), first);
      model.init(
        loginView: second,
        service: SignInApiService(_ScriptedDio([_ok])),
      );

      await model.doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');
      expect(second.screens, ['Homescreen']);
      expect(first.screens, isEmpty);
    });

    test('a screen that attaches twice is still only one', () async {
      final _View view = _View();
      final SignInViewModel model = _model(_ScriptedDio([_ok]), view);
      model.init(
        loginView: view,
        service: SignInApiService(_ScriptedDio([_ok])),
      );
      model.detach(view);

      // Gone after a single detach: nothing left to tell, and no throw.
      await model.doLogin(userEmail: 'a@b.co', userPass: 'pw', type: 'm');
      expect(view.screens, isEmpty);
    });
  });
}
