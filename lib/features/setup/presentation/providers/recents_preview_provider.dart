import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';

/// What Android's recent-apps screen shows for the app. `MainActivity` does the
/// covering; watching [recentsPreviewModeProvider] keeps it up to date.
enum RecentsPreviewMode { hidden, blurred, normal }

class RecentsPreviewModeNotifier extends Notifier<RecentsPreviewMode> {
  static const _key = 'recents_preview_mode';
  static const _channel = MethodChannel('stash_app_flutter/recents_preview');

  @override
  RecentsPreviewMode build() {
    listenSelf((_, mode) => unawaited(_apply(mode)));
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return RecentsPreviewMode.values.asNameMap()[saved] ??
        RecentsPreviewMode.hidden;
  }

  Future<void> set(RecentsPreviewMode mode) async {
    await ref.read(sharedPreferencesProvider).setString(_key, mode.name);
    state = mode;
  }

  static Future<void> _apply(RecentsPreviewMode mode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setMode', mode.name);
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'setMode',
        error,
        stackTrace,
        source: 'recents_preview',
      );
    }
  }
}

final recentsPreviewModeProvider =
    NotifierProvider<RecentsPreviewModeNotifier, RecentsPreviewMode>(
      RecentsPreviewModeNotifier.new,
    );
