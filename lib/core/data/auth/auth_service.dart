import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import '../graphql/server_endpoint.dart';
import '../../../features/setup/domain/models/server_profile.dart';
import 'server_certificate_policy.dart';
import '../../utils/app_log_store.dart';

class AuthService {
  AuthService({required this._dio, required this.cookieJar});

  static Future<CookieJar>? _sharedCookieJarFuture;

  final Dio _dio;
  final CookieJar cookieJar;

  /// Stands in for the session cookie on web, where the browser keeps the
  /// real HttpOnly cookie and `cookie_jar` stores nothing. It only marks the
  /// session as logged in; web requests never send it.
  static const webSessionMarker = 'web_session=active';

  bool _webSessionActive = false;
  Uri? _upgradedEndpoint;
  int _sessionEpoch = 0;
  DateTime? _sessionRefreshAt;
  Future<void> _cookieWrites = Future.value();

  // Serialize persistence with logout. A write already in progress must
  // finish before logout deletes the jar.
  Future<T> _writeCookies<T>(Future<T> Function() write) {
    final result = _cookieWrites.then((_) => write());
    _cookieWrites = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Maps Stash requests to the origin that accepted the login.
  Uri endpointFor(Uri uri) {
    final upgraded = _upgradedEndpoint;
    if (upgraded == null) return uri;
    return uri.replace(scheme: upgraded.scheme, port: upgraded.port);
  }

  /// Stash rejects GraphQL with 401 and redirects extensionless media to login.
  bool rejectsSession(http.BaseResponse response, Uri uri) {
    if (response.statusCode == 401) {
      return response.headers['www-authenticate']?.toLowerCase() == 'formbased';
    }
    final location = response.headers['location'];
    if (location == null ||
        response.statusCode < 300 ||
        response.statusCode >= 400) {
      return false;
    }
    final target = uri.resolve(location);
    return _httpsUpgrade(uri, response.statusCode, location) != null ||
        (target.origin == uri.origin && target.path.endsWith('/login'));
  }

  static Future<AuthService> create({
    ServerProfile? profile,
    bool persistSession = true,
  }) async {
    final cookieJar = persistSession
        ? await createPersistCookieJar(profile: profile)
        : CookieJar();

    final dio = Dio(
      BaseOptions(
        followRedirects: true,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) =>
            status != null && status >= 200 && status < 500,
        extra: kIsWeb
            ? <String, dynamic>{'withCredentials': true}
            : const <String, dynamic>{},
      ),
    );

    configureServerCertificates(dio, profile);

    return AuthService(dio: dio, cookieJar: cookieJar);
  }

  /// Only upgrades same-host HTTP. Never forwards credentials to a new host.
  Uri? _httpsUpgrade(Uri uri, int? status, String? location) {
    if (uri.scheme != 'http' ||
        location == null ||
        !const {301, 302, 307, 308}.contains(status)) {
      return null;
    }
    final target = uri.resolve(location);
    return target.scheme == 'https' &&
            target.host == uri.host &&
            target.userInfo.isEmpty &&
            target.path == uri.path
        ? target
        : null;
  }

  static Future<CookieJar> createPersistCookieJar({
    ServerProfile? profile,
  }) async {
    if (kIsWeb) {
      // Web cannot persist filesystem cookies; keep the same API with in-memory storage.
      return CookieJar(ignoreExpires: false);
    }

    if (profile != null) {
      final supportDir = await getApplicationSupportDirectory();
      final endpoint = normalizeGraphqlServerUrl(profile.baseUrl);
      return PersistCookieJar(
        storage: FileStorage(
          p.join(
            supportDir.path,
            'stashflow_cookies',
            'profile-${Uri.encodeComponent(profile.id)}',
            sha256.convert(utf8.encode(endpoint)).toString(),
          ),
        ),
      );
    }
    _sharedCookieJarFuture ??= () async {
      final supportDir = await getApplicationSupportDirectory();
      final cookiePath = p.join(supportDir.path, 'stashflow_cookies');
      return PersistCookieJar(
        ignoreExpires: false,
        storage: FileStorage(cookiePath),
      );
    }();

    return _sharedCookieJarFuture!;
  }

  Dio get dio => _dio;

  /// Whether a rolling Set-Cookie should replace the stored session. Stash
  /// re-signs the session on every request, so adopting each one would write
  /// the jar and republish media headers about once per second.
  bool get sessionRefreshDue {
    final refreshAt = _sessionRefreshAt;
    return refreshAt == null || !DateTime.now().isBefore(refreshAt);
  }

