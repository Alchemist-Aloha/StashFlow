import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/data/preferences/timeout_setting.dart';
import '../../data/repositories/player_mpv_properties_stub.dart'
    if (dart.library.io) '../../data/repositories/player_mpv_properties_native.dart';

class PlayerSettings {
  final String playEndBehaviorName;
  final bool showVideoDebugInfo;
  final int controlsAutoHideSeconds;
  final bool enableBackgroundPlayback;
  final bool respectAudioFocus;
  final bool videoGravityOrientation;
  final bool useActualSceneVideoInMiniPlayer;
  final String defaultSubtitleLanguage;
  final double subtitleFontSize;
  final double subtitlePositionBottomRatio;
  final String subtitleTextAlignment;
  final bool feedStartRandom;
  final bool resumePlayPosition;

  /// Output preference, or `default` for media-kit's platform default.
  /// `libmpv-software` uses the libmpv software render API, not a separate VO.
  final String mpvVo;

  /// mpv hardware decoder override; `no` explicitly uses software decoding.
  final String mpvHwdec;

  const PlayerSettings({
    this.playEndBehaviorName = 'stop',
    this.showVideoDebugInfo = false,
    this.controlsAutoHideSeconds = 2,
    this.enableBackgroundPlayback = true,
    this.respectAudioFocus = true,
    this.videoGravityOrientation = true,
    this.useActualSceneVideoInMiniPlayer = true,
    this.defaultSubtitleLanguage = 'none',
    this.subtitleFontSize = 18.0,
    this.subtitlePositionBottomRatio = 0.15,
    this.subtitleTextAlignment = 'center',
    this.feedStartRandom = false,
    this.resumePlayPosition = true,
    this.mpvVo = 'default',
    this.mpvHwdec = 'default',
  });
}

class PlayerSettingsStore {
  static const autoplayNextKey = 'autoplay_next';
  static const playEndBehaviorKey = 'video_play_end_behavior';
  static const showVideoDebugInfoKey = 'show_video_debug_info';
  static const controlsAutoHideSecondsKey = 'video_controls_auto_hide_seconds';
  static const minControlsAutoHideSeconds = 1;
  static const maxControlsAutoHideSeconds = 10;

  static bool isValidControlsAutoHideSeconds(int value) =>
      value >= minControlsAutoHideSeconds &&
      value <= maxControlsAutoHideSeconds;

  /// Multiplies how far a swipe or mouse drag across the video seeks.
  static const swipeSeekSensitivityKey = 'video_swipe_seek_sensitivity';
  static const minSwipeSeekSensitivity = 1;
  static const maxSwipeSeekSensitivity = 5;
  static const enableBackgroundPlaybackKey = 'video_background_playback';

  /// Desktop always keeps playing when minimized, so only mobile and web
  /// expose the background playback preference.
  static bool get backgroundPlaybackConfigurable =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  static const respectAudioFocusKey = 'video_respect_audio_focus';

  /// Android only: publishes playback to the system media notification.
  static const systemMediaControlsKey = 'android_system_media_controls';
  static const videoGravityOrientationKey = 'video_gravity_orientation';

  /// Android only: playing scenes move to PiP when the user leaves the app.
  static const autoPipKey = 'android_auto_pip';

  /// Opens explicit scene playback navigation in the fullscreen player.
  static const enterFullscreenOnNavigationKey =
      'video_enter_fullscreen_on_navigation';
  static const useActualSceneVideoInMiniPlayerKey =
      'use_actual_scene_video_in_miniplayer';
  static const defaultSubtitleLanguageKey = 'default_subtitle_language';
  static const subtitleFontSizeKey = 'subtitle_font_size';
  static const subtitlePositionBottomRatioKey =
      'subtitle_position_bottom_ratio';
  static const subtitleTextAlignmentKey = 'subtitle_text_alignment';
  static const feedStartRandomKey = 'feed_start_random';
  static const resumePlayPositionKey = 'video_resume_play_position';

  /// Persisted mpv output choice, also included in config backups.
  static const mpvVoKey = 'video_mpv_vo';

  /// Persisted mpv decoder choice, also included in config backups.
  static const mpvHwdecKey = 'video_mpv_hwdec';

  /// Output drivers compatible with media-kit's embedded video surfaces.
  static const mpvVoValues = {
    'default',
    'gpu',
    'gpu-next',
    'mediacodec_embed',
    'libmpv',
    'libmpv-software',
  };

