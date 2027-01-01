import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:offline_video_captions/offline_video_captions.dart';

import '../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/app/composition/app_config_settings_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const registry = AppConfigSettingsRegistry();

  test('exports only explicitly managed settings', () async {
    seedPreferences({
      'app_theme_mode': 'dark',
      'app_font_family': 'jetbrains_mono',
      'show_random_navigation': true,
      'auto_hide_top_app_bar': true,
      'video_enter_fullscreen_on_navigation': true,
      'video_mpv_vo': 'gpu',
      'video_mpv_hwdec': 'no',
      'video_controls_auto_hide_seconds': 5,
      'max_image_cache_size_mb': 500,
      'app_global_scale_factor': 1.2,
      'scene_sort_field': 'rating',
      'scene_sort_descending': true,
      'scene_filter_state': '{"rating100":{"value":80}}',
      'entity_galleries_tag_organized_only_v2': 'unorganized',
      'search_history_scenes': ['private'],
      'secure_fallback_profile_x_api_key': 'secret',
      'unknown': 'internal',
    });
    final prefs = await openPreferences();
    expect(await registry.read(prefs), {
      'app_theme_mode': 'dark',
      'app_font_family': 'jetbrains_mono',
      'show_random_navigation': true,
      'auto_hide_top_app_bar': true,
      'video_enter_fullscreen_on_navigation': true,
      'video_mpv_vo': 'gpu',
      'video_mpv_hwdec': 'no',
      'video_controls_auto_hide_seconds': 5,
      'max_image_cache_size_mb': 500,
      'app_global_scale_factor': 1.2,
      'scene_sort_field': 'rating',
      'scene_sort_descending': true,
      'scene_filter_state': '{"rating100":{"value":80}}',
      'entity_galleries_tag_organized_only_v2': 'unorganized',
    });
  });

  test(
    'model snapshots and inference options survive configuration backup',
    () async {
      seedPreferences({});
      final prefs = await openPreferences();
      final legacy = LocalCaptionModel.find('zipformer-en')!;
      const repo = 'test/sherpa-onnx-streaming-zipformer-en';
      final id = LocalCaptionModel.snapshotId(repo, legacy.revision, false);
      final manifest = {...legacy.toJson(), 'repository': repo, 'id': id};
      final values = <String, Object>{
        'local_caption_model': id,
        'local_caption_model_manifests': jsonEncode([manifest]),
        'local_caption_options': jsonEncode(
          const CaptionOptions(
            sourceLanguage: 'en',
            outputLanguage: 'fr',
            threads: 4,
            bilingual: true,
          ).toJson(),
        ),
      };
      await registry.replace(prefs, values);
      expect(await registry.read(prefs), values);
    },
  );

  test('validates types and constrained values before replacement', () async {
    seedPreferences({'app_theme_mode': 'light'});
    final prefs = await openPreferences();
    for (final invalid in <Map<String, Object>>[
      {'app_theme_mode': 1},
      {'app_theme_mode': 'neon'},
      {'app_font_family': 'unknown'},
      {'video_mpv_vo': 'invalid'},
      {'local_caption_model': 'marian-en-zh'},
      {'local_caption_translation_model': 'zipformer-en'},
      {'local_caption_model': '../outside'},
      {'local_caption_model_manifests': '[{}]'},
      {'local_caption_options': '{}'},
      {
        'local_caption_options': jsonEncode({
          ...const CaptionOptions().toJson(),
          'threads': 0,
        }),
      },
      {'video_mpv_interpolation': 'invalid'},
      {'video_mpv_conf': 'include=private.conf'},
      {'video_mpv_conf': 42},
      {'video_mpv_hwdec': 'invalid'},
      {'video_mpv_hwdec': false},
      {'video_controls_auto_hide_seconds': 11},
      {'video_swipe_seek_sensitivity': 6},
      {'video_network_timeout_seconds': 121},
      {'graphql_request_timeout_seconds': 4},
      {'subtitle_position_bottom_ratio': 2.0},
      {'scene_filter_state': 'not-json'},
      {'image_organized_only_v2': 'sometimes'},
      {'entity_image_filter_method': 'unknown'},
      {'unknown': true},
    ]) {
      expect(
        () => registry.replace(prefs, invalid),
        throwsA(isA<AppConfigSettingException>()),
      );
    }
    expect(prefs.getString('app_theme_mode'), 'light');
  });

  test(
    'full replacement removes absent managed keys and preserves unmanaged',
    () async {
      seedPreferences({
        'app_theme_mode': 'dark',
        'show_random_navigation': false,
        'video_mpv_vo': 'gpu',
        'video_mpv_hwdec': 'no',
        'search_history_scenes': ['keep'],
      });
      final prefs = await openPreferences();
      await registry.replace(prefs, {'app_theme_mode': 'light'});
      expect(prefs.getString('app_theme_mode'), 'light');
      expect(prefs.containsKey('show_random_navigation'), isFalse);
      expect(prefs.containsKey('video_mpv_vo'), isFalse);
      expect(prefs.containsKey('video_mpv_hwdec'), isFalse);
      expect(prefs.getStringList('search_history_scenes'), ['keep']);
    },
  );

  test('mpv rendering preferences and config round-trip in backups', () async {
    seedPreferences({});
    final prefs = await openPreferences();
    final settings = <String, Object>{
      'video_mpv_vo': 'gpu-next',
      'video_mpv_interpolation': 'yes',
      'video_mpv_video-sync': 'display-resample',
      'video_mpv_tscale': 'oversample',
      'video_mpv_scale': 'lanczos',
      'video_mpv_deband': 'no',
      'video_mpv_conf': '# tuning\ndeband-grain=4',
    };
    await registry.replace(prefs, settings);
    expect(await registry.read(prefs), settings);
    await registry.replace(prefs, {
      'video_mpv_vo': 'libmpv-software',
      'video_mpv_hwdec': 'vaapi-copy',
    });
    expect(await registry.read(prefs), {
      'video_mpv_vo': 'libmpv-software',
      'video_mpv_hwdec': 'vaapi-copy',
    });
    await registry.replace(prefs, {});
    expect(await registry.read(prefs), isEmpty);
  });

  test('scene playback progress preference round-trips in backups', () async {
    seedPreferences({});
    final prefs = await openPreferences();
    await registry.replace(prefs, {'show_scene_playback_progress': false});
    expect(await registry.read(prefs), {'show_scene_playback_progress': false});
    expect(
      () => registry.replace(prefs, {'show_scene_playback_progress': 'false'}),
      throwsA(isA<AppConfigSettingException>()),
    );
    expect(prefs.getBool('show_scene_playback_progress'), isFalse);
    await registry.replace(prefs, {});
    expect(prefs.containsKey('show_scene_playback_progress'), isFalse);
  });

  test(
    'scene metadata visibility and default collapse round-trip together',
    () async {
      seedPreferences({});
      final prefs = await openPreferences();
      const settings = {
        'show_scene_metadata_section': false,
        'hide_scene_technical_metadata': false,
      };
      await registry.replace(prefs, settings);
      expect(await registry.read(prefs), settings);
    },
  );

  test(
    'audio focus preference round-trips and rejects invalid backup values',
    () async {
      seedPreferences({});
      final prefs = await openPreferences();
      await registry.replace(prefs, {'video_respect_audio_focus': false});
      expect(await registry.read(prefs), {'video_respect_audio_focus': false});
      expect(
        () => registry.replace(prefs, {'video_respect_audio_focus': 'false'}),
        throwsA(isA<AppConfigSettingException>()),
      );
      expect(prefs.getBool('video_respect_audio_focus'), isFalse);
      await registry.replace(prefs, {});
      expect(prefs.containsKey('video_respect_audio_focus'), isFalse);
    },
  );

  test('strip orders round-trip and reject other types', () async {
    seedPreferences({});
    final prefs = await openPreferences();
    const key = 'detail_strip_order_scene';
    await registry.replace(prefs, {
      key: ['moreFromFolder', 'galleries'],
    });
    expect((await registry.read(prefs))[key], ['moreFromFolder', 'galleries']);
    expect(
      () => registry.validate({key: 'galleries'}),
      throwsA(isA<AppConfigSettingException>()),
    );
  });

  test('catalog is explicit and stable', () {
    expect(
      registry.managedKeys,
      containsAll(<String>{
        'app_language',
        'app_theme_mode',
        'app_font_family',
        'app_theme_seed_color',
        'use_true_black',
        'app_global_scale_factor',
        'auto_hide_top_app_bar',
        'mini_player_bottom_spacer_enabled',
        'mini_player_bottom_offset',
        'navigation_tabs_config',
        'desktop_keybinds',
        'video_play_end_behavior',
        'video_mpv_vo',
        'video_mpv_hwdec',
        'video_controls_auto_hide_seconds',
        'video_enter_fullscreen_on_navigation',
        'app_lock_enabled',
        'scene_grid_columns_v2',
        'scene_sort_field',
        'scene_sort_descending',
        'scene_filter_state',
        'scene_organized_only_v2',
        'gallery_sort_field',
        'gallery_sort_descending',
        'gallery_filter_state',
        'gallery_organized_only_v2',
        'performer_sort_field',
        'performer_sort_descending',
        'performer_filter_state',
        'image_sort_field',
        'image_sort_descending',
        'image_filter_state',
        'image_organized_only_v2',
        'studio_sort_field',
        'studio_sort_descending',
        'studio_filter_state',
        'tag_sort_field',
        'tag_sort_descending',
        'tag_filter_state',
        'tag_favorites_only',
        'group_sort_field',
        'group_sort_descending',
        'group_list_filter',
        'scene_marker_sort_field',
        'scene_marker_sort_descending',
        'scene_marker_filter_state',
        'entity_image_filter_method',
        for (final page in ['scene', 'performer', 'studio', 'tag', 'gallery'])
          'detail_strip_order_$page',
        for (final kind in [
          'performer',
          'studio',
          'tag',
          'group',
          'folder',
        ]) ...{
          'entity_media_${kind}_sort_field',
          'entity_media_${kind}_sort_descending',
          'entity_media_${kind}_filter_state',
          'entity_media_${kind}_organized_only_v2',
        },
        for (final kind in ['performer', 'studio', 'tag']) ...{
          'entity_galleries_${kind}_sort_field',
          'entity_galleries_${kind}_sort_descending',
          'entity_galleries_${kind}_filter_state',
          'entity_galleries_${kind}_organized_only_v2',
        },
      }),
    );
    expect(registry.managedKeys, isNot(contains('server_profiles')));
    expect(registry.managedKeys, isNot(contains('search_history_scenes')));
    expect(
      registry.managedKeys,
      isNot(contains('video_direct_play_on_navigation')),
    );
  });
}
