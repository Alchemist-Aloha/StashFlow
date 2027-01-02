import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
    Locale('ru'),
    Locale('ja'),
    Locale('ko'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    Locale('zh'),
  ];

  /// No description provided for @local_captions_cancel_download.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get local_captions_cancel_download;

  /// No description provided for @local_captions_download_speech.
  ///
  /// In en, this message translates to:
  /// **'Download speech models'**
  String get local_captions_download_speech;

  /// No description provided for @local_captions_download_translation.
  ///
  /// In en, this message translates to:
  /// **'Download translation models'**
  String get local_captions_download_translation;

  /// No description provided for @local_captions_advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get local_captions_advanced;

  /// No description provided for @local_captions_auto_model.
  ///
  /// In en, this message translates to:
  /// **'Automatic (downloaded models)'**
  String get local_captions_auto_model;

  /// No description provided for @local_captions_catalog_help.
  ///
  /// In en, this message translates to:
  /// **'Browse compatible Whisper, transducer, SenseVoice, Paraformer and Marian OPUS-MT models on Hugging Face. Check the model card and license; large models may exceed device memory.'**
  String get local_captions_catalog_help;

  /// No description provided for @local_captions_catalog_error.
  ///
  /// In en, this message translates to:
  /// **'Cannot load model catalog. Check your connection and retry.'**
  String get local_captions_catalog_error;

  /// No description provided for @local_captions_incompatible.
  ///
  /// In en, this message translates to:
  /// **'This repository does not contain a compatible model layout.'**
  String get local_captions_incompatible;

  /// No description provided for @local_captions_downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded models'**
  String get local_captions_downloaded;

  /// No description provided for @local_captions_multilingual.
  ///
  /// In en, this message translates to:
  /// **'Multilingual'**
  String get local_captions_multilingual;

  /// No description provided for @local_captions_configure.
  ///
  /// In en, this message translates to:
  /// **'Transcription and translation'**
  String get local_captions_configure;

  /// No description provided for @local_captions_transcription.
  ///
  /// In en, this message translates to:
  /// **'Transcription'**
  String get local_captions_transcription;

  /// No description provided for @local_captions_translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get local_captions_translation;

  /// No description provided for @local_captions_transcribe_with.
  ///
  /// In en, this message translates to:
  /// **'Transcribe with'**
  String get local_captions_transcribe_with;

  /// No description provided for @local_captions_translate_with.
  ///
  /// In en, this message translates to:
  /// **'Translate with'**
  String get local_captions_translate_with;

  /// No description provided for @local_captions_engine_local.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get local_captions_engine_local;

  /// No description provided for @local_captions_engine_api.
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible API'**
  String get local_captions_engine_api;

  /// No description provided for @local_captions_engine_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Skip – translate existing subtitles'**
  String get local_captions_engine_subtitles;

  /// No description provided for @local_captions_engine_off.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get local_captions_engine_off;

  /// No description provided for @local_captions_subtitle_input.
  ///
  /// In en, this message translates to:
  /// **'Subtitle to translate'**
  String get local_captions_subtitle_input;

  /// No description provided for @local_captions_subtitles_help.
  ///
  /// In en, this message translates to:
  /// **'Translation reads a subtitle the scene already has instead of listening to the audio.'**
  String get local_captions_subtitles_help;

  /// No description provided for @local_captions_remote_speech_help.
  ///
  /// In en, this message translates to:
  /// **'Sends audio to the server instead of using a downloaded speech model.'**
  String get local_captions_remote_speech_help;

  /// No description provided for @local_captions_remote_translate_help.
  ///
  /// In en, this message translates to:
  /// **'Sends subtitle text to a chat server instead of using downloaded translation models.'**
  String get local_captions_remote_translate_help;

  /// No description provided for @local_captions_remote_source_required.
  ///
  /// In en, this message translates to:
  /// **'Choose the source language: downloaded translation models need it.'**
  String get local_captions_remote_source_required;

  /// No description provided for @local_captions_remote_url.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get local_captions_remote_url;

  /// No description provided for @local_captions_remote_key.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get local_captions_remote_key;

  /// No description provided for @local_captions_remote_speech_model.
  ///
  /// In en, this message translates to:
  /// **'Transcription model'**
  String get local_captions_remote_speech_model;

  /// No description provided for @local_captions_remote_translation_model.
  ///
  /// In en, this message translates to:
  /// **'Translation model'**
  String get local_captions_remote_translation_model;

  /// No description provided for @local_captions_remote_translation_url.
  ///
  /// In en, this message translates to:
  /// **'Translation API base URL'**
  String get local_captions_remote_translation_url;

  /// No description provided for @local_captions_remote_translation_url_help.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty to translate on the transcription server, or enter a chat server such as llama.cpp.'**
  String get local_captions_remote_translation_url_help;

  /// No description provided for @local_captions_remote_translation_key.
  ///
  /// In en, this message translates to:
  /// **'Translation API key'**
  String get local_captions_remote_translation_key;

  /// No description provided for @local_captions_remote_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http(s) URL and model names.'**
  String get local_captions_remote_invalid;

  /// No description provided for @local_captions_remote_check.
  ///
  /// In en, this message translates to:
  /// **'Check server'**
  String get local_captions_remote_check;

  /// No description provided for @local_captions_remote_check_ok.
  ///
  /// In en, this message translates to:
  /// **'Connected · {count, plural, =1{1 model} other{{count} models}}'**
  String local_captions_remote_check_ok(int count);

  /// No description provided for @local_captions_remote_check_failed.
  ///
  /// In en, this message translates to:
  /// **'Server check failed: {reason}'**
  String local_captions_remote_check_failed(String reason);

  /// No description provided for @local_captions_source.
  ///
  /// In en, this message translates to:
  /// **'Source language'**
  String get local_captions_source;

  /// No description provided for @local_captions_output.
  ///
  /// In en, this message translates to:
  /// **'Output language'**
  String get local_captions_output;

  /// No description provided for @local_captions_automatic.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get local_captions_automatic;

  /// No description provided for @local_captions_model_default.
  ///
  /// In en, this message translates to:
  /// **'Model default'**
  String get local_captions_model_default;

  /// No description provided for @local_captions_auto_help.
  ///
  /// In en, this message translates to:
  /// **'Multilingual Whisper and SenseVoice detect each speech segment. English-only .en models do not. Mixed or very short speech may need a fixed language.'**
  String get local_captions_auto_help;

  /// No description provided for @local_captions_window.
  ///
  /// In en, this message translates to:
  /// **'Audio window'**
  String get local_captions_window;

  /// No description provided for @local_captions_threads.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition threads'**
  String get local_captions_threads;

  /// No description provided for @local_captions_threshold.
  ///
  /// In en, this message translates to:
  /// **'Speech detection threshold'**
  String get local_captions_threshold;

  /// No description provided for @local_captions_threshold_help.
  ///
  /// In en, this message translates to:
  /// **'Lower values include quieter speech; higher values reject more noise.'**
  String get local_captions_threshold_help;

  /// No description provided for @local_captions_acceleration.
  ///
  /// In en, this message translates to:
  /// **'Hardware acceleration'**
  String get local_captions_acceleration;

  /// No description provided for @local_captions_acceleration_help.
  ///
  /// In en, this message translates to:
  /// **'Uses {accelerator} for speech models with non-quantized graphs. Quantized (int8) models use the CPU.'**
  String local_captions_acceleration_help(String accelerator);

  /// No description provided for @local_captions_acceleration_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no supported speech accelerator; recognition uses the CPU.'**
  String get local_captions_acceleration_unavailable;

  /// No description provided for @local_captions_delay.
  ///
  /// In en, this message translates to:
  /// **'Subtitle delay'**
  String get local_captions_delay;

  /// No description provided for @local_captions_bilingual.
  ///
  /// In en, this message translates to:
  /// **'Show original with translation'**
  String get local_captions_bilingual;

  /// No description provided for @local_captions_missing_pair.
  ///
  /// In en, this message translates to:
  /// **'No downloaded model for {source} → {target}. Choose a matching translation model in settings.'**
  String local_captions_missing_pair(String source, String target);

  /// No description provided for @local_captions_detected.
  ///
  /// In en, this message translates to:
  /// **'Detected language: {language}'**
  String local_captions_detected(String language);

  /// No description provided for @local_captions_model_missing.
  ///
  /// In en, this message translates to:
  /// **'Download a speech model to begin.'**
  String get local_captions_model_missing;

  /// No description provided for @local_captions_language_name.
  ///
  /// In en, this message translates to:
  /// **'{code, select, af {Afrikaans} am {Amharic} ar {Arabic} as {Assamese} az {Azerbaijani} ba {Bashkir} be {Belarusian} bg {Bulgarian} bn {Bangla} bo {Tibetan} br {Breton} bs {Bosnian} ca {Catalan} cs {Czech} cy {Welsh} da {Danish} de {German} el {Greek} en {English} es {Spanish} et {Estonian} eu {Basque} fa {Persian} fi {Finnish} fo {Faroese} fr {French} gl {Galician} gu {Gujarati} ha {Hausa} haw {Hawaiian} he {Hebrew} hi {Hindi} hr {Croatian} ht {Haitian Creole} hu {Hungarian} hy {Armenian} id {Indonesian} is {Icelandic} it {Italian} ja {Japanese} jw {Javanese} ka {Georgian} kk {Kazakh} km {Khmer} kn {Kannada} ko {Korean} la {Latin} lb {Luxembourgish} ln {Lingala} lo {Lao} lt {Lithuanian} lv {Latvian} mg {Malagasy} mi {Māori} mk {Macedonian} ml {Malayalam} mn {Mongolian} mr {Marathi} ms {Malay} mt {Maltese} my {Burmese} ne {Nepali} nl {Dutch} nn {Norwegian Nynorsk} no {Norwegian} oc {Occitan} pa {Punjabi} pl {Polish} ps {Pashto} pt {Portuguese} ro {Romanian} ru {Russian} sa {Sanskrit} sd {Sindhi} si {Sinhala} sk {Slovak} sl {Slovenian} sn {Shona} so {Somali} sq {Albanian} sr {Serbian} su {Sundanese} sv {Swedish} sw {Swahili} ta {Tamil} te {Telugu} tg {Tajik} th {Thai} tk {Turkmen} tl {Filipino} tr {Turkish} tt {Tatar} uk {Ukrainian} ur {Urdu} uz {Uzbek} vi {Vietnamese} yi {Yiddish} yo {Yoruba} zh {Chinese} yue {Cantonese} zh_Hant {Traditional Chinese} other {{code}}}'**
  String local_captions_language_name(String code);

  /// No description provided for @local_captions_title.
  ///
  /// In en, this message translates to:
  /// **'Generated captions'**
  String get local_captions_title;

  /// No description provided for @local_captions_help.
  ///
  /// In en, this message translates to:
  /// **'Transcribe audio or translate subtitles while you watch, on this device or through an OpenAI-compatible server. Downloads may use mobile data; starting and seeking need preparation time.'**
  String get local_captions_help;

  /// No description provided for @local_captions_speech_models.
  ///
  /// In en, this message translates to:
  /// **'Speech models'**
  String get local_captions_speech_models;

  /// No description provided for @local_captions_translation_models.
  ///
  /// In en, this message translates to:
  /// **'Translation models'**
  String get local_captions_translation_models;

  /// No description provided for @local_captions_model.
  ///
  /// In en, this message translates to:
  /// **'{model} — {language}'**
  String local_captions_model(String model, String language);

  /// No description provided for @local_captions_pair.
  ///
  /// In en, this message translates to:
  /// **'{source} → {target}'**
  String local_captions_pair(String source, String target);

  /// No description provided for @local_captions_size.
  ///
  /// In en, this message translates to:
  /// **'{size} MB · {license}'**
  String local_captions_size(String size, String license);

  /// No description provided for @local_captions_chinese_simplified.
  ///
  /// In en, this message translates to:
  /// **'Chinese (Simplified)'**
  String get local_captions_chinese_simplified;

  /// No description provided for @local_captions_select.
  ///
  /// In en, this message translates to:
  /// **'Use model'**
  String get local_captions_select;

  /// No description provided for @local_captions_model_error.
  ///
  /// In en, this message translates to:
  /// **'Model operation failed. Check storage and connection, then retry.'**
  String get local_captions_model_error;

  /// No description provided for @local_captions_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Download a translation model matching the source and output languages.'**
  String get local_captions_mismatch;

  /// No description provided for @local_captions_transcribe.
  ///
  /// In en, this message translates to:
  /// **'Generate captions…'**
  String get local_captions_transcribe;

  /// No description provided for @local_captions_preparing.
  ///
  /// In en, this message translates to:
  /// **'Generating captions…'**
  String get local_captions_preparing;

  /// No description provided for @local_captions_failed.
  ///
  /// In en, this message translates to:
  /// **'Subtitles failed. Retry from the subtitle menu.'**
  String get local_captions_failed;

  /// No description provided for @local_captions_unsupported.
  ///
  /// In en, this message translates to:
  /// **'On-device subtitles require a native player. Web and casting are not supported.'**
  String get local_captions_unsupported;

  /// No description provided for @local_captions_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage subtitle models'**
  String get local_captions_manage;

  /// No description provided for @video_debug_format.
  ///
  /// In en, this message translates to:
  /// **'MIME type'**
  String get video_debug_format;

  /// No description provided for @video_debug_variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get video_debug_variant;

  /// No description provided for @video_debug_source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get video_debug_source;

  /// No description provided for @video_debug_decoder.
  ///
  /// In en, this message translates to:
  /// **'Decoder'**
  String get video_debug_decoder;

  /// No description provided for @video_debug_codec.
  ///
  /// In en, this message translates to:
  /// **'Codec'**
  String get video_debug_codec;

  /// No description provided for @video_debug_hardware.
  ///
  /// In en, this message translates to:
  /// **'Active hardware decoding'**
  String get video_debug_hardware;

  /// No description provided for @video_debug_output.
  ///
  /// In en, this message translates to:
  /// **'Video output'**
  String get video_debug_output;

  /// No description provided for @video_debug_pixel_format.
  ///
  /// In en, this message translates to:
  /// **'Pixel format'**
  String get video_debug_pixel_format;

  /// No description provided for @video_debug_performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get video_debug_performance;

  /// No description provided for @video_debug_source_fps.
  ///
  /// In en, this message translates to:
  /// **'Source frame rate'**
  String get video_debug_source_fps;

  /// No description provided for @video_debug_output_fps.
  ///
  /// In en, this message translates to:
  /// **'Output frame rate'**
  String get video_debug_output_fps;

  /// No description provided for @video_debug_decoder_drops.
  ///
  /// In en, this message translates to:
  /// **'Decoder dropped frames'**
  String get video_debug_decoder_drops;

  /// No description provided for @video_debug_output_drops.
  ///
  /// In en, this message translates to:
  /// **'Output dropped frames'**
  String get video_debug_output_drops;

  /// No description provided for @video_debug_av_sync.
  ///
  /// In en, this message translates to:
  /// **'A/V sync'**
  String get video_debug_av_sync;

  /// No description provided for @video_debug_cache.
  ///
  /// In en, this message translates to:
  /// **'Demuxer cache'**
  String get video_debug_cache;

  /// No description provided for @video_debug_buffer.
  ///
  /// In en, this message translates to:
  /// **'Buffered ahead'**
  String get video_debug_buffer;

  /// No description provided for @video_debug_startup.
  ///
  /// In en, this message translates to:
  /// **'Startup'**
  String get video_debug_startup;

  /// No description provided for @video_debug_prewarm.
  ///
  /// In en, this message translates to:
  /// **'Prewarm'**
  String get video_debug_prewarm;

  /// No description provided for @video_debug_success.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get video_debug_success;

  /// No description provided for @video_debug_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get video_debug_failed;

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'StashFlow'**
  String get appTitle;

  /// No description provided for @common_token.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get common_token;

  /// No description provided for @filter_value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get filter_value;

  /// No description provided for @common_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get common_yes;

  /// No description provided for @common_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get common_no;

  /// No description provided for @common_clear_history.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get common_clear_history;

  /// No description provided for @nav_scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get nav_scenes;

  /// No description provided for @nav_performers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get nav_performers;

  /// No description provided for @nav_studios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get nav_studios;

  /// No description provided for @nav_tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get nav_tags;

  /// No description provided for @nav_galleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get nav_galleries;

  /// No description provided for @nScenes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no scenes} =1{1 scene} other{{count} scenes}}'**
  String nScenes(num count);

  /// No description provided for @nPerformers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no performers} =1{1 performer} other{{count} performers}}'**
  String nPerformers(num count);

  /// No description provided for @nPlays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no plays} =1{1 play} other{{count} plays}}'**
  String nPlays(num count);

  /// No description provided for @common_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get common_reset;

  /// No description provided for @common_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get common_apply;

  /// No description provided for @common_save_default.
  ///
  /// In en, this message translates to:
  /// **'Save as Default'**
  String get common_save_default;

  /// No description provided for @common_advanced_sort_options.
  ///
  /// In en, this message translates to:
  /// **'Advanced sort options'**
  String get common_advanced_sort_options;

  /// No description provided for @common_sort_method.
  ///
  /// In en, this message translates to:
  /// **'Sort Method'**
  String get common_sort_method;

  /// No description provided for @common_direction.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get common_direction;

  /// No description provided for @common_ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get common_ascending;

  /// No description provided for @common_descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get common_descending;

  /// No description provided for @common_favorites_only.
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get common_favorites_only;

  /// No description provided for @common_apply_sort.
  ///
  /// In en, this message translates to:
  /// **'Apply Sort'**
  String get common_apply_sort;

  /// No description provided for @common_apply_filters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get common_apply_filters;

  /// No description provided for @common_view_all.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get common_view_all;

  /// No description provided for @common_default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get common_default;

  /// No description provided for @common_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get common_later;

  /// No description provided for @common_release_details.
  ///
  /// In en, this message translates to:
  /// **'Release Details'**
  String get common_release_details;

  /// No description provided for @common_configure_now.
  ///
  /// In en, this message translates to:
  /// **'Configure Now'**
  String get common_configure_now;

  /// No description provided for @common_clear_rating.
  ///
  /// In en, this message translates to:
  /// **'Clear Rating'**
  String get common_clear_rating;

  /// No description provided for @common_no_media.
  ///
  /// In en, this message translates to:
  /// **'No media available'**
  String get common_no_media;

  /// No description provided for @common_show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get common_show;

  /// No description provided for @common_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get common_hide;

  /// No description provided for @galleries_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get galleries_filter_saved;

  /// No description provided for @common_setup_required.
  ///
  /// In en, this message translates to:
  /// **'Setup Required'**
  String get common_setup_required;

  /// No description provided for @common_update_available.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get common_update_available;

  /// No description provided for @details_studio.
  ///
  /// In en, this message translates to:
  /// **'Studio Details'**
  String get details_studio;

  /// No description provided for @details_performer.
  ///
  /// In en, this message translates to:
  /// **'Performer Details'**
  String get details_performer;

  /// No description provided for @details_tag.
  ///
  /// In en, this message translates to:
  /// **'Tag Details'**
  String get details_tag;

  /// No description provided for @details_scene.
  ///
  /// In en, this message translates to:
  /// **'Scene Details'**
  String get details_scene;

  /// No description provided for @details_gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery Details'**
  String get details_gallery;

  /// No description provided for @details_image.
  ///
  /// In en, this message translates to:
  /// **'Image Details'**
  String get details_image;

  /// No description provided for @studios_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Studios'**
  String get studios_filter_title;

  /// No description provided for @studios_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get studios_filter_saved;

  /// No description provided for @sort_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sort_name;

  /// No description provided for @sort_scene_count.
  ///
  /// In en, this message translates to:
  /// **'Scene Count'**
  String get sort_scene_count;

  /// No description provided for @sort_rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sort_rating;

  /// No description provided for @sort_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get sort_updated_at;

  /// No description provided for @sort_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get sort_created_at;

  /// No description provided for @sort_random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get sort_random;

  /// No description provided for @sort_file_mod_time.
  ///
  /// In en, this message translates to:
  /// **'File Modification Time'**
  String get sort_file_mod_time;

  /// No description provided for @sort_filesize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get sort_filesize;

  /// No description provided for @sort_o_count.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get sort_o_count;

  /// No description provided for @sort_height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get sort_height;

  /// No description provided for @sort_birthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get sort_birthdate;

  /// No description provided for @sort_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get sort_tag_count;

  /// No description provided for @sort_play_count.
  ///
  /// In en, this message translates to:
  /// **'Play Count'**
  String get sort_play_count;

  /// No description provided for @sort_o_counter.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get sort_o_counter;

  /// No description provided for @sort_zip_file_count.
  ///
  /// In en, this message translates to:
  /// **'Zip File Count'**
  String get sort_zip_file_count;

  /// No description provided for @sort_last_o_at.
  ///
  /// In en, this message translates to:
  /// **'Last O Activity'**
  String get sort_last_o_at;

  /// No description provided for @sort_latest_scene.
  ///
  /// In en, this message translates to:
  /// **'Latest Scene'**
  String get sort_latest_scene;

  /// No description provided for @sort_career_start.
  ///
  /// In en, this message translates to:
  /// **'Career Start'**
  String get sort_career_start;

  /// No description provided for @sort_career_end.
  ///
  /// In en, this message translates to:
  /// **'Career End'**
  String get sort_career_end;

  /// No description provided for @sort_weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get sort_weight;

  /// No description provided for @sort_measurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get sort_measurements;

  /// No description provided for @sort_scenes_duration.
  ///
  /// In en, this message translates to:
  /// **'Total Scene Duration'**
  String get sort_scenes_duration;

  /// No description provided for @sort_scenes_size.
  ///
  /// In en, this message translates to:
  /// **'Total Scene Size'**
  String get sort_scenes_size;

  /// No description provided for @sort_images_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get sort_images_count;

  /// No description provided for @sort_galleries_count.
  ///
  /// In en, this message translates to:
  /// **'Gallery Count'**
  String get sort_galleries_count;

  /// No description provided for @sort_child_count.
  ///
  /// In en, this message translates to:
  /// **'Sub-studio Count'**
  String get sort_child_count;

  /// No description provided for @sort_performers_count.
  ///
  /// In en, this message translates to:
  /// **'Performer Count'**
  String get sort_performers_count;

  /// No description provided for @sort_groups_count.
  ///
  /// In en, this message translates to:
  /// **'Group Count'**
  String get sort_groups_count;

  /// No description provided for @sort_marker_count.
  ///
  /// In en, this message translates to:
  /// **'Marker Count'**
  String get sort_marker_count;

  /// No description provided for @sort_studios_count.
  ///
  /// In en, this message translates to:
  /// **'Studio Count'**
  String get sort_studios_count;

  /// No description provided for @sort_penis_length.
  ///
  /// In en, this message translates to:
  /// **'Penis Length'**
  String get sort_penis_length;

  /// No description provided for @sort_last_played_at.
  ///
  /// In en, this message translates to:
  /// **'Last Played At'**
  String get sort_last_played_at;

  /// No description provided for @studios_sort_saved.
  ///
  /// In en, this message translates to:
  /// **'Sort preferences saved as default'**
  String get studios_sort_saved;

  /// No description provided for @studios_no_random.
  ///
  /// In en, this message translates to:
  /// **'No studios available for random navigation'**
  String get studios_no_random;

  /// No description provided for @tags_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Tags'**
  String get tags_filter_title;

  /// No description provided for @tags_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get tags_filter_saved;

  /// No description provided for @tags_sort_title.
  ///
  /// In en, this message translates to:
  /// **'Sort Tags'**
  String get tags_sort_title;

  /// No description provided for @tags_sort_saved.
  ///
  /// In en, this message translates to:
  /// **'Sort preferences saved as default'**
  String get tags_sort_saved;

  /// No description provided for @tags_no_random.
  ///
  /// In en, this message translates to:
  /// **'No tags available for random navigation'**
  String get tags_no_random;

  /// No description provided for @scenes_no_random.
  ///
  /// In en, this message translates to:
  /// **'No scenes available for random navigation'**
  String get scenes_no_random;

  /// No description provided for @performers_no_random.
  ///
  /// In en, this message translates to:
  /// **'No performers available for random navigation'**
  String get performers_no_random;

  /// No description provided for @galleries_no_random.
  ///
  /// In en, this message translates to:
  /// **'No galleries available for random navigation'**
  String get galleries_no_random;

  /// No description provided for @common_error.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String common_error(String message);

  /// No description provided for @common_no_media_available.
  ///
  /// In en, this message translates to:
  /// **'No media available'**
  String get common_no_media_available;

  /// No description provided for @common_id.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String common_id(Object id);

  /// No description provided for @common_search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get common_search_placeholder;

  /// No description provided for @common_pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get common_pause;

  /// No description provided for @common_play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get common_play;

  /// No description provided for @common_refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get common_refresh;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get common_unmute;

  /// No description provided for @common_mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get common_mute;

  /// No description provided for @common_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get common_back;

  /// No description provided for @common_rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get common_rate;

  /// No description provided for @common_previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get common_previous;

  /// No description provided for @common_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get common_next;

  /// No description provided for @common_favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get common_favorite;

  /// No description provided for @common_unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite'**
  String get common_unfavorite;

  /// No description provided for @common_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get common_version;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get common_loading;

  /// No description provided for @common_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get common_unavailable;

  /// No description provided for @common_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get common_details;

  /// No description provided for @gallery_chapters_title.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get gallery_chapters_title;

  /// No description provided for @gallery_chapter_image.
  ///
  /// In en, this message translates to:
  /// **'Image {index}'**
  String gallery_chapter_image(int index);

  /// No description provided for @gallery_code_title.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get gallery_code_title;

  /// No description provided for @gallery_photographer_title.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get gallery_photographer_title;

  /// No description provided for @studio_hierarchy_title.
  ///
  /// In en, this message translates to:
  /// **'Hierarchy'**
  String get studio_hierarchy_title;

  /// No description provided for @studio_parent_title.
  ///
  /// In en, this message translates to:
  /// **'Parent studio'**
  String get studio_parent_title;

  /// No description provided for @studio_children_title.
  ///
  /// In en, this message translates to:
  /// **'Sub-studios'**
  String get studio_children_title;

  /// No description provided for @common_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get common_title;

  /// No description provided for @common_release_date.
  ///
  /// In en, this message translates to:
  /// **'Release Date'**
  String get common_release_date;

  /// No description provided for @common_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get common_url;

  /// No description provided for @common_no_url.
  ///
  /// In en, this message translates to:
  /// **'No URL'**
  String get common_no_url;

  /// No description provided for @common_sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get common_sort;

  /// No description provided for @common_filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get common_filter;

  /// No description provided for @common_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get common_search;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get common_settings;

  /// No description provided for @common_reset_to_1x.
  ///
  /// In en, this message translates to:
  /// **'Reset to 1x'**
  String get common_reset_to_1x;

  /// No description provided for @common_skip_next.
  ///
  /// In en, this message translates to:
  /// **'Skip Next'**
  String get common_skip_next;

  /// No description provided for @common_skip_previous.
  ///
  /// In en, this message translates to:
  /// **'Skip Previous'**
  String get common_skip_previous;

  /// No description provided for @common_select_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Select subtitle'**
  String get common_select_subtitle;

  /// No description provided for @common_playback_speed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get common_playback_speed;

  /// No description provided for @common_pip.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-Picture'**
  String get common_pip;

  /// No description provided for @common_exit_pip.
  ///
  /// In en, this message translates to:
  /// **'Exit Picture-in-Picture'**
  String get common_exit_pip;

  /// No description provided for @common_toggle_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Toggle Fullscreen'**
  String get common_toggle_fullscreen;

  /// No description provided for @common_exit_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit Fullscreen'**
  String get common_exit_fullscreen;

  /// No description provided for @common_copy_logs.
  ///
  /// In en, this message translates to:
  /// **'Copy all logs'**
  String get common_copy_logs;

  /// No description provided for @common_clear_logs.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get common_clear_logs;

  /// No description provided for @common_enable_autoscroll.
  ///
  /// In en, this message translates to:
  /// **'Enable auto-scroll'**
  String get common_enable_autoscroll;

  /// No description provided for @common_disable_autoscroll.
  ///
  /// In en, this message translates to:
  /// **'Disable auto-scroll'**
  String get common_disable_autoscroll;

  /// No description provided for @request_timed_out.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Try again.'**
  String get request_timed_out;

  /// No description provided for @request_network_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check the address and your connection.'**
  String get request_network_failed;

  /// No description provided for @request_access_denied.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Check your server credentials and permissions.'**
  String get request_access_denied;

  /// No description provided for @request_invalid_response.
  ///
  /// In en, this message translates to:
  /// **'The server sent an unexpected response.'**
  String get request_invalid_response;

  /// No description provided for @request_server_failed.
  ///
  /// In en, this message translates to:
  /// **'The server could not complete the request.'**
  String get request_server_failed;

  /// No description provided for @request_error_check_log.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please check the debug log.'**
  String get request_error_check_log;

  /// No description provided for @request_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request.'**
  String get request_failed;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_no_items.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get common_no_items;

  /// No description provided for @common_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// No description provided for @common_any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get common_any;

  /// No description provided for @common_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get common_name;

  /// No description provided for @common_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get common_date;

  /// No description provided for @common_rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get common_rating;

  /// No description provided for @common_image_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get common_image_count;

  /// No description provided for @common_filepath.
  ///
  /// In en, this message translates to:
  /// **'Filepath'**
  String get common_filepath;

  /// No description provided for @common_random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get common_random;

  /// No description provided for @common_no_media_found.
  ///
  /// In en, this message translates to:
  /// **'No media found'**
  String get common_no_media_found;

  /// No description provided for @common_not_found.
  ///
  /// In en, this message translates to:
  /// **'{item} not found'**
  String common_not_found(String item);

  /// No description provided for @common_add_favorite.
  ///
  /// In en, this message translates to:
  /// **'Add favorite'**
  String get common_add_favorite;

  /// No description provided for @common_remove_favorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get common_remove_favorite;

  /// No description provided for @details_group.
  ///
  /// In en, this message translates to:
  /// **'Group Details'**
  String get details_group;

  /// No description provided for @details_synopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get details_synopsis;

  /// No description provided for @details_media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get details_media;

  /// No description provided for @details_galleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get details_galleries;

  /// No description provided for @details_tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get details_tags;

  /// No description provided for @details_links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get details_links;

  /// No description provided for @details_appears_with.
  ///
  /// In en, this message translates to:
  /// **'Appears With'**
  String get details_appears_with;

  /// No description provided for @details_scene_scrape.
  ///
  /// In en, this message translates to:
  /// **'Scrape metadata'**
  String get details_scene_scrape;

  /// No description provided for @details_show_more.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get details_show_more;

  /// No description provided for @common_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get common_more;

  /// No description provided for @details_show_less.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get details_show_less;

  /// No description provided for @details_more_from_studio.
  ///
  /// In en, this message translates to:
  /// **'More From Studio'**
  String get details_more_from_studio;

  /// No description provided for @details_more_from_folder.
  ///
  /// In en, this message translates to:
  /// **'More From This Folder'**
  String get details_more_from_folder;

  /// No description provided for @details_more_from_performers.
  ///
  /// In en, this message translates to:
  /// **'More From Performers'**
  String get details_more_from_performers;

  /// No description provided for @details_more_from_performer.
  ///
  /// In en, this message translates to:
  /// **'More From {performer}'**
  String details_more_from_performer(String performer);

  /// No description provided for @details_o_count_incremented.
  ///
  /// In en, this message translates to:
  /// **'O count incremented'**
  String get details_o_count_incremented;

  /// No description provided for @details_failed_update_rating.
  ///
  /// In en, this message translates to:
  /// **'Failed to update rating: {error}'**
  String details_failed_update_rating(String error);

  /// No description provided for @details_failed_update_performer.
  ///
  /// In en, this message translates to:
  /// **'Failed to update performer: {error}'**
  String details_failed_update_performer(Object error);

  /// No description provided for @details_failed_increment_o_count.
  ///
  /// In en, this message translates to:
  /// **'Failed to increment O count: {error}'**
  String details_failed_increment_o_count(String error);

  /// No description provided for @details_scene_add_performer.
  ///
  /// In en, this message translates to:
  /// **'Add Performer'**
  String get details_scene_add_performer;

  /// No description provided for @details_scene_add_tag.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get details_scene_add_tag;

  /// No description provided for @details_scene_add_url.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get details_scene_add_url;

  /// No description provided for @details_scene_remove_url.
  ///
  /// In en, this message translates to:
  /// **'Remove URL'**
  String get details_scene_remove_url;

  /// No description provided for @groups_title.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups_title;

  /// No description provided for @groups_unnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed group'**
  String get groups_unnamed;

  /// No description provided for @groups_untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled group'**
  String get groups_untitled;

  /// No description provided for @studios_title.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get studios_title;

  /// No description provided for @studios_galleries_title.
  ///
  /// In en, this message translates to:
  /// **'Studio Galleries'**
  String get studios_galleries_title;

  /// No description provided for @studios_media_title.
  ///
  /// In en, this message translates to:
  /// **'Studio Media'**
  String get studios_media_title;

  /// No description provided for @studios_sort_title.
  ///
  /// In en, this message translates to:
  /// **'Sort Studios'**
  String get studios_sort_title;

  /// No description provided for @galleries_title.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get galleries_title;

  /// No description provided for @galleries_sort_title.
  ///
  /// In en, this message translates to:
  /// **'Sort Galleries'**
  String get galleries_sort_title;

  /// No description provided for @galleries_all_images.
  ///
  /// In en, this message translates to:
  /// **'All Images'**
  String get galleries_all_images;

  /// No description provided for @galleries_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Galleries'**
  String get galleries_filter_title;

  /// No description provided for @galleries_min_rating.
  ///
  /// In en, this message translates to:
  /// **'Minimum Rating'**
  String get galleries_min_rating;

  /// No description provided for @galleries_image_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get galleries_image_count;

  /// No description provided for @galleries_organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get galleries_organization;

  /// No description provided for @galleries_organized_only.
  ///
  /// In en, this message translates to:
  /// **'Organized only'**
  String get galleries_organized_only;

  /// No description provided for @scenes_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Scenes'**
  String get scenes_filter_title;

  /// No description provided for @scenes_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get scenes_filter_saved;

  /// No description provided for @scenes_watched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get scenes_watched;

  /// No description provided for @scenes_unwatched.
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get scenes_unwatched;

  /// No description provided for @scenes_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search scenes...'**
  String get scenes_search_hint;

  /// No description provided for @scenes_sort_header.
  ///
  /// In en, this message translates to:
  /// **'Sort Scenes'**
  String get scenes_sort_header;

  /// No description provided for @scenes_sort_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get scenes_sort_duration;

  /// No description provided for @scenes_sort_bitrate.
  ///
  /// In en, this message translates to:
  /// **'Bitrate'**
  String get scenes_sort_bitrate;

  /// No description provided for @scenes_sort_framerate.
  ///
  /// In en, this message translates to:
  /// **'Frame Rate'**
  String get scenes_sort_framerate;

  /// No description provided for @scenes_sort_file_count.
  ///
  /// In en, this message translates to:
  /// **'File Count'**
  String get scenes_sort_file_count;

  /// No description provided for @scenes_sort_filesize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get scenes_sort_filesize;

  /// No description provided for @scenes_sort_resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get scenes_sort_resolution;

  /// No description provided for @scenes_sort_last_played_at.
  ///
  /// In en, this message translates to:
  /// **'Last Played At'**
  String get scenes_sort_last_played_at;

  /// No description provided for @scenes_sort_resume_time.
  ///
  /// In en, this message translates to:
  /// **'Resume Time'**
  String get scenes_sort_resume_time;

  /// No description provided for @scenes_sort_play_duration.
  ///
  /// In en, this message translates to:
  /// **'Play Duration'**
  String get scenes_sort_play_duration;

  /// No description provided for @scenes_sort_interactive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get scenes_sort_interactive;

  /// No description provided for @scenes_sort_interactive_speed.
  ///
  /// In en, this message translates to:
  /// **'Interactive Speed'**
  String get scenes_sort_interactive_speed;

  /// No description provided for @scenes_sort_perceptual_similarity.
  ///
  /// In en, this message translates to:
  /// **'Perceptual Similarity'**
  String get scenes_sort_perceptual_similarity;

  /// No description provided for @scenes_sort_performer_age.
  ///
  /// In en, this message translates to:
  /// **'Performer Age'**
  String get scenes_sort_performer_age;

  /// No description provided for @scenes_sort_studio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get scenes_sort_studio;

  /// No description provided for @scenes_sort_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get scenes_sort_path;

  /// No description provided for @scenes_sort_file_mod_time.
  ///
  /// In en, this message translates to:
  /// **'File Modification Time'**
  String get scenes_sort_file_mod_time;

  /// No description provided for @scenes_sort_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get scenes_sort_tag_count;

  /// No description provided for @scenes_sort_performer_count.
  ///
  /// In en, this message translates to:
  /// **'Performer Count'**
  String get scenes_sort_performer_count;

  /// No description provided for @scenes_sort_o_counter.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get scenes_sort_o_counter;

  /// No description provided for @scenes_sort_last_o_at.
  ///
  /// In en, this message translates to:
  /// **'Last O Activity'**
  String get scenes_sort_last_o_at;

  /// No description provided for @scenes_sort_group_scene_number.
  ///
  /// In en, this message translates to:
  /// **'Scene Number in Group/Movie'**
  String get scenes_sort_group_scene_number;

  /// No description provided for @scenes_sort_code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get scenes_sort_code;

  /// No description provided for @scenes_sort_saved_default.
  ///
  /// In en, this message translates to:
  /// **'Sort preferences saved as default'**
  String get scenes_sort_saved_default;

  /// No description provided for @scenes_sort_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort options'**
  String get scenes_sort_tooltip;

  /// No description provided for @tags_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search tags...'**
  String get tags_search_hint;

  /// No description provided for @tags_sort_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort options'**
  String get tags_sort_tooltip;

  /// No description provided for @tags_filter_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter options'**
  String get tags_filter_tooltip;

  /// No description provided for @performers_title.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get performers_title;

  /// No description provided for @performers_sort_title.
  ///
  /// In en, this message translates to:
  /// **'Sort Performers'**
  String get performers_sort_title;

  /// No description provided for @performers_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Performers'**
  String get performers_filter_title;

  /// No description provided for @performers_galleries_title.
  ///
  /// In en, this message translates to:
  /// **'All Performer Galleries'**
  String get performers_galleries_title;

  /// No description provided for @performers_media_title.
  ///
  /// In en, this message translates to:
  /// **'All Performer Media'**
  String get performers_media_title;

  /// No description provided for @performers_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get performers_gender;

  /// No description provided for @performers_gender_any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get performers_gender_any;

  /// No description provided for @performers_gender_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get performers_gender_female;

  /// No description provided for @performers_gender_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get performers_gender_male;

  /// No description provided for @performers_gender_trans_female.
  ///
  /// In en, this message translates to:
  /// **'Trans Female'**
  String get performers_gender_trans_female;

  /// No description provided for @performers_gender_trans_male.
  ///
  /// In en, this message translates to:
  /// **'Trans Male'**
  String get performers_gender_trans_male;

  /// No description provided for @performers_gender_intersex.
  ///
  /// In en, this message translates to:
  /// **'Intersex'**
  String get performers_gender_intersex;

  /// No description provided for @performers_gender_non_binary.
  ///
  /// In en, this message translates to:
  /// **'Non-binary'**
  String get performers_gender_non_binary;

  /// No description provided for @performers_circumcised.
  ///
  /// In en, this message translates to:
  /// **'Circumcised'**
  String get performers_circumcised;

  /// No description provided for @performers_circumcised_cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get performers_circumcised_cut;

  /// No description provided for @performers_circumcised_uncut.
  ///
  /// In en, this message translates to:
  /// **'Uncut'**
  String get performers_circumcised_uncut;

  /// No description provided for @performers_play_count.
  ///
  /// In en, this message translates to:
  /// **'Play Count'**
  String get performers_play_count;

  /// No description provided for @performers_field_disambiguation.
  ///
  /// In en, this message translates to:
  /// **'Disambiguation'**
  String get performers_field_disambiguation;

  /// No description provided for @performers_field_birthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get performers_field_birthdate;

  /// No description provided for @performers_field_deathdate.
  ///
  /// In en, this message translates to:
  /// **'Death Date'**
  String get performers_field_deathdate;

  /// No description provided for @performers_field_height_cm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get performers_field_height_cm;

  /// No description provided for @performers_field_weight_kg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get performers_field_weight_kg;

  /// No description provided for @performers_field_measurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get performers_field_measurements;

  /// No description provided for @performers_field_fake_tits.
  ///
  /// In en, this message translates to:
  /// **'Fake Tits'**
  String get performers_field_fake_tits;

  /// No description provided for @performers_field_penis_length.
  ///
  /// In en, this message translates to:
  /// **'Penis Length'**
  String get performers_field_penis_length;

  /// No description provided for @performers_field_ethnicity.
  ///
  /// In en, this message translates to:
  /// **'Ethnicity'**
  String get performers_field_ethnicity;

  /// No description provided for @performers_field_country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get performers_field_country;

  /// No description provided for @performers_field_eye_color.
  ///
  /// In en, this message translates to:
  /// **'Eye Color'**
  String get performers_field_eye_color;

  /// No description provided for @performers_field_hair_color.
  ///
  /// In en, this message translates to:
  /// **'Hair Color'**
  String get performers_field_hair_color;

  /// No description provided for @performers_field_career_start.
  ///
  /// In en, this message translates to:
  /// **'Career Start'**
  String get performers_field_career_start;

  /// No description provided for @performers_field_career_end.
  ///
  /// In en, this message translates to:
  /// **'Career End'**
  String get performers_field_career_end;

  /// No description provided for @performers_field_tattoos.
  ///
  /// In en, this message translates to:
  /// **'Tattoos'**
  String get performers_field_tattoos;

  /// No description provided for @performers_field_piercings.
  ///
  /// In en, this message translates to:
  /// **'Piercings'**
  String get performers_field_piercings;

  /// No description provided for @performers_field_aliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get performers_field_aliases;

  /// No description provided for @common_organized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get common_organized;

  /// No description provided for @scenes_duplicated.
  ///
  /// In en, this message translates to:
  /// **'Duplicated'**
  String get scenes_duplicated;

  /// No description provided for @random_studio.
  ///
  /// In en, this message translates to:
  /// **'Random studio'**
  String get random_studio;

  /// No description provided for @random_gallery.
  ///
  /// In en, this message translates to:
  /// **'Random gallery'**
  String get random_gallery;

  /// No description provided for @random_tag.
  ///
  /// In en, this message translates to:
  /// **'Random tag'**
  String get random_tag;

  /// No description provided for @random_scene.
  ///
  /// In en, this message translates to:
  /// **'Random scene'**
  String get random_scene;

  /// No description provided for @random_performer.
  ///
  /// In en, this message translates to:
  /// **'Random performer'**
  String get random_performer;

  /// No description provided for @filter_modifier.
  ///
  /// In en, this message translates to:
  /// **'Modifier'**
  String get filter_modifier;

  /// No description provided for @filter_group_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get filter_group_general;

  /// No description provided for @filter_group_performer.
  ///
  /// In en, this message translates to:
  /// **'Performer'**
  String get filter_group_performer;

  /// No description provided for @filter_group_library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get filter_group_library;

  /// No description provided for @filter_group_metadata.
  ///
  /// In en, this message translates to:
  /// **'Metadata'**
  String get filter_group_metadata;

  /// No description provided for @filter_group_media_info.
  ///
  /// In en, this message translates to:
  /// **'Media Info'**
  String get filter_group_media_info;

  /// No description provided for @filter_group_usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get filter_group_usage;

  /// No description provided for @filter_group_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get filter_group_system;

  /// No description provided for @filter_group_physical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get filter_group_physical;

  /// No description provided for @common_aliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get common_aliases;

  /// No description provided for @common_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get common_description;

  /// No description provided for @common_stash_id.
  ///
  /// In en, this message translates to:
  /// **'Stash ID'**
  String get common_stash_id;

  /// No description provided for @filter_ignore_auto_tag.
  ///
  /// In en, this message translates to:
  /// **'Ignore auto tag'**
  String get filter_ignore_auto_tag;

  /// No description provided for @tags_field_sort_name.
  ///
  /// In en, this message translates to:
  /// **'Sort Name'**
  String get tags_field_sort_name;

  /// No description provided for @tags_field_parent_tags.
  ///
  /// In en, this message translates to:
  /// **'Parent Tags'**
  String get tags_field_parent_tags;

  /// No description provided for @tags_field_child_tags.
  ///
  /// In en, this message translates to:
  /// **'Sub-Tags'**
  String get tags_field_child_tags;

  /// No description provided for @tags_field_parent_count.
  ///
  /// In en, this message translates to:
  /// **'Parent Tag Count'**
  String get tags_field_parent_count;

  /// No description provided for @tags_field_child_count.
  ///
  /// In en, this message translates to:
  /// **'Sub-Tag Count'**
  String get tags_field_child_count;

  /// No description provided for @groups_field_containing_groups.
  ///
  /// In en, this message translates to:
  /// **'Containing Groups'**
  String get groups_field_containing_groups;

  /// No description provided for @groups_field_sub_groups.
  ///
  /// In en, this message translates to:
  /// **'Sub-Groups'**
  String get groups_field_sub_groups;

  /// No description provided for @groups_field_containing_group_count.
  ///
  /// In en, this message translates to:
  /// **'Containing Group Count'**
  String get groups_field_containing_group_count;

  /// No description provided for @groups_field_front_image.
  ///
  /// In en, this message translates to:
  /// **'Front Image'**
  String get groups_field_front_image;

  /// No description provided for @groups_field_back_image.
  ///
  /// In en, this message translates to:
  /// **'Back Image'**
  String get groups_field_back_image;

  /// No description provided for @filter_equals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get filter_equals;

  /// No description provided for @filter_not_equals.
  ///
  /// In en, this message translates to:
  /// **'Not Equals'**
  String get filter_not_equals;

  /// No description provided for @filter_greater_than.
  ///
  /// In en, this message translates to:
  /// **'Greater Than'**
  String get filter_greater_than;

  /// No description provided for @filter_less_than.
  ///
  /// In en, this message translates to:
  /// **'Less Than'**
  String get filter_less_than;

  /// No description provided for @filter_includes.
  ///
  /// In en, this message translates to:
  /// **'Includes'**
  String get filter_includes;

  /// No description provided for @filter_excludes.
  ///
  /// In en, this message translates to:
  /// **'Excludes'**
  String get filter_excludes;

  /// No description provided for @filter_includes_all.
  ///
  /// In en, this message translates to:
  /// **'Includes All'**
  String get filter_includes_all;

  /// No description provided for @filter_is_null.
  ///
  /// In en, this message translates to:
  /// **'Is Null'**
  String get filter_is_null;

  /// No description provided for @filter_not_null.
  ///
  /// In en, this message translates to:
  /// **'Not Null'**
  String get filter_not_null;

  /// No description provided for @filter_matches_regex.
  ///
  /// In en, this message translates to:
  /// **'Matches Regex'**
  String get filter_matches_regex;

  /// No description provided for @filter_not_matches_regex.
  ///
  /// In en, this message translates to:
  /// **'Does Not Match Regex'**
  String get filter_not_matches_regex;

  /// No description provided for @filter_between.
  ///
  /// In en, this message translates to:
  /// **'Between'**
  String get filter_between;

  /// No description provided for @filter_not_between.
  ///
  /// In en, this message translates to:
  /// **'Not Between'**
  String get filter_not_between;

  /// No description provided for @filter_value_secondary.
  ///
  /// In en, this message translates to:
  /// **'Second Value'**
  String get filter_value_secondary;

  /// No description provided for @images_resolution_title.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get images_resolution_title;

  /// No description provided for @resolution_filter_four_k.
  ///
  /// In en, this message translates to:
  /// **'4K'**
  String get resolution_filter_four_k;

  /// No description provided for @resolution_filter_full_hd.
  ///
  /// In en, this message translates to:
  /// **'FHD'**
  String get resolution_filter_full_hd;

  /// No description provided for @resolution_filter_standard_hd.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get resolution_filter_standard_hd;

  /// No description provided for @resolution_filter_standard.
  ///
  /// In en, this message translates to:
  /// **'SD'**
  String get resolution_filter_standard;

  /// No description provided for @resolution_144p.
  ///
  /// In en, this message translates to:
  /// **'144p'**
  String get resolution_144p;

  /// No description provided for @resolution_240p.
  ///
  /// In en, this message translates to:
  /// **'240p'**
  String get resolution_240p;

  /// No description provided for @resolution_360p.
  ///
  /// In en, this message translates to:
  /// **'360p'**
  String get resolution_360p;

  /// No description provided for @resolution_480p.
  ///
  /// In en, this message translates to:
  /// **'480p'**
  String get resolution_480p;

  /// No description provided for @resolution_540p.
  ///
  /// In en, this message translates to:
  /// **'540p'**
  String get resolution_540p;

  /// No description provided for @resolution_720p.
  ///
  /// In en, this message translates to:
  /// **'720p'**
  String get resolution_720p;

  /// No description provided for @resolution_1080p.
  ///
  /// In en, this message translates to:
  /// **'1080p'**
  String get resolution_1080p;

  /// No description provided for @resolution_1440p.
  ///
  /// In en, this message translates to:
  /// **'1440p'**
  String get resolution_1440p;

  /// No description provided for @resolution_1920p.
  ///
  /// In en, this message translates to:
  /// **'1920p'**
  String get resolution_1920p;

  /// No description provided for @resolution_2160p.
  ///
  /// In en, this message translates to:
  /// **'4K (2160p)'**
  String get resolution_2160p;

  /// No description provided for @resolution_4320p.
  ///
  /// In en, this message translates to:
  /// **'8K (4320p)'**
  String get resolution_4320p;

  /// No description provided for @images_orientation_title.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get images_orientation_title;

  /// No description provided for @common_or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get common_or;

  /// No description provided for @scrape_from_url.
  ///
  /// In en, this message translates to:
  /// **'Scrape from URL'**
  String get scrape_from_url;

  /// No description provided for @scenes_phash_started.
  ///
  /// In en, this message translates to:
  /// **'pHash generation started'**
  String get scenes_phash_started;

  /// No description provided for @scenes_phash_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate phash: {error}'**
  String scenes_phash_failed(Object error);

  /// No description provided for @details_failed_update_studio.
  ///
  /// In en, this message translates to:
  /// **'Failed to update studio: {error}'**
  String details_failed_update_studio(Object error);

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_customize.
  ///
  /// In en, this message translates to:
  /// **'Customize StashFlow'**
  String get settings_customize;

  /// No description provided for @settings_customize_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tune playback, appearance, layout, and support tools from one place.'**
  String get settings_customize_subtitle;

  /// No description provided for @settings_core_section.
  ///
  /// In en, this message translates to:
  /// **'Core settings'**
  String get settings_core_section;

  /// No description provided for @settings_core_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Most-used configuration pages'**
  String get settings_core_subtitle;

  /// No description provided for @settings_server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get settings_server;

  /// No description provided for @settings_server_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Connection and API configuration'**
  String get settings_server_subtitle;

  /// No description provided for @settings_playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get settings_playback;

  /// No description provided for @settings_playback_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Player behavior and interactions'**
  String get settings_playback_subtitle;

  /// No description provided for @settings_keyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get settings_keyboard;

  /// No description provided for @settings_keyboard_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Customizable shortcuts and hotkeys'**
  String get settings_keyboard_subtitle;

  /// No description provided for @settings_keyboard_title.
  ///
  /// In en, this message translates to:
  /// **'Keyboard Shortcuts'**
  String get settings_keyboard_title;

  /// No description provided for @settings_keyboard_reset_defaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get settings_keyboard_reset_defaults;

  /// No description provided for @settings_keyboard_not_bound.
  ///
  /// In en, this message translates to:
  /// **'Not bound'**
  String get settings_keyboard_not_bound;

  /// No description provided for @settings_keyboard_volume_up.
  ///
  /// In en, this message translates to:
  /// **'Volume Up'**
  String get settings_keyboard_volume_up;

  /// No description provided for @settings_keyboard_volume_down.
  ///
  /// In en, this message translates to:
  /// **'Volume Down'**
  String get settings_keyboard_volume_down;

  /// No description provided for @settings_keyboard_toggle_mute.
  ///
  /// In en, this message translates to:
  /// **'Toggle Mute'**
  String get settings_keyboard_toggle_mute;

  /// No description provided for @settings_keyboard_toggle_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Toggle Fullscreen'**
  String get settings_keyboard_toggle_fullscreen;

  /// No description provided for @settings_keyboard_next_scene.
  ///
  /// In en, this message translates to:
  /// **'Next Scene'**
  String get settings_keyboard_next_scene;

  /// No description provided for @settings_keyboard_prev_scene.
  ///
  /// In en, this message translates to:
  /// **'Previous Scene'**
  String get settings_keyboard_prev_scene;

  /// No description provided for @settings_keyboard_increase_speed.
  ///
  /// In en, this message translates to:
  /// **'Increase Playback Speed'**
  String get settings_keyboard_increase_speed;

  /// No description provided for @settings_keyboard_decrease_speed.
  ///
  /// In en, this message translates to:
  /// **'Decrease Playback Speed'**
  String get settings_keyboard_decrease_speed;

  /// No description provided for @settings_keyboard_reset_speed.
  ///
  /// In en, this message translates to:
  /// **'Reset Playback Speed'**
  String get settings_keyboard_reset_speed;

  /// No description provided for @settings_keyboard_close_player.
  ///
  /// In en, this message translates to:
  /// **'Close Player'**
  String get settings_keyboard_close_player;

  /// No description provided for @settings_keyboard_next_image.
  ///
  /// In en, this message translates to:
  /// **'Next Image'**
  String get settings_keyboard_next_image;

  /// No description provided for @settings_keyboard_prev_image.
  ///
  /// In en, this message translates to:
  /// **'Previous Image'**
  String get settings_keyboard_prev_image;

  /// No description provided for @settings_keyboard_go_back.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get settings_keyboard_go_back;

  /// No description provided for @settings_keyboard_play_pause_desc.
  ///
  /// In en, this message translates to:
  /// **'Toggle between playing and pausing video'**
  String get settings_keyboard_play_pause_desc;

  /// No description provided for @settings_keyboard_seek_forward_5_desc.
  ///
  /// In en, this message translates to:
  /// **'Jump forward by 5 seconds'**
  String get settings_keyboard_seek_forward_5_desc;

  /// No description provided for @settings_keyboard_seek_backward_5_desc.
  ///
  /// In en, this message translates to:
  /// **'Jump backward by 5 seconds'**
  String get settings_keyboard_seek_backward_5_desc;

  /// No description provided for @settings_keyboard_seek_forward_10_desc.
  ///
  /// In en, this message translates to:
  /// **'Jump forward by 10 seconds'**
  String get settings_keyboard_seek_forward_10_desc;

  /// No description provided for @settings_keyboard_seek_backward_10_desc.
  ///
  /// In en, this message translates to:
  /// **'Jump backward by 10 seconds'**
  String get settings_keyboard_seek_backward_10_desc;

  /// No description provided for @settings_keyboard_global_section.
  ///
  /// In en, this message translates to:
  /// **'Global Navigation'**
  String get settings_keyboard_global_section;

  /// No description provided for @settings_keyboard_video_section.
  ///
  /// In en, this message translates to:
  /// **'Video Player'**
  String get settings_keyboard_video_section;

  /// No description provided for @settings_keyboard_image_section.
  ///
  /// In en, this message translates to:
  /// **'Image Viewer'**
  String get settings_keyboard_image_section;

  /// No description provided for @settings_keyboard_next_tab.
  ///
  /// In en, this message translates to:
  /// **'Next Tab'**
  String get settings_keyboard_next_tab;

  /// No description provided for @settings_keyboard_previous_tab.
  ///
  /// In en, this message translates to:
  /// **'Previous Tab'**
  String get settings_keyboard_previous_tab;

  /// No description provided for @settings_keyboard_tab_number.
  ///
  /// In en, this message translates to:
  /// **'Tab {number}'**
  String settings_keyboard_tab_number(int number);

  /// No description provided for @settings_keyboard_first_image.
  ///
  /// In en, this message translates to:
  /// **'First Image'**
  String get settings_keyboard_first_image;

  /// No description provided for @settings_keyboard_last_image.
  ///
  /// In en, this message translates to:
  /// **'Last Image'**
  String get settings_keyboard_last_image;

  /// No description provided for @settings_keyboard_close_image.
  ///
  /// In en, this message translates to:
  /// **'Close Image Viewer'**
  String get settings_keyboard_close_image;

  /// No description provided for @settings_keyboard_unbind.
  ///
  /// In en, this message translates to:
  /// **'Unbind shortcut'**
  String get settings_keyboard_unbind;

  /// No description provided for @settings_keyboard_reset_confirm_title.
  ///
  /// In en, this message translates to:
  /// **'Reset keyboard shortcuts?'**
  String get settings_keyboard_reset_confirm_title;

  /// No description provided for @settings_keyboard_reset_confirm_body.
  ///
  /// In en, this message translates to:
  /// **'All custom keyboard shortcuts will be replaced with the defaults.'**
  String get settings_keyboard_reset_confirm_body;

  /// No description provided for @settings_keyboard_reserved.
  ///
  /// In en, this message translates to:
  /// **'This shortcut is reserved by the browser or operating system.'**
  String get settings_keyboard_reserved;

  /// No description provided for @settings_keyboard_tab_reserved.
  ///
  /// In en, this message translates to:
  /// **'Tab is reserved for keyboard focus navigation.'**
  String get settings_keyboard_tab_reserved;

  /// No description provided for @settings_keyboard_conflict_moved.
  ///
  /// In en, this message translates to:
  /// **'Shortcut moved from {action}.'**
  String settings_keyboard_conflict_moved(String action);

  /// No description provided for @settings_appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settings_appearance;

  /// No description provided for @settings_appearance_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme and colors'**
  String get settings_appearance_subtitle;

  /// No description provided for @settings_interface.
  ///
  /// In en, this message translates to:
  /// **'Interface'**
  String get settings_interface;

  /// No description provided for @settings_interface_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Navigation and layout defaults'**
  String get settings_interface_subtitle;

  /// No description provided for @settings_support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settings_support;

  /// No description provided for @settings_support_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics and about'**
  String get settings_support_subtitle;

  /// No description provided for @settings_develop.
  ///
  /// In en, this message translates to:
  /// **'Develop'**
  String get settings_develop;

  /// No description provided for @settings_develop_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced tools and overrides'**
  String get settings_develop_subtitle;

  /// No description provided for @settings_appearance_title.
  ///
  /// In en, this message translates to:
  /// **'Appearance Settings'**
  String get settings_appearance_title;

  /// No description provided for @settings_appearance_theme_mode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get settings_appearance_theme_mode;

  /// No description provided for @settings_appearance_theme_mode_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app follows brightness changes'**
  String get settings_appearance_theme_mode_subtitle;

  /// No description provided for @settings_appearance_theme_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settings_appearance_theme_system;

  /// No description provided for @settings_appearance_theme_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settings_appearance_theme_light;

  /// No description provided for @settings_appearance_theme_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settings_appearance_theme_dark;

  /// No description provided for @settings_appearance_primary_color.
  ///
  /// In en, this message translates to:
  /// **'Primary Color'**
  String get settings_appearance_primary_color;

  /// No description provided for @settings_appearance_primary_color_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a seed color for the Material 3 palette'**
  String get settings_appearance_primary_color_subtitle;

  /// No description provided for @settings_appearance_advanced_theming.
  ///
  /// In en, this message translates to:
  /// **'Advanced Theming'**
  String get settings_appearance_advanced_theming;

  /// No description provided for @settings_appearance_advanced_theming_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Optimizations for specific screen types'**
  String get settings_appearance_advanced_theming_subtitle;

  /// No description provided for @settings_appearance_true_black.
  ///
  /// In en, this message translates to:
  /// **'True Black (AMOLED)'**
  String get settings_appearance_true_black;

  /// No description provided for @settings_appearance_true_black_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Use pure black backgrounds in dark mode to save battery on OLED screens'**
  String get settings_appearance_true_black_subtitle;

  /// No description provided for @settings_appearance_custom_hex.
  ///
  /// In en, this message translates to:
  /// **'Custom Hex Color'**
  String get settings_appearance_custom_hex;

  /// No description provided for @settings_appearance_color_hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get settings_appearance_color_hue;

  /// No description provided for @settings_appearance_color_saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get settings_appearance_color_saturation;

  /// No description provided for @settings_appearance_color_brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get settings_appearance_color_brightness;

  /// No description provided for @settings_appearance_custom_hex_helper.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit RGB or 8-digit ARGB hex'**
  String get settings_appearance_custom_hex_helper;

  /// No description provided for @settings_appearance_font_family.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get settings_appearance_font_family;

  /// No description provided for @settings_appearance_font_family_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app font family'**
  String get settings_appearance_font_family_subtitle;

  /// No description provided for @settings_appearance_font_system.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settings_appearance_font_system;

  /// No description provided for @settings_appearance_font_serif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get settings_appearance_font_serif;

  /// No description provided for @settings_appearance_font_monospace.
  ///
  /// In en, this message translates to:
  /// **'Monospace'**
  String get settings_appearance_font_monospace;

  /// No description provided for @settings_appearance_font_manrope.
  ///
  /// In en, this message translates to:
  /// **'Manrope'**
  String get settings_appearance_font_manrope;

  /// No description provided for @settings_appearance_font_outfit.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get settings_appearance_font_outfit;

  /// No description provided for @settings_appearance_font_space_grotesk.
  ///
  /// In en, this message translates to:
  /// **'Space Grotesk'**
  String get settings_appearance_font_space_grotesk;

  /// No description provided for @settings_appearance_font_inter.
  ///
  /// In en, this message translates to:
  /// **'Inter'**
  String get settings_appearance_font_inter;

  /// No description provided for @settings_appearance_font_lora.
  ///
  /// In en, this message translates to:
  /// **'Lora'**
  String get settings_appearance_font_lora;

  /// No description provided for @settings_appearance_font_jetbrains_mono.
  ///
  /// In en, this message translates to:
  /// **'JetBrains Mono'**
  String get settings_appearance_font_jetbrains_mono;

  /// No description provided for @settings_appearance_font_size.
  ///
  /// In en, this message translates to:
  /// **'Global UI Scale'**
  String get settings_appearance_font_size;

  /// No description provided for @settings_appearance_font_size_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Scale typography and spacing proportionally'**
  String get settings_appearance_font_size_subtitle;

  /// No description provided for @settings_interface_title.
  ///
  /// In en, this message translates to:
  /// **'Interface Settings'**
  String get settings_interface_title;

  /// No description provided for @settings_interface_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_interface_language;

  /// No description provided for @settings_interface_language_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite the default system language'**
  String get settings_interface_language_subtitle;

  /// No description provided for @settings_interface_app_language.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settings_interface_app_language;

  /// No description provided for @settings_interface_navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get settings_interface_navigation;

  /// No description provided for @settings_interface_navigation_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Visibility of global navigation shortcuts'**
  String get settings_interface_navigation_subtitle;

  /// No description provided for @settings_interface_show_random.
  ///
  /// In en, this message translates to:
  /// **'Show random navigation buttons'**
  String get settings_interface_show_random;

  /// No description provided for @settings_interface_show_random_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the floating random-navigation buttons on list and details pages'**
  String get settings_interface_show_random_subtitle;

  /// No description provided for @settings_interface_auto_hide_app_bar.
  ///
  /// In en, this message translates to:
  /// **'Hide top app bar while scrolling'**
  String get settings_interface_auto_hide_app_bar;

  /// No description provided for @settings_interface_auto_hide_app_bar_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide when scrolling down and show again when scrolling up.'**
  String get settings_interface_auto_hide_app_bar_subtitle;

  /// No description provided for @settings_interface_show_scene_metadata_section.
  ///
  /// In en, this message translates to:
  /// **'Show scene metadata section'**
  String get settings_interface_show_scene_metadata_section;

  /// No description provided for @settings_interface_hide_scene_metadata.
  ///
  /// In en, this message translates to:
  /// **'Hide scene metadata by default'**
  String get settings_interface_hide_scene_metadata;

  /// No description provided for @settings_interface_show_scene_progress.
  ///
  /// In en, this message translates to:
  /// **'Show scene playback progress'**
  String get settings_interface_show_scene_progress;

  /// No description provided for @settings_interface_show_scene_progress_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the saved playback position below scene thumbnails.'**
  String get settings_interface_show_scene_progress_subtitle;

  /// No description provided for @scene_playback_progress.
  ///
  /// In en, this message translates to:
  /// **'Playback progress'**
  String get scene_playback_progress;

  /// No description provided for @settings_interface_hide_scene_metadata_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show technical scene metadata only when requested.'**
  String get settings_interface_hide_scene_metadata_subtitle;

  /// No description provided for @settings_interface_random_scene_filter.
  ///
  /// In en, this message translates to:
  /// **'Respect active filters for random scene'**
  String get settings_interface_random_scene_filter;

  /// No description provided for @settings_interface_random_scene_filter_subtitle.
  ///
  /// In en, this message translates to:
  /// **'When enabled, random scene navigation uses the current scene filters.'**
  String get settings_interface_random_scene_filter_subtitle;

  /// No description provided for @settings_interface_main_pages_gravity_orientation.
  ///
  /// In en, this message translates to:
  /// **'Gravity-controlled orientation (main pages)'**
  String get settings_interface_main_pages_gravity_orientation;

  /// No description provided for @settings_interface_main_pages_gravity_orientation_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow main pages to rotate using the device sensor. Fullscreen video playback follows its own orientation settings.'**
  String get settings_interface_main_pages_gravity_orientation_subtitle;

  /// No description provided for @settings_interface_show_edit.
  ///
  /// In en, this message translates to:
  /// **'Show Edit Button'**
  String get settings_interface_show_edit;

  /// No description provided for @settings_interface_show_edit_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable the edit button on the scene details page'**
  String get settings_interface_show_edit_subtitle;

  /// No description provided for @settings_interface_use_actual_scene_video_miniplayer.
  ///
  /// In en, this message translates to:
  /// **'Use actual scene video in miniplayer'**
  String get settings_interface_use_actual_scene_video_miniplayer;

  /// No description provided for @settings_interface_use_actual_scene_video_miniplayer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the live scene video surface instead of the scene screenshot when playback is active.'**
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle;

  /// No description provided for @details_show_metadata.
  ///
  /// In en, this message translates to:
  /// **'Show metadata'**
  String get details_show_metadata;

  /// No description provided for @settings_interface_entity_image_filtering.
  ///
  /// In en, this message translates to:
  /// **'Entity image filtering'**
  String get settings_interface_entity_image_filtering;

  /// No description provided for @settings_interface_entity_image_filtering_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose whether entity image pages match image metadata or related galleries.'**
  String get settings_interface_entity_image_filtering_subtitle;

  /// No description provided for @settings_interface_entity_image_filtering_direct.
  ///
  /// In en, this message translates to:
  /// **'Direct entity'**
  String get settings_interface_entity_image_filtering_direct;

  /// No description provided for @settings_interface_entity_image_filtering_galleries.
  ///
  /// In en, this message translates to:
  /// **'Related galleries'**
  String get settings_interface_entity_image_filtering_galleries;

  /// No description provided for @settings_interface_customize_tabs.
  ///
  /// In en, this message translates to:
  /// **'Customize Tabs'**
  String get settings_interface_customize_tabs;

  /// No description provided for @settings_interface_customize_tabs_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder or hide navigation menu items'**
  String get settings_interface_customize_tabs_subtitle;

  /// No description provided for @settings_interface_detail_strips.
  ///
  /// In en, this message translates to:
  /// **'Arrange Details Pages'**
  String get settings_interface_detail_strips;

  /// No description provided for @settings_interface_detail_strips_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder the horizontal rows on each details page'**
  String get settings_interface_detail_strips_subtitle;

  /// No description provided for @settings_interface_scenes_layout.
  ///
  /// In en, this message translates to:
  /// **'Scenes Layout'**
  String get settings_interface_scenes_layout;

  /// No description provided for @settings_interface_scenes_layout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Default browsing mode for scenes'**
  String get settings_interface_scenes_layout_subtitle;

  /// No description provided for @settings_interface_galleries_layout.
  ///
  /// In en, this message translates to:
  /// **'Galleries Layout'**
  String get settings_interface_galleries_layout;

  /// No description provided for @settings_interface_galleries_layout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Default browsing mode for galleries'**
  String get settings_interface_galleries_layout_subtitle;

  /// No description provided for @settings_interface_max_performer_avatars.
  ///
  /// In en, this message translates to:
  /// **'Max Performer Avatars'**
  String get settings_interface_max_performer_avatars;

  /// No description provided for @settings_interface_max_performer_avatars_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of performer avatars to show in the scene card.'**
  String get settings_interface_max_performer_avatars_subtitle;

  /// No description provided for @settings_interface_show_performer_avatars.
  ///
  /// In en, this message translates to:
  /// **'Show Performer Avatars'**
  String get settings_interface_show_performer_avatars;

  /// No description provided for @settings_interface_show_performer_avatars_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display performer icons on scene cards across all platforms.'**
  String get settings_interface_show_performer_avatars_subtitle;

  /// No description provided for @settings_interface_performer_avatar_size.
  ///
  /// In en, this message translates to:
  /// **'Performer Avatar Size'**
  String get settings_interface_performer_avatar_size;

  /// No description provided for @settings_interface_layout_default.
  ///
  /// In en, this message translates to:
  /// **'Default Layout'**
  String get settings_interface_layout_default;

  /// No description provided for @settings_interface_layout_default_desc.
  ///
  /// In en, this message translates to:
  /// **'Choose the default layout for the page'**
  String get settings_interface_layout_default_desc;

  /// No description provided for @settings_interface_layout_grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get settings_interface_layout_grid;

  /// No description provided for @settings_interface_layout_tiktok.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get settings_interface_layout_tiktok;

  /// No description provided for @settings_interface_scene_details_layout.
  ///
  /// In en, this message translates to:
  /// **'Scene Details Layout'**
  String get settings_interface_scene_details_layout;

  /// No description provided for @settings_interface_scene_details_layout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Layout of scene pages when there is room for two columns. The theater mode button in the player also changes this.'**
  String get settings_interface_scene_details_layout_subtitle;

  /// No description provided for @settings_interface_scene_details_two_columns.
  ///
  /// In en, this message translates to:
  /// **'Two columns'**
  String get settings_interface_scene_details_two_columns;

  /// No description provided for @scene_view_mode_prompt_title.
  ///
  /// In en, this message translates to:
  /// **'Choose a scene view'**
  String get scene_view_mode_prompt_title;

  /// No description provided for @scene_view_mode_prompt_grid_desc.
  ///
  /// In en, this message translates to:
  /// **'Scenes in a two-column grid.'**
  String get scene_view_mode_prompt_grid_desc;

  /// No description provided for @scene_view_mode_prompt_feed_desc.
  ///
  /// In en, this message translates to:
  /// **'One scene at a time in an endless, swipeable feed.'**
  String get scene_view_mode_prompt_feed_desc;

  /// No description provided for @scene_view_mode_prompt_settings_hint.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings › Interface Settings.'**
  String get scene_view_mode_prompt_settings_hint;

  /// No description provided for @onboarding_got_it.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get onboarding_got_it;

  /// No description provided for @onboarding_gallery_images_title.
  ///
  /// In en, this message translates to:
  /// **'Browsing images'**
  String get onboarding_gallery_images_title;

  /// No description provided for @onboarding_gallery_images_button.
  ///
  /// In en, this message translates to:
  /// **'Use the image button in the action bar at the bottom of Galleries to see every image in one list.'**
  String get onboarding_gallery_images_button;

  /// No description provided for @onboarding_gallery_images_button_tv.
  ///
  /// In en, this message translates to:
  /// **'Select the image button in the toolbar at the top of Galleries to see every image in one list.'**
  String get onboarding_gallery_images_button_tv;

  /// No description provided for @onboarding_gallery_images_details.
  ///
  /// In en, this message translates to:
  /// **'Performer, studio, and tag pages show a row of their images too. Choose View all to see the rest.'**
  String get onboarding_gallery_images_details;

  /// No description provided for @onboarding_gallery_images_tabs.
  ///
  /// In en, this message translates to:
  /// **'Prefer images to galleries? Show the Images tab in Settings › Interface › Customize Tabs.'**
  String get onboarding_gallery_images_tabs;

  /// No description provided for @onboarding_grid_title.
  ///
  /// In en, this message translates to:
  /// **'Browsing scenes'**
  String get onboarding_grid_title;

  /// No description provided for @onboarding_grid_long_press.
  ///
  /// In en, this message translates to:
  /// **'Long press a scene card to see its details and actions.'**
  String get onboarding_grid_long_press;

  /// No description provided for @onboarding_feed_title.
  ///
  /// In en, this message translates to:
  /// **'Using the feed'**
  String get onboarding_feed_title;

  /// No description provided for @onboarding_feed_long_press.
  ///
  /// In en, this message translates to:
  /// **'Long press the video to fast-forward. Slide up while holding to go even faster.'**
  String get onboarding_feed_long_press;

  /// No description provided for @onboarding_feed_title_tap.
  ///
  /// In en, this message translates to:
  /// **'Tap the title to hide the controls. Tap the video to bring them back.'**
  String get onboarding_feed_title_tap;

  /// No description provided for @onboarding_feed_chevron.
  ///
  /// In en, this message translates to:
  /// **'Tap the up arrow to show more actions.'**
  String get onboarding_feed_chevron;

  /// No description provided for @onboarding_details_title.
  ///
  /// In en, this message translates to:
  /// **'Watching a scene'**
  String get onboarding_details_title;

  /// No description provided for @onboarding_details_swipe_title.
  ///
  /// In en, this message translates to:
  /// **'Swipe the title left or right to go to the previous or next scene.'**
  String get onboarding_details_swipe_title;

  /// No description provided for @onboarding_image_title.
  ///
  /// In en, this message translates to:
  /// **'Choose a swipe direction'**
  String get onboarding_image_title;

  /// No description provided for @settings_develop_reset_onboarding.
  ///
  /// In en, this message translates to:
  /// **'Reset First-Run Tips'**
  String get settings_develop_reset_onboarding;

  /// No description provided for @settings_develop_reset_onboarding_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the one-time tips and choices again.'**
  String get settings_develop_reset_onboarding_subtitle;

  /// No description provided for @settings_develop_reset_onboarding_done.
  ///
  /// In en, this message translates to:
  /// **'First-run tips will show again.'**
  String get settings_develop_reset_onboarding_done;

  /// No description provided for @settings_interface_grid_columns.
  ///
  /// In en, this message translates to:
  /// **'Grid Columns'**
  String get settings_interface_grid_columns;

  /// No description provided for @settings_interface_image_viewer.
  ///
  /// In en, this message translates to:
  /// **'Image Viewer'**
  String get settings_interface_image_viewer;

  /// No description provided for @settings_interface_image_viewer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure fullscreen image browsing behavior'**
  String get settings_interface_image_viewer_subtitle;

  /// No description provided for @settings_interface_swipe_direction.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen Swipe Direction'**
  String get settings_interface_swipe_direction;

  /// No description provided for @settings_interface_swipe_direction_desc.
  ///
  /// In en, this message translates to:
  /// **'Choose how images advance in fullscreen mode'**
  String get settings_interface_swipe_direction_desc;

  /// No description provided for @settings_interface_swipe_vertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get settings_interface_swipe_vertical;

  /// No description provided for @settings_interface_swipe_horizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get settings_interface_swipe_horizontal;

  /// No description provided for @settings_interface_waterfall_columns.
  ///
  /// In en, this message translates to:
  /// **'Waterfall Grid Columns'**
  String get settings_interface_waterfall_columns;

  /// No description provided for @settings_interface_performer_layouts_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Media and gallery defaults for performers'**
  String get settings_interface_performer_layouts_subtitle;

  /// No description provided for @settings_interface_studio_layouts_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Media and gallery defaults for studios'**
  String get settings_interface_studio_layouts_subtitle;

  /// No description provided for @settings_interface_tag_layouts_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Media and gallery defaults for tags'**
  String get settings_interface_tag_layouts_subtitle;

  /// No description provided for @settings_server_title.
  ///
  /// In en, this message translates to:
  /// **'Server Settings'**
  String get settings_server_title;

  /// No description provided for @settings_server_status.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get settings_server_status;

  /// No description provided for @settings_server_status_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Live connectivity against the configured server'**
  String get settings_server_status_subtitle;

  /// No description provided for @settings_server_details.
  ///
  /// In en, this message translates to:
  /// **'Server Details'**
  String get settings_server_details;

  /// No description provided for @settings_server_details_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure endpoint and authentication method'**
  String get settings_server_details_subtitle;

  /// No description provided for @settings_server_url.
  ///
  /// In en, this message translates to:
  /// **'Stash URL'**
  String get settings_server_url;

  /// No description provided for @settings_server_url_helper.
  ///
  /// In en, this message translates to:
  /// **'Enter the URL of your Stash server. If configured with a custom path, include it here.'**
  String get settings_server_url_helper;

  /// No description provided for @settings_server_url_example.
  ///
  /// In en, this message translates to:
  /// **'http://192.168.1.100:9999'**
  String get settings_server_url_example;

  /// No description provided for @settings_server_login_failed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get settings_server_login_failed;

  /// No description provided for @settings_server_auth_method.
  ///
  /// In en, this message translates to:
  /// **'Authentication Method'**
  String get settings_server_auth_method;

  /// No description provided for @settings_server_allow_self_signed.
  ///
  /// In en, this message translates to:
  /// **'Allow self-signed HTTPS certificates'**
  String get settings_server_allow_self_signed;

  /// No description provided for @settings_server_auth_apikey.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get settings_server_auth_apikey;

  /// No description provided for @settings_server_auth_password.
  ///
  /// In en, this message translates to:
  /// **'Username and password'**
  String get settings_server_auth_password;

  /// No description provided for @settings_server_auth_password_desc.
  ///
  /// In en, this message translates to:
  /// **'Recommended: use your Stash username and password.'**
  String get settings_server_auth_password_desc;

  /// No description provided for @settings_server_auth_apikey_desc.
  ///
  /// In en, this message translates to:
  /// **'Use API key for static-token authentication.'**
  String get settings_server_auth_apikey_desc;

  /// No description provided for @settings_server_username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get settings_server_username;

  /// No description provided for @settings_server_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settings_server_password;

  /// No description provided for @settings_server_login_test.
  ///
  /// In en, this message translates to:
  /// **'Login & Test'**
  String get settings_server_login_test;

  /// No description provided for @settings_server_test.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get settings_server_test;

  /// No description provided for @settings_server_logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get settings_server_logout;

  /// No description provided for @settings_server_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear Settings'**
  String get settings_server_clear;

  /// No description provided for @settings_server_connected.
  ///
  /// In en, this message translates to:
  /// **'Connected (Stash {version})'**
  String settings_server_connected(String version);

  /// No description provided for @settings_server_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking connection...'**
  String get settings_server_checking;

  /// No description provided for @settings_server_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String settings_server_failed(String error);

  /// No description provided for @settings_server_invalid_url.
  ///
  /// In en, this message translates to:
  /// **'Invalid server URL'**
  String get settings_server_invalid_url;

  /// No description provided for @settings_server_resolve_error.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve server URL. Check host, port, and credentials.'**
  String get settings_server_resolve_error;

  /// No description provided for @settings_server_logout_confirm.
  ///
  /// In en, this message translates to:
  /// **'Logged out and cookies cleared.'**
  String get settings_server_logout_confirm;

  /// No description provided for @settings_server_profile_add.
  ///
  /// In en, this message translates to:
  /// **'Add Profile'**
  String get settings_server_profile_add;

  /// No description provided for @settings_server_profile_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get settings_server_profile_edit;

  /// No description provided for @settings_server_profile_name.
  ///
  /// In en, this message translates to:
  /// **'Profile Name'**
  String get settings_server_profile_name;

  /// No description provided for @settings_server_profile_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete Profile'**
  String get settings_server_profile_delete;

  /// No description provided for @settings_server_profile_delete_confirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this profile? This action cannot be undone.'**
  String get settings_server_profile_delete_confirm;

  /// No description provided for @settings_server_profile_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settings_server_profile_active;

  /// No description provided for @settings_server_timeout.
  ///
  /// In en, this message translates to:
  /// **'Request timeout'**
  String get settings_server_timeout;

  /// No description provided for @settings_server_timeout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How long to wait for the server to answer. Raise it if pages fail to load on a slow server.'**
  String get settings_server_timeout_subtitle;

  /// No description provided for @settings_server_redirect_check.
  ///
  /// In en, this message translates to:
  /// **'Check video redirects'**
  String get settings_server_redirect_check;

  /// No description provided for @settings_server_redirect_check_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Before a video opens, check if its address leads to another site, so your sign-in isn\'t sent there. Turn off to start videos faster, but only if you trust where your server redirects.'**
  String get settings_server_redirect_check_subtitle;

  /// No description provided for @settings_server_profile_empty.
  ///
  /// In en, this message translates to:
  /// **'No server profiles configured'**
  String get settings_server_profile_empty;

  /// No description provided for @settings_server_profiles.
  ///
  /// In en, this message translates to:
  /// **'Server Profiles'**
  String get settings_server_profiles;

  /// No description provided for @settings_server_profiles_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage multiple Stash server connections'**
  String get settings_server_profiles_subtitle;

  /// No description provided for @settings_server_auth_status_logging_in.
  ///
  /// In en, this message translates to:
  /// **'Authentication status: logging in...'**
  String get settings_server_auth_status_logging_in;

  /// No description provided for @settings_server_auth_status_logged_in.
  ///
  /// In en, this message translates to:
  /// **'Authentication status: logged in'**
  String get settings_server_auth_status_logged_in;

  /// No description provided for @settings_server_auth_status_logged_out.
  ///
  /// In en, this message translates to:
  /// **'Authentication status: logged out'**
  String get settings_server_auth_status_logged_out;

  /// No description provided for @settings_playback_title.
  ///
  /// In en, this message translates to:
  /// **'Playback Settings'**
  String get settings_playback_title;

  /// No description provided for @settings_playback_behavior.
  ///
  /// In en, this message translates to:
  /// **'Playback behavior'**
  String get settings_playback_behavior;

  /// No description provided for @settings_playback_behavior_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Default playback and background handling'**
  String get settings_playback_behavior_subtitle;

  /// No description provided for @settings_playback_feed_random.
  ///
  /// In en, this message translates to:
  /// **'Start feed at a random position'**
  String get settings_playback_feed_random;

  /// No description provided for @settings_playback_feed_random_subtitle.
  ///
  /// In en, this message translates to:
  /// **'When playing scenes in Feed mode, start from a random position between 0% and 90% of the video length'**
  String get settings_playback_feed_random_subtitle;

  /// No description provided for @settings_playback_resume_position.
  ///
  /// In en, this message translates to:
  /// **'Resume from last playing position'**
  String get settings_playback_resume_position;

  /// No description provided for @settings_playback_resume_position_subtitle.
  ///
  /// In en, this message translates to:
  /// **'When opening a video, automatically resume from where you left off'**
  String get settings_playback_resume_position_subtitle;

  /// No description provided for @settings_playback_controls_auto_hide.
  ///
  /// In en, this message translates to:
  /// **'Player controls auto-hide delay'**
  String get settings_playback_controls_auto_hide;

  /// No description provided for @settings_playback_controls_auto_hide_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How long controls stay visible while a video plays.'**
  String get settings_playback_controls_auto_hide_subtitle;

  /// No description provided for @settings_playback_timeout.
  ///
  /// In en, this message translates to:
  /// **'Stream timeout'**
  String get settings_playback_timeout;

  /// No description provided for @settings_playback_timeout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How long to wait for the server to send video data. Raise it if videos fail to start on a slow server. Applies to the next video opened.'**
  String get settings_playback_timeout_subtitle;

  /// No description provided for @settings_playback_swipe_seek.
  ///
  /// In en, this message translates to:
  /// **'Swipe seek sensitivity'**
  String get settings_playback_swipe_seek;

  /// No description provided for @settings_playback_swipe_seek_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How far a swipe or drag across the video seeks. Higher values jump further.'**
  String get settings_playback_swipe_seek_subtitle;

  /// No description provided for @settings_playback_end_behavior.
  ///
  /// In en, this message translates to:
  /// **'End-of-playback behavior'**
  String get settings_playback_end_behavior;

  /// No description provided for @settings_playback_end_behavior_subtitle.
  ///
  /// In en, this message translates to:
  /// **'What to do when current playback ends'**
  String get settings_playback_end_behavior_subtitle;

  /// No description provided for @settings_playback_end_behavior_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get settings_playback_end_behavior_stop;

  /// No description provided for @settings_playback_end_behavior_loop.
  ///
  /// In en, this message translates to:
  /// **'Loop current scene'**
  String get settings_playback_end_behavior_loop;

  /// No description provided for @settings_playback_end_behavior_next.
  ///
  /// In en, this message translates to:
  /// **'Play next scene'**
  String get settings_playback_end_behavior_next;

  /// No description provided for @settings_playback_autoplay.
  ///
  /// In en, this message translates to:
  /// **'Autoplay Next Scene'**
  String get settings_playback_autoplay;

  /// No description provided for @settings_playback_autoplay_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically play the next scene when current playback ends'**
  String get settings_playback_autoplay_subtitle;

  /// No description provided for @settings_playback_background.
  ///
  /// In en, this message translates to:
  /// **'Background Playback'**
  String get settings_playback_background;

  /// No description provided for @settings_playback_background_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep video audio playing when the app is in the background'**
  String get settings_playback_background_subtitle;

  /// No description provided for @settings_playback_audio_focus.
  ///
  /// In en, this message translates to:
  /// **'Pause when other apps play media'**
  String get settings_playback_audio_focus;

  /// No description provided for @settings_playback_audio_focus_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pause StashFlow when another app takes audio focus. Turn off to allow simultaneous playback.'**
  String get settings_playback_audio_focus_subtitle;

  /// No description provided for @settings_playback_system_controls.
  ///
  /// In en, this message translates to:
  /// **'System media controls'**
  String get settings_playback_system_controls;

  /// No description provided for @settings_playback_system_controls_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show playback in the notification shade and lock screen, and accept headset buttons. Turning this off may let Android stop background playback.'**
  String get settings_playback_system_controls_subtitle;

  /// No description provided for @settings_playback_auto_pip.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture on leave'**
  String get settings_playback_auto_pip;

  /// No description provided for @settings_playback_auto_pip_subtitle.
  ///
  /// In en, this message translates to:
  /// **'When you leave StashFlow while a scene is playing, keep watching it in a picture-in-picture window. Returning restores the page you were on.'**
  String get settings_playback_auto_pip_subtitle;

  /// No description provided for @settings_playback_subtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitle settings'**
  String get settings_playback_subtitles;

  /// No description provided for @settings_playback_subtitles_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic loading and appearance'**
  String get settings_playback_subtitles_subtitle;

  /// No description provided for @settings_playback_subtitle_lang.
  ///
  /// In en, this message translates to:
  /// **'Default Subtitle Language'**
  String get settings_playback_subtitle_lang;

  /// No description provided for @player_stream_resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get player_stream_resolution;

  /// No description provided for @player_stream_original.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get player_stream_original;

  /// No description provided for @player_stream_source.
  ///
  /// In en, this message translates to:
  /// **'Stream source'**
  String get player_stream_source;

  /// No description provided for @player_stream_direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get player_stream_direct;

  /// No description provided for @settings_playback_stream_source.
  ///
  /// In en, this message translates to:
  /// **'Default Stream Source'**
  String get settings_playback_stream_source;

  /// No description provided for @settings_playback_stream_source_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Used when playback starts; falls back to Direct'**
  String get settings_playback_stream_source_subtitle;

  /// No description provided for @settings_playback_stream_resolution.
  ///
  /// In en, this message translates to:
  /// **'Default Resolution'**
  String get settings_playback_stream_resolution;

  /// No description provided for @settings_playback_stream_resolution_subtitle.
  ///
  /// In en, this message translates to:
  /// **'For transcoded sources; uses the next lower resolution when unavailable'**
  String get settings_playback_stream_resolution_subtitle;

  /// No description provided for @settings_playback_subtitle_lang_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-load if available'**
  String get settings_playback_subtitle_lang_subtitle;

  /// No description provided for @settings_playback_subtitle_size.
  ///
  /// In en, this message translates to:
  /// **'Subtitle Font Size'**
  String get settings_playback_subtitle_size;

  /// No description provided for @settings_playback_subtitle_pos.
  ///
  /// In en, this message translates to:
  /// **'Subtitle Vertical Position'**
  String get settings_playback_subtitle_pos;

  /// No description provided for @settings_playback_subtitle_pos_desc.
  ///
  /// In en, this message translates to:
  /// **'{percent}% from bottom'**
  String settings_playback_subtitle_pos_desc(String percent);

  /// No description provided for @settings_playback_subtitle_align.
  ///
  /// In en, this message translates to:
  /// **'Subtitle Text Alignment'**
  String get settings_playback_subtitle_align;

  /// No description provided for @settings_playback_subtitle_align_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Alignment for multiline subtitles'**
  String get settings_playback_subtitle_align_subtitle;

  /// No description provided for @settings_playback_seek_double_tap.
  ///
  /// In en, this message translates to:
  /// **'Double-tap left/right to seek 10s'**
  String get settings_playback_seek_double_tap;

  /// No description provided for @settings_playback_seek_drag.
  ///
  /// In en, this message translates to:
  /// **'Drag the timeline to seek'**
  String get settings_playback_seek_drag;

  /// No description provided for @settings_playback_gravity_orientation.
  ///
  /// In en, this message translates to:
  /// **'Gravity-controlled orientation'**
  String get settings_playback_gravity_orientation;

  /// No description provided for @settings_playback_open_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Open scenes in fullscreen'**
  String get settings_playback_open_fullscreen;

  /// No description provided for @settings_playback_open_fullscreen_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Open selected and random scenes in fullscreen. Player next and previous keep the current view.'**
  String get settings_playback_open_fullscreen_subtitle;

  /// No description provided for @settings_playback_controls_layout.
  ///
  /// In en, this message translates to:
  /// **'Player controls'**
  String get settings_playback_controls_layout;

  /// No description provided for @settings_playback_controls_layout_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which player buttons appear, their order, and where they sit'**
  String get settings_playback_controls_layout_subtitle;

  /// No description provided for @settings_playback_controls_inline.
  ///
  /// In en, this message translates to:
  /// **'Inline'**
  String get settings_playback_controls_inline;

  /// No description provided for @settings_playback_controls_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get settings_playback_controls_fullscreen;

  /// No description provided for @settings_playback_controls_bottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom row'**
  String get settings_playback_controls_bottom;

  /// No description provided for @settings_playback_controls_top_right.
  ///
  /// In en, this message translates to:
  /// **'Top right'**
  String get settings_playback_controls_top_right;

  /// No description provided for @player_control_playlist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get player_control_playlist;

  /// No description provided for @player_control_theater.
  ///
  /// In en, this message translates to:
  /// **'Theater mode'**
  String get player_control_theater;

  /// No description provided for @scene_details_pull_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Pull for fullscreen'**
  String get scene_details_pull_fullscreen;

  /// No description provided for @scene_details_release_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Release for fullscreen'**
  String get scene_details_release_fullscreen;

  /// No description provided for @player_control_volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get player_control_volume;

  /// No description provided for @settings_playback_gravity_orientation_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow rotating between matching orientations using the device sensor (e.g. flipping landscape left/right).'**
  String get settings_playback_gravity_orientation_subtitle;

  /// No description provided for @settings_playback_subtitle_lang_none_disabled.
  ///
  /// In en, this message translates to:
  /// **'None (Disabled)'**
  String get settings_playback_subtitle_lang_none_disabled;

  /// No description provided for @settings_playback_subtitle_lang_auto_if_only_one.
  ///
  /// In en, this message translates to:
  /// **'Auto (if only one)'**
  String get settings_playback_subtitle_lang_auto_if_only_one;

  /// No description provided for @settings_playback_subtitle_lang_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settings_playback_subtitle_lang_english;

  /// No description provided for @settings_playback_subtitle_lang_chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get settings_playback_subtitle_lang_chinese;

  /// No description provided for @settings_playback_subtitle_lang_german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get settings_playback_subtitle_lang_german;

  /// No description provided for @settings_playback_subtitle_lang_french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get settings_playback_subtitle_lang_french;

  /// No description provided for @settings_playback_subtitle_lang_spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get settings_playback_subtitle_lang_spanish;

  /// No description provided for @settings_playback_subtitle_lang_italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get settings_playback_subtitle_lang_italian;

  /// No description provided for @settings_playback_subtitle_lang_japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get settings_playback_subtitle_lang_japanese;

  /// No description provided for @settings_playback_subtitle_lang_korean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get settings_playback_subtitle_lang_korean;

  /// No description provided for @settings_playback_subtitle_align_left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get settings_playback_subtitle_align_left;

  /// No description provided for @settings_playback_subtitle_align_center.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get settings_playback_subtitle_align_center;

  /// No description provided for @settings_playback_subtitle_align_right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get settings_playback_subtitle_align_right;

  /// No description provided for @settings_support_title.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settings_support_title;

  /// No description provided for @settings_support_diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics and project info'**
  String get settings_support_diagnostics;

  /// No description provided for @settings_support_diagnostics_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Open runtime logs or jump to the repository when you need help.'**
  String get settings_support_diagnostics_subtitle;

  /// No description provided for @settings_support_update_available.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get settings_support_update_available;

  /// No description provided for @settings_support_update_available_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available on GitHub'**
  String get settings_support_update_available_subtitle;

  /// No description provided for @settings_support_update_to.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}'**
  String settings_support_update_to(String version);

  /// No description provided for @settings_support_update_to_subtitle.
  ///
  /// In en, this message translates to:
  /// **'New features and improvements are waiting for you.'**
  String get settings_support_update_to_subtitle;

  /// No description provided for @settings_support_update_channel.
  ///
  /// In en, this message translates to:
  /// **'Update channel'**
  String get settings_support_update_channel;

  /// No description provided for @settings_support_update_channel_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Which releases the built-in update check follows'**
  String get settings_support_update_channel_subtitle;

  /// No description provided for @settings_support_update_channel_stable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get settings_support_update_channel_stable;

  /// No description provided for @settings_support_update_channel_nightly.
  ///
  /// In en, this message translates to:
  /// **'Nightly'**
  String get settings_support_update_channel_nightly;

  /// No description provided for @settings_develop_force_update_dialog.
  ///
  /// In en, this message translates to:
  /// **'Always show update dialog at startup'**
  String get settings_develop_force_update_dialog;

  /// No description provided for @settings_develop_force_update_dialog_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the update dialog on every launch, even when up to date'**
  String get settings_develop_force_update_dialog_subtitle;

  /// No description provided for @settings_support_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_support_about;

  /// No description provided for @settings_support_about_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Project and source information'**
  String get settings_support_about_subtitle;

  /// No description provided for @settings_support_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settings_support_version;

  /// No description provided for @settings_support_version_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading version info...'**
  String get settings_support_version_loading;

  /// No description provided for @settings_support_version_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Version info unavailable'**
  String get settings_support_version_unavailable;

  /// No description provided for @settings_support_github.
  ///
  /// In en, this message translates to:
  /// **'GitHub Repository'**
  String get settings_support_github;

  /// No description provided for @settings_support_github_subtitle.
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get settings_support_github_subtitle;

  /// No description provided for @settings_support_github_error.
  ///
  /// In en, this message translates to:
  /// **'Could not open GitHub link'**
  String get settings_support_github_error;

  /// No description provided for @settings_support_issues.
  ///
  /// In en, this message translates to:
  /// **'Report an Issue'**
  String get settings_support_issues;

  /// No description provided for @settings_support_issues_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve StashFlow by reporting bugs'**
  String get settings_support_issues_subtitle;

  /// No description provided for @settings_develop_title.
  ///
  /// In en, this message translates to:
  /// **'Develop'**
  String get settings_develop_title;

  /// No description provided for @settings_develop_enable_logging.
  ///
  /// In en, this message translates to:
  /// **'Enable Debug Logging'**
  String get settings_develop_enable_logging;

  /// No description provided for @settings_develop_enable_logging_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Record app logs for troubleshooting'**
  String get settings_develop_enable_logging_subtitle;

  /// No description provided for @settings_develop_save_error_logs.
  ///
  /// In en, this message translates to:
  /// **'Auto-Save Log on Server Errors'**
  String get settings_develop_save_error_logs;

  /// No description provided for @settings_develop_save_error_logs_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Save the log leading up to each error in secure storage, keeping the newest 20. Requires debug logging.'**
  String get settings_develop_save_error_logs_subtitle;

  /// No description provided for @settings_develop_clear_error_logs.
  ///
  /// In en, this message translates to:
  /// **'Clear Saved Server Error Logs'**
  String get settings_develop_clear_error_logs;

  /// No description provided for @settings_develop_clear_error_logs_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete every saved log from secure storage.'**
  String get settings_develop_clear_error_logs_subtitle;

  /// No description provided for @settings_develop_clear_error_logs_done.
  ///
  /// In en, this message translates to:
  /// **'Saved logs cleared.'**
  String get settings_develop_clear_error_logs_done;

  /// No description provided for @settings_develop_clear_error_logs_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not clear the saved logs.'**
  String get settings_develop_clear_error_logs_failed;

  /// No description provided for @settings_develop_error_log_lines.
  ///
  /// In en, this message translates to:
  /// **'Lines to save before the error'**
  String get settings_develop_error_log_lines;

  /// No description provided for @settings_develop_saved_error_logs.
  ///
  /// In en, this message translates to:
  /// **'Saved server error logs'**
  String get settings_develop_saved_error_logs;

  /// No description provided for @settings_develop_no_saved_error_logs.
  ///
  /// In en, this message translates to:
  /// **'No saved server error logs.'**
  String get settings_develop_no_saved_error_logs;

  /// No description provided for @settings_develop_saved_error_logs_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the saved logs.'**
  String get settings_develop_saved_error_logs_failed;

  /// No description provided for @settings_develop_diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic Tools'**
  String get settings_develop_diagnostics;

  /// No description provided for @settings_develop_diagnostics_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting and performance'**
  String get settings_develop_diagnostics_subtitle;

  /// No description provided for @settings_develop_video_debug.
  ///
  /// In en, this message translates to:
  /// **'Show Video Debug Info'**
  String get settings_develop_video_debug;

  /// No description provided for @settings_develop_video_debug_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Display technical playback details as an overlay on the video player.'**
  String get settings_develop_video_debug_subtitle;

  /// No description provided for @settings_develop_log_viewer.
  ///
  /// In en, this message translates to:
  /// **'Debug Log Viewer'**
  String get settings_develop_log_viewer;

  /// No description provided for @settings_develop_log_viewer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Open a live view of in-app logs.'**
  String get settings_develop_log_viewer_subtitle;

  /// No description provided for @settings_develop_logs_copied.
  ///
  /// In en, this message translates to:
  /// **'Logs copied to clipboard'**
  String get settings_develop_logs_copied;

  /// No description provided for @settings_develop_no_logs.
  ///
  /// In en, this message translates to:
  /// **'No logs yet. Interact with the app to capture logs.'**
  String get settings_develop_no_logs;

  /// No description provided for @settings_server_auth_basic.
  ///
  /// In en, this message translates to:
  /// **'Basic Auth'**
  String get settings_server_auth_basic;

  /// No description provided for @settings_server_auth_bearer.
  ///
  /// In en, this message translates to:
  /// **'Bearer Token'**
  String get settings_server_auth_bearer;

  /// No description provided for @settings_server_auth_basic_desc.
  ///
  /// In en, this message translates to:
  /// **'Sends \'Authorization: Basic <base64(user:pass)>\' header.'**
  String get settings_server_auth_basic_desc;

  /// No description provided for @settings_server_auth_bearer_desc.
  ///
  /// In en, this message translates to:
  /// **'Sends \'Authorization: Bearer <token>\' header.'**
  String get settings_server_auth_bearer_desc;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get common_resolution;

  /// No description provided for @common_orientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get common_orientation;

  /// No description provided for @common_landscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get common_landscape;

  /// No description provided for @common_portrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get common_portrait;

  /// No description provided for @common_square.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get common_square;

  /// No description provided for @performers_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get performers_filter_saved;

  /// No description provided for @images_title.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images_title;

  /// No description provided for @images_filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter Images'**
  String get images_filter_title;

  /// No description provided for @images_filter_saved.
  ///
  /// In en, this message translates to:
  /// **'Filter preferences saved as default'**
  String get images_filter_saved;

  /// No description provided for @images_sort_title.
  ///
  /// In en, this message translates to:
  /// **'Sort Images'**
  String get images_sort_title;

  /// No description provided for @images_sort_saved.
  ///
  /// In en, this message translates to:
  /// **'Sort preferences saved as default'**
  String get images_sort_saved;

  /// No description provided for @image_rating_updated.
  ///
  /// In en, this message translates to:
  /// **'Image rating updated.'**
  String get image_rating_updated;

  /// No description provided for @gallery_rating_updated.
  ///
  /// In en, this message translates to:
  /// **'Gallery rating updated.'**
  String get gallery_rating_updated;

  /// No description provided for @common_image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get common_image;

  /// No description provided for @common_gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get common_gallery;

  /// No description provided for @images_gallery_rating_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Gallery rating is only available when browsing a gallery.'**
  String get images_gallery_rating_unavailable;

  /// No description provided for @images_rating.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating} / 5'**
  String images_rating(String rating);

  /// No description provided for @images_filtered_by_gallery.
  ///
  /// In en, this message translates to:
  /// **'Filtered by Gallery'**
  String get images_filtered_by_gallery;

  /// No description provided for @images_slideshow_need_two.
  ///
  /// In en, this message translates to:
  /// **'Need at least 2 images for slideshow.'**
  String get images_slideshow_need_two;

  /// No description provided for @images_slideshow_start_title.
  ///
  /// In en, this message translates to:
  /// **'Start Slideshow'**
  String get images_slideshow_start_title;

  /// No description provided for @images_slideshow_interval.
  ///
  /// In en, this message translates to:
  /// **'Interval: {seconds}s'**
  String images_slideshow_interval(num seconds);

  /// No description provided for @images_slideshow_transition_ms.
  ///
  /// In en, this message translates to:
  /// **'Transition: {ms}ms'**
  String images_slideshow_transition_ms(num ms);

  /// No description provided for @common_forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get common_forward;

  /// No description provided for @common_backward.
  ///
  /// In en, this message translates to:
  /// **'Backward'**
  String get common_backward;

  /// No description provided for @images_slideshow_loop_title.
  ///
  /// In en, this message translates to:
  /// **'Loop slideshow'**
  String get images_slideshow_loop_title;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get common_start;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @settings_keybind_assign_shortcut.
  ///
  /// In en, this message translates to:
  /// **'Assign Shortcut'**
  String get settings_keybind_assign_shortcut;

  /// No description provided for @settings_keybind_press_any.
  ///
  /// In en, this message translates to:
  /// **'Press any key combination...'**
  String get settings_keybind_press_any;

  /// No description provided for @scenes_select_tags.
  ///
  /// In en, this message translates to:
  /// **'Select Tags'**
  String get scenes_select_tags;

  /// No description provided for @scenes_no_scrapers.
  ///
  /// In en, this message translates to:
  /// **'No scrapers available'**
  String get scenes_no_scrapers;

  /// No description provided for @scenes_select_scraper.
  ///
  /// In en, this message translates to:
  /// **'Select Scraper'**
  String get scenes_select_scraper;

  /// No description provided for @scenes_no_results_found.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get scenes_no_results_found;

  /// No description provided for @scenes_select_result.
  ///
  /// In en, this message translates to:
  /// **'Select Result'**
  String get scenes_select_result;

  /// No description provided for @scenes_scrape_failed.
  ///
  /// In en, this message translates to:
  /// **'Scrape failed: {error}'**
  String scenes_scrape_failed(String error);

  /// No description provided for @scenes_updated_successfully.
  ///
  /// In en, this message translates to:
  /// **'Scene updated successfully'**
  String get scenes_updated_successfully;

  /// No description provided for @scenes_update_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update scene: {error}'**
  String scenes_update_failed(String error);

  /// No description provided for @scenes_edit_title.
  ///
  /// In en, this message translates to:
  /// **'Edit Scene'**
  String get scenes_edit_title;

  /// No description provided for @scenes_field_studio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get scenes_field_studio;

  /// No description provided for @scenes_field_tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get scenes_field_tags;

  /// No description provided for @scenes_field_urls.
  ///
  /// In en, this message translates to:
  /// **'URLs'**
  String get scenes_field_urls;

  /// No description provided for @scenes_edit_performer.
  ///
  /// In en, this message translates to:
  /// **'Edit Performer'**
  String get scenes_edit_performer;

  /// No description provided for @scenes_edit_studio.
  ///
  /// In en, this message translates to:
  /// **'Edit Studio'**
  String get scenes_edit_studio;

  /// No description provided for @common_no_title.
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get common_no_title;

  /// No description provided for @scenes_select_studio.
  ///
  /// In en, this message translates to:
  /// **'Select Studio'**
  String get scenes_select_studio;

  /// No description provided for @scenes_select_performers.
  ///
  /// In en, this message translates to:
  /// **'Select Performers'**
  String get scenes_select_performers;

  /// No description provided for @scenes_unmatched_scraped_tags.
  ///
  /// In en, this message translates to:
  /// **'Unmatched Scraped Tags'**
  String get scenes_unmatched_scraped_tags;

  /// No description provided for @scenes_unmatched_scraped_performers.
  ///
  /// In en, this message translates to:
  /// **'Unmatched Scraped Performers'**
  String get scenes_unmatched_scraped_performers;

  /// No description provided for @scenes_no_matching_performer_found.
  ///
  /// In en, this message translates to:
  /// **'No matching performer found in library'**
  String get scenes_no_matching_performer_found;

  /// No description provided for @common_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get common_unknown;

  /// No description provided for @scenes_studio_id_prefix.
  ///
  /// In en, this message translates to:
  /// **'Studio ID: {id}'**
  String scenes_studio_id_prefix(String id);

  /// No description provided for @tags_search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search tags...'**
  String get tags_search_placeholder;

  /// No description provided for @scenes_duration_short.
  ///
  /// In en, this message translates to:
  /// **'< 5m'**
  String get scenes_duration_short;

  /// No description provided for @scenes_duration_medium.
  ///
  /// In en, this message translates to:
  /// **'5-20m'**
  String get scenes_duration_medium;

  /// No description provided for @scenes_duration_long.
  ///
  /// In en, this message translates to:
  /// **'> 20m'**
  String get scenes_duration_long;

  /// No description provided for @details_scene_fingerprint_query.
  ///
  /// In en, this message translates to:
  /// **'Query by Fingerprint'**
  String get details_scene_fingerprint_query;

  /// No description provided for @scenes_available_scrapers.
  ///
  /// In en, this message translates to:
  /// **'Available Scrapers'**
  String get scenes_available_scrapers;

  /// No description provided for @scrape_results_existing.
  ///
  /// In en, this message translates to:
  /// **'Existing'**
  String get scrape_results_existing;

  /// No description provided for @scrape_results_scraped.
  ///
  /// In en, this message translates to:
  /// **'Scraped'**
  String get scrape_results_scraped;

  /// No description provided for @stats_refresh_statistics.
  ///
  /// In en, this message translates to:
  /// **'Refresh Statistics'**
  String get stats_refresh_statistics;

  /// No description provided for @stats_library_stats.
  ///
  /// In en, this message translates to:
  /// **'Library Stats'**
  String get stats_library_stats;

  /// No description provided for @stats_stash_glance.
  ///
  /// In en, this message translates to:
  /// **'Your Stash at a glance'**
  String get stats_stash_glance;

  /// No description provided for @stats_content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get stats_content;

  /// No description provided for @stats_organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get stats_organization;

  /// No description provided for @stats_activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get stats_activity;

  /// No description provided for @stats_scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get stats_scenes;

  /// No description provided for @stats_galleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get stats_galleries;

  /// No description provided for @stats_performers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get stats_performers;

  /// No description provided for @stats_studios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get stats_studios;

  /// No description provided for @stats_groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get stats_groups;

  /// No description provided for @stats_tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get stats_tags;

  /// No description provided for @stats_total_plays.
  ///
  /// In en, this message translates to:
  /// **'Total Plays'**
  String get stats_total_plays;

  /// No description provided for @stats_unique_items.
  ///
  /// In en, this message translates to:
  /// **'{count} unique items'**
  String stats_unique_items(int count);

  /// No description provided for @stats_total_o_count.
  ///
  /// In en, this message translates to:
  /// **'Total O-Count'**
  String get stats_total_o_count;

  /// No description provided for @cast_airplay_pairing.
  ///
  /// In en, this message translates to:
  /// **'AirPlay Pairing'**
  String get cast_airplay_pairing;

  /// No description provided for @cast_enter_pin.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit PIN shown on your TV'**
  String get cast_enter_pin;

  /// No description provided for @cast_pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get cast_pair;

  /// No description provided for @cast_connecting_to.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {deviceName}...'**
  String cast_connecting_to(String deviceName);

  /// No description provided for @cast_casting_to.
  ///
  /// In en, this message translates to:
  /// **'Casting to {deviceName}'**
  String cast_casting_to(String deviceName);

  /// No description provided for @cast_pairing_failed.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed: {error}'**
  String cast_pairing_failed(String error);

  /// No description provided for @cast_failed_to_cast.
  ///
  /// In en, this message translates to:
  /// **'Failed to cast: {error}'**
  String cast_failed_to_cast(String error);

  /// No description provided for @cast_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices...'**
  String get cast_searching;

  /// No description provided for @cast_cast_to_device.
  ///
  /// In en, this message translates to:
  /// **'Cast to Device'**
  String get cast_cast_to_device;

  /// No description provided for @settings_storage_images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get settings_storage_images;

  /// No description provided for @settings_storage_videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get settings_storage_videos;

  /// No description provided for @settings_storage_database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get settings_storage_database;

  /// No description provided for @settings_storage_clearing_image.
  ///
  /// In en, this message translates to:
  /// **'Clearing image cache...'**
  String get settings_storage_clearing_image;

  /// No description provided for @settings_storage_clearing_video.
  ///
  /// In en, this message translates to:
  /// **'Clearing video cache...'**
  String get settings_storage_clearing_video;

  /// No description provided for @settings_storage_clearing_database.
  ///
  /// In en, this message translates to:
  /// **'Clearing database cache...'**
  String get settings_storage_clearing_database;

  /// No description provided for @settings_storage_cleared_image.
  ///
  /// In en, this message translates to:
  /// **'Image cache cleared'**
  String get settings_storage_cleared_image;

  /// No description provided for @settings_storage_cleared_video.
  ///
  /// In en, this message translates to:
  /// **'Video cache cleared'**
  String get settings_storage_cleared_video;

  /// No description provided for @settings_storage_cleared_database.
  ///
  /// In en, this message translates to:
  /// **'Database cache cleared'**
  String get settings_storage_cleared_database;

  /// No description provided for @settings_storage_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settings_storage_clear;

  /// No description provided for @settings_storage_error_loading.
  ///
  /// In en, this message translates to:
  /// **'Error loading sizes'**
  String get settings_storage_error_loading;

  /// No description provided for @settings_storage_mb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String settings_storage_mb(num value);

  /// No description provided for @settings_storage_gb.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String settings_storage_gb(num value);

  /// No description provided for @settings_storage_100_mb.
  ///
  /// In en, this message translates to:
  /// **'100 MB'**
  String get settings_storage_100_mb;

  /// No description provided for @settings_storage_500_mb.
  ///
  /// In en, this message translates to:
  /// **'500 MB'**
  String get settings_storage_500_mb;

  /// No description provided for @settings_storage_1_gb.
  ///
  /// In en, this message translates to:
  /// **'1 GB'**
  String get settings_storage_1_gb;

  /// No description provided for @settings_storage_2_gb.
  ///
  /// In en, this message translates to:
  /// **'2 GB'**
  String get settings_storage_2_gb;

  /// No description provided for @settings_storage_unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get settings_storage_unlimited;

  /// No description provided for @settings_storage_limits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get settings_storage_limits;

  /// No description provided for @settings_storage_limits_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Set maximum cache sizes'**
  String get settings_storage_limits_subtitle;

  /// No description provided for @settings_storage_max_image_cache.
  ///
  /// In en, this message translates to:
  /// **'Max Image Cache (MB)'**
  String get settings_storage_max_image_cache;

  /// No description provided for @settings_storage_max_video_cache.
  ///
  /// In en, this message translates to:
  /// **'Max Video Cache (MB)'**
  String get settings_storage_max_video_cache;

  /// No description provided for @settings_storage.
  ///
  /// In en, this message translates to:
  /// **'Storage & Cache'**
  String get settings_storage;

  /// No description provided for @settings_storage_usage.
  ///
  /// In en, this message translates to:
  /// **'Storage Usage'**
  String get settings_storage_usage;

  /// No description provided for @settings_storage_usage_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Current space used by caches'**
  String get settings_storage_usage_subtitle;

  /// No description provided for @settings_storage_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage local caches and storage limits'**
  String get settings_storage_subtitle;

  /// No description provided for @performers_field_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get performers_field_name;

  /// No description provided for @performers_field_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get performers_field_url;

  /// No description provided for @performers_field_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get performers_field_details;

  /// No description provided for @performers_field_birth_year.
  ///
  /// In en, this message translates to:
  /// **'Birth Year'**
  String get performers_field_birth_year;

  /// No description provided for @performers_field_age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get performers_field_age;

  /// No description provided for @performers_field_death_year.
  ///
  /// In en, this message translates to:
  /// **'Death Year'**
  String get performers_field_death_year;

  /// No description provided for @performers_field_scene_count.
  ///
  /// In en, this message translates to:
  /// **'Scene Count'**
  String get performers_field_scene_count;

  /// No description provided for @performers_field_image_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get performers_field_image_count;

  /// No description provided for @performers_field_gallery_count.
  ///
  /// In en, this message translates to:
  /// **'Gallery Count'**
  String get performers_field_gallery_count;

  /// No description provided for @performers_field_play_count.
  ///
  /// In en, this message translates to:
  /// **'Play Count'**
  String get performers_field_play_count;

  /// No description provided for @performers_field_o_counter.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get performers_field_o_counter;

  /// No description provided for @performers_field_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get performers_field_tag_count;

  /// No description provided for @performers_field_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get performers_field_created_at;

  /// No description provided for @performers_field_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get performers_field_updated_at;

  /// No description provided for @galleries_field_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get galleries_field_title;

  /// No description provided for @galleries_field_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get galleries_field_details;

  /// No description provided for @galleries_field_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get galleries_field_date;

  /// No description provided for @galleries_field_performer_age.
  ///
  /// In en, this message translates to:
  /// **'Performer Age'**
  String get galleries_field_performer_age;

  /// No description provided for @galleries_field_performer_count.
  ///
  /// In en, this message translates to:
  /// **'Performer Count'**
  String get galleries_field_performer_count;

  /// No description provided for @galleries_field_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get galleries_field_tag_count;

  /// No description provided for @galleries_field_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get galleries_field_url;

  /// No description provided for @galleries_field_id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get galleries_field_id;

  /// No description provided for @galleries_field_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get galleries_field_path;

  /// No description provided for @galleries_field_checksum.
  ///
  /// In en, this message translates to:
  /// **'Checksum'**
  String get galleries_field_checksum;

  /// No description provided for @galleries_field_image_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get galleries_field_image_count;

  /// No description provided for @galleries_field_file_count.
  ///
  /// In en, this message translates to:
  /// **'File Count'**
  String get galleries_field_file_count;

  /// No description provided for @galleries_field_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get galleries_field_created_at;

  /// No description provided for @galleries_field_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get galleries_field_updated_at;

  /// No description provided for @images_field_id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get images_field_id;

  /// No description provided for @images_field_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get images_field_title;

  /// No description provided for @images_field_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get images_field_details;

  /// No description provided for @images_field_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get images_field_path;

  /// No description provided for @images_field_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get images_field_url;

  /// No description provided for @images_field_file_count.
  ///
  /// In en, this message translates to:
  /// **'File Count'**
  String get images_field_file_count;

  /// No description provided for @images_field_o_counter.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get images_field_o_counter;

  /// No description provided for @studios_field_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get studios_field_name;

  /// No description provided for @studios_field_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get studios_field_details;

  /// No description provided for @studios_field_aliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get studios_field_aliases;

  /// No description provided for @studios_field_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get studios_field_url;

  /// No description provided for @studios_field_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get studios_field_tag_count;

  /// No description provided for @studios_field_scene_count.
  ///
  /// In en, this message translates to:
  /// **'Scene Count'**
  String get studios_field_scene_count;

  /// No description provided for @studios_field_image_count.
  ///
  /// In en, this message translates to:
  /// **'Image Count'**
  String get studios_field_image_count;

  /// No description provided for @studios_field_gallery_count.
  ///
  /// In en, this message translates to:
  /// **'Gallery Count'**
  String get studios_field_gallery_count;

  /// No description provided for @studios_field_sub_studio_count.
  ///
  /// In en, this message translates to:
  /// **'Sub-studio Count'**
  String get studios_field_sub_studio_count;

  /// No description provided for @studios_field_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get studios_field_created_at;

  /// No description provided for @studios_field_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get studios_field_updated_at;

  /// No description provided for @scenes_field_performer_age.
  ///
  /// In en, this message translates to:
  /// **'Performer Age'**
  String get scenes_field_performer_age;

  /// No description provided for @scenes_field_performer_count.
  ///
  /// In en, this message translates to:
  /// **'Performer Count'**
  String get scenes_field_performer_count;

  /// No description provided for @scenes_field_tag_count.
  ///
  /// In en, this message translates to:
  /// **'Tag Count'**
  String get scenes_field_tag_count;

  /// No description provided for @scenes_field_code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get scenes_field_code;

  /// No description provided for @scenes_field_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get scenes_field_details;

  /// No description provided for @scenes_field_director.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get scenes_field_director;

  /// No description provided for @scenes_field_url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get scenes_field_url;

  /// No description provided for @scenes_field_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scenes_field_date;

  /// No description provided for @scenes_field_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get scenes_field_path;

  /// No description provided for @scenes_field_captions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get scenes_field_captions;

  /// No description provided for @scenes_field_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration (seconds)'**
  String get scenes_field_duration;

  /// No description provided for @scenes_field_bitrate.
  ///
  /// In en, this message translates to:
  /// **'Bitrate'**
  String get scenes_field_bitrate;

  /// No description provided for @scenes_field_video_codec.
  ///
  /// In en, this message translates to:
  /// **'Video Codec'**
  String get scenes_field_video_codec;

  /// No description provided for @scenes_field_audio_codec.
  ///
  /// In en, this message translates to:
  /// **'Audio Codec'**
  String get scenes_field_audio_codec;

  /// No description provided for @scenes_field_framerate.
  ///
  /// In en, this message translates to:
  /// **'Frame Rate'**
  String get scenes_field_framerate;

  /// No description provided for @scenes_field_file_count.
  ///
  /// In en, this message translates to:
  /// **'File Count'**
  String get scenes_field_file_count;

  /// No description provided for @scenes_field_play_count.
  ///
  /// In en, this message translates to:
  /// **'Play Count'**
  String get scenes_field_play_count;

  /// No description provided for @scenes_field_play_duration.
  ///
  /// In en, this message translates to:
  /// **'Play Duration'**
  String get scenes_field_play_duration;

  /// No description provided for @scenes_field_o_counter.
  ///
  /// In en, this message translates to:
  /// **'O-Count'**
  String get scenes_field_o_counter;

  /// No description provided for @scenes_field_last_played_at.
  ///
  /// In en, this message translates to:
  /// **'Last Played At'**
  String get scenes_field_last_played_at;

  /// No description provided for @scenes_field_resume_time.
  ///
  /// In en, this message translates to:
  /// **'Resume Time'**
  String get scenes_field_resume_time;

  /// No description provided for @scenes_field_interactive_speed.
  ///
  /// In en, this message translates to:
  /// **'Interactive Speed'**
  String get scenes_field_interactive_speed;

  /// No description provided for @scenes_field_id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get scenes_field_id;

  /// No description provided for @scenes_field_stash_id_count.
  ///
  /// In en, this message translates to:
  /// **'Stash ID Count'**
  String get scenes_field_stash_id_count;

  /// No description provided for @scenes_field_oshash.
  ///
  /// In en, this message translates to:
  /// **'OSHash'**
  String get scenes_field_oshash;

  /// No description provided for @scenes_field_checksum.
  ///
  /// In en, this message translates to:
  /// **'Checksum'**
  String get scenes_field_checksum;

  /// No description provided for @scenes_field_phash.
  ///
  /// In en, this message translates to:
  /// **'pHash'**
  String get scenes_field_phash;

  /// No description provided for @scenes_field_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get scenes_field_created_at;

  /// No description provided for @scenes_field_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get scenes_field_updated_at;

  /// No description provided for @cast_stopped_resuming_locally.
  ///
  /// In en, this message translates to:
  /// **'Cast stopped, resuming locally'**
  String get cast_stopped_resuming_locally;

  /// No description provided for @cast_stop_casting.
  ///
  /// In en, this message translates to:
  /// **'Stop Casting'**
  String get cast_stop_casting;

  /// No description provided for @cast_cast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get cast_cast;

  /// No description provided for @common_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get common_add;

  /// No description provided for @common_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get common_remove;

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @common_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get common_download;

  /// No description provided for @common_star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get common_star;

  /// No description provided for @settings_interface_card_title_font_size.
  ///
  /// In en, this message translates to:
  /// **'Card Title Font Size'**
  String get settings_interface_card_title_font_size;

  /// No description provided for @common_hint_date.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get common_hint_date;

  /// No description provided for @common_hint_url.
  ///
  /// In en, this message translates to:
  /// **'https://...'**
  String get common_hint_url;

  /// No description provided for @common_hint_hex.
  ///
  /// In en, this message translates to:
  /// **'FF0F766E'**
  String get common_hint_hex;

  /// No description provided for @common_px.
  ///
  /// In en, this message translates to:
  /// **'{value} px'**
  String common_px(int value);

  /// No description provided for @common_pt.
  ///
  /// In en, this message translates to:
  /// **'{value} pt'**
  String common_pt(int value);

  /// No description provided for @common_percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String common_percent(int value);

  /// No description provided for @saving_video.
  ///
  /// In en, this message translates to:
  /// **'Saving to gallery...'**
  String get saving_video;

  /// No description provided for @saved_to_album.
  ///
  /// In en, this message translates to:
  /// **'Saved to StashFlow album'**
  String get saved_to_album;

  /// No description provided for @gallery_error.
  ///
  /// In en, this message translates to:
  /// **'Gallery Error: {message}'**
  String gallery_error(String message);

  /// No description provided for @failed_to_save.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String failed_to_save(String error);

  /// No description provided for @saving_image.
  ///
  /// In en, this message translates to:
  /// **'Saving image...'**
  String get saving_image;

  /// No description provided for @common_select.
  ///
  /// In en, this message translates to:
  /// **'Select {label}'**
  String common_select(String label);

  /// No description provided for @common_saved_to.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String common_saved_to(String path);

  /// No description provided for @recent_searches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recent_searches;

  /// No description provided for @initializing_player.
  ///
  /// In en, this message translates to:
  /// **'Initializing player...'**
  String get initializing_player;

  /// No description provided for @sort_scenes.
  ///
  /// In en, this message translates to:
  /// **'Sort Scenes'**
  String get sort_scenes;

  /// No description provided for @failed_to_load_tap_to_retry.
  ///
  /// In en, this message translates to:
  /// **'Failed to load. Tap to retry.'**
  String get failed_to_load_tap_to_retry;

  /// No description provided for @would_you_like_to_visit_the_release_page_to_download_it.
  ///
  /// In en, this message translates to:
  /// **'Would you like to visit the release page to download it?'**
  String get would_you_like_to_visit_the_release_page_to_download_it;

  /// No description provided for @to_get_started_configure_stash_server.
  ///
  /// In en, this message translates to:
  /// **'To get started, you need to configure your Stash server connection details.'**
  String get to_get_started_configure_stash_server;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @wip.
  ///
  /// In en, this message translates to:
  /// **'WIP'**
  String get wip;

  /// No description provided for @performer_filters.
  ///
  /// In en, this message translates to:
  /// **'Performer Filters'**
  String get performer_filters;

  /// No description provided for @update_download_install_prompt.
  ///
  /// In en, this message translates to:
  /// **'Download and install it now, or open the release page for details.'**
  String get update_download_install_prompt;

  /// No description provided for @update_download_and_install.
  ///
  /// In en, this message translates to:
  /// **'Download & Install'**
  String get update_download_and_install;

  /// No description provided for @update_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get update_downloading;

  /// No description provided for @update_downloading_progress.
  ///
  /// In en, this message translates to:
  /// **'Downloading update… {percent}%'**
  String update_downloading_progress(int percent);

  /// No description provided for @update_ready_to_install.
  ///
  /// In en, this message translates to:
  /// **'The update is ready to install.'**
  String get update_ready_to_install;

  /// No description provided for @update_install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get update_install;

  /// No description provided for @update_install_permission_required.
  ///
  /// In en, this message translates to:
  /// **'Allow StashFlow to install unknown apps, then return here to continue.'**
  String get update_install_permission_required;

  /// No description provided for @update_download_failed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded. Check your connection and try again.'**
  String get update_download_failed;

  /// No description provided for @update_install_failed.
  ///
  /// In en, this message translates to:
  /// **'The system installer could not be opened.'**
  String get update_install_failed;

  /// No description provided for @update_available.
  ///
  /// In en, this message translates to:
  /// **'A new version of StashFlow ({version}) is available.'**
  String update_available(String version);

  /// No description provided for @details_failed_update_favorite.
  ///
  /// In en, this message translates to:
  /// **'Failed to update favorite: {error}'**
  String details_failed_update_favorite(String error);

  /// No description provided for @scene_info_id.
  ///
  /// In en, this message translates to:
  /// **'Scene ID'**
  String get scene_info_id;

  /// No description provided for @scene_info_original_file_path.
  ///
  /// In en, this message translates to:
  /// **'Original File Path'**
  String get scene_info_original_file_path;

  /// No description provided for @scene_info_resume_time.
  ///
  /// In en, this message translates to:
  /// **'Resume Time'**
  String get scene_info_resume_time;

  /// No description provided for @scene_info_play_duration.
  ///
  /// In en, this message translates to:
  /// **'Play Duration'**
  String get scene_info_play_duration;

  /// No description provided for @scene_info_urls.
  ///
  /// In en, this message translates to:
  /// **'URLs'**
  String get scene_info_urls;

  /// No description provided for @scene_info_resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get scene_info_resolution;

  /// No description provided for @scene_info_bitrate.
  ///
  /// In en, this message translates to:
  /// **'Bitrate'**
  String get scene_info_bitrate;

  /// No description provided for @scene_info_frame_rate.
  ///
  /// In en, this message translates to:
  /// **'Frame Rate'**
  String get scene_info_frame_rate;

  /// No description provided for @scene_info_format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get scene_info_format;

  /// No description provided for @scene_info_video_codec.
  ///
  /// In en, this message translates to:
  /// **'Video Codec'**
  String get scene_info_video_codec;

  /// No description provided for @scene_info_audio_codec.
  ///
  /// In en, this message translates to:
  /// **'Audio Codec'**
  String get scene_info_audio_codec;

  /// No description provided for @scene_info_stream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get scene_info_stream;

  /// No description provided for @scene_info_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get scene_info_preview;

  /// No description provided for @scene_info_preview_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview video unavailable'**
  String get scene_info_preview_unavailable;

  /// No description provided for @scene_info_screenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get scene_info_screenshot;

  /// No description provided for @scene_info_cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get scene_info_cover;

  /// No description provided for @scene_info_caption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get scene_info_caption;

  /// No description provided for @scene_info_vtt.
  ///
  /// In en, this message translates to:
  /// **'VTT'**
  String get scene_info_vtt;

  /// No description provided for @scene_info_sprite.
  ///
  /// In en, this message translates to:
  /// **'Sprite'**
  String get scene_info_sprite;

  /// No description provided for @scene_info_technical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get scene_info_technical;

  /// No description provided for @scene_studio_id.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String scene_studio_id(String id);

  /// No description provided for @scene_rating_stars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Star} other{{count} Stars}}'**
  String scene_rating_stars(int count);

  /// No description provided for @main_startup_failed.
  ///
  /// In en, this message translates to:
  /// **'StashFlow failed to start'**
  String get main_startup_failed;

  /// No description provided for @main_startup_failed_desc.
  ///
  /// In en, this message translates to:
  /// **'A startup service failed before the app could finish initializing. Restart the app after checking diagnostics.'**
  String get main_startup_failed_desc;

  /// No description provided for @common_searching_for.
  ///
  /// In en, this message translates to:
  /// **'Searching for: \"{query}\"'**
  String common_searching_for(String query);

  /// No description provided for @cast_device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get cast_device;

  /// No description provided for @auth_enter_passcode.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode to continue.'**
  String get auth_enter_passcode;

  /// No description provided for @auth_unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get auth_unlock;

  /// No description provided for @auth_incorrect_passcode.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passcode'**
  String get auth_incorrect_passcode;

  /// No description provided for @auth_app_locked.
  ///
  /// In en, this message translates to:
  /// **'App Locked'**
  String get auth_app_locked;

  /// No description provided for @settings_security_passcode.
  ///
  /// In en, this message translates to:
  /// **'Passcode'**
  String get settings_security_passcode;

  /// No description provided for @settings_security_passcode_configured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get settings_security_passcode_configured;

  /// No description provided for @settings_security_passcode_not_configured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get settings_security_passcode_not_configured;

  /// No description provided for @settings_security_passcode_saved.
  ///
  /// In en, this message translates to:
  /// **'Passcode saved'**
  String get settings_security_passcode_saved;

  /// No description provided for @settings_security_passcode_removed.
  ///
  /// In en, this message translates to:
  /// **'Passcode removed'**
  String get settings_security_passcode_removed;

  /// No description provided for @settings_security_enable_app_lock.
  ///
  /// In en, this message translates to:
  /// **'Enable app lock'**
  String get settings_security_enable_app_lock;

  /// No description provided for @settings_security_enable_app_lock_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Require passcode on app resume/launch.'**
  String get settings_security_enable_app_lock_subtitle;

  /// No description provided for @settings_security_lock_on_launch.
  ///
  /// In en, this message translates to:
  /// **'Lock on app launch'**
  String get settings_security_lock_on_launch;

  /// No description provided for @settings_security_lock_on_launch_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for passcode immediately when app opens.'**
  String get settings_security_lock_on_launch_subtitle;

  /// No description provided for @settings_security_biometric_unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get settings_security_biometric_unlock;

  /// No description provided for @settings_security_biometric_unlock_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face unlock. Your passcode stays available as a fallback.'**
  String get settings_security_biometric_unlock_subtitle;

  /// No description provided for @auth_use_biometrics.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get auth_use_biometrics;

  /// No description provided for @auth_biometric_reason.
  ///
  /// In en, this message translates to:
  /// **'Unlock StashFlow'**
  String get auth_biometric_reason;

  /// No description provided for @settings_security_background_lock_timer.
  ///
  /// In en, this message translates to:
  /// **'Background lock timer'**
  String get settings_security_background_lock_timer;

  /// No description provided for @settings_security_background_lock_timer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'How long the app can stay in background before locking.'**
  String get settings_security_background_lock_timer_subtitle;

  /// No description provided for @settings_security_recents_preview.
  ///
  /// In en, this message translates to:
  /// **'Recent apps preview'**
  String get settings_security_recents_preview;

  /// No description provided for @settings_security_recents_preview_subtitle.
  ///
  /// In en, this message translates to:
  /// **'What Android shows for StashFlow on the recent apps screen.'**
  String get settings_security_recents_preview_subtitle;

  /// No description provided for @settings_security_recents_hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get settings_security_recents_hidden;

  /// No description provided for @settings_security_recents_blurred.
  ///
  /// In en, this message translates to:
  /// **'Blurred'**
  String get settings_security_recents_blurred;

  /// No description provided for @settings_security_recents_normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settings_security_recents_normal;

  /// No description provided for @settings_security_set_passcode.
  ///
  /// In en, this message translates to:
  /// **'Set passcode'**
  String get settings_security_set_passcode;

  /// No description provided for @settings_security_passcode_prompt.
  ///
  /// In en, this message translates to:
  /// **'Passcode (4-8 digits)'**
  String get settings_security_passcode_prompt;

  /// No description provided for @settings_security_confirm_passcode.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get settings_security_confirm_passcode;

  /// No description provided for @settings_security_error_numeric.
  ///
  /// In en, this message translates to:
  /// **'Use only digits, with length 4-8.'**
  String get settings_security_error_numeric;

  /// No description provided for @settings_security_error_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Passcodes do not match.'**
  String get settings_security_error_mismatch;

  /// No description provided for @common_change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get common_change;

  /// No description provided for @common_set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get common_set;

  /// No description provided for @common_immediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get common_immediately;

  /// No description provided for @common_sec.
  ///
  /// In en, this message translates to:
  /// **'{value} sec'**
  String common_sec(int value);

  /// No description provided for @common_min.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String common_min(int value);

  /// No description provided for @common_s.
  ///
  /// In en, this message translates to:
  /// **'{value}s'**
  String common_s(int value);

  /// No description provided for @settings_security_title.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settings_security_title;

  /// No description provided for @settings_security_subtitle.
  ///
  /// In en, this message translates to:
  /// **'App lock and passcode settings'**
  String get settings_security_subtitle;

  /// No description provided for @settings_security_app_lock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settings_security_app_lock;

  /// No description provided for @settings_security_app_lock_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Protect access with a passcode after backgrounding.'**
  String get settings_security_app_lock_subtitle;

  /// No description provided for @common_saved_filters.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get common_saved_filters;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @tools_section_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance and metadata workflows for scenes.'**
  String get tools_section_subtitle;

  /// No description provided for @tools_scene_deduplication_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Find and manage duplicate scenes.'**
  String get tools_scene_deduplication_subtitle;

  /// No description provided for @tools_scene_tagger_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Scrape current scene pages with Stash-box.'**
  String get tools_scene_tagger_subtitle;

  /// No description provided for @preset_deleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get preset_deleted;

  /// No description provided for @delete_preset.
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get delete_preset;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @save_preset.
  ///
  /// In en, this message translates to:
  /// **'Save Preset'**
  String get save_preset;

  /// No description provided for @no_saved_presets.
  ///
  /// In en, this message translates to:
  /// **'No saved presets'**
  String get no_saved_presets;

  /// No description provided for @scene_tagger.
  ///
  /// In en, this message translates to:
  /// **'Scene Tagger'**
  String get scene_tagger;

  /// No description provided for @scene_tagger_current_page.
  ///
  /// In en, this message translates to:
  /// **'Current page'**
  String get scene_tagger_current_page;

  /// No description provided for @scene_tagger_random_unorganized.
  ///
  /// In en, this message translates to:
  /// **'Random unorganized'**
  String get scene_tagger_random_unorganized;

  /// No description provided for @scene_tagger_hide_unmatched.
  ///
  /// In en, this message translates to:
  /// **'Hide unmatched scenes'**
  String get scene_tagger_hide_unmatched;

  /// No description provided for @scene_tagger_create_performers.
  ///
  /// In en, this message translates to:
  /// **'Create unmatched performers when applying: {names}'**
  String scene_tagger_create_performers(String names);

  /// No description provided for @scene_tagger_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get scene_tagger_status;

  /// No description provided for @scene_tagger_no_match.
  ///
  /// In en, this message translates to:
  /// **'No match found'**
  String get scene_tagger_no_match;

  /// No description provided for @scene_tool_scroll_for_more.
  ///
  /// In en, this message translates to:
  /// **'Scroll for more settings'**
  String get scene_tool_scroll_for_more;

  /// No description provided for @page_size.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get page_size;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @desc.
  ///
  /// In en, this message translates to:
  /// **'Desc'**
  String get desc;

  /// No description provided for @asc.
  ///
  /// In en, this message translates to:
  /// **'Asc'**
  String get asc;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @load_preset.
  ///
  /// In en, this message translates to:
  /// **'Load preset'**
  String get load_preset;

  /// No description provided for @preset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get preset;

  /// No description provided for @stash_box_scraper.
  ///
  /// In en, this message translates to:
  /// **'Stash-box scraper'**
  String get stash_box_scraper;

  /// No description provided for @start_tagging.
  ///
  /// In en, this message translates to:
  /// **'Start tagging'**
  String get start_tagging;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @open_scene.
  ///
  /// In en, this message translates to:
  /// **'Open scene'**
  String get open_scene;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @delete_scene.
  ///
  /// In en, this message translates to:
  /// **'Delete scene'**
  String get delete_scene;

  /// No description provided for @metadata_only.
  ///
  /// In en, this message translates to:
  /// **'Metadata only'**
  String get metadata_only;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @scene_deleted.
  ///
  /// In en, this message translates to:
  /// **'Scene deleted'**
  String get scene_deleted;

  /// No description provided for @delete_metadata.
  ///
  /// In en, this message translates to:
  /// **'Delete metadata'**
  String get delete_metadata;

  /// No description provided for @delete_files.
  ///
  /// In en, this message translates to:
  /// **'Delete files'**
  String get delete_files;

  /// No description provided for @scene_deduplication.
  ///
  /// In en, this message translates to:
  /// **'Scene Deduplication'**
  String get scene_deduplication;

  /// No description provided for @no_duplicates_found.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found.'**
  String get no_duplicates_found;

  /// No description provided for @search_accuracy.
  ///
  /// In en, this message translates to:
  /// **'Search Accuracy'**
  String get search_accuracy;

  /// No description provided for @duration_difference.
  ///
  /// In en, this message translates to:
  /// **'Duration Difference'**
  String get duration_difference;

  /// No description provided for @only_select_matching_codecs.
  ///
  /// In en, this message translates to:
  /// **'Only select matching codecs'**
  String get only_select_matching_codecs;

  /// No description provided for @select_scenes.
  ///
  /// In en, this message translates to:
  /// **'Select scenes'**
  String get select_scenes;

  /// No description provided for @all_but_largest_resolution.
  ///
  /// In en, this message translates to:
  /// **'All but largest resolution'**
  String get all_but_largest_resolution;

  /// No description provided for @all_but_largest_file.
  ///
  /// In en, this message translates to:
  /// **'All but largest file'**
  String get all_but_largest_file;

  /// No description provided for @all_but_oldest.
  ///
  /// In en, this message translates to:
  /// **'All but oldest'**
  String get all_but_oldest;

  /// No description provided for @all_but_youngest.
  ///
  /// In en, this message translates to:
  /// **'All but youngest'**
  String get all_but_youngest;

  /// No description provided for @select_none.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get select_none;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @previous_page.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previous_page;

  /// No description provided for @next_page.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get next_page;

  /// No description provided for @scene_deduplication_page_count.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {totalPages}'**
  String scene_deduplication_page_count(int page, int totalPages);

  /// No description provided for @scene_tagger_result_count.
  ///
  /// In en, this message translates to:
  /// **'Result {index} of {total}'**
  String scene_tagger_result_count(int index, int total);

  /// No description provided for @delete_preset_confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This action cannot be undone.'**
  String delete_preset_confirm(String name);

  /// No description provided for @enter_preset_name.
  ///
  /// In en, this message translates to:
  /// **'Enter preset name'**
  String get enter_preset_name;

  /// No description provided for @delete_scene_confirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this scene?'**
  String get delete_scene_confirm;

  /// No description provided for @delete_selected_count.
  ///
  /// In en, this message translates to:
  /// **'Delete selected ({selectedCount})'**
  String delete_selected_count(int selectedCount);

  /// No description provided for @saved_presets.
  ///
  /// In en, this message translates to:
  /// **'Saved Presets'**
  String get saved_presets;

  /// No description provided for @current_settings.
  ///
  /// In en, this message translates to:
  /// **'Current Settings'**
  String get current_settings;

  /// No description provided for @available_presets.
  ///
  /// In en, this message translates to:
  /// **'Available Presets'**
  String get available_presets;

  /// No description provided for @existing_names_are_overwritten.
  ///
  /// In en, this message translates to:
  /// **'Existing names are overwritten'**
  String get existing_names_are_overwritten;

  /// No description provided for @active_settings_saved_server.
  ///
  /// In en, this message translates to:
  /// **'Current active settings will be saved to the server.'**
  String get active_settings_saved_server;

  /// No description provided for @failed_to_save_filter.
  ///
  /// In en, this message translates to:
  /// **'Failed to save filter: {error}'**
  String failed_to_save_filter(String error);

  /// No description provided for @failed_to_delete_preset.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete preset: {error}'**
  String failed_to_delete_preset(String error);

  /// No description provided for @sort_label.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sortLabel}'**
  String sort_label(String sortLabel);

  /// No description provided for @filters_count.
  ///
  /// In en, this message translates to:
  /// **'Filters: {count}'**
  String filters_count(int count);

  /// No description provided for @search_label.
  ///
  /// In en, this message translates to:
  /// **'Search: {query}'**
  String search_label(String query);

  /// No description provided for @failed_to_load_presets.
  ///
  /// In en, this message translates to:
  /// **'Failed to load presets: {error}'**
  String failed_to_load_presets(String error);

  /// No description provided for @saved_item.
  ///
  /// In en, this message translates to:
  /// **'Saved {item}'**
  String saved_item(String item);

  /// No description provided for @unable_to_load_stash_boxes.
  ///
  /// In en, this message translates to:
  /// **'Unable to load stash-boxes: {error}'**
  String unable_to_load_stash_boxes(String error);

  /// No description provided for @delete_n_scenes_question.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} scenes?'**
  String delete_n_scenes_question(int count);

  /// No description provided for @delete_scenes_help.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to remove only Stash metadata or delete the scene files and generated supporting files too.'**
  String get delete_scenes_help;

  /// No description provided for @deleted_n_scenes.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} scenes'**
  String deleted_n_scenes(int count);

  /// No description provided for @delete_failed_error.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String delete_failed_error(String error);

  /// No description provided for @configuration.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get configuration;

  /// No description provided for @missing_phashes_for_scenes.
  ///
  /// In en, this message translates to:
  /// **'Missing phashes for {count} scenes. Please run the phash generation task.'**
  String missing_phashes_for_scenes(int count);

  /// No description provided for @merge_editing_not_wired.
  ///
  /// In en, this message translates to:
  /// **'Merge editing is not wired in StashFlow yet.'**
  String get merge_editing_not_wired;

  /// No description provided for @duplicate_sets_count.
  ///
  /// In en, this message translates to:
  /// **'{count} duplicate sets'**
  String duplicate_sets_count(int count);

  /// No description provided for @duplicate_set_number.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Set {number}'**
  String duplicate_set_number(int number);

  /// No description provided for @resolution_dimensions.
  ///
  /// In en, this message translates to:
  /// **'{width}x{height}'**
  String resolution_dimensions(int width, int height);

  /// No description provided for @duration_seconds_format.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String duration_seconds_format(String seconds);

  /// No description provided for @bitrate_bps.
  ///
  /// In en, this message translates to:
  /// **'{bitrate} bps'**
  String bitrate_bps(int bitrate);

  /// No description provided for @o_count.
  ///
  /// In en, this message translates to:
  /// **'O {count}'**
  String o_count(int count);

  /// No description provided for @nTags.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no tags} =1{1 tag} other{{count} tags}}'**
  String nTags(num count);

  /// No description provided for @nGroups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no groups} =1{1 group} other{{count} groups}}'**
  String nGroups(num count);

  /// No description provided for @nMarkers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no markers} =1{1 marker} other{{count} markers}}'**
  String nMarkers(num count);

  /// No description provided for @nGalleries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no galleries} =1{1 gallery} other{{count} galleries}}'**
  String nGalleries(num count);

  /// No description provided for @scene_tagger_checked_matches_summary.
  ///
  /// In en, this message translates to:
  /// **'{checked} checked • {matches} matches'**
  String scene_tagger_checked_matches_summary(int checked, int matches);

  /// No description provided for @scene_tagger_page_summary.
  ///
  /// In en, this message translates to:
  /// **'{count} scenes on this page'**
  String scene_tagger_page_summary(int count);

  /// No description provided for @no_matched_scenes_yet.
  ///
  /// In en, this message translates to:
  /// **'No matched scenes yet.'**
  String get no_matched_scenes_yet;

  /// No description provided for @no_scenes_match_configuration.
  ///
  /// In en, this message translates to:
  /// **'No scenes match this configuration.'**
  String get no_scenes_match_configuration;

  /// No description provided for @scene_tagger_checked_count.
  ///
  /// In en, this message translates to:
  /// **'{count} checked'**
  String scene_tagger_checked_count(int count);

  /// No description provided for @scene_tagger_progress.
  ///
  /// In en, this message translates to:
  /// **'{checked} / {total}'**
  String scene_tagger_progress(int checked, int total);

  /// No description provided for @stats_library_stats_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Long press for library stats'**
  String get stats_library_stats_tooltip;

  /// No description provided for @scene_details_marker_created.
  ///
  /// In en, this message translates to:
  /// **'Marker created'**
  String get scene_details_marker_created;

  /// No description provided for @scene_details_failed_to_create_marker.
  ///
  /// In en, this message translates to:
  /// **'Failed to create marker: {error}'**
  String scene_details_failed_to_create_marker(String error);

  /// No description provided for @scene_details_delete_marker_title.
  ///
  /// In en, this message translates to:
  /// **'Delete marker'**
  String get scene_details_delete_marker_title;

  /// No description provided for @scene_details_delete_marker_content.
  ///
  /// In en, this message translates to:
  /// **'Delete marker \"{title}\"?'**
  String scene_details_delete_marker_content(String title);

  /// No description provided for @scene_details_marker_deleted.
  ///
  /// In en, this message translates to:
  /// **'Marker deleted'**
  String get scene_details_marker_deleted;

  /// No description provided for @scene_details_failed_to_delete_marker.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete marker: {error}'**
  String scene_details_failed_to_delete_marker(String error);

  /// No description provided for @scene_details_add_marker.
  ///
  /// In en, this message translates to:
  /// **'Add marker'**
  String get scene_details_add_marker;

  /// No description provided for @scene_details_create_marker.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get scene_details_create_marker;

  /// No description provided for @scene_details_delete_marker_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete marker {title}'**
  String scene_details_delete_marker_tooltip(String title);

  /// No description provided for @scenes_page_markers_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get scenes_page_markers_tooltip;

  /// No description provided for @auto_marker_name.
  ///
  /// In en, this message translates to:
  /// **'Marker name'**
  String get auto_marker_name;

  /// No description provided for @auto_missing_field.
  ///
  /// In en, this message translates to:
  /// **'Missing Field'**
  String get auto_missing_field;

  /// No description provided for @filter_markers_title.
  ///
  /// In en, this message translates to:
  /// **'Filter markers'**
  String get filter_markers_title;

  /// No description provided for @marker_title.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get marker_title;

  /// No description provided for @duration_title.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration_title;

  /// No description provided for @scene_title.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get scene_title;

  /// No description provided for @dates_title.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates_title;

  /// No description provided for @created_at_title.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get created_at_title;

  /// No description provided for @updated_at_title.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get updated_at_title;

  /// No description provided for @scene_date_title.
  ///
  /// In en, this message translates to:
  /// **'Scene Date'**
  String get scene_date_title;

  /// No description provided for @scene_created_at_title.
  ///
  /// In en, this message translates to:
  /// **'Scene Created At'**
  String get scene_created_at_title;

  /// No description provided for @scene_updated_at_title.
  ///
  /// In en, this message translates to:
  /// **'Scene Updated At'**
  String get scene_updated_at_title;

  /// No description provided for @organized_title.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get organized_title;

  /// No description provided for @interactive_title.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get interactive_title;

  /// No description provided for @scraped_metadata_title.
  ///
  /// In en, this message translates to:
  /// **'Scraped metadata'**
  String get scraped_metadata_title;

  /// No description provided for @local_scene_title.
  ///
  /// In en, this message translates to:
  /// **'Local scene'**
  String get local_scene_title;

  /// No description provided for @sort_markers_title.
  ///
  /// In en, this message translates to:
  /// **'Sort markers'**
  String get sort_markers_title;

  /// No description provided for @markers_title.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get markers_title;

  /// No description provided for @sub_group_count_title.
  ///
  /// In en, this message translates to:
  /// **'Sub-group Count'**
  String get sub_group_count_title;

  /// No description provided for @markers_browsing_mode_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Default browsing mode for markers'**
  String get markers_browsing_mode_subtitle;

  /// No description provided for @stats_subtitle_0_gb.
  ///
  /// In en, this message translates to:
  /// **'0.00 GB'**
  String get stats_subtitle_0_gb;

  /// No description provided for @stats_subtitle_0_unique_items.
  ///
  /// In en, this message translates to:
  /// **'0 unique items'**
  String get stats_subtitle_0_unique_items;

  /// No description provided for @markers_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search markers'**
  String get markers_search_hint;

  /// No description provided for @tags_title.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags_title;

  /// No description provided for @scenes_title.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get scenes_title;

  /// No description provided for @settings_config_backup_title.
  ///
  /// In en, this message translates to:
  /// **'App configuration'**
  String get settings_config_backup_title;

  /// No description provided for @settings_config_backup_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or replace user-facing settings and server profiles'**
  String get settings_config_backup_subtitle;

  /// No description provided for @settings_config_export.
  ///
  /// In en, this message translates to:
  /// **'Save configuration'**
  String get settings_config_export;

  /// No description provided for @settings_config_import.
  ///
  /// In en, this message translates to:
  /// **'Import configuration'**
  String get settings_config_import;

  /// No description provided for @settings_config_include_credentials.
  ///
  /// In en, this message translates to:
  /// **'Include credentials unencrypted'**
  String get settings_config_include_credentials;

  /// No description provided for @settings_config_credentials_warning.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this file can read your server credentials and app lock passcode.'**
  String get settings_config_credentials_warning;

  /// No description provided for @settings_config_exported.
  ///
  /// In en, this message translates to:
  /// **'Configuration saved'**
  String get settings_config_exported;

  /// No description provided for @settings_config_import_title.
  ///
  /// In en, this message translates to:
  /// **'Replace app configuration?'**
  String get settings_config_import_title;

  /// No description provided for @settings_config_import_summary.
  ///
  /// In en, this message translates to:
  /// **'This file contains {profileCount} server profiles. Importing replaces all current user-facing settings and profiles.'**
  String settings_config_import_summary(int profileCount);

  /// No description provided for @settings_config_import_confirm.
  ///
  /// In en, this message translates to:
  /// **'Replace configuration'**
  String get settings_config_import_confirm;

  /// No description provided for @settings_config_imported.
  ///
  /// In en, this message translates to:
  /// **'Configuration imported. Restart the app to apply every setting.'**
  String get settings_config_imported;

  /// No description provided for @settings_config_invalid.
  ///
  /// In en, this message translates to:
  /// **'The configuration file is invalid or unsupported.'**
  String get settings_config_invalid;

  /// No description provided for @settings_config_plaintext_label.
  ///
  /// In en, this message translates to:
  /// **'Credentials are stored as readable text in the exported file.'**
  String get settings_config_plaintext_label;

  /// No description provided for @scenes_field_production_date.
  ///
  /// In en, this message translates to:
  /// **'Production Date'**
  String get scenes_field_production_date;

  /// No description provided for @sort_o_count_all.
  ///
  /// In en, this message translates to:
  /// **'O-Count (including subsidiaries)'**
  String get sort_o_count_all;

  /// No description provided for @sort_performers_count_all.
  ///
  /// In en, this message translates to:
  /// **'Performer Count (including subsidiaries)'**
  String get sort_performers_count_all;

  /// No description provided for @sort_scene_marker_count.
  ///
  /// In en, this message translates to:
  /// **'Scene Marker Count'**
  String get sort_scene_marker_count;

  /// No description provided for @sort_sub_group_description.
  ///
  /// In en, this message translates to:
  /// **'Sub-Group Description'**
  String get sort_sub_group_description;

  /// No description provided for @sort_sub_group_order.
  ///
  /// In en, this message translates to:
  /// **'Sub-Group Order'**
  String get sort_sub_group_order;

  /// No description provided for @sort_scene_id.
  ///
  /// In en, this message translates to:
  /// **'Scene ID'**
  String get sort_scene_id;

  /// No description provided for @sort_scenes_updated_at.
  ///
  /// In en, this message translates to:
  /// **'Scene Updated At'**
  String get sort_scenes_updated_at;

  /// No description provided for @filter_ids.
  ///
  /// In en, this message translates to:
  /// **'IDs (comma-separated)'**
  String get filter_ids;

  /// No description provided for @filter_excluded_ids.
  ///
  /// In en, this message translates to:
  /// **'Excluded IDs (comma-separated)'**
  String get filter_excluded_ids;

  /// No description provided for @filter_depth.
  ///
  /// In en, this message translates to:
  /// **'Hierarchy Depth'**
  String get filter_depth;

  /// No description provided for @filter_distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get filter_distance;

  /// No description provided for @filter_endpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get filter_endpoint;

  /// No description provided for @filter_custom_fields.
  ///
  /// In en, this message translates to:
  /// **'Custom Fields'**
  String get filter_custom_fields;

  /// No description provided for @filter_field.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get filter_field;

  /// No description provided for @filter_values.
  ///
  /// In en, this message translates to:
  /// **'Values (comma-separated)'**
  String get filter_values;

  /// No description provided for @filter_folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get filter_folder;

  /// No description provided for @filter_photographer.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get filter_photographer;

  /// No description provided for @settings_playback_mpv_title.
  ///
  /// In en, this message translates to:
  /// **'Video decoding and output'**
  String get settings_playback_mpv_title;

  /// No description provided for @settings_playback_mpv_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies to newly created players. Restart the app to update active videos and preloaded feed players.'**
  String get settings_playback_mpv_subtitle;

  /// No description provided for @settings_playback_mpv_vo.
  ///
  /// In en, this message translates to:
  /// **'Video output (vo)'**
  String get settings_playback_mpv_vo;

  /// No description provided for @settings_playback_mpv_hwdec.
  ///
  /// In en, this message translates to:
  /// **'Hardware decoding (hwdec)'**
  String get settings_playback_mpv_hwdec;

  /// No description provided for @settings_playback_mpv_default.
  ///
  /// In en, this message translates to:
  /// **'Platform default'**
  String get settings_playback_mpv_default;

  /// No description provided for @settings_playback_mpv_software.
  ///
  /// In en, this message translates to:
  /// **'Software decoding (no)'**
  String get settings_playback_mpv_software;

  /// No description provided for @settings_playback_mpv_auto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (auto)'**
  String get settings_playback_mpv_auto;

  /// No description provided for @settings_playback_mpv_auto_safe.
  ///
  /// In en, this message translates to:
  /// **'Automatic, safe modes (auto-safe)'**
  String get settings_playback_mpv_auto_safe;

  /// No description provided for @settings_playback_mpv_auto_copy.
  ///
  /// In en, this message translates to:
  /// **'Automatic, copy-back (auto-copy)'**
  String get settings_playback_mpv_auto_copy;

  /// No description provided for @settings_playback_mpv_gpu.
  ///
  /// In en, this message translates to:
  /// **'GPU output (gpu)'**
  String get settings_playback_mpv_gpu;

  /// No description provided for @settings_playback_mpv_libmpv.
  ///
  /// In en, this message translates to:
  /// **'Embedded output (libmpv)'**
  String get settings_playback_mpv_libmpv;

  /// No description provided for @settings_playback_mpv_embed.
  ///
  /// In en, this message translates to:
  /// **'Direct Android output (mediacodec_embed)'**
  String get settings_playback_mpv_embed;

  /// No description provided for @settings_playback_mpv_mediacodec.
  ///
  /// In en, this message translates to:
  /// **'Android hardware decoder (mediacodec)'**
  String get settings_playback_mpv_mediacodec;

  /// No description provided for @settings_playback_mpv_mediacodec_copy.
  ///
  /// In en, this message translates to:
  /// **'Android hardware decoder, copy-back (mediacodec-copy)'**
  String get settings_playback_mpv_mediacodec_copy;

  /// No description provided for @settings_playback_mpv_embed_help.
  ///
  /// In en, this message translates to:
  /// **'Direct Android output selects mediacodec decoding and does not support mpv-rendered subtitles or video filters. Choosing another decoder restores the default output.'**
  String get settings_playback_mpv_embed_help;

  /// No description provided for @settings_playback_mpv_gpu_next.
  ///
  /// In en, this message translates to:
  /// **'GPU next output (gpu-next, Android)'**
  String get settings_playback_mpv_gpu_next;

  /// No description provided for @settings_playback_mpv_rendering.
  ///
  /// In en, this message translates to:
  /// **'Rendering and motion'**
  String get settings_playback_mpv_rendering;

  /// No description provided for @settings_playback_mpv_interpolation.
  ///
  /// In en, this message translates to:
  /// **'Frame interpolation (interpolation)'**
  String get settings_playback_mpv_interpolation;

  /// No description provided for @settings_playback_mpv_sync.
  ///
  /// In en, this message translates to:
  /// **'Video synchronization (video-sync)'**
  String get settings_playback_mpv_sync;

  /// No description provided for @settings_playback_mpv_tscale.
  ///
  /// In en, this message translates to:
  /// **'Interpolation filter (tscale)'**
  String get settings_playback_mpv_tscale;

  /// No description provided for @settings_playback_mpv_scale.
  ///
  /// In en, this message translates to:
  /// **'Upscaling filter (scale)'**
  String get settings_playback_mpv_scale;

  /// No description provided for @settings_playback_mpv_dscale.
  ///
  /// In en, this message translates to:
  /// **'Downscaling filter (dscale)'**
  String get settings_playback_mpv_dscale;

  /// No description provided for @settings_playback_mpv_cscale.
  ///
  /// In en, this message translates to:
  /// **'Chroma filter (cscale)'**
  String get settings_playback_mpv_cscale;

  /// No description provided for @settings_playback_mpv_deband.
  ///
  /// In en, this message translates to:
  /// **'Debanding (deband)'**
  String get settings_playback_mpv_deband;

  /// No description provided for @settings_playback_mpv_enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled (yes)'**
  String get settings_playback_mpv_enabled;

  /// No description provided for @settings_playback_mpv_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled (no)'**
  String get settings_playback_mpv_disabled;

  /// No description provided for @settings_playback_mpv_conf.
  ///
  /// In en, this message translates to:
  /// **'Custom mpv configuration'**
  String get settings_playback_mpv_conf;

  /// No description provided for @settings_playback_mpv_rendering_help.
  ///
  /// In en, this message translates to:
  /// **'New players only. Interpolation defaults to display-resample; desktop timing may limit it. Direct Android output ignores rendering options. Quality filters increase GPU load.'**
  String get settings_playback_mpv_rendering_help;

  /// No description provided for @settings_playback_mpv_conf_help.
  ///
  /// In en, this message translates to:
  /// **'One option=value per line, # comment lines or quoted values. Supported options below override selectors. No profiles, includes, scripts or app-owned options. mpv may ignore invalid values. Clear and save to reset; restart the app to update all players.'**
  String get settings_playback_mpv_conf_help;

  /// No description provided for @settings_playback_mpv_conf_invalid.
  ///
  /// In en, this message translates to:
  /// **'Use supported option=value lines (maximum 16,384 characters).'**
  String get settings_playback_mpv_conf_invalid;

  /// No description provided for @settings_playback_mpv_conf_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Restart the app to update all players.'**
  String get settings_playback_mpv_conf_saved;

  /// No description provided for @settings_playback_mpv_libmpv_software.
  ///
  /// In en, this message translates to:
  /// **'Embedded software output (libmpv)'**
  String get settings_playback_mpv_libmpv_software;

  /// No description provided for @settings_playback_mpv_vaapi.
  ///
  /// In en, this message translates to:
  /// **'VA-API decoding (vaapi)'**
  String get settings_playback_mpv_vaapi;

  /// No description provided for @settings_playback_mpv_vaapi_copy.
  ///
  /// In en, this message translates to:
  /// **'VA-API decoding, copy-back (vaapi-copy)'**
  String get settings_playback_mpv_vaapi_copy;

  /// No description provided for @settings_playback_mpv_nvdec.
  ///
  /// In en, this message translates to:
  /// **'NVIDIA decoding (nvdec)'**
  String get settings_playback_mpv_nvdec;

  /// No description provided for @settings_playback_mpv_nvdec_copy.
  ///
  /// In en, this message translates to:
  /// **'NVIDIA decoding, copy-back (nvdec-copy)'**
  String get settings_playback_mpv_nvdec_copy;

  /// No description provided for @settings_playback_mpv_vdpau_copy.
  ///
  /// In en, this message translates to:
  /// **'VDPAU decoding, copy-back (vdpau-copy)'**
  String get settings_playback_mpv_vdpau_copy;

  /// No description provided for @settings_playback_mpv_linux_help.
  ///
  /// In en, this message translates to:
  /// **'Linux uses embedded libmpv, not gpu-next or window-based outputs. Software output is slower and ignores GPU rendering settings. Decoder support depends on GPU and drivers; copy-back modes also work with software output. Unavailable decoders fall back to software decoding.'**
  String get settings_playback_mpv_linux_help;

  /// No description provided for @settings_interface_miniplayer_bottom_spacer.
  ///
  /// In en, this message translates to:
  /// **'Mini-player bottom spacer'**
  String get settings_interface_miniplayer_bottom_spacer;

  /// No description provided for @settings_interface_miniplayer_bottom_spacer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add space below the mini-player and floating controls when a system taskbar covers them.'**
  String get settings_interface_miniplayer_bottom_spacer_subtitle;

  /// No description provided for @settings_interface_miniplayer_bottom_offset.
  ///
  /// In en, this message translates to:
  /// **'Bottom offset'**
  String get settings_interface_miniplayer_bottom_offset;

  /// No description provided for @tools_library_scan.
  ///
  /// In en, this message translates to:
  /// **'Library scan'**
  String get tools_library_scan;

  /// No description provided for @tools_generate_content.
  ///
  /// In en, this message translates to:
  /// **'Generate content'**
  String get tools_generate_content;

  /// No description provided for @tools_scan_description.
  ///
  /// In en, this message translates to:
  /// **'Find new and changed files on the server.'**
  String get tools_scan_description;

  /// No description provided for @tools_generate_description.
  ///
  /// In en, this message translates to:
  /// **'Generate media for your library using current server preview settings.'**
  String get tools_generate_description;

  /// No description provided for @tools_run_all.
  ///
  /// In en, this message translates to:
  /// **'Run for entire library'**
  String get tools_run_all;

  /// No description provided for @tools_run_selected.
  ///
  /// In en, this message translates to:
  /// **'Run for selected folders'**
  String get tools_run_selected;

  /// No description provided for @tools_task_options.
  ///
  /// In en, this message translates to:
  /// **'Task options'**
  String get tools_task_options;

  /// No description provided for @tools_options_sync.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved automatically to the active server and shared with its web app.'**
  String get tools_options_sync;

  /// No description provided for @tools_option_covers.
  ///
  /// In en, this message translates to:
  /// **'Scene covers'**
  String get tools_option_covers;

  /// No description provided for @tools_option_previews.
  ///
  /// In en, this message translates to:
  /// **'Video previews'**
  String get tools_option_previews;

  /// No description provided for @tools_option_image_previews.
  ///
  /// In en, this message translates to:
  /// **'Animated image previews'**
  String get tools_option_image_previews;

  /// No description provided for @tools_option_sprites.
  ///
  /// In en, this message translates to:
  /// **'Sprites and VTT files'**
  String get tools_option_sprites;

  /// No description provided for @tools_option_phashes.
  ///
  /// In en, this message translates to:
  /// **'Video perceptual hashes'**
  String get tools_option_phashes;

  /// No description provided for @tools_option_image_thumbnails.
  ///
  /// In en, this message translates to:
  /// **'Image thumbnails'**
  String get tools_option_image_thumbnails;

  /// No description provided for @tools_option_image_phashes.
  ///
  /// In en, this message translates to:
  /// **'Image perceptual hashes'**
  String get tools_option_image_phashes;

  /// No description provided for @tools_option_clip_previews.
  ///
  /// In en, this message translates to:
  /// **'Clip previews'**
  String get tools_option_clip_previews;

  /// No description provided for @tools_option_rescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan unchanged files'**
  String get tools_option_rescan;

  /// No description provided for @tools_option_markers.
  ///
  /// In en, this message translates to:
  /// **'Marker videos'**
  String get tools_option_markers;

  /// No description provided for @tools_option_marker_previews.
  ///
  /// In en, this message translates to:
  /// **'Animated marker previews'**
  String get tools_option_marker_previews;

  /// No description provided for @tools_option_marker_screenshots.
  ///
  /// In en, this message translates to:
  /// **'Marker screenshots'**
  String get tools_option_marker_screenshots;

  /// No description provided for @tools_option_transcodes.
  ///
  /// In en, this message translates to:
  /// **'Transcodes'**
  String get tools_option_transcodes;

  /// No description provided for @tools_option_heatmaps.
  ///
  /// In en, this message translates to:
  /// **'Interactive heatmaps and speeds'**
  String get tools_option_heatmaps;

  /// No description provided for @tools_option_overwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing generated files'**
  String get tools_option_overwrite;

  /// No description provided for @tools_overwrite_warning.
  ///
  /// In en, this message translates to:
  /// **'Existing generated media will be replaced.'**
  String get tools_overwrite_warning;

  /// No description provided for @tools_load_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load server task settings. Check the connection and retry.'**
  String get tools_load_failed;

  /// No description provided for @tools_save_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this change to the server. The previous value was restored; try again.'**
  String get tools_save_failed;

  /// No description provided for @tools_start_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the job was queued. Check the server queue before trying again.'**
  String get tools_start_failed;

  /// No description provided for @tools_job_queued.
  ///
  /// In en, this message translates to:
  /// **'Job {id} queued on the server.'**
  String tools_job_queued(String id);

  /// No description provided for @tools_select_folders.
  ///
  /// In en, this message translates to:
  /// **'Select server folders'**
  String get tools_select_folders;

  /// No description provided for @tools_server_folders.
  ///
  /// In en, this message translates to:
  /// **'Browse or enter paths on the server, then add each folder to the selection.'**
  String get tools_server_folders;

  /// No description provided for @tools_server_path.
  ///
  /// In en, this message translates to:
  /// **'Server folder path'**
  String get tools_server_path;

  /// No description provided for @tools_browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get tools_browse;

  /// No description provided for @tools_parent_folder.
  ///
  /// In en, this message translates to:
  /// **'Up to parent folder'**
  String get tools_parent_folder;

  /// No description provided for @tools_directory_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not list this server folder. Check the path and retry, or enter a path manually.'**
  String get tools_directory_failed;

  /// No description provided for @tools_job_queue.
  ///
  /// In en, this message translates to:
  /// **'Server job queue'**
  String get tools_job_queue;

  /// No description provided for @tools_jobs_empty.
  ///
  /// In en, this message translates to:
  /// **'No jobs in the server queue.'**
  String get tools_jobs_empty;

  /// No description provided for @tools_jobs_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the server queue. Check the connection and retry.'**
  String get tools_jobs_failed;

  /// No description provided for @tools_job_ready.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get tools_job_ready;

  /// No description provided for @tools_job_running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get tools_job_running;

  /// No description provided for @tools_job_stopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping'**
  String get tools_job_stopping;

  /// No description provided for @tools_job_finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get tools_job_finished;

  /// No description provided for @tools_job_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tools_job_cancelled;

  /// No description provided for @tools_job_failed.
  ///
  /// In en, this message translates to:
  /// **'Job failed'**
  String get tools_job_failed;

  /// No description provided for @tools_job_eta.
  ///
  /// In en, this message translates to:
  /// **'About {seconds} seconds remaining'**
  String tools_job_eta(int seconds);

  /// No description provided for @tools_stop_job.
  ///
  /// In en, this message translates to:
  /// **'Stop job'**
  String get tools_stop_job;

  /// No description provided for @tools_stop_all_jobs.
  ///
  /// In en, this message translates to:
  /// **'Stop all server jobs'**
  String get tools_stop_all_jobs;

  /// No description provided for @tools_stop_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not stop the job. Check the server queue and retry.'**
  String get tools_stop_failed;

  /// No description provided for @tv_quick_menu.
  ///
  /// In en, this message translates to:
  /// **'Quick Menu'**
  String get tv_quick_menu;

  /// No description provided for @tv_now_playing.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get tv_now_playing;

  /// No description provided for @tv_scroll_to_top.
  ///
  /// In en, this message translates to:
  /// **'Scroll to top'**
  String get tv_scroll_to_top;

  /// No description provided for @tv_press_back_again_to_exit.
  ///
  /// In en, this message translates to:
  /// **'Press Back again to exit'**
  String get tv_press_back_again_to_exit;

  /// No description provided for @tv_quick_menu_hint.
  ///
  /// In en, this message translates to:
  /// **'Hold OK for details · Hold Left for menu · Hold Up for top bar · Hold Back for Quick Menu'**
  String get tv_quick_menu_hint;

  /// No description provided for @tv_watch_fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Watch fullscreen'**
  String get tv_watch_fullscreen;

  /// No description provided for @tv_player_quick_settings.
  ///
  /// In en, this message translates to:
  /// **'Player settings'**
  String get tv_player_quick_settings;

  /// No description provided for @tv_image_zoom_toggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle zoom'**
  String get tv_image_zoom_toggle;

  /// No description provided for @tv_toggle_slideshow.
  ///
  /// In en, this message translates to:
  /// **'Toggle slideshow'**
  String get tv_toggle_slideshow;

  /// No description provided for @tv_navigation_menu.
  ///
  /// In en, this message translates to:
  /// **'Navigation menu'**
  String get tv_navigation_menu;

  /// No description provided for @mini_player_semantics_label.
  ///
  /// In en, this message translates to:
  /// **'Now playing: {title}. Open scene details.'**
  String mini_player_semantics_label(String title);

  /// No description provided for @settings_server_url_required.
  ///
  /// In en, this message translates to:
  /// **'Enter the server URL.'**
  String get settings_server_url_required;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
