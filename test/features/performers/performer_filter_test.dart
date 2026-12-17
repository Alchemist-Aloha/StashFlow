import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_list_provider.dart';
import 'package:stash_app_flutter/features/performers/domain/entities/performer_filter.dart'
    as domain;

void main() {
  group('PerformerFilterNotifier', () {
    test('build handles empty shared preferences correctly', () async {
      seedPreferences({});
      final prefs = await openPreferences();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      final filterState = container.read(performerFilterStateProvider);
      expect(filterState, isA<domain.PerformerFilter>());
    });
  });
}
