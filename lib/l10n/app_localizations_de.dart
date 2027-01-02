// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get local_captions_cancel_download => 'Download abbrechen';

  @override
  String get local_captions_download_speech => 'Sprachmodelle herunterladen';

  @override
  String get local_captions_download_translation =>
      'Übersetzungsmodelle herunterladen';

  @override
  String get local_captions_advanced => 'Erweiterte Einstellungen';

  @override
  String get local_captions_auto_model =>
      'Automatisch (heruntergeladene Modelle)';

  @override
  String get local_captions_catalog_help =>
      'Kompatible Whisper-, Transducer-, SenseVoice-, Paraformer- und Marian-OPUS-MT-Modelle auf Hugging Face durchsuchen. Modellkarte und Lizenz prüfen; große Modelle können den Gerätespeicher überfordern.';

  @override
  String get local_captions_catalog_error =>
      'Modellkatalog konnte nicht geladen werden. Verbindung prüfen und erneut versuchen.';

  @override
  String get local_captions_incompatible =>
      'Dieses Repository enthält kein kompatibles Modellformat.';

  @override
  String get local_captions_downloaded => 'Heruntergeladene Modelle';

  @override
  String get local_captions_multilingual => 'Mehrsprachig';

  @override
  String get local_captions_configure => 'Transkription und Übersetzung';

  @override
  String get local_captions_transcription => 'Transkription';

  @override
  String get local_captions_translation => 'Übersetzung';

  @override
  String get local_captions_transcribe_with => 'Transkribieren mit';

  @override
  String get local_captions_translate_with => 'Übersetzen mit';

  @override
  String get local_captions_engine_local => 'Auf dem Gerät';

  @override
  String get local_captions_engine_api => 'OpenAI-kompatible API';

  @override
  String get local_captions_engine_subtitles =>
      'Überspringen – vorhandene Untertitel übersetzen';

  @override
  String get local_captions_engine_off => 'Überspringen';

  @override
  String get local_captions_subtitle_input => 'Zu übersetzende Untertitel';

  @override
  String get local_captions_subtitles_help =>
      'Die Übersetzung liest vorhandene Untertitel der Szene, statt den Ton auszuwerten.';

  @override
  String get local_captions_remote_speech_help =>
      'Sendet Audio an den Server, statt ein heruntergeladenes Sprachmodell zu verwenden.';

  @override
  String get local_captions_remote_translate_help =>
      'Sendet Untertiteltext an einen Chat-Server, statt heruntergeladene Übersetzungsmodelle zu verwenden.';

  @override
  String get local_captions_remote_source_required =>
      'Wähle die Ausgangssprache: Heruntergeladene Übersetzungsmodelle benötigen sie.';

  @override
  String get local_captions_remote_url => 'API-Basis-URL';

  @override
  String get local_captions_remote_key => 'API-Schlüssel';

  @override
  String get local_captions_remote_speech_model => 'Transkriptionsmodell';

  @override
  String get local_captions_remote_translation_model => 'Übersetzungsmodell';

  @override
  String get local_captions_remote_translation_url =>
      'Basis-URL der Übersetzungs-API';

  @override
  String get local_captions_remote_translation_url_help =>
      'Optional. Leer lassen, um auf dem Transkriptionsserver zu übersetzen, oder einen Chat-Server wie llama.cpp eingeben.';

  @override
  String get local_captions_remote_translation_key =>
      'API-Schlüssel für Übersetzung';

  @override
  String get local_captions_remote_invalid =>
      'Gib eine gültige http(s)-URL und Modellnamen ein.';

  @override
  String get local_captions_remote_check => 'Server prüfen';

  @override
  String local_captions_remote_check_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle',
      one: '1 Modell',
    );
    return 'Verbunden · $_temp0';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'Serverprüfung fehlgeschlagen: $reason';
  }

  @override
  String get local_captions_source => 'Ausgangssprache';

  @override
  String get local_captions_output => 'Zielsprache';

  @override
  String get local_captions_automatic => 'Automatisch erkennen';

  @override
  String get local_captions_model_default => 'Modellstandard';

  @override
  String get local_captions_auto_help =>
      'Mehrsprachiges Whisper und SenseVoice erkennen jedes Sprachsegment. Reine englische .en-Modelle nicht. Bei gemischter oder sehr kurzer Sprache kann eine feste Sprache nötig sein.';

  @override
  String get local_captions_window => 'Audiofenster';

  @override
  String get local_captions_threads => 'Threads für Spracherkennung';

  @override
  String get local_captions_threshold => 'Schwelle zur Spracherkennung';

  @override
  String get local_captions_threshold_help =>
      'Niedrigere Werte erfassen leisere Sprache; höhere Werte filtern mehr Rauschen.';

  @override
  String get local_captions_acceleration => 'Hardwarebeschleunigung';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return 'Verwendet $accelerator für Sprachmodelle mit nicht quantisierten Graphen. Quantisierte Modelle (int8) nutzen die CPU.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'Dieses Gerät hat keinen unterstützten Sprachbeschleuniger; die Erkennung nutzt die CPU.';

  @override
  String get local_captions_delay => 'Untertitelverzögerung';

  @override
  String get local_captions_bilingual => 'Original mit Übersetzung anzeigen';

  @override
  String local_captions_missing_pair(String source, String target) {
    return 'Kein Modell für $source → $target heruntergeladen. Passendes Übersetzungsmodell in den Einstellungen wählen.';
  }

  @override
  String local_captions_detected(String language) {
    return 'Erkannte Sprache: $language';
  }

  @override
  String get local_captions_model_missing =>
      'Lade ein Sprachmodell herunter, um zu beginnen.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'Afrikaans',
      'am': 'Amharisch',
      'ar': 'Arabisch',
      'as': 'Assamesisch',
      'az': 'Aserbaidschanisch',
      'ba': 'Baschkirisch',
      'be': 'Belarussisch',
      'bg': 'Bulgarisch',
      'bn': 'Bengalisch',
      'bo': 'Tibetisch',
      'br': 'Bretonisch',
      'bs': 'Bosnisch',
      'ca': 'Katalanisch',
      'cs': 'Tschechisch',
      'cy': 'Walisisch',
      'da': 'Dänisch',
      'de': 'Deutsch',
      'el': 'Griechisch',
      'en': 'Englisch',
      'es': 'Spanisch',
      'et': 'Estnisch',
      'eu': 'Baskisch',
      'fa': 'Persisch',
      'fi': 'Finnisch',
      'fo': 'Färöisch',
      'fr': 'Französisch',
      'gl': 'Galicisch',
      'gu': 'Gujarati',
      'ha': 'Haussa',
      'haw': 'Hawaiisch',
      'he': 'Hebräisch',
      'hi': 'Hindi',
      'hr': 'Kroatisch',
      'ht': 'Haiti-Kreolisch',
      'hu': 'Ungarisch',
      'hy': 'Armenisch',
      'id': 'Indonesisch',
      'is': 'Isländisch',
      'it': 'Italienisch',
      'ja': 'Japanisch',
      'jw': 'Javanisch',
      'ka': 'Georgisch',
      'kk': 'Kasachisch',
      'km': 'Khmer',
      'kn': 'Kannada',
      'ko': 'Koreanisch',
      'la': 'Latein',
      'lb': 'Luxemburgisch',
      'ln': 'Lingala',
      'lo': 'Laotisch',
      'lt': 'Litauisch',
      'lv': 'Lettisch',
      'mg': 'Malagasy',
      'mi': 'Māori',
      'mk': 'Mazedonisch',
      'ml': 'Malayalam',
      'mn': 'Mongolisch',
      'mr': 'Marathi',
      'ms': 'Malaiisch',
      'mt': 'Maltesisch',
      'my': 'Birmanisch',
      'ne': 'Nepalesisch',
      'nl': 'Niederländisch',
      'nn': 'Norwegisch (Nynorsk)',
      'no': 'Norwegisch',
      'oc': 'Okzitanisch',
      'pa': 'Punjabi',
      'pl': 'Polnisch',
      'ps': 'Paschtu',
      'pt': 'Portugiesisch',
      'ro': 'Rumänisch',
      'ru': 'Russisch',
      'sa': 'Sanskrit',
      'sd': 'Sindhi',
      'si': 'Singhalesisch',
      'sk': 'Slowakisch',
      'sl': 'Slowenisch',
      'sn': 'Shona',
      'so': 'Somali',
      'sq': 'Albanisch',
      'sr': 'Serbisch',
      'su': 'Sundanesisch',
      'sv': 'Schwedisch',
      'sw': 'Suaheli',
      'ta': 'Tamil',
      'te': 'Telugu',
      'tg': 'Tadschikisch',
      'th': 'Thailändisch',
      'tk': 'Turkmenisch',
      'tl': 'Filipino',
      'tr': 'Türkisch',
      'tt': 'Tatarisch',
      'uk': 'Ukrainisch',
      'ur': 'Urdu',
      'uz': 'Usbekisch',
      'vi': 'Vietnamesisch',
      'yi': 'Jiddisch',
      'yo': 'Yoruba',
      'zh': 'Chinesisch',
      'yue': 'Kantonesisch',
      'zh_Hant': 'Chinesisch (traditionell)',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => 'Generierte Untertitel';

  @override
  String get local_captions_help =>
      'Ton beim Ansehen transkribieren oder Untertitel übersetzen – auf diesem Gerät oder über einen OpenAI-kompatiblen Server. Downloads können mobile Daten verbrauchen; Start und Spulen benötigen Vorbereitungszeit.';

  @override
  String get local_captions_speech_models => 'Sprachmodelle';

  @override
  String get local_captions_translation_models => 'Übersetzungsmodelle';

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
  String get local_captions_chinese_simplified => 'Chinesisch (vereinfacht)';

  @override
  String get local_captions_select => 'Modell verwenden';

  @override
  String get local_captions_model_error =>
      'Modellaktion fehlgeschlagen. Speicher und Verbindung prüfen und erneut versuchen.';

  @override
  String get local_captions_mismatch =>
      'Ein Übersetzungsmodell für die Ausgangs- und Zielsprache herunterladen.';

  @override
  String get local_captions_transcribe => 'Untertitel generieren…';

  @override
  String get local_captions_preparing => 'Untertitel werden erstellt…';

  @override
  String get local_captions_failed =>
      'Untertitel fehlgeschlagen. Im Untertitelmenü erneut versuchen.';

  @override
  String get local_captions_unsupported =>
      'Lokale Untertitel benötigen einen nativen Player. Web und Casting werden nicht unterstützt.';

  @override
  String get local_captions_manage => 'Untertitelmodelle verwalten';

  @override
  String get video_debug_format => 'MIME-Typ';

  @override
  String get video_debug_variant => 'Variante';

  @override
  String get video_debug_source => 'Quelle';

  @override
  String get video_debug_decoder => 'Decoder';

  @override
  String get video_debug_codec => 'Codec';

  @override
  String get video_debug_hardware => 'Aktive Hardwaredekodierung';

  @override
  String get video_debug_output => 'Videoausgabe';

  @override
  String get video_debug_pixel_format => 'Pixelformat';

  @override
  String get video_debug_performance => 'Leistung';

  @override
  String get video_debug_source_fps => 'Quellbildrate';

  @override
  String get video_debug_output_fps => 'Ausgabebildrate';

  @override
  String get video_debug_decoder_drops => 'Decoder: verworfene Frames';

  @override
  String get video_debug_output_drops => 'Ausgabe: verworfene Frames';

  @override
  String get video_debug_av_sync => 'A/V-Synchronisierung';

  @override
  String get video_debug_cache => 'Demuxer-Cache';

  @override
  String get video_debug_buffer => 'Vorausgepuffert';

  @override
  String get video_debug_startup => 'Start';

  @override
  String get video_debug_prewarm => 'Vorwärmen';

  @override
  String get video_debug_success => 'Erfolgreich';

  @override
  String get video_debug_failed => 'Fehlgeschlagen';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'Token';

  @override
  String get filter_value => 'Wert';

  @override
  String get common_yes => 'Ja';

  @override
  String get common_no => 'Nein';

  @override
  String get common_clear_history => 'Verlauf löschen';

  @override
  String get nav_scenes => 'Szenen';

  @override
  String get nav_performers => 'Darsteller';

  @override
  String get nav_studios => 'Studios';

  @override
  String get nav_tags => 'Tags';

  @override
  String get nav_galleries => 'Galerien';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Szenen',
      one: '1 Szene',
      zero: 'keine Szenen',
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
      other: '$countString Darsteller',
      one: '1 Darsteller',
      zero: 'keine Darsteller',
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
  String get common_reset => 'Zurücksetzen';

  @override
  String get common_apply => 'Anwenden';

  @override
  String get common_save_default => 'Als Standard speichern';

  @override
  String get common_advanced_sort_options => 'Erweiterte Sortieroptionen';

  @override
  String get common_sort_method => 'Sortiermethode';

  @override
  String get common_direction => 'Richtung';

  @override
  String get common_ascending => 'Aufsteigend';

  @override
  String get common_descending => 'Absteigend';

  @override
  String get common_favorites_only => 'Nur Favoriten';

  @override
  String get common_apply_sort => 'Sortierung anwenden';

  @override
  String get common_apply_filters => 'Filter anwenden';

  @override
  String get common_view_all => 'Alle anzeigen';

  @override
  String get common_default => 'Standard';

  @override
  String get common_later => 'Später';

  @override
  String get common_release_details => 'Versionsdetails';

  @override
  String get common_configure_now => 'Jetzt konfigurieren';

  @override
  String get common_clear_rating => 'Bewertung löschen';

  @override
  String get common_no_media => 'Keine Medien verfügbar';

  @override
  String get common_show => 'Anzeigen';

  @override
  String get common_hide => 'Ausblenden';

  @override
  String get galleries_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get common_setup_required => 'Einrichtung erforderlich';

  @override
  String get common_update_available => 'Update verfügbar';

  @override
  String get details_studio => 'Studio-Details';

  @override
  String get details_performer => 'Darsteller-Details';

  @override
  String get details_tag => 'Tag-Details';

  @override
  String get details_scene => 'Szenen-Details';

  @override
  String get details_gallery => 'Galerie-Details';

  @override
  String get details_image => 'Bilddetails';

  @override
  String get studios_filter_title => 'Studios filtern';

  @override
  String get studios_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get sort_name => 'Name';

  @override
  String get sort_scene_count => 'Szenenanzahl';

  @override
  String get sort_rating => 'Bewertung';

  @override
  String get sort_updated_at => 'Aktualisiert am';

  @override
  String get sort_created_at => 'Erstellt am';

  @override
  String get sort_random => 'Zufällig';

  @override
  String get sort_file_mod_time => 'Dateiänderungszeit';

  @override
  String get sort_filesize => 'Dateigröße';

  @override
  String get sort_o_count => 'O-Zähler';

  @override
  String get sort_height => 'Größe';

  @override
  String get sort_birthdate => 'Geburtsdatum';

  @override
  String get sort_tag_count => 'Anzahl Tags';

  @override
  String get sort_play_count => 'Wiedergabeanzahl';

  @override
  String get sort_o_counter => 'O-Zähler';

  @override
  String get sort_zip_file_count => 'Anzahl von ZIP-Dateien';

  @override
  String get sort_last_o_at => 'Letzte O-Aktivität';

  @override
  String get sort_latest_scene => 'Neueste Szene';

  @override
  String get sort_career_start => 'Karrierebeginn';

  @override
  String get sort_career_end => 'Karriereende';

  @override
  String get sort_weight => 'Gewicht';

  @override
  String get sort_measurements => 'Maße';

  @override
  String get sort_scenes_duration => 'Gesamte Szenendauer';

  @override
  String get sort_scenes_size => 'Gesamtgröße der Szenen';

  @override
  String get sort_images_count => 'Bilderanzahl';

  @override
  String get sort_galleries_count => 'Galerienanzahl';

  @override
  String get sort_child_count => 'Anzahl Unterstudios';

  @override
  String get sort_performers_count => 'Darstelleranzahl';

  @override
  String get sort_groups_count => 'Gruppenanzahl';

  @override
  String get sort_marker_count => 'Marker-Anzahl';

  @override
  String get sort_studios_count => 'Studiosanzahl';

  @override
  String get sort_penis_length => 'Penislänge';

  @override
  String get sort_last_played_at => 'Zuletzt abgespielt am';

  @override
  String get studios_sort_saved =>
      'Sortiereinstellungen als Standard gespeichert';

  @override
  String get studios_no_random =>
      'Keine Studios für zufällige Navigation verfügbar';

  @override
  String get tags_filter_title => 'Tags filtern';

  @override
  String get tags_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get tags_sort_title => 'Tags sortieren';

  @override
  String get tags_sort_saved => 'Sortiereinstellungen als Standard gespeichert';

  @override
  String get tags_no_random => 'Keine Tags für zufällige Navigation verfügbar';

  @override
  String get scenes_no_random =>
      'Keine Szenen für zufällige Navigation verfügbar';

  @override
  String get performers_no_random =>
      'Keine Darsteller für zufällige Navigation verfügbar';

  @override
  String get galleries_no_random =>
      'Keine Galerien für zufällige Navigation verfügbar';

  @override
  String common_error(String message) {
    return 'Fehler: $message';
  }

  @override
  String get common_no_media_available => 'keine Medien verfügbar';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => 'Suchen...';

  @override
  String get common_pause => 'Pause';

  @override
  String get common_play => 'Wiedergabe';

  @override
  String get common_refresh => 'Aktualisieren';

  @override
  String get common_close => 'schließen';

  @override
  String get common_save => 'speichern';

  @override
  String get common_unmute => 'Ton an';

  @override
  String get common_mute => 'stumm';

  @override
  String get common_back => 'zurück';

  @override
  String get common_rate => 'bewerten';

  @override
  String get common_previous => 'zurück';

  @override
  String get common_next => 'weiter';

  @override
  String get common_favorite => 'Favorit';

  @override
  String get common_unfavorite => 'entfavorisieren';

  @override
  String get common_version => 'Version';

  @override
  String get common_loading => 'Wird geladen';

  @override
  String get common_unavailable => 'nicht verfügbar';

  @override
  String get common_details => 'Details';

  @override
  String get gallery_chapters_title => 'Kapitel';

  @override
  String gallery_chapter_image(int index) {
    return 'Bild $index';
  }

  @override
  String get gallery_code_title => 'Code';

  @override
  String get gallery_photographer_title => 'Fotograf';

  @override
  String get studio_hierarchy_title => 'Hierarchie';

  @override
  String get studio_parent_title => 'Übergeordnetes Studio';

  @override
  String get studio_children_title => 'Unterstudios';

  @override
  String get common_title => 'Titel';

  @override
  String get common_release_date => 'Veröffentlichungsdatum';

  @override
  String get common_url => 'URL';

  @override
  String get common_no_url => 'keine URL';

  @override
  String get common_sort => 'sortieren';

  @override
  String get common_filter => 'filtern';

  @override
  String get common_search => 'suchen';

  @override
  String get common_settings => 'Einstellungen';

  @override
  String get common_reset_to_1x => 'auf 1x zurücksetzen';

  @override
  String get common_skip_next => 'überspringen';

  @override
  String get common_skip_previous => 'Vorheriges überspringen';

  @override
  String get common_select_subtitle => 'Untertitel wählen';

  @override
  String get common_playback_speed => 'Tempo';

  @override
  String get common_pip => 'Bild-im-Bild';

  @override
  String get common_exit_pip => 'Bild-im-Bild beenden';

  @override
  String get common_toggle_fullscreen => 'Vollbild umschalten';

  @override
  String get common_exit_fullscreen => 'Vollbild beenden';

  @override
  String get common_copy_logs => 'Logs kopieren';

  @override
  String get common_clear_logs => 'Logs löschen';

  @override
  String get common_enable_autoscroll => 'Auto-Scroll an';

  @override
  String get common_disable_autoscroll => 'Auto-Scroll aus';

  @override
  String get request_timed_out =>
      'Die Anfrage hat zu lange gedauert. Versuche es erneut.';

  @override
  String get request_network_failed =>
      'Der Server ist nicht erreichbar. Prüfe die Adresse und deine Verbindung.';

  @override
  String get request_access_denied =>
      'Zugriff verweigert. Prüfe deine Zugangsdaten und Berechtigungen.';

  @override
  String get request_invalid_response =>
      'Der Server hat eine unerwartete Antwort gesendet.';

  @override
  String get request_server_failed =>
      'Der Server konnte die Anfrage nicht abschließen.';

  @override
  String get request_error_check_log =>
      'Serverfehler. Bitte prüfe das Debug-Log.';

  @override
  String get request_failed => 'Die Anfrage konnte nicht abgeschlossen werden.';

  @override
  String get common_retry => 'Wiederholen';

  @override
  String get common_no_items => 'Keine Einträge gefunden';

  @override
  String get common_none => 'Keine';

  @override
  String get common_any => 'Alle';

  @override
  String get common_name => 'Name';

  @override
  String get common_date => 'Datum';

  @override
  String get common_rating => 'Bewertung';

  @override
  String get common_image_count => 'Anzahl der Bilder';

  @override
  String get common_filepath => 'Dateipfad';

  @override
  String get common_random => 'Zufällig';

  @override
  String get common_no_media_found => 'Keine Medien gefunden';

  @override
  String common_not_found(String item) {
    return '$item nicht gefunden';
  }

  @override
  String get common_add_favorite => 'Zu Favoriten hinzufügen';

  @override
  String get common_remove_favorite => 'Aus Favoriten entfernen';

  @override
  String get details_group => 'Gruppendetails';

  @override
  String get details_synopsis => 'Zusammenfassung';

  @override
  String get details_media => 'Medien';

  @override
  String get details_galleries => 'Galerien';

  @override
  String get details_tags => 'Tags';

  @override
  String get details_links => 'Links';

  @override
  String get details_appears_with => 'Tritt auf mit';

  @override
  String get details_scene_scrape => 'Metadaten scrapen';

  @override
  String get details_show_more => 'Mehr anzeigen';

  @override
  String get common_more => 'Mehr';

  @override
  String get details_show_less => 'Weniger anzeigen';

  @override
  String get details_more_from_studio => 'Mehr vom Studio';

  @override
  String get details_more_from_folder => 'Mehr aus diesem Ordner';

  @override
  String get details_more_from_performers => 'Mehr von den Darstellern';

  @override
  String details_more_from_performer(String performer) {
    return 'Mehr von $performer';
  }

  @override
  String get details_o_count_incremented => 'O-Zähler erhöht';

  @override
  String details_failed_update_rating(String error) {
    return 'Fehler beim Aktualisieren der Bewertung: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return 'Aktualisierung des Darstellers fehlgeschlagen: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Fehler beim Erhöhen des O-Zählers: $error';
  }

  @override
  String get details_scene_add_performer => 'Darsteller hinzufügen';

  @override
  String get details_scene_add_tag => 'Tag hinzufügen';

  @override
  String get details_scene_add_url => 'URL hinzufügen';

  @override
  String get details_scene_remove_url => 'URL entfernen';

  @override
  String get groups_title => 'Gruppen';

  @override
  String get groups_unnamed => 'Unbenannte Gruppe';

  @override
  String get groups_untitled => 'Unbenannte Gruppe';

  @override
  String get studios_title => 'Studios';

  @override
  String get studios_galleries_title => 'Studio-Galerien';

  @override
  String get studios_media_title => 'Studio-Medien';

  @override
  String get studios_sort_title => 'Studios sortieren';

  @override
  String get galleries_title => 'Galerien';

  @override
  String get galleries_sort_title => 'Galerien sortieren';

  @override
  String get galleries_all_images => 'Alle Bilder';

  @override
  String get galleries_filter_title => 'Galerien filtern';

  @override
  String get galleries_min_rating => 'Mindestbewertung';

  @override
  String get galleries_image_count => 'Anzahl der Bilder';

  @override
  String get galleries_organization => 'Organisation';

  @override
  String get galleries_organized_only => 'Nur organisiert';

  @override
  String get scenes_filter_title => 'Szenen filtern';

  @override
  String get scenes_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get scenes_watched => 'Gesehen';

  @override
  String get scenes_unwatched => 'Ungesehen';

  @override
  String get scenes_search_hint => 'Szenen suchen...';

  @override
  String get scenes_sort_header => 'Szenen sortieren';

  @override
  String get scenes_sort_duration => 'Dauer';

  @override
  String get scenes_sort_bitrate => 'Bitrate';

  @override
  String get scenes_sort_framerate => 'Bildrate';

  @override
  String get scenes_sort_file_count => 'Dateianzahl';

  @override
  String get scenes_sort_filesize => 'Dateigröße';

  @override
  String get scenes_sort_resolution => 'Auflösung';

  @override
  String get scenes_sort_last_played_at => 'Zuletzt gespielt am';

  @override
  String get scenes_sort_resume_time => 'Fortsetzungszeit';

  @override
  String get scenes_sort_play_duration => 'Wiedergabedauer';

  @override
  String get scenes_sort_interactive => 'Interaktiv';

  @override
  String get scenes_sort_interactive_speed => 'Interaktive Geschwindigkeit';

  @override
  String get scenes_sort_perceptual_similarity => 'Wahrnehmungsähnlichkeit';

  @override
  String get scenes_sort_performer_age => 'Alter der Darsteller';

  @override
  String get scenes_sort_studio => 'Studio';

  @override
  String get scenes_sort_path => 'Pfad';

  @override
  String get scenes_sort_file_mod_time => 'Datei-Änderungsdatum';

  @override
  String get scenes_sort_tag_count => 'Tag-Anzahl';

  @override
  String get scenes_sort_performer_count => 'Darstelleranzahl';

  @override
  String get scenes_sort_o_counter => 'O-Zähler';

  @override
  String get scenes_sort_last_o_at => 'Letzte O-Aktivität';

  @override
  String get scenes_sort_group_scene_number => 'Szenennummer in Gruppe/Film';

  @override
  String get scenes_sort_code => 'Code';

  @override
  String get scenes_sort_saved_default =>
      'Sortiereinstellungen als Standard gespeichert';

  @override
  String get scenes_sort_tooltip => 'Sortieroptionen';

  @override
  String get tags_search_hint => 'Tags suchen...';

  @override
  String get tags_sort_tooltip => 'Sortieroptionen';

  @override
  String get tags_filter_tooltip => 'Filteroptionen';

  @override
  String get performers_title => 'Darsteller';

  @override
  String get performers_sort_title => 'Darsteller sortieren';

  @override
  String get performers_filter_title => 'Darsteller filtern';

  @override
  String get performers_galleries_title => 'Alle Darsteller-Galerien';

  @override
  String get performers_media_title => 'Alle Darsteller-Medien';

  @override
  String get performers_gender => 'Geschlecht';

  @override
  String get performers_gender_any => 'Alle';

  @override
  String get performers_gender_female => 'Weiblich';

  @override
  String get performers_gender_male => 'Männlich';

  @override
  String get performers_gender_trans_female => 'Trans-weiblich';

  @override
  String get performers_gender_trans_male => 'Trans-männlich';

  @override
  String get performers_gender_intersex => 'Intersexuell';

  @override
  String get performers_gender_non_binary => 'Nicht-binär';

  @override
  String get performers_circumcised => 'Beschneidung';

  @override
  String get performers_circumcised_cut => 'Beschnitten';

  @override
  String get performers_circumcised_uncut => 'Unbeschnitten';

  @override
  String get performers_play_count => 'Wiedergabeanzahl';

  @override
  String get performers_field_disambiguation => 'Disambiguierung';

  @override
  String get performers_field_birthdate => 'Geburtsdatum';

  @override
  String get performers_field_deathdate => 'Todesdatum';

  @override
  String get performers_field_height_cm => 'Größe (cm)';

  @override
  String get performers_field_weight_kg => 'Gewicht (kg)';

  @override
  String get performers_field_measurements => 'Maße';

  @override
  String get performers_field_fake_tits => 'Künstliche Brüste';

  @override
  String get performers_field_penis_length => 'Penislänge';

  @override
  String get performers_field_ethnicity => 'Ethnie';

  @override
  String get performers_field_country => 'Land';

  @override
  String get performers_field_eye_color => 'Augenfarbe';

  @override
  String get performers_field_hair_color => 'Haarfarbe';

  @override
  String get performers_field_career_start => 'Karrierebeginn';

  @override
  String get performers_field_career_end => 'Karriereende';

  @override
  String get performers_field_tattoos => 'Tätowierungen';

  @override
  String get performers_field_piercings => 'Piercings';

  @override
  String get performers_field_aliases => 'Aliase';

  @override
  String get common_organized => 'Organisiert';

  @override
  String get scenes_duplicated => 'Dupliziert';

  @override
  String get random_studio => 'Zufälliges Studio';

  @override
  String get random_gallery => 'Zufällige Galerie';

  @override
  String get random_tag => 'Zufälliger Tag';

  @override
  String get random_scene => 'Zufällige Szene';

  @override
  String get random_performer => 'Zufälliger Darsteller';

  @override
  String get filter_modifier => 'Modifikator';

  @override
  String get filter_group_general => 'Allgemein';

  @override
  String get filter_group_performer => 'Darsteller';

  @override
  String get filter_group_library => 'Bibliothek';

  @override
  String get filter_group_metadata => 'Metadaten';

  @override
  String get filter_group_media_info => 'Medieninfo';

  @override
  String get filter_group_usage => 'Nutzung';

  @override
  String get filter_group_system => 'System';

  @override
  String get filter_group_physical => 'Physisch';

  @override
  String get common_aliases => 'Aliase';

  @override
  String get common_description => 'Beschreibung';

  @override
  String get common_stash_id => 'Stash-ID';

  @override
  String get filter_ignore_auto_tag => 'Automatisches Tagging ignorieren';

  @override
  String get tags_field_sort_name => 'Sortiername';

  @override
  String get tags_field_parent_tags => 'Übergeordnete Tags';

  @override
  String get tags_field_child_tags => 'Untergeordnete Tags';

  @override
  String get tags_field_parent_count => 'Anzahl übergeordneter Tags';

  @override
  String get tags_field_child_count => 'Anzahl untergeordneter Tags';

  @override
  String get groups_field_containing_groups => 'Enthaltende Gruppen';

  @override
  String get groups_field_sub_groups => 'Untergruppen';

  @override
  String get groups_field_containing_group_count =>
      'Anzahl enthaltender Gruppen';

  @override
  String get groups_field_front_image => 'Vorderes Bild';

  @override
  String get groups_field_back_image => 'Hinteres Bild';

  @override
  String get filter_equals => 'Gleich';

  @override
  String get filter_not_equals => 'Nicht gleich';

  @override
  String get filter_greater_than => 'Größer als';

  @override
  String get filter_less_than => 'Kleiner als';

  @override
  String get filter_includes => 'Inklusive';

  @override
  String get filter_excludes => 'Ausgeschlossen';

  @override
  String get filter_includes_all => 'Beinhaltet alles';

  @override
  String get filter_is_null => 'Ist null';

  @override
  String get filter_not_null => 'Ist nicht null';

  @override
  String get filter_matches_regex => 'Entspricht Regex';

  @override
  String get filter_not_matches_regex => 'Entspricht nicht Regex';

  @override
  String get filter_between => 'Zwischen';

  @override
  String get filter_not_between => 'Nicht dazwischen';

  @override
  String get filter_value_secondary => 'Zweiter Wert';

  @override
  String get images_resolution_title => 'Auflösung';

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
  String get images_orientation_title => 'Ausrichtung';

  @override
  String get common_or => 'ODER';

  @override
  String get scrape_from_url => 'Von URL scrapen';

  @override
  String get scenes_phash_started => 'pHash-Generierung gestartet';

  @override
  String scenes_phash_failed(Object error) {
    return 'Phash-Generierung fehlgeschlagen: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'Aktualisierung des Studios fehlgeschlagen: $error';
  }

  @override
  String get settings_title => 'Einstellungen';

  @override
  String get settings_customize => 'StashFlow anpassen';

  @override
  String get settings_customize_subtitle =>
      'Wiedergabe, Aussehen, Layout und Support-Tools an einem Ort optimieren.';

  @override
  String get settings_core_section => 'Kern-Einstellungen';

  @override
  String get settings_core_subtitle => 'Meistgenutzte Konfigurationsseiten';

  @override
  String get settings_server => 'Server';

  @override
  String get settings_server_subtitle => 'Verbindung und API-Konfiguration';

  @override
  String get settings_playback => 'Wiedergabe';

  @override
  String get settings_playback_subtitle => 'Player-Verhalten und Interaktionen';

  @override
  String get settings_keyboard => 'Tastatur';

  @override
  String get settings_keyboard_subtitle =>
      'Anpassbare Verknüpfungen und Hotkeys';

  @override
  String get settings_keyboard_title => 'Tastaturkürzel';

  @override
  String get settings_keyboard_reset_defaults => 'Auf Standard zurücksetzen';

  @override
  String get settings_keyboard_not_bound => 'Nicht zugewiesen';

  @override
  String get settings_keyboard_volume_up => 'Lauter';

  @override
  String get settings_keyboard_volume_down => 'Leiser';

  @override
  String get settings_keyboard_toggle_mute => 'Stummschaltung umschalten';

  @override
  String get settings_keyboard_toggle_fullscreen => 'Vollbild umschalten';

  @override
  String get settings_keyboard_next_scene => 'Nächste Szene';

  @override
  String get settings_keyboard_prev_scene => 'Vorherige Szene';

  @override
  String get settings_keyboard_increase_speed =>
      'Wiedergabegeschwindigkeit erhöhen';

  @override
  String get settings_keyboard_decrease_speed =>
      'Wiedergabegeschwindigkeit verringern';

  @override
  String get settings_keyboard_reset_speed =>
      'Wiedergabegeschwindigkeit zurücksetzen';

  @override
  String get settings_keyboard_close_player => 'Player schließen';

  @override
  String get settings_keyboard_next_image => 'Nächstes Bild';

  @override
  String get settings_keyboard_prev_image => 'Vorheriges Bild';

  @override
  String get settings_keyboard_go_back => 'Zurückgehen';

  @override
  String get settings_keyboard_play_pause_desc =>
      'Zwischen Wiedergabe und Pause umschalten';

  @override
  String get settings_keyboard_seek_forward_5_desc =>
      '5 Sekunden vorwärts springen';

  @override
  String get settings_keyboard_seek_backward_5_desc =>
      '5 Sekunden rückwärts springen';

  @override
  String get settings_keyboard_seek_forward_10_desc =>
      '10 Sekunden vorwärts springen';

  @override
  String get settings_keyboard_seek_backward_10_desc =>
      '10 Sekunden rückwärts springen';

  @override
  String get settings_keyboard_global_section => 'Globale Navigation';

  @override
  String get settings_keyboard_video_section => 'Videoplayer';

  @override
  String get settings_keyboard_image_section => 'Bildbetrachter';

  @override
  String get settings_keyboard_next_tab => 'Nächster Tab';

  @override
  String get settings_keyboard_previous_tab => 'Vorheriger Tab';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'Tab $number';
  }

  @override
  String get settings_keyboard_first_image => 'Erstes Bild';

  @override
  String get settings_keyboard_last_image => 'Letztes Bild';

  @override
  String get settings_keyboard_close_image => 'Bildbetrachter schließen';

  @override
  String get settings_keyboard_unbind => 'Verknüpfung aufheben';

  @override
  String get settings_keyboard_reset_confirm_title =>
      'Tastaturkürzel zurücksetzen?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'Alle benutzerdefinierten Tastaturkürzel werden durch die Standardeinstellungen ersetzt.';

  @override
  String get settings_keyboard_reserved =>
      'Diese Verknüpfung ist vom Browser oder Betriebssystem reserviert.';

  @override
  String get settings_keyboard_tab_reserved =>
      'Die Tab-Taste ist für die Tastaturnavigation reserviert.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return 'Verknüpfung verschoben von $action.';
  }

  @override
  String get settings_appearance => 'Erscheinungsbild';

  @override
  String get settings_appearance_subtitle => 'Design und Farben';

  @override
  String get settings_interface => 'Benutzeroberfläche';

  @override
  String get settings_interface_subtitle => 'Navigations- und Layout-Standards';

  @override
  String get settings_support => 'Support';

  @override
  String get settings_support_subtitle => 'Diagnose und Informationen';

  @override
  String get settings_develop => 'Entwickeln';

  @override
  String get settings_develop_subtitle => 'Erweiterte Tools und Overrides';

  @override
  String get settings_appearance_title => 'Darstellungs-Einstellungen';

  @override
  String get settings_appearance_theme_mode => 'Design-Modus';

  @override
  String get settings_appearance_theme_mode_subtitle =>
      'Wählen Sie, wie die App auf Helligkeitsänderungen reagiert';

  @override
  String get settings_appearance_theme_system => 'System';

  @override
  String get settings_appearance_theme_light => 'Hell';

  @override
  String get settings_appearance_theme_dark => 'Dunkel';

  @override
  String get settings_appearance_primary_color => 'Primärfarbe';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Wählen Sie eine Ausgangsfarbe für die Material 3-Palette';

  @override
  String get settings_appearance_advanced_theming => 'Erweitertes Theming';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      'Optimierungen für spezifische Bildschirmtypen';

  @override
  String get settings_appearance_true_black => 'Echtes Schwarz (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'Verwenden Sie rein schwarze Hintergründe im dunklen Modus, um Akku bei OLED-Bildschirmen zu sparen';

  @override
  String get settings_appearance_custom_hex => 'Benutzerdefinierte Hex-Farbe';

  @override
  String get settings_appearance_color_hue => 'Farbton';

  @override
  String get settings_appearance_color_saturation => 'Sättigung';

  @override
  String get settings_appearance_color_brightness => 'Helligkeit';

  @override
  String get settings_appearance_custom_hex_helper =>
      '6-stelligen RGB- oder 8-stelligen ARGB-Hexcode eingeben';

  @override
  String get settings_appearance_font_family => 'Schriftart';

  @override
  String get settings_appearance_font_family_subtitle =>
      'Schriftart der App auswählen';

  @override
  String get settings_appearance_font_system => 'Systemstandard';

  @override
  String get settings_appearance_font_serif => 'Serifenschrift';

  @override
  String get settings_appearance_font_monospace => 'Festbreitenschrift';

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
  String get settings_appearance_font_size => 'Globale UI-Skala';

  @override
  String get settings_appearance_font_size_subtitle =>
      'Skalieren Sie Typografie und Abstände proportional';

  @override
  String get settings_interface_title => 'Interface-Einstellungen';

  @override
  String get settings_interface_language => 'Sprache';

  @override
  String get settings_interface_language_subtitle =>
      'Die Standard-Systemsprache überschreiben';

  @override
  String get settings_interface_app_language => 'App-Sprache';

  @override
  String get settings_interface_navigation => 'Navigation';

  @override
  String get settings_interface_navigation_subtitle =>
      'Sichtbarkeit globaler Navigationskürzel';

  @override
  String get settings_interface_show_random =>
      'Zufalls-Navigationsschaltflächen anzeigen';

  @override
  String get settings_interface_show_random_subtitle =>
      'Schwebende Zufallsnavigationsschaltflächen auf Listen- und Detailseiten ein- oder ausblenden';

  @override
  String get settings_interface_auto_hide_app_bar =>
      'Obere App-Leiste beim Scrollen ausblenden';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      'Beim Scrollen nach unten ausblenden und beim Scrollen nach oben wieder anzeigen.';

  @override
  String get settings_interface_show_scene_metadata_section =>
      'Abschnitt für Szenenmetadaten anzeigen';

  @override
  String get settings_interface_hide_scene_metadata =>
      'Szenenmetadaten standardmäßig ausblenden';

  @override
  String get settings_interface_show_scene_progress =>
      'Wiedergabefortschritt anzeigen';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'Die gespeicherte Wiedergabeposition unter den Szenenvorschaubildern anzeigen.';

  @override
  String get scene_playback_progress => 'Wiedergabefortschritt';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      'Technische Szenenmetadaten erst nach Auswahl von „Metadaten anzeigen“ einblenden.';

  @override
  String get settings_interface_random_scene_filter =>
      'Aktive Filter für zufällige Szenen berücksichtigen';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      'Wenn aktiviert, verwendet die zufällige Szenennavigation die aktuellen Szenenfilter.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      'Schwerkraftgesteuerte Ausrichtung (Hauptseiten)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'Erlaube Hauptseiten, sich mithilfe des Gerätesensors zu drehen. Die Vollbild-Videowiedergabe verwendet eigene Ausrichtungseinstellungen.';

  @override
  String get settings_interface_show_edit => 'Bearbeiten-Schaltfläche anzeigen';

  @override
  String get settings_interface_show_edit_subtitle =>
      'Aktivieren oder deaktivieren Sie die Bearbeiten-Schaltfläche auf der Szenendetailseite';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'Echtes Szenenvideo im Miniplayer verwenden';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      'Zeigt bei aktiver Wiedergabe die Live-Videofläche statt des Szenen-Screenshots an.';

  @override
  String get details_show_metadata => 'Metadaten anzeigen';

  @override
  String get settings_interface_entity_image_filtering =>
      'Entitätsbildfilterung';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'Wählen Sie, ob Entitätsbildseiten mit Bildmetadaten oder zugehörigen Galerien übereinstimmen sollen.';

  @override
  String get settings_interface_entity_image_filtering_direct =>
      'Direkte Entität';

  @override
  String get settings_interface_entity_image_filtering_galleries =>
      'Zugehörige Galerien';

  @override
  String get settings_interface_customize_tabs => 'Tabs anpassen';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'Navigationselemente neu anordnen oder ausblenden';

  @override
  String get settings_interface_detail_strips => 'Detailseiten anordnen';

  @override
  String get settings_interface_detail_strips_subtitle =>
      'Horizontale Reihen auf jeder Detailseite neu anordnen';

  @override
  String get settings_interface_scenes_layout => 'Szenen-Layout';

  @override
  String get settings_interface_scenes_layout_subtitle =>
      'Standard-Browsing-Modus für Szenen';

  @override
  String get settings_interface_galleries_layout => 'Galerien-Layout';

  @override
  String get settings_interface_galleries_layout_subtitle =>
      'Standard-Browsing-Modus für Galerien';

  @override
  String get settings_interface_max_performer_avatars =>
      'Maximale Darsteller-Avatare';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'Maximale Anzahl der Darsteller-Avatare, die in der Szenenkarte angezeigt werden.';

  @override
  String get settings_interface_show_performer_avatars =>
      'Darsteller-Avatare anzeigen';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'Darsteller-Symbole auf Szenenkarten auf allen Plattformen anzeigen.';

  @override
  String get settings_interface_performer_avatar_size =>
      'Größe der Darsteller-Avatare';

  @override
  String get settings_interface_layout_default => 'Standard-Layout';

  @override
  String get settings_interface_layout_default_desc =>
      'Wählen Sie das Standard-Layout für die Seite';

  @override
  String get settings_interface_layout_grid => 'Raster';

  @override
  String get settings_interface_layout_tiktok => 'Endloses Scrollen';

  @override
  String get settings_interface_scene_details_layout =>
      'Layout der Szenendetails';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      'Layout der Szenenseiten, wenn Platz für zwei Spalten ist. Die Kinomodus-Schaltfläche im Player ändert dies ebenfalls.';

  @override
  String get settings_interface_scene_details_two_columns => 'Zwei Spalten';

  @override
  String get scene_view_mode_prompt_title => 'Szenenansicht wählen';

  @override
  String get scene_view_mode_prompt_grid_desc =>
      'Szenen in einem zweispaltigen Raster.';

  @override
  String get scene_view_mode_prompt_feed_desc =>
      'Eine Szene nach der anderen in einem endlosen Wisch-Feed.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'Du kannst dies später unter Einstellungen › Interface-Einstellungen ändern.';

  @override
  String get onboarding_got_it => 'Verstanden';

  @override
  String get onboarding_gallery_images_title => 'Bilder durchsuchen';

  @override
  String get onboarding_gallery_images_button =>
      'Mit der Bild-Schaltfläche in der Aktionsleiste unten in Galerien siehst du alle Bilder in einer Liste.';

  @override
  String get onboarding_gallery_images_button_tv =>
      'Wähle die Bild-Schaltfläche in der Symbolleiste oben in Galerien, um alle Bilder in einer Liste zu sehen.';

  @override
  String get onboarding_gallery_images_details =>
      'Darsteller-, Studio- und Tag-Seiten zeigen ebenfalls eine Reihe ihrer Bilder. Wähle „Alle anzeigen“, um den Rest zu sehen.';

  @override
  String get onboarding_gallery_images_tabs =>
      'Lieber Bilder statt Galerien? Blende den Tab „Bilder“ unter Einstellungen › Benutzeroberfläche › Tabs anpassen ein.';

  @override
  String get onboarding_grid_title => 'Szenen durchsuchen';

  @override
  String get onboarding_grid_long_press =>
      'Halte eine Szenenkarte gedrückt, um Details und Aktionen zu sehen.';

  @override
  String get onboarding_feed_title => 'Den Feed nutzen';

  @override
  String get onboarding_feed_long_press =>
      'Halte das Video gedrückt, um vorzuspulen. Wische dabei nach oben, um noch schneller zu spulen.';

  @override
  String get onboarding_feed_title_tap =>
      'Tippe auf den Titel, um die Steuerelemente auszublenden. Tippe auf das Video, um sie wieder anzuzeigen.';

  @override
  String get onboarding_feed_chevron =>
      'Tippe auf den Pfeil nach oben, um weitere Aktionen anzuzeigen.';

  @override
  String get onboarding_details_title => 'Eine Szene ansehen';

  @override
  String get onboarding_details_swipe_title =>
      'Wische über den Titel nach links oder rechts, um zur vorherigen oder nächsten Szene zu wechseln.';

  @override
  String get onboarding_image_title => 'Wischrichtung wählen';

  @override
  String get settings_develop_reset_onboarding =>
      'Erststart-Hinweise zurücksetzen';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      'Die einmaligen Hinweise und Auswahlen erneut anzeigen.';

  @override
  String get settings_develop_reset_onboarding_done =>
      'Die Erststart-Hinweise werden erneut angezeigt.';

  @override
  String get settings_interface_grid_columns => 'Rasterspalten';

  @override
  String get settings_interface_image_viewer => 'Bildbetrachter';

  @override
  String get settings_interface_image_viewer_subtitle =>
      'Vollbild-Bild-Browsing-Verhalten konfigurieren';

  @override
  String get settings_interface_swipe_direction => 'Vollbild-Wischrichtung';

  @override
  String get settings_interface_swipe_direction_desc =>
      'Wählen Sie, wie Bilder im Vollbildmodus gewechselt werden';

  @override
  String get settings_interface_swipe_vertical => 'Vertikal';

  @override
  String get settings_interface_swipe_horizontal => 'Horizontal';

  @override
  String get settings_interface_waterfall_columns => 'Wasserfall-Rasterspalten';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'Medien- und Galerie-Standards für Darsteller';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'Medien- und Galerie-Standards für Studios';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'Medien- und Galerie-Standards für Tags';

  @override
  String get settings_server_title => 'Server-Einstellungen';

  @override
  String get settings_server_status => 'Verbindungsstatus';

  @override
  String get settings_server_status_subtitle =>
      'Live-Konnektivität zum konfigurierten Server';

  @override
  String get settings_server_details => 'Server-Details';

  @override
  String get settings_server_details_subtitle =>
      'Endpunkt und Authentifizierungsmethode konfigurieren';

  @override
  String get settings_server_url => 'Stash-URL';

  @override
  String get settings_server_url_helper =>
      'Geben Sie die URL Ihres Stash-Servers ein. Wenn ein benutzerdefinierter Pfad konfiguriert ist, geben Sie diesen hier an.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'Anmeldung fehlgeschlagen';

  @override
  String get settings_server_auth_method => 'Authentifizierungsmethode';

  @override
  String get settings_server_allow_self_signed =>
      'Selbstsignierte HTTPS-Zertifikate zulassen';

  @override
  String get settings_server_auth_apikey => 'API-Key';

  @override
  String get settings_server_auth_password => 'Benutzername und Passwort';

  @override
  String get settings_server_auth_password_desc =>
      'Empfohlen: Verwenden Sie Ihren Stash-Benutzernamen und Ihr Passwort.';

  @override
  String get settings_server_auth_apikey_desc =>
      'Verwenden Sie einen API-Key für die statische Token-Authentifizierung.';

  @override
  String get settings_server_username => 'Benutzername';

  @override
  String get settings_server_password => 'Passwort';

  @override
  String get settings_server_login_test => 'Anmelden & Testen';

  @override
  String get settings_server_test => 'Verbindung testen';

  @override
  String get settings_server_logout => 'Abmelden';

  @override
  String get settings_server_clear => 'Einstellungen löschen';

  @override
  String settings_server_connected(String version) {
    return 'Verbunden (Stash $version)';
  }

  @override
  String get settings_server_checking => 'Verbindung wird geprüft...';

  @override
  String settings_server_failed(String error) {
    return 'Fehlgeschlagen: $error';
  }

  @override
  String get settings_server_invalid_url => 'Ungültige Server-URL';

  @override
  String get settings_server_resolve_error =>
      'Server-URL konnte nicht aufgelöst werden. Überprüfen Sie Host, Port und Zugangsdaten.';

  @override
  String get settings_server_logout_confirm =>
      'Abgemeldet und Cookies gelöscht.';

  @override
  String get settings_server_profile_add => 'Profil hinzufügen';

  @override
  String get settings_server_profile_edit => 'Profil bearbeiten';

  @override
  String get settings_server_profile_name => 'Profilname';

  @override
  String get settings_server_profile_delete => 'Profil löschen';

  @override
  String get settings_server_profile_delete_confirm =>
      'Sind Sie sicher, dass Sie dieses Profil löschen möchten? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get settings_server_profile_active => 'Aktiv';

  @override
  String get settings_server_timeout => 'Zeitlimit für Anfragen';

  @override
  String get settings_server_timeout_subtitle =>
      'Wie lange auf eine Antwort des Servers gewartet wird. Erhöhen, wenn Seiten bei einem langsamen Server nicht laden.';

  @override
  String get settings_server_redirect_check => 'Video-Weiterleitungen prüfen';

  @override
  String get settings_server_redirect_check_subtitle =>
      'Prüft vor dem Öffnen eines Videos, ob seine Adresse zu einer anderen Website führt, damit deine Anmeldedaten nicht dorthin gesendet werden. Ausschalten, damit Videos schneller starten, aber nur, wenn du den Weiterleitungen deines Servers vertraust.';

  @override
  String get settings_server_profile_empty =>
      'Keine Serverprofile konfiguriert';

  @override
  String get settings_server_profiles => 'Serverprofile';

  @override
  String get settings_server_profiles_subtitle =>
      'Mehrere Stash-Serververbindungen verwalten';

  @override
  String get settings_server_auth_status_logging_in =>
      'Authentifizierungsstatus: Anmeldung...';

  @override
  String get settings_server_auth_status_logged_in =>
      'Authentifizierungsstatus: Angemeldet';

  @override
  String get settings_server_auth_status_logged_out =>
      'Authentifizierungsstatus: Abgemeldet';

  @override
  String get settings_playback_title => 'Wiedergabe-Einstellungen';

  @override
  String get settings_playback_behavior => 'Wiedergabeverhalten';

  @override
  String get settings_playback_behavior_subtitle =>
      'Standard-Wiedergabe- und Hintergrund-Handling';

  @override
  String get settings_playback_feed_random =>
      'Feed an zufälliger Position starten';

  @override
  String get settings_playback_feed_random_subtitle =>
      'Beim Abspielen von Szenen im Feed-Modus an einer zufälligen Position zwischen 0% und 90% der Videolänge starten';

  @override
  String get settings_playback_resume_position =>
      'Von der letzten Spielposition aus fortfahren';

  @override
  String get settings_playback_resume_position_subtitle =>
      'Wenn Sie ein Video öffnen, wird es automatisch an der Stelle fortgesetzt, an der Sie aufgehört haben';

  @override
  String get settings_playback_controls_auto_hide =>
      'Ausblendverzögerung der Player-Steuerung';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      'Wie lange die Steuerung während der Videowiedergabe sichtbar bleibt.';

  @override
  String get settings_playback_timeout => 'Zeitlimit für Streams';

  @override
  String get settings_playback_timeout_subtitle =>
      'Wie lange auf Videodaten vom Server gewartet wird. Erhöhen, wenn Videos bei einem langsamen Server nicht starten. Gilt ab dem nächsten geöffneten Video.';

  @override
  String get settings_playback_swipe_seek =>
      'Empfindlichkeit beim Wischen zum Spulen';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      'Wie weit Wischen oder Ziehen über das Video spult. Höhere Werte springen weiter.';

  @override
  String get settings_playback_end_behavior => 'Verhalten bei Wiedergabeende';

  @override
  String get settings_playback_end_behavior_subtitle =>
      'Was tun, wenn die aktuelle Wiedergabe endet?';

  @override
  String get settings_playback_end_behavior_stop => 'Stoppen';

  @override
  String get settings_playback_end_behavior_loop =>
      'Aktuelle Szene wiederholen';

  @override
  String get settings_playback_end_behavior_next => 'Nächste Szene abspielen';

  @override
  String get settings_playback_autoplay =>
      'Nächste Szene automatisch abspielen';

  @override
  String get settings_playback_autoplay_subtitle =>
      'Nächste Szene automatisch abspielen, wenn die aktuelle endet';

  @override
  String get settings_playback_background => 'Hintergrund-Wiedergabe';

  @override
  String get settings_playback_background_subtitle =>
      'Video-Audio weiter abspielen, wenn die App im Hintergrund ist';

  @override
  String get settings_playback_audio_focus =>
      'Pausieren, wenn andere Apps Medien abspielen';

  @override
  String get settings_playback_audio_focus_subtitle =>
      'StashFlow pausieren, wenn eine andere App den Audiofokus übernimmt. Deaktivieren, um gleichzeitige Wiedergabe zu erlauben.';

  @override
  String get settings_playback_system_controls => 'System-Mediensteuerung';

  @override
  String get settings_playback_system_controls_subtitle =>
      'Wiedergabe in der Benachrichtigungsleiste und auf dem Sperrbildschirm anzeigen und Headset-Tasten annehmen. Wenn deaktiviert, kann Android die Hintergrundwiedergabe beenden.';

  @override
  String get settings_playback_auto_pip => 'Bild-im-Bild beim Verlassen';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'Wenn du StashFlow während der Wiedergabe einer Szene verlässt, läuft sie in einem Bild-im-Bild-Fenster weiter. Bei der Rückkehr wird die vorherige Seite wiederhergestellt.';

  @override
  String get settings_playback_subtitles => 'Untertitel-Einstellungen';

  @override
  String get settings_playback_subtitles_subtitle =>
      'Automatisches Laden und Erscheinungsbild';

  @override
  String get settings_playback_subtitle_lang => 'Standard-Untertitelsprache';

  @override
  String get player_stream_resolution => 'Auflösung';

  @override
  String get player_stream_original => 'Original';

  @override
  String get player_stream_source => 'Streamquelle';

  @override
  String get player_stream_direct => 'Direkt';

  @override
  String get settings_playback_stream_source => 'Standard-Streamquelle';

  @override
  String get settings_playback_stream_source_subtitle =>
      'Beim Wiedergabestart verwendet; sonst Direkt';

  @override
  String get settings_playback_stream_resolution => 'Standardauflösung';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'Für transkodierte Quellen; nicht verfügbar wird die nächstniedrigere genutzt';

  @override
  String get settings_playback_subtitle_lang_subtitle =>
      'Automatisch laden, falls verfügbar';

  @override
  String get settings_playback_subtitle_size => 'Schriftgröße der Untertitel';

  @override
  String get settings_playback_subtitle_pos =>
      'Vertikale Position der Untertitel';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '$percent% von unten';
  }

  @override
  String get settings_playback_subtitle_align =>
      'Textausrichtung der Untertitel';

  @override
  String get settings_playback_subtitle_align_subtitle =>
      'Ausrichtung für mehrzeilige Untertitel';

  @override
  String get settings_playback_seek_double_tap =>
      'Doppeltippen links/rechts zum Springen (10s)';

  @override
  String get settings_playback_seek_drag =>
      'Ziehen Sie auf der Zeitachse zum Suchen';

  @override
  String get settings_playback_gravity_orientation =>
      'Schwerkraftgesteuerte Ausrichtung';

  @override
  String get settings_playback_open_fullscreen => 'Szenen im Vollbild öffnen';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      'Ausgewählte und zufällige Szenen im Vollbild öffnen. Vorherige und nächste Szene behalten die aktuelle Ansicht.';

  @override
  String get settings_playback_controls_layout => 'Player-Steuerung';

  @override
  String get settings_playback_controls_layout_subtitle =>
      'Wählen Sie, welche Player-Schaltflächen angezeigt werden, ihre Reihenfolge und Position';

  @override
  String get settings_playback_controls_inline => 'Eingebettet';

  @override
  String get settings_playback_controls_fullscreen => 'Vollbild';

  @override
  String get settings_playback_controls_bottom => 'Untere Leiste';

  @override
  String get settings_playback_controls_top_right => 'Oben rechts';

  @override
  String get player_control_playlist => 'Wiedergabeliste';

  @override
  String get player_control_theater => 'Kinomodus';

  @override
  String get scene_details_pull_fullscreen => 'Für Vollbild ziehen';

  @override
  String get scene_details_release_fullscreen => 'Für Vollbild loslassen';

  @override
  String get player_control_volume => 'Lautstärke';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'Erlaube die Rotation zwischen passenden Ausrichtungen mithilfe des Gerätesensors (z. B. Landschaft links/rechts).';

  @override
  String get settings_playback_subtitle_lang_none_disabled =>
      'Keine (Deaktiviert)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one =>
      'Automatisch (wenn nur einer verfügbar ist)';

  @override
  String get settings_playback_subtitle_lang_english => 'Englisch';

  @override
  String get settings_playback_subtitle_lang_chinese => 'Chinesisch';

  @override
  String get settings_playback_subtitle_lang_german => 'Deutsch';

  @override
  String get settings_playback_subtitle_lang_french => 'Französisch';

  @override
  String get settings_playback_subtitle_lang_spanish => 'Spanisch';

  @override
  String get settings_playback_subtitle_lang_italian => 'Italienisch';

  @override
  String get settings_playback_subtitle_lang_japanese => 'Japanisch';

  @override
  String get settings_playback_subtitle_lang_korean => 'Koreanisch';

  @override
  String get settings_playback_subtitle_align_left => 'Links';

  @override
  String get settings_playback_subtitle_align_center => 'Zentriert';

  @override
  String get settings_playback_subtitle_align_right => 'Rechts';

  @override
  String get settings_support_title => 'Support';

  @override
  String get settings_support_diagnostics => 'Diagnose und Projektinfo';

  @override
  String get settings_support_diagnostics_subtitle =>
      'Laufzeit-Logs öffnen oder zum Repository springen, wenn Sie Hilfe benötigen.';

  @override
  String get settings_support_update_available => 'Update verfügbar';

  @override
  String get settings_support_update_available_subtitle =>
      'Eine neuere Version ist auf GitHub verfügbar';

  @override
  String settings_support_update_to(String version) {
    return 'Update auf $version';
  }

  @override
  String get settings_support_update_to_subtitle =>
      'Neue Funktionen und Verbesserungen warten auf Sie.';

  @override
  String get settings_support_update_channel => 'Update-Kanal';

  @override
  String get settings_support_update_channel_subtitle =>
      'Welche Versionen die integrierte Update-Prüfung verfolgt';

  @override
  String get settings_support_update_channel_stable => 'Stabil';

  @override
  String get settings_support_update_channel_nightly => 'Nightly';

  @override
  String get settings_develop_force_update_dialog =>
      'Update-Dialog beim Start immer anzeigen';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      'Den Update-Dialog bei jedem Start anzeigen, auch wenn die App aktuell ist';

  @override
  String get settings_support_about => 'Über';

  @override
  String get settings_support_about_subtitle =>
      'Projekt- und Quellinformationen';

  @override
  String get settings_support_version => 'Version';

  @override
  String get settings_support_version_loading => 'Versionsinfo wird geladen...';

  @override
  String get settings_support_version_unavailable =>
      'Versionsinfo nicht verfügbar';

  @override
  String get settings_support_github => 'GitHub-Repository';

  @override
  String get settings_support_github_subtitle =>
      'Quellcode anzeigen und Probleme melden';

  @override
  String get settings_support_github_error =>
      'GitHub-Link konnte nicht geöffnet werden';

  @override
  String get settings_support_issues => 'Melden Sie ein Problem';

  @override
  String get settings_support_issues_subtitle =>
      'Helfen Sie mit, StashFlow zu verbessern, indem Sie Fehler melden';

  @override
  String get settings_develop_title => 'Entwickeln';

  @override
  String get settings_develop_enable_logging =>
      'Debug-Protokollierung aktivieren';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'App-Protokolle zur Fehlerbehebung aufzeichnen';

  @override
  String get settings_develop_save_error_logs =>
      'Log bei Serverfehlern automatisch speichern';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      'Das Log vor jedem Fehler im sicheren Speicher ablegen und die neuesten 20 behalten. Erfordert die Debug-Protokollierung.';

  @override
  String get settings_develop_clear_error_logs =>
      'Gespeicherte Serverfehler-Logs löschen';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      'Alle gespeicherten Logs aus dem sicheren Speicher löschen.';

  @override
  String get settings_develop_clear_error_logs_done =>
      'Gespeicherte Logs gelöscht.';

  @override
  String get settings_develop_clear_error_logs_failed =>
      'Die gespeicherten Logs konnten nicht gelöscht werden.';

  @override
  String get settings_develop_error_log_lines =>
      'Zu speichernde Zeilen vor dem Fehler';

  @override
  String get settings_develop_saved_error_logs =>
      'Gespeicherte Serverfehler-Logs';

  @override
  String get settings_develop_no_saved_error_logs =>
      'Keine gespeicherten Serverfehler-Logs.';

  @override
  String get settings_develop_saved_error_logs_failed =>
      'Die gespeicherten Logs konnten nicht gelesen werden.';

  @override
  String get settings_develop_diagnostics => 'Diagnose-Tools';

  @override
  String get settings_develop_diagnostics_subtitle =>
      'Fehlerbehebung und Leistung';

  @override
  String get settings_develop_video_debug => 'Video-Debug-Info anzeigen';

  @override
  String get settings_develop_video_debug_subtitle =>
      'Technische Wiedergabedetails als Overlay im Videoplayer anzeigen.';

  @override
  String get settings_develop_log_viewer => 'Debug-Log-Viewer';

  @override
  String get settings_develop_log_viewer_subtitle =>
      'Live-Ansicht der In-App-Logs öffnen.';

  @override
  String get settings_develop_logs_copied =>
      'Logs in die Zwischenablage kopiert';

  @override
  String get settings_develop_no_logs =>
      'Noch keine Logs. Interagiere mit der App, um Logs zu erfassen.';

  @override
  String get settings_server_auth_basic => 'Basic Auth';

  @override
  String get settings_server_auth_bearer => 'Bearer-Token';

  @override
  String get settings_server_auth_basic_desc =>
      'Sendet den Header \'Authorization: Basic <base64(user:pass)>\'.';

  @override
  String get settings_server_auth_bearer_desc =>
      'Sendet den Header \'Authorization: Bearer <token>\'.';

  @override
  String get common_edit => 'Bearbeiten';

  @override
  String get common_resolution => 'Auflösung';

  @override
  String get common_orientation => 'Ausrichtung';

  @override
  String get common_landscape => 'Querformat';

  @override
  String get common_portrait => 'Hochformat';

  @override
  String get common_square => 'Quadrat';

  @override
  String get performers_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get images_title => 'Bilder';

  @override
  String get images_filter_title => 'Bilder filtern';

  @override
  String get images_filter_saved =>
      'Filtereinstellungen als Standard gespeichert';

  @override
  String get images_sort_title => 'Bilder sortieren';

  @override
  String get images_sort_saved =>
      'Sortier-Einstellungen als Standard gespeichert';

  @override
  String get image_rating_updated => 'Bildbewertung aktualisiert.';

  @override
  String get gallery_rating_updated => 'Galeriebewertung aktualisiert.';

  @override
  String get common_image => 'Bild';

  @override
  String get common_gallery => 'Galerie';

  @override
  String get images_gallery_rating_unavailable =>
      'Die Galeriebewertung ist nur verfügbar, wenn Sie eine Galerie durchsuchen.';

  @override
  String images_rating(String rating) {
    return 'Bewertung: $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'Gefiltert nach Galerie';

  @override
  String get images_slideshow_need_two =>
      'Mindestens 2 Bilder werden für die Diashow benötigt.';

  @override
  String get images_slideshow_start_title => 'Diashow starten';

  @override
  String images_slideshow_interval(num seconds) {
    return 'Intervall: ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'Übergang: ${ms}ms';
  }

  @override
  String get common_forward => 'Vorwärts';

  @override
  String get common_backward => 'Rückwärts';

  @override
  String get images_slideshow_loop_title => 'Diashow wiederholen';

  @override
  String get common_cancel => 'Abbrechen';

  @override
  String get common_start => 'Starten';

  @override
  String get common_done => 'Fertig';

  @override
  String get settings_keybind_assign_shortcut => 'Tastenkürzel zuweisen';

  @override
  String get settings_keybind_press_any =>
      'Drücke eine beliebige Tastenkombination...';

  @override
  String get scenes_select_tags => 'Tags auswählen';

  @override
  String get scenes_no_scrapers => 'Keine Scraper verfügbar';

  @override
  String get scenes_select_scraper => 'Scraper auswählen';

  @override
  String get scenes_no_results_found => 'Keine Ergebnisse gefunden';

  @override
  String get scenes_select_result => 'Ergebnis auswählen';

  @override
  String scenes_scrape_failed(String error) {
    return 'Scrape fehlgeschlagen: $error';
  }

  @override
  String get scenes_updated_successfully => 'Szene erfolgreich aktualisiert';

  @override
  String scenes_update_failed(String error) {
    return 'Fehler beim Aktualisieren der Szene: $error';
  }

  @override
  String get scenes_edit_title => 'Szene bearbeiten';

  @override
  String get scenes_field_studio => 'Studio';

  @override
  String get scenes_field_tags => 'Tags';

  @override
  String get scenes_field_urls => 'URLs';

  @override
  String get scenes_edit_performer => 'Darsteller bearbeiten';

  @override
  String get scenes_edit_studio => 'Studio bearbeiten';

  @override
  String get common_no_title => 'Kein Titel';

  @override
  String get scenes_select_studio => 'Studio auswählen';

  @override
  String get scenes_select_performers => 'Darsteller auswählen';

  @override
  String get scenes_unmatched_scraped_tags =>
      'Nicht übereinstimmende gescrapte Tags';

  @override
  String get scenes_unmatched_scraped_performers =>
      'Nicht übereinstimmende gescrapte Darsteller';

  @override
  String get scenes_no_matching_performer_found =>
      'Kein übereinstimmender Darsteller in der Bibliothek gefunden';

  @override
  String get common_unknown => 'Unbekannt';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'Studio-ID: $id';
  }

  @override
  String get tags_search_placeholder => 'Tags durchsuchen...';

  @override
  String get scenes_duration_short => '< 5 Min.';

  @override
  String get scenes_duration_medium => '5-20 Min.';

  @override
  String get scenes_duration_long => '> 20 Min.';

  @override
  String get details_scene_fingerprint_query => 'Szenen-Fingerprint-Abfrage';

  @override
  String get scenes_available_scrapers => 'Verfügbare Scraper';

  @override
  String get scrape_results_existing => 'Bereits vorhanden';

  @override
  String get scrape_results_scraped => 'Erfasste Ergebnisse';

  @override
  String get stats_refresh_statistics => 'Statistiken aktualisieren';

  @override
  String get stats_library_stats => 'Bibliotheksstatistiken';

  @override
  String get stats_stash_glance => 'Dein Stash auf einen Blick';

  @override
  String get stats_content => 'Inhalt';

  @override
  String get stats_organization => 'Organisation';

  @override
  String get stats_activity => 'Aktivität';

  @override
  String get stats_scenes => 'Szenen';

  @override
  String get stats_galleries => 'Galerien';

  @override
  String get stats_performers => 'Darsteller';

  @override
  String get stats_studios => 'Studios';

  @override
  String get stats_groups => 'Gruppen';

  @override
  String get stats_tags => 'Schlagworte';

  @override
  String get stats_total_plays => 'Gesamtspiele';

  @override
  String stats_unique_items(int count) {
    return '$count eindeutige Elemente';
  }

  @override
  String get stats_total_o_count => 'Gesamt-O-Zählung';

  @override
  String get cast_airplay_pairing => 'AirPlay-Kopplung';

  @override
  String get cast_enter_pin =>
      'Geben Sie die 4-stellige PIN ein, die auf Ihrem Fernseher angezeigt wird';

  @override
  String get cast_pair => 'Paar';

  @override
  String cast_connecting_to(String deviceName) {
    return 'Verbinde mit $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return 'Wiedergabe auf $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'Kopplung fehlgeschlagen: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'Übertragen fehlgeschlagen: $error';
  }

  @override
  String get cast_searching => 'Suche nach Geräten...';

  @override
  String get cast_cast_to_device => 'Auf Gerät übertragen';

  @override
  String get settings_storage_images => 'Bilder';

  @override
  String get settings_storage_videos => 'Videos';

  @override
  String get settings_storage_database => 'Datenbank';

  @override
  String get settings_storage_clearing_image => 'Bildcache wird geleert...';

  @override
  String get settings_storage_clearing_video => 'Video-Cache wird geleert...';

  @override
  String get settings_storage_clearing_database =>
      'Datenbank-Cache wird geleert...';

  @override
  String get settings_storage_cleared_image => 'Bildcache geleert';

  @override
  String get settings_storage_cleared_video => 'Video-Cache geleert';

  @override
  String get settings_storage_cleared_database => 'Datenbankcache geleert';

  @override
  String get settings_storage_clear => 'Klar';

  @override
  String get settings_storage_error_loading => 'Fehler beim Laden der Größen';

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
  String get settings_storage_unlimited => 'Unbegrenzt';

  @override
  String get settings_storage_limits => 'Grenzen';

  @override
  String get settings_storage_limits_subtitle =>
      'Legen Sie maximale Cache-Größen fest';

  @override
  String get settings_storage_max_image_cache => 'Maximaler Bildcache (MB)';

  @override
  String get settings_storage_max_video_cache => 'Maximaler Video-Cache (MB)';

  @override
  String get settings_storage => 'Speicher & Cache';

  @override
  String get settings_storage_usage => 'Speicherbelegung';

  @override
  String get settings_storage_usage_subtitle => 'Aktueller Cache-Verbrauch';

  @override
  String get settings_storage_subtitle =>
      'Lokale Caches und Speichergrenzen verwalten';

  @override
  String get performers_field_name => 'Name';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => 'Details';

  @override
  String get performers_field_birth_year => 'Geburtsjahr';

  @override
  String get performers_field_age => 'Alter';

  @override
  String get performers_field_death_year => 'Todesjahr';

  @override
  String get performers_field_scene_count => 'Szenenanzahl';

  @override
  String get performers_field_image_count => 'Bildanzahl';

  @override
  String get performers_field_gallery_count => 'Galerieanzahl';

  @override
  String get performers_field_play_count => 'Wiedergabeanzahl';

  @override
  String get performers_field_o_counter => 'O-Zähler';

  @override
  String get performers_field_tag_count => 'Tag-Anzahl';

  @override
  String get performers_field_created_at => 'Erstellt am';

  @override
  String get performers_field_updated_at => 'Aktualisiert am';

  @override
  String get galleries_field_title => 'Titel';

  @override
  String get galleries_field_details => 'Details';

  @override
  String get galleries_field_date => 'Datum';

  @override
  String get galleries_field_performer_age => 'Alter der Darsteller';

  @override
  String get galleries_field_performer_count => 'Darstelleranzahl';

  @override
  String get galleries_field_tag_count => 'Tag-Anzahl';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'Pfad';

  @override
  String get galleries_field_checksum => 'Prüfsumme';

  @override
  String get galleries_field_image_count => 'Bildanzahl';

  @override
  String get galleries_field_file_count => 'Datei-Anzahl';

  @override
  String get galleries_field_created_at => 'Erstellt am';

  @override
  String get galleries_field_updated_at => 'Aktualisiert am';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'Titel';

  @override
  String get images_field_details => 'Details';

  @override
  String get images_field_path => 'Pfad';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'Datei-Anzahl';

  @override
  String get images_field_o_counter => 'O-Zähler';

  @override
  String get studios_field_name => 'Name';

  @override
  String get studios_field_details => 'Details';

  @override
  String get studios_field_aliases => 'Aliase';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'Tag-Anzahl';

  @override
  String get studios_field_scene_count => 'Szenenanzahl';

  @override
  String get studios_field_image_count => 'Bildanzahl';

  @override
  String get studios_field_gallery_count => 'Galerieanzahl';

  @override
  String get studios_field_sub_studio_count => 'Unterstudio-Anzahl';

  @override
  String get studios_field_created_at => 'Erstellt am';

  @override
  String get studios_field_updated_at => 'Aktualisiert am';

  @override
  String get scenes_field_performer_age => 'Alter der Darsteller';

  @override
  String get scenes_field_performer_count => 'Darstelleranzahl';

  @override
  String get scenes_field_tag_count => 'Tag-Anzahl';

  @override
  String get scenes_field_code => 'Code';

  @override
  String get scenes_field_details => 'Details';

  @override
  String get scenes_field_director => 'Regisseur';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => 'Datum';

  @override
  String get scenes_field_path => 'Pfad';

  @override
  String get scenes_field_captions => 'Untertitel';

  @override
  String get scenes_field_duration => 'Dauer (Sekunden)';

  @override
  String get scenes_field_bitrate => 'Bitrate';

  @override
  String get scenes_field_video_codec => 'Video-Codec';

  @override
  String get scenes_field_audio_codec => 'Audio-Codec';

  @override
  String get scenes_field_framerate => 'Bildrate';

  @override
  String get scenes_field_file_count => 'Datei-Anzahl';

  @override
  String get scenes_field_play_count => 'Wiedergabeanzahl';

  @override
  String get scenes_field_play_duration => 'Wiedergabedauer';

  @override
  String get scenes_field_o_counter => 'O-Zähler';

  @override
  String get scenes_field_last_played_at => 'Zuletzt gespielt am';

  @override
  String get scenes_field_resume_time => 'Fortsetzungszeit';

  @override
  String get scenes_field_interactive_speed => 'Interaktive Geschwindigkeit';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash-ID-Anzahl';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'Prüfsumme';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => 'Erstellt am';

  @override
  String get scenes_field_updated_at => 'Aktualisiert am';

  @override
  String get cast_stopped_resuming_locally =>
      'Übertragung gestoppt, lokal fortgesetzt';

  @override
  String get cast_stop_casting => 'Übertragung stoppen';

  @override
  String get cast_cast => 'Übertragen';

  @override
  String get common_add => 'Hinzufügen';

  @override
  String get common_remove => 'Entfernen';

  @override
  String get common_clear => 'Löschen';

  @override
  String get common_download => 'Herunterladen';

  @override
  String get common_star => 'Favorit';

  @override
  String get settings_interface_card_title_font_size =>
      'Schriftgröße des Kartentitels';

  @override
  String get common_hint_date => 'JJJJ-MM-TT';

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
  String get saving_video => 'In Galerie speichern...';

  @override
  String get saved_to_album => 'Im StashFlow-Album gespeichert';

  @override
  String gallery_error(String message) {
    return 'Galeriefehler: $message';
  }

  @override
  String failed_to_save(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String get saving_image => 'Bild speichern...';

  @override
  String common_select(String label) {
    return 'Wähle $label';
  }

  @override
  String common_saved_to(String path) {
    return 'Gespeichert unter $path';
  }

  @override
  String get recent_searches => 'Letzte Suchanfragen';

  @override
  String get initializing_player => 'Spieler initialisieren...';

  @override
  String get sort_scenes => 'Szenen sortieren';

  @override
  String get failed_to_load_tap_to_retry =>
      'Fehler beim Laden. Tippen Sie, um es erneut zu versuchen.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      'Möchten Sie die Release-Seite besuchen, um es herunterzuladen?';

  @override
  String get to_get_started_configure_stash_server =>
      'Um zu beginnen, müssen Sie Ihre Stash-Server-Verbindungsdetails konfigurieren.';

  @override
  String get loading => 'Wird geladen';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => 'Darstellerfilter';

  @override
  String get update_download_install_prompt =>
      'Jetzt herunterladen und installieren oder die Release-Seite für Details öffnen.';

  @override
  String get update_download_and_install => 'Herunterladen & installieren';

  @override
  String get update_downloading => 'Update wird heruntergeladen…';

  @override
  String update_downloading_progress(int percent) {
    return 'Update wird heruntergeladen… $percent %';
  }

  @override
  String get update_ready_to_install =>
      'Das Update ist bereit zur Installation.';

  @override
  String get update_install => 'Installieren';

  @override
  String get update_install_permission_required =>
      'Erlauben Sie StashFlow, unbekannte Apps zu installieren, und kehren Sie dann hierher zurück.';

  @override
  String get update_download_failed =>
      'Das Update konnte nicht heruntergeladen werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get update_install_failed =>
      'Das Installationsprogramm des Systems konnte nicht geöffnet werden.';

  @override
  String update_available(String version) {
    return 'Eine neue Version von StashFlow ($version) ist verfügbar.';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'Favorit konnte nicht aktualisiert werden: $error';
  }

  @override
  String get scene_info_id => 'Szenen-ID';

  @override
  String get scene_info_original_file_path => 'Ursprünglicher Dateipfad';

  @override
  String get scene_info_resume_time => 'Wiederaufnahmezeit';

  @override
  String get scene_info_play_duration => 'Spieldauer';

  @override
  String get scene_info_urls => 'URLs';

  @override
  String get scene_info_resolution => 'Auflösung';

  @override
  String get scene_info_bitrate => 'Bitrate';

  @override
  String get scene_info_frame_rate => 'Bildrate';

  @override
  String get scene_info_format => 'Format';

  @override
  String get scene_info_video_codec => 'Video-Codec';

  @override
  String get scene_info_audio_codec => 'Audio-Codec';

  @override
  String get scene_info_stream => 'Strom';

  @override
  String get scene_info_preview => 'Vorschau';

  @override
  String get scene_info_preview_unavailable => 'Vorschauvideo nicht verfügbar';

  @override
  String get scene_info_screenshot => 'Screenshot';

  @override
  String get scene_info_cover => 'Cover';

  @override
  String get scene_info_caption => 'Untertitel';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => 'Sprite';

  @override
  String get scene_info_technical => 'Technisch';

  @override
  String scene_studio_id(String id) {
    return 'ID: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow konnte nicht gestartet werden';

  @override
  String get main_startup_failed_desc =>
      'Ein Startdienst ist fehlgeschlagen, bevor die App die Initialisierung abschließen konnte.Starten Sie die App neu, nachdem Sie die Diagnose überprüft haben.';

  @override
  String common_searching_for(String query) {
    return 'Suche nach: „$query“';
  }

  @override
  String get cast_device => 'Gerät';

  @override
  String get auth_enter_passcode =>
      'Geben Sie Ihren Passcode ein, um fortzufahren.';

  @override
  String get auth_unlock => 'Entsperren';

  @override
  String get auth_incorrect_passcode => 'Falscher Passcode';

  @override
  String get auth_app_locked => 'App gesperrt';

  @override
  String get settings_security_passcode => 'Passcode';

  @override
  String get settings_security_passcode_configured => 'Konfiguriert';

  @override
  String get settings_security_passcode_not_configured => 'Nicht konfiguriert';

  @override
  String get settings_security_passcode_saved => 'Passcode gespeichert';

  @override
  String get settings_security_passcode_removed => 'Passcode entfernt';

  @override
  String get settings_security_enable_app_lock => 'App-Sperre aktivieren';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'Passcode beim Fortsetzen/Starten der App erforderlich.';

  @override
  String get settings_security_lock_on_launch => 'Beim App-Start sperren';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'Fragen Sie sofort nach dem Passwort, wenn die App geöffnet wird.';

  @override
  String get settings_security_biometric_unlock => 'Mit Biometrie entsperren';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      'Fingerabdruck oder Gesichtsentsperrung verwenden. Ihr Passcode bleibt als Alternative verfügbar.';

  @override
  String get auth_use_biometrics => 'Biometrie verwenden';

  @override
  String get auth_biometric_reason => 'StashFlow entsperren';

  @override
  String get settings_security_background_lock_timer =>
      'Hintergrundsperr-Timer';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'Wie lange die App im Hintergrund bleiben kann, bevor sie gesperrt wird.';

  @override
  String get settings_security_recents_preview => 'Vorschau in „Letzte Apps“';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Was Android für StashFlow in der Übersicht der letzten Apps anzeigt.';

  @override
  String get settings_security_recents_hidden => 'Verborgen';

  @override
  String get settings_security_recents_blurred => 'Unscharf';

  @override
  String get settings_security_recents_normal => 'Normal';

  @override
  String get settings_security_set_passcode => 'Passcode festlegen';

  @override
  String get settings_security_passcode_prompt => 'Passcode (4–8 Ziffern)';

  @override
  String get settings_security_confirm_passcode => 'Bestätigen';

  @override
  String get settings_security_error_numeric =>
      'Verwenden Sie nur Ziffern mit einer Länge von 4–8.';

  @override
  String get settings_security_error_mismatch =>
      'Passcodes stimmen nicht überein.';

  @override
  String get common_change => 'Ändern';

  @override
  String get common_set => 'Satz';

  @override
  String get common_immediately => 'Sofort';

  @override
  String common_sec(int value) {
    return '$value Sek';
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
  String get settings_security_title => 'Sicherheit';

  @override
  String get settings_security_subtitle =>
      'App-Sperre und Passcode-Einstellungen';

  @override
  String get settings_security_app_lock => 'App-Sperre';

  @override
  String get settings_security_app_lock_subtitle =>
      'Schützen Sie den Zugriff nach dem Hintergrundbetrieb mit einem Passcode.';

  @override
  String get common_saved_filters => 'Gespeicherte Filter';

  @override
  String get tools => 'Werkzeuge';

  @override
  String get tools_section_subtitle =>
      'Wartungs- und Metadaten-Workflows für Szenen.';

  @override
  String get tools_scene_deduplication_subtitle =>
      'Duplikate finden und verwalten.';

  @override
  String get tools_scene_tagger_subtitle =>
      'Aktuelle Szenenseiten mit Stash-box scrapen.';

  @override
  String get preset_deleted => 'Voreinstellung gelöscht';

  @override
  String get delete_preset => 'Voreinstellung löschen';

  @override
  String get common_delete => 'Löschen';

  @override
  String get save_preset => 'Voreinstellung speichern';

  @override
  String get no_saved_presets => 'Keine gespeicherten Voreinstellungen';

  @override
  String get scene_tagger => 'Szenen-Tags';

  @override
  String get scene_tagger_current_page => 'Aktuelle Seite';

  @override
  String get scene_tagger_random_unorganized => 'Zufällige unsortierte Szenen';

  @override
  String get scene_tagger_hide_unmatched => 'Szenen ohne Treffer ausblenden';

  @override
  String scene_tagger_create_performers(String names) {
    return 'Nicht zugeordnete Darsteller beim Übernehmen anlegen: $names';
  }

  @override
  String get scene_tagger_status => 'Status';

  @override
  String get scene_tagger_no_match => 'Kein Treffer gefunden';

  @override
  String get scene_tool_scroll_for_more => 'Für weitere Einstellungen scrollen';

  @override
  String get page_size => 'Seitengröße';

  @override
  String get mode => 'Modus';

  @override
  String get sort => 'Sortieren';

  @override
  String get desc => 'Abst.';

  @override
  String get asc => 'Aufst.';

  @override
  String get filter => 'Filter';

  @override
  String get load_preset => 'Voreinstellung laden';

  @override
  String get preset => 'Voreinstellung';

  @override
  String get stash_box_scraper => 'Schaber für Vorratsboxen';

  @override
  String get start_tagging => 'Beginnen Sie mit dem Markieren';

  @override
  String get stop => 'Stoppen';

  @override
  String get open_scene => 'Szene öffnen';

  @override
  String get skip => 'Überspringen';

  @override
  String get apply => 'Anwenden';

  @override
  String get selected => 'Ausgewählt';

  @override
  String get select => 'Wählen';

  @override
  String get preview => 'Vorschau';

  @override
  String get delete_scene => 'Szene löschen';

  @override
  String get metadata_only => 'Nur Metadaten';

  @override
  String get files => 'Dateien';

  @override
  String get scene_deleted => 'Szene gelöscht';

  @override
  String get delete_metadata => 'Metadaten löschen';

  @override
  String get delete_files => 'Dateien löschen';

  @override
  String get scene_deduplication => 'Szenendeduplizierung';

  @override
  String get no_duplicates_found => 'Keine Duplikate gefunden.';

  @override
  String get search_accuracy => 'Suchgenauigkeit';

  @override
  String get duration_difference => 'Dauerunterschied';

  @override
  String get only_select_matching_codecs =>
      'Wählen Sie nur passende Codecs aus';

  @override
  String get select_scenes => 'Wählen Sie Szenen aus';

  @override
  String get all_but_largest_resolution => 'Alle außer größter Auflösung';

  @override
  String get all_but_largest_file => 'Alle außer der größten Datei';

  @override
  String get all_but_oldest => 'Alle außer den Ältesten';

  @override
  String get all_but_youngest => 'Alle bis auf die Jüngsten';

  @override
  String get select_none => 'Wählen Sie „Keine“ aus';

  @override
  String get merge => 'Zusammenführen';

  @override
  String get previous_page => 'Vorherige Seite';

  @override
  String get next_page => 'Nächste Seite';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'Seite $page von $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return 'Ergebnis $index von $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '„$name“ löschen? Diese Aktion kann nicht rückgängig gemacht werden.';
  }

  @override
  String get enter_preset_name => 'Name der Voreinstellung eingeben';

  @override
  String get delete_scene_confirm =>
      'Möchten Sie diese Szene wirklich löschen?';

  @override
  String delete_selected_count(int selectedCount) {
    return 'Ausgewählte löschen ($selectedCount)';
  }

  @override
  String get saved_presets => 'Gespeicherte Voreinstellungen';

  @override
  String get current_settings => 'Aktuelle Einstellungen';

  @override
  String get available_presets => 'Verfügbare Voreinstellungen';

  @override
  String get existing_names_are_overwritten =>
      'Vorhandene Namen werden überschrieben';

  @override
  String get active_settings_saved_server =>
      'Die aktuell aktiven Einstellungen werden auf dem Server gespeichert.';

  @override
  String failed_to_save_filter(String error) {
    return 'Filter konnte nicht gespeichert werden: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'Voreinstellung konnte nicht gelöscht werden: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return 'Sortierung: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'Filter: $count';
  }

  @override
  String search_label(String query) {
    return 'Suche: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'Voreinstellungen konnten nicht geladen werden: $error';
  }

  @override
  String saved_item(String item) {
    return '$item gespeichert';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Stash-Boxen konnten nicht geladen werden: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '$count Szenen löschen?';
  }

  @override
  String get delete_scenes_help =>
      'Wähle aus, ob nur Stash-Metadaten entfernt werden sollen oder auch die Szenendateien und die zusätzlich generierten Dateien.';

  @override
  String deleted_n_scenes(int count) {
    return '$count Szenen gelöscht';
  }

  @override
  String delete_failed_error(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String get configuration => 'Konfiguration';

  @override
  String missing_phashes_for_scenes(int count) {
    return 'Für $count Szenen fehlen Phashes. Bitte führe die Phash-Generierung aus.';
  }

  @override
  String get merge_editing_not_wired =>
      'Das Bearbeiten von Zusammenführungen ist in StashFlow noch nicht angebunden.';

  @override
  String duplicate_sets_count(int count) {
    return '$count Duplikatgruppen';
  }

  @override
  String duplicate_set_number(int number) {
    return 'Duplikatgruppe $number';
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
      other: '$countString Tags',
      one: '1 Tag',
      zero: 'keine Tags',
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
      other: '$countString Gruppen',
      one: '1 Gruppe',
      zero: 'keine Gruppen',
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
      other: '$countString Marker',
      one: '1 Marker',
      zero: 'keine Marker',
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
      other: '$countString Galerien',
      one: '1 Galerie',
      zero: 'keine Galerien',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked geprüft • $matches Treffer';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '$count Szenen auf dieser Seite';
  }

  @override
  String get no_matched_scenes_yet => 'Noch keine passenden Szenen.';

  @override
  String get no_scenes_match_configuration =>
      'Keine Szenen entsprechen dieser Konfiguration.';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count geprüft';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip =>
      'Lange drücken für Bibliotheksstatistiken';

  @override
  String get scene_details_marker_created => 'Markierung erstellt';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'Markierung konnte nicht erstellt werden: $error';
  }

  @override
  String get scene_details_delete_marker_title => 'Markierungen löschen';

  @override
  String scene_details_delete_marker_content(String title) {
    return 'Markierung „$title“ löschen?';
  }

  @override
  String get scene_details_marker_deleted => 'Markierung gelöscht';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'Markierung konnte nicht gelöscht werden: $error';
  }

  @override
  String get scene_details_add_marker => 'Markierung hinzufügen';

  @override
  String get scene_details_create_marker => 'Erstellen';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'Markierung $title löschen';
  }

  @override
  String get scenes_page_markers_tooltip => 'Markierungen';

  @override
  String get auto_marker_name => 'Markierungsname';

  @override
  String get auto_missing_field => 'Fehlendes Feld';

  @override
  String get filter_markers_title => 'Filtermarkierungen';

  @override
  String get marker_title => 'Marker';

  @override
  String get duration_title => 'Dauer';

  @override
  String get scene_title => 'Szene';

  @override
  String get dates_title => 'Termine';

  @override
  String get created_at_title => 'Erstellt am';

  @override
  String get updated_at_title => 'Aktualisiert am';

  @override
  String get scene_date_title => 'Szenendatum';

  @override
  String get scene_created_at_title => 'Szene erstellt am';

  @override
  String get scene_updated_at_title => 'Szene aktualisiert um';

  @override
  String get organized_title => 'Organisiert';

  @override
  String get interactive_title => 'Interaktiv';

  @override
  String get scraped_metadata_title => 'Gekratzte Metadaten';

  @override
  String get local_scene_title => 'Lokale Szene';

  @override
  String get sort_markers_title => 'Sortiermarkierungen';

  @override
  String get markers_title => 'Markierungen';

  @override
  String get sub_group_count_title => 'Anzahl der Untergruppen';

  @override
  String get markers_browsing_mode_subtitle =>
      'Standard-Browsing-Modus für Markierungen';

  @override
  String get stats_subtitle_0_gb => '0,00 GB';

  @override
  String get stats_subtitle_0_unique_items => '0 einzigartige Artikel';

  @override
  String get markers_search_hint => 'Suchmarkierungen';

  @override
  String get tags_title => 'Schlagworte';

  @override
  String get scenes_title => 'Szenen';

  @override
  String get settings_config_backup_title => 'App-Konfiguration';

  @override
  String get settings_config_backup_subtitle =>
      'Benutzersichtbare Einstellungen und Serverprofile speichern oder ersetzen';

  @override
  String get settings_config_export => 'Konfiguration speichern';

  @override
  String get settings_config_import => 'Konfiguration importieren';

  @override
  String get settings_config_include_credentials =>
      'Anmeldedaten unverschlüsselt einschließen';

  @override
  String get settings_config_credentials_warning =>
      'Jeder, der diese Datei besitzt, kann Ihre Server-Anmeldedaten und den App-Sperrcode lesen.';

  @override
  String get settings_config_exported => 'Konfiguration gespeichert';

  @override
  String get settings_config_import_title => 'App-Konfiguration ersetzen?';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'Diese Datei enthält $profileCount Serverprofile. Beim Import werden alle aktuellen benutzersichtbaren Einstellungen und Profile ersetzt.';
  }

  @override
  String get settings_config_import_confirm => 'Konfiguration ersetzen';

  @override
  String get settings_config_imported =>
      'Konfiguration importiert. Starten Sie die App neu, um alle Einstellungen zu übernehmen.';

  @override
  String get settings_config_invalid =>
      'Die Konfigurationsdatei ist ungültig oder wird nicht unterstützt.';

  @override
  String get settings_config_plaintext_label =>
      'Anmeldedaten werden in der exportierten Datei als lesbarer Text gespeichert.';

  @override
  String get scenes_field_production_date => 'Produktionsdatum';

  @override
  String get sort_o_count_all => 'O-Zähler (einschließlich Tochterstudios)';

  @override
  String get sort_performers_count_all =>
      'Darstelleranzahl (einschließlich Tochterstudios)';

  @override
  String get sort_scene_marker_count => 'Szenenmarkeranzahl';

  @override
  String get sort_sub_group_description => 'Untergruppenbeschreibung';

  @override
  String get sort_sub_group_order => 'Untergruppenreihenfolge';

  @override
  String get sort_scene_id => 'Szenen-ID';

  @override
  String get sort_scenes_updated_at => 'Szene aktualisiert am';

  @override
  String get filter_ids => 'IDs (kommagetrennt)';

  @override
  String get filter_excluded_ids => 'Ausgeschlossene IDs (kommagetrennt)';

  @override
  String get filter_depth => 'Hierarchietiefe';

  @override
  String get filter_distance => 'Distanz';

  @override
  String get filter_endpoint => 'Endpunkt';

  @override
  String get filter_custom_fields => 'Benutzerdefinierte Felder';

  @override
  String get filter_field => 'Feld';

  @override
  String get filter_values => 'Werte (kommagetrennt)';

  @override
  String get filter_folder => 'Ordner';

  @override
  String get filter_photographer => 'Fotograf';

  @override
  String get settings_playback_mpv_title => 'Videodekodierung und Ausgabe';

  @override
  String get settings_playback_mpv_subtitle =>
      'Gilt für neu erstellte Player. Starte die App neu, um aktive Videos und vorgeladene Feed-Player zu aktualisieren.';

  @override
  String get settings_playback_mpv_vo => 'Videoausgabe (vo)';

  @override
  String get settings_playback_mpv_hwdec => 'Hardwaredekodierung (hwdec)';

  @override
  String get settings_playback_mpv_default => 'Plattformstandard';

  @override
  String get settings_playback_mpv_software => 'Softwaredekodierung (no)';

  @override
  String get settings_playback_mpv_auto => 'Automatisch (auto)';

  @override
  String get settings_playback_mpv_auto_safe =>
      'Automatisch, sichere Modi (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy =>
      'Automatisch, Rückkopieren (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU-Ausgabe (gpu)';

  @override
  String get settings_playback_mpv_libmpv => 'Eingebettete Ausgabe (libmpv)';

  @override
  String get settings_playback_mpv_embed =>
      'Direkte Android-Ausgabe (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Android-Hardwaredecoder (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android-Hardwaredecoder mit Rückkopieren (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Die direkte Android-Ausgabe wählt mediacodec und unterstützt keine von mpv gerenderten Untertitel oder Videofilter. Ein anderer Decoder stellt die Standardausgabe wieder her.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'GPU-next-Ausgabe (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => 'Rendering und Bewegung';

  @override
  String get settings_playback_mpv_interpolation =>
      'Bildinterpolation (interpolation)';

  @override
  String get settings_playback_mpv_sync => 'Videosynchronisierung (video-sync)';

  @override
  String get settings_playback_mpv_tscale => 'Interpolationsfilter (tscale)';

  @override
  String get settings_playback_mpv_scale => 'Hochskalierungsfilter (scale)';

  @override
  String get settings_playback_mpv_dscale =>
      'Herunterskalierungsfilter (dscale)';

  @override
  String get settings_playback_mpv_cscale => 'Chromafilter (cscale)';

  @override
  String get settings_playback_mpv_deband => 'Banding reduzieren (deband)';

  @override
  String get settings_playback_mpv_enabled => 'Aktiviert (yes)';

  @override
  String get settings_playback_mpv_disabled => 'Deaktiviert (no)';

  @override
  String get settings_playback_mpv_conf => 'Eigene mpv-Konfiguration';

  @override
  String get settings_playback_mpv_rendering_help =>
      'Nur neue Player. Interpolation nutzt standardmäßig display-resample; Desktop-Timing kann sie einschränken. Direkte Android-Ausgabe ignoriert Rendering-Optionen. Qualitätsfilter erhöhen die GPU-Last.';

  @override
  String get settings_playback_mpv_conf_help =>
      'Eine Option=Wert pro Zeile, # Kommentarzeilen oder zitierte Werte. Erlaubte Optionen unten ersetzen die Auswahl. Keine Profile, Includes, Skripte oder App-Optionen. mpv kann ungültige Werte ignorieren. Zum Zurücksetzen leeren und speichern; App neu starten, um alle Player zu aktualisieren.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      'Unterstützte Option=Wert-Zeilen verwenden (maximal 16.384 Zeichen).';

  @override
  String get settings_playback_mpv_conf_saved =>
      'Gespeichert. App neu starten, um alle Player zu aktualisieren.';

  @override
  String get settings_playback_mpv_libmpv_software =>
      'Eingebettete Softwareausgabe (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API-Dekodierung (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'VA-API-Dekodierung, Rückkopieren (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA-Dekodierung (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'NVIDIA-Dekodierung, Rückkopieren (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'VDPAU-Dekodierung, Rückkopieren (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux nutzt eingebettetes libmpv, nicht gpu-next oder Fensterausgaben. Softwareausgabe ist langsamer und ignoriert GPU-Rendering-Einstellungen. Decoder hängen von GPU und Treibern ab; Rückkopiermodi funktionieren auch mit Softwareausgabe. Nicht verfügbare Decoder nutzen Softwaredekodierung.';

  @override
  String get settings_interface_miniplayer_bottom_spacer =>
      'Abstand unter dem Miniplayer';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'Fügt unter dem Miniplayer und schwebenden Bedienelementen Platz hinzu, wenn eine Systemtaskleiste sie verdeckt.';

  @override
  String get settings_interface_miniplayer_bottom_offset =>
      'Abstand zum unteren Rand';

  @override
  String get tools_library_scan => 'Bibliothek scannen';

  @override
  String get tools_generate_content => 'Inhalte generieren';

  @override
  String get tools_scan_description =>
      'Neue und geänderte Dateien auf dem Server finden.';

  @override
  String get tools_generate_description =>
      'Medien für die Bibliothek mit den aktuellen Vorschau-Einstellungen des Servers generieren.';

  @override
  String get tools_run_all => 'Für gesamte Bibliothek starten';

  @override
  String get tools_run_selected => 'Für ausgewählte Ordner starten';

  @override
  String get tools_task_options => 'Aufgabenoptionen';

  @override
  String get tools_options_sync =>
      'Änderungen werden automatisch auf dem aktiven Server gespeichert und mit dessen Web-App geteilt.';

  @override
  String get tools_option_covers => 'Szenencover';

  @override
  String get tools_option_previews => 'Videovorschauen';

  @override
  String get tools_option_image_previews => 'Animierte Bildvorschauen';

  @override
  String get tools_option_sprites => 'Sprites und VTT-Dateien';

  @override
  String get tools_option_phashes => 'Wahrnehmungshashes für Videos';

  @override
  String get tools_option_image_thumbnails => 'Bildminiaturen';

  @override
  String get tools_option_image_phashes => 'Wahrnehmungshashes für Bilder';

  @override
  String get tools_option_clip_previews => 'Clip-Vorschauen';

  @override
  String get tools_option_rescan => 'Unveränderte Dateien erneut scannen';

  @override
  String get tools_option_markers => 'Marker-Videos';

  @override
  String get tools_option_marker_previews => 'Animierte Marker-Vorschauen';

  @override
  String get tools_option_marker_screenshots => 'Marker-Screenshots';

  @override
  String get tools_option_transcodes => 'Transkodierungen';

  @override
  String get tools_option_heatmaps =>
      'Interaktive Heatmaps und Geschwindigkeiten';

  @override
  String get tools_option_overwrite =>
      'Vorhandene generierte Dateien überschreiben';

  @override
  String get tools_overwrite_warning =>
      'Vorhandene generierte Medien werden ersetzt.';

  @override
  String get tools_load_failed =>
      'Server-Aufgabeneinstellungen konnten nicht geladen werden. Verbindung prüfen und erneut versuchen.';

  @override
  String get tools_save_failed =>
      'Änderung konnte nicht auf dem Server gespeichert werden. Vorheriger Wert wiederhergestellt; erneut versuchen.';

  @override
  String get tools_start_failed =>
      'Aufnahme in die Warteschlange nicht bestätigt. Vor erneutem Versuch die Server-Warteschlange prüfen.';

  @override
  String tools_job_queued(String id) {
    return 'Aufgabe $id auf dem Server eingereiht.';
  }

  @override
  String get tools_select_folders => 'Serverordner auswählen';

  @override
  String get tools_server_folders =>
      'Pfade auf dem Server durchsuchen oder eingeben und jeden Ordner zur Auswahl hinzufügen.';

  @override
  String get tools_server_path => 'Server-Ordnerpfad';

  @override
  String get tools_browse => 'Durchsuchen';

  @override
  String get tools_parent_folder => 'Zum übergeordneten Ordner';

  @override
  String get tools_directory_failed =>
      'Serverordner konnte nicht aufgelistet werden. Pfad prüfen und erneut versuchen oder manuell eingeben.';

  @override
  String get tools_job_queue => 'Server-Aufgabenwarteschlange';

  @override
  String get tools_jobs_empty => 'Keine Aufgaben in der Server-Warteschlange.';

  @override
  String get tools_jobs_failed =>
      'Server-Warteschlange konnte nicht geladen werden. Verbindung prüfen und erneut versuchen.';

  @override
  String get tools_job_ready => 'Eingereiht';

  @override
  String get tools_job_running => 'Wird ausgeführt';

  @override
  String get tools_job_stopping => 'Wird gestoppt';

  @override
  String get tools_job_finished => 'Abgeschlossen';

  @override
  String get tools_job_cancelled => 'Abgebrochen';

  @override
  String get tools_job_failed => 'Fehlgeschlagen';

  @override
  String tools_job_eta(int seconds) {
    return 'Noch etwa $seconds Sekunden';
  }

  @override
  String get tools_stop_job => 'Aufgabe stoppen';

  @override
  String get tools_stop_all_jobs => 'Alle Serveraufgaben stoppen';

  @override
  String get tools_stop_failed =>
      'Aufgabe konnte nicht gestoppt werden. Server-Warteschlange prüfen und erneut versuchen.';

  @override
  String get tv_quick_menu => 'Schnellmenü';

  @override
  String get tv_now_playing => 'Aktuelle Wiedergabe';

  @override
  String get tv_scroll_to_top => 'Nach oben scrollen';

  @override
  String get tv_press_back_again_to_exit => 'Zum Beenden erneut Zurück drücken';

  @override
  String get tv_quick_menu_hint =>
      'OK halten für Details · Links halten für Menü · Oben halten für Kopfleiste · Zurück halten für Schnellmenü';

  @override
  String get tv_watch_fullscreen => 'Im Vollbild ansehen';

  @override
  String get tv_player_quick_settings => 'Player-Einstellungen';

  @override
  String get tv_image_zoom_toggle => 'Zoom umschalten';

  @override
  String get tv_toggle_slideshow => 'Diashow umschalten';

  @override
  String get tv_navigation_menu => 'Navigationsmenü';

  @override
  String mini_player_semantics_label(String title) {
    return 'Aktuelle Wiedergabe: $title. Szenendetails öffnen.';
  }

  @override
  String get settings_server_url_required => 'Geben Sie die Server-URL ein.';
}