  /// [cancelToken] invalidates both the request and any queued cookie write.
  Future<bool> login({
    required Uri graphqlEndpoint,
    required String username,
    required String password,
    CancelToken? cancelToken,
  }) async {
    final trimmedUsername = username.trim();
    if (trimmedUsername.isEmpty || password.isEmpty) {
      return false;
    }
    final epoch = _sessionEpoch;
    bool isCurrent() =>
        epoch == _sessionEpoch && cancelToken?.isCancelled != true;

    var loginUri = _resolveEndpoint(endpointFor(graphqlEndpoint), 'login');
    if (!kIsWeb && loginUri.scheme == 'http') {
      // Detect a reverse proxy upgrade without sending a password over HTTP.
      final probe = await _dio.getUri<dynamic>(
        loginUri,
        cancelToken: cancelToken,
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final next = _httpsUpgrade(
        loginUri,
        probe.statusCode,
        probe.headers.value('location'),
      );
      if (next != null) {
        loginUri = next;
      } else if (probe.isRedirect) {
        return false;
      }
    }

    if (!isCurrent()) return false;
    Future<Response<dynamic>> post(Uri uri) => _dio.postUri<dynamic>(
      uri,
      cancelToken: cancelToken,
      data: <String, String>{
        'username': trimmedUsername,
        'password': password,
        'returnURL': '/',
      },
      options: Options(
        followRedirects: kIsWeb,
        contentType: Headers.formUrlEncodedContentType,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    var response = await post(loginUri);
    if (!kIsWeb) {
      final next = _httpsUpgrade(
        loginUri,
        response.statusCode,
        response.headers.value('location'),
      );
      if (next != null && isCurrent()) {
        response = await post(next);
      }
    }
    if (response.statusCode != 200 || !isCurrent()) return false;
    if (kIsWeb) return _webSessionActive = true;
    final saved = await saveSessionCookies(
      response.requestOptions.uri,
      response.headers['set-cookie'] ?? const [],
      isCurrent: isCurrent,
    );
    if (!saved || !isCurrent()) return false;
    if (response.requestOptions.uri.origin != graphqlEndpoint.origin) {
      _upgradedEndpoint = response.requestOptions.uri;
    }
    return true;
  }

  /// Saves only Stash's session, ignoring malformed and unrelated cookies.
  Future<bool> saveSessionCookies(
    Uri uri,
    Iterable<String> values, {
    bool Function()? isCurrent,
  }) async {
    final cookies = <Cookie>[];
    for (final value in values) {
      try {
        final cookie = Cookie.fromSetCookieValue(value);
        if (cookie.name == 'session') cookies.add(cookie);
      } on Exception {
        // A malformed Set-Cookie must not discard a successful response.
      }
    }
    if (cookies.isEmpty) return false;
    final epoch = _sessionEpoch;
    return _writeCookies(() async {
      if (epoch != _sessionEpoch || isCurrent?.call() == false) return false;
      await cookieJar.saveFromResponse(uri, cookies);
      final now = DateTime.now();
      final cookie = cookies.last;
      final lifetime = cookie.maxAge != null
          ? Duration(seconds: cookie.maxAge!)
          : cookie.expires?.difference(now);
      // Without a known lifetime, keep adopting every renewal.
      _sessionRefreshAt = lifetime == null ? null : now.add(lifetime ~/ 2);
      return true;
    });
  }

  Future<void> logout({required Uri graphqlEndpoint}) async {
    final logoutUri = _resolveEndpoint(endpointFor(graphqlEndpoint), 'logout');
    _sessionEpoch++;
    _sessionRefreshAt = null;
    _webSessionActive = false;
    try {
      final cookie = await _writeCookies(() async {
        try {
          return kIsWeb ? '' : await cookieHeaderFor(requestUri: logoutUri);
        } finally {
          await cookieJar.deleteAll();
        }
      });
      await _dio.getUri<dynamic>(
        logoutUri,
        options: Options(
          followRedirects: kIsWeb,
          headers: cookie.isEmpty ? null : {'cookie': cookie},
        ),
      );
    } on DioException catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'logout',
        error,
        stackTrace,
        source: 'auth_service',
      );
      // Best effort endpoint call; always clear local cookie state.
    }
  }

  Future<void> clearCookies() {
    _sessionEpoch++;
    _sessionRefreshAt = null;
    _webSessionActive = false;
    return _writeCookies(cookieJar.deleteAll);
  }

  Future<String> cookieHeaderFor({required Uri requestUri}) async {
    if (kIsWeb) return _webSessionActive ? webSessionMarker : '';
    final uri = endpointFor(requestUri);
    final cookies = await cookieJar.loadForRequest(uri);
    // cookie_jar 4.0.9 does not reliably enforce Secure or expiry together.
    final now = DateTime.now();
    for (final cookie in cookies) {
      if (cookie.name == 'session' &&
          cookie.value.isNotEmpty &&
          (!cookie.secure || uri.scheme == 'https') &&
          (cookie.maxAge ?? 1) > 0 &&
          (cookie.expires?.isAfter(now) ?? true)) {
        return '${cookie.name}=${cookie.value}';
      }
    }
    return '';
  }

  Uri _resolveEndpoint(Uri endpoint, String route) {
    final segments = endpoint.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();

    if (segments.isNotEmpty && segments.last.toLowerCase() == 'graphql') {
      segments[segments.length - 1] = route;
    } else {
      segments.add(route);
    }

    return Uri(
      scheme: endpoint.scheme,
      host: endpoint.host,
      port: endpoint.hasPort ? endpoint.port : null,
      pathSegments: segments,
    );
  }
}
