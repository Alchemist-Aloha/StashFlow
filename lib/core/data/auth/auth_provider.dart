import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/server_profile.dart';
import '../server_profiles/profile_credentials_provider.dart';
import '../server_profiles/server_profiles_provider.dart';
import '../graphql/graphql_exception.dart';
import '../graphql/server_endpoint.dart';
import '../preferences/secure_storage_provider.dart';
import 'auth_mode.dart';
import 'auth_service.dart';
import '../../utils/app_log_store.dart';

enum AuthLoginStatus { loggedOut, loggingIn, loggedIn, error }

class AuthState {
  const AuthState({
    required this.mode,
    required this.username,
    required this.password,
    required this.loginStatus,
    required this.cookieHeader,
    this.errorMessage,
    this.hydrated = false,
  });

  const AuthState.initial()
    : mode = AuthMode.password,
      username = '',
      password = '',
      loginStatus = AuthLoginStatus.loggedOut,
      cookieHeader = '',
      errorMessage = null,
      hydrated = false;

  final AuthMode mode;
  final String username;
  final String password;
  final AuthLoginStatus loginStatus;
  final String cookieHeader;
  final String? errorMessage;
  final bool hydrated;

  AuthState copyWith({
    AuthMode? mode,
    String? username,
    String? password,
    AuthLoginStatus? loginStatus,
    String? cookieHeader,
    String? errorMessage,
    bool clearError = false,
    bool? hydrated,
  }) {
    return AuthState(
      mode: mode ?? this.mode,
      username: username ?? this.username,
      password: password ?? this.password,
      loginStatus: loginStatus ?? this.loginStatus,
      cookieHeader: cookieHeader ?? this.cookieHeader,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hydrated: hydrated ?? this.hydrated,
    );
  }
}

final authServiceProvider = FutureProvider<AuthService>((ref) async {
  final service = await AuthService.create(
    profile: ref.watch(activeProfileProvider),
  );
  if (ref.mounted) {
    ref.onDispose(() => service.dio.close(force: true));
  } else {
    service.dio.close(force: true);
  }
  return service;
});

final authProvider = NotifierProvider<AuthProvider, AuthState>(
  AuthProvider.new,
);

class AuthProvider extends Notifier<AuthState> {
  int _generation = 0;
  Future<void> _hydration = Future.value();
  Future<bool>? _loginFuture;
  CancelToken? _loginCancelToken;
  int _sessionRevision = 0;
  bool _hydrationFailed = false;
  bool _signedOut = false;
  bool _requiresLogin = false;
  GraphQLFailureKind _loginFailureKind = GraphQLFailureKind.unauthorized;

  void _credentialsChanged() {
    _generation++;
    _loginCancelToken?.cancel();
    _loginFuture = null;
    _signedOut = false;
    _requiresLogin = true;
  }

  bool _isCurrent(int generation, ServerProfile profile) =>
      ref.mounted &&
      generation == _generation &&
      ref.read(activeProfileProvider) == profile;

  String _getUsernameKey(String profileId) => 'profile_${profileId}_username';
  String _getPasswordKey(String profileId) => 'profile_${profileId}_password';
  String _getCookieHeaderKey(String profileId) =>
      'profile_${profileId}_cookie_header';

  @override
  AuthState build() {
    final profile = ref.watch(activeProfileProvider);
    final generation = ++_generation;
    _loginFuture = null;
    _hydration = Future.value();
    _hydrationFailed = false;
    _signedOut = false;
    _requiresLogin = false;
    ref.onDispose(() {
      _generation++;
      _loginCancelToken?.cancel();
    });
    if (profile == null) {
      return const AuthState.initial().copyWith(hydrated: true);
    }
    _hydration = _hydrateForProfile(profile, generation);
    unawaited(_hydration);
    return const AuthState.initial().copyWith(mode: profile.authMode);
  }

  Future<void> _hydrateForProfile(ServerProfile profile, int generation) async {
    final secureStorage = ref.read(secureStorageProvider);
    // The saved profile owns the mode, including edits made while inactive.
    final mode = profile.authMode;

    var readFailed = false;
    Future<String> read(String key) async {
      try {
        return await secureStorage.read(key: key) ?? '';
      } on Exception catch (error, stackTrace) {
        readFailed = true;
        AppLogStore.instance.addError(
          'hydrateCredentials',
          error,
          stackTrace,
          source: 'auth_provider',
        );
        return '';
      }
    }

    final [username, password] = await Future.wait([
      read(_getUsernameKey(profile.id)),
      read(_getPasswordKey(profile.id)),
    ]);
    if (!_isCurrent(generation, profile)) return;

    _hydrationFailed = readFailed;
    final loginStatus = readFailed
        ? AuthLoginStatus.error
        : mode == AuthMode.basic || mode == AuthMode.bearer
        ? AuthLoginStatus.loggedIn
        : AuthLoginStatus.loggedOut;
    state = state.copyWith(
      mode: mode,
      username: username,
      password: password,
      loginStatus: loginStatus,
      cookieHeader: '',
      hydrated: true,
      errorMessage: readFailed ? 'Could not read saved credentials.' : null,
      clearError: !readFailed,
    );
    if (!readFailed &&
        mode == AuthMode.password &&
        username.isNotEmpty &&
        password.isNotEmpty) {
      unawaited(_ensureSession(profile, generation));
    }
  }

