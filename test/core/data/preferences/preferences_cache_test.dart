import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/preferences_cache.dart';

import '../../../support/preferences_fixture.dart' show seedPreferences;

void main() {
  test('migration preserves values, removes old secrets and never replays stale settings', () async {
    seedPreferences({
      'enabled': true,
      'count': 3,
      'ratio': 1.5,
      'ids': <String>['a', 'b'],
      'server_api_key': 'key',
      'secure_fallback_test': 'fallback',
    });
    final prefs = await openPreferences();
    expect(prefs.getBool('enabled'), true);
    expect(prefs.getInt('count'), 3);
    expect(prefs.getDouble('ratio'), 1.5);
    expect(prefs.getStringList('ids'), ['a', 'b']);
    expect(prefs.getString('server_api_key'), 'key');
    expect(prefs.getString('secure_fallback_test'), 'fallback');
    final old = await SharedPreferences.getInstance();
    expect(old.containsKey('server_api_key'), false);
    expect(old.containsKey('secure_fallback_test'), false);
    await prefs.setInt('count', 4);
    await prefs.remove('enabled');
    resetPreferencesCache();
    final reopened = await openPreferences();
    expect(reopened.getInt('count'), 4);
    expect(reopened.containsKey('enabled'), false);
  });
}
