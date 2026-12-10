import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';

void main() {
  group('AuthService', () {
    late HttpServer server;
    late Directory tempDir;
    late AuthService service;
    late Uri graphqlEndpoint;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      tempDir = await Directory.systemTemp.createTemp('stashflow-auth-test-');

      final cookieJar = CookieJar();

      final dio = Dio()
        ..options.validateStatus = (status) =>
            status != null && status >= 200 && status < 500;

      service = AuthService(dio: dio, cookieJar: cookieJar);
      graphqlEndpoint = Uri.parse(
        'http://${server.address.host}:${server.port}/graphql',
      );
    });

    tearDown(() async {
      service.dio.close(force: true);
      await server.close(force: true);
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'never sends a Secure cookie on HTTP even if the jar returns it',
      () async {
        final https = graphqlEndpoint.replace(scheme: 'https');
        await service.cookieJar.saveFromResponse(https, [
          Cookie('session', 'secure')..secure = true,
        ]);
        expect(
          await service.cookieHeaderFor(requestUri: https),
          'session=secure',
        );
        expect(
          await service.cookieHeaderFor(requestUri: graphqlEndpoint),
          isEmpty,
        );
      },
    );

    test('logout clears cookies even when the endpoint fails', () async {
      server.listen((HttpRequest request) async {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      });
      await service.cookieJar.saveFromResponse(graphqlEndpoint, [
        Cookie('session', 'to-clear')..path = '/',
      ]);

      await service.logout(graphqlEndpoint: graphqlEndpoint);

      expect(
        await service.cookieHeaderFor(requestUri: graphqlEndpoint),
        isEmpty,
      );
    });
  });
}
