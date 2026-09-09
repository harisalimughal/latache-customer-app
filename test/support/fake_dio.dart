import 'package:dio/dio.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// Stands in for the network layer in the Home and booking tests.
///
/// Routes are matched on the *start* of the requested path, longest first, so
/// `api/taskers/42/reviews` can be registered alongside `api/taskers` without
/// the shorter one swallowing it. A path with no route registered throws the
/// same 404 the backend would, which is what keeps a test from quietly passing
/// against a call it never stubbed.
class FakeDio implements IDio {
  FakeDio({
    Map<String, Object>? routes,
    Map<String, Object>? postRoutes,
    this.delay,
  }) : routes = {...?routes},
       postRoutes = {...?postRoutes};

  /// How long every call takes to answer.
  ///
  /// Null — the default — resolves on a microtask, which `pumpWidget` flushes
  /// before a test can look at the tree. Set it to hold responses open long
  /// enough to assert on a screen's loading state.
  Duration? delay;

  /// Path prefix → response body, an [Object] to throw, or a function for an
  /// endpoint whose answer depends on the request:
  ///
  /// * `Object Function(Map<String, dynamic>? query)` — keyed on the query,
  ///   e.g. `GET /api/bookings?bucket=…`
  /// * `Object Function(String url, Map<String, dynamic>? query)` — keyed on
  ///   the path too, e.g. `PATCH /api/notifications/:id/read`
  final Map<String, Object> routes;

  /// Routes consulted only by `iPost`, for a path that answers differently to
  /// a GET than to a POST — `/api/conversations/:id/messages` reads a page and
  /// writes a single message. A body, a throwable, or
  /// `Object Function(String url, dynamic data)`.
  final Map<String, Object> postRoutes;

  /// Every GET that was made, in order, with the query it carried. Tests
  /// assert on these to check the filters actually reached the request.
  final List<({String url, Map<String, dynamic>? query})> gets = [];
  final List<String> posts = [];

  /// The body each POST carried, keyed by path — so a test can assert on what
  /// was actually sent, not just that something was.
  final Map<String, dynamic> postBodies = {};

  /// The headers each POST carried, keyed by path — so a test can check the
  /// idempotency key a wallet top-up sends.
  final Map<String, Map<String, String>> postHeaders = {};

  final List<String> patches = [];
  final Map<String, dynamic> patchBodies = {};
  final List<String> deletes = [];

  void stub(String path, Object response) => routes[path] = response;

  @override
  Future iGet(String url, {Map<String, dynamic>? queryParameters}) async {
    gets.add((url: url, query: queryParameters));
    await _wait();
    return _respond(url, query: queryParameters);
  }

  @override
  Future iPost(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    posts.add(url);
    postBodies[url] = data;
    if (headers != null) postHeaders[url] = headers;
    await _wait();

    final String? match = _longestMatch(url, postRoutes);
    if (match != null) {
      Object response = postRoutes[match]!;
      if (response is Object Function(String, dynamic)) {
        response = response(url, data);
      }
      if (response is Exception || response is Error) throw response;
      return response;
    }
    return _respond(url, fallback: const {'ok': true});
  }

  /// The public transport — no bearer attached — which `POST /api/guest/token`
  /// and the auth endpoints use. Recorded alongside the authenticated posts so
  /// a test can assert on the body either way.
  @override
  Future iLogin(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) => iPost(url, data: data, queryParameters: queryParameters);

  /// The most specific registered prefix for [url], or null.
  String? _longestMatch(String url, Map<String, Object> from) {
    final List<String> matches = from.keys
        .where((route) => url.startsWith(route))
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future iPatch(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    patches.add(url);
    patchBodies[url] = data;
    await _wait();
    return _respond(url, fallback: const {'ok': true});
  }

  @override
  Future iDelete(String url, {Map<String, dynamic>? data, Map<String, dynamic>? queryParameters}) async {
    deletes.add(url);
    await _wait();
    return _respond(url, fallback: const {'removed': true});
  }

  Future<void> _wait() async {
    final Duration? held = delay;
    if (held != null) await Future<void>.delayed(held);
  }

  Object? _respond(
    String url, {
    Object? fallback,
    Map<String, dynamic>? query,
  }) {
    final String? match = _longestMatch(url, routes);
    if (match == null) {
      if (fallback != null) return fallback;
      throw notFound(url);
    }
    Object response = routes[match]!;
    // A route can be a function of the request, for endpoints that answer
    // differently per path or per parameter.
    if (response is Object Function(String, Map<String, dynamic>?)) {
      response = response(url, query);
    } else if (response is Object Function(Map<String, dynamic>?)) {
      response = response(query);
    }
    if (response is Exception || response is Error) throw response;
    return response;
  }

  /// The shape `ApiError.from` unwraps, so a stubbed failure reaches the view
  /// model as the message the backend would really have sent.
  static DioException notFound(String path, {int status = 404}) {
    final RequestOptions options = RequestOptions(path: path);
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: status,
        data: {
          'statusCode': status,
          'code': 'NOT_FOUND',
          'message': 'No route stubbed for $path',
        },
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not used by these tests',
  );
}
