// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get local_captions_cancel_download => 'Cancel download';

  @override
  String get local_captions_download_speech => 'Download speech models';

  @override
  String get local_captions_download_translation =>
      'Download translation models';

  @override
  String get local_captions_advanced => 'Advanced settings';

  @override
  String get local_captions_auto_model => 'Automatic (downloaded models)';

  @override
  String get local_captions_catalog_help =>
      'Browse compatible Whisper, transducer, SenseVoice, Paraformer and Marian OPUS-MT models on Hugging Face. Check the model card and license; large models may exceed device memory.';

  @override
  String get local_captions_catalog_error =>
      'Cannot load model catalog. Check your connection and retry.';

  @override
  String get local_captions_incompatible =>
      'This repository does not contain a compatible model layout.';

  @override
  String get local_captions_downloaded => 'Downloaded models';

  @override
  String get local_captions_multilingual => 'Multilingual';

  @override
  String get local_captions_configure => 'Transcription and translation';

  @override
  String get local_captions_transcription => 'Transcription';

  @override
  String get local_captions_translation => 'Translation';

  @override
  String get local_captions_transcribe_with => 'Transcribe with';

  @override
  String get local_captions_translate_with => 'Translate with';

  @override
  String get local_captions_engine_local => 'On device';

  @override
  String get local_captions_engine_api => 'OpenAI-compatible API';

  @override
  String get local_captions_engine_subtitles =>
      'Skip – translate existing subtitles';

  @override
  String get local_captions_engine_off => 'Skip';

  @override
  String get local_captions_subtitle_input => 'Subtitle to translate';

  @override
  String get local_captions_subtitles_help =>
      'Translation reads a subtitle the scene already has instead of listening to the audio.';

  @override
  String get local_captions_remote_speech_help =>
      'Sends audio to the server instead of using a downloaded speech model.';

  @override
  String get local_captions_remote_translate_help =>
      'Sends subtitle text to a chat server instead of using downloaded translation models.';

  @override
  String get local_captions_remote_source_required =>
      'Choose the source language: downloaded translation models need it.';

  @override
  String get local_captions_remote_url => 'API base URL';

  @override
  String get local_captions_remote_key => 'API key';

  @override
  String get local_captions_remote_speech_model => 'Transcription model';

  @override
  String get local_captions_remote_translation_model => 'Translation model';

  @override
  String get local_captions_remote_translation_url =>
      'Translation API base URL';

  @override
  String get local_captions_remote_translation_url_help =>
      'Optional. Leave empty to translate on the transcription server, or enter a chat server such as llama.cpp.';

  @override
  String get local_captions_remote_translation_key => 'Translation API key';

  @override
  String get local_captions_remote_invalid =>
      'Enter a valid http(s) URL and model names.';

  @override
  String get local_captions_remote_check => 'Check server';

  @override
  String local_captions_remote_check_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return 'Connected · $_temp0';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'Server check failed: $reason';
  }

  @override
  String get local_captions_source => 'Source language';

  @override
  String get local_captions_output => 'Output language';

  @override
  String get local_captions_automatic => 'Detect automatically';

  @override
  String get local_captions_model_default => 'Model default';

  @override
  String get local_captions_auto_help =>
      'Multilingual Whisper and SenseVoice detect each speech segment. English-only .en models do not. Mixed or very short speech may need a fixed language.';

  @override
  String get local_captions_window => 'Audio window';

  @override
  String get local_captions_threads => 'Speech recognition threads';

  @override
  String get local_captions_threshold => 'Speech detection threshold';

  @override
  String get local_captions_threshold_help =>
      'Lower values include quieter speech; higher values reject more noise.';

  @override
  String get local_captions_acceleration => 'Hardware acceleration';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return 'Uses $accelerator for speech models with non-quantized graphs. Quantized (int8) models use the CPU.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'This device has no supported speech accelerator; recognition uses the CPU.';

  @override
  String get local_captions_delay => 'Subtitle delay';

  @override
  String get local_captions_bilingual => 'Show original with translation';

  @override
  String local_captions_missing_pair(String source, String target) {
    return 'No downloaded model for $source → $target. Choose a matching translation model in settings.';
  }

  @override
  String local_captions_detected(String language) {
    return 'Detected language: $language';
  }

  @override
  String get local_captions_model_missing =>
      'Download a speech model to begin.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'Afrikaans',
      'am': 'Amharic',
      'ar': 'Arabic',
      'as': 'Assamese',
      'az': 'Azerbaijani',
      'ba': 'Bashkir',
      'be': 'Belarusian',
      'bg': 'Bulgarian',
      'bn': 'Bangla',
      'bo': 'Tibetan',
      'br': 'Breton',
      'bs': 'Bosnian',
      'ca': 'Catalan',
      'cs': 'Czech',
      'cy': 'Welsh',
      'da': 'Danish',
      'de': 'German',
      'el': 'Greek',
      'en': 'English',
      'es': 'Spanish',
      'et': 'Estonian',
      'eu': 'Basque',
      'fa': 'Persian',
      'fi': 'Finnish',
      'fo': 'Faroese',
      'fr': 'French',
      'gl': 'Galician',
      'gu': 'Gujarati',
      'ha': 'Hausa',
      'haw': 'Hawaiian',
      'he': 'Hebrew',
      'hi': 'Hindi',
      'hr': 'Croatian',
      'ht': 'Haitian Creole',
      'hu': 'Hungarian',
      'hy': 'Armenian',
      'id': 'Indonesian',
      'is': 'Icelandic',
      'it': 'Italian',
      'ja': 'Japanese',
      'jw': 'Javanese',
      'ka': 'Georgian',
      'kk': 'Kazakh',
      'km': 'Khmer',
      'kn': 'Kannada',
      'ko': 'Korean',
      'la': 'Latin',
      'lb': 'Luxembourgish',
      'ln': 'Lingala',
      'lo': 'Lao',
      'lt': 'Lithuanian',
      'lv': 'Latvian',
      'mg': 'Malagasy',
      'mi': 'Māori',
      'mk': 'Macedonian',
      'ml': 'Malayalam',
      'mn': 'Mongolian',
      'mr': 'Marathi',
      'ms': 'Malay',
      'mt': 'Maltese',
      'my': 'Burmese',
      'ne': 'Nepali',
      'nl': 'Dutch',
      'nn': 'Norwegian Nynorsk',
      'no': 'Norwegian',
      'oc': 'Occitan',
      'pa': 'Punjabi',
      'pl': 'Polish',
      'ps': 'Pashto',
      'pt': 'Portuguese',
      'ro': 'Romanian',
      'ru': 'Russian',
      'sa': 'Sanskrit',
      'sd': 'Sindhi',
      'si': 'Sinhala',
      'sk': 'Slovak',
      'sl': 'Slovenian',
      'sn': 'Shona',
      'so': 'Somali',
      'sq': 'Albanian',
      'sr': 'Serbian',
      'su': 'Sundanese',
      'sv': 'Swedish',
      'sw': 'Swahili',
      'ta': 'Tamil',
      'te': 'Telugu',
      'tg': 'Tajik',
      'th': 'Thai',
      'tk': 'Turkmen',
      'tl': 'Filipino',
      'tr': 'Turkish',
      'tt': 'Tatar',
      'uk': 'Ukrainian',
      'ur': 'Urdu',
      'uz': 'Uzbek',
      'vi': 'Vietnamese',
      'yi': 'Yiddish',
      'yo': 'Yoruba',
      'zh': 'Chinese',
      'yue': 'Cantonese',
      'zh_Hant': 'Traditional Chinese',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => 'Generated captions';

  @override
  String get local_captions_help =>
      'Transcribe audio or translate subtitles while you watch, on this device or through an OpenAI-compatible server. Downloads may use mobile data; starting and seeking need preparation time.';

  @override
  String get local_captions_speech_models => 'Speech models';

  @override
  String get local_captions_translation_models => 'Translation models';

  @override
  String local_captions_model(String model, String language) {
    return '$model — $language';
  }

  @override
  String local_captions_pair(String source, String target) {
    return '$source → $target';
  }

  @override
  String local_captions_size(String size, String license) {
    return '$size MB · $license';
  }

  @override
  String get local_captions_chinese_simplified => 'Chinese (Simplified)';

  @override
  String get local_captions_select => 'Use model';

  @override
  String get local_captions_model_error =>
      'Model operation failed. Check storage and connection, then retry.';

  @override
  String get local_captions_mismatch =>
      'Download a translation model matching the source and output languages.';

  @override
  String get local_captions_transcribe => 'Generate captions…';

  @override
  String get local_captions_preparing => 'Generating captions…';

  @override
  String get local_captions_failed =>
      'Subtitles failed. Retry from the subtitle menu.';

  @override
  String get local_captions_unsupported =>
      'On-device subtitles require a native player. Web and casting are not supported.';

  @override
  String get local_captions_manage => 'Manage subtitle models';

  @override
  String get video_debug_format => 'MIME type';

  @override
  String get video_debug_variant => 'Variant';

  @override
  String get video_debug_source => 'Source';

  @override
  String get video_debug_decoder => 'Decoder';

  @override
  String get video_debug_codec => 'Codec';

  @override
  String get video_debug_hardware => 'Active hardware decoding';

  @override
  String get video_debug_output => 'Video output';

  @override
  String get video_debug_pixel_format => 'Pixel format';

  @override
  String get video_debug_performance => 'Performance';

  @override
  String get video_debug_source_fps => 'Source frame rate';

  @override
  String get video_debug_output_fps => 'Output frame rate';

  @override
  String get video_debug_decoder_drops => 'Decoder dropped frames';

  @override
  String get video_debug_output_drops => 'Output dropped frames';

  @override
  String get video_debug_av_sync => 'A/V sync';

  @override
  String get video_debug_cache => 'Demuxer cache';

  @override
  String get video_debug_buffer => 'Buffered ahead';

  @override
  String get video_debug_startup => 'Startup';

  @override
  String get video_debug_prewarm => 'Prewarm';

  @override
  String get video_debug_success => 'Succeeded';

  @override
  String get video_debug_failed => 'Failed';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'Token';

  @override
  String get filter_value => 'Value';

  @override
  String get common_yes => 'Yes';

  @override
  String get common_no => 'No';

  @override
  String get common_clear_history => 'Clear History';

  @override
  String get nav_scenes => 'Scenes';

  @override
  String get nav_performers => 'Performers';

  @override
  String get nav_studios => 'Studios';

  @override
  String get nav_tags => 'Tags';

  @override
  String get nav_galleries => 'Galleries';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scenes',
      one: '1 scene',
      zero: 'no scenes',
    );
    return '$_temp0';
  }

  @override
  String nPerformers(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString performers',
      one: '1 performer',
      zero: 'no performers',
    );
    return '$_temp0';
  }

  @override
  String nPlays(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays',
      one: '1 play',
      zero: 'no plays',
    );
    return '$_temp0';
  }

  @override
  String get common_reset => 'Reset';

  @override
  String get common_apply => 'Apply';

  @override
  String get common_save_default => 'Save as Default';

  @override
  String get common_advanced_sort_options => 'Advanced sort options';

  @override
  String get common_sort_method => 'Sort Method';

  @override
  String get common_direction => 'Direction';

  @override
  String get common_ascending => 'Ascending';

  @override
  String get common_descending => 'Descending';

  @override
  String get common_favorites_only => 'Favorites only';

  @override
  String get common_apply_sort => 'Apply Sort';

  @override
  String get common_apply_filters => 'Apply Filters';

  @override
  String get common_view_all => 'View all';

  @override
  String get common_default => 'Default';

  @override
  String get common_later => 'Later';

  @override
  String get common_release_details => 'Release Details';

  @override
  String get common_configure_now => 'Configure Now';

  @override
  String get common_clear_rating => 'Clear Rating';

  @override
  String get common_no_media => 'No media available';

  @override
  String get common_show => 'Show';

  @override
  String get common_hide => 'Hide';

  @override
  String get galleries_filter_saved => 'Filter preferences saved as default';

  @override
  String get common_setup_required => 'Setup Required';

  @override
  String get common_update_available => 'Update Available';

  @override
  String get details_studio => 'Studio Details';

  @override
  String get details_performer => 'Performer Details';

  @override
  String get details_tag => 'Tag Details';

  @override
  String get details_scene => 'Scene Details';

  @override
  String get details_gallery => 'Gallery Details';

  @override
  String get details_image => 'Image Details';

  @override
  String get studios_filter_title => 'Filter Studios';

  @override
  String get studios_filter_saved => 'Filter preferences saved as default';

  @override
  String get sort_name => 'Name';

  @override
  String get sort_scene_count => 'Scene Count';

  @override
  String get sort_rating => 'Rating';

  @override
  String get sort_updated_at => 'Updated At';

  @override
  String get sort_created_at => 'Created At';

  @override
  String get sort_random => 'Random';

  @override
  String get sort_file_mod_time => 'File Modification Time';

  @override
  String get sort_filesize => 'File Size';

  @override
  String get sort_o_count => 'O-Count';

  @override
  String get sort_height => 'Height';

  @override
  String get sort_birthdate => 'Birthdate';

  @override
  String get sort_tag_count => 'Tag Count';

  @override
  String get sort_play_count => 'Play Count';

  @override
  String get sort_o_counter => 'O-Count';

  @override
  String get sort_zip_file_count => 'Zip File Count';

  @override
  String get sort_last_o_at => 'Last O Activity';

  @override
  String get sort_latest_scene => 'Latest Scene';

  @override
  String get sort_career_start => 'Career Start';

  @override
  String get sort_career_end => 'Career End';

  @override
  String get sort_weight => 'Weight';

  @override
  String get sort_measurements => 'Measurements';

  @override
  String get sort_scenes_duration => 'Total Scene Duration';

  @override
  String get sort_scenes_size => 'Total Scene Size';

  @override
  String get sort_images_count => 'Image Count';

  @override
  String get sort_galleries_count => 'Gallery Count';

  @override
  String get sort_child_count => 'Sub-studio Count';

  @override
  String get sort_performers_count => 'Performer Count';

  @override
  String get sort_groups_count => 'Group Count';

  @override
  String get sort_marker_count => 'Marker Count';

  @override
  String get sort_studios_count => 'Studio Count';

  @override
  String get sort_penis_length => 'Penis Length';

  @override
  String get sort_last_played_at => 'Last Played At';

  @override
  String get studios_sort_saved => 'Sort preferences saved as default';

  @override
  String get studios_no_random => 'No studios available for random navigation';

  @override
  String get tags_filter_title => 'Filter Tags';

  @override
  String get tags_filter_saved => 'Filter preferences saved as default';

  @override
  String get tags_sort_title => 'Sort Tags';

  @override
  String get tags_sort_saved => 'Sort preferences saved as default';

  @override
  String get tags_no_random => 'No tags available for random navigation';

  @override
  String get scenes_no_random => 'No scenes available for random navigation';

  @override
  String get performers_no_random =>
      'No performers available for random navigation';

  @override
  String get galleries_no_random =>
      'No galleries available for random navigation';

  @override
  String common_error(String message) {
    return 'Error: $message';
  }

  @override
  String get common_no_media_available => 'No media available';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => 'Search...';

  @override
  String get common_pause => 'Pause';

  @override
  String get common_play => 'Play';

  @override
  String get common_refresh => 'Refresh';

  @override
  String get common_close => 'Close';

  @override
  String get common_save => 'Save';

  @override
  String get common_unmute => 'Unmute';

  @override
  String get common_mute => 'Mute';

  @override
  String get common_back => 'Back';

  @override
  String get common_rate => 'Rate';

  @override
  String get common_previous => 'Previous';

  @override
  String get common_next => 'Next';

  @override
  String get common_favorite => 'Favorite';

  @override
  String get common_unfavorite => 'Unfavorite';

  @override
  String get common_version => 'Version';

  @override
  String get common_loading => 'Loading';

  @override
  String get common_unavailable => 'Unavailable';

  @override
  String get common_details => 'Details';

  @override
  String get gallery_chapters_title => 'Chapters';

  @override
  String gallery_chapter_image(int index) {
    return 'Image $index';
  }

  @override
  String get gallery_code_title => 'Code';

  @override
  String get gallery_photographer_title => 'Photographer';

  @override
  String get studio_hierarchy_title => 'Hierarchy';

  @override
  String get studio_parent_title => 'Parent studio';

  @override
  String get studio_children_title => 'Sub-studios';

  @override
  String get common_title => 'Title';

  @override
  String get common_release_date => 'Release Date';

  @override
  String get common_url => 'URL';

  @override
  String get common_no_url => 'No URL';

  @override
  String get common_sort => 'Sort';

  @override
  String get common_filter => 'Filter';

  @override
  String get common_search => 'Search';

  @override
  String get common_settings => 'Settings';

  @override
  String get common_reset_to_1x => 'Reset to 1x';

  @override
  String get common_skip_next => 'Skip Next';

  @override
  String get common_skip_previous => 'Skip Previous';

  @override
  String get common_select_subtitle => 'Select subtitle';

  @override
  String get common_playback_speed => 'Playback speed';

  @override
  String get common_pip => 'Picture-in-Picture';

  @override
  String get common_exit_pip => 'Exit Picture-in-Picture';

  @override
  String get common_toggle_fullscreen => 'Toggle Fullscreen';

  @override
  String get common_exit_fullscreen => 'Exit Fullscreen';

  @override
  String get common_copy_logs => 'Copy all logs';

  @override
  String get common_clear_logs => 'Clear logs';

  @override
  String get common_enable_autoscroll => 'Enable auto-scroll';

  @override
  String get common_disable_autoscroll => 'Disable auto-scroll';

  @override
  String get request_timed_out => 'The request timed out. Try again.';

  @override
  String get request_network_failed =>
      'Could not reach the server. Check the address and your connection.';

  @override
  String get request_access_denied =>
      'Access denied. Check your server credentials and permissions.';

  @override
  String get request_invalid_response =>
      'The server sent an unexpected response.';

  @override
  String get request_server_failed =>
      'The server could not complete the request.';

  @override
  String get request_error_check_log =>
      'Server error. Please check the debug log.';

  @override
  String get request_failed => 'Could not complete the request.';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_no_items => 'No items found';

  @override
  String get common_none => 'None';

  @override
  String get common_any => 'Any';

  @override
  String get common_name => 'Name';

  @override
  String get common_date => 'Date';

  @override
  String get common_rating => 'Rating';

  @override
  String get common_image_count => 'Image Count';

  @override
  String get common_filepath => 'Filepath';

  @override
  String get common_random => 'Random';

  @override
  String get common_no_media_found => 'No media found';

  @override
  String common_not_found(String item) {
    return '$item not found';
  }

  @override
  String get common_add_favorite => 'Add favorite';

  @override
  String get common_remove_favorite => 'Remove favorite';

  @override
  String get details_group => 'Group Details';

  @override
  String get details_synopsis => 'Synopsis';

  @override
  String get details_media => 'Media';

  @override
  String get details_galleries => 'Galleries';

  @override
  String get details_tags => 'Tags';

  @override
  String get details_links => 'Links';

  @override
  String get details_appears_with => 'Appears With';

  @override
  String get details_scene_scrape => 'Scrape metadata';

  @override
  String get details_show_more => 'Show more';

  @override
  String get common_more => 'More';

  @override
  String get details_show_less => 'Show less';

  @override
  String get details_more_from_studio => 'More From Studio';

  @override
  String get details_more_from_folder => 'More From This Folder';

  @override
  String get details_more_from_performers => 'More From Performers';

  @override
  String details_more_from_performer(String performer) {
    return 'More From $performer';
  }

  @override
  String get details_o_count_incremented => 'O count incremented';

  @override
  String details_failed_update_rating(String error) {
    return 'Failed to update rating: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return 'Failed to update performer: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Failed to increment O count: $error';
  }

  @override
  String get details_scene_add_performer => 'Add Performer';

  @override
  String get details_scene_add_tag => 'Add Tag';

  @override
  String get details_scene_add_url => 'Add URL';

  @override
  String get details_scene_remove_url => 'Remove URL';

  @override
  String get groups_title => 'Groups';

  @override
  String get groups_unnamed => 'Unnamed group';

  @override
  String get groups_untitled => 'Untitled group';

  @override
  String get studios_title => 'Studios';

  @override
  String get studios_galleries_title => 'Studio Galleries';

  @override
  String get studios_media_title => 'Studio Media';

  @override
  String get studios_sort_title => 'Sort Studios';

  @override
  String get galleries_title => 'Galleries';

  @override
  String get galleries_sort_title => 'Sort Galleries';

  @override
  String get galleries_all_images => 'All Images';

  @override
  String get galleries_filter_title => 'Filter Galleries';

  @override
  String get galleries_min_rating => 'Minimum Rating';

  @override
  String get galleries_image_count => 'Image Count';

  @override
  String get galleries_organization => 'Organization';

  @override
  String get galleries_organized_only => 'Organized only';

  @override
  String get scenes_filter_title => 'Filter Scenes';

  @override
  String get scenes_filter_saved => 'Filter preferences saved as default';

  @override
  String get scenes_watched => 'Watched';

  @override
  String get scenes_unwatched => 'Unwatched';

  @override
  String get scenes_search_hint => 'Search scenes...';

  @override
  String get scenes_sort_header => 'Sort Scenes';

  @override
  String get scenes_sort_duration => 'Duration';

  @override
  String get scenes_sort_bitrate => 'Bitrate';

  @override
  String get scenes_sort_framerate => 'Frame Rate';

  @override
  String get scenes_sort_file_count => 'File Count';

  @override
  String get scenes_sort_filesize => 'File Size';

  @override
  String get scenes_sort_resolution => 'Resolution';

  @override
  String get scenes_sort_last_played_at => 'Last Played At';

  @override
  String get scenes_sort_resume_time => 'Resume Time';

  @override
  String get scenes_sort_play_duration => 'Play Duration';

  @override
  String get scenes_sort_interactive => 'Interactive';

  @override
  String get scenes_sort_interactive_speed => 'Interactive Speed';

  @override
  String get scenes_sort_perceptual_similarity => 'Perceptual Similarity';

  @override
  String get scenes_sort_performer_age => 'Performer Age';

  @override
  String get scenes_sort_studio => 'Studio';

  @override
  String get scenes_sort_path => 'Path';

  @override
  String get scenes_sort_file_mod_time => 'File Modification Time';

  @override
  String get scenes_sort_tag_count => 'Tag Count';

  @override
  String get scenes_sort_performer_count => 'Performer Count';

  @override
  String get scenes_sort_o_counter => 'O-Count';

  @override
  String get scenes_sort_last_o_at => 'Last O Activity';

  @override
  String get scenes_sort_group_scene_number => 'Scene Number in Group/Movie';

  @override
  String get scenes_sort_code => 'Code';

  @override
  String get scenes_sort_saved_default => 'Sort preferences saved as default';

  @override
  String get scenes_sort_tooltip => 'Sort options';

  @override
  String get tags_search_hint => 'Search tags...';

  @override
  String get tags_sort_tooltip => 'Sort options';

  @override
  String get tags_filter_tooltip => 'Filter options';

  @override
  String get performers_title => 'Performers';

  @override
  String get performers_sort_title => 'Sort Performers';

  @override
  String get performers_filter_title => 'Filter Performers';

  @override
  String get performers_galleries_title => 'All Performer Galleries';

  @override
  String get performers_media_title => 'All Performer Media';

  @override
  String get performers_gender => 'Gender';

  @override
  String get performers_gender_any => 'Any';

  @override
  String get performers_gender_female => 'Female';

  @override
  String get performers_gender_male => 'Male';

  @override
  String get performers_gender_trans_female => 'Trans Female';

  @override
  String get performers_gender_trans_male => 'Trans Male';

  @override
  String get performers_gender_intersex => 'Intersex';

  @override
  String get performers_gender_non_binary => 'Non-binary';

  @override
  String get performers_circumcised => 'Circumcised';

  @override
  String get performers_circumcised_cut => 'Cut';

  @override
  String get performers_circumcised_uncut => 'Uncut';

  @override
  String get performers_play_count => 'Play Count';

  @override
  String get performers_field_disambiguation => 'Disambiguation';

  @override
  String get performers_field_birthdate => 'Birthdate';

  @override
  String get performers_field_deathdate => 'Death Date';

  @override
  String get performers_field_height_cm => 'Height (cm)';

  @override
  String get performers_field_weight_kg => 'Weight (kg)';

  @override
  String get performers_field_measurements => 'Measurements';

  @override
  String get performers_field_fake_tits => 'Fake Tits';

  @override
  String get performers_field_penis_length => 'Penis Length';

  @override
  String get performers_field_ethnicity => 'Ethnicity';

  @override
  String get performers_field_country => 'Country';

  @override
  String get performers_field_eye_color => 'Eye Color';

  @override
  String get performers_field_hair_color => 'Hair Color';

  @override
  String get performers_field_career_start => 'Career Start';

  @override
  String get performers_field_career_end => 'Career End';

  @override
  String get performers_field_tattoos => 'Tattoos';

  @override
  String get performers_field_piercings => 'Piercings';

  @override
  String get performers_field_aliases => 'Aliases';

  @override
  String get common_organized => 'Organized';

  @override
  String get scenes_duplicated => 'Duplicated';

  @override
  String get random_studio => 'Random studio';

  @override
  String get random_gallery => 'Random gallery';

  @override
  String get random_tag => 'Random tag';

  @override
  String get random_scene => 'Random scene';

  @override
  String get random_performer => 'Random performer';

  @override
  String get filter_modifier => 'Modifier';

  @override
  String get filter_group_general => 'General';

  @override
  String get filter_group_performer => 'Performer';

  @override
  String get filter_group_library => 'Library';

  @override
  String get filter_group_metadata => 'Metadata';

  @override
  String get filter_group_media_info => 'Media Info';

  @override
  String get filter_group_usage => 'Usage';

  @override
  String get filter_group_system => 'System';

  @override
  String get filter_group_physical => 'Physical';

  @override
  String get common_aliases => 'Aliases';

  @override
  String get common_description => 'Description';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => 'Ignore auto tag';

  @override
  String get tags_field_sort_name => 'Sort Name';

  @override
  String get tags_field_parent_tags => 'Parent Tags';

  @override
  String get tags_field_child_tags => 'Sub-Tags';

  @override
  String get tags_field_parent_count => 'Parent Tag Count';

  @override
  String get tags_field_child_count => 'Sub-Tag Count';

  @override
  String get groups_field_containing_groups => 'Containing Groups';

  @override
  String get groups_field_sub_groups => 'Sub-Groups';

  @override
  String get groups_field_containing_group_count => 'Containing Group Count';

  @override
  String get groups_field_front_image => 'Front Image';

  @override
  String get groups_field_back_image => 'Back Image';

  @override
  String get filter_equals => 'Equals';

  @override
  String get filter_not_equals => 'Not Equals';

  @override
  String get filter_greater_than => 'Greater Than';

  @override
  String get filter_less_than => 'Less Than';

  @override
  String get filter_includes => 'Includes';

  @override
  String get filter_excludes => 'Excludes';

  @override
  String get filter_includes_all => 'Includes All';

  @override
  String get filter_is_null => 'Is Null';

  @override
  String get filter_not_null => 'Not Null';

  @override
  String get filter_matches_regex => 'Matches Regex';

  @override
  String get filter_not_matches_regex => 'Does Not Match Regex';

  @override
  String get filter_between => 'Between';

  @override
  String get filter_not_between => 'Not Between';

  @override
  String get filter_value_secondary => 'Second Value';

  @override
  String get images_resolution_title => 'Resolution';

  @override
  String get resolution_filter_four_k => '4K';

  @override
  String get resolution_filter_full_hd => 'FHD';

  @override
  String get resolution_filter_standard_hd => 'HD';

  @override
  String get resolution_filter_standard => 'SD';

  @override
  String get resolution_144p => '144p';

  @override
  String get resolution_240p => '240p';

  @override
  String get resolution_360p => '360p';

  @override
  String get resolution_480p => '480p';

  @override
  String get resolution_540p => '540p';

  @override
  String get resolution_720p => '720p';

  @override
  String get resolution_1080p => '1080p';

  @override
  String get resolution_1440p => '1440p';

  @override
  String get resolution_1920p => '1920p';

  @override
  String get resolution_2160p => '4K (2160p)';

  @override
  String get resolution_4320p => '8K (4320p)';

  @override
  String get images_orientation_title => 'Orientation';

  @override
  String get common_or => 'OR';

  @override
  String get scrape_from_url => 'Scrape from URL';

  @override
  String get scenes_phash_started => 'pHash generation started';

  @override
  String scenes_phash_failed(Object error) {
    return 'Failed to generate phash: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'Failed to update studio: $error';
  }

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_customize => 'Customize StashFlow';

  @override
  String get settings_customize_subtitle =>
      'Tune playback, appearance, layout, and support tools from one place.';

  @override
  String get settings_core_section => 'Core settings';

  @override
  String get settings_core_subtitle => 'Most-used configuration pages';

  @override
  String get settings_server => 'Server';

  @override
  String get settings_server_subtitle => 'Connection and API configuration';

  @override
  String get settings_playback => 'Playback';

  @override
  String get settings_playback_subtitle => 'Player behavior and interactions';

  @override
  String get settings_keyboard => 'Keyboard';

  @override
  String get settings_keyboard_subtitle => 'Customizable shortcuts and hotkeys';

  @override
  String get settings_keyboard_title => 'Keyboard Shortcuts';

  @override
  String get settings_keyboard_reset_defaults => 'Reset to Defaults';

  @override
  String get settings_keyboard_not_bound => 'Not bound';

  @override
  String get settings_keyboard_volume_up => 'Volume Up';

  @override
  String get settings_keyboard_volume_down => 'Volume Down';

  @override
  String get settings_keyboard_toggle_mute => 'Toggle Mute';

  @override
  String get settings_keyboard_toggle_fullscreen => 'Toggle Fullscreen';

  @override
  String get settings_keyboard_next_scene => 'Next Scene';

  @override
  String get settings_keyboard_prev_scene => 'Previous Scene';

  @override
  String get settings_keyboard_increase_speed => 'Increase Playback Speed';

  @override
  String get settings_keyboard_decrease_speed => 'Decrease Playback Speed';

  @override
  String get settings_keyboard_reset_speed => 'Reset Playback Speed';

  @override
  String get settings_keyboard_close_player => 'Close Player';

  @override
  String get settings_keyboard_next_image => 'Next Image';

  @override
  String get settings_keyboard_prev_image => 'Previous Image';

  @override
  String get settings_keyboard_go_back => 'Go Back';

  @override
  String get settings_keyboard_play_pause_desc =>
      'Toggle between playing and pausing video';

  @override
  String get settings_keyboard_seek_forward_5_desc =>
      'Jump forward by 5 seconds';

  @override
  String get settings_keyboard_seek_backward_5_desc =>
      'Jump backward by 5 seconds';

  @override
  String get settings_keyboard_seek_forward_10_desc =>
      'Jump forward by 10 seconds';

  @override
  String get settings_keyboard_seek_backward_10_desc =>
      'Jump backward by 10 seconds';

  @override
  String get settings_keyboard_global_section => 'Global Navigation';

  @override
  String get settings_keyboard_video_section => 'Video Player';

  @override
  String get settings_keyboard_image_section => 'Image Viewer';

  @override
  String get settings_keyboard_next_tab => 'Next Tab';

  @override
  String get settings_keyboard_previous_tab => 'Previous Tab';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'Tab $number';
  }

  @override
  String get settings_keyboard_first_image => 'First Image';

  @override
  String get settings_keyboard_last_image => 'Last Image';

  @override
  String get settings_keyboard_close_image => 'Close Image Viewer';

  @override
  String get settings_keyboard_unbind => 'Unbind shortcut';

  @override
  String get settings_keyboard_reset_confirm_title =>
      'Reset keyboard shortcuts?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'All custom keyboard shortcuts will be replaced with the defaults.';

  @override
  String get settings_keyboard_reserved =>
      'This shortcut is reserved by the browser or operating system.';

  @override
  String get settings_keyboard_tab_reserved =>
      'Tab is reserved for keyboard focus navigation.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return 'Shortcut moved from $action.';
  }

  @override
  String get settings_appearance => 'Appearance';

  @override
  String get settings_appearance_subtitle => 'Theme and colors';

  @override
  String get settings_interface => 'Interface';

  @override
  String get settings_interface_subtitle => 'Navigation and layout defaults';

  @override
  String get settings_support => 'Support';

  @override
  String get settings_support_subtitle => 'Diagnostics and about';

  @override
  String get settings_develop => 'Develop';

  @override
  String get settings_develop_subtitle => 'Advanced tools and overrides';

  @override
  String get settings_appearance_title => 'Appearance Settings';

  @override
  String get settings_appearance_theme_mode => 'Theme Mode';

  @override
  String get settings_appearance_theme_mode_subtitle =>
      'Choose how the app follows brightness changes';

  @override
  String get settings_appearance_theme_system => 'System';

  @override
  String get settings_appearance_theme_light => 'Light';

  @override
  String get settings_appearance_theme_dark => 'Dark';

  @override
  String get settings_appearance_primary_color => 'Primary Color';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Pick a seed color for the Material 3 palette';

  @override
  String get settings_appearance_advanced_theming => 'Advanced Theming';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      'Optimizations for specific screen types';

  @override
  String get settings_appearance_true_black => 'True Black (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'Use pure black backgrounds in dark mode to save battery on OLED screens';

  @override
  String get settings_appearance_custom_hex => 'Custom Hex Color';

  @override
  String get settings_appearance_color_hue => 'Hue';

  @override
  String get settings_appearance_color_saturation => 'Saturation';

  @override
  String get settings_appearance_color_brightness => 'Brightness';

  @override
  String get settings_appearance_custom_hex_helper =>
      'Enter 6-digit RGB or 8-digit ARGB hex';

  @override
  String get settings_appearance_font_family => 'Font';

  @override
  String get settings_appearance_font_family_subtitle =>
      'Choose the app font family';

  @override
  String get settings_appearance_font_system => 'System default';

  @override
  String get settings_appearance_font_serif => 'Serif';

  @override
  String get settings_appearance_font_monospace => 'Monospace';

  @override
  String get settings_appearance_font_manrope => 'Manrope';

  @override
  String get settings_appearance_font_outfit => 'Outfit';

  @override
  String get settings_appearance_font_space_grotesk => 'Space Grotesk';

  @override
  String get settings_appearance_font_inter => 'Inter';

  @override
  String get settings_appearance_font_lora => 'Lora';

  @override
  String get settings_appearance_font_jetbrains_mono => 'JetBrains Mono';

  @override
  String get settings_appearance_font_size => 'Global UI Scale';

  @override
  String get settings_appearance_font_size_subtitle =>
      'Scale typography and spacing proportionally';

  @override
  String get settings_interface_title => 'Interface Settings';

  @override
  String get settings_interface_language => 'Language';

  @override
  String get settings_interface_language_subtitle =>
      'Overwrite the default system language';

  @override
  String get settings_interface_app_language => 'App Language';

  @override
  String get settings_interface_navigation => 'Navigation';

  @override
  String get settings_interface_navigation_subtitle =>
      'Visibility of global navigation shortcuts';

  @override
  String get settings_interface_show_random => 'Show random navigation buttons';

  @override
  String get settings_interface_show_random_subtitle =>
      'Show or hide the floating random-navigation buttons on list and details pages';

  @override
  String get settings_interface_auto_hide_app_bar =>
      'Hide top app bar while scrolling';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      'Hide when scrolling down and show again when scrolling up.';

  @override
  String get settings_interface_show_scene_metadata_section =>
      'Show scene metadata section';

  @override
  String get settings_interface_hide_scene_metadata =>
      'Hide scene metadata by default';

  @override
  String get settings_interface_show_scene_progress =>
      'Show scene playback progress';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'Show the saved playback position below scene thumbnails.';

  @override
  String get scene_playback_progress => 'Playback progress';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      'Show technical scene metadata only when requested.';

  @override
  String get settings_interface_random_scene_filter =>
      'Respect active filters for random scene';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      'When enabled, random scene navigation uses the current scene filters.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      'Gravity-controlled orientation (main pages)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'Allow main pages to rotate using the device sensor. Fullscreen video playback follows its own orientation settings.';

  @override
  String get settings_interface_show_edit => 'Show Edit Button';

  @override
  String get settings_interface_show_edit_subtitle =>
      'Enable or disable the edit button on the scene details page';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'Use actual scene video in miniplayer';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      'Show the live scene video surface instead of the scene screenshot when playback is active.';

  @override
  String get details_show_metadata => 'Show metadata';

  @override
  String get settings_interface_entity_image_filtering =>
      'Entity image filtering';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'Choose whether entity image pages match image metadata or related galleries.';

  @override
  String get settings_interface_entity_image_filtering_direct =>
      'Direct entity';

  @override
  String get settings_interface_entity_image_filtering_galleries =>
      'Related galleries';

  @override
  String get settings_interface_customize_tabs => 'Customize Tabs';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'Reorder or hide navigation menu items';

  @override
  String get settings_interface_detail_strips => 'Arrange Details Pages';

  @override
  String get settings_interface_detail_strips_subtitle =>
      'Reorder the horizontal rows on each details page';

  @override
  String get settings_interface_scenes_layout => 'Scenes Layout';

  @override
  String get settings_interface_scenes_layout_subtitle =>
      'Default browsing mode for scenes';

  @override
  String get settings_interface_galleries_layout => 'Galleries Layout';

  @override
  String get settings_interface_galleries_layout_subtitle =>
      'Default browsing mode for galleries';

  @override
  String get settings_interface_max_performer_avatars =>
      'Max Performer Avatars';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'Maximum number of performer avatars to show in the scene card.';

  @override
  String get settings_interface_show_performer_avatars =>
      'Show Performer Avatars';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'Display performer icons on scene cards across all platforms.';

  @override
  String get settings_interface_performer_avatar_size =>
      'Performer Avatar Size';

  @override
  String get settings_interface_layout_default => 'Default Layout';

  @override
  String get settings_interface_layout_default_desc =>
      'Choose the default layout for the page';

  @override
  String get settings_interface_layout_grid => 'Grid';

  @override
  String get settings_interface_layout_tiktok => 'Feed';

  @override
  String get settings_interface_scene_details_layout => 'Scene Details Layout';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      'Layout of scene pages when there is room for two columns. The theater mode button in the player also changes this.';

  @override
  String get settings_interface_scene_details_two_columns => 'Two columns';

  @override
  String get scene_view_mode_prompt_title => 'Choose a scene view';

  @override
  String get scene_view_mode_prompt_grid_desc => 'Scenes in a two-column grid.';

  @override
  String get scene_view_mode_prompt_feed_desc =>
      'One scene at a time in an endless, swipeable feed.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'You can change this later in Settings › Interface Settings.';

  @override
  String get onboarding_got_it => 'Got it';

  @override
  String get onboarding_gallery_images_title => 'Browsing images';

  @override
  String get onboarding_gallery_images_button =>
      'Use the image button in the action bar at the bottom of Galleries to see every image in one list.';

  @override
  String get onboarding_gallery_images_button_tv =>
      'Select the image button in the toolbar at the top of Galleries to see every image in one list.';

  @override
  String get onboarding_gallery_images_details =>
      'Performer, studio, and tag pages show a row of their images too. Choose View all to see the rest.';

  @override
  String get onboarding_gallery_images_tabs =>
      'Prefer images to galleries? Show the Images tab in Settings › Interface › Customize Tabs.';

  @override
  String get onboarding_grid_title => 'Browsing scenes';

  @override
  String get onboarding_grid_long_press =>
      'Long press a scene card to see its details and actions.';

  @override
  String get onboarding_feed_title => 'Using the feed';

  @override
  String get onboarding_feed_long_press =>
      'Long press the video to fast-forward. Slide up while holding to go even faster.';

  @override
  String get onboarding_feed_title_tap =>
      'Tap the title to hide the controls. Tap the video to bring them back.';

  @override
  String get onboarding_feed_chevron =>
      'Tap the up arrow to show more actions.';

  @override
  String get onboarding_details_title => 'Watching a scene';

  @override
  String get onboarding_details_swipe_title =>
      'Swipe the title left or right to go to the previous or next scene.';

  @override
  String get onboarding_image_title => 'Choose a swipe direction';

  @override
  String get settings_develop_reset_onboarding => 'Reset First-Run Tips';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      'Show the one-time tips and choices again.';

  @override
  String get settings_develop_reset_onboarding_done =>
      'First-run tips will show again.';

  @override
  String get settings_interface_grid_columns => 'Grid Columns';

  @override
  String get settings_interface_image_viewer => 'Image Viewer';

  @override
  String get settings_interface_image_viewer_subtitle =>
      'Configure fullscreen image browsing behavior';

  @override
  String get settings_interface_swipe_direction => 'Fullscreen Swipe Direction';

  @override
  String get settings_interface_swipe_direction_desc =>
      'Choose how images advance in fullscreen mode';

  @override
  String get settings_interface_swipe_vertical => 'Vertical';

  @override
  String get settings_interface_swipe_horizontal => 'Horizontal';

  @override
  String get settings_interface_waterfall_columns => 'Waterfall Grid Columns';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'Media and gallery defaults for performers';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'Media and gallery defaults for studios';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'Media and gallery defaults for tags';

  @override
  String get settings_server_title => 'Server Settings';

  @override
  String get settings_server_status => 'Connection Status';

  @override
  String get settings_server_status_subtitle =>
      'Live connectivity against the configured server';

  @override
  String get settings_server_details => 'Server Details';

  @override
  String get settings_server_details_subtitle =>
      'Configure endpoint and authentication method';

  @override
  String get settings_server_url => 'Stash URL';

  @override
  String get settings_server_url_helper =>
      'Enter the URL of your Stash server. If configured with a custom path, include it here.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'Login failed';

  @override
  String get settings_server_auth_method => 'Authentication Method';

  @override
  String get settings_server_allow_self_signed =>
      'Allow self-signed HTTPS certificates';

  @override
  String get settings_server_auth_apikey => 'API Key';

  @override
  String get settings_server_auth_password => 'Username and password';

  @override
  String get settings_server_auth_password_desc =>
      'Recommended: use your Stash username and password.';

  @override
  String get settings_server_auth_apikey_desc =>
      'Use API key for static-token authentication.';

  @override
  String get settings_server_username => 'Username';

  @override
  String get settings_server_password => 'Password';

  @override
  String get settings_server_login_test => 'Login & Test';

  @override
  String get settings_server_test => 'Test Connection';

  @override
  String get settings_server_logout => 'Logout';

  @override
  String get settings_server_clear => 'Clear Settings';

  @override
  String settings_server_connected(String version) {
    return 'Connected (Stash $version)';
  }

  @override
  String get settings_server_checking => 'Checking connection...';

  @override
  String settings_server_failed(String error) {
    return 'Failed: $error';
  }

  @override
  String get settings_server_invalid_url => 'Invalid server URL';

  @override
  String get settings_server_resolve_error =>
      'Could not resolve server URL. Check host, port, and credentials.';

  @override
  String get settings_server_logout_confirm =>
      'Logged out and cookies cleared.';

  @override
  String get settings_server_profile_add => 'Add Profile';

  @override
  String get settings_server_profile_edit => 'Edit Profile';

  @override
  String get settings_server_profile_name => 'Profile Name';

  @override
  String get settings_server_profile_delete => 'Delete Profile';

  @override
  String get settings_server_profile_delete_confirm =>
      'Are you sure you want to delete this profile? This action cannot be undone.';

  @override
  String get settings_server_profile_active => 'Active';

  @override
  String get settings_server_timeout => 'Request timeout';

  @override
  String get settings_server_timeout_subtitle =>
      'How long to wait for the server to answer. Raise it if pages fail to load on a slow server.';

  @override
  String get settings_server_redirect_check => 'Check video redirects';

  @override
  String get settings_server_redirect_check_subtitle =>
      'Before a video opens, check if its address leads to another site, so your sign-in isn\'t sent there. Turn off to start videos faster, but only if you trust where your server redirects.';

  @override
  String get settings_server_profile_empty => 'No server profiles configured';

  @override
  String get settings_server_profiles => 'Server Profiles';

  @override
  String get settings_server_profiles_subtitle =>
      'Manage multiple Stash server connections';

  @override
  String get settings_server_auth_status_logging_in =>
      'Authentication status: logging in...';

  @override
  String get settings_server_auth_status_logged_in =>
      'Authentication status: logged in';

  @override
  String get settings_server_auth_status_logged_out =>
      'Authentication status: logged out';

  @override
  String get settings_playback_title => 'Playback Settings';

  @override
  String get settings_playback_behavior => 'Playback behavior';

  @override
  String get settings_playback_behavior_subtitle =>
      'Default playback and background handling';

  @override
  String get settings_playback_feed_random => 'Start feed at a random position';

  @override
  String get settings_playback_feed_random_subtitle =>
      'When playing scenes in Feed mode, start from a random position between 0% and 90% of the video length';

  @override
  String get settings_playback_resume_position =>
      'Resume from last playing position';

  @override
  String get settings_playback_resume_position_subtitle =>
      'When opening a video, automatically resume from where you left off';

  @override
  String get settings_playback_controls_auto_hide =>
      'Player controls auto-hide delay';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      'How long controls stay visible while a video plays.';

  @override
  String get settings_playback_timeout => 'Stream timeout';

  @override
  String get settings_playback_timeout_subtitle =>
      'How long to wait for the server to send video data. Raise it if videos fail to start on a slow server. Applies to the next video opened.';

  @override
  String get settings_playback_swipe_seek => 'Swipe seek sensitivity';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      'How far a swipe or drag across the video seeks. Higher values jump further.';

  @override
  String get settings_playback_end_behavior => 'End-of-playback behavior';

  @override
  String get settings_playback_end_behavior_subtitle =>
      'What to do when current playback ends';

  @override
  String get settings_playback_end_behavior_stop => 'Stop';

  @override
  String get settings_playback_end_behavior_loop => 'Loop current scene';

  @override
  String get settings_playback_end_behavior_next => 'Play next scene';

  @override
  String get settings_playback_autoplay => 'Autoplay Next Scene';

  @override
  String get settings_playback_autoplay_subtitle =>
      'Automatically play the next scene when current playback ends';

  @override
  String get settings_playback_background => 'Background Playback';

  @override
  String get settings_playback_background_subtitle =>
      'Keep video audio playing when the app is in the background';

  @override
  String get settings_playback_audio_focus =>
      'Pause when other apps play media';

  @override
  String get settings_playback_audio_focus_subtitle =>
      'Pause StashFlow when another app takes audio focus. Turn off to allow simultaneous playback.';

  @override
  String get settings_playback_system_controls => 'System media controls';

  @override
  String get settings_playback_system_controls_subtitle =>
      'Show playback in the notification shade and lock screen, and accept headset buttons. Turning this off may let Android stop background playback.';

  @override
  String get settings_playback_auto_pip => 'Picture-in-picture on leave';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'When you leave StashFlow while a scene is playing, keep watching it in a picture-in-picture window. Returning restores the page you were on.';

  @override
  String get settings_playback_subtitles => 'Subtitle settings';

  @override
  String get settings_playback_subtitles_subtitle =>
      'Automatic loading and appearance';

  @override
  String get settings_playback_subtitle_lang => 'Default Subtitle Language';

  @override
  String get player_stream_resolution => 'Resolution';

  @override
  String get player_stream_original => 'Original';

  @override
  String get player_stream_source => 'Stream source';

  @override
  String get player_stream_direct => 'Direct';

  @override
  String get settings_playback_stream_source => 'Default Stream Source';

  @override
  String get settings_playback_stream_source_subtitle =>
      'Used when playback starts; falls back to Direct';

  @override
  String get settings_playback_stream_resolution => 'Default Resolution';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'For transcoded sources; uses the next lower resolution when unavailable';

  @override
  String get settings_playback_subtitle_lang_subtitle =>
      'Auto-load if available';

  @override
  String get settings_playback_subtitle_size => 'Subtitle Font Size';

  @override
  String get settings_playback_subtitle_pos => 'Subtitle Vertical Position';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '$percent% from bottom';
  }

  @override
  String get settings_playback_subtitle_align => 'Subtitle Text Alignment';

  @override
  String get settings_playback_subtitle_align_subtitle =>
      'Alignment for multiline subtitles';

  @override
  String get settings_playback_seek_double_tap =>
      'Double-tap left/right to seek 10s';

  @override
  String get settings_playback_seek_drag => 'Drag the timeline to seek';

  @override
  String get settings_playback_gravity_orientation =>
      'Gravity-controlled orientation';

  @override
  String get settings_playback_open_fullscreen => 'Open scenes in fullscreen';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      'Open selected and random scenes in fullscreen. Player next and previous keep the current view.';

  @override
  String get settings_playback_controls_layout => 'Player controls';

  @override
  String get settings_playback_controls_layout_subtitle =>
      'Choose which player buttons appear, their order, and where they sit';

  @override
  String get settings_playback_controls_inline => 'Inline';

  @override
  String get settings_playback_controls_fullscreen => 'Fullscreen';

  @override
  String get settings_playback_controls_bottom => 'Bottom row';

  @override
  String get settings_playback_controls_top_right => 'Top right';

  @override
  String get player_control_playlist => 'Playlist';

  @override
  String get player_control_theater => 'Theater mode';

  @override
  String get scene_details_pull_fullscreen => 'Pull for fullscreen';

  @override
  String get scene_details_release_fullscreen => 'Release for fullscreen';

  @override
  String get player_control_volume => 'Volume';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'Allow rotating between matching orientations using the device sensor (e.g. flipping landscape left/right).';

  @override
  String get settings_playback_subtitle_lang_none_disabled => 'None (Disabled)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one =>
      'Auto (if only one)';

  @override
  String get settings_playback_subtitle_lang_english => 'English';

  @override
  String get settings_playback_subtitle_lang_chinese => 'Chinese';

  @override
  String get settings_playback_subtitle_lang_german => 'German';

  @override
  String get settings_playback_subtitle_lang_french => 'French';

  @override
  String get settings_playback_subtitle_lang_spanish => 'Spanish';

  @override
  String get settings_playback_subtitle_lang_italian => 'Italian';

  @override
  String get settings_playback_subtitle_lang_japanese => 'Japanese';

  @override
  String get settings_playback_subtitle_lang_korean => 'Korean';

  @override
  String get settings_playback_subtitle_align_left => 'Left';

  @override
  String get settings_playback_subtitle_align_center => 'Center';

  @override
  String get settings_playback_subtitle_align_right => 'Right';

  @override
  String get settings_support_title => 'Support';

  @override
  String get settings_support_diagnostics => 'Diagnostics and project info';

  @override
  String get settings_support_diagnostics_subtitle =>
      'Open runtime logs or jump to the repository when you need help.';

  @override
  String get settings_support_update_available => 'Update Available';

  @override
  String get settings_support_update_available_subtitle =>
      'A newer version is available on GitHub';

  @override
  String settings_support_update_to(String version) {
    return 'Update to $version';
  }

  @override
  String get settings_support_update_to_subtitle =>
      'New features and improvements are waiting for you.';

  @override
  String get settings_support_update_channel => 'Update channel';

  @override
  String get settings_support_update_channel_subtitle =>
      'Which releases the built-in update check follows';

  @override
  String get settings_support_update_channel_stable => 'Stable';

  @override
  String get settings_support_update_channel_nightly => 'Nightly';

  @override
  String get settings_develop_force_update_dialog =>
      'Always show update dialog at startup';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      'Show the update dialog on every launch, even when up to date';

  @override
  String get settings_support_about => 'About';

  @override
  String get settings_support_about_subtitle =>
      'Project and source information';

  @override
  String get settings_support_version => 'Version';

  @override
  String get settings_support_version_loading => 'Loading version info...';

  @override
  String get settings_support_version_unavailable => 'Version info unavailable';

  @override
  String get settings_support_github => 'GitHub Repository';

  @override
  String get settings_support_github_subtitle => 'View source code';

  @override
  String get settings_support_github_error => 'Could not open GitHub link';

  @override
  String get settings_support_issues => 'Report an Issue';

  @override
  String get settings_support_issues_subtitle =>
      'Help improve StashFlow by reporting bugs';

  @override
  String get settings_develop_title => 'Develop';

  @override
  String get settings_develop_enable_logging => 'Enable Debug Logging';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'Record app logs for troubleshooting';

  @override
  String get settings_develop_save_error_logs =>
      'Auto-Save Log on Server Errors';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      'Save the log leading up to each error in secure storage, keeping the newest 20. Requires debug logging.';

  @override
  String get settings_develop_clear_error_logs =>
      'Clear Saved Server Error Logs';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      'Delete every saved log from secure storage.';

  @override
  String get settings_develop_clear_error_logs_done => 'Saved logs cleared.';

  @override
  String get settings_develop_clear_error_logs_failed =>
      'Could not clear the saved logs.';

  @override
  String get settings_develop_error_log_lines =>
      'Lines to save before the error';

  @override
  String get settings_develop_saved_error_logs => 'Saved server error logs';

  @override
  String get settings_develop_no_saved_error_logs =>
      'No saved server error logs.';

  @override
  String get settings_develop_saved_error_logs_failed =>
      'Could not read the saved logs.';

  @override
  String get settings_develop_diagnostics => 'Diagnostic Tools';

  @override
  String get settings_develop_diagnostics_subtitle =>
      'Troubleshooting and performance';

  @override
  String get settings_develop_video_debug => 'Show Video Debug Info';

  @override
  String get settings_develop_video_debug_subtitle =>
      'Display technical playback details as an overlay on the video player.';

  @override
  String get settings_develop_log_viewer => 'Debug Log Viewer';

  @override
  String get settings_develop_log_viewer_subtitle =>
      'Open a live view of in-app logs.';

  @override
  String get settings_develop_logs_copied => 'Logs copied to clipboard';

  @override
  String get settings_develop_no_logs =>
      'No logs yet. Interact with the app to capture logs.';

  @override
  String get settings_server_auth_basic => 'Basic Auth';

  @override
  String get settings_server_auth_bearer => 'Bearer Token';

  @override
  String get settings_server_auth_basic_desc =>
      'Sends \'Authorization: Basic <base64(user:pass)>\' header.';

  @override
  String get settings_server_auth_bearer_desc =>
      'Sends \'Authorization: Bearer <token>\' header.';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_resolution => 'Resolution';

  @override
  String get common_orientation => 'Orientation';

  @override
  String get common_landscape => 'Landscape';

  @override
  String get common_portrait => 'Portrait';

  @override
  String get common_square => 'Square';

  @override
  String get performers_filter_saved => 'Filter preferences saved as default';

  @override
  String get images_title => 'Images';

  @override
  String get images_filter_title => 'Filter Images';

  @override
  String get images_filter_saved => 'Filter preferences saved as default';

  @override
  String get images_sort_title => 'Sort Images';

  @override
  String get images_sort_saved => 'Sort preferences saved as default';

  @override
  String get image_rating_updated => 'Image rating updated.';

  @override
  String get gallery_rating_updated => 'Gallery rating updated.';

  @override
  String get common_image => 'Image';

  @override
  String get common_gallery => 'Gallery';

  @override
  String get images_gallery_rating_unavailable =>
      'Gallery rating is only available when browsing a gallery.';

  @override
  String images_rating(String rating) {
    return 'Rating: $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'Filtered by Gallery';

  @override
  String get images_slideshow_need_two =>
      'Need at least 2 images for slideshow.';

  @override
  String get images_slideshow_start_title => 'Start Slideshow';

  @override
  String images_slideshow_interval(num seconds) {
    return 'Interval: ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'Transition: ${ms}ms';
  }

  @override
  String get common_forward => 'Forward';

  @override
  String get common_backward => 'Backward';

  @override
  String get images_slideshow_loop_title => 'Loop slideshow';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_start => 'Start';

  @override
  String get common_done => 'Done';

  @override
  String get settings_keybind_assign_shortcut => 'Assign Shortcut';

  @override
  String get settings_keybind_press_any => 'Press any key combination...';

  @override
  String get scenes_select_tags => 'Select Tags';

  @override
  String get scenes_no_scrapers => 'No scrapers available';

  @override
  String get scenes_select_scraper => 'Select Scraper';

  @override
  String get scenes_no_results_found => 'No results found';

  @override
  String get scenes_select_result => 'Select Result';

  @override
  String scenes_scrape_failed(String error) {
    return 'Scrape failed: $error';
  }

  @override
  String get scenes_updated_successfully => 'Scene updated successfully';

  @override
  String scenes_update_failed(String error) {
    return 'Failed to update scene: $error';
  }

  @override
  String get scenes_edit_title => 'Edit Scene';

  @override
  String get scenes_field_studio => 'Studio';

  @override
  String get scenes_field_tags => 'Tags';

  @override
  String get scenes_field_urls => 'URLs';

  @override
  String get scenes_edit_performer => 'Edit Performer';

  @override
  String get scenes_edit_studio => 'Edit Studio';

  @override
  String get common_no_title => 'No title';

  @override
  String get scenes_select_studio => 'Select Studio';

  @override
  String get scenes_select_performers => 'Select Performers';

  @override
  String get scenes_unmatched_scraped_tags => 'Unmatched Scraped Tags';

  @override
  String get scenes_unmatched_scraped_performers =>
      'Unmatched Scraped Performers';

  @override
  String get scenes_no_matching_performer_found =>
      'No matching performer found in library';

  @override
  String get common_unknown => 'Unknown';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'Studio ID: $id';
  }

  @override
  String get tags_search_placeholder => 'Search tags...';

  @override
  String get scenes_duration_short => '< 5m';

  @override
  String get scenes_duration_medium => '5-20m';

  @override
  String get scenes_duration_long => '> 20m';

  @override
  String get details_scene_fingerprint_query => 'Query by Fingerprint';

  @override
  String get scenes_available_scrapers => 'Available Scrapers';

  @override
  String get scrape_results_existing => 'Existing';

  @override
  String get scrape_results_scraped => 'Scraped';

  @override
  String get stats_refresh_statistics => 'Refresh Statistics';

  @override
  String get stats_library_stats => 'Library Stats';

  @override
  String get stats_stash_glance => 'Your Stash at a glance';

  @override
  String get stats_content => 'Content';

  @override
  String get stats_organization => 'Organization';

  @override
  String get stats_activity => 'Activity';

  @override
  String get stats_scenes => 'Scenes';

  @override
  String get stats_galleries => 'Galleries';

  @override
  String get stats_performers => 'Performers';

  @override
  String get stats_studios => 'Studios';

  @override
  String get stats_groups => 'Groups';

  @override
  String get stats_tags => 'Tags';

  @override
  String get stats_total_plays => 'Total Plays';

  @override
  String stats_unique_items(int count) {
    return '$count unique items';
  }

  @override
  String get stats_total_o_count => 'Total O-Count';

  @override
  String get cast_airplay_pairing => 'AirPlay Pairing';

  @override
  String get cast_enter_pin => 'Enter the 4-digit PIN shown on your TV';

  @override
  String get cast_pair => 'Pair';

  @override
  String cast_connecting_to(String deviceName) {
    return 'Connecting to $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return 'Casting to $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'Pairing failed: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'Failed to cast: $error';
  }

  @override
  String get cast_searching => 'Searching for devices...';

  @override
  String get cast_cast_to_device => 'Cast to Device';

  @override
  String get settings_storage_images => 'Images';

  @override
  String get settings_storage_videos => 'Videos';

  @override
  String get settings_storage_database => 'Database';

  @override
  String get settings_storage_clearing_image => 'Clearing image cache...';

  @override
  String get settings_storage_clearing_video => 'Clearing video cache...';

  @override
  String get settings_storage_clearing_database => 'Clearing database cache...';

  @override
  String get settings_storage_cleared_image => 'Image cache cleared';

  @override
  String get settings_storage_cleared_video => 'Video cache cleared';

  @override
  String get settings_storage_cleared_database => 'Database cache cleared';

  @override
  String get settings_storage_clear => 'Clear';

  @override
  String get settings_storage_error_loading => 'Error loading sizes';

  @override
  String settings_storage_mb(num value) {
    return '$value MB';
  }

  @override
  String settings_storage_gb(num value) {
    return '$value GB';
  }

  @override
  String get settings_storage_100_mb => '100 MB';

  @override
  String get settings_storage_500_mb => '500 MB';

  @override
  String get settings_storage_1_gb => '1 GB';

  @override
  String get settings_storage_2_gb => '2 GB';

  @override
  String get settings_storage_unlimited => 'Unlimited';

  @override
  String get settings_storage_limits => 'Limits';

  @override
  String get settings_storage_limits_subtitle => 'Set maximum cache sizes';

  @override
  String get settings_storage_max_image_cache => 'Max Image Cache (MB)';

  @override
  String get settings_storage_max_video_cache => 'Max Video Cache (MB)';

  @override
  String get settings_storage => 'Storage & Cache';

  @override
  String get settings_storage_usage => 'Storage Usage';

  @override
  String get settings_storage_usage_subtitle => 'Current space used by caches';

  @override
  String get settings_storage_subtitle =>
      'Manage local caches and storage limits';

  @override
  String get performers_field_name => 'Name';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => 'Details';

  @override
  String get performers_field_birth_year => 'Birth Year';

  @override
  String get performers_field_age => 'Age';

  @override
  String get performers_field_death_year => 'Death Year';

  @override
  String get performers_field_scene_count => 'Scene Count';

  @override
  String get performers_field_image_count => 'Image Count';

  @override
  String get performers_field_gallery_count => 'Gallery Count';

  @override
  String get performers_field_play_count => 'Play Count';

  @override
  String get performers_field_o_counter => 'O-Count';

  @override
  String get performers_field_tag_count => 'Tag Count';

  @override
  String get performers_field_created_at => 'Created At';

  @override
  String get performers_field_updated_at => 'Updated At';

  @override
  String get galleries_field_title => 'Title';

  @override
  String get galleries_field_details => 'Details';

  @override
  String get galleries_field_date => 'Date';

  @override
  String get galleries_field_performer_age => 'Performer Age';

  @override
  String get galleries_field_performer_count => 'Performer Count';

  @override
  String get galleries_field_tag_count => 'Tag Count';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'Path';

  @override
  String get galleries_field_checksum => 'Checksum';

  @override
  String get galleries_field_image_count => 'Image Count';

  @override
  String get galleries_field_file_count => 'File Count';

  @override
  String get galleries_field_created_at => 'Created At';

  @override
  String get galleries_field_updated_at => 'Updated At';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'Title';

  @override
  String get images_field_details => 'Details';

  @override
  String get images_field_path => 'Path';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'File Count';

  @override
  String get images_field_o_counter => 'O-Count';

  @override
  String get studios_field_name => 'Name';

  @override
  String get studios_field_details => 'Details';

  @override
  String get studios_field_aliases => 'Aliases';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'Tag Count';

  @override
  String get studios_field_scene_count => 'Scene Count';

  @override
  String get studios_field_image_count => 'Image Count';

  @override
  String get studios_field_gallery_count => 'Gallery Count';

  @override
  String get studios_field_sub_studio_count => 'Sub-studio Count';

  @override
  String get studios_field_created_at => 'Created At';

  @override
  String get studios_field_updated_at => 'Updated At';

  @override
  String get scenes_field_performer_age => 'Performer Age';

  @override
  String get scenes_field_performer_count => 'Performer Count';

  @override
  String get scenes_field_tag_count => 'Tag Count';

  @override
  String get scenes_field_code => 'Code';

  @override
  String get scenes_field_details => 'Details';

  @override
  String get scenes_field_director => 'Director';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => 'Date';

  @override
  String get scenes_field_path => 'Path';

  @override
  String get scenes_field_captions => 'Captions';

  @override
  String get scenes_field_duration => 'Duration (seconds)';

  @override
  String get scenes_field_bitrate => 'Bitrate';

  @override
  String get scenes_field_video_codec => 'Video Codec';

  @override
  String get scenes_field_audio_codec => 'Audio Codec';

  @override
  String get scenes_field_framerate => 'Frame Rate';

  @override
  String get scenes_field_file_count => 'File Count';

  @override
  String get scenes_field_play_count => 'Play Count';

  @override
  String get scenes_field_play_duration => 'Play Duration';

  @override
  String get scenes_field_o_counter => 'O-Count';

  @override
  String get scenes_field_last_played_at => 'Last Played At';

  @override
  String get scenes_field_resume_time => 'Resume Time';

  @override
  String get scenes_field_interactive_speed => 'Interactive Speed';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID Count';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'Checksum';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => 'Created At';

  @override
  String get scenes_field_updated_at => 'Updated At';

  @override
  String get cast_stopped_resuming_locally => 'Cast stopped, resuming locally';

  @override
  String get cast_stop_casting => 'Stop Casting';

  @override
  String get cast_cast => 'Cast';

  @override
  String get common_add => 'Add';

  @override
  String get common_remove => 'Remove';

  @override
  String get common_clear => 'Clear';

  @override
  String get common_download => 'Download';

  @override
  String get common_star => 'Star';

  @override
  String get settings_interface_card_title_font_size => 'Card Title Font Size';

  @override
  String get common_hint_date => 'YYYY-MM-DD';

  @override
  String get common_hint_url => 'https://...';

  @override
  String get common_hint_hex => 'FF0F766E';

  @override
  String common_px(int value) {
    return '$value px';
  }

  @override
  String common_pt(int value) {
    return '$value pt';
  }

  @override
  String common_percent(int value) {
    return '$value%';
  }

  @override
  String get saving_video => 'Saving to gallery...';

  @override
  String get saved_to_album => 'Saved to StashFlow album';

  @override
  String gallery_error(String message) {
    return 'Gallery Error: $message';
  }

  @override
  String failed_to_save(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get saving_image => 'Saving image...';

  @override
  String common_select(String label) {
    return 'Select $label';
  }

  @override
  String common_saved_to(String path) {
    return 'Saved to $path';
  }

  @override
  String get recent_searches => 'Recent Searches';

  @override
  String get initializing_player => 'Initializing player...';

  @override
  String get sort_scenes => 'Sort Scenes';

  @override
  String get failed_to_load_tap_to_retry => 'Failed to load. Tap to retry.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      'Would you like to visit the release page to download it?';

  @override
  String get to_get_started_configure_stash_server =>
      'To get started, you need to configure your Stash server connection details.';

  @override
  String get loading => 'Loading';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => 'Performer Filters';

  @override
  String get update_download_install_prompt =>
      'Download and install it now, or open the release page for details.';

  @override
  String get update_download_and_install => 'Download & Install';

  @override
  String get update_downloading => 'Downloading update…';

  @override
  String update_downloading_progress(int percent) {
    return 'Downloading update… $percent%';
  }

  @override
  String get update_ready_to_install => 'The update is ready to install.';

  @override
  String get update_install => 'Install';

  @override
  String get update_install_permission_required =>
      'Allow StashFlow to install unknown apps, then return here to continue.';

  @override
  String get update_download_failed =>
      'The update could not be downloaded. Check your connection and try again.';

  @override
  String get update_install_failed =>
      'The system installer could not be opened.';

  @override
  String update_available(String version) {
    return 'A new version of StashFlow ($version) is available.';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'Failed to update favorite: $error';
  }

  @override
  String get scene_info_id => 'Scene ID';

  @override
  String get scene_info_original_file_path => 'Original File Path';

  @override
  String get scene_info_resume_time => 'Resume Time';

  @override
  String get scene_info_play_duration => 'Play Duration';

  @override
  String get scene_info_urls => 'URLs';

  @override
  String get scene_info_resolution => 'Resolution';

  @override
  String get scene_info_bitrate => 'Bitrate';

  @override
  String get scene_info_frame_rate => 'Frame Rate';

  @override
  String get scene_info_format => 'Format';

  @override
  String get scene_info_video_codec => 'Video Codec';

  @override
  String get scene_info_audio_codec => 'Audio Codec';

  @override
  String get scene_info_stream => 'Stream';

  @override
  String get scene_info_preview => 'Preview';

  @override
  String get scene_info_preview_unavailable => 'Preview video unavailable';

  @override
  String get scene_info_screenshot => 'Screenshot';

  @override
  String get scene_info_cover => 'Cover';

  @override
  String get scene_info_caption => 'Caption';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => 'Sprite';

  @override
  String get scene_info_technical => 'Technical';

  @override
  String scene_studio_id(String id) {
    return 'ID: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stars',
      one: '1 Star',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow failed to start';

  @override
  String get main_startup_failed_desc =>
      'A startup service failed before the app could finish initializing. Restart the app after checking diagnostics.';

  @override
  String common_searching_for(String query) {
    return 'Searching for: \"$query\"';
  }

  @override
  String get cast_device => 'Device';

  @override
  String get auth_enter_passcode => 'Enter your passcode to continue.';

  @override
  String get auth_unlock => 'Unlock';

  @override
  String get auth_incorrect_passcode => 'Incorrect passcode';

  @override
  String get auth_app_locked => 'App Locked';

  @override
  String get settings_security_passcode => 'Passcode';

  @override
  String get settings_security_passcode_configured => 'Configured';

  @override
  String get settings_security_passcode_not_configured => 'Not configured';

  @override
  String get settings_security_passcode_saved => 'Passcode saved';

  @override
  String get settings_security_passcode_removed => 'Passcode removed';

  @override
  String get settings_security_enable_app_lock => 'Enable app lock';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'Require passcode on app resume/launch.';

  @override
  String get settings_security_lock_on_launch => 'Lock on app launch';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'Ask for passcode immediately when app opens.';

  @override
  String get settings_security_biometric_unlock => 'Unlock with biometrics';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      'Use fingerprint or face unlock. Your passcode stays available as a fallback.';

  @override
  String get auth_use_biometrics => 'Use biometrics';

  @override
  String get auth_biometric_reason => 'Unlock StashFlow';

  @override
  String get settings_security_background_lock_timer => 'Background lock timer';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'How long the app can stay in background before locking.';

  @override
  String get settings_security_recents_preview => 'Recent apps preview';

  @override
  String get settings_security_recents_preview_subtitle =>
      'What Android shows for StashFlow on the recent apps screen.';

  @override
  String get settings_security_recents_hidden => 'Hidden';

  @override
  String get settings_security_recents_blurred => 'Blurred';

  @override
  String get settings_security_recents_normal => 'Normal';

  @override
  String get settings_security_set_passcode => 'Set passcode';

  @override
  String get settings_security_passcode_prompt => 'Passcode (4-8 digits)';

  @override
  String get settings_security_confirm_passcode => 'Confirm';

  @override
  String get settings_security_error_numeric =>
      'Use only digits, with length 4-8.';

  @override
  String get settings_security_error_mismatch => 'Passcodes do not match.';

  @override
  String get common_change => 'Change';

  @override
  String get common_set => 'Set';

  @override
  String get common_immediately => 'Immediately';

  @override
  String common_sec(int value) {
    return '$value sec';
  }

  @override
  String common_min(int value) {
    return '$value min';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => 'Security';

  @override
  String get settings_security_subtitle => 'App lock and passcode settings';

  @override
  String get settings_security_app_lock => 'App lock';

  @override
  String get settings_security_app_lock_subtitle =>
      'Protect access with a passcode after backgrounding.';

  @override
  String get common_saved_filters => 'Saved filters';

  @override
  String get tools => 'Tools';

  @override
  String get tools_section_subtitle =>
      'Maintenance and metadata workflows for scenes.';

  @override
  String get tools_scene_deduplication_subtitle =>
      'Find and manage duplicate scenes.';

  @override
  String get tools_scene_tagger_subtitle =>
      'Scrape current scene pages with Stash-box.';

  @override
  String get preset_deleted => 'Preset deleted';

  @override
  String get delete_preset => 'Delete Preset';

  @override
  String get common_delete => 'Delete';

  @override
  String get save_preset => 'Save Preset';

  @override
  String get no_saved_presets => 'No saved presets';

  @override
  String get scene_tagger => 'Scene Tagger';

  @override
  String get scene_tagger_current_page => 'Current page';

  @override
  String get scene_tagger_random_unorganized => 'Random unorganized';

  @override
  String get scene_tagger_hide_unmatched => 'Hide unmatched scenes';

  @override
  String scene_tagger_create_performers(String names) {
    return 'Create unmatched performers when applying: $names';
  }

  @override
  String get scene_tagger_status => 'Status';

  @override
  String get scene_tagger_no_match => 'No match found';

  @override
  String get scene_tool_scroll_for_more => 'Scroll for more settings';

  @override
  String get page_size => 'Page size';

  @override
  String get mode => 'Mode';

  @override
  String get sort => 'Sort';

  @override
  String get desc => 'Desc';

  @override
  String get asc => 'Asc';

  @override
  String get filter => 'Filter';

  @override
  String get load_preset => 'Load preset';

  @override
  String get preset => 'Preset';

  @override
  String get stash_box_scraper => 'Stash-box scraper';

  @override
  String get start_tagging => 'Start tagging';

  @override
  String get stop => 'Stop';

  @override
  String get open_scene => 'Open scene';

  @override
  String get skip => 'Skip';

  @override
  String get apply => 'Apply';

  @override
  String get selected => 'Selected';

  @override
  String get select => 'Select';

  @override
  String get preview => 'Preview';

  @override
  String get delete_scene => 'Delete scene';

  @override
  String get metadata_only => 'Metadata only';

  @override
  String get files => 'Files';

  @override
  String get scene_deleted => 'Scene deleted';

  @override
  String get delete_metadata => 'Delete metadata';

  @override
  String get delete_files => 'Delete files';

  @override
  String get scene_deduplication => 'Scene Deduplication';

  @override
  String get no_duplicates_found => 'No duplicates found.';

  @override
  String get search_accuracy => 'Search Accuracy';

  @override
  String get duration_difference => 'Duration Difference';

  @override
  String get only_select_matching_codecs => 'Only select matching codecs';

  @override
  String get select_scenes => 'Select scenes';

  @override
  String get all_but_largest_resolution => 'All but largest resolution';

  @override
  String get all_but_largest_file => 'All but largest file';

  @override
  String get all_but_oldest => 'All but oldest';

  @override
  String get all_but_youngest => 'All but youngest';

  @override
  String get select_none => 'Select none';

  @override
  String get merge => 'Merge';

  @override
  String get previous_page => 'Previous page';

  @override
  String get next_page => 'Next page';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'Page $page of $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return 'Result $index of $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return 'Delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get enter_preset_name => 'Enter preset name';

  @override
  String get delete_scene_confirm =>
      'Are you sure you want to delete this scene?';

  @override
  String delete_selected_count(int selectedCount) {
    return 'Delete selected ($selectedCount)';
  }

  @override
  String get saved_presets => 'Saved Presets';

  @override
  String get current_settings => 'Current Settings';

  @override
  String get available_presets => 'Available Presets';

  @override
  String get existing_names_are_overwritten => 'Existing names are overwritten';

  @override
  String get active_settings_saved_server =>
      'Current active settings will be saved to the server.';

  @override
  String failed_to_save_filter(String error) {
    return 'Failed to save filter: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'Failed to delete preset: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return 'Sort: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'Filters: $count';
  }

  @override
  String search_label(String query) {
    return 'Search: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'Failed to load presets: $error';
  }

  @override
  String saved_item(String item) {
    return 'Saved $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Unable to load stash-boxes: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return 'Delete $count scenes?';
  }

  @override
  String get delete_scenes_help =>
      'Choose whether to remove only Stash metadata or delete the scene files and generated supporting files too.';

  @override
  String deleted_n_scenes(int count) {
    return 'Deleted $count scenes';
  }

  @override
  String delete_failed_error(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get configuration => 'Configuration';

  @override
  String missing_phashes_for_scenes(int count) {
    return 'Missing phashes for $count scenes. Please run the phash generation task.';
  }

  @override
  String get merge_editing_not_wired =>
      'Merge editing is not wired in StashFlow yet.';

  @override
  String duplicate_sets_count(int count) {
    return '$count duplicate sets';
  }

  @override
  String duplicate_set_number(int number) {
    return 'Duplicate Set $number';
  }

  @override
  String resolution_dimensions(int width, int height) {
    return '${width}x$height';
  }

  @override
  String duration_seconds_format(String seconds) {
    return '${seconds}s';
  }

  @override
  String bitrate_bps(int bitrate) {
    return '$bitrate bps';
  }

  @override
  String o_count(int count) {
    return 'O $count';
  }

  @override
  String nTags(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tags',
      one: '1 tag',
      zero: 'no tags',
    );
    return '$_temp0';
  }

  @override
  String nGroups(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString groups',
      one: '1 group',
      zero: 'no groups',
    );
    return '$_temp0';
  }

  @override
  String nMarkers(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString markers',
      one: '1 marker',
      zero: 'no markers',
    );
    return '$_temp0';
  }

  @override
  String nGalleries(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString galleries',
      one: '1 gallery',
      zero: 'no galleries',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked checked • $matches matches';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '$count scenes on this page';
  }

  @override
  String get no_matched_scenes_yet => 'No matched scenes yet.';

  @override
  String get no_scenes_match_configuration =>
      'No scenes match this configuration.';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count checked';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => 'Long press for library stats';

  @override
  String get scene_details_marker_created => 'Marker created';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'Failed to create marker: $error';
  }

  @override
  String get scene_details_delete_marker_title => 'Delete marker';

  @override
  String scene_details_delete_marker_content(String title) {
    return 'Delete marker \"$title\"?';
  }

  @override
  String get scene_details_marker_deleted => 'Marker deleted';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'Failed to delete marker: $error';
  }

  @override
  String get scene_details_add_marker => 'Add marker';

  @override
  String get scene_details_create_marker => 'Create';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'Delete marker $title';
  }

  @override
  String get scenes_page_markers_tooltip => 'Markers';

  @override
  String get auto_marker_name => 'Marker name';

  @override
  String get auto_missing_field => 'Missing Field';

  @override
  String get filter_markers_title => 'Filter markers';

  @override
  String get marker_title => 'Marker';

  @override
  String get duration_title => 'Duration';

  @override
  String get scene_title => 'Scene';

  @override
  String get dates_title => 'Dates';

  @override
  String get created_at_title => 'Created At';

  @override
  String get updated_at_title => 'Updated At';

  @override
  String get scene_date_title => 'Scene Date';

  @override
  String get scene_created_at_title => 'Scene Created At';

  @override
  String get scene_updated_at_title => 'Scene Updated At';

  @override
  String get organized_title => 'Organized';

  @override
  String get interactive_title => 'Interactive';

  @override
  String get scraped_metadata_title => 'Scraped metadata';

  @override
  String get local_scene_title => 'Local scene';

  @override
  String get sort_markers_title => 'Sort markers';

  @override
  String get markers_title => 'Markers';

  @override
  String get sub_group_count_title => 'Sub-group Count';

  @override
  String get markers_browsing_mode_subtitle =>
      'Default browsing mode for markers';

  @override
  String get stats_subtitle_0_gb => '0.00 GB';

  @override
  String get stats_subtitle_0_unique_items => '0 unique items';

  @override
  String get markers_search_hint => 'Search markers';

  @override
  String get tags_title => 'Tags';

  @override
  String get scenes_title => 'Scenes';

  @override
  String get settings_config_backup_title => 'App configuration';

  @override
  String get settings_config_backup_subtitle =>
      'Save or replace user-facing settings and server profiles';

  @override
  String get settings_config_export => 'Save configuration';

  @override
  String get settings_config_import => 'Import configuration';

  @override
  String get settings_config_include_credentials =>
      'Include credentials unencrypted';

  @override
  String get settings_config_credentials_warning =>
      'Anyone with this file can read your server credentials and app lock passcode.';

  @override
  String get settings_config_exported => 'Configuration saved';

  @override
  String get settings_config_import_title => 'Replace app configuration?';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'This file contains $profileCount server profiles. Importing replaces all current user-facing settings and profiles.';
  }

  @override
  String get settings_config_import_confirm => 'Replace configuration';

  @override
  String get settings_config_imported =>
      'Configuration imported. Restart the app to apply every setting.';

  @override
  String get settings_config_invalid =>
      'The configuration file is invalid or unsupported.';

  @override
  String get settings_config_plaintext_label =>
      'Credentials are stored as readable text in the exported file.';

  @override
  String get scenes_field_production_date => 'Production Date';

  @override
  String get sort_o_count_all => 'O-Count (including subsidiaries)';

  @override
  String get sort_performers_count_all =>
      'Performer Count (including subsidiaries)';

  @override
  String get sort_scene_marker_count => 'Scene Marker Count';

  @override
  String get sort_sub_group_description => 'Sub-Group Description';

  @override
  String get sort_sub_group_order => 'Sub-Group Order';

  @override
  String get sort_scene_id => 'Scene ID';

  @override
  String get sort_scenes_updated_at => 'Scene Updated At';

  @override
  String get filter_ids => 'IDs (comma-separated)';

  @override
  String get filter_excluded_ids => 'Excluded IDs (comma-separated)';

  @override
  String get filter_depth => 'Hierarchy Depth';

  @override
  String get filter_distance => 'Distance';

  @override
  String get filter_endpoint => 'Endpoint';

  @override
  String get filter_custom_fields => 'Custom Fields';

  @override
  String get filter_field => 'Field';

  @override
  String get filter_values => 'Values (comma-separated)';

  @override
  String get filter_folder => 'Folder';

  @override
  String get filter_photographer => 'Photographer';

  @override
  String get settings_playback_mpv_title => 'Video decoding and output';

  @override
  String get settings_playback_mpv_subtitle =>
      'Applies to newly created players. Restart the app to update active videos and preloaded feed players.';

  @override
  String get settings_playback_mpv_vo => 'Video output (vo)';

  @override
  String get settings_playback_mpv_hwdec => 'Hardware decoding (hwdec)';

  @override
  String get settings_playback_mpv_default => 'Platform default';

  @override
  String get settings_playback_mpv_software => 'Software decoding (no)';

  @override
  String get settings_playback_mpv_auto => 'Automatic (auto)';

  @override
  String get settings_playback_mpv_auto_safe =>
      'Automatic, safe modes (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy =>
      'Automatic, copy-back (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU output (gpu)';

  @override
  String get settings_playback_mpv_libmpv => 'Embedded output (libmpv)';

  @override
  String get settings_playback_mpv_embed =>
      'Direct Android output (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Android hardware decoder (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android hardware decoder, copy-back (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Direct Android output selects mediacodec decoding and does not support mpv-rendered subtitles or video filters. Choosing another decoder restores the default output.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'GPU next output (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => 'Rendering and motion';

  @override
  String get settings_playback_mpv_interpolation =>
      'Frame interpolation (interpolation)';

  @override
  String get settings_playback_mpv_sync => 'Video synchronization (video-sync)';

  @override
  String get settings_playback_mpv_tscale => 'Interpolation filter (tscale)';

  @override
  String get settings_playback_mpv_scale => 'Upscaling filter (scale)';

  @override
  String get settings_playback_mpv_dscale => 'Downscaling filter (dscale)';

  @override
  String get settings_playback_mpv_cscale => 'Chroma filter (cscale)';

  @override
  String get settings_playback_mpv_deband => 'Debanding (deband)';

  @override
  String get settings_playback_mpv_enabled => 'Enabled (yes)';

  @override
  String get settings_playback_mpv_disabled => 'Disabled (no)';

  @override
  String get settings_playback_mpv_conf => 'Custom mpv configuration';

  @override
  String get settings_playback_mpv_rendering_help =>
      'New players only. Interpolation defaults to display-resample; desktop timing may limit it. Direct Android output ignores rendering options. Quality filters increase GPU load.';

  @override
  String get settings_playback_mpv_conf_help =>
      'One option=value per line, # comment lines or quoted values. Supported options below override selectors. No profiles, includes, scripts or app-owned options. mpv may ignore invalid values. Clear and save to reset; restart the app to update all players.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      'Use supported option=value lines (maximum 16,384 characters).';

  @override
  String get settings_playback_mpv_conf_saved =>
      'Saved. Restart the app to update all players.';

  @override
  String get settings_playback_mpv_libmpv_software =>
      'Embedded software output (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API decoding (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'VA-API decoding, copy-back (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA decoding (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'NVIDIA decoding, copy-back (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'VDPAU decoding, copy-back (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux uses embedded libmpv, not gpu-next or window-based outputs. Software output is slower and ignores GPU rendering settings. Decoder support depends on GPU and drivers; copy-back modes also work with software output. Unavailable decoders fall back to software decoding.';

  @override
  String get settings_interface_miniplayer_bottom_spacer =>
      'Mini-player bottom spacer';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'Add space below the mini-player and floating controls when a system taskbar covers them.';

  @override
  String get settings_interface_miniplayer_bottom_offset => 'Bottom offset';

  @override
  String get tools_library_scan => 'Library scan';

  @override
  String get tools_generate_content => 'Generate content';

  @override
  String get tools_scan_description =>
      'Find new and changed files on the server.';

  @override
  String get tools_generate_description =>
      'Generate media for your library using current server preview settings.';

  @override
  String get tools_run_all => 'Run for entire library';

  @override
  String get tools_run_selected => 'Run for selected folders';

  @override
  String get tools_task_options => 'Task options';

  @override
  String get tools_options_sync =>
      'Changes are saved automatically to the active server and shared with its web app.';

  @override
  String get tools_option_covers => 'Scene covers';

  @override
  String get tools_option_previews => 'Video previews';

  @override
  String get tools_option_image_previews => 'Animated image previews';

  @override
  String get tools_option_sprites => 'Sprites and VTT files';

  @override
  String get tools_option_phashes => 'Video perceptual hashes';

  @override
  String get tools_option_image_thumbnails => 'Image thumbnails';

  @override
  String get tools_option_image_phashes => 'Image perceptual hashes';

  @override
  String get tools_option_clip_previews => 'Clip previews';

  @override
  String get tools_option_rescan => 'Rescan unchanged files';

  @override
  String get tools_option_markers => 'Marker videos';

  @override
  String get tools_option_marker_previews => 'Animated marker previews';

  @override
  String get tools_option_marker_screenshots => 'Marker screenshots';

  @override
  String get tools_option_transcodes => 'Transcodes';

  @override
  String get tools_option_heatmaps => 'Interactive heatmaps and speeds';

  @override
  String get tools_option_overwrite => 'Overwrite existing generated files';

  @override
  String get tools_overwrite_warning =>
      'Existing generated media will be replaced.';

  @override
  String get tools_load_failed =>
      'Could not load server task settings. Check the connection and retry.';

  @override
  String get tools_save_failed =>
      'Could not save this change to the server. The previous value was restored; try again.';

  @override
  String get tools_start_failed =>
      'Could not confirm the job was queued. Check the server queue before trying again.';

  @override
  String tools_job_queued(String id) {
    return 'Job $id queued on the server.';
  }

  @override
  String get tools_select_folders => 'Select server folders';

  @override
  String get tools_server_folders =>
      'Browse or enter paths on the server, then add each folder to the selection.';

  @override
  String get tools_server_path => 'Server folder path';

  @override
  String get tools_browse => 'Browse';

  @override
  String get tools_parent_folder => 'Up to parent folder';

  @override
  String get tools_directory_failed =>
      'Could not list this server folder. Check the path and retry, or enter a path manually.';

  @override
  String get tools_job_queue => 'Server job queue';

  @override
  String get tools_jobs_empty => 'No jobs in the server queue.';

  @override
  String get tools_jobs_failed =>
      'Could not load the server queue. Check the connection and retry.';

  @override
  String get tools_job_ready => 'Queued';

  @override
  String get tools_job_running => 'Running';

  @override
  String get tools_job_stopping => 'Stopping';

  @override
  String get tools_job_finished => 'Finished';

  @override
  String get tools_job_cancelled => 'Cancelled';

  @override
  String get tools_job_failed => 'Job failed';

  @override
  String tools_job_eta(int seconds) {
    return 'About $seconds seconds remaining';
  }

  @override
  String get tools_stop_job => 'Stop job';

  @override
  String get tools_stop_all_jobs => 'Stop all server jobs';

  @override
  String get tools_stop_failed =>
      'Could not stop the job. Check the server queue and retry.';

  @override
  String get tv_quick_menu => 'Quick Menu';

  @override
  String get tv_now_playing => 'Now Playing';

  @override
  String get tv_scroll_to_top => 'Scroll to top';

  @override
  String get tv_press_back_again_to_exit => 'Press Back again to exit';

  @override
  String get tv_quick_menu_hint =>
      'Hold OK for details · Hold Left for menu · Hold Up for top bar · Hold Back for Quick Menu';

  @override
  String get tv_watch_fullscreen => 'Watch fullscreen';

  @override
  String get tv_player_quick_settings => 'Player settings';

  @override
  String get tv_image_zoom_toggle => 'Toggle zoom';

  @override
  String get tv_toggle_slideshow => 'Toggle slideshow';

  @override
  String get tv_navigation_menu => 'Navigation menu';

  @override
  String mini_player_semantics_label(String title) {
    return 'Now playing: $title. Open scene details.';
  }

  @override
  String get settings_server_url_required => 'Enter the server URL.';
}
