// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get local_captions_cancel_download => 'Annuler le téléchargement';

  @override
  String get local_captions_download_speech => 'Télécharger des modèles vocaux';

  @override
  String get local_captions_download_translation =>
      'Télécharger des modèles de traduction';

  @override
  String get local_captions_advanced => 'Paramètres avancés';

  @override
  String get local_captions_auto_model => 'Automatique (modèles téléchargés)';

  @override
  String get local_captions_catalog_help =>
      'Parcourez les modèles compatibles Whisper, Transducer, SenseVoice, Paraformer et Marian OPUS-MT sur Hugging Face. Vérifiez la fiche et la licence ; les gros modèles peuvent dépasser la mémoire de l’appareil.';

  @override
  String get local_captions_catalog_error =>
      'Impossible de charger le catalogue. Vérifiez la connexion et réessayez.';

  @override
  String get local_captions_incompatible =>
      'Ce dépôt ne contient pas de format de modèle compatible.';

  @override
  String get local_captions_downloaded => 'Modèles téléchargés';

  @override
  String get local_captions_multilingual => 'Multilingue';

  @override
  String get local_captions_configure => 'Transcription et traduction';

  @override
  String get local_captions_transcription => 'Transcription';

  @override
  String get local_captions_translation => 'Traduction';

  @override
  String get local_captions_transcribe_with => 'Transcrire avec';

  @override
  String get local_captions_translate_with => 'Traduire avec';

  @override
  String get local_captions_engine_local => 'Sur l’appareil';

  @override
  String get local_captions_engine_api => 'API compatible OpenAI';

  @override
  String get local_captions_engine_subtitles =>
      'Ignorer – traduire les sous-titres existants';

  @override
  String get local_captions_engine_off => 'Ignorer';

  @override
  String get local_captions_subtitle_input => 'Sous-titres à traduire';

  @override
  String get local_captions_subtitles_help =>
      'La traduction lit des sous-titres déjà fournis par la scène au lieu d’analyser le son.';

  @override
  String get local_captions_remote_speech_help =>
      'Envoie l\'audio au serveur au lieu d\'utiliser un modèle vocal téléchargé.';

  @override
  String get local_captions_remote_translate_help =>
      'Envoie le texte des sous-titres à un serveur de chat au lieu d\'utiliser des modèles de traduction téléchargés.';

  @override
  String get local_captions_remote_source_required =>
      'Choisissez la langue source : les modèles de traduction téléchargés en ont besoin.';

  @override
  String get local_captions_remote_url => 'URL de base de l’API';

  @override
  String get local_captions_remote_key => 'Clé d’API';

  @override
  String get local_captions_remote_speech_model => 'Modèle de transcription';

  @override
  String get local_captions_remote_translation_model => 'Modèle de traduction';

  @override
  String get local_captions_remote_translation_url =>
      'URL de base de l\'API de traduction';

  @override
  String get local_captions_remote_translation_url_help =>
      'Facultatif. Laissez vide pour traduire sur le serveur de transcription, ou saisissez un serveur de chat tel que llama.cpp.';

  @override
  String get local_captions_remote_translation_key =>
      'Clé d\'API de traduction';

  @override
  String get local_captions_remote_invalid =>
      'Saisissez une URL http(s) valide et des noms de modèle.';

  @override
  String get local_captions_remote_check => 'Vérifier le serveur';

  @override
  String local_captions_remote_check_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '1 modèle',
    );
    return 'Connecté · $_temp0';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'Échec de la vérification du serveur : $reason';
  }

  @override
  String get local_captions_source => 'Langue source';

  @override
  String get local_captions_output => 'Langue de sortie';

  @override
  String get local_captions_automatic => 'Détecter automatiquement';

  @override
  String get local_captions_model_default => 'Valeur par défaut du modèle';

  @override
  String get local_captions_auto_help =>
      'Whisper multilingue et SenseVoice détectent chaque segment vocal. Les modèles .en uniquement anglais ne le font pas. Un discours mixte ou très court peut nécessiter une langue fixe.';

  @override
  String get local_captions_window => 'Fenêtre audio';

  @override
  String get local_captions_threads => 'Threads de reconnaissance vocale';

  @override
  String get local_captions_threshold => 'Seuil de détection vocale';

  @override
  String get local_captions_threshold_help =>
      'Les valeurs basses incluent les voix plus faibles ; les valeurs hautes filtrent davantage le bruit.';

  @override
  String get local_captions_acceleration => 'Accélération matérielle';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return 'Utilise $accelerator pour les modèles vocaux aux graphes non quantifiés. Les modèles quantifiés (int8) utilisent le processeur.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'Cet appareil n’a aucun accélérateur vocal pris en charge ; la reconnaissance utilise le processeur.';

  @override
  String get local_captions_delay => 'Décalage des sous-titres';

  @override
  String get local_captions_bilingual =>
      'Afficher l’original avec la traduction';

  @override
  String local_captions_missing_pair(String source, String target) {
    return 'Aucun modèle téléchargé pour $source → $target. Choisissez un modèle de traduction adapté dans les paramètres.';
  }

  @override
  String local_captions_detected(String language) {
    return 'Langue détectée : $language';
  }

  @override
  String get local_captions_model_missing =>
      'Téléchargez un modèle vocal pour commencer.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'afrikaans',
      'am': 'amharique',
      'ar': 'arabe',
      'as': 'assamais',
      'az': 'azerbaïdjanais',
      'ba': 'bachkir',
      'be': 'biélorusse',
      'bg': 'bulgare',
      'bn': 'bengali',
      'bo': 'tibétain',
      'br': 'breton',
      'bs': 'bosniaque',
      'ca': 'catalan',
      'cs': 'tchèque',
      'cy': 'gallois',
      'da': 'danois',
      'de': 'allemand',
      'el': 'grec',
      'en': 'anglais',
      'es': 'espagnol',
      'et': 'estonien',
      'eu': 'basque',
      'fa': 'persan',
      'fi': 'finnois',
      'fo': 'féroïen',
      'fr': 'français',
      'gl': 'galicien',
      'gu': 'goudjarati',
      'ha': 'haoussa',
      'haw': 'hawaïen',
      'he': 'hébreu',
      'hi': 'hindi',
      'hr': 'croate',
      'ht': 'créole haïtien',
      'hu': 'hongrois',
      'hy': 'arménien',
      'id': 'indonésien',
      'is': 'islandais',
      'it': 'italien',
      'ja': 'japonais',
      'jw': 'javanais',
      'ka': 'géorgien',
      'kk': 'kazakh',
      'km': 'khmer',
      'kn': 'kannada',
      'ko': 'coréen',
      'la': 'latin',
      'lb': 'luxembourgeois',
      'ln': 'lingala',
      'lo': 'lao',
      'lt': 'lituanien',
      'lv': 'letton',
      'mg': 'malgache',
      'mi': 'maori',
      'mk': 'macédonien',
      'ml': 'malayalam',
      'mn': 'mongol',
      'mr': 'marathi',
      'ms': 'malais',
      'mt': 'maltais',
      'my': 'birman',
      'ne': 'népalais',
      'nl': 'néerlandais',
      'nn': 'norvégien nynorsk',
      'no': 'norvégien',
      'oc': 'occitan',
      'pa': 'pendjabi',
      'pl': 'polonais',
      'ps': 'pachto',
      'pt': 'portugais',
      'ro': 'roumain',
      'ru': 'russe',
      'sa': 'sanskrit',
      'sd': 'sindhi',
      'si': 'cingalais',
      'sk': 'slovaque',
      'sl': 'slovène',
      'sn': 'shona',
      'so': 'somali',
      'sq': 'albanais',
      'sr': 'serbe',
      'su': 'soundanais',
      'sv': 'suédois',
      'sw': 'swahili',
      'ta': 'tamoul',
      'te': 'télougou',
      'tg': 'tadjik',
      'th': 'thaï',
      'tk': 'turkmène',
      'tl': 'filipino',
      'tr': 'turc',
      'tt': 'tatar',
      'uk': 'ukrainien',
      'ur': 'ourdou',
      'uz': 'ouzbek',
      'vi': 'vietnamien',
      'yi': 'yiddish',
      'yo': 'yoruba',
      'zh': 'chinois',
      'yue': 'cantonais',
      'zh_Hant': 'chinois traditionnel',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => 'Sous-titres générés';

  @override
  String get local_captions_help =>
      'Transcrivez le son ou traduisez des sous-titres pendant la lecture, sur cet appareil ou via un serveur compatible OpenAI. Les téléchargements peuvent utiliser des données mobiles ; le démarrage et les sauts demandent un temps de préparation.';

  @override
  String get local_captions_speech_models => 'Modèles vocaux';

  @override
  String get local_captions_translation_models => 'Modèles de traduction';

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
    return '$size Mo · $license';
  }

  @override
  String get local_captions_chinese_simplified => 'Chinois simplifié';

  @override
  String get local_captions_select => 'Utiliser ce modèle';

  @override
  String get local_captions_model_error =>
      'Échec de l’opération. Vérifiez le stockage et la connexion, puis réessayez.';

  @override
  String get local_captions_mismatch =>
      'Téléchargez un modèle de traduction adapté aux langues source et de sortie.';

  @override
  String get local_captions_transcribe => 'Générer des sous-titres…';

  @override
  String get local_captions_preparing => 'Génération des sous-titres…';

  @override
  String get local_captions_failed =>
      'Échec des sous-titres. Réessayez dans le menu des sous-titres.';

  @override
  String get local_captions_unsupported =>
      'Les sous-titres locaux nécessitent un lecteur natif. Le Web et la diffusion à distance ne sont pas pris en charge.';

  @override
  String get local_captions_manage => 'Gérer les modèles de sous-titres';

  @override
  String get video_debug_format => 'Type MIME';

  @override
  String get video_debug_variant => 'Variante';

  @override
  String get video_debug_source => 'Source';

  @override
  String get video_debug_decoder => 'Décodeur';

  @override
  String get video_debug_codec => 'Codec';

  @override
  String get video_debug_hardware => 'Décodage matériel actif';

  @override
  String get video_debug_output => 'Sortie vidéo';

  @override
  String get video_debug_pixel_format => 'Format de pixel';

  @override
  String get video_debug_performance => 'Performances';

  @override
  String get video_debug_source_fps => 'Fréquence source';

  @override
  String get video_debug_output_fps => 'Fréquence de sortie';

  @override
  String get video_debug_decoder_drops => 'Images perdues au décodage';

  @override
  String get video_debug_output_drops => 'Images perdues en sortie';

  @override
  String get video_debug_av_sync => 'Synchronisation A/V';

  @override
  String get video_debug_cache => 'Cache du démultiplexeur';

  @override
  String get video_debug_buffer => 'Tampon en avance';

  @override
  String get video_debug_startup => 'Démarrage';

  @override
  String get video_debug_prewarm => 'Préchargement';

  @override
  String get video_debug_success => 'Réussi';

  @override
  String get video_debug_failed => 'Échec';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'Jeton';

  @override
  String get filter_value => 'Valeur';

  @override
  String get common_yes => 'Oui';

  @override
  String get common_no => 'Non';

  @override
  String get common_clear_history => 'Effacer l\'historique';

  @override
  String get nav_scenes => 'Scènes';

  @override
  String get nav_performers => 'Acteurs';

  @override
  String get nav_studios => 'Studios';

  @override
  String get nav_tags => 'Étiquettes';

  @override
  String get nav_galleries => 'Galeries';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scènes',
      one: '1 scène',
      zero: 'aucune scène',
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
      other: '$countString acteurs',
      one: '1 acteur',
      zero: 'aucun acteur',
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
  String get common_reset => 'Réinitialiser';

  @override
  String get common_apply => 'Appliquer';

  @override
  String get common_save_default => 'Enregistrer par défaut';

  @override
  String get common_advanced_sort_options => 'Options de tri avancées';

  @override
  String get common_sort_method => 'Méthode de tri';

  @override
  String get common_direction => 'Direction';

  @override
  String get common_ascending => 'Croissant';

  @override
  String get common_descending => 'Décroissant';

  @override
  String get common_favorites_only => 'Favoris uniquement';

  @override
  String get common_apply_sort => 'Appliquer le tri';

  @override
  String get common_apply_filters => 'Appliquer les filtres';

  @override
  String get common_view_all => 'Tout afficher';

  @override
  String get common_default => 'Par défaut';

  @override
  String get common_later => 'Plus tard';

  @override
  String get common_release_details => 'Détails de la version';

  @override
  String get common_configure_now => 'Configurer maintenant';

  @override
  String get common_clear_rating => 'effacer la note';

  @override
  String get common_no_media => 'Aucun média disponible';

  @override
  String get common_show => 'Afficher';

  @override
  String get common_hide => 'Masquer';

  @override
  String get galleries_filter_saved =>
      'Préférences de filtrage enregistrées par défaut';

  @override
  String get common_setup_required => 'Configuration requise';

  @override
  String get common_update_available => 'Mise à jour disponible';

  @override
  String get details_studio => 'Détails du studio';

  @override
  String get details_performer => 'Détails de l\'acteur';

  @override
  String get details_tag => 'Détails du tag';

  @override
  String get details_scene => 'Détails de la scène';

  @override
  String get details_gallery => 'Détails de la galerie';

  @override
  String get details_image => 'Détails de l’image';

  @override
  String get studios_filter_title => 'Filtrer les studios';

  @override
  String get studios_filter_saved =>
      'Préférences de filtre enregistrées par défaut';

  @override
  String get sort_name => 'Nom';

  @override
  String get sort_scene_count => 'Nombre de scènes';

  @override
  String get sort_rating => 'Note';

  @override
  String get sort_updated_at => 'Mis à jour le';

  @override
  String get sort_created_at => 'Créé le';

  @override
  String get sort_random => 'Aléatoire';

  @override
  String get sort_file_mod_time => 'Date de modification du fichier';

  @override
  String get sort_filesize => 'Taille du fichier';

  @override
  String get sort_o_count => 'Compteur O';

  @override
  String get sort_height => 'Taille';

  @override
  String get sort_birthdate => 'Date de naissance';

  @override
  String get sort_tag_count => 'Nombre d\'étiquettes';

  @override
  String get sort_play_count => 'Nombre de lectures';

  @override
  String get sort_o_counter => 'Compteur O';

  @override
  String get sort_zip_file_count => 'Nombre de fichiers ZIP';

  @override
  String get sort_last_o_at => 'Dernier O';

  @override
  String get sort_latest_scene => 'Dernière scène';

  @override
  String get sort_career_start => 'Début de carrière';

  @override
  String get sort_career_end => 'Fin de carrière';

  @override
  String get sort_weight => 'Poids';

  @override
  String get sort_measurements => 'Mensurations';

  @override
  String get sort_scenes_duration => 'Durée totale des scènes';

  @override
  String get sort_scenes_size => 'Taille totale des scènes';

  @override
  String get sort_images_count => 'Nombre d\'images';

  @override
  String get sort_galleries_count => 'Nombre de galeries';

  @override
  String get sort_child_count => 'Nombre de sous-studios';

  @override
  String get sort_performers_count => 'Nombre d\'interprètes';

  @override
  String get sort_groups_count => 'Nombre de groupes';

  @override
  String get sort_marker_count => 'Nombre de marqueurs';

  @override
  String get sort_studios_count => 'Nombre de studios';

  @override
  String get sort_penis_length => 'Longueur du pénis';

  @override
  String get sort_last_played_at => 'Dernière lecture';

  @override
  String get studios_sort_saved => 'Préférences de tri enregistrées par défaut';

  @override
  String get studios_no_random =>
      'Aucun studio disponible pour la navigation aléatoire';

  @override
  String get tags_filter_title => 'Filtrer les étiquettes';

  @override
  String get tags_filter_saved =>
      'Préférences de filtre enregistrées par défaut';

  @override
  String get tags_sort_title => 'Trier les étiquettes';

  @override
  String get tags_sort_saved => 'Préférences de tri enregistrées par défaut';

  @override
  String get tags_no_random =>
      'Aucun tag disponible pour la navigation aléatoire';

  @override
  String get scenes_no_random =>
      'Aucune scène disponible pour la navigation aléatoire';

  @override
  String get performers_no_random =>
      'Aucun acteur disponible pour la navigation aléatoire';

  @override
  String get galleries_no_random =>
      'Aucune galerie disponible pour la navigation aléatoire';

  @override
  String common_error(String message) {
    return 'Erreur: $message';
  }

  @override
  String get common_no_media_available => 'aucun média disponible';

  @override
  String common_id(Object id) {
    return 'ID : $id';
  }

  @override
  String get common_search_placeholder => 'Rechercher...';

  @override
  String get common_pause => 'pause';

  @override
  String get common_play => 'lecture';

  @override
  String get common_refresh => 'Rafraîchir';

  @override
  String get common_close => 'fermer';

  @override
  String get common_save => 'enregistrer';

  @override
  String get common_unmute => 'réactiver le son';

  @override
  String get common_mute => 'sourdine';

  @override
  String get common_back => 'retour';

  @override
  String get common_rate => 'noter';

  @override
  String get common_previous => 'précédent';

  @override
  String get common_next => 'suivant';

  @override
  String get common_favorite => 'favori';

  @override
  String get common_unfavorite => 'retirer des favoris';

  @override
  String get common_version => 'version';

  @override
  String get common_loading => 'Chargement';

  @override
  String get common_unavailable => 'indisponible';

  @override
  String get common_details => 'détails';

  @override
  String get gallery_chapters_title => 'Chapitres';

  @override
  String gallery_chapter_image(int index) {
    return 'Image $index';
  }

  @override
  String get gallery_code_title => 'Code';

  @override
  String get gallery_photographer_title => 'Photographe';

  @override
  String get studio_hierarchy_title => 'Hiérarchie';

  @override
  String get studio_parent_title => 'Studio parent';

  @override
  String get studio_children_title => 'Sous-studios';

  @override
  String get common_title => 'titre';

  @override
  String get common_release_date => 'date de sortie';

  @override
  String get common_url => 'Lien';

  @override
  String get common_no_url => 'aucune URL';

  @override
  String get common_sort => 'trier';

  @override
  String get common_filter => 'filtrer';

  @override
  String get common_search => 'rechercher';

  @override
  String get common_settings => 'paramètres';

  @override
  String get common_reset_to_1x => 'réinitialiser à 1x';

  @override
  String get common_skip_next => 'suivant';

  @override
  String get common_skip_previous => 'Passer au précédent';

  @override
  String get common_select_subtitle => 'choisir sous-titre';

  @override
  String get common_playback_speed => 'vitesse de lecture';

  @override
  String get common_pip => 'image dans l\'image';

  @override
  String get common_exit_pip => 'quitter image dans l\'image';

  @override
  String get common_toggle_fullscreen => 'plein écran';

  @override
  String get common_exit_fullscreen => 'quitter plein écran';

  @override
  String get common_copy_logs => 'copier les logs';

  @override
  String get common_clear_logs => 'effacer les logs';

  @override
  String get common_enable_autoscroll => 'activer défilement auto';

  @override
  String get common_disable_autoscroll => 'désactiver défilement auto';

  @override
  String get request_timed_out => 'Le délai de la requête a expiré. Réessayez.';

  @override
  String get request_network_failed =>
      'Impossible de joindre le serveur. Vérifiez son adresse et votre connexion.';

  @override
  String get request_access_denied =>
      'Accès refusé. Vérifiez vos identifiants et vos autorisations sur le serveur.';

  @override
  String get request_invalid_response =>
      'Le serveur a envoyé une réponse inattendue.';

  @override
  String get request_server_failed =>
      'Le serveur n’a pas pu traiter la requête.';

  @override
  String get request_error_check_log =>
      'Erreur du serveur. Consultez le journal de débogage.';

  @override
  String get request_failed => 'Impossible de traiter la requête.';

  @override
  String get common_retry => 'Réessayer';

  @override
  String get common_no_items => 'Aucun élément trouvé';

  @override
  String get common_none => 'Aucun';

  @override
  String get common_any => 'Tous';

  @override
  String get common_name => 'Nom';

  @override
  String get common_date => 'Date';

  @override
  String get common_rating => 'Note';

  @override
  String get common_image_count => 'Nombre d\'images';

  @override
  String get common_filepath => 'Chemin du fichier';

  @override
  String get common_random => 'Aléatoire';

  @override
  String get common_no_media_found => 'Aucun média trouvé';

  @override
  String common_not_found(String item) {
    return '$item non trouvé';
  }

  @override
  String get common_add_favorite => 'Ajouter aux favoris';

  @override
  String get common_remove_favorite => 'Retirer des favoris';

  @override
  String get details_group => 'détails du groupe';

  @override
  String get details_synopsis => 'Synopsis';

  @override
  String get details_media => 'Médias';

  @override
  String get details_galleries => 'Galeries';

  @override
  String get details_tags => 'Étiquettes';

  @override
  String get details_links => 'Liens';

  @override
  String get details_appears_with => 'Apparaît avec';

  @override
  String get details_scene_scrape => 'scraper les métadonnées';

  @override
  String get details_show_more => 'Afficher plus';

  @override
  String get common_more => 'Plus';

  @override
  String get details_show_less => 'Afficher moins';

  @override
  String get details_more_from_studio => 'Plus du studio';

  @override
  String get details_more_from_folder => 'Plus de ce dossier';

  @override
  String get details_more_from_performers => 'Plus des acteurs';

  @override
  String details_more_from_performer(String performer) {
    return 'Plus de $performer';
  }

  @override
  String get details_o_count_incremented => 'Nombre O incrémenté';

  @override
  String details_failed_update_rating(String error) {
    return 'Échec de la mise à jour de la note : $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return 'Échec de la mise à jour de l\'interprète : $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Échec de l\'incrément du compteur O : $error';
  }

  @override
  String get details_scene_add_performer => 'ajouter un interprète';

  @override
  String get details_scene_add_tag => 'ajouter un tag';

  @override
  String get details_scene_add_url => 'ajouter une URL';

  @override
  String get details_scene_remove_url => 'supprimer l\'URL';

  @override
  String get groups_title => 'Groupes';

  @override
  String get groups_unnamed => 'Groupe sans nom';

  @override
  String get groups_untitled => 'Groupe sans titre';

  @override
  String get studios_title => 'Studios';

  @override
  String get studios_galleries_title => 'Galeries du studio';

  @override
  String get studios_media_title => 'Médias du studio';

  @override
  String get studios_sort_title => 'Trier les studios';

  @override
  String get galleries_title => 'Galeries';

  @override
  String get galleries_sort_title => 'Trier les galeries';

  @override
  String get galleries_all_images => 'Toutes les images';

  @override
  String get galleries_filter_title => 'Filtrer les galeries';

  @override
  String get galleries_min_rating => 'Note minimale';

  @override
  String get galleries_image_count => 'Nombre d\'images';

  @override
  String get galleries_organization => 'Organisation';

  @override
  String get galleries_organized_only => 'Organisé uniquement';

  @override
  String get scenes_filter_title => 'Filtrer les scènes';

  @override
  String get scenes_filter_saved =>
      'Préférences de filtre enregistrées par défaut';

  @override
  String get scenes_watched => 'Vu';

  @override
  String get scenes_unwatched => 'Non vu';

  @override
  String get scenes_search_hint => 'Rechercher des scènes...';

  @override
  String get scenes_sort_header => 'Trier les scènes';

  @override
  String get scenes_sort_duration => 'Durée';

  @override
  String get scenes_sort_bitrate => 'Débit';

  @override
  String get scenes_sort_framerate => 'Fréquence d\'images';

  @override
  String get scenes_sort_file_count => 'Nombre de fichiers';

  @override
  String get scenes_sort_filesize => 'Taille du fichier';

  @override
  String get scenes_sort_resolution => 'Résolution';

  @override
  String get scenes_sort_last_played_at => 'Dernière lecture';

  @override
  String get scenes_sort_resume_time => 'Temps de reprise';

  @override
  String get scenes_sort_play_duration => 'Durée de lecture';

  @override
  String get scenes_sort_interactive => 'Interactif';

  @override
  String get scenes_sort_interactive_speed => 'Vitesse interactive';

  @override
  String get scenes_sort_perceptual_similarity => 'Similitude perceptuelle';

  @override
  String get scenes_sort_performer_age => 'Âge de l\'artiste';

  @override
  String get scenes_sort_studio => 'Studio';

  @override
  String get scenes_sort_path => 'Chemin';

  @override
  String get scenes_sort_file_mod_time => 'Date de modification du fichier';

  @override
  String get scenes_sort_tag_count => 'Nombre d\'étiquettes';

  @override
  String get scenes_sort_performer_count => 'Nombre d\'artistes';

  @override
  String get scenes_sort_o_counter => 'Compteur O';

  @override
  String get scenes_sort_last_o_at => 'Dernière activité O';

  @override
  String get scenes_sort_group_scene_number =>
      'Numéro de scène dans le groupe/film';

  @override
  String get scenes_sort_code => 'Code';

  @override
  String get scenes_sort_saved_default =>
      'Préférences de tri enregistrées par défaut';

  @override
  String get scenes_sort_tooltip => 'Options de tri';

  @override
  String get tags_search_hint => 'Rechercher des étiquettes...';

  @override
  String get tags_sort_tooltip => 'Options de tri';

  @override
  String get tags_filter_tooltip => 'Options de filtrage';

  @override
  String get performers_title => 'Acteurs';

  @override
  String get performers_sort_title => 'Trier les acteurs';

  @override
  String get performers_filter_title => 'Filtrer les acteurs';

  @override
  String get performers_galleries_title => 'Toutes les galeries de l\'acteur';

  @override
  String get performers_media_title => 'Tous les médias de l\'acteur';

  @override
  String get performers_gender => 'Genre';

  @override
  String get performers_gender_any => 'Tous';

  @override
  String get performers_gender_female => 'Femme';

  @override
  String get performers_gender_male => 'Homme';

  @override
  String get performers_gender_trans_female => 'Femme trans';

  @override
  String get performers_gender_trans_male => 'Homme trans';

  @override
  String get performers_gender_intersex => 'Intersexe';

  @override
  String get performers_gender_non_binary => 'Non binaire';

  @override
  String get performers_circumcised => 'Circoncis';

  @override
  String get performers_circumcised_cut => 'Coupé';

  @override
  String get performers_circumcised_uncut => 'Non coupé';

  @override
  String get performers_play_count => 'Nombre de lectures';

  @override
  String get performers_field_disambiguation => 'Désambiguïsation';

  @override
  String get performers_field_birthdate => 'Date de naissance';

  @override
  String get performers_field_deathdate => 'Date de décès';

  @override
  String get performers_field_height_cm => 'Taille (cm)';

  @override
  String get performers_field_weight_kg => 'Poids (kg)';

  @override
  String get performers_field_measurements => 'Mensurations';

  @override
  String get performers_field_fake_tits => 'Seins artificiels';

  @override
  String get performers_field_penis_length => 'Longueur du pénis';

  @override
  String get performers_field_ethnicity => 'Ethnicité';

  @override
  String get performers_field_country => 'Pays';

  @override
  String get performers_field_eye_color => 'Couleur des yeux';

  @override
  String get performers_field_hair_color => 'Couleur des cheveux';

  @override
  String get performers_field_career_start => 'Début de carrière';

  @override
  String get performers_field_career_end => 'Fin de carrière';

  @override
  String get performers_field_tattoos => 'Tatouages';

  @override
  String get performers_field_piercings => 'Piercings';

  @override
  String get performers_field_aliases => 'Alias';

  @override
  String get common_organized => 'Organisé';

  @override
  String get scenes_duplicated => 'Dupliqué';

  @override
  String get random_studio => 'studio aléatoire';

  @override
  String get random_gallery => 'galerie aléatoire';

  @override
  String get random_tag => 'tag aléatoire';

  @override
  String get random_scene => 'scène aléatoire';

  @override
  String get random_performer => 'interprète aléatoire';

  @override
  String get filter_modifier => 'Modificateur';

  @override
  String get filter_group_general => 'Général';

  @override
  String get filter_group_performer => 'Interprète';

  @override
  String get filter_group_library => 'Bibliothèque';

  @override
  String get filter_group_metadata => 'Métadonnées';

  @override
  String get filter_group_media_info => 'Infos média';

  @override
  String get filter_group_usage => 'Utilisation';

  @override
  String get filter_group_system => 'Système';

  @override
  String get filter_group_physical => 'Physique';

  @override
  String get common_aliases => 'Alias';

  @override
  String get common_description => 'Description';

  @override
  String get common_stash_id => 'ID Stash';

  @override
  String get filter_ignore_auto_tag => 'Ignorer le marquage automatique';

  @override
  String get tags_field_sort_name => 'Nom de tri';

  @override
  String get tags_field_parent_tags => 'Tags parents';

  @override
  String get tags_field_child_tags => 'Sous-tags';

  @override
  String get tags_field_parent_count => 'Nombre de tags parents';

  @override
  String get tags_field_child_count => 'Nombre de sous-tags';

  @override
  String get groups_field_containing_groups => 'Groupes conteneurs';

  @override
  String get groups_field_sub_groups => 'Sous-groupes';

  @override
  String get groups_field_containing_group_count =>
      'Nombre de groupes conteneurs';

  @override
  String get groups_field_front_image => 'Image avant';

  @override
  String get groups_field_back_image => 'Image arrière';

  @override
  String get filter_equals => 'Égal';

  @override
  String get filter_not_equals => 'Pas égal';

  @override
  String get filter_greater_than => 'Plus grand que';

  @override
  String get filter_less_than => 'Moins que';

  @override
  String get filter_includes => 'Comprend';

  @override
  String get filter_excludes => 'Exclut';

  @override
  String get filter_includes_all => 'Comprend tout';

  @override
  String get filter_is_null => 'Est nul';

  @override
  String get filter_not_null => 'N\'est pas nul';

  @override
  String get filter_matches_regex => 'Correspond à l\'expression régulière';

  @override
  String get filter_not_matches_regex =>
      'Ne correspond pas à l\'expression régulière';

  @override
  String get filter_between => 'Entre';

  @override
  String get filter_not_between => 'Pas entre';

  @override
  String get filter_value_secondary => 'Deuxième valeur';

  @override
  String get images_resolution_title => 'Résolution';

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
  String get common_or => 'OU';

  @override
  String get scrape_from_url => 'Extraire depuis l\'URL';

  @override
  String get scenes_phash_started => 'Génération du pHash commencée';

  @override
  String scenes_phash_failed(Object error) {
    return 'Échec de la génération de phash : $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'Échec de la mise à jour du studio : $error';
  }

  @override
  String get settings_title => 'Paramètres';

  @override
  String get settings_customize => 'Personnaliser StashFlow';

  @override
  String get settings_customize_subtitle =>
      'Réglez la lecture, l\'apparence, la disposition et les outils de support en un seul endroit.';

  @override
  String get settings_core_section => 'Paramètres de base';

  @override
  String get settings_core_subtitle =>
      'Pages de configuration les plus utilisées';

  @override
  String get settings_server => 'Serveur';

  @override
  String get settings_server_subtitle =>
      'Configuration de la connexion et de l\'API';

  @override
  String get settings_playback => 'Lecture';

  @override
  String get settings_playback_subtitle =>
      'Comportement du lecteur et interactions';

  @override
  String get settings_keyboard => 'Clavier';

  @override
  String get settings_keyboard_subtitle =>
      'Raccourcis et touches de raccourci personnalisables';

  @override
  String get settings_keyboard_title => 'Raccourcis clavier';

  @override
  String get settings_keyboard_reset_defaults => 'Réinitialiser par défaut';

  @override
  String get settings_keyboard_not_bound => 'Non lié';

  @override
  String get settings_keyboard_volume_up => 'Augmenter le volume';

  @override
  String get settings_keyboard_volume_down => 'Diminuer le volume';

  @override
  String get settings_keyboard_toggle_mute => 'Couper/Rétablir le son';

  @override
  String get settings_keyboard_toggle_fullscreen => 'Plein écran';

  @override
  String get settings_keyboard_next_scene => 'Scène suivante';

  @override
  String get settings_keyboard_prev_scene => 'Scène précédente';

  @override
  String get settings_keyboard_increase_speed =>
      'Augmenter la vitesse de lecture';

  @override
  String get settings_keyboard_decrease_speed =>
      'Diminuer la vitesse de lecture';

  @override
  String get settings_keyboard_reset_speed =>
      'Réinitialiser la vitesse de lecture';

  @override
  String get settings_keyboard_close_player => 'Fermer le lecteur';

  @override
  String get settings_keyboard_next_image => 'Image suivante';

  @override
  String get settings_keyboard_prev_image => 'Image précédente';

  @override
  String get settings_keyboard_go_back => 'Retour';

  @override
  String get settings_keyboard_play_pause_desc =>
      'Basculer entre lecture et pause';

  @override
  String get settings_keyboard_seek_forward_5_desc => 'Avancer de 5 secondes';

  @override
  String get settings_keyboard_seek_backward_5_desc => 'Reculer de 5 secondes';

  @override
  String get settings_keyboard_seek_forward_10_desc => 'Avancer de 10 secondes';

  @override
  String get settings_keyboard_seek_backward_10_desc =>
      'Reculer de 10 secondes';

  @override
  String get settings_keyboard_global_section => 'Navigation globale';

  @override
  String get settings_keyboard_video_section => 'Lecteur vidéo';

  @override
  String get settings_keyboard_image_section => 'Visionneuse d\'images';

  @override
  String get settings_keyboard_next_tab => 'Onglet suivant';

  @override
  String get settings_keyboard_previous_tab => 'Onglet précédent';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'Onglet $number';
  }

  @override
  String get settings_keyboard_first_image => 'Première image';

  @override
  String get settings_keyboard_last_image => 'Dernière image';

  @override
  String get settings_keyboard_close_image => 'Fermer la visionneuse d\'images';

  @override
  String get settings_keyboard_unbind => 'Dissocier le raccourci';

  @override
  String get settings_keyboard_reset_confirm_title =>
      'Réinitialiser les raccourcis clavier ?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'Tous les raccourcis clavier personnalisés seront remplacés par les valeurs par défaut.';

  @override
  String get settings_keyboard_reserved =>
      'Ce raccourci est réservé par le navigateur ou le système d\'exploitation.';

  @override
  String get settings_keyboard_tab_reserved =>
      'La touche Tab est réservée à la navigation au clavier.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return 'Raccourci déplacé depuis $action.';
  }

  @override
  String get settings_appearance => 'Apparence';

  @override
  String get settings_appearance_subtitle => 'Thème et couleurs';

  @override
  String get settings_interface => 'Interface';

  @override
  String get settings_interface_subtitle =>
      'Valeurs par défaut de navigation et de disposition';

  @override
  String get settings_support => 'Support';

  @override
  String get settings_support_subtitle => 'Diagnostics et à propos';

  @override
  String get settings_develop => 'Développer';

  @override
  String get settings_develop_subtitle => 'Outils avancés et surcharges';

  @override
  String get settings_appearance_title => 'Paramètres d\'apparence';

  @override
  String get settings_appearance_theme_mode => 'Mode de thème';

  @override
  String get settings_appearance_theme_mode_subtitle =>
      'Choisissez comment l\'application suit les changements de luminosité';

  @override
  String get settings_appearance_theme_system => 'Système';

  @override
  String get settings_appearance_theme_light => 'Clair';

  @override
  String get settings_appearance_theme_dark => 'Sombre';

  @override
  String get settings_appearance_primary_color => 'Couleur principale';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Choisissez une couleur de base pour la palette Material 3';

  @override
  String get settings_appearance_advanced_theming => 'Thématisation avancée';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      'Optimisations pour des types d\'écran spécifiques';

  @override
  String get settings_appearance_true_black => 'Noir pur (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'Utilisez des arrière-plans noir pur en mode sombre pour économiser la batterie sur les écrans OLED';

  @override
  String get settings_appearance_custom_hex => 'Couleur Hex personnalisée';

  @override
  String get settings_appearance_color_hue => 'Teinte';

  @override
  String get settings_appearance_color_saturation => 'Saturation';

  @override
  String get settings_appearance_color_brightness => 'Luminosité';

  @override
  String get settings_appearance_custom_hex_helper =>
      'Saisissez un code hexadécimal RGB à 6 chiffres ou ARGB à 8 chiffres';

  @override
  String get settings_appearance_font_family => 'Police';

  @override
  String get settings_appearance_font_family_subtitle =>
      'Choisir la famille de police de l’application';

  @override
  String get settings_appearance_font_system => 'Police du système';

  @override
  String get settings_appearance_font_serif => 'Avec empattements';

  @override
  String get settings_appearance_font_monospace => 'À chasse fixe';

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
  String get settings_appearance_font_size =>
      'Échelle mondiale de l\'interface utilisateur';

  @override
  String get settings_appearance_font_size_subtitle =>
      'Mettre à l\'échelle la typographie et l\'espacement proportionnellement';

  @override
  String get settings_interface_title => 'Paramètres d\'interface';

  @override
  String get settings_interface_language => 'Langue';

  @override
  String get settings_interface_language_subtitle =>
      'Surcharger la langue par défaut du système';

  @override
  String get settings_interface_app_language => 'Langue de l\'application';

  @override
  String get settings_interface_navigation => 'Navigation';

  @override
  String get settings_interface_navigation_subtitle =>
      'Visibilité des raccourcis de navigation globaux';

  @override
  String get settings_interface_show_random =>
      'Afficher les boutons de navigation aléatoire';

  @override
  String get settings_interface_show_random_subtitle =>
      'Activer ou désactiver les boutons flottants de casino sur les pages de liste et de détails';

  @override
  String get settings_interface_auto_hide_app_bar =>
      'Masquer la barre supérieure pendant le défilement';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      'Elle se masque en défilant vers le bas et réapparaît en défilant vers le haut.';

  @override
  String get settings_interface_show_scene_metadata_section =>
      'Afficher la section des métadonnées de la scène';

  @override
  String get settings_interface_hide_scene_metadata =>
      'Masquer les métadonnées de scène par défaut';

  @override
  String get settings_interface_show_scene_progress =>
      'Afficher la progression de lecture';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'Afficher la position de lecture enregistrée sous les miniatures des scènes.';

  @override
  String get scene_playback_progress => 'Progression de lecture';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      'Afficher les métadonnées techniques de la scène après avoir appuyé sur Afficher les métadonnées.';

  @override
  String get settings_interface_random_scene_filter =>
      'Respecter les filtres actifs pour la scène aléatoire';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      'Lorsqu\'elle est activée, la navigation aléatoire des scènes utilise les filtres de scène actuels.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      'Orientation contrôlée par la gravité (pages principales)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'Autoriser les pages principales à pivoter à l\'aide du capteur de l\'appareil. La lecture vidéo en plein écran utilise ses propres paramètres d\'orientation.';

  @override
  String get settings_interface_show_edit => 'Afficher le bouton d\'édition';

  @override
  String get settings_interface_show_edit_subtitle =>
      'Activer ou désactiver le bouton d\'édition sur la page de détails de la scène';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'Utiliser la vraie vidéo de scène dans le mini-lecteur';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      'Affiche la surface vidéo en direct au lieu de la capture de la scène quand la lecture est active.';

  @override
  String get details_show_metadata => 'Afficher les métadonnées';

  @override
  String get settings_interface_entity_image_filtering =>
      'Filtrage d\'images d\'entité';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'Choisissez si les pages d\'images d\'entité correspondent aux métadonnées d\'image ou aux galeries associées.';

  @override
  String get settings_interface_entity_image_filtering_direct =>
      'Entité directe';

  @override
  String get settings_interface_entity_image_filtering_galleries =>
      'Galeries associées';

  @override
  String get settings_interface_customize_tabs => 'Personnaliser les onglets';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'Réorganiser ou masquer les éléments du menu de navigation';

  @override
  String get settings_interface_detail_strips =>
      'Organiser les pages de détails';

  @override
  String get settings_interface_detail_strips_subtitle =>
      'Réorganiser les rangées horizontales de chaque page de détails';

  @override
  String get settings_interface_scenes_layout => 'Disposition des scènes';

  @override
  String get settings_interface_scenes_layout_subtitle =>
      'Mode de navigation par défaut pour les scènes';

  @override
  String get settings_interface_galleries_layout => 'Disposition des galeries';

  @override
  String get settings_interface_galleries_layout_subtitle =>
      'Mode de navigation par défaut pour les galeries';

  @override
  String get settings_interface_max_performer_avatars =>
      'Max d\'avatars d\'interprètes';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'Nombre maximum d\'avatars d\'interprètes à afficher dans la carte de scène.';

  @override
  String get settings_interface_show_performer_avatars =>
      'Afficher les avatars des interprètes';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'Afficher les icônes des interprètes sur les cartes de scène sur toutes les plateformes.';

  @override
  String get settings_interface_performer_avatar_size =>
      'Taille de l\'avatar de l\'interprète';

  @override
  String get settings_interface_layout_default => 'Disposition par défaut';

  @override
  String get settings_interface_layout_default_desc =>
      'Choisissez la disposition par défaut pour la page';

  @override
  String get settings_interface_layout_grid => 'Grille';

  @override
  String get settings_interface_layout_tiktok => 'Défilement infini';

  @override
  String get settings_interface_scene_details_layout =>
      'Disposition des détails de scène';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      'Disposition des pages de scène lorsqu\'il y a la place pour deux colonnes. Le bouton Mode cinéma du lecteur la modifie aussi.';

  @override
  String get settings_interface_scene_details_two_columns => 'Deux colonnes';

  @override
  String get scene_view_mode_prompt_title =>
      'Choisissez l\'affichage des scènes';

  @override
  String get scene_view_mode_prompt_grid_desc =>
      'Les scènes dans une grille à deux colonnes.';

  @override
  String get scene_view_mode_prompt_feed_desc =>
      'Une scène à la fois dans un fil infini à faire défiler.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'Vous pourrez le modifier plus tard dans Paramètres › Paramètres d\'interface.';

  @override
  String get onboarding_got_it => 'Compris';

  @override
  String get onboarding_gallery_images_title => 'Parcourir les images';

  @override
  String get onboarding_gallery_images_button =>
      'Utilisez le bouton image de la barre d’actions en bas de Galeries pour voir toutes les images dans une seule liste.';

  @override
  String get onboarding_gallery_images_button_tv =>
      'Sélectionnez le bouton image de la barre d’outils en haut de Galeries pour voir toutes les images dans une seule liste.';

  @override
  String get onboarding_gallery_images_details =>
      'Les pages des performeurs, studios et tags affichent aussi une rangée de leurs images. Choisissez « Tout afficher » pour voir le reste.';

  @override
  String get onboarding_gallery_images_tabs =>
      'Vous préférez les images aux galeries ? Affichez l’onglet Images dans Paramètres › Interface › Personnaliser les onglets.';

  @override
  String get onboarding_grid_title => 'Parcourir les scènes';

  @override
  String get onboarding_grid_long_press =>
      'Appuyez longuement sur une carte de scène pour voir ses détails et actions.';

  @override
  String get onboarding_feed_title => 'Utiliser le fil';

  @override
  String get onboarding_feed_long_press =>
      'Appuyez longuement sur la vidéo pour avancer rapidement. Glissez vers le haut sans relâcher pour aller encore plus vite.';

  @override
  String get onboarding_feed_title_tap =>
      'Touchez le titre pour masquer les commandes. Touchez la vidéo pour les réafficher.';

  @override
  String get onboarding_feed_chevron =>
      'Touchez la flèche vers le haut pour afficher plus d\'actions.';

  @override
  String get onboarding_details_title => 'Regarder une scène';

  @override
  String get onboarding_details_swipe_title =>
      'Balayez le titre vers la gauche ou la droite pour passer à la scène précédente ou suivante.';

  @override
  String get onboarding_image_title => 'Choisissez le sens de balayage';

  @override
  String get settings_develop_reset_onboarding =>
      'Réinitialiser les conseils de démarrage';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      'Afficher à nouveau les conseils et choix uniques.';

  @override
  String get settings_develop_reset_onboarding_done =>
      'Les conseils de démarrage s\'afficheront à nouveau.';

  @override
  String get settings_interface_grid_columns => 'Colonnes de la grille';

  @override
  String get settings_interface_image_viewer => 'Visionneuse d\'images';

  @override
  String get settings_interface_image_viewer_subtitle =>
      'Configurer le comportement de navigation d\'images en plein écran';

  @override
  String get settings_interface_swipe_direction =>
      'Direction de balayage plein écran';

  @override
  String get settings_interface_swipe_direction_desc =>
      'Choisissez comment les images avancent en mode plein écran';

  @override
  String get settings_interface_swipe_vertical => 'Vertical';

  @override
  String get settings_interface_swipe_horizontal => 'Horizontal';

  @override
  String get settings_interface_waterfall_columns =>
      'Colonnes de la grille en cascade';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'Valeurs par défaut des médias et galeries pour les acteurs';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'Valeurs par défaut des médias et galeries pour les studios';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'Valeurs par défaut des médias et galeries pour les tags';

  @override
  String get settings_server_title => 'Paramètres du serveur';

  @override
  String get settings_server_status => 'État de la connexion';

  @override
  String get settings_server_status_subtitle =>
      'Connectivité en direct avec le serveur configuré';

  @override
  String get settings_server_details => 'Détails du serveur';

  @override
  String get settings_server_details_subtitle =>
      'Configurer le point de terminaison et la méthode d\'authentification';

  @override
  String get settings_server_url => 'URL de Stash';

  @override
  String get settings_server_url_helper =>
      'Entrez l\'URL de votre serveur Stash. Si un chemin personnalisé est configuré, incluez-le ici.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'Échec de la connexion';

  @override
  String get settings_server_auth_method => 'Méthode d\'authentification';

  @override
  String get settings_server_allow_self_signed =>
      'Autoriser les certificats HTTPS autosignés';

  @override
  String get settings_server_auth_apikey => 'Clé API';

  @override
  String get settings_server_auth_password =>
      'Nom d’utilisateur et mot de passe';

  @override
  String get settings_server_auth_password_desc =>
      'Recommandé : utilisez votre nom d’utilisateur et votre mot de passe Stash.';

  @override
  String get settings_server_auth_apikey_desc =>
      'Utilisez une clé API pour l\'authentification par jeton statique.';

  @override
  String get settings_server_username => 'Nom d\'utilisateur';

  @override
  String get settings_server_password => 'Mot de passe';

  @override
  String get settings_server_login_test => 'Connexion & Test';

  @override
  String get settings_server_test => 'Tester la connexion';

  @override
  String get settings_server_logout => 'Déconnexion';

  @override
  String get settings_server_clear => 'Effacer les paramètres';

  @override
  String settings_server_connected(String version) {
    return 'Connecté (Stash $version)';
  }

  @override
  String get settings_server_checking => 'Vérification de la connexion...';

  @override
  String settings_server_failed(String error) {
    return 'Échec : $error';
  }

  @override
  String get settings_server_invalid_url => 'URL du serveur invalide';

  @override
  String get settings_server_resolve_error =>
      'Impossible de résoudre l\'URL du serveur. Vérifiez l\'hôte, le port et les identifiants.';

  @override
  String get settings_server_logout_confirm => 'Déconnecté et cookies effacés.';

  @override
  String get settings_server_profile_add => 'Ajouter un profil';

  @override
  String get settings_server_profile_edit => 'Modifier le profil';

  @override
  String get settings_server_profile_name => 'Nom du profil';

  @override
  String get settings_server_profile_delete => 'Supprimer le profil';

  @override
  String get settings_server_profile_delete_confirm =>
      'Êtes-vous sûr de vouloir supprimer ce profil ? Cette action est irréversible.';

  @override
  String get settings_server_profile_active => 'Actif';

  @override
  String get settings_server_timeout => 'Délai d\'attente des requêtes';

  @override
  String get settings_server_timeout_subtitle =>
      'Durée d\'attente de la réponse du serveur. Augmentez-la si les pages ne se chargent pas avec un serveur lent.';

  @override
  String get settings_server_redirect_check =>
      'Vérifier les redirections vidéo';

  @override
  String get settings_server_redirect_check_subtitle =>
      'Avant d\'ouvrir une vidéo, vérifie si son adresse mène à un autre site, afin de ne pas y envoyer vos identifiants. Désactivez cette option pour lancer les vidéos plus vite, mais seulement si vous faites confiance aux redirections de votre serveur.';

  @override
  String get settings_server_profile_empty =>
      'Aucun profil de serveur configuré';

  @override
  String get settings_server_profiles => 'Profils de serveur';

  @override
  String get settings_server_profiles_subtitle =>
      'Gérer plusieurs connexions au serveur Stash';

  @override
  String get settings_server_auth_status_logging_in =>
      'État d\'authentification : connexion en cours...';

  @override
  String get settings_server_auth_status_logged_in =>
      'État d\'authentification : connecté';

  @override
  String get settings_server_auth_status_logged_out =>
      'État d\'authentification : déconnecté';

  @override
  String get settings_playback_title => 'Paramètres de lecture';

  @override
  String get settings_playback_behavior => 'Comportement de lecture';

  @override
  String get settings_playback_behavior_subtitle =>
      'Gestion par défaut de la lecture et de l\'arrière-plan';

  @override
  String get settings_playback_feed_random =>
      'Démarrer le flux à partir d\'une position aléatoire';

  @override
  String get settings_playback_feed_random_subtitle =>
      'Lors de la lecture de scènes en mode Flux, démarrer à une position aléatoire entre 0% et 90% de la durée de la vidéo';

  @override
  String get settings_playback_resume_position =>
      'Reprendre à partir de la dernière position de jeu';

  @override
  String get settings_playback_resume_position_subtitle =>
      'Lors de l\'ouverture d\'une vidéo, reprenez automatiquement là où vous vous étiez arrêté';

  @override
  String get settings_playback_controls_auto_hide =>
      'Délai de masquage des commandes';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      'Durée pendant laquelle les commandes restent visibles lors de la lecture.';

  @override
  String get settings_playback_timeout => 'Délai d\'attente du flux';

  @override
  String get settings_playback_timeout_subtitle =>
      'Durée d\'attente des données vidéo du serveur. Augmentez-la si les vidéos ne démarrent pas avec un serveur lent. S\'applique à la prochaine vidéo ouverte.';

  @override
  String get settings_playback_swipe_seek =>
      'Sensibilité de la recherche par balayage';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      'Distance parcourue en balayant ou en faisant glisser sur la vidéo. Des valeurs plus élevées sautent plus loin.';

  @override
  String get settings_playback_end_behavior => 'Comportement en fin de lecture';

  @override
  String get settings_playback_end_behavior_subtitle =>
      'Que faire lorsque la lecture en cours se termine';

  @override
  String get settings_playback_end_behavior_stop => 'Arrêt';

  @override
  String get settings_playback_end_behavior_loop => 'Scène actuelle en boucle';

  @override
  String get settings_playback_end_behavior_next => 'Jouer la scène suivante';

  @override
  String get settings_playback_autoplay =>
      'Lecture automatique de la scène suivante';

  @override
  String get settings_playback_autoplay_subtitle =>
      'Lire automatiquement la scène suivante à la fin de la lecture actuelle';

  @override
  String get settings_playback_background => 'Lecture en arrière-plan';

  @override
  String get settings_playback_background_subtitle =>
      'Garder l\'audio de la vidéo pendant que l\'application est en arrière-plan';

  @override
  String get settings_playback_audio_focus =>
      'Mettre en pause quand une autre app lit un média';

  @override
  String get settings_playback_audio_focus_subtitle =>
      'Met StashFlow en pause lorsqu’une autre app prend le focus audio. Désactivez cette option pour autoriser la lecture simultanée.';

  @override
  String get settings_playback_system_controls =>
      'Commandes multimédias du système';

  @override
  String get settings_playback_system_controls_subtitle =>
      'Affiche la lecture dans le volet des notifications et sur l’écran de verrouillage, et accepte les boutons du casque. Si vous la désactivez, Android peut arrêter la lecture en arrière-plan.';

  @override
  String get settings_playback_auto_pip => 'Image dans l’image en quittant';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'Si vous quittez StashFlow pendant la lecture d’une scène, elle continue dans une fenêtre image dans l’image. Au retour, la page où vous étiez est restaurée.';

  @override
  String get settings_playback_subtitles => 'Paramètres des sous-titres';

  @override
  String get settings_playback_subtitles_subtitle =>
      'Chargement automatique et apparence';

  @override
  String get settings_playback_subtitle_lang =>
      'Langue par défaut des sous-titres';

  @override
  String get player_stream_resolution => 'Résolution';

  @override
  String get player_stream_original => 'Originale';

  @override
  String get player_stream_source => 'Source du flux';

  @override
  String get player_stream_direct => 'Direct';

  @override
  String get settings_playback_stream_source => 'Source de flux par défaut';

  @override
  String get settings_playback_stream_source_subtitle =>
      'Utilisée au démarrage de la lecture ; sinon Direct';

  @override
  String get settings_playback_stream_resolution => 'Résolution par défaut';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'Pour les sources transcodées ; à défaut, la résolution inférieure suivante est utilisée';

  @override
  String get settings_playback_subtitle_lang_subtitle =>
      'Chargement automatique si disponible';

  @override
  String get settings_playback_subtitle_size =>
      'Taille de la police des sous-titres';

  @override
  String get settings_playback_subtitle_pos =>
      'Position verticale des sous-titres';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '$percent% du bas';
  }

  @override
  String get settings_playback_subtitle_align =>
      'Alignement du texte des sous-titres';

  @override
  String get settings_playback_subtitle_align_subtitle =>
      'Alignement pour les sous-titres multilignes';

  @override
  String get settings_playback_seek_double_tap =>
      'Appuyez deux fois à gauche/droite pour avancer/reculer de 10s';

  @override
  String get settings_playback_seek_drag =>
      'Faire glisser la chronologie pour chercher';

  @override
  String get settings_playback_gravity_orientation =>
      'Orientation contrôlée par la gravité';

  @override
  String get settings_playback_open_fullscreen =>
      'Ouvrir les scènes en plein écran';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      'Ouvrir les scènes sélectionnées et aléatoires en plein écran. Précédent et suivant conservent la vue actuelle.';

  @override
  String get settings_playback_controls_layout => 'Commandes du lecteur';

  @override
  String get settings_playback_controls_layout_subtitle =>
      'Choisissez les boutons du lecteur affichés, leur ordre et leur position';

  @override
  String get settings_playback_controls_inline => 'Intégré';

  @override
  String get settings_playback_controls_fullscreen => 'Plein écran';

  @override
  String get settings_playback_controls_bottom => 'Barre inférieure';

  @override
  String get settings_playback_controls_top_right => 'En haut à droite';

  @override
  String get player_control_playlist => 'Liste de lecture';

  @override
  String get player_control_theater => 'Mode cinéma';

  @override
  String get scene_details_pull_fullscreen => 'Tirer pour le plein écran';

  @override
  String get scene_details_release_fullscreen => 'Relâcher pour le plein écran';

  @override
  String get player_control_volume => 'Volume';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'Permettre la rotation entre orientations correspondantes à l\'aide du capteur de l\'appareil (par ex. basculer paysage gauche/droite).';

  @override
  String get settings_playback_subtitle_lang_none_disabled =>
      'Aucun (Désactivé)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one =>
      'Automatique (S\'il n\'y en a qu\'un)';

  @override
  String get settings_playback_subtitle_lang_english => 'Anglais';

  @override
  String get settings_playback_subtitle_lang_chinese => 'Chinois';

  @override
  String get settings_playback_subtitle_lang_german => 'Allemand';

  @override
  String get settings_playback_subtitle_lang_french => 'Français';

  @override
  String get settings_playback_subtitle_lang_spanish => 'Espagnol';

  @override
  String get settings_playback_subtitle_lang_italian => 'Italien';

  @override
  String get settings_playback_subtitle_lang_japanese => 'Japonais';

  @override
  String get settings_playback_subtitle_lang_korean => 'Coréen';

  @override
  String get settings_playback_subtitle_align_left => 'Gauche';

  @override
  String get settings_playback_subtitle_align_center => 'Centre';

  @override
  String get settings_playback_subtitle_align_right => 'Droite';

  @override
  String get settings_support_title => 'Support';

  @override
  String get settings_support_diagnostics =>
      'Diagnostics et informations du projet';

  @override
  String get settings_support_diagnostics_subtitle =>
      'Ouvrez les journaux d\'exécution ou allez au dépôt si vous avez besoin d\'aide.';

  @override
  String get settings_support_update_available => 'Mise à jour disponible';

  @override
  String get settings_support_update_available_subtitle =>
      'Une nouvelle version est disponible sur GitHub';

  @override
  String settings_support_update_to(String version) {
    return 'Mettre à jour vers $version';
  }

  @override
  String get settings_support_update_to_subtitle =>
      'De nouvelles fonctionnalités et améliorations vous attendent.';

  @override
  String get settings_support_update_channel => 'Canal de mise à jour';

  @override
  String get settings_support_update_channel_subtitle =>
      'Versions suivies par la vérification des mises à jour intégrée';

  @override
  String get settings_support_update_channel_stable => 'Stable';

  @override
  String get settings_support_update_channel_nightly => 'Nightly';

  @override
  String get settings_develop_force_update_dialog =>
      'Toujours afficher la boîte de mise à jour au démarrage';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      'Afficher la boîte de mise à jour à chaque lancement, même si l\'app est à jour';

  @override
  String get settings_support_about => 'À propos';

  @override
  String get settings_support_about_subtitle =>
      'Informations sur le projet et la source';

  @override
  String get settings_support_version => 'Version';

  @override
  String get settings_support_version_loading =>
      'Chargement des informations de version...';

  @override
  String get settings_support_version_unavailable =>
      'Informations de version indisponibles';

  @override
  String get settings_support_github => 'Dépôt GitHub';

  @override
  String get settings_support_github_subtitle =>
      'Voir le code source et signaler des problèmes';

  @override
  String get settings_support_github_error =>
      'Impossible d\'ouvrir le lien GitHub';

  @override
  String get settings_support_issues => 'Signaler un problème';

  @override
  String get settings_support_issues_subtitle =>
      'Aidez à améliorer StashFlow en signalant les bugs';

  @override
  String get settings_develop_title => 'Développer';

  @override
  String get settings_develop_enable_logging =>
      'Activer le journal de débogage';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'Enregistrer les journaux de l\'application pour le dépannage';

  @override
  String get settings_develop_save_error_logs =>
      'Enregistrer le journal lors des erreurs du serveur';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      'Enregistrer le journal précédant chaque erreur dans le stockage sécurisé, en conservant les 20 plus récents. Nécessite le journal de débogage.';

  @override
  String get settings_develop_clear_error_logs =>
      'Effacer les journaux d\'erreurs du serveur enregistrés';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      'Supprimer tous les journaux enregistrés du stockage sécurisé.';

  @override
  String get settings_develop_clear_error_logs_done =>
      'Journaux enregistrés effacés.';

  @override
  String get settings_develop_clear_error_logs_failed =>
      'Impossible d\'effacer les journaux enregistrés.';

  @override
  String get settings_develop_error_log_lines =>
      'Lignes à enregistrer avant l\'erreur';

  @override
  String get settings_develop_saved_error_logs =>
      'Journaux d\'erreurs du serveur enregistrés';

  @override
  String get settings_develop_no_saved_error_logs =>
      'Aucun journal d\'erreur du serveur enregistré.';

  @override
  String get settings_develop_saved_error_logs_failed =>
      'Impossible de lire les journaux enregistrés.';

  @override
  String get settings_develop_diagnostics => 'Outils de diagnostic';

  @override
  String get settings_develop_diagnostics_subtitle =>
      'Dépannage et performances';

  @override
  String get settings_develop_video_debug =>
      'Afficher les infos de débogage vidéo';

  @override
  String get settings_develop_video_debug_subtitle =>
      'Afficher les détails techniques de lecture en superposition sur le lecteur vidéo.';

  @override
  String get settings_develop_log_viewer =>
      'Visionneuse de journaux de débogage';

  @override
  String get settings_develop_log_viewer_subtitle =>
      'Ouvrir une vue en direct des journaux de l\'application.';

  @override
  String get settings_develop_logs_copied =>
      'Journaux copiés dans le presse-papiers';

  @override
  String get settings_develop_no_logs =>
      'Pas encore de journaux. Interagissez avec l\'application pour capturer des journaux.';

  @override
  String get settings_server_auth_basic => 'Authentification de base';

  @override
  String get settings_server_auth_bearer => 'Jeton porteur';

  @override
  String get settings_server_auth_basic_desc =>
      'Envoie l\'en-tête \'Authorization: Basic <base64(user:pass)>\'.';

  @override
  String get settings_server_auth_bearer_desc =>
      'Envoie l\'en-tête \'Authorization: Bearer <token>\'.';

  @override
  String get common_edit => 'Modifier';

  @override
  String get common_resolution => 'Résolution';

  @override
  String get common_orientation => 'Orientation';

  @override
  String get common_landscape => 'Paysage';

  @override
  String get common_portrait => 'Portrait';

  @override
  String get common_square => 'Carré';

  @override
  String get performers_filter_saved =>
      'Préférences de filtre enregistrées comme défaut';

  @override
  String get images_title => 'Images';

  @override
  String get images_filter_title => 'Filtrer les images';

  @override
  String get images_filter_saved =>
      'Préférences de filtre enregistrées par défaut';

  @override
  String get images_sort_title => 'Trier les images';

  @override
  String get images_sort_saved =>
      'Préférences de tri enregistrées comme défaut';

  @override
  String get image_rating_updated => 'Évaluation de l\'image mise à jour.';

  @override
  String get gallery_rating_updated => 'Évaluation de la galerie mise à jour.';

  @override
  String get common_image => 'Image';

  @override
  String get common_gallery => 'Galerie';

  @override
  String get images_gallery_rating_unavailable =>
      'La note de la galerie n\'est disponible que lors de la navigation dans une galerie.';

  @override
  String images_rating(String rating) {
    return 'Note : $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'Filtré par galerie';

  @override
  String get images_slideshow_need_two =>
      'Il faut au moins 2 images pour le diaporama.';

  @override
  String get images_slideshow_start_title => 'Démarrer le diaporama';

  @override
  String images_slideshow_interval(num seconds) {
    return 'Intervalle : ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'Transition : ${ms}ms';
  }

  @override
  String get common_forward => 'Avant';

  @override
  String get common_backward => 'Arrière';

  @override
  String get images_slideshow_loop_title => 'Boucle du diaporama';

  @override
  String get common_cancel => 'Annuler';

  @override
  String get common_start => 'Démarrer';

  @override
  String get common_done => 'Terminé';

  @override
  String get settings_keybind_assign_shortcut => 'Attribuer un raccourci';

  @override
  String get settings_keybind_press_any =>
      'Appuyez sur n\'importe quelle combinaison de touches...';

  @override
  String get scenes_select_tags => 'Sélectionner des tags';

  @override
  String get scenes_no_scrapers => 'Aucun scrapper disponible';

  @override
  String get scenes_select_scraper => 'Sélectionner un scrapper';

  @override
  String get scenes_no_results_found => 'Aucun résultat trouvé';

  @override
  String get scenes_select_result => 'Sélectionner un résultat';

  @override
  String scenes_scrape_failed(String error) {
    return 'Échec de l\'extraction : $error';
  }

  @override
  String get scenes_updated_successfully => 'Scène mise à jour avec succès';

  @override
  String scenes_update_failed(String error) {
    return 'Échec de la mise à jour de la scène : $error';
  }

  @override
  String get scenes_edit_title => 'Modifier la scène';

  @override
  String get scenes_field_studio => 'Studio';

  @override
  String get scenes_field_tags => 'Étiquettes';

  @override
  String get scenes_field_urls => 'Liens';

  @override
  String get scenes_edit_performer => 'Modifier l\'interprète';

  @override
  String get scenes_edit_studio => 'Modifier le studio';

  @override
  String get common_no_title => 'Sans titre';

  @override
  String get scenes_select_studio => 'Sélectionner un studio';

  @override
  String get scenes_select_performers => 'Sélectionner des interprètes';

  @override
  String get scenes_unmatched_scraped_tags => 'Tags récupérés non appariés';

  @override
  String get scenes_unmatched_scraped_performers =>
      'Interprètes récupérés non appariés';

  @override
  String get scenes_no_matching_performer_found =>
      'Aucun interprète correspondant trouvé dans la bibliothèque';

  @override
  String get common_unknown => 'Inconnu';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'ID du studio : $id';
  }

  @override
  String get tags_search_placeholder => 'Rechercher des étiquettes...';

  @override
  String get scenes_duration_short => '< 5 min.';

  @override
  String get scenes_duration_medium => '5-20 min.';

  @override
  String get scenes_duration_long => '> 20 min.';

  @override
  String get details_scene_fingerprint_query =>
      'Requête d\'empreinte de la scène';

  @override
  String get scenes_available_scrapers => 'Scrapers disponibles';

  @override
  String get scrape_results_existing => 'Existant';

  @override
  String get scrape_results_scraped => 'Récupéré';

  @override
  String get stats_refresh_statistics => 'Actualiser les statistiques';

  @override
  String get stats_library_stats => 'Statistiques de la bibliothèque';

  @override
  String get stats_stash_glance => 'Votre réserve en un coup d\'œil';

  @override
  String get stats_content => 'Contenu';

  @override
  String get stats_organization => 'Organisation';

  @override
  String get stats_activity => 'Activité';

  @override
  String get stats_scenes => 'Scènes';

  @override
  String get stats_galleries => 'Galeries';

  @override
  String get stats_performers => 'Interprètes';

  @override
  String get stats_studios => 'Ateliers';

  @override
  String get stats_groups => 'Groupes';

  @override
  String get stats_tags => 'Balises';

  @override
  String get stats_total_plays => 'Nombre total de lectures';

  @override
  String stats_unique_items(int count) {
    return '$count éléments uniques';
  }

  @override
  String get stats_total_o_count => 'Nombre total d\'O';

  @override
  String get cast_airplay_pairing => 'Couplage AirPlay';

  @override
  String get cast_enter_pin =>
      'Saisissez le code PIN à 4 chiffres affiché sur votre téléviseur';

  @override
  String get cast_pair => 'Paire';

  @override
  String cast_connecting_to(String deviceName) {
    return 'Connexion à $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return 'Diffusion sur $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'Échec de l\'appairage : $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'Échec de la diffusion : $error';
  }

  @override
  String get cast_searching => 'Recherche d\'appareils...';

  @override
  String get cast_cast_to_device => 'Caster sur l\'appareil';

  @override
  String get settings_storage_images => 'Images';

  @override
  String get settings_storage_videos => 'Vidéos';

  @override
  String get settings_storage_database => 'Base de données';

  @override
  String get settings_storage_clearing_image => 'Vider le cache des images...';

  @override
  String get settings_storage_clearing_video => 'Vider le cache vidéo...';

  @override
  String get settings_storage_clearing_database =>
      'Vider le cache de la base de données...';

  @override
  String get settings_storage_cleared_image => 'Cache d\'images vidé';

  @override
  String get settings_storage_cleared_video => 'Cache vidéo vidé';

  @override
  String get settings_storage_cleared_database =>
      'Cache de base de données vidé';

  @override
  String get settings_storage_clear => 'Clair';

  @override
  String get settings_storage_error_loading =>
      'Erreur de chargement des tailles';

  @override
  String settings_storage_mb(num value) {
    return '$value MB';
  }

  @override
  String settings_storage_gb(num value) {
    return '$value GB';
  }

  @override
  String get settings_storage_100_mb => '100 Mo';

  @override
  String get settings_storage_500_mb => '500 Mo';

  @override
  String get settings_storage_1_gb => '1 Go';

  @override
  String get settings_storage_2_gb => '2 Go';

  @override
  String get settings_storage_unlimited => 'Illimité';

  @override
  String get settings_storage_limits => 'Limites';

  @override
  String get settings_storage_limits_subtitle =>
      'Définir les tailles maximales de cache';

  @override
  String get settings_storage_max_image_cache => 'Cache d\'images maximum (Mo)';

  @override
  String get settings_storage_max_video_cache => 'Cache vidéo maximum (Mo)';

  @override
  String get settings_storage => 'Stockage et cache';

  @override
  String get settings_storage_usage => 'Utilisation du stockage';

  @override
  String get settings_storage_usage_subtitle => 'Espace utilisé par les caches';

  @override
  String get settings_storage_subtitle =>
      'Gérer les caches locaux et les limites de stockage';

  @override
  String get performers_field_name => 'Nom';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => 'Détails';

  @override
  String get performers_field_birth_year => 'Année de naissance';

  @override
  String get performers_field_age => 'Âge';

  @override
  String get performers_field_death_year => 'Année de décès';

  @override
  String get performers_field_scene_count => 'Nombre de scènes';

  @override
  String get performers_field_image_count => 'Nombre d\'images';

  @override
  String get performers_field_gallery_count => 'Nombre de galeries';

  @override
  String get performers_field_play_count => 'Nombre de lectures';

  @override
  String get performers_field_o_counter => 'Compteur O';

  @override
  String get performers_field_tag_count => 'Nombre d\'étiquettes';

  @override
  String get performers_field_created_at => 'Créé le';

  @override
  String get performers_field_updated_at => 'Mis à jour le';

  @override
  String get galleries_field_title => 'Titre';

  @override
  String get galleries_field_details => 'Détails';

  @override
  String get galleries_field_date => 'Date';

  @override
  String get galleries_field_performer_age => 'Âge de l\'artiste';

  @override
  String get galleries_field_performer_count => 'Nombre d\'artistes';

  @override
  String get galleries_field_tag_count => 'Nombre d\'étiquettes';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'Chemin';

  @override
  String get galleries_field_checksum => 'Somme de contrôle';

  @override
  String get galleries_field_image_count => 'Nombre d\'images';

  @override
  String get galleries_field_file_count => 'Nombre de fichiers';

  @override
  String get galleries_field_created_at => 'Créé le';

  @override
  String get galleries_field_updated_at => 'Mis à jour le';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'Titre';

  @override
  String get images_field_details => 'Détails';

  @override
  String get images_field_path => 'Chemin';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'Nombre de fichiers';

  @override
  String get images_field_o_counter => 'Compteur O';

  @override
  String get studios_field_name => 'Nom';

  @override
  String get studios_field_details => 'Détails';

  @override
  String get studios_field_aliases => 'Alias';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'Nombre d\'étiquettes';

  @override
  String get studios_field_scene_count => 'Nombre de scènes';

  @override
  String get studios_field_image_count => 'Nombre d\'images';

  @override
  String get studios_field_gallery_count => 'Nombre de galeries';

  @override
  String get studios_field_sub_studio_count => 'Nombre de sous-studios';

  @override
  String get studios_field_created_at => 'Créé le';

  @override
  String get studios_field_updated_at => 'Mis à jour le';

  @override
  String get scenes_field_performer_age => 'Âge de l\'artiste';

  @override
  String get scenes_field_performer_count => 'Nombre d\'artistes';

  @override
  String get scenes_field_tag_count => 'Nombre d\'étiquettes';

  @override
  String get scenes_field_code => 'Code';

  @override
  String get scenes_field_details => 'Détails';

  @override
  String get scenes_field_director => 'Réalisateur';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => 'Date';

  @override
  String get scenes_field_path => 'Chemin';

  @override
  String get scenes_field_captions => 'Sous-titres';

  @override
  String get scenes_field_duration => 'Durée (secondes)';

  @override
  String get scenes_field_bitrate => 'Débit binaire';

  @override
  String get scenes_field_video_codec => 'Codec vidéo';

  @override
  String get scenes_field_audio_codec => 'Codec audio';

  @override
  String get scenes_field_framerate => 'Fréquence d\'images';

  @override
  String get scenes_field_file_count => 'Nombre de fichiers';

  @override
  String get scenes_field_play_count => 'Nombre de lectures';

  @override
  String get scenes_field_play_duration => 'Durée de lecture';

  @override
  String get scenes_field_o_counter => 'Compteur O';

  @override
  String get scenes_field_last_played_at => 'Dernière lecture';

  @override
  String get scenes_field_resume_time => 'Temps de reprise';

  @override
  String get scenes_field_interactive_speed => 'Vitesse interactive';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Nombre d\'IDs Stash';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'Somme de contrôle';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => 'Créé le';

  @override
  String get scenes_field_updated_at => 'Mis à jour le';

  @override
  String get cast_stopped_resuming_locally =>
      'Diffusion arrêtée, reprise locale';

  @override
  String get cast_stop_casting => 'Arrêter la diffusion';

  @override
  String get cast_cast => 'Diffuser';

  @override
  String get common_add => 'Ajouter';

  @override
  String get common_remove => 'Retirer';

  @override
  String get common_clear => 'Effacer';

  @override
  String get common_download => 'Télécharger';

  @override
  String get common_star => 'Étoile';

  @override
  String get settings_interface_card_title_font_size =>
      'Taille de police du titre de la carte';

  @override
  String get common_hint_date => 'AAAA-MM-JJ';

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
  String get saving_video => 'Enregistrement dans la galerie...';

  @override
  String get saved_to_album => 'Enregistré dans l\'album StashFlow';

  @override
  String gallery_error(String message) {
    return 'Erreur de galerie: $message';
  }

  @override
  String failed_to_save(String error) {
    return 'Échec de l\'enregistrement: $error';
  }

  @override
  String get saving_image => 'Enregistrement de l\'image...';

  @override
  String common_select(String label) {
    return 'Sélectionner $label';
  }

  @override
  String common_saved_to(String path) {
    return 'Enregistré sous $path';
  }

  @override
  String get recent_searches => 'Recherches récentes';

  @override
  String get initializing_player => 'Initialisation du lecteur...';

  @override
  String get sort_scenes => 'Trier les scènes';

  @override
  String get failed_to_load_tap_to_retry =>
      'Échec du chargement. Appuyez pour réessayer.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      'Souhaitez-vous visiter la page de publication pour le télécharger ?';

  @override
  String get to_get_started_configure_stash_server =>
      'Pour commencer, vous devez configurer les détails de connexion de votre serveur Stash.';

  @override
  String get loading => 'Chargement';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => 'Filtres d\'artistes';

  @override
  String get update_download_install_prompt =>
      'Téléchargez-la et installez-la maintenant, ou ouvrez la page de publication pour plus de détails.';

  @override
  String get update_download_and_install => 'Télécharger et installer';

  @override
  String get update_downloading => 'Téléchargement de la mise à jour…';

  @override
  String update_downloading_progress(int percent) {
    return 'Téléchargement de la mise à jour… $percent %';
  }

  @override
  String get update_ready_to_install =>
      'La mise à jour est prête à être installée.';

  @override
  String get update_install => 'Installer';

  @override
  String get update_install_permission_required =>
      'Autorisez StashFlow à installer des applications inconnues, puis revenez ici pour continuer.';

  @override
  String get update_download_failed =>
      'Impossible de télécharger la mise à jour. Vérifiez votre connexion et réessayez.';

  @override
  String get update_install_failed =>
      'Impossible d\'ouvrir le programme d\'installation du système.';

  @override
  String update_available(String version) {
    return 'Une nouvelle version de StashFlow ($version) est disponible.';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'Échec de la mise à jour du favori: $error';
  }

  @override
  String get scene_info_id => 'ID de scène';

  @override
  String get scene_info_original_file_path => 'Chemin du fichier d\'origine';

  @override
  String get scene_info_resume_time => 'Heure de reprise';

  @override
  String get scene_info_play_duration => 'Durée de lecture';

  @override
  String get scene_info_urls => 'URL';

  @override
  String get scene_info_resolution => 'Résolution';

  @override
  String get scene_info_bitrate => 'Débit';

  @override
  String get scene_info_frame_rate => 'Fréquence d\'images';

  @override
  String get scene_info_format => 'Format';

  @override
  String get scene_info_video_codec => 'Codec vidéo';

  @override
  String get scene_info_audio_codec => 'Codec audio';

  @override
  String get scene_info_stream => 'Flux';

  @override
  String get scene_info_preview => 'Aperçu';

  @override
  String get scene_info_preview_unavailable => 'Vidéo d\'aperçu indisponible';

  @override
  String get scene_info_screenshot => 'Capture d\'écran';

  @override
  String get scene_info_cover => 'Couverture';

  @override
  String get scene_info_caption => 'Légende';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => 'Lutin';

  @override
  String get scene_info_technical => 'Technique';

  @override
  String scene_studio_id(String id) {
    return 'Identifiant : $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow n\'a pas réussi à démarrer';

  @override
  String get main_startup_failed_desc =>
      'Un service de démarrage a échoué avant que l\'application puisse terminer son initialisation.Redémarrez l\'application après avoir vérifié les diagnostics.';

  @override
  String common_searching_for(String query) {
    return 'Recherche de : \"$query\"';
  }

  @override
  String get cast_device => 'Appareil';

  @override
  String get auth_enter_passcode => 'Entrez votre mot de passe pour continuer.';

  @override
  String get auth_unlock => 'Ouvrir';

  @override
  String get auth_incorrect_passcode => 'Mot de passe incorrect';

  @override
  String get auth_app_locked => 'Application verrouillée';

  @override
  String get settings_security_passcode => 'Code d\'accès';

  @override
  String get settings_security_passcode_configured => 'Configuré';

  @override
  String get settings_security_passcode_not_configured => 'Non configuré';

  @override
  String get settings_security_passcode_saved => 'Code d\'accès enregistré';

  @override
  String get settings_security_passcode_removed => 'Code d\'accès supprimé';

  @override
  String get settings_security_enable_app_lock =>
      'Activer le verrouillage des applications';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'Exiger un mot de passe lors de la reprise/du lancement de l\'application.';

  @override
  String get settings_security_lock_on_launch =>
      'Verrouiller le lancement de l\'application';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'Demandez le mot de passe immédiatement lorsque l\'application s\'ouvre.';

  @override
  String get settings_security_biometric_unlock =>
      'Déverrouiller par biométrie';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      'Utilisez l\'empreinte digitale ou le déverrouillage facial. Votre code d\'accès reste disponible en secours.';

  @override
  String get auth_use_biometrics => 'Utiliser la biométrie';

  @override
  String get auth_biometric_reason => 'Déverrouiller StashFlow';

  @override
  String get settings_security_background_lock_timer =>
      'Minuterie de verrouillage en arrière-plan';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'Combien de temps l\'application peut rester en arrière-plan avant de se verrouiller.';

  @override
  String get settings_security_recents_preview =>
      'Aperçu dans les applis récentes';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Ce qu\'Android affiche pour StashFlow sur l\'écran des applications récentes.';

  @override
  String get settings_security_recents_hidden => 'Masqué';

  @override
  String get settings_security_recents_blurred => 'Flouté';

  @override
  String get settings_security_recents_normal => 'Normal';

  @override
  String get settings_security_set_passcode => 'Définir le mot de passe';

  @override
  String get settings_security_passcode_prompt =>
      'Code d\'accès (4 à 8 chiffres)';

  @override
  String get settings_security_confirm_passcode => 'Confirmer';

  @override
  String get settings_security_error_numeric =>
      'Utilisez uniquement des chiffres, d\'une longueur de 4 à 8.';

  @override
  String get settings_security_error_mismatch =>
      'Les codes d\'accès ne correspondent pas.';

  @override
  String get common_change => 'Changement';

  @override
  String get common_set => 'Ensemble';

  @override
  String get common_immediately => 'Immédiatement';

  @override
  String common_sec(int value) {
    return '$value s';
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
  String get settings_security_title => 'Sécurité';

  @override
  String get settings_security_subtitle =>
      'Paramètres de verrouillage de l\'application et du code';

  @override
  String get settings_security_app_lock => 'Verrouillage d\'application';

  @override
  String get settings_security_app_lock_subtitle =>
      'Protégez l’accès avec un mot de passe après la mise en arrière-plan.';

  @override
  String get common_saved_filters => 'Filtres enregistrés';

  @override
  String get tools => 'Outils';

  @override
  String get tools_section_subtitle =>
      'Flux de travail de maintenance et de métadonnées pour les scènes.';

  @override
  String get tools_scene_deduplication_subtitle =>
      'Rechercher et gérer les scènes en double.';

  @override
  String get tools_scene_tagger_subtitle =>
      'Scraper les pages de scènes actuelles avec Stash-box.';

  @override
  String get preset_deleted => 'Préréglage supprimé';

  @override
  String get delete_preset => 'Supprimer le préréglage';

  @override
  String get common_delete => 'Supprimer';

  @override
  String get save_preset => 'Enregistrer le préréglage';

  @override
  String get no_saved_presets => 'Aucun préréglage enregistré';

  @override
  String get scene_tagger => 'Étiquetage des scènes';

  @override
  String get scene_tagger_current_page => 'Page actuelle';

  @override
  String get scene_tagger_random_unorganized => 'Non organisées au hasard';

  @override
  String get scene_tagger_hide_unmatched =>
      'Masquer les scènes sans correspondance';

  @override
  String scene_tagger_create_performers(String names) {
    return 'Créer les artistes sans correspondance lors de l’application : $names';
  }

  @override
  String get scene_tagger_status => 'État';

  @override
  String get scene_tagger_no_match => 'Aucune correspondance trouvée';

  @override
  String get scene_tool_scroll_for_more => 'Défilez pour voir plus de réglages';

  @override
  String get page_size => 'Taille des pages';

  @override
  String get mode => 'Mode';

  @override
  String get sort => 'Trier';

  @override
  String get desc => 'Décr.';

  @override
  String get asc => 'Asc.';

  @override
  String get filter => 'Filtre';

  @override
  String get load_preset => 'Charger le préréglage';

  @override
  String get preset => 'Préréglage';

  @override
  String get stash_box_scraper => 'Grattoir pour cachette';

  @override
  String get start_tagging => 'Commencer à marquer';

  @override
  String get stop => 'Arrêter';

  @override
  String get open_scene => 'Ouvrir la scène';

  @override
  String get skip => 'Sauter';

  @override
  String get apply => 'Appliquer';

  @override
  String get selected => 'Sélectionné';

  @override
  String get select => 'Sélectionner';

  @override
  String get preview => 'Aperçu';

  @override
  String get delete_scene => 'Supprimer la scène';

  @override
  String get metadata_only => 'Métadonnées uniquement';

  @override
  String get files => 'Fichiers';

  @override
  String get scene_deleted => 'Scène supprimée';

  @override
  String get delete_metadata => 'Supprimer les métadonnées';

  @override
  String get delete_files => 'Supprimer les fichiers';

  @override
  String get scene_deduplication => 'Déduplication de scène';

  @override
  String get no_duplicates_found => 'Aucun doublon trouvé.';

  @override
  String get search_accuracy => 'Précision de la recherche';

  @override
  String get duration_difference => 'Différence de durée';

  @override
  String get only_select_matching_codecs =>
      'Sélectionnez uniquement les codecs correspondants';

  @override
  String get select_scenes => 'Sélectionnez des scènes';

  @override
  String get all_but_largest_resolution =>
      'Toutes les résolutions, sauf la plus grande';

  @override
  String get all_but_largest_file => 'Tous les fichiers sauf le plus gros';

  @override
  String get all_but_oldest => 'Tous sauf le plus ancien';

  @override
  String get all_but_youngest => 'Tous sauf le plus jeune';

  @override
  String get select_none => 'N\'en sélectionner aucun';

  @override
  String get merge => 'Fusionner';

  @override
  String get previous_page => 'Page précédente';

  @override
  String get next_page => 'Page suivante';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'Page $page sur $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return 'Résultat $index de $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return 'Supprimer \"$name\" ? Cette action ne peut pas être annulée.';
  }

  @override
  String get enter_preset_name => 'Entrez le nom du préréglage';

  @override
  String get delete_scene_confirm =>
      'Êtes-vous sûr de vouloir supprimer cette scène ?';

  @override
  String delete_selected_count(int selectedCount) {
    return 'Supprimer la sélection ($selectedCount)';
  }

  @override
  String get saved_presets => 'Préréglages enregistrés';

  @override
  String get current_settings => 'Paramètres actuels';

  @override
  String get available_presets => 'Préréglages disponibles';

  @override
  String get existing_names_are_overwritten =>
      'Les noms existants seront écrasés';

  @override
  String get active_settings_saved_server =>
      'Les paramètres actuellement actifs seront enregistrés sur le serveur.';

  @override
  String failed_to_save_filter(String error) {
    return 'Échec de l\'enregistrement du filtre : $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'Échec de la suppression du préréglage : $error';
  }

  @override
  String sort_label(String sortLabel) {
    return 'Tri : $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'Filtres : $count';
  }

  @override
  String search_label(String query) {
    return 'Recherche : $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'Échec du chargement des préréglages : $error';
  }

  @override
  String saved_item(String item) {
    return '$item enregistré';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Impossible de charger les Stash Boxes : $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return 'Supprimer $count scènes ?';
  }

  @override
  String get delete_scenes_help =>
      'Choisissez si vous voulez supprimer uniquement les métadonnées Stash ou aussi les fichiers de scène et les fichiers auxiliaires générés.';

  @override
  String deleted_n_scenes(int count) {
    return '$count scènes supprimées';
  }

  @override
  String delete_failed_error(String error) {
    return 'Échec de la suppression : $error';
  }

  @override
  String get configuration => 'Configuration';

  @override
  String missing_phashes_for_scenes(int count) {
    return 'Il manque des phashes pour $count scènes. Veuillez lancer la tâche de génération des phashs.';
  }

  @override
  String get merge_editing_not_wired =>
      'L\'édition des fusions n\'est pas encore câblée dans StashFlow.';

  @override
  String duplicate_sets_count(int count) {
    return '$count ensembles en double';
  }

  @override
  String duplicate_set_number(int number) {
    return 'Ensemble en double $number';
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
      other: '$countString étiquettes',
      one: '1 étiquette',
      zero: 'aucune étiquette',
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
      other: '$countString groupes',
      one: '1 groupe',
      zero: 'aucun groupe',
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
      other: '$countString marqueurs',
      one: '1 marqueur',
      zero: 'aucun marqueur',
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
      other: '$countString galeries',
      one: '1 galerie',
      zero: 'aucune galerie',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked vérifiées • $matches correspondances';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '$count scènes sur cette page';
  }

  @override
  String get no_matched_scenes_yet =>
      'Aucune scène correspondante pour le moment.';

  @override
  String get no_scenes_match_configuration =>
      'Aucune scène ne correspond à cette configuration.';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count vérifiées';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip =>
      'Appui long pour les statistiques de la bibliothèque';

  @override
  String get scene_details_marker_created => 'Marqueur créé';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'Échec de la création du marqueur : $error';
  }

  @override
  String get scene_details_delete_marker_title => 'Supprimer des marqueurs';

  @override
  String scene_details_delete_marker_content(String title) {
    return 'Supprimer le marqueur \"$title\" ?';
  }

  @override
  String get scene_details_marker_deleted => 'Marqueur supprimé';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'Échec de la suppression du marqueur : $error';
  }

  @override
  String get scene_details_add_marker => 'Ajouter un marqueur';

  @override
  String get scene_details_create_marker => 'Créer';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'Supprimer le marqueur $title';
  }

  @override
  String get scenes_page_markers_tooltip => 'Marqueurs';

  @override
  String get auto_marker_name => 'Nom du marqueur';

  @override
  String get auto_missing_field => 'Champ manquant';

  @override
  String get filter_markers_title => 'Marqueurs de filtre';

  @override
  String get marker_title => 'Marqueur';

  @override
  String get duration_title => 'Durée';

  @override
  String get scene_title => 'Scène';

  @override
  String get dates_title => 'Dates';

  @override
  String get created_at_title => 'Créé à';

  @override
  String get updated_at_title => 'Mis à jour à';

  @override
  String get scene_date_title => 'Date de la scène';

  @override
  String get scene_created_at_title => 'Scène créée à';

  @override
  String get scene_updated_at_title => 'Scène mise à jour à';

  @override
  String get organized_title => 'Organisé';

  @override
  String get interactive_title => 'Interactif';

  @override
  String get scraped_metadata_title => 'Métadonnées grattées';

  @override
  String get local_scene_title => 'Scène locale';

  @override
  String get sort_markers_title => 'Trier les marqueurs';

  @override
  String get markers_title => 'Marqueurs';

  @override
  String get sub_group_count_title => 'Nombre de sous-groupes';

  @override
  String get markers_browsing_mode_subtitle =>
      'Mode de navigation par défaut pour les marqueurs';

  @override
  String get stats_subtitle_0_gb => '0,00 Go';

  @override
  String get stats_subtitle_0_unique_items => '0 objets uniques';

  @override
  String get markers_search_hint => 'Marqueurs de recherche';

  @override
  String get tags_title => 'Balises';

  @override
  String get scenes_title => 'Scènes';

  @override
  String get settings_config_backup_title => 'Configuration de l\'application';

  @override
  String get settings_config_backup_subtitle =>
      'Enregistrer ou remplacer les paramètres visibles et les profils de serveur';

  @override
  String get settings_config_export => 'Enregistrer la configuration';

  @override
  String get settings_config_import => 'Importer la configuration';

  @override
  String get settings_config_include_credentials =>
      'Inclure les identifiants non chiffrés';

  @override
  String get settings_config_credentials_warning =>
      'Toute personne disposant de ce fichier peut lire vos identifiants de serveur et votre code de verrouillage de l\'application.';

  @override
  String get settings_config_exported => 'Configuration enregistrée';

  @override
  String get settings_config_import_title =>
      'Remplacer la configuration de l\'application ?';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'Ce fichier contient $profileCount profils de serveur. L\'importation remplace tous les paramètres et profils actuels.';
  }

  @override
  String get settings_config_import_confirm => 'Remplacer la configuration';

  @override
  String get settings_config_imported =>
      'Configuration importée. Redémarrez l\'application pour appliquer tous les réglages.';

  @override
  String get settings_config_invalid =>
      'Le fichier de configuration est invalide ou non pris en charge.';

  @override
  String get settings_config_plaintext_label =>
      'Les identifiants sont stockés sous forme de texte lisible dans le fichier exporté.';

  @override
  String get scenes_field_production_date => 'Date de production';

  @override
  String get sort_o_count_all => 'Compteur O (filiales incluses)';

  @override
  String get sort_performers_count_all =>
      'Nombre d’artistes (filiales incluses)';

  @override
  String get sort_scene_marker_count => 'Nombre de marqueurs de scène';

  @override
  String get sort_sub_group_description => 'Description du sous-groupe';

  @override
  String get sort_sub_group_order => 'Ordre du sous-groupe';

  @override
  String get sort_scene_id => 'ID de scène';

  @override
  String get sort_scenes_updated_at => 'Scène actualisée le';

  @override
  String get filter_ids => 'ID (séparés par des virgules)';

  @override
  String get filter_excluded_ids => 'ID exclus (séparés par des virgules)';

  @override
  String get filter_depth => 'Profondeur de hiérarchie';

  @override
  String get filter_distance => 'Distance';

  @override
  String get filter_endpoint => 'Point de terminaison';

  @override
  String get filter_custom_fields => 'Champs personnalisés';

  @override
  String get filter_field => 'Champ';

  @override
  String get filter_values => 'Valeurs (séparées par des virgules)';

  @override
  String get filter_folder => 'Répertoire';

  @override
  String get filter_photographer => 'Photographe';

  @override
  String get settings_playback_mpv_title => 'Décodage et sortie vidéo';

  @override
  String get settings_playback_mpv_subtitle =>
      'S’applique aux nouveaux lecteurs. Redémarrez l’application pour mettre à jour les vidéos actives et les lecteurs préchargés du fil.';

  @override
  String get settings_playback_mpv_vo => 'Sortie vidéo (vo)';

  @override
  String get settings_playback_mpv_hwdec => 'Décodage matériel (hwdec)';

  @override
  String get settings_playback_mpv_default =>
      'Valeur par défaut de la plateforme';

  @override
  String get settings_playback_mpv_software => 'Décodage logiciel (no)';

  @override
  String get settings_playback_mpv_auto => 'Automatique (auto)';

  @override
  String get settings_playback_mpv_auto_safe =>
      'Automatique, modes sûrs (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy =>
      'Automatique, copie en RAM (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'Sortie GPU (gpu)';

  @override
  String get settings_playback_mpv_libmpv => 'Sortie intégrée (libmpv)';

  @override
  String get settings_playback_mpv_embed =>
      'Sortie Android directe (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Décodeur matériel Android (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Décodeur Android avec copie en RAM (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'La sortie Android directe sélectionne mediacodec et ne prend pas en charge les sous-titres rendus par mpv ni les filtres vidéo. Choisir un autre décodeur rétablit la sortie par défaut.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'Sortie GPU next (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => 'Rendu et mouvement';

  @override
  String get settings_playback_mpv_interpolation =>
      'Interpolation des images (interpolation)';

  @override
  String get settings_playback_mpv_sync => 'Synchronisation vidéo (video-sync)';

  @override
  String get settings_playback_mpv_tscale => 'Filtre d’interpolation (tscale)';

  @override
  String get settings_playback_mpv_scale => 'Filtre d’agrandissement (scale)';

  @override
  String get settings_playback_mpv_dscale => 'Filtre de réduction (dscale)';

  @override
  String get settings_playback_mpv_cscale => 'Filtre chromatique (cscale)';

  @override
  String get settings_playback_mpv_deband => 'Réduction des bandes (deband)';

  @override
  String get settings_playback_mpv_enabled => 'Activé (yes)';

  @override
  String get settings_playback_mpv_disabled => 'Désactivé (no)';

  @override
  String get settings_playback_mpv_conf => 'Configuration mpv personnalisée';

  @override
  String get settings_playback_mpv_rendering_help =>
      'Nouveaux lecteurs uniquement. L’interpolation utilise display-resample ; la cadence du bureau peut la limiter. La sortie Android directe ignore le rendu. Les filtres de qualité sollicitent davantage le GPU.';

  @override
  String get settings_playback_mpv_conf_help =>
      'Une option=valeur par ligne, commentaires # ou valeurs entre guillemets. Les options disponibles ci-dessous remplacent les sélecteurs. Sans profils, inclusions, scripts ni options de l’app. mpv peut ignorer les valeurs invalides. Effacez et enregistrez pour réinitialiser ; redémarrez pour actualiser tous les lecteurs.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      'Utilisez des lignes option=valeur prises en charge (16 384 caractères maximum).';

  @override
  String get settings_playback_mpv_conf_saved =>
      'Enregistré. Redémarrez l’app pour actualiser tous les lecteurs.';

  @override
  String get settings_playback_mpv_libmpv_software =>
      'Sortie logicielle intégrée (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'Décodage VA-API (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'Décodage VA-API avec copie en RAM (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'Décodage NVIDIA (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'Décodage NVIDIA avec copie en RAM (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'Décodage VDPAU avec copie en RAM (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux utilise libmpv intégré, pas gpu-next ni des sorties fenêtrées. La sortie logicielle est plus lente et ignore les réglages GPU. Le décodage dépend du GPU et des pilotes ; les modes avec copie en RAM fonctionnent aussi avec la sortie logicielle. Les décodeurs indisponibles basculent vers le décodage logiciel.';

  @override
  String get settings_interface_miniplayer_bottom_spacer =>
      'Espace sous le mini-lecteur';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'Ajoute de l’espace sous le mini-lecteur et les commandes flottantes lorsqu’une barre des tâches du système les masque.';

  @override
  String get settings_interface_miniplayer_bottom_offset =>
      'Décalage inférieur';

  @override
  String get tools_library_scan => 'Analyser la bibliothèque';

  @override
  String get tools_generate_content => 'Générer du contenu';

  @override
  String get tools_scan_description =>
      'Rechercher les fichiers nouveaux et modifiés sur le serveur.';

  @override
  String get tools_generate_description =>
      'Générer les médias de la bibliothèque avec les paramètres d’aperçu actuels du serveur.';

  @override
  String get tools_run_all => 'Lancer sur toute la bibliothèque';

  @override
  String get tools_run_selected => 'Lancer sur les dossiers sélectionnés';

  @override
  String get tools_task_options => 'Options de la tâche';

  @override
  String get tools_options_sync =>
      'Les modifications sont enregistrées automatiquement sur le serveur actif et partagées avec son application web.';

  @override
  String get tools_option_covers => 'Couvertures des scènes';

  @override
  String get tools_option_previews => 'Aperçus vidéo';

  @override
  String get tools_option_image_previews => 'Aperçus d’images animées';

  @override
  String get tools_option_sprites => 'Sprites et fichiers VTT';

  @override
  String get tools_option_phashes => 'Empreintes perceptuelles vidéo';

  @override
  String get tools_option_image_thumbnails => 'Miniatures d’images';

  @override
  String get tools_option_image_phashes => 'Empreintes perceptuelles d’images';

  @override
  String get tools_option_clip_previews => 'Aperçus de clips';

  @override
  String get tools_option_rescan => 'Réanalyser les fichiers inchangés';

  @override
  String get tools_option_markers => 'Vidéos des marqueurs';

  @override
  String get tools_option_marker_previews => 'Aperçus animés des marqueurs';

  @override
  String get tools_option_marker_screenshots => 'Captures des marqueurs';

  @override
  String get tools_option_transcodes => 'Transcodages';

  @override
  String get tools_option_heatmaps =>
      'Cartes thermiques et vitesses interactives';

  @override
  String get tools_option_overwrite => 'Écraser les fichiers générés existants';

  @override
  String get tools_overwrite_warning =>
      'Les médias générés existants seront remplacés.';

  @override
  String get tools_load_failed =>
      'Impossible de charger les paramètres des tâches du serveur. Vérifiez la connexion et réessayez.';

  @override
  String get tools_save_failed =>
      'Impossible d’enregistrer cette modification sur le serveur. La valeur précédente a été rétablie ; réessayez.';

  @override
  String get tools_start_failed =>
      'Impossible de confirmer la mise en file de la tâche. Vérifiez la file du serveur avant de réessayer.';

  @override
  String tools_job_queued(String id) {
    return 'Tâche $id mise en file sur le serveur.';
  }

  @override
  String get tools_select_folders => 'Sélectionner les dossiers du serveur';

  @override
  String get tools_server_folders =>
      'Parcourez ou saisissez les chemins du serveur, puis ajoutez chaque dossier à la sélection.';

  @override
  String get tools_server_path => 'Chemin du dossier sur le serveur';

  @override
  String get tools_browse => 'Parcourir';

  @override
  String get tools_parent_folder => 'Dossier parent';

  @override
  String get tools_directory_failed =>
      'Impossible de lister ce dossier du serveur. Vérifiez le chemin et réessayez, ou saisissez un chemin manuellement.';

  @override
  String get tools_job_queue => 'File des tâches du serveur';

  @override
  String get tools_jobs_empty => 'Aucune tâche dans la file du serveur.';

  @override
  String get tools_jobs_failed =>
      'Impossible de charger la file du serveur. Vérifiez la connexion et réessayez.';

  @override
  String get tools_job_ready => 'En attente';

  @override
  String get tools_job_running => 'En cours';

  @override
  String get tools_job_stopping => 'Arrêt en cours';

  @override
  String get tools_job_finished => 'Terminée';

  @override
  String get tools_job_cancelled => 'Annulée';

  @override
  String get tools_job_failed => 'Échec';

  @override
  String tools_job_eta(int seconds) {
    return 'Environ $seconds secondes restantes';
  }

  @override
  String get tools_stop_job => 'Arrêter la tâche';

  @override
  String get tools_stop_all_jobs => 'Arrêter toutes les tâches du serveur';

  @override
  String get tools_stop_failed =>
      'Impossible d’arrêter la tâche. Vérifiez la file du serveur et réessayez.';

  @override
  String get tv_quick_menu => 'Menu rapide';

  @override
  String get tv_now_playing => 'Lecture en cours';

  @override
  String get tv_scroll_to_top => 'Revenir en haut';

  @override
  String get tv_press_back_again_to_exit =>
      'Appuyez encore sur Retour pour quitter';

  @override
  String get tv_quick_menu_hint =>
      'Maintenir OK : détails · Gauche : menu · Haut : barre supérieure · Retour : menu rapide';

  @override
  String get tv_watch_fullscreen => 'Regarder en plein écran';

  @override
  String get tv_player_quick_settings => 'Paramètres du lecteur';

  @override
  String get tv_image_zoom_toggle => 'Basculer le zoom';

  @override
  String get tv_toggle_slideshow => 'Basculer le diaporama';

  @override
  String get tv_navigation_menu => 'Menu de navigation';

  @override
  String mini_player_semantics_label(String title) {
    return 'Lecture en cours : $title. Ouvrir les détails de la scène.';
  }

  @override
  String get settings_server_url_required => 'Saisissez l\'URL du serveur.';
}
