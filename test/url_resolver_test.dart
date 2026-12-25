import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/graphql/url_resolver.dart';

void main() {
  final endpoint = Uri.parse('http://192.0.2.10:29999');

  test('keeps absolute urls unchanged', () {
    expect(
      resolveGraphqlMediaUrl(
        rawUrl: 'https://cdn.example.com/a.jpg',
        graphqlEndpoint: endpoint,
      ),
      'https://cdn.example.com/a.jpg',
    );
  });

  test('resolves root-relative urls against endpoint origin', () {
    expect(
      resolveGraphqlMediaUrl(
        rawUrl: '/image/abc.jpg',
        graphqlEndpoint: endpoint,
      ),
      'http://192.0.2.10:29999/image/abc.jpg',
    );
  });

  test('resolves scheme-less host urls using endpoint scheme', () {
    expect(
      resolveGraphqlMediaUrl(
        rawUrl: '//192.0.2.10:29999/image/abc.jpg',
        graphqlEndpoint: endpoint,
      ),
      'http://192.0.2.10:29999/image/abc.jpg',
    );
  });

  test('returns empty string for empty values', () {
    expect(resolveGraphqlMediaUrl(rawUrl: '', graphqlEndpoint: endpoint), '');
    expect(resolveGraphqlMediaUrl(rawUrl: null, graphqlEndpoint: endpoint), '');
  });

  test('preserves userInfo and queryParameters from endpoint', () {
    final ssoEndpoint = Uri.parse(
      'https://user:pass@stash.host.tld/graphql?token=secret',
    );
    final result = resolveGraphqlMediaUrl(
      rawUrl: '/image/abc.jpg',
      graphqlEndpoint: ssoEndpoint,
    );
    expect(
      result,
      'https://user:pass@stash.host.tld/image/abc.jpg?token=secret',
    );
  });

  test('merges endpoint queryParameters with relative path parameters', () {
    final ssoEndpoint = Uri.parse(
      'https://stash.host.tld/graphql?token=secret',
    );
    final result = resolveGraphqlMediaUrl(
      rawUrl: '/image/abc.jpg?id=123',
      graphqlEndpoint: ssoEndpoint,
    );
    expect(result, contains('token=secret'));
    expect(result, contains('id=123'));
  });

  group('appendApiKey', () {
    final server = Uri.parse('http://example.com/graphql');

    test('leaves urls outside the server origin unchanged', () {
      for (final url in [
        'http://evil.test/image',
        'https://example.com/image',
        'http://example.com:8080/image',
        'not-a-url',
      ]) {
        expect(appendApiKey(url, 'key', server: server), url);
      }
    });

    test('appends apikey to url without existing parameters', () {
      final url = 'http://example.com/image';
      final result = appendApiKey(url, 'mykey', server: server);
      expect(result, 'http://example.com/image?apikey=mykey');
    });

    test('appends apikey to url with existing parameters', () {
      final url = 'http://example.com/image?foo=bar';
      final result = appendApiKey(url, 'mykey', server: server);
      // order might depend on implementation, but Uri.replace usually appends
      expect(result, contains('apikey=mykey'));
      expect(result, contains('foo=bar'));
    });

    test('returns original url if api key is empty', () {
      final url = 'http://example.com/image';
      expect(appendApiKey(url, '', server: server), url);
      expect(appendApiKey(url, '  ', server: server), url);
    });

    test('overwrites existing apikey query value', () {
      final url = 'http://example.com/image?apikey=old&x=1';
      final result = appendApiKey(url, 'new', server: server);
      expect(result, contains('apikey=new'));
      expect(result, contains('x=1'));
      expect(result, isNot(contains('apikey=old')));
    });
  });

  group('appendBasicAuth', () {
    test('returns original for empty credentials', () {
      const url = 'https://example.com/scene/1';
      expect(appendBasicAuth(url, '', ''), url);
    });

    test('injects and encodes user info when credentials provided', () {
      const url = 'https://example.com/scene/1?q=a';
      final result = appendBasicAuth(url, 'alice@example.com', 'p@ss word');
      expect(
        result,
        'https://alice%40example.com:p%40ss%20word@example.com/scene/1?q=a',
      );
    });

    test('returns original value for unparseable url', () {
      const url = '://bad url';
      expect(appendBasicAuth(url, 'u', 'p'), url);
    });
  });

  group('applyWebMediaAuthFallback', () {
    final endpoint = Uri.parse('https://stash.host.tld/graphql');

    test('keeps url unchanged for password mode', () {
      const url = 'https://stash.host.tld/image/1/thumbnail?t=123';
      final result = applyWebMediaAuthFallback(
        url: url,
        authMode: AuthMode.password,
        apiKey: '',
        graphqlEndpoint: endpoint,
      );
      expect(result, url);
    });

    test('appends apikey for basic mode when apikey exists', () {
      const url =
          'https://stash.host.tld/scene/5/stream.mp4?resolution=ORIGINAL';
      final result = applyWebMediaAuthFallback(
        url: url,
        authMode: AuthMode.basic,
        apiKey: 'key123',
        graphqlEndpoint: endpoint,
      );
      expect(result, contains('apikey=key123'));
      expect(result, contains('resolution=ORIGINAL'));
    });

    test(
      'DOES NOT inject basic userInfo for same-origin url when no apikey',
      () {
        const url = 'https://stash.host.tld/gallery/11/cover?t=1';
        final result = applyWebMediaAuthFallback(
          url: url,
          authMode: AuthMode.basic,
          apiKey: '',
          graphqlEndpoint: endpoint,
        );
        // New behavior: user:pass should NOT be injected
        expect(result, 'https://stash.host.tld/gallery/11/cover?t=1');
        expect(result, isNot(contains('alice:secret')));
      },
    );

    test('does not attach credentials to cross-origin urls', () {
      const url = 'https://cdn.host.tld/gallery/11/cover?t=1';
      final result = applyWebMediaAuthFallback(
        url: url,
        authMode: AuthMode.basic,
        apiKey: 'key123',
        username: 'alice',
        password: 'secret',
        graphqlEndpoint: endpoint,
      );
      expect(result, url);
    });

    test('basic mode injects basic auth when credentials are provided', () {
      const url = 'https://stash.host.tld/scene/11/stream';
      final result = applyWebMediaAuthFallback(
        url: url,
        authMode: AuthMode.basic,
        apiKey: '',
        username: 'alice',
        password: 'secret',
        graphqlEndpoint: endpoint,
      );
      expect(result, 'https://alice:secret@stash.host.tld/scene/11/stream');
    });

    test('trims input url and api key', () {
      const url = '  https://stash.host.tld/image/1  ';
      final result = applyWebMediaAuthFallback(
        url: url,
        authMode: AuthMode.password,
        apiKey: '  key123  ',
        graphqlEndpoint: endpoint,
      );
      expect(result, 'https://stash.host.tld/image/1?apikey=key123');
    });
  });

  test('redactUrl masks api keys and basic auth but keeps the rest', () {
    final redacted = redactUrl(
      'https://user:pass@stash.tld/scene/1/vtt?apikey=secret&lang=en',
    );

    expect(redacted, isNot(contains('secret')));
    expect(redacted, isNot(contains('pass')));
    expect(redacted, contains('stash.tld/scene/1/vtt'));
    expect(redacted, contains('lang=en'));
  });

  test('redactUrls strips credentials and signatures inside a message', () {
    expect(
      redactUrls(
        'Can not open external file '
        'https://u:pw@stash.tld/scene/1/caption?lang=en&apikey=secret&sig=abc.',
      ),
      'Can not open external file https://***:***@stash.tld/scene/1/caption',
    );
    expect(redactUrls('Audio device lost: retry'), 'Audio device lost: retry');
  });
}
