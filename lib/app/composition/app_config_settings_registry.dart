import 'dart:convert';

import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/scenes/data/repositories/stream_resolver.dart';
import '../../features/playback/presentation/providers/player_controls_layout.dart';
import '../../features/playback/data/local_captions/openai_caption_client.dart';
import '../../features/playback/presentation/providers/player_settings.dart';

import '../../core/data/app_config/app_config_service.dart';
import '../../core/data/graphql/graphql_client.dart';
import '../../core/data/graphql/media_headers_provider.dart';
import '../../core/data/preferences/timeout_setting.dart';
import '../../core/data/services/server_error_logs.dart';
import '../../core/presentation/providers/detail_strip_order.dart';
import '../../core/utils/app_log_store.dart';

final class AppConfigSettingException implements Exception {
  const AppConfigSettingException(this.key);

  final String key;

  @override
  String toString() => 'AppConfigSettingException($key)';
}

enum _SettingType { boolean, integer, doubleValue, string, stringList }

final class _Setting {
  const _Setting(this.key, this.type, [this.validator]);

  final String key;
  final _SettingType type;
  final bool Function(Object value)? validator;

  bool accepts(Object value) {
    final typeMatches = switch (type) {
      _SettingType.boolean => value is bool,
      _SettingType.integer => value is int,
      _SettingType.doubleValue => value is double && value.isFinite,
      _SettingType.string => value is String,
      _SettingType.stringList =>
        value is List<String> ||
            (value is List && value.every((item) => item is String)),
    };
    return typeMatches && (validator?.call(value) ?? true);
  }
}

/// Allowlist of portable, user-facing preferences.
final class AppConfigSettingsRegistry implements AppConfigSettings {
  const AppConfigSettingsRegistry();