  /// Completes once the active profile's stored credentials are in [state].
  Future<void> get hydrated => _hydration;

  Future<void> setMode(AuthMode mode) async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    final generation = _generation;
    await _hydration;
    if (!_isCurrent(generation, profile)) return;

    if (state.mode != mode) _credentialsChanged();
    AuthLoginStatus loginStatus = state.loginStatus;
    if (mode == AuthMode.apiKey) {
      loginStatus = AuthLoginStatus.loggedOut;
    } else if (mode == AuthMode.basic || mode == AuthMode.bearer) {
      loginStatus = AuthLoginStatus.loggedIn;
    }

    state = state.copyWith(
      mode: mode,
      loginStatus: loginStatus,
      cookieHeader: mode == state.mode ? state.cookieHeader : '',
      clearError: true,
    );
  }

  Future<void> updateUsername(String username) async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    final generation = _generation;
    await _hydration;
    if (!_isCurrent(generation, profile)) return;
    final secureStorage = ref.read(secureStorageProvider);
    final trimmed = username.trim();

    if (trimmed.isEmpty) {
      await secureStorage.delete(key: _getUsernameKey(profile.id));
    } else {
      await secureStorage.write(
        key: _getUsernameKey(profile.id),
        value: trimmed,
      );
    }

    if (!_isCurrent(generation, profile)) return;
    if (state.username != trimmed) _credentialsChanged();
    state = state.copyWith(
      username: trimmed,
      clearError: true,
      cookieHeader: state.username == trimmed ? state.cookieHeader : '',
    );
  }

  Future<void> updatePassword(String password) async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    final generation = _generation;
    await _hydration;
    if (!_isCurrent(generation, profile)) return;
    final secureStorage = ref.read(secureStorageProvider);

    if (password.isEmpty) {
      await secureStorage.delete(key: _getPasswordKey(profile.id));
    } else {
      await secureStorage.write(
        key: _getPasswordKey(profile.id),
        value: password,
      );
    }

    if (!_isCurrent(generation, profile)) return;
    if (state.password != password) _credentialsChanged();
    state = state.copyWith(
      password: password,
      clearError: true,
      cookieHeader: state.password == password ? state.cookieHeader : '',
    );
  }

  /// Waits for stored credentials and shares an in-flight attempt for this revision.
  Future<bool> login() {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return Future.value(false);
    _signedOut = false;
    return _loginFuture ??= _loginWhenReady(profile, _generation);
  }

  Future<bool> _loginWhenReady(ServerProfile profile, int generation) async {
    try {
      await _hydration;
      if (!_isCurrent(generation, profile)) return false;
      if (_hydrationFailed) {
        await (_hydration = _hydrateForProfile(profile, generation));
        if (!_isCurrent(generation, profile) || _hydrationFailed) return false;
      }
      return await _login(profile, generation);
    } finally {
      if (ref.mounted && generation == _generation) {
        _loginFuture = null;
        _loginCancelToken = null;
      }
    }
  }

  Future<bool> _login(ServerProfile profile, int generation) async {
    _loginFailureKind = GraphQLFailureKind.unauthorized;
    if (state.mode != AuthMode.password) {
      return false;
    }

    final endpoint = normalizeGraphqlServerUrl(profile.baseUrl);
    if (endpoint.isEmpty) {
      _loginFailureKind = GraphQLFailureKind.configuration;
      state = state.copyWith(
        loginStatus: AuthLoginStatus.error,
        errorMessage: 'Server URL is not configured.',
      );
      return false;
    }

    if (state.username.trim().isEmpty || state.password.isEmpty) {
      state = state.copyWith(
        loginStatus: AuthLoginStatus.error,
        errorMessage: 'Username and password are required.',
      );
      return false;
    }

    final username = state.username;
    final password = state.password;
    state = state.copyWith(
      loginStatus: AuthLoginStatus.loggingIn,
      clearError: true,
    );

    try {
      final service = await ref.read(authServiceProvider.future);
      if (!_isCurrent(generation, profile)) return false;
      final endpointUri = Uri.parse(endpoint);
      final cancelToken = _loginCancelToken = CancelToken();
      Future<bool> submit() => service.login(
        graphqlEndpoint: endpointUri,
        username: username,
        password: password,
        cancelToken: cancelToken,
      );
      bool ok;
      try {
        ok = await submit();
      } on DioException catch (error) {
        final transient = switch (error.type) {
          DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout => true,
          DioExceptionType.badResponse => const {
            502,
            503,
            504,
          }.contains(error.response?.statusCode),
          _ => false,
        };
        if (!transient) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (!_isCurrent(generation, profile)) return false;
        ok = await submit();
      }
      if (!_isCurrent(generation, profile)) return false;

      if (!ok) {
        state = state.copyWith(
          loginStatus: AuthLoginStatus.error,
          errorMessage: 'The server did not accept password login.',
        );
        return false;
      }

      final cookieHeader = await service.cookieHeaderFor(
        requestUri: endpointUri,
      );
      if (!_isCurrent(generation, profile)) return false;
      if (cookieHeader.isEmpty) {
        state = state.copyWith(
          loginStatus: AuthLoginStatus.error,
          errorMessage: 'The server did not issue a usable session cookie.',
        );
        return false;
      }
      _sessionRevision++;
      _requiresLogin = false;
      _publishCookie(cookieHeader);
      return true;
    } on Object catch (error, stackTrace) {
      if (!_isCurrent(generation, profile)) return false;
      _loginFailureKind = error is DioException
          ? graphqlLoginFailureKind(error)
          : GraphQLFailureKind.unknown;
      AppLogStore.instance.addError(
        'login',
        error,
        stackTrace,
        source: 'auth_provider',
      );
      state = state.copyWith(
        loginStatus: AuthLoginStatus.error,
        errorMessage: 'Could not connect to the server to log in.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    var generation = _generation;
    await _hydration;
    if (!_isCurrent(generation, profile)) return;
    _credentialsChanged();
    _signedOut = true;
    generation = _generation;
    _publishCookie('');
    final endpoint = normalizeGraphqlServerUrl(profile.baseUrl);
    final secureStorage = ref.read(secureStorageProvider);

    if (endpoint.isNotEmpty) {
      try {
        final service = await ref.read(authServiceProvider.future);
        if (!_isCurrent(generation, profile)) return;
        await service.logout(graphqlEndpoint: Uri.parse(endpoint));
      } on Object catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'logout',
          error,
          stackTrace,
          source: 'auth_provider',
        );
        // Auth recovery must also handle storage and provider failures.
        // Always clear local auth state even if endpoint call fails.
      }
    }

    try {
      await secureStorage.delete(key: _getCookieHeaderKey(profile.id));
      if (_isCurrent(generation, profile)) {
        ref.invalidate(profileCookieHeaderProvider(profile.id));
      }
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'deleteLegacyCookie',
        error,
        stackTrace,
        source: 'auth_provider',
      );
    }
  }

  void _publishCookie(String cookie) {
    final status = cookie.isEmpty
        ? AuthLoginStatus.loggedOut
        : AuthLoginStatus.loggedIn;
    if (state.cookieHeader == cookie && state.loginStatus == status) return;
    state = state.copyWith(
      cookieHeader: cookie,
      loginStatus: status,
      clearError: true,
    );
  }

  /// The last answer that accepted the current session.
  ({int generation, int revision, Stopwatch age})? _confirmed;

  /// Whether the server accepted the current session in the last five minutes.
  bool get sessionIsFresh {
    final confirmed = _confirmed;
    return confirmed != null &&
        !_requiresLogin &&
        !_signedOut &&
        confirmed.generation == _generation &&
        confirmed.revision == _sessionRevision &&
        confirmed.age.elapsed < const Duration(minutes: 5);
  }

  Future<bool> _ensureSession(ServerProfile profile, int generation) async {
    await _hydration;
    if (!_isCurrent(generation, profile) || _signedOut) return false;
    if (_loginFuture case final pending?) return pending;
    if (state.mode != AuthMode.password) return false;
    if (_requiresLogin || state.loginStatus == AuthLoginStatus.error) {
      return login();
    }
    final endpoint = normalizeGraphqlServerUrl(profile.baseUrl);
    if (endpoint.isEmpty) return false;
    try {
      final service = await ref.read(authServiceProvider.future);
      if (!_isCurrent(generation, profile)) return false;
      final cookie = await service.cookieHeaderFor(
        requestUri: Uri.parse(endpoint),
      );
      if (!_isCurrent(generation, profile)) return false;
      if (_loginFuture case final pending?) return await pending;
      if (_requiresLogin) return await login();
      if (cookie.isNotEmpty) {
        _publishCookie(cookie);
        return true;
      }
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'loadSession',
        error,
        stackTrace,
        source: 'auth_provider',
      );
    }
    return _isCurrent(generation, profile) && await login();
  }

  Future<void> _discardRejectedSession(
    AuthService service,
    ServerProfile profile,
    int generation,
    int revision,
  ) async {
    if (!_isCurrent(generation, profile) || revision != _sessionRevision) {
      return;
    }
    _requiresLogin = true;
    state = state.copyWith(
      loginStatus: AuthLoginStatus.error,
      cookieHeader: '',
      errorMessage: 'The server rejected the session.',
    );
    try {
      await service.clearCookies();
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'discardSession',
        error,
        stackTrace,
        source: 'auth_provider',
      );
    }
  }

  /// Sends a replayable Stash request with the current session. A Stash auth
  /// rejection occurs before a resolver runs, so it is safe to replay once.
  /// [previousCookie] checks the exact cookie a native player used, so an
  /// unrelated decoder or file error does not trigger a playback restart.
  Future<({http.StreamedResponse response, bool renewed})> sendSessionRequest(
    ServerProfile profile,
    http.Client client,
    http.Request request, {
    ({String origin, String header})? previousCookie,
  }) async {
    final generation = _generation;
    final endpoint = Uri.parse(normalizeGraphqlServerUrl(profile.baseUrl));
    var aborted = false;
    if (request case http.Abortable(:final abortTrigger?)) {
      unawaited(abortTrigger.then((_) => aborted = true));
    }
    bool isCurrent() => !aborted && _isCurrent(generation, profile);
    Never cancelled() =>
        throw http.ClientException('Stash session unavailable', request.url);
    if (!isCurrent()) cancelled();
    final ready = await _ensureSession(profile, generation);
    if (!isCurrent()) cancelled();
    if (!ready) {
      throw GraphQLConnectionFailure(
        _signedOut ? GraphQLFailureKind.unauthorized : _loginFailureKind,
      );
    }
    final service = await ref.read(authServiceProvider.future);
    if (!isCurrent()) cancelled();
    if (request.url.origin != endpoint.origin &&
        request.url.origin != service.endpointFor(endpoint).origin) {
      cancelled();
    }

    late Uri sentTo;
    Future<http.StreamedResponse> send({bool replay = false}) {
      final uri = sentTo = service.endpointFor(request.url);
      final outgoing = !replay && uri == request.url
          ? request
          : (http.AbortableRequest(
                request.method,
                uri,
                abortTrigger: request is http.AbortableRequest
                    ? request.abortTrigger
                    : null,
              )
              ..bodyBytes = request.bodyBytes
              ..headers.addAll(request.headers));
      outgoing
        ..headers.remove('cookie')
        ..followRedirects = kIsWeb;
      final cookie =
          !replay &&
              previousCookie != null &&
              previousCookie.origin == uri.origin
          ? previousCookie.header
          : state.cookieHeader;
      if (!kIsWeb && cookie.isNotEmpty) {
        outgoing.headers['cookie'] = cookie;
      }
      return client.send(outgoing);
    }

    var revision = _sessionRevision;
    var response = await send();
    final rejected = service.rejectsSession(response, sentTo);
    if (rejected) {
      await response.stream.listen(null).cancel();
      if (!isCurrent()) cancelled();
      if (revision == _sessionRevision) {
        _requiresLogin = true;
        if (!await login()) {
          await _discardRejectedSession(service, profile, generation, revision);
          if (!isCurrent()) cancelled();
          throw GraphQLConnectionFailure(_loginFailureKind);
        }
      }
      if (!isCurrent()) cancelled();
      revision = _sessionRevision;
      response = await send(replay: true);
      if (service.rejectsSession(response, sentTo)) {
        await _discardRejectedSession(service, profile, generation, revision);
      }
    }

    if (!kIsWeb &&
        _isCurrent(generation, profile) &&
        revision == _sessionRevision &&
        !_requiresLogin &&
        service.sessionRefreshDue &&
        response.headers.containsKey('set-cookie')) {
      try {
        final saved = await service.saveSessionCookies(
          sentTo,
          response.headersSplitValues['set-cookie']!,
          isCurrent: () =>
              isCurrent() && revision == _sessionRevision && !_requiresLogin,
        );
        if (saved) {
          final cookie = await service.cookieHeaderFor(requestUri: endpoint);
          if (isCurrent() && revision == _sessionRevision && !_requiresLogin) {
            _publishCookie(cookie);
          }
        }
      } on Exception catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'saveSession',
          error,
          stackTrace,
          source: 'auth_provider',
        );
      }
    }
    if (!isCurrent()) {
      await response.stream.listen(null).cancel();
      cancelled();
    }
    if (previousCookie == null &&
        response.statusCode == 200 &&
        revision == _sessionRevision) {
      _confirmed = (
        generation: generation,
        revision: revision,
        age: Stopwatch()..start(),
      );
    }
    return (response: response, renewed: rejected);
  }
}
