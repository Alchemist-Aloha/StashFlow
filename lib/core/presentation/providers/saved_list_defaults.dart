import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/preferences/shared_preferences_provider.dart';
import '../../domain/entities/filter_options.dart';
import '../../utils/app_log_store.dart';
import 'list_random_seed_provider.dart';

typedef ListSort = ({String? sort, bool descending, int? randomSeed});

/// Sort state of a library list, with the user's saved default.
mixin SavedListSort on AnyNotifier<ListSort, ListSort> {
  /// Names the preference keys and the random seed, for example `scene`.
  String get listName;

  ListSort readSavedSort({required String sort, required bool descending}) {
    final prefs = ref.read(sharedPreferencesProvider);
    return _withSeed(
      prefs.getString('${listName}_sort_field') ?? sort,
      prefs.getBool('${listName}_sort_descending') ?? descending,
    );
  }

  void setSort({String? sort, bool descending = true}) =>
      state = _withSeed(sort, descending);

  Future<void> saveAsDefault() async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (state.sort case final sort?) {
      await prefs.setString('${listName}_sort_field', sort);
    }
    await prefs.setBool('${listName}_sort_descending', state.descending);
  }

  ListSort _withSeed(String? sort, bool descending) => (
    sort: sort,
    descending: descending,
    randomSeed: sort == 'random'
        ? ref.read(listRandomSeedProvider(listName))
        : null,
  );
}

/// Filter saved under [key], or null when it is absent or unreadable.
T? readSavedFilter<T>(
  SharedPreferencesWithCache prefs,
  String key,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final raw = prefs.getString(key);
  if (raw == null || raw.isEmpty) return null;
  try {
    return fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } on Object catch (error, stackTrace) {
    // Malformed stored data can also fail with a cast error.
    AppLogStore.instance.addError(
      'readSavedFilter $key',
      error,
      stackTrace,
      source: 'saved_list_defaults',
    );
    return null;
  }
}

/// Saved organized filter of the list called [listName].
OrganizedFilter readSavedOrganized(
  SharedPreferencesWithCache prefs,
  String listName,
) {
  final saved = prefs.getString('${listName}_organized_only_v2');
  return OrganizedFilter.values.firstWhere(
    (value) => value.name == saved,
    // Older versions stored a plain switch.
    orElse: () => prefs.getBool('${listName}_organized_only') == true
        ? OrganizedFilter.organized
        : OrganizedFilter.all,
  );
}