  static final List<_Setting> _settings = [
    _string(
      'app_language',
      allowed: {
        'en',
        'de',
        'es',
        'fr',
        'it',
        'ja',
        'ko',
        'ru',
        'zh',
        'zh_Hans',
        'zh_Hant',
      },
    ),
    _string('app_theme_mode', allowed: {'system', 'light', 'dark'}),
    _string(
      'app_font_family',
      allowed: {
        'system',
        'serif',
        'monospace',
        'manrope',
        'outfit',
        'space_grotesk',
        'inter',
        'lora',
        'jetbrains_mono',
      },
    ),
    _int('app_theme_seed_color'),
    _bool('use_true_black'),
    _double('app_global_scale_factor', min: 0.5, max: 2.0),
    _int('max_image_cache_size_mb', min: 1),
    _int('max_video_cache_size_mb', min: 1),
    _int('max_performer_avatars', min: 0, max: 20),
    _bool('show_performer_avatars'),
    _bool('show_scene_metadata_section'),
    _bool('hide_scene_technical_metadata'),
    _bool('show_scene_playback_progress'),
    _double('performer_avatar_size', min: 8, max: 128),
    _double('card_title_font_size', min: 0, max: 72),
    _bool('image_fullscreen_vertical_swipe'),
    _bool('show_random_navigation'),
    _bool('auto_hide_top_app_bar'),
    _bool('mini_player_bottom_spacer_enabled'),
    _double('mini_player_bottom_offset', min: 0, max: 200),
    _bool('scene_random_respect_active_filter'),
    _bool('main_page_gravity_orientation'),
    for (final prefix in const [
      'scene',
      'gallery',
      'performer',
      'image',
      'studio',
      'tag',
      'group',
      'scene_marker',
    ]) ...[_string('${prefix}_sort_field'), _bool('${prefix}_sort_descending')],
    for (final key in const [
      'scene_filter_state',
      'gallery_filter_state',
      'performer_filter_state',
      'image_filter_state',
      'studio_filter_state',
      'tag_filter_state',
      'group_list_filter',
      'scene_marker_filter_state',
    ])
      _jsonString(key),
    for (final key in const [
      'scene_organized_only_v2',
      'gallery_organized_only_v2',
      'image_organized_only_v2',
    ])
      _string(key, allowed: {'all', 'organized', 'unorganized'}),
    _bool('tag_favorites_only'),
    _string(
      'entity_image_filter_method',
      allowed: {'directEntity', 'relatedGalleries'},
    ),
    for (final kind in const [
      'performer',
      'studio',
      'tag',
      'group',
      'folder',
    ]) ...[
      _string('entity_media_${kind}_sort_field'),
      _bool('entity_media_${kind}_sort_descending'),
      _jsonString('entity_media_${kind}_filter_state'),
      _string(
        'entity_media_${kind}_organized_only_v2',
        allowed: {'all', 'organized', 'unorganized'},
      ),
    ],
    for (final kind in const ['performer', 'studio', 'tag']) ...[
      _string('entity_galleries_${kind}_sort_field'),
      _bool('entity_galleries_${kind}_sort_descending'),
      _jsonString('entity_galleries_${kind}_filter_state'),
      _string(
        'entity_galleries_${kind}_organized_only_v2',
        allowed: {'all', 'organized', 'unorganized'},
      ),
    ],
    _jsonString('navigation_tabs_config', expectList: true),
    for (final page in DetailStripPage.values)
      _Setting(page.storageKey, _SettingType.stringList),
    _jsonString('desktop_keybinds'),
    _string('video_play_end_behavior', allowed: {'stop', 'next', 'loop'}),
    // Retired setting; kept so older backups still validate and import.
    _bool('video_use_double_tap_seek'),
    _jsonString(PlayerControlsLayoutNotifier.inlineKey, expectList: true),
    _jsonString(PlayerControlsLayoutNotifier.fullscreenKey, expectList: true),
    _bool(TheaterModeNotifier.storageKey),
    _string(defaultStreamSourceKey, allowed: streamSourceKinds.toSet()),
    _string(
      defaultStreamResolutionKey,
      allowed: streamResolutionHeights.keys.toSet(),
    ),
    _int(
      PlayerSettingsStore.controlsAutoHideSecondsKey,
      min: PlayerSettingsStore.minControlsAutoHideSeconds,
      max: PlayerSettingsStore.maxControlsAutoHideSeconds,
    ),
    _int(
      PlayerSettingsStore.swipeSeekSensitivityKey,
      min: PlayerSettingsStore.minSwipeSeekSensitivity,
      max: PlayerSettingsStore.maxSwipeSeekSensitivity,
    ),
    for (final timeout in const [
      PlayerSettingsStore.networkTimeout,
      graphqlTimeoutSetting,
    ])
      _int(
        timeout.key,
        min: TimeoutSetting.minSeconds,
        max: TimeoutSetting.maxSeconds,
      ),
    _bool(mediaRedirectCheckKey),
    _bool('video_background_playback'),
    _bool('video_respect_audio_focus'),
    _bool(PlayerSettingsStore.systemMediaControlsKey),
    _bool(PlayerSettingsStore.autoPipKey),
    // Retired setting; kept so older backups still validate and import.
    _bool('video_native_pip'),
    _bool('video_gravity_orientation'),
    _bool('use_actual_scene_video_in_miniplayer'),
    _string('default_subtitle_language'),
    _Setting(
      'local_caption_model',
      _SettingType.string,
      (value) => LocalCaptionModel.validSelection(value as String, false),
    ),
    _Setting(
      'local_caption_translation_model',
      _SettingType.string,
      (value) => LocalCaptionModel.validSelection(value as String, true),
    ),
    _Setting(
      'local_caption_model_manifests',
      _SettingType.string,
      (value) => LocalCaptionModel.validManifests(value as String),
    ),
    _Setting(
      'local_caption_options',
      _SettingType.string,
      (value) => CaptionOptions.parse(value as String) != null,
    ),
    _Setting(
      'local_caption_remote',
      _SettingType.string,
      (value) => OpenAiCaptionConfig.parse(value as String) != null,
    ),
    _double('subtitle_font_size', min: 8, max: 96),
    _double('subtitle_position_bottom_ratio', min: 0, max: 1),
    _string('subtitle_text_alignment', allowed: {'left', 'center', 'right'}),
    _bool('video_enter_fullscreen_on_navigation'),
    _bool('feed_start_random'),
    _bool('video_resume_play_position'),
    _string(
      PlayerSettingsStore.mpvVoKey,
      allowed: PlayerSettingsStore.mpvVoValues,
    ),
    _string(
      PlayerSettingsStore.mpvHwdecKey,
      allowed: PlayerSettingsStore.mpvHwdecValues,
    ),
    for (final entry in PlayerSettingsStore.mpvChoices.entries)
      _string(
        PlayerSettingsStore.mpvOptionKey(entry.key),
        allowed: entry.value,
      ),
    _Setting(
      PlayerSettingsStore.mpvConfKey,
      _SettingType.string,
      (value) => PlayerSettingsStore.isValidMpvConf(value as String),
    ),
    _bool('show_video_debug_info'),
    _bool('enable_debug_logging'),
    _bool(ServerErrorLogs.enabledKey),
    _Setting(
      ServerErrorLogs.linesKey,
      _SettingType.integer,
      ServerErrorLogs.lineOptions.contains,
    ),
    _bool('update_channel_nightly'),
    _bool('force_update_dialog_at_startup'),
    _bool('app_lock_enabled'),
    _int('app_lock_background_seconds', min: 0, max: 86400),
    _bool('app_lock_on_launch'),
    _bool('app_lock_biometric'),
    _string('recents_preview_mode', allowed: {'hidden', 'blurred', 'normal'}),
    _bool('scene_tiktok_layout'),
    _bool('scene_grid_layout'),
    _bool('gallery_grid_layout'),
    _bool('scene_marker_grid_layout'),
    _bool('performer_media_grid_layout'),
    _bool('performer_galleries_grid_layout'),
    _bool('studio_media_grid_layout'),
    _bool('studio_galleries_grid_layout'),
    _bool('tag_media_grid_layout'),
    _bool('tag_galleries_grid_layout'),
    _bool('group_media_grid_layout'),
    for (final key in const [
      'scene_grid_columns_v2',
      'performer_grid_columns_v2',
      'gallery_grid_columns_v2',
      'image_grid_columns_v2',
      'studio_grid_columns_v2',
      'tag_grid_columns_v2',
      'group_grid_columns_v2',
      'scene_marker_grid_columns_v2',
    ])
      _int(key, min: 0, max: 12),
  ];

