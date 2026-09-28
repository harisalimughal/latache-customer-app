import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/sdk/network/token_refresher.dart';

class _MemoryStore implements TokenStore {
  _MemoryStore({this.access = 'old-access', this.refresh = 'refresh-1', this.guest = false});

  String access;
  String refresh;
  bool guest;

  @override
  Future<String> accessToken() async => access;
  @override
  Future<String> refreshToken() async => refresh;
  @override
  Future<bool> isGuest() async => guest;
  @override
  Future<void> save({required String accessToken, required String refreshToken}) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> saveGuestToken(String accessToken) async => access = accessToken;
}

DioException _status(int code) {
  final RequestOptions options = RequestOptions(path: 'api/x');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: code),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  test('a 401 renews the token and the request is sent again', () async {
    final _MemoryStore store = _MemoryStore();
    final List<String> spent = [];
    final TokenRefresher refresher = TokenRefresher(
      store: store,
      refreshCall: (token) async {
        spent.add(token);
        return {
          'success': true,
          'data': {'accessToken': 'new-access', 'refreshToken': 'refresh-2'},
        };
      },
    );
    final List<String> sentWith = [];

    final String result = await withFreshToken((token) async {
      sentWith.add(token);
      if (token == 'old-access') throw _status(401);
      return 'ok';
    }, store: store, refresher: refresher);

    expect(result, 'ok');
    expect(sentWith, ['old-access', 'new-access']);
    expect(spent, ['refresh-1']);
    // The rotated refresh token replaces the spent one.
    expect(store.refresh, 'refresh-2');
  });

  test('many calls refused at once spend the refresh token only once', () async {
    // Reusing a rotated refresh token makes the backend revoke every session.
    final _MemoryStore store = _MemoryStore();
    int refreshes = 0;
    final TokenRefresher refresher = TokenRefresher(
      store: store,
      refreshCall: (token) async {
        refreshes++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return {'accessToken': 'new-access', 'refreshToken': 'refresh-2'};
      },
    );
    Future<String> call() => withFreshToken((token) async {
      if (token == 'old-access') throw _status(401);
      return token;
    }, store: store, refresher: refresher);

    final List<String> results = await Future.wait([call(), call(), call()]);
    expect(results, everyElement('new-access'));
    expect(refreshes, 1);

    // A request that was sent with the old token after the refresh finished
    // just retries with the new one.
    expect(await refresher.renew('old-access'), isTrue);
    expect(refreshes, 1);
  });

  test('a refused refresh passes the original 401 back', () async {
    final _MemoryStore store = _MemoryStore();
    final TokenRefresher refresher = TokenRefresher(
      store: store,
      refreshCall: (token) async => throw _status(401),
    );
    int sends = 0;
    await expectLater(
      withFreshToken((token) async {
        sends++;
        throw _status(401);
      }, store: store, refresher: refresher),
      throwsA(isA<DioException>()),
    );
    expect(sends, 1);
    expect(store.access, 'old-access');
  });

  test('other failures are not retried', () async {
    final _MemoryStore store = _MemoryStore();
    int refreshes = 0;
    final TokenRefresher refresher = TokenRefresher(
      store: store,
      refreshCall: (token) async {
        refreshes++;
        return const {};
      },
    );
    await expectLater(
      withFreshToken<String>((token) async => throw _status(403),
          store: store, refresher: refresher),
      throwsA(isA<DioException>()),
    );
    expect(refreshes, 0);
  });

  test('an expired guest token is replaced with a new guest token', () async {
    final _MemoryStore store = _MemoryStore(access: 'guest-old', refresh: '', guest: true);
    final TokenRefresher refresher = TokenRefresher(
      store: store,
      refreshCall: (token) async => fail('members only'),
      guestCall: () async => {'guestId': 'g1', 'token': 'guest-new'},
    );
    final String result = await withFreshToken((token) async {
      if (token == 'guest-old') throw _status(401);
      return token;
    }, store: store, refresher: refresher);
    expect(result, 'guest-new');
  });
}
