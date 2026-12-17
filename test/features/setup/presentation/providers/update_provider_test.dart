import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/setup/domain/entities/update_info.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/update_provider.dart';

void main() {
  test('resolves versioned, RC, and nightly APK names by ABI', () {
    for (final label in ['1.29.0', 'rc', 'nightly']) {
      final url = 'https://example.test/StashFlow-$label-android-arm64-v8a.apk';
      expect(
        resolveAndroidApkAssetForAbi([
          {'name': url.split('/').last, 'browser_download_url': url},
        ], 'arm64-v8a'),
        (url: url, sha256: null),
      );
    }
  });

  test('reads the GitHub SHA-256 digest and ignores malformed digests', () {
    const url = 'https://example.test/StashFlow-android-armeabi-v7a.apk';
    final digest = 'AB' * 32;
    List<Map<String, dynamic>> assets(String value) => [
      {
        'name': 'StashFlow-android-armeabi-v7a.apk',
        'browser_download_url': url,
        'digest': value,
      },
    ];

    expect(
      resolveAndroidApkAssetForAbi(assets('sha256:$digest'), 'armeabi-v7a'),
      (url: url, sha256: digest.toLowerCase()),
    );
    expect(
      resolveAndroidApkAssetForAbi(assets('md5:1234'), 'armeabi-v7a')?.sha256,
      isNull,
    );
  });

  test('reads the commit from the nightly release body', () {
    final sha = 'a1b2c3d' * 5 + 'e' * 5;
    expect(nightlyReleaseCommit('Latest development build. Commit: $sha'), sha);
    expect(nightlyReleaseCommit('no commit here'), isNull);
    expect(nightlyReleaseCommit(null), isNull);
  });

  test('reads the full version from nightly asset names', () {
    expect(
      nightlyReleaseVersion([
        {'name': 'notes.txt'},
        {'name': 'StashFlow-nightly-1.46.0+120-android-arm64-v8a.apk'},
      ]),
      (version: '1.46.0+120', build: 120),
    );
    expect(
      nightlyReleaseVersion([
        {'name': 'StashFlow-nightly-1.47.0-beta.1+121-web.zip'},
      ]),
      (version: '1.47.0-beta.1+121', build: 121),
    );
    expect(
      nightlyReleaseVersion([
        {'name': 'StashFlow-nightly-linux-x64.AppImage'},
      ]),
      isNull,
    );
    expect(nightlyReleaseVersion(null), isNull);
  });

  test('a rolling release never offers an older APK as the new build', () {
    final assets = [
      for (final build in [120, 122, 121])
        {
          'name': 'StashFlow-nightly-1.46.0+$build-android-arm64-v8a.apk',
          'browser_download_url': 'https://example.test/$build.apk',
        },
    ];
    final latest = nightlyReleaseVersion(assets)!;
    expect(latest.build, 122);
    expect(
      resolveAndroidApkAssetForAbi(
        assets,
        'arm64',
        nightlyVersion: latest.version,
      )?.url,
      'https://example.test/122.apk',
    );
    assets.removeAt(1);
    expect(
      resolveAndroidApkAssetForAbi(
        assets,
        'arm64',
        nightlyVersion: latest.version,
      ),
      isNull,
    );
  });

  test('strips the split-per-abi offset from Android build numbers', () {
    expect(pubspecBuildNumber('1126'), '126');
    expect(pubspecBuildNumber('2126'), '126');
    expect(pubspecBuildNumber('4126'), '126');
    expect(pubspecBuildNumber('126'), '126');
    expect(pubspecBuildNumber(''), '');
  });

  test('compares nightly build numbers before commits', () {
    bool newer(int? nightly, int? installed, String installedCommit) =>
        isNightlyNewer(
          nightlyBuild: nightly,
          installedBuild: installed,
          nightlyCommit: 'abc1234',
          installedCommit: installedCommit,
        );
    expect(newer(121, 120, 'abc1234'), isTrue);
    expect(newer(120, 121, 'def5678'), isFalse);
    expect(newer(120, 120, 'abc1234def'), isFalse);
    expect(newer(120, 120, 'def5678'), isFalse);
    expect(newer(null, 120, 'abc1234'), isFalse);
    expect(newer(null, 120, ''), isTrue);
    expect(newer(120, 120, ''), isFalse);
  });

  group('startup notices', () {
    late SharedPreferences prefs;

    setUp(() async {
      PackageInfo.setMockInitialValues(
        appName: 'StashFlow',
        packageName: 'stashflow',
        version: '1.46.0',
        buildNumber: '120',
        buildSignature: '',
      );
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Future<UpdateInfo?> launch({
      String tag = 'v1.47.0',
      int? build,
      String? commit,
    }) async {
      final nightly = tag == 'nightly';
      await prefs.setBool(NightlyUpdateChannel.key, nightly);
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      try {
        return await http.runWithClient(
          () async {
            final check = container.listen(
              startupUpdateCheckProvider.future,
              (_, _) {},
            );
            final info = await check.read();
            if (info != null) {
              container
                  .read(startupUpdateCheckProvider.notifier)
                  .markShown(info);
            }
            return info;
          },
          () => MockClient((request) async {
            expect(
              request.url.path,
              endsWith(nightly ? '/tags/nightly' : '/latest'),
            );
            return http.Response(
              jsonEncode({
                'tag_name': tag,
                'html_url': 'https://example.test/$tag',
                if (commit != null) 'body': 'Commit: $commit',
                'assets': [
                  if (build != null)
                    {
                      'name':
                          'StashFlow-nightly-1.46.0+$build-android-arm64-v8a.apk',
                    },
                ],
              }),
              200,
            );
          }),
        );
      } finally {
        container.dispose();
      }
    }

    test(
      'a new stable tag prompts immediately without resetting other notices',
      () async {
        await prefs.setInt(
          'last_app_update_check_timestamp',
          DateTime.now().millisecondsSinceEpoch,
        );
        expect((await launch())?.latestVersion, 'v1.47.0');
        expect(await launch(), isNull);
        expect((await launch(tag: 'v1.47.1'))?.latestVersion, 'v1.47.1');
        expect(await launch(), isNull);
        await prefs.setBool(StartupUpdateCheck.forceKey, true);
        expect((await launch())?.isUpdateAvailable, isTrue);
      },
    );

    test('the same release is eligible again after 24 hours', () async {
      final expired = DateTime.now().subtract(const Duration(hours: 24));
      await prefs.setString(
        'app_update_notices',
        jsonEncode({'stable:v1.47.0': expired.millisecondsSinceEpoch}),
      );
      expect((await launch())?.latestVersion, 'v1.47.0');
      expect(await launch(), isNull);
    });

    test('only a higher nightly build prompts again, even with the same tag and commit', () async {
      Future<UpdateInfo?> nightly(int build, [String? commit]) =>
          launch(tag: 'nightly', build: build, commit: commit);
      expect(await nightly(120, 'abcdef1'), isNull);
      expect(
        (await nightly(121, 'abcdef1'))?.latestVersion,
        'nightly 1.46.0+121 (abcdef1)',
      );
      expect(await nightly(121, 'abcdef2'), isNull);
      expect(
        (await nightly(122, 'abcdef1'))?.latestVersion,
        'nightly 1.46.0+122 (abcdef1)',
      );
      expect((await nightly(123))?.latestVersion, 'nightly 1.46.0+123');
      expect(await launch(), isNotNull);
      expect(await nightly(123), isNull);
    });

    test('unversioned nightlies fall back to the full commit', () async {
      Future<UpdateInfo?> nightly(String commit) =>
          launch(tag: 'nightly', commit: commit);
      expect(await nightly('abcdef12'), isNotNull);
      expect(await nightly('abcdef12'), isNull);
      expect(await nightly('abcdef13'), isNotNull);
    });
  });

  for (final nightly in [false, true]) {
    test('forced startup check still shows the dialog when the check fails '
        '(nightly: $nightly)', () async {
      PackageInfo.setMockInitialValues(
        appName: 'StashFlow',
        packageName: 'stashflow',
        version: '1.42.0',
        buildNumber: '1',
        buildSignature: '',
      );
      SharedPreferences.setMockInitialValues({
        StartupUpdateCheck.forceKey: true,
        NightlyUpdateChannel.key: nightly,
      });
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          appUpdateProvider.overrideWith(_FailedUpdate.new),
        ],
      );
      addTearDown(container.dispose);

      final info = await container.read(startupUpdateCheckProvider.future);
      expect(info?.isUpdateAvailable, isTrue);
      expect(info?.currentVersion, '1.42.0+1');
      expect(info?.latestVersion, nightly ? 'nightly' : '1.42.0+1');
      expect(info?.releaseUrl.endsWith('/tag/nightly'), nightly);
    });
  }
}

class _FailedUpdate extends AppUpdate {
  @override
  Future<UpdateInfo?> build() async => null;
}