  /// Runtime rendering choices shared by settings and configuration backups.
  static const mpvChoices = {
    'interpolation': {'default', 'yes', 'no'},
    'video-sync': {
      'default',
      'audio',
      'display-resample',
      'display-resample-vdrop',
      'display-vdrop',
      'display-desync',
    },
    'tscale': {
      'default',
      'oversample',
      'linear',
      'mitchell',
      'catmull_rom',
      'sinc',
    },
    'scale': {'default', 'bilinear', 'bicubic', 'lanczos', 'ewa_lanczossharp'},
    'dscale': {'default', 'bilinear', 'bicubic', 'lanczos', 'mitchell'},
    'cscale': {'default', 'bilinear', 'bicubic', 'lanczos', 'ewa_lanczossharp'},
    'deband': {'default', 'yes', 'no'},
  };
  static String mpvOptionKey(String option) => 'video_mpv_$option';
  static const mpvConfKey = 'video_mpv_conf';

  // Only playback tuning: imported configs cannot load files/scripts or replace
  // the app's surface, authentication, navigation, or player lifecycle.
  static const customMpvOptions = {
    'interpolation',
    'video-sync',
    'tscale',
    'scale',
    'dscale',
    'cscale',
    'deband',
    'interpolation-threshold',
    'tscale-radius',
    'tscale-clamp',
    'tscale-blur',
    'scale-antiring',
    'dscale-antiring',
    'cscale-antiring',
    'scale-radius',
    'dscale-radius',
    'cscale-radius',
    'correct-downscaling',
    'linear-downscaling',
    'linear-upscaling',
    'sigmoid-upscaling',
    'deband-iterations',
    'deband-threshold',
    'deband-range',
    'deband-grain',
    'dither-depth',
    'dither',
    'temporal-dither',
    'gamma',
    'brightness',
    'contrast',
    'saturation',
    'hue',
    'tone-mapping',
    'tone-mapping-param',
    'hdr-compute-peak',
    'target-prim',
    'target-trc',
    'target-peak',
    'gamut-mapping-mode',
    'video-output-levels',
    'audio-delay',
    'audio-normalize-downmix',
    'audio-pitch-correction',
    'demuxer-max-bytes',
    'demuxer-max-back-bytes',
    'cache',
    'cache-secs',
  };

  /// How long mpv waits for a silent server. media_kit's 5 seconds are too short
  /// for one that must first wake a disk or find the file. It stays for the
  /// whole file: mpv reads it only when it opens a stream.
  static const networkTimeout = TimeoutSetting(
    'video_network_timeout_seconds',
    30,
  );