  Set<String> get managedKeys =>
      Set.unmodifiable(_settings.map((setting) => setting.key));

  @override
  Future<Map<String, Object>> read(SharedPreferencesWithCache prefs) async {
    final result = <String, Object>{};
    for (final setting in _settings) {
      final value = prefs.get(setting.key);
      if (value == null) continue;
      if (!setting.accepts(value)) throw AppConfigSettingException(setting.key);
      result[setting.key] = value is List
          ? List<String>.unmodifiable(value.cast<String>())
          : value;
    }
    return result;
  }

  @override
  void validate(Map<String, Object> values) {
    final byKey = {for (final setting in _settings) setting.key: setting};
    for (final entry in values.entries) {
      final setting = byKey[entry.key];
      if (setting == null || !setting.accepts(entry.value)) {
        throw AppConfigSettingException(entry.key);
      }
    }
  }

  @override
  Future<void> replace(
    SharedPreferencesWithCache prefs,
    Map<String, Object> values,
  ) async {
    validate(values);
    final snapshot = await read(prefs);
    try {
      await _writeAll(prefs, values);
    } catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'replace',
        error,
        stackTrace,
        source: 'app_config_settings_registry',
      );
      await _writeAll(prefs, snapshot);
      rethrow;
    }
  }

  Future<void> _writeAll(
    SharedPreferencesWithCache prefs,
    Map<String, Object> values,
  ) async {
    for (final key in managedKeys) {
      await prefs.remove(key);
    }
    for (final entry in values.entries) {
      final value = entry.value;
      await switch (value) {
        final bool value => prefs.setBool(entry.key, value),
        final int value => prefs.setInt(entry.key, value),
        final double value => prefs.setDouble(entry.key, value),
        final String value => prefs.setString(entry.key, value),
        final List<dynamic> value => prefs.setStringList(
          entry.key,
          value.cast<String>(),
        ),
        _ => throw AppConfigSettingException(entry.key),
      };
    }
  }

  static _Setting _bool(String key) => _Setting(key, _SettingType.boolean);

  static _Setting _int(String key, {int? min, int? max}) =>
      _Setting(key, _SettingType.integer, (value) {
        final number = value as int;
        return (min == null || number >= min) && (max == null || number <= max);
      });

  static _Setting _double(String key, {double? min, double? max}) =>
      _Setting(key, _SettingType.doubleValue, (value) {
        final number = value as double;
        return (min == null || number >= min) && (max == null || number <= max);
      });

  static _Setting _string(String key, {Set<String>? allowed}) => _Setting(
    key,
    _SettingType.string,
    allowed == null ? null : (value) => allowed.contains(value),
  );

  static _Setting _jsonString(String key, {bool expectList = false}) =>
      _Setting(key, _SettingType.string, (value) {
        try {
          final decoded = jsonDecode(value as String);
          return expectList ? decoded is List : decoded is Map;
        } on FormatException catch (error, stackTrace) {
          AppLogStore.instance.addError(
            'jsonString',
            error,
            stackTrace,
            source: 'app_config_settings_registry',
          );
          return false;
        }
      });
}