  /// Parses a flat mpv.conf subset. Duplicate options use the last value.
  /// Profiles, includes, scripts and app-owned options are intentionally rejected.
  static Map<String, String> parseMpvConf(String text) {
    if (text.length > 16384) throw const FormatException('Config too long');
    final options = <String, String>{};
    final lines = text.split('\n');
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index].trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final separator = line.indexOf('=');
      final key = (separator < 0 ? line : line.substring(0, separator)).trim();
      var value = separator < 0 ? 'yes' : line.substring(separator + 1).trim();
      if (value.length >= 2 &&
          ((value.startsWith('"') && value.endsWith('"')) ||
              (value.startsWith("'") && value.endsWith("'")))) {
        value = value.substring(1, value.length - 1);
      }
      if (!customMpvOptions.contains(key) ||
          value.isEmpty ||
          value.contains('\u0000')) {
        throw FormatException('${index + 1}');
      }
      options[key] = value;
    }
    return options;
  }

  static bool isValidMpvConf(String text) {
    try {
      parseMpvConf(text);
      return true;
    } on FormatException {
      return false;
    }
  }

  String loadMpvOption(String option) =>
      _loadMpvChoice(mpvOptionKey(option), mpvChoices[option]!);

  int get swipeSeekSensitivity {
    final value = prefs.get(swipeSeekSensitivityKey);
    return value is int &&
            value >= minSwipeSeekSensitivity &&
            value <= maxSwipeSeekSensitivity
        ? value
        : 1;
  }

  String get mpvConf {
    final value = prefs.get(mpvConfKey);
    return value is String && isValidMpvConf(value) ? value : '';
  }

  Future<void> saveMpvOption(String option, String value) async {
    if (!(mpvChoices[option]?.contains(value) ?? false)) {
      throw ArgumentError.value(value, option);
    }
    await prefs.setString(mpvOptionKey(option), value);
  }

  Future<void> saveMpvConf(String text) async {
    parseMpvConf(text);
    await prefs.setString(mpvConfKey, text);
  }

  /// Effective runtime options; custom entries override selectors. Interpolation
  /// supplies display synchronization unless explicitly overridden.
  Map<String, String> loadMpvProperties({
    TargetPlatform? platform,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) return {};
    final result = <String, String>{
      for (final option in mpvChoices.keys)
        if (loadMpvOption(option) != 'default') option: loadMpvOption(option),
      ...parseMpvConf(mpvConf),
    };
    if (result['interpolation'] == 'yes') {
      result.putIfAbsent('video-sync', () => 'display-resample');
    }
    final configuration = loadVideoConfiguration(platform: platform);
    if (configuration.vo == 'mediacodec_embed' ||
        !configuration.enableHardwareAcceleration) {
      result.removeWhere(
        (key, _) =>
            !key.startsWith('audio-') &&
            !key.startsWith('demuxer-') &&
            key != 'cache' &&
            key != 'cache-secs',
      );
    }
    return result;
  }

  /// Apply once after attaching a new controller and before opening media.
  Future<void> applyMpvProperties(Player player) async {
    await applyPlayerMpvProperties(player.platform, {
      'network-timeout': '${networkTimeout.read(prefs)}',
      ...loadMpvProperties(),
    });
  }

  /// Limits how far a paused [player] downloads ahead of being shown.
  Future<void> limitPreloadCache(Player player) =>
      applyPlayerMpvProperties(player.platform, const {'cache-secs': '10'});

  /// Restores the configured read-ahead, or mpv's own default of 1000 hours,
  /// which leaves the byte limit in charge.
  Future<void> liftPreloadCache(Player player) => applyPlayerMpvProperties(
    player.platform,
    {'cache-secs': loadMpvProperties()['cache-secs'] ?? '3600000'},
  );

  /// Supported decoder choices; platform-specific entries are filtered below.
  static const mpvHwdecValues = {
    'default',
    'no',
    'auto',
    'auto-safe',
    'auto-copy',
    'mediacodec',
    'mediacodec-copy',
    'vaapi',
    'vaapi-copy',
    'nvdec',
    'nvdec-copy',
    'vdpau-copy',
  };

  /// Outputs that can render inside the app on [platform].
  static Set<String> supportedMpvVoValues(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android => const {
          'default',
          'gpu',
          'gpu-next',
          'mediacodec_embed',
        },
        TargetPlatform.linux => const {'default', 'libmpv', 'libmpv-software'},
        _ => const {'default', 'libmpv'},
      };

  /// Decoder modes available for selection on [platform].
  static Set<String> supportedMpvHwdecValues(TargetPlatform platform) => {
    'default',
    'no',
    'auto',
    'auto-safe',
    'auto-copy',
    if (platform == TargetPlatform.android) ...{
      'mediacodec',
      'mediacodec-copy',
    },
    if (platform == TargetPlatform.linux) ...{
      'vaapi',
      'vaapi-copy',
      'nvdec',
      'nvdec-copy',
      'vdpau-copy',
    },
  };

  final SharedPreferencesWithCache prefs;

  const PlayerSettingsStore(this.prefs);

  PlayerSettings load() {
    final autoplayNext = prefs.getBool(autoplayNextKey) ?? true;
    final controlsAutoHideValue = prefs.get(controlsAutoHideSecondsKey);
    final endBehaviorStr = prefs.getString(playEndBehaviorKey);
    String playEndBehaviorName;
    if (endBehaviorStr != null) {
      playEndBehaviorName = endBehaviorStr;
    } else {
      playEndBehaviorName = autoplayNext ? 'next' : 'stop';
    }

    return PlayerSettings(
      playEndBehaviorName: playEndBehaviorName,
      showVideoDebugInfo: prefs.getBool(showVideoDebugInfoKey) ?? false,
      controlsAutoHideSeconds:
          controlsAutoHideValue is int &&
              isValidControlsAutoHideSeconds(controlsAutoHideValue)
          ? controlsAutoHideValue
          : 2,
      enableBackgroundPlayback:
          !backgroundPlaybackConfigurable ||
          (prefs.getBool(enableBackgroundPlaybackKey) ?? true),
      respectAudioFocus: prefs.get(respectAudioFocusKey) is bool
          ? prefs.getBool(respectAudioFocusKey)!
          : true,
      videoGravityOrientation:
          prefs.getBool(videoGravityOrientationKey) ?? true,
      useActualSceneVideoInMiniPlayer:
          prefs.getBool(useActualSceneVideoInMiniPlayerKey) ?? true,
      defaultSubtitleLanguage:
          prefs.getString(defaultSubtitleLanguageKey) ?? 'none',
      subtitleFontSize: prefs.getDouble(subtitleFontSizeKey) ?? 18.0,
      subtitlePositionBottomRatio:
          prefs.getDouble(subtitlePositionBottomRatioKey) ?? 0.15,
      subtitleTextAlignment:
          prefs.getString(subtitleTextAlignmentKey) ?? 'center',
      feedStartRandom: prefs.getBool(feedStartRandomKey) ?? false,
      resumePlayPosition: prefs.getBool(resumePlayPositionKey) ?? true,
      mpvVo: _loadMpvChoice(mpvVoKey, mpvVoValues),
      mpvHwdec: _loadMpvChoice(mpvHwdecKey, mpvHwdecValues),
    );
  }

  String _loadMpvChoice(String key, Set<String> allowed) {
    final value = prefs.get(key);
    return value is String && allowed.contains(value) ? value : 'default';
  }

  /// Reads current preferences for each new controller, without caching them.
  /// Unsupported imported choices fall back to the platform default. Decoder
  /// choice takes precedence over an incompatible direct MediaCodec output.
  VideoControllerConfiguration loadVideoConfiguration({
    TargetPlatform? platform,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) return const VideoControllerConfiguration();
    platform ??= defaultTargetPlatform;
    var vo = _loadMpvChoice(mpvVoKey, supportedMpvVoValues(platform));
    final hwdec = _loadMpvChoice(
      mpvHwdecKey,
      supportedMpvHwdecValues(platform),
    );
    if (vo == 'mediacodec_embed' && hwdec != 'mediacodec') {
      vo = 'default';
    }
    return VideoControllerConfiguration(
      vo: vo == 'default' ? null : (vo == 'libmpv-software' ? 'libmpv' : vo),
      hwdec: hwdec == 'default' ? null : hwdec,
      enableHardwareAcceleration: vo != 'libmpv-software',
    );
  }

  /// Saves a compatible output/decoder pair selected by the playback settings.
  Future<void> saveMpvConfiguration({
    required String vo,
    required String hwdec,
  }) async {
    if (!mpvVoValues.contains(vo) ||
        !mpvHwdecValues.contains(hwdec) ||
        (vo == 'mediacodec_embed' && hwdec != 'mediacodec')) {
      throw ArgumentError('Invalid mpv output/decoder combination');
    }
    await prefs.setString(mpvVoKey, vo);
    await prefs.setString(mpvHwdecKey, hwdec);
  }

  Future<void> savePlayEndBehaviorName(String behaviorName) async {
    await prefs.setString(playEndBehaviorKey, behaviorName);
    await prefs.setBool(autoplayNextKey, behaviorName == 'next');
  }

  Future<void> saveShowVideoDebugInfo(bool value) =>
      prefs.setBool(showVideoDebugInfoKey, value);

  Future<void> saveControlsAutoHideSeconds(int value) {
    if (!isValidControlsAutoHideSeconds(value)) {
      throw ArgumentError.value(value, 'value');
    }
    return prefs.setInt(controlsAutoHideSecondsKey, value);
  }

  Future<void> saveEnableBackgroundPlayback(bool value) =>
      prefs.setBool(enableBackgroundPlaybackKey, value);

  Future<void> saveRespectAudioFocus(bool value) =>
      prefs.setBool(respectAudioFocusKey, value);

  Future<void> saveVideoGravityOrientation(bool value) =>
      prefs.setBool(videoGravityOrientationKey, value);

  Future<void> saveUseActualSceneVideoInMiniPlayer(bool value) =>
      prefs.setBool(useActualSceneVideoInMiniPlayerKey, value);

  Future<void> saveDefaultSubtitleLanguage(String value) =>
      prefs.setString(defaultSubtitleLanguageKey, value);

  Future<void> saveSubtitleFontSize(double value) =>
      prefs.setDouble(subtitleFontSizeKey, value);

  Future<void> saveSubtitlePositionBottomRatio(double value) =>
      prefs.setDouble(subtitlePositionBottomRatioKey, value);

  Future<void> saveSubtitleTextAlignment(String value) =>
      prefs.setString(subtitleTextAlignmentKey, value);

  Future<void> saveFeedStartRandom(bool value) =>
      prefs.setBool(feedStartRandomKey, value);

  Future<void> saveResumePlayPosition(bool value) =>
      prefs.setBool(resumePlayPositionKey, value);
}
