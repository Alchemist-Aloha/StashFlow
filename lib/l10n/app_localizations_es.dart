// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get local_captions_cancel_download => 'Cancelar descarga';

  @override
  String get local_captions_download_speech => 'Descargar modelos de voz';

  @override
  String get local_captions_download_translation =>
      'Descargar modelos de traducción';

  @override
  String get local_captions_advanced => 'Ajustes avanzados';

  @override
  String get local_captions_auto_model => 'Automático (modelos descargados)';

  @override
  String get local_captions_catalog_help =>
      'Explora modelos compatibles Whisper, Transducer, SenseVoice, Paraformer y Marian OPUS-MT en Hugging Face. Revisa la ficha y la licencia; los modelos grandes pueden superar la memoria del dispositivo.';

  @override
  String get local_captions_catalog_error =>
      'No se pudo cargar el catálogo. Comprueba la conexión y reinténtalo.';

  @override
  String get local_captions_incompatible =>
      'Este repositorio no contiene un formato de modelo compatible.';

  @override
  String get local_captions_downloaded => 'Modelos descargados';

  @override
  String get local_captions_multilingual => 'Multilingüe';

  @override
  String get local_captions_configure => 'Transcripción y traducción';

  @override
  String get local_captions_transcription => 'Transcripción';

  @override
  String get local_captions_translation => 'Traducción';

  @override
  String get local_captions_transcribe_with => 'Transcribir con';

  @override
  String get local_captions_translate_with => 'Traducir con';

  @override
  String get local_captions_engine_local => 'En el dispositivo';

  @override
  String get local_captions_engine_api => 'API compatible con OpenAI';

  @override
  String get local_captions_engine_subtitles =>
      'Omitir: traducir subtítulos existentes';

  @override
  String get local_captions_engine_off => 'Omitir';

  @override
  String get local_captions_subtitle_input => 'Subtítulos que traducir';

  @override
  String get local_captions_subtitles_help =>
      'La traducción lee subtítulos que la escena ya tiene en lugar de analizar el audio.';

  @override
  String get local_captions_remote_speech_help =>
      'Envía el audio al servidor en lugar de usar un modelo de voz descargado.';

  @override
  String get local_captions_remote_translate_help =>
      'Envía el texto de los subtítulos a un servidor de chat en lugar de usar modelos de traducción descargados.';

  @override
  String get local_captions_remote_source_required =>
      'Elige el idioma de origen: los modelos de traducción descargados lo necesitan.';

  @override
  String get local_captions_remote_url => 'URL base de la API';

  @override
  String get local_captions_remote_key => 'Clave de API';

  @override
  String get local_captions_remote_speech_model => 'Modelo de transcripción';

  @override
  String get local_captions_remote_translation_model => 'Modelo de traducción';

  @override
  String get local_captions_remote_translation_url =>
      'URL base de la API de traducción';

  @override
  String get local_captions_remote_translation_url_help =>
      'Opcional. Déjala vacía para traducir en el servidor de transcripción o introduce un servidor de chat como llama.cpp.';

  @override
  String get local_captions_remote_translation_key =>
      'Clave de API de traducción';

  @override
  String get local_captions_remote_invalid =>
      'Introduce una URL http(s) válida y nombres de modelo.';

  @override
  String get local_captions_remote_check => 'Comprobar servidor';

  @override
  String local_captions_remote_check_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos',
      one: '1 modelo',
    );
    return 'Conectado · $_temp0';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'Error al comprobar el servidor: $reason';
  }

  @override
  String get local_captions_source => 'Idioma de origen';

  @override
  String get local_captions_output => 'Idioma de salida';

  @override
  String get local_captions_automatic => 'Detectar automáticamente';

  @override
  String get local_captions_model_default => 'Predeterminado del modelo';

  @override
  String get local_captions_auto_help =>
      'Whisper multilingüe y SenseVoice detectan cada segmento de voz. Los modelos .en solo en inglés no lo hacen. El habla mixta o muy breve puede necesitar un idioma fijo.';

  @override
  String get local_captions_window => 'Ventana de audio';

  @override
  String get local_captions_threads => 'Hilos de reconocimiento de voz';

  @override
  String get local_captions_threshold => 'Umbral de detección de voz';

  @override
  String get local_captions_threshold_help =>
      'Los valores bajos incluyen voces más suaves; los altos rechazan más ruido.';

  @override
  String get local_captions_acceleration => 'Aceleración por hardware';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return 'Usa $accelerator con modelos de voz de grafos no cuantizados. Los modelos cuantizados (int8) usan la CPU.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'Este dispositivo no tiene un acelerador de voz compatible; el reconocimiento usa la CPU.';

  @override
  String get local_captions_delay => 'Retardo de subtítulos';

  @override
  String get local_captions_bilingual => 'Mostrar original con traducción';

  @override
  String local_captions_missing_pair(String source, String target) {
    return 'No hay un modelo descargado para $source → $target. Elige un modelo de traducción compatible en los ajustes.';
  }

  @override
  String local_captions_detected(String language) {
    return 'Idioma detectado: $language';
  }

  @override
  String get local_captions_model_missing =>
      'Descarga un modelo de voz para empezar.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'afrikáans',
      'am': 'amárico',
      'ar': 'árabe',
      'as': 'asamés',
      'az': 'azerbaiyano',
      'ba': 'baskir',
      'be': 'bielorruso',
      'bg': 'búlgaro',
      'bn': 'bengalí',
      'bo': 'tibetano',
      'br': 'bretón',
      'bs': 'bosnio',
      'ca': 'catalán',
      'cs': 'checo',
      'cy': 'galés',
      'da': 'danés',
      'de': 'alemán',
      'el': 'griego',
      'en': 'inglés',
      'es': 'español',
      'et': 'estonio',
      'eu': 'euskera',
      'fa': 'persa',
      'fi': 'finés',
      'fo': 'feroés',
      'fr': 'francés',
      'gl': 'gallego',
      'gu': 'guyaratí',
      'ha': 'hausa',
      'haw': 'hawaiano',
      'he': 'hebreo',
      'hi': 'hindi',
      'hr': 'croata',
      'ht': 'criollo haitiano',
      'hu': 'húngaro',
      'hy': 'armenio',
      'id': 'indonesio',
      'is': 'islandés',
      'it': 'italiano',
      'ja': 'japonés',
      'jw': 'javanés',
      'ka': 'georgiano',
      'kk': 'kazajo',
      'km': 'jemer',
      'kn': 'canarés',
      'ko': 'coreano',
      'la': 'latín',
      'lb': 'luxemburgués',
      'ln': 'lingala',
      'lo': 'lao',
      'lt': 'lituano',
      'lv': 'letón',
      'mg': 'malgache',
      'mi': 'maorí',
      'mk': 'macedonio',
      'ml': 'malayálam',
      'mn': 'mongol',
      'mr': 'maratí',
      'ms': 'malayo',
      'mt': 'maltés',
      'my': 'birmano',
      'ne': 'nepalí',
      'nl': 'neerlandés',
      'nn': 'noruego nynorsk',
      'no': 'noruego',
      'oc': 'occitano',
      'pa': 'punyabí',
      'pl': 'polaco',
      'ps': 'pastún',
      'pt': 'portugués',
      'ro': 'rumano',
      'ru': 'ruso',
      'sa': 'sánscrito',
      'sd': 'sindi',
      'si': 'cingalés',
      'sk': 'eslovaco',
      'sl': 'esloveno',
      'sn': 'shona',
      'so': 'somalí',
      'sq': 'albanés',
      'sr': 'serbio',
      'su': 'sundanés',
      'sv': 'sueco',
      'sw': 'suajili',
      'ta': 'tamil',
      'te': 'telugu',
      'tg': 'tayiko',
      'th': 'tailandés',
      'tk': 'turcomano',
      'tl': 'filipino',
      'tr': 'turco',
      'tt': 'tártaro',
      'uk': 'ucraniano',
      'ur': 'urdu',
      'uz': 'uzbeko',
      'vi': 'vietnamita',
      'yi': 'yidis',
      'yo': 'yoruba',
      'zh': 'chino',
      'yue': 'cantonés',
      'zh_Hant': 'chino tradicional',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => 'Subtítulos generados';

  @override
  String get local_captions_help =>
      'Transcribe el audio o traduce subtítulos mientras ves, en este dispositivo o mediante un servidor compatible con OpenAI. Las descargas pueden usar datos móviles; iniciar y buscar requiere tiempo de preparación.';

  @override
  String get local_captions_speech_models => 'Modelos de voz';

  @override
  String get local_captions_translation_models => 'Modelos de traducción';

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
  String get local_captions_chinese_simplified => 'Chino (simplificado)';

  @override
  String get local_captions_select => 'Usar modelo';

  @override
  String get local_captions_model_error =>
      'La operación del modelo falló. Comprueba el almacenamiento y la conexión e inténtalo de nuevo.';

  @override
  String get local_captions_mismatch =>
      'Descarga un modelo de traducción que coincida con los idiomas de origen y salida.';

  @override
  String get local_captions_transcribe => 'Generar subtítulos…';

  @override
  String get local_captions_preparing => 'Generando subtítulos…';

  @override
  String get local_captions_failed =>
      'Fallaron los subtítulos. Reinténtalo desde el menú de subtítulos.';

  @override
  String get local_captions_unsupported =>
      'Los subtítulos locales requieren un reproductor nativo. No se admiten web ni transmisión a otros dispositivos.';

  @override
  String get local_captions_manage => 'Gestionar modelos de subtítulos';

  @override
  String get video_debug_format => 'Tipo MIME';

  @override
  String get video_debug_variant => 'Variante';

  @override
  String get video_debug_source => 'Origen';

  @override
  String get video_debug_decoder => 'Decodificador';

  @override
  String get video_debug_codec => 'Códec';

  @override
  String get video_debug_hardware => 'Decodificación por hardware activa';

  @override
  String get video_debug_output => 'Salida de vídeo';

  @override
  String get video_debug_pixel_format => 'Formato de píxel';

  @override
  String get video_debug_performance => 'Rendimiento';

  @override
  String get video_debug_source_fps => 'Fotogramas de origen';

  @override
  String get video_debug_output_fps => 'Fotogramas de salida';

  @override
  String get video_debug_decoder_drops =>
      'Fotogramas descartados por decodificador';

  @override
  String get video_debug_output_drops => 'Fotogramas descartados en salida';

  @override
  String get video_debug_av_sync => 'Sincronización A/V';

  @override
  String get video_debug_cache => 'Caché del demultiplexor';

  @override
  String get video_debug_buffer => 'Búfer adelantado';

  @override
  String get video_debug_startup => 'Inicio';

  @override
  String get video_debug_prewarm => 'Precarga';

  @override
  String get video_debug_success => 'Correcto';

  @override
  String get video_debug_failed => 'Fallido';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'Simbólico';

  @override
  String get filter_value => 'Valor';

  @override
  String get common_yes => 'Sí';

  @override
  String get common_no => 'No';

  @override
  String get common_clear_history => 'Borrar historial';

  @override
  String get nav_scenes => 'Escenas';

  @override
  String get nav_performers => 'Actores';

  @override
  String get nav_studios => 'Estudios';

  @override
  String get nav_tags => 'Etiquetas';

  @override
  String get nav_galleries => 'Galerías';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString escenas',
      one: '1 escena',
      zero: 'no hay escenas',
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
      other: '$countString actores',
      one: '1 actor',
      zero: 'no hay actores',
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
  String get common_reset => 'Restablecer';

  @override
  String get common_apply => 'Aplicar';

  @override
  String get common_save_default => 'Guardar como predeterminado';

  @override
  String get common_advanced_sort_options => 'Opciones de ordenación avanzadas';

  @override
  String get common_sort_method => 'Método de ordenación';

  @override
  String get common_direction => 'Dirección';

  @override
  String get common_ascending => 'Ascendente';

  @override
  String get common_descending => 'Descendente';

  @override
  String get common_favorites_only => 'Solo favoritos';

  @override
  String get common_apply_sort => 'Aplicar orden';

  @override
  String get common_apply_filters => 'Aplicar filtros';

  @override
  String get common_view_all => 'Ver todo';

  @override
  String get common_default => 'Predeterminado';

  @override
  String get common_later => 'Más tarde';

  @override
  String get common_release_details => 'Detalles de la versión';

  @override
  String get common_configure_now => 'Configurar ahora';

  @override
  String get common_clear_rating => 'borrar calificación';

  @override
  String get common_no_media => 'No hay medios disponibles';

  @override
  String get common_show => 'Mostrar';

  @override
  String get common_hide => 'Ocultar';

  @override
  String get galleries_filter_saved =>
      'Preferencias de filtrado guardadas como predeterminadas';

  @override
  String get common_setup_required => 'Configuración requerida';

  @override
  String get common_update_available => 'Actualización disponible';

  @override
  String get details_studio => 'Detalles del estudio';

  @override
  String get details_performer => 'Detalles del actor';

  @override
  String get details_tag => 'Detalles de la etiqueta';

  @override
  String get details_scene => 'Detalles de la escena';

  @override
  String get details_gallery => 'Detalles de la galería';

  @override
  String get details_image => 'Detalles de la imagen';

  @override
  String get studios_filter_title => 'Filtrar estudios';

  @override
  String get studios_filter_saved =>
      'Preferencias de filtro guardadas como predeterminadas';

  @override
  String get sort_name => 'Nombre';

  @override
  String get sort_scene_count => 'Número de escenas';

  @override
  String get sort_rating => 'Calificación';

  @override
  String get sort_updated_at => 'Actualizado el';

  @override
  String get sort_created_at => 'Creado el';

  @override
  String get sort_random => 'Aleatorio';

  @override
  String get sort_file_mod_time => 'Fecha de modificación del archivo';

  @override
  String get sort_filesize => 'Tamaño de archivo';

  @override
  String get sort_o_count => 'Contador O';

  @override
  String get sort_height => 'Altura';

  @override
  String get sort_birthdate => 'Fecha de nacimiento';

  @override
  String get sort_tag_count => 'Número de etiquetas';

  @override
  String get sort_play_count => 'Reproducciones';

  @override
  String get sort_o_counter => 'Contador O';

  @override
  String get sort_zip_file_count => 'Número de archivos ZIP';

  @override
  String get sort_last_o_at => 'Último O';

  @override
  String get sort_latest_scene => 'Última escena';

  @override
  String get sort_career_start => 'Inicio de carrera';

  @override
  String get sort_career_end => 'Fin de carrera';

  @override
  String get sort_weight => 'Peso';

  @override
  String get sort_measurements => 'Medidas';

  @override
  String get sort_scenes_duration => 'Duración total de escenas';

  @override
  String get sort_scenes_size => 'Tamaño total de escenas';

  @override
  String get sort_images_count => 'Número de imágenes';

  @override
  String get sort_galleries_count => 'Número de galerías';

  @override
  String get sort_child_count => 'Número de subestudios';

  @override
  String get sort_performers_count => 'Número de intérpretes';

  @override
  String get sort_groups_count => 'Número de grupos';

  @override
  String get sort_marker_count => 'Número de marcadores';

  @override
  String get sort_studios_count => 'Número de estudios';

  @override
  String get sort_penis_length => 'Longitud del pene';

  @override
  String get sort_last_played_at => 'Última reproducción';

  @override
  String get studios_sort_saved =>
      'Preferencias de ordenación guardadas como predeterminadas';

  @override
  String get studios_no_random =>
      'No hay estudios disponibles para navegación aleatoria';

  @override
  String get tags_filter_title => 'Filtrar etiquetas';

  @override
  String get tags_filter_saved =>
      'Preferencias de filtro guardadas como predeterminadas';

  @override
  String get tags_sort_title => 'Ordenar etiquetas';

  @override
  String get tags_sort_saved =>
      'Preferencias de ordenación guardadas como predeterminadas';

  @override
  String get tags_no_random =>
      'No hay etiquetas disponibles para navegación aleatoria';

  @override
  String get scenes_no_random =>
      'No hay escenas disponibles para navegación aleatoria';

  @override
  String get performers_no_random =>
      'No hay actores disponibles para navegación aleatoria';

  @override
  String get galleries_no_random =>
      'No hay galerías disponibles para navegación aleatoria';

  @override
  String common_error(String message) {
    return 'Error: $message';
  }

  @override
  String get common_no_media_available => 'sin medios disponibles';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => 'Buscar...';

  @override
  String get common_pause => 'pausa';

  @override
  String get common_play => 'reproducir';

  @override
  String get common_refresh => 'Refrescar';

  @override
  String get common_close => 'cerrar';

  @override
  String get common_save => 'guardar';

  @override
  String get common_unmute => 'activar sonido';

  @override
  String get common_mute => 'silenciar';

  @override
  String get common_back => 'atrás';

  @override
  String get common_rate => 'calificar';

  @override
  String get common_previous => 'anterior';

  @override
  String get common_next => 'siguiente';

  @override
  String get common_favorite => 'favorito';

  @override
  String get common_unfavorite => 'quitar favorito';

  @override
  String get common_version => 'versión';

  @override
  String get common_loading => 'Cargando';

  @override
  String get common_unavailable => 'no disponible';

  @override
  String get common_details => 'detalles';

  @override
  String get gallery_chapters_title => 'Capítulos';

  @override
  String gallery_chapter_image(int index) {
    return 'Imagen $index';
  }

  @override
  String get gallery_code_title => 'Código';

  @override
  String get gallery_photographer_title => 'Fotógrafo';

  @override
  String get studio_hierarchy_title => 'Jerarquía';

  @override
  String get studio_parent_title => 'Estudio principal';

  @override
  String get studio_children_title => 'Subestudios';

  @override
  String get common_title => 'título';

  @override
  String get common_release_date => 'fecha de estreno';

  @override
  String get common_url => 'Enlace';

  @override
  String get common_no_url => 'sin URL';

  @override
  String get common_sort => 'ordenar';

  @override
  String get common_filter => 'filtrar';

  @override
  String get common_search => 'buscar';

  @override
  String get common_settings => 'ajustes';

  @override
  String get common_reset_to_1x => 'restablecer a 1x';

  @override
  String get common_skip_next => 'saltar siguiente';

  @override
  String get common_skip_previous => 'Saltar anterior';

  @override
  String get common_select_subtitle => 'elegir subtítulo';

  @override
  String get common_playback_speed => 'vel. reproducción';

  @override
  String get common_pip => 'imagen en imagen';

  @override
  String get common_exit_pip => 'salir de imagen en imagen';

  @override
  String get common_toggle_fullscreen => 'pantalla completa';

  @override
  String get common_exit_fullscreen => 'salir de pantalla completa';

  @override
  String get common_copy_logs => 'copiar registros';

  @override
  String get common_clear_logs => 'borrar registros';

  @override
  String get common_enable_autoscroll => 'activar auto-scroll';

  @override
  String get common_disable_autoscroll => 'desactivar auto-scroll';

  @override
  String get request_timed_out =>
      'La solicitud tardó demasiado. Inténtalo de nuevo.';

  @override
  String get request_network_failed =>
      'No se pudo conectar con el servidor. Comprueba la dirección y la conexión.';

  @override
  String get request_access_denied =>
      'Acceso denegado. Comprueba tus credenciales y permisos en el servidor.';

  @override
  String get request_invalid_response =>
      'El servidor envió una respuesta inesperada.';

  @override
  String get request_server_failed =>
      'El servidor no pudo completar la solicitud.';

  @override
  String get request_error_check_log =>
      'Error del servidor. Consulta el registro de depuración.';

  @override
  String get request_failed => 'No se pudo completar la solicitud.';

  @override
  String get common_retry => 'Reintentar';

  @override
  String get common_no_items => 'No se encontraron elementos';

  @override
  String get common_none => 'Ninguno';

  @override
  String get common_any => 'Cualquiera';

  @override
  String get common_name => 'Nombre';

  @override
  String get common_date => 'Fecha';

  @override
  String get common_rating => 'Calificación';

  @override
  String get common_image_count => 'Número de imágenes';

  @override
  String get common_filepath => 'Ruta del archivo';

  @override
  String get common_random => 'Aleatorio';

  @override
  String get common_no_media_found => 'No se encontraron medios';

  @override
  String common_not_found(String item) {
    return '$item no encontrado';
  }

  @override
  String get common_add_favorite => 'Añadir a favoritos';

  @override
  String get common_remove_favorite => 'Quitar de favoritos';

  @override
  String get details_group => 'detalles del grupo';

  @override
  String get details_synopsis => 'Sinopsis';

  @override
  String get details_media => 'Medios';

  @override
  String get details_galleries => 'Galerías';

  @override
  String get details_tags => 'Etiquetas';

  @override
  String get details_links => 'Enlaces';

  @override
  String get details_appears_with => 'Aparece con';

  @override
  String get details_scene_scrape => 'extraer metadatos';

  @override
  String get details_show_more => 'Mostrar más';

  @override
  String get common_more => 'Más';

  @override
  String get details_show_less => 'Mostrar menos';

  @override
  String get details_more_from_studio => 'Más del estudio';

  @override
  String get details_more_from_folder => 'Más de esta carpeta';

  @override
  String get details_more_from_performers => 'Más de los actores';

  @override
  String details_more_from_performer(String performer) {
    return 'Más de $performer';
  }

  @override
  String get details_o_count_incremented => 'Recuento O incrementado';

  @override
  String details_failed_update_rating(String error) {
    return 'Error al actualizar la calificación: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return 'Error al actualizar el intérprete: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Error al incrementar el recuento O: $error';
  }

  @override
  String get details_scene_add_performer => 'añadir intérprete';

  @override
  String get details_scene_add_tag => 'añadir etiqueta';

  @override
  String get details_scene_add_url => 'añadir URL';

  @override
  String get details_scene_remove_url => 'quitar URL';

  @override
  String get groups_title => 'Grupos';

  @override
  String get groups_unnamed => 'Grupo sin nombre';

  @override
  String get groups_untitled => 'Grupo sin título';

  @override
  String get studios_title => 'Estudios';

  @override
  String get studios_galleries_title => 'Galerías del estudio';

  @override
  String get studios_media_title => 'Medios del estudio';

  @override
  String get studios_sort_title => 'Ordenar estudios';

  @override
  String get galleries_title => 'Galerías';

  @override
  String get galleries_sort_title => 'Ordenar galerías';

  @override
  String get galleries_all_images => 'Todas las imágenes';

  @override
  String get galleries_filter_title => 'Filtrar galerías';

  @override
  String get galleries_min_rating => 'Calificación mínima';

  @override
  String get galleries_image_count => 'Número de imágenes';

  @override
  String get galleries_organization => 'Organización';

  @override
  String get galleries_organized_only => 'Solo organizados';

  @override
  String get scenes_filter_title => 'Filtrar escenas';

  @override
  String get scenes_filter_saved =>
      'Preferencias de filtro guardadas como predeterminadas';

  @override
  String get scenes_watched => 'Vistas';

  @override
  String get scenes_unwatched => 'Sin ver';

  @override
  String get scenes_search_hint => 'Buscar escenas...';

  @override
  String get scenes_sort_header => 'Ordenar escenas';

  @override
  String get scenes_sort_duration => 'Duración';

  @override
  String get scenes_sort_bitrate => 'Tasa de bits';

  @override
  String get scenes_sort_framerate => 'Frecuencia de fotogramas';

  @override
  String get scenes_sort_file_count => 'Cantidad de archivos';

  @override
  String get scenes_sort_filesize => 'Tamaño de archivo';

  @override
  String get scenes_sort_resolution => 'Resolución';

  @override
  String get scenes_sort_last_played_at => 'Última reproducción';

  @override
  String get scenes_sort_resume_time => 'Tiempo de reanudación';

  @override
  String get scenes_sort_play_duration => 'Duración de reproducción';

  @override
  String get scenes_sort_interactive => 'Interactivo';

  @override
  String get scenes_sort_interactive_speed => 'Velocidad interactiva';

  @override
  String get scenes_sort_perceptual_similarity => 'Similitud perceptiva';

  @override
  String get scenes_sort_performer_age => 'Edad del artista';

  @override
  String get scenes_sort_studio => 'Estudio';

  @override
  String get scenes_sort_path => 'Ruta';

  @override
  String get scenes_sort_file_mod_time => 'Fecha de modificación del archivo';

  @override
  String get scenes_sort_tag_count => 'Cantidad de etiquetas';

  @override
  String get scenes_sort_performer_count => 'Cantidad de artistas';

  @override
  String get scenes_sort_o_counter => 'Contador O';

  @override
  String get scenes_sort_last_o_at => 'Última actividad O';

  @override
  String get scenes_sort_group_scene_number =>
      'Número de escena en grupo/película';

  @override
  String get scenes_sort_code => 'Código';

  @override
  String get scenes_sort_saved_default =>
      'Preferencias de orden guardadas como predeterminado';

  @override
  String get scenes_sort_tooltip => 'Opciones de orden';

  @override
  String get tags_search_hint => 'Buscar etiquetas...';

  @override
  String get tags_sort_tooltip => 'Opciones de ordenación';

  @override
  String get tags_filter_tooltip => 'Opciones de filtrado';

  @override
  String get performers_title => 'Actores';

  @override
  String get performers_sort_title => 'Ordenar actores';

  @override
  String get performers_filter_title => 'Filtrar actores';

  @override
  String get performers_galleries_title => 'Todas las galerías del actor';

  @override
  String get performers_media_title => 'Todos los medios del actor';

  @override
  String get performers_gender => 'Género';

  @override
  String get performers_gender_any => 'Cualquiera';

  @override
  String get performers_gender_female => 'Mujer';

  @override
  String get performers_gender_male => 'Hombre';

  @override
  String get performers_gender_trans_female => 'Mujer trans';

  @override
  String get performers_gender_trans_male => 'Hombre trans';

  @override
  String get performers_gender_intersex => 'Intersexual';

  @override
  String get performers_gender_non_binary => 'No binario';

  @override
  String get performers_circumcised => 'Circuncidado';

  @override
  String get performers_circumcised_cut => 'Circuncidado';

  @override
  String get performers_circumcised_uncut => 'No circuncidado';

  @override
  String get performers_play_count => 'Número de reproducciones';

  @override
  String get performers_field_disambiguation => 'Desambiguación';

  @override
  String get performers_field_birthdate => 'Fecha de nacimiento';

  @override
  String get performers_field_deathdate => 'Fecha de fallecimiento';

  @override
  String get performers_field_height_cm => 'Altura (cm)';

  @override
  String get performers_field_weight_kg => 'Peso (kg)';

  @override
  String get performers_field_measurements => 'Medidas';

  @override
  String get performers_field_fake_tits => 'Pecho(s) falso(s)';

  @override
  String get performers_field_penis_length => 'Longitud del pene';

  @override
  String get performers_field_ethnicity => 'Etnia';

  @override
  String get performers_field_country => 'País';

  @override
  String get performers_field_eye_color => 'Color de ojos';

  @override
  String get performers_field_hair_color => 'Color de pelo';

  @override
  String get performers_field_career_start => 'Inicio de carrera';

  @override
  String get performers_field_career_end => 'Fin de carrera';

  @override
  String get performers_field_tattoos => 'Tatuajes';

  @override
  String get performers_field_piercings => 'Perforaciones';

  @override
  String get performers_field_aliases => 'Alias';

  @override
  String get common_organized => 'Organizado';

  @override
  String get scenes_duplicated => 'Duplicado';

  @override
  String get random_studio => 'estudio aleatorio';

  @override
  String get random_gallery => 'galería aleatoria';

  @override
  String get random_tag => 'etiqueta aleatoria';

  @override
  String get random_scene => 'escena aleatoria';

  @override
  String get random_performer => 'intérprete aleatorio';

  @override
  String get filter_modifier => 'Modificador';

  @override
  String get filter_group_general => 'General';

  @override
  String get filter_group_performer => 'Intérprete';

  @override
  String get filter_group_library => 'Biblioteca';

  @override
  String get filter_group_metadata => 'Metadatos';

  @override
  String get filter_group_media_info => 'Info. de medios';

  @override
  String get filter_group_usage => 'Uso';

  @override
  String get filter_group_system => 'Sistema';

  @override
  String get filter_group_physical => 'Físico';

  @override
  String get common_aliases => 'Alias';

  @override
  String get common_description => 'Descripción';

  @override
  String get common_stash_id => 'ID de Stash';

  @override
  String get filter_ignore_auto_tag => 'Ignorar etiquetado automático';

  @override
  String get tags_field_sort_name => 'Nombre de ordenación';

  @override
  String get tags_field_parent_tags => 'Etiquetas superiores';

  @override
  String get tags_field_child_tags => 'Subetiquetas';

  @override
  String get tags_field_parent_count => 'Número de etiquetas superiores';

  @override
  String get tags_field_child_count => 'Número de subetiquetas';

  @override
  String get groups_field_containing_groups => 'Grupos contenedores';

  @override
  String get groups_field_sub_groups => 'Subgrupos';

  @override
  String get groups_field_containing_group_count =>
      'Número de grupos contenedores';

  @override
  String get groups_field_front_image => 'Imagen frontal';

  @override
  String get groups_field_back_image => 'Imagen posterior';

  @override
  String get filter_equals => 'Igual';

  @override
  String get filter_not_equals => 'No igual';

  @override
  String get filter_greater_than => 'Mayor que';

  @override
  String get filter_less_than => 'Menor que';

  @override
  String get filter_includes => 'Incluye';

  @override
  String get filter_excludes => 'Excluye';

  @override
  String get filter_includes_all => 'Incluye todo';

  @override
  String get filter_is_null => 'Es nulo';

  @override
  String get filter_not_null => 'No es nulo';

  @override
  String get filter_matches_regex => 'Coincide con expresiones regulares';

  @override
  String get filter_not_matches_regex => 'No coincide con la expresión regular';

  @override
  String get filter_between => 'Entre';

  @override
  String get filter_not_between => 'No entre';

  @override
  String get filter_value_secondary => 'Segundo valor';

  @override
  String get images_resolution_title => 'Resolución';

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
  String get images_orientation_title => 'Orientación';

  @override
  String get common_or => 'O';

  @override
  String get scrape_from_url => 'Raspar desde URL';

  @override
  String get scenes_phash_started => 'Generación de pHash iniciada';

  @override
  String scenes_phash_failed(Object error) {
    return 'Error al generar phash: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'Error al actualizar el estudio: $error';
  }

  @override
  String get settings_title => 'Ajustes';

  @override
  String get settings_customize => 'Personalizar StashFlow';

  @override
  String get settings_customize_subtitle =>
      'Ajusta la reproducción, apariencia, diseño y herramientas de soporte desde un solo lugar.';

  @override
  String get settings_core_section => 'Ajustes principales';

  @override
  String get settings_core_subtitle =>
      'Páginas de configuración más utilizadas';

  @override
  String get settings_server => 'Servidor';

  @override
  String get settings_server_subtitle => 'Configuración de conexión y API';

  @override
  String get settings_playback => 'Reproducción';

  @override
  String get settings_playback_subtitle =>
      'Comportamiento e interacciones del reproductor';

  @override
  String get settings_keyboard => 'Teclado';

  @override
  String get settings_keyboard_subtitle =>
      'Atajos y teclas de acceso rápido personalizables';

  @override
  String get settings_keyboard_title => 'Atajos de teclado';

  @override
  String get settings_keyboard_reset_defaults =>
      'Restablecer valores predeterminados';

  @override
  String get settings_keyboard_not_bound => 'No asignado';

  @override
  String get settings_keyboard_volume_up => 'Subir volumen';

  @override
  String get settings_keyboard_volume_down => 'Bajar volumen';

  @override
  String get settings_keyboard_toggle_mute => 'Alternar silencio';

  @override
  String get settings_keyboard_toggle_fullscreen =>
      'Alternar pantalla completa';

  @override
  String get settings_keyboard_next_scene => 'Siguiente escena';

  @override
  String get settings_keyboard_prev_scene => 'Escena anterior';

  @override
  String get settings_keyboard_increase_speed =>
      'Aumentar velocidad de reproducción';

  @override
  String get settings_keyboard_decrease_speed =>
      'Disminuir velocidad de reproducción';

  @override
  String get settings_keyboard_reset_speed =>
      'Restablecer velocidad de reproducción';

  @override
  String get settings_keyboard_close_player => 'Cerrar reproductor';

  @override
  String get settings_keyboard_next_image => 'Siguiente imagen';

  @override
  String get settings_keyboard_prev_image => 'Imagen anterior';

  @override
  String get settings_keyboard_go_back => 'Volver';

  @override
  String get settings_keyboard_play_pause_desc =>
      'Alternar entre reproducir y pausar video';

  @override
  String get settings_keyboard_seek_forward_5_desc =>
      'Saltar adelante 5 segundos';

  @override
  String get settings_keyboard_seek_backward_5_desc =>
      'Saltar atrás 5 segundos';

  @override
  String get settings_keyboard_seek_forward_10_desc =>
      'Saltar adelante 10 segundos';

  @override
  String get settings_keyboard_seek_backward_10_desc =>
      'Saltar atrás 10 segundos';

  @override
  String get settings_keyboard_global_section => 'Navegación global';

  @override
  String get settings_keyboard_video_section => 'Reproductor de vídeo';

  @override
  String get settings_keyboard_image_section => 'Visor de imágenes';

  @override
  String get settings_keyboard_next_tab => 'Siguiente pestaña';

  @override
  String get settings_keyboard_previous_tab => 'Pestaña anterior';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'Pestaña $number';
  }

  @override
  String get settings_keyboard_first_image => 'Primera imagen';

  @override
  String get settings_keyboard_last_image => 'Última imagen';

  @override
  String get settings_keyboard_close_image => 'Cerrar visor de imágenes';

  @override
  String get settings_keyboard_unbind => 'Desvincular acceso directo';

  @override
  String get settings_keyboard_reset_confirm_title =>
      '¿Restablecer los accesos directos del teclado?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'Todos los accesos directos personalizados se reemplazarán por los predeterminados.';

  @override
  String get settings_keyboard_reserved =>
      'Este acceso directo está reservado por el navegador o el sistema operativo.';

  @override
  String get settings_keyboard_tab_reserved =>
      'La tecla Tab está reservada para la navegación con el foco del teclado.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return 'Acceso directo movido de $action.';
  }

  @override
  String get settings_appearance => 'Apariencia';

  @override
  String get settings_appearance_subtitle => 'Tema y colores';

  @override
  String get settings_interface => 'Interfaz';

  @override
  String get settings_interface_subtitle =>
      'Valores predeterminados de navegación y diseño';

  @override
  String get settings_support => 'Soporte';

  @override
  String get settings_support_subtitle => 'Diagnósticos y acerca de';

  @override
  String get settings_develop => 'Desarrollo';

  @override
  String get settings_develop_subtitle =>
      'Herramientas avanzadas y anulaciones';

  @override
  String get settings_appearance_title => 'Ajustes de apariencia';

  @override
  String get settings_appearance_theme_mode => 'Modo de tema';

  @override
  String get settings_appearance_theme_mode_subtitle =>
      'Elige cómo la aplicación sigue los cambios de brillo';

  @override
  String get settings_appearance_theme_system => 'Sistema';

  @override
  String get settings_appearance_theme_light => 'Claro';

  @override
  String get settings_appearance_theme_dark => 'Oscuro';

  @override
  String get settings_appearance_primary_color => 'Color primario';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Elige un color base para la paleta Material 3';

  @override
  String get settings_appearance_advanced_theming => 'Tematización avanzada';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      'Optimizaciones para tipos de pantalla específicos';

  @override
  String get settings_appearance_true_black => 'Negro puro (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'Usa fondos negros puros en el modo oscuro para ahorrar batería en pantallas OLED';

  @override
  String get settings_appearance_custom_hex =>
      'Color hexadecimal personalizado';

  @override
  String get settings_appearance_color_hue => 'Tono';

  @override
  String get settings_appearance_color_saturation => 'Saturación';

  @override
  String get settings_appearance_color_brightness => 'Brillo';

  @override
  String get settings_appearance_custom_hex_helper =>
      'Introduce un código hex RGB de 6 dígitos o ARGB de 8 dígitos';

  @override
  String get settings_appearance_font_family => 'Fuente';

  @override
  String get settings_appearance_font_family_subtitle =>
      'Elige la familia tipográfica de la aplicación';

  @override
  String get settings_appearance_font_system => 'Predeterminada del sistema';

  @override
  String get settings_appearance_font_serif => 'Con serifa';

  @override
  String get settings_appearance_font_monospace => 'Monoespaciada';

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
      'Escala de interfaz de usuario global';

  @override
  String get settings_appearance_font_size_subtitle =>
      'Escalar la tipografía y el espaciado proporcionalmente';

  @override
  String get settings_interface_title => 'Ajustes de interfaz';

  @override
  String get settings_interface_language => 'Idioma';

  @override
  String get settings_interface_language_subtitle =>
      'Anular el idioma predeterminado del sistema';

  @override
  String get settings_interface_app_language => 'Idioma de la aplicación';

  @override
  String get settings_interface_navigation => 'Navegación';

  @override
  String get settings_interface_navigation_subtitle =>
      'Visibilidad de los atajos de navegación global';

  @override
  String get settings_interface_show_random =>
      'Mostrar botones de navegación aleatoria';

  @override
  String get settings_interface_show_random_subtitle =>
      'Habilitar o deshabilitar los botones flotantes de casino en las páginas de lista y detalles';

  @override
  String get settings_interface_auto_hide_app_bar =>
      'Ocultar la barra superior al desplazarse';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      'Se oculta al desplazarse hacia abajo y vuelve a aparecer al desplazarse hacia arriba.';

  @override
  String get settings_interface_show_scene_metadata_section =>
      'Mostrar la sección de metadatos de la escena';

  @override
  String get settings_interface_hide_scene_metadata =>
      'Ocultar los metadatos de la escena de forma predeterminada';

  @override
  String get settings_interface_show_scene_progress =>
      'Mostrar progreso de reproducción';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'Mostrar la posición de reproducción guardada debajo de las miniaturas de las escenas.';

  @override
  String get scene_playback_progress => 'Progreso de reproducción';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      'Mostrar los metadatos técnicos de la escena solo después de tocar Mostrar metadatos.';

  @override
  String get settings_interface_random_scene_filter =>
      'Respetar filtros activos para la escena aleatoria';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      'Cuando está activado, la navegación aleatoria de escenas usa los filtros actuales de escenas.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      'Orientación controlada por gravedad (páginas principales)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'Permite que las páginas principales roten usando el sensor del dispositivo. La reproducción de video en pantalla completa usa su propia configuración de orientación.';

  @override
  String get settings_interface_show_edit => 'Mostrar botón de editar';

  @override
  String get settings_interface_show_edit_subtitle =>
      'Habilitar o deshabilitar el botón de editar en la página de detalles de la escena';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'Usar video real de escena en el minirreproductor';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      'Muestra la superficie de video en vivo en lugar de la captura de la escena cuando la reproducción está activa.';

  @override
  String get details_show_metadata => 'Mostrar metadatos';

  @override
  String get settings_interface_entity_image_filtering =>
      'Filtrado de imágenes de entidad';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'Elige si las páginas de imágenes de entidad coinciden con los metadatos de imagen o las galerías relacionadas.';

  @override
  String get settings_interface_entity_image_filtering_direct =>
      'Entidad directa';

  @override
  String get settings_interface_entity_image_filtering_galleries =>
      'Galerías relacionadas';

  @override
  String get settings_interface_customize_tabs => 'Personalizar pestañas';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'Reordenar u ocultar elementos del menú de navegación';

  @override
  String get settings_interface_detail_strips =>
      'Organizar páginas de detalles';

  @override
  String get settings_interface_detail_strips_subtitle =>
      'Reordena las filas horizontales de cada página de detalles';

  @override
  String get settings_interface_scenes_layout => 'Diseño de escenas';

  @override
  String get settings_interface_scenes_layout_subtitle =>
      'Modo de navegación predeterminado para escenas';

  @override
  String get settings_interface_galleries_layout => 'Diseño de galerías';

  @override
  String get settings_interface_galleries_layout_subtitle =>
      'Modo de navegación predeterminado para galerías';

  @override
  String get settings_interface_max_performer_avatars =>
      'Máximo de avatares de intérpretes';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'Número máximo de avatares de intérpretes a mostrar en la tarjeta de escena.';

  @override
  String get settings_interface_show_performer_avatars =>
      'Mostrar avatares de intérpretes';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'Mostrar iconos de intérpretes en las tarjetas de escena en todas las plataformas.';

  @override
  String get settings_interface_performer_avatar_size =>
      'Tamaño del avatar del intérprete';

  @override
  String get settings_interface_layout_default => 'Diseño predeterminado';

  @override
  String get settings_interface_layout_default_desc =>
      'Elige el diseño predeterminado para la página';

  @override
  String get settings_interface_layout_grid => 'Cuadrícula';

  @override
  String get settings_interface_layout_tiktok => 'Desplazamiento infinito';

  @override
  String get settings_interface_scene_details_layout =>
      'Diseño de los detalles de escena';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      'Diseño de las páginas de escena cuando hay espacio para dos columnas. El botón de modo cine del reproductor también lo cambia.';

  @override
  String get settings_interface_scene_details_two_columns => 'Dos columnas';

  @override
  String get scene_view_mode_prompt_title => 'Elige la vista de escenas';

  @override
  String get scene_view_mode_prompt_grid_desc =>
      'Escenas en una cuadrícula de dos columnas.';

  @override
  String get scene_view_mode_prompt_feed_desc =>
      'Una escena cada vez en un feed infinito que se desliza.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'Puedes cambiarlo más tarde en Ajustes › Ajustes de interfaz.';

  @override
  String get onboarding_got_it => 'Entendido';

  @override
  String get onboarding_gallery_images_title => 'Explorar imágenes';

  @override
  String get onboarding_gallery_images_button =>
      'Usa el botón de imagen de la barra de acciones en la parte inferior de Galerías para ver todas las imágenes en una sola lista.';

  @override
  String get onboarding_gallery_images_button_tv =>
      'Selecciona el botón de imagen de la barra de herramientas en la parte superior de Galerías para ver todas las imágenes en una sola lista.';

  @override
  String get onboarding_gallery_images_details =>
      'Las páginas de intérpretes, estudios y etiquetas también muestran una fila con sus imágenes. Elige «Ver todo» para ver el resto.';

  @override
  String get onboarding_gallery_images_tabs =>
      '¿Prefieres imágenes en lugar de galerías? Muestra la pestaña Imágenes en Ajustes › Interfaz › Personalizar pestañas.';

  @override
  String get onboarding_grid_title => 'Explorar escenas';

  @override
  String get onboarding_grid_long_press =>
      'Mantén pulsada una tarjeta de escena para ver sus detalles y acciones.';

  @override
  String get onboarding_feed_title => 'Usar el feed';

  @override
  String get onboarding_feed_long_press =>
      'Mantén pulsado el vídeo para avanzar rápido. Desliza hacia arriba sin soltar para ir aún más rápido.';

  @override
  String get onboarding_feed_title_tap =>
      'Toca el título para ocultar los controles. Toca el vídeo para volver a mostrarlos.';

  @override
  String get onboarding_feed_chevron =>
      'Toca la flecha hacia arriba para ver más acciones.';

  @override
  String get onboarding_details_title => 'Ver una escena';

  @override
  String get onboarding_details_swipe_title =>
      'Desliza el título a la izquierda o a la derecha para ir a la escena anterior o siguiente.';

  @override
  String get onboarding_image_title => 'Elige la dirección de deslizamiento';

  @override
  String get settings_develop_reset_onboarding =>
      'Restablecer consejos iniciales';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      'Volver a mostrar los consejos y opciones de un solo uso.';

  @override
  String get settings_develop_reset_onboarding_done =>
      'Los consejos iniciales se mostrarán de nuevo.';

  @override
  String get settings_interface_grid_columns => 'Columnas de la cuadrícula';

  @override
  String get settings_interface_image_viewer => 'Visor de imágenes';

  @override
  String get settings_interface_image_viewer_subtitle =>
      'Configurar el comportamiento de navegación de imágenes a pantalla completa';

  @override
  String get settings_interface_swipe_direction =>
      'Dirección de deslizamiento a pantalla completa';

  @override
  String get settings_interface_swipe_direction_desc =>
      'Elige cómo avanzan las imágenes en el modo de pantalla completa';

  @override
  String get settings_interface_swipe_vertical => 'Vertical';

  @override
  String get settings_interface_swipe_horizontal => 'Horizontal';

  @override
  String get settings_interface_waterfall_columns =>
      'Columnas de cuadrícula en cascada';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'Valores predeterminados de medios y galerías para actores';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'Valores predeterminados de medios y galerías para estudios';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'Valores predeterminados de medios y galerías para etiquetas';

  @override
  String get settings_server_title => 'Ajustes del servidor';

  @override
  String get settings_server_status => 'Estado de la conexión';

  @override
  String get settings_server_status_subtitle =>
      'Conectividad en vivo con el servidor configurado';

  @override
  String get settings_server_details => 'Detalles del servidor';

  @override
  String get settings_server_details_subtitle =>
      'Configurar el endpoint y el método de autenticación';

  @override
  String get settings_server_url => 'URL de Stash';

  @override
  String get settings_server_url_helper =>
      'Introduce la URL de tu servidor Stash. Si está configurado con una ruta personalizada, inclúyela aquí.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'Error de inicio de sesión';

  @override
  String get settings_server_auth_method => 'Método de autenticación';

  @override
  String get settings_server_allow_self_signed =>
      'Permitir certificados HTTPS autofirmados';

  @override
  String get settings_server_auth_apikey => 'Clave API';

  @override
  String get settings_server_auth_password => 'Usuario y contraseña';

  @override
  String get settings_server_auth_password_desc =>
      'Recomendado: usa tu nombre de usuario y contraseña de Stash.';

  @override
  String get settings_server_auth_apikey_desc =>
      'Usa la clave API para la autenticación de token estático.';

  @override
  String get settings_server_username => 'Nombre de usuario';

  @override
  String get settings_server_password => 'Contraseña';

  @override
  String get settings_server_login_test => 'Iniciar sesión y probar';

  @override
  String get settings_server_test => 'Probar conexión';

  @override
  String get settings_server_logout => 'Cerrar sesión';

  @override
  String get settings_server_clear => 'Borrar ajustes';

  @override
  String settings_server_connected(String version) {
    return 'Conectado (Stash $version)';
  }

  @override
  String get settings_server_checking => 'Comprobando conexión...';

  @override
  String settings_server_failed(String error) {
    return 'Fallo: $error';
  }

  @override
  String get settings_server_invalid_url => 'URL del servidor no válida';

  @override
  String get settings_server_resolve_error =>
      'No se pudo resolver la URL del servidor. Comprueba el host, el puerto y las credenciales.';

  @override
  String get settings_server_logout_confirm =>
      'Sesión cerrada y cookies borradas.';

  @override
  String get settings_server_profile_add => 'Añadir perfil';

  @override
  String get settings_server_profile_edit => 'Editar perfil';

  @override
  String get settings_server_profile_name => 'Nombre del perfil';

  @override
  String get settings_server_profile_delete => 'Eliminar perfil';

  @override
  String get settings_server_profile_delete_confirm =>
      '¿Estás seguro de que quieres eliminar este perfil? Esta acción no se puede deshacer.';

  @override
  String get settings_server_profile_active => 'Activo';

  @override
  String get settings_server_timeout => 'Tiempo de espera de solicitudes';

  @override
  String get settings_server_timeout_subtitle =>
      'Cuánto se espera la respuesta del servidor. Auméntalo si las páginas no cargan con un servidor lento.';

  @override
  String get settings_server_redirect_check =>
      'Comprobar redirecciones de vídeo';

  @override
  String get settings_server_redirect_check_subtitle =>
      'Antes de abrir un vídeo, comprueba si su dirección lleva a otro sitio para no enviar allí tus credenciales. Desactívalo para que los vídeos empiecen antes, pero solo si confías en las redirecciones de tu servidor.';

  @override
  String get settings_server_profile_empty =>
      'No hay perfiles de servidor configurados';

  @override
  String get settings_server_profiles => 'Perfiles de servidor';

  @override
  String get settings_server_profiles_subtitle =>
      'Gestionar múltiples conexiones de servidor Stash';

  @override
  String get settings_server_auth_status_logging_in =>
      'Estado de autenticación: iniciando sesión...';

  @override
  String get settings_server_auth_status_logged_in =>
      'Estado de autenticación: sesión iniciada';

  @override
  String get settings_server_auth_status_logged_out =>
      'Estado de autenticación: sesión cerrada';

  @override
  String get settings_playback_title => 'Ajustes de reproducción';

  @override
  String get settings_playback_behavior => 'Comportamiento de reproducción';

  @override
  String get settings_playback_behavior_subtitle =>
      'Manejo predeterminado de la reproducción y el segundo plano';

  @override
  String get settings_playback_feed_random =>
      'Iniciar Feed desde posición aleatoria';

  @override
  String get settings_playback_feed_random_subtitle =>
      'Al reproducir escenas en modo Feed, iniciar desde una posición aleatoria entre el 0% y el 90% de la duración del video';

  @override
  String get settings_playback_resume_position =>
      'Reanudar desde la última posición de juego';

  @override
  String get settings_playback_resume_position_subtitle =>
      'Al abrir un vídeo, se reanuda automáticamente desde donde lo dejaste.';

  @override
  String get settings_playback_controls_auto_hide =>
      'Tiempo para ocultar los controles';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      'Cuánto tiempo permanecen visibles los controles durante la reproducción.';

  @override
  String get settings_playback_timeout => 'Tiempo de espera del vídeo';

  @override
  String get settings_playback_timeout_subtitle =>
      'Cuánto se espera a que el servidor envíe datos de vídeo. Auméntalo si los vídeos no se inician con un servidor lento. Se aplica al siguiente vídeo que se abra.';

  @override
  String get settings_playback_swipe_seek =>
      'Sensibilidad de avance al deslizar';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      'Cuánto avanza o retrocede el vídeo al deslizar o arrastrar sobre él. Los valores más altos saltan más lejos.';

  @override
  String get settings_playback_end_behavior =>
      'Comportamiento al finalizar la reproducción';

  @override
  String get settings_playback_end_behavior_subtitle =>
      'Qué hacer cuando finaliza la reproducción actual';

  @override
  String get settings_playback_end_behavior_stop => 'Detener';

  @override
  String get settings_playback_end_behavior_loop => 'Bucle de escena actual';

  @override
  String get settings_playback_end_behavior_next =>
      'Reproducir la siguiente escena';

  @override
  String get settings_playback_autoplay =>
      'Reproducción automática de la siguiente escena';

  @override
  String get settings_playback_autoplay_subtitle =>
      'Reproducir automáticamente la siguiente escena cuando finalice la reproducción actual';

  @override
  String get settings_playback_background => 'Reproducción en segundo plano';

  @override
  String get settings_playback_background_subtitle =>
      'Mantener el audio del video reproduciéndose cuando la aplicación está en segundo plano';

  @override
  String get settings_playback_audio_focus =>
      'Pausar cuando otras apps reproduzcan contenido';

  @override
  String get settings_playback_audio_focus_subtitle =>
      'Pausa StashFlow cuando otra app tome el foco de audio. Desactívalo para permitir la reproducción simultánea.';

  @override
  String get settings_playback_system_controls =>
      'Controles multimedia del sistema';

  @override
  String get settings_playback_system_controls_subtitle =>
      'Muestra la reproducción en el panel de notificaciones y la pantalla de bloqueo, y acepta los botones de los auriculares. Si lo desactivas, Android puede detener la reproducción en segundo plano.';

  @override
  String get settings_playback_auto_pip => 'Imagen en imagen al salir';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'Si sales de StashFlow mientras se reproduce una escena, sigue viéndola en una ventana de imagen en imagen. Al volver, se restaura la página en la que estabas.';

  @override
  String get settings_playback_subtitles => 'Ajustes de subtítulos';

  @override
  String get settings_playback_subtitles_subtitle =>
      'Carga automática y apariencia';

  @override
  String get settings_playback_subtitle_lang =>
      'Idioma de subtítulos predeterminado';

  @override
  String get player_stream_resolution => 'Resolución';

  @override
  String get player_stream_original => 'Original';

  @override
  String get player_stream_source => 'Fuente de transmisión';

  @override
  String get player_stream_direct => 'Directa';

  @override
  String get settings_playback_stream_source =>
      'Fuente de transmisión predeterminada';

  @override
  String get settings_playback_stream_source_subtitle =>
      'Se usa al iniciar la reproducción; si no, Directa';

  @override
  String get settings_playback_stream_resolution => 'Resolución predeterminada';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'Para fuentes transcodificadas; si no está disponible, se usa la siguiente inferior';

  @override
  String get settings_playback_subtitle_lang_subtitle =>
      'Carga automática si está disponible';

  @override
  String get settings_playback_subtitle_size =>
      'Tamaño de fuente de los subtítulos';

  @override
  String get settings_playback_subtitle_pos =>
      'Posición vertical de los subtítulos';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '$percent% desde abajo';
  }

  @override
  String get settings_playback_subtitle_align =>
      'Alineación del texto de los subtítulos';

  @override
  String get settings_playback_subtitle_align_subtitle =>
      'Alineación para subtítulos de varias líneas';

  @override
  String get settings_playback_seek_double_tap =>
      'Doble toque izquierda/derecha para buscar 10s';

  @override
  String get settings_playback_seek_drag =>
      'Arrastra la línea de tiempo para buscar';

  @override
  String get settings_playback_gravity_orientation =>
      'Orientación controlada por la gravedad';

  @override
  String get settings_playback_open_fullscreen =>
      'Abrir escenas en pantalla completa';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      'Abrir las escenas seleccionadas y aleatorias en pantalla completa. Anterior y siguiente mantienen la vista actual.';

  @override
  String get settings_playback_controls_layout => 'Controles del reproductor';

  @override
  String get settings_playback_controls_layout_subtitle =>
      'Elige qué botones del reproductor se muestran, su orden y su posición';

  @override
  String get settings_playback_controls_inline => 'Integrado';

  @override
  String get settings_playback_controls_fullscreen => 'Pantalla completa';

  @override
  String get settings_playback_controls_bottom => 'Fila inferior';

  @override
  String get settings_playback_controls_top_right => 'Arriba a la derecha';

  @override
  String get player_control_playlist => 'Lista de reproducción';

  @override
  String get player_control_theater => 'Modo cine';

  @override
  String get scene_details_pull_fullscreen => 'Desliza para pantalla completa';

  @override
  String get scene_details_release_fullscreen =>
      'Suelta para pantalla completa';

  @override
  String get player_control_volume => 'Volumen';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'Permitir rotar entre orientaciones coincidentes usando el sensor del dispositivo (p. ej., girar el paisaje izquierda/derecha).';

  @override
  String get settings_playback_subtitle_lang_none_disabled =>
      'Ninguno (Desactivado)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one =>
      'Automático (si solo hay uno)';

  @override
  String get settings_playback_subtitle_lang_english => 'Inglés';

  @override
  String get settings_playback_subtitle_lang_chinese => 'Chino';

  @override
  String get settings_playback_subtitle_lang_german => 'Alemán';

  @override
  String get settings_playback_subtitle_lang_french => 'Francés';

  @override
  String get settings_playback_subtitle_lang_spanish => 'Español';

  @override
  String get settings_playback_subtitle_lang_italian => 'Italiano';

  @override
  String get settings_playback_subtitle_lang_japanese => 'Japonés';

  @override
  String get settings_playback_subtitle_lang_korean => 'Coreano';

  @override
  String get settings_playback_subtitle_align_left => 'Izquierda';

  @override
  String get settings_playback_subtitle_align_center => 'Centro';

  @override
  String get settings_playback_subtitle_align_right => 'Derecha';

  @override
  String get settings_support_title => 'Soporte';

  @override
  String get settings_support_diagnostics =>
      'Diagnósticos e información del proyecto';

  @override
  String get settings_support_diagnostics_subtitle =>
      'Abre los registros de ejecución o ve al repositorio cuando necesites ayuda.';

  @override
  String get settings_support_update_available => 'Actualización disponible';

  @override
  String get settings_support_update_available_subtitle =>
      'Hay una versión más reciente disponible en GitHub';

  @override
  String settings_support_update_to(String version) {
    return 'Actualizar a $version';
  }

  @override
  String get settings_support_update_to_subtitle =>
      'Nuevas características y mejoras te esperan.';

  @override
  String get settings_support_update_channel => 'Canal de actualizaciones';

  @override
  String get settings_support_update_channel_subtitle =>
      'Qué versiones sigue la comprobación de actualizaciones integrada';

  @override
  String get settings_support_update_channel_stable => 'Estable';

  @override
  String get settings_support_update_channel_nightly => 'Nightly';

  @override
  String get settings_develop_force_update_dialog =>
      'Mostrar siempre el diálogo de actualización al iniciar';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      'Mostrar el diálogo de actualización en cada inicio, aunque la app esté al día';

  @override
  String get settings_support_about => 'Acerca de';

  @override
  String get settings_support_about_subtitle =>
      'Información del proyecto y de las fuentes';

  @override
  String get settings_support_version => 'Versión';

  @override
  String get settings_support_version_loading =>
      'Cargando información de la versión...';

  @override
  String get settings_support_version_unavailable =>
      'Información de la versión no disponible';

  @override
  String get settings_support_github => 'Repositorio de GitHub';

  @override
  String get settings_support_github_subtitle =>
      'Ver el código fuente e informar de problemas';

  @override
  String get settings_support_github_error =>
      'No se pudo abrir el enlace de GitHub';

  @override
  String get settings_support_issues => 'Informar un problema';

  @override
  String get settings_support_issues_subtitle =>
      'Ayude a mejorar StashFlow informando errores';

  @override
  String get settings_develop_title => 'Desarrollo';

  @override
  String get settings_develop_enable_logging =>
      'Activar registro de depuración';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'Registrar registros de la aplicación para solucionar problemas';

  @override
  String get settings_develop_save_error_logs =>
      'Guardar el registro automáticamente ante errores del servidor';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      'Guarda el registro previo a cada error en el almacenamiento seguro y conserva los 20 más recientes. Requiere el registro de depuración.';

  @override
  String get settings_develop_clear_error_logs =>
      'Borrar registros de errores del servidor guardados';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      'Elimina todos los registros guardados del almacenamiento seguro.';

  @override
  String get settings_develop_clear_error_logs_done =>
      'Registros guardados borrados.';

  @override
  String get settings_develop_clear_error_logs_failed =>
      'No se pudieron borrar los registros guardados.';

  @override
  String get settings_develop_error_log_lines =>
      'Líneas que guardar antes del error';

  @override
  String get settings_develop_saved_error_logs =>
      'Registros de errores del servidor guardados';

  @override
  String get settings_develop_no_saved_error_logs =>
      'No hay registros de errores del servidor guardados.';

  @override
  String get settings_develop_saved_error_logs_failed =>
      'No se pudieron leer los registros guardados.';

  @override
  String get settings_develop_diagnostics => 'Herramientas de diagnóstico';

  @override
  String get settings_develop_diagnostics_subtitle =>
      'Solución de problemas y rendimiento';

  @override
  String get settings_develop_video_debug =>
      'Mostrar información de depuración de video';

  @override
  String get settings_develop_video_debug_subtitle =>
      'Muestra detalles técnicos de reproducción como una superposición en el reproductor de video.';

  @override
  String get settings_develop_log_viewer => 'Visor de registros de depuración';

  @override
  String get settings_develop_log_viewer_subtitle =>
      'Abre una vista en vivo de los registros de la aplicación.';

  @override
  String get settings_develop_logs_copied =>
      'Registros copiados al portapapeles';

  @override
  String get settings_develop_no_logs =>
      'No hay registros todavía. Interactúa con la app para capturar registros.';

  @override
  String get settings_server_auth_basic => 'Autenticación básica';

  @override
  String get settings_server_auth_bearer => 'Token de portador';

  @override
  String get settings_server_auth_basic_desc =>
      'Envía el encabezado \'Authorization: Basic <base64(user:pass)>\'.';

  @override
  String get settings_server_auth_bearer_desc =>
      'Envía el encabezado \'Authorization: Bearer <token>\'.';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_resolution => 'Resolución';

  @override
  String get common_orientation => 'Orientación';

  @override
  String get common_landscape => 'Horizontal';

  @override
  String get common_portrait => 'Vertical';

  @override
  String get common_square => 'Cuadrado';

  @override
  String get performers_filter_saved =>
      'Preferencias de filtro guardadas como predeterminadas';

  @override
  String get images_title => 'Imágenes';

  @override
  String get images_filter_title => 'Filtrar imágenes';

  @override
  String get images_filter_saved =>
      'Preferencias de filtro guardadas como predeterminadas';

  @override
  String get images_sort_title => 'Ordenar imágenes';

  @override
  String get images_sort_saved =>
      'Preferencias de orden guardadas como predeterminadas';

  @override
  String get image_rating_updated => 'Clasificación de la imagen actualizada.';

  @override
  String get gallery_rating_updated =>
      'Clasificación de la galería actualizada.';

  @override
  String get common_image => 'Imagen';

  @override
  String get common_gallery => 'Galería';

  @override
  String get images_gallery_rating_unavailable =>
      'La clasificación de la galería solo está disponible cuando se navega en una galería.';

  @override
  String images_rating(String rating) {
    return 'Clasificación: $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'Filtrado por galería';

  @override
  String get images_slideshow_need_two =>
      'Se necesitan al menos 2 imágenes para la presentación.';

  @override
  String get images_slideshow_start_title => 'Iniciar presentación';

  @override
  String images_slideshow_interval(num seconds) {
    return 'Intervalo: ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'Transición: ${ms}ms';
  }

  @override
  String get common_forward => 'Adelante';

  @override
  String get common_backward => 'Atrás';

  @override
  String get images_slideshow_loop_title => 'Repetir presentación';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_start => 'Iniciar';

  @override
  String get common_done => 'Hecho';

  @override
  String get settings_keybind_assign_shortcut => 'Asignar acceso directo';

  @override
  String get settings_keybind_press_any =>
      'Presiona cualquier combinación de teclas...';

  @override
  String get scenes_select_tags => 'Seleccionar etiquetas';

  @override
  String get scenes_no_scrapers => 'No hay scrapers disponibles';

  @override
  String get scenes_select_scraper => 'Seleccionar scraper';

  @override
  String get scenes_no_results_found => 'No se encontraron resultados';

  @override
  String get scenes_select_result => 'Seleccionar resultado';

  @override
  String scenes_scrape_failed(String error) {
    return 'Error de extracción: $error';
  }

  @override
  String get scenes_updated_successfully => 'Escena actualizada con éxito';

  @override
  String scenes_update_failed(String error) {
    return 'Error al actualizar la escena: $error';
  }

  @override
  String get scenes_edit_title => 'Editar escena';

  @override
  String get scenes_field_studio => 'Estudio';

  @override
  String get scenes_field_tags => 'Etiquetas';

  @override
  String get scenes_field_urls => 'Enlaces';

  @override
  String get scenes_edit_performer => 'Editar intérprete';

  @override
  String get scenes_edit_studio => 'Editar estudio';

  @override
  String get common_no_title => 'Sin título';

  @override
  String get scenes_select_studio => 'Seleccionar estudio';

  @override
  String get scenes_select_performers => 'Seleccionar intérpretes';

  @override
  String get scenes_unmatched_scraped_tags =>
      'Etiquetas obtenidas sin emparejar';

  @override
  String get scenes_unmatched_scraped_performers =>
      'Actores obtenidos sin emparejar';

  @override
  String get scenes_no_matching_performer_found =>
      'No se encontró un intérprete coincidente en la biblioteca';

  @override
  String get common_unknown => 'Desconocido';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'ID del estudio: $id';
  }

  @override
  String get tags_search_placeholder => 'Buscar etiquetas...';

  @override
  String get scenes_duration_short => '< 5 min.';

  @override
  String get scenes_duration_medium => '5-20 min.';

  @override
  String get scenes_duration_long => '> 20 min.';

  @override
  String get details_scene_fingerprint_query =>
      'Consulta de huella de la escena';

  @override
  String get scenes_available_scrapers => 'Scrapers disponibles';

  @override
  String get scrape_results_existing => 'Existente';

  @override
  String get scrape_results_scraped => 'Extraído';

  @override
  String get stats_refresh_statistics => 'Actualizar estadísticas';

  @override
  String get stats_library_stats => 'Estadísticas de la biblioteca';

  @override
  String get stats_stash_glance => 'Tu alijo de un vistazo';

  @override
  String get stats_content => 'Contenido';

  @override
  String get stats_organization => 'Organización';

  @override
  String get stats_activity => 'Actividad';

  @override
  String get stats_scenes => 'Escenas';

  @override
  String get stats_galleries => 'Galerías';

  @override
  String get stats_performers => 'Artistas';

  @override
  String get stats_studios => 'Estudios';

  @override
  String get stats_groups => 'Grupos';

  @override
  String get stats_tags => 'Etiquetas';

  @override
  String get stats_total_plays => 'Total de jugadas';

  @override
  String stats_unique_items(int count) {
    return '$count elementos únicos';
  }

  @override
  String get stats_total_o_count => 'Total O-Recuento';

  @override
  String get cast_airplay_pairing => 'Emparejamiento AirPlay';

  @override
  String get cast_enter_pin =>
      'Ingrese el PIN de 4 dígitos que se muestra en su televisor';

  @override
  String get cast_pair => 'Par';

  @override
  String cast_connecting_to(String deviceName) {
    return 'Conectando con $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return 'Transmitiendo a $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'Emparejamiento fallido: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'No se pudo transmitir: $error';
  }

  @override
  String get cast_searching => 'Buscando dispositivos...';

  @override
  String get cast_cast_to_device => 'Transmitir al dispositivo';

  @override
  String get settings_storage_images => 'Imágenes';

  @override
  String get settings_storage_videos => 'Vídeos';

  @override
  String get settings_storage_database => 'Base de datos';

  @override
  String get settings_storage_clearing_image => 'Borrando caché de imágenes...';

  @override
  String get settings_storage_clearing_video => 'Borrando caché de vídeo...';

  @override
  String get settings_storage_clearing_database =>
      'Borrando el caché de la base de datos...';

  @override
  String get settings_storage_cleared_image => 'Caché de imagen borrado';

  @override
  String get settings_storage_cleared_video => 'Caché de vídeo borrada';

  @override
  String get settings_storage_cleared_database =>
      'Caché de base de datos borrado';

  @override
  String get settings_storage_clear => 'Claro';

  @override
  String get settings_storage_error_loading => 'Error al cargar tamaños';

  @override
  String settings_storage_mb(num value) {
    return '$value MB';
  }

  @override
  String settings_storage_gb(num value) {
    return '$value GB';
  }

  @override
  String get settings_storage_100_mb => '100 megas';

  @override
  String get settings_storage_500_mb => '500 megas';

  @override
  String get settings_storage_1_gb => '1GB';

  @override
  String get settings_storage_2_gb => '2GB';

  @override
  String get settings_storage_unlimited => 'Ilimitado';

  @override
  String get settings_storage_limits => 'Límites';

  @override
  String get settings_storage_limits_subtitle =>
      'Establecer tamaños máximos de caché';

  @override
  String get settings_storage_max_image_cache => 'Caché de imagen máxima (MB)';

  @override
  String get settings_storage_max_video_cache => 'Caché de vídeo máxima (MB)';

  @override
  String get settings_storage => 'Almacenamiento y caché';

  @override
  String get settings_storage_usage => 'Uso de almacenamiento';

  @override
  String get settings_storage_usage_subtitle => 'Espacio usado por la caché';

  @override
  String get settings_storage_subtitle =>
      'Administrar cachés locales y límites de almacenamiento';

  @override
  String get performers_field_name => 'Nombre';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => 'Detalles';

  @override
  String get performers_field_birth_year => 'Año de nacimiento';

  @override
  String get performers_field_age => 'Edad';

  @override
  String get performers_field_death_year => 'Año de fallecimiento';

  @override
  String get performers_field_scene_count => 'Número de escenas';

  @override
  String get performers_field_image_count => 'Número de imágenes';

  @override
  String get performers_field_gallery_count => 'Número de galerías';

  @override
  String get performers_field_play_count => 'Número de reproducciones';

  @override
  String get performers_field_o_counter => 'Contador O';

  @override
  String get performers_field_tag_count => 'Número de etiquetas';

  @override
  String get performers_field_created_at => 'Creado el';

  @override
  String get performers_field_updated_at => 'Actualizado el';

  @override
  String get galleries_field_title => 'Título';

  @override
  String get galleries_field_details => 'Detalles';

  @override
  String get galleries_field_date => 'Fecha';

  @override
  String get galleries_field_performer_age => 'Edad del artista';

  @override
  String get galleries_field_performer_count => 'Número de artistas';

  @override
  String get galleries_field_tag_count => 'Número de etiquetas';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'Ruta';

  @override
  String get galleries_field_checksum => 'Suma de comprobación';

  @override
  String get galleries_field_image_count => 'Número de imágenes';

  @override
  String get galleries_field_file_count => 'Número de archivos';

  @override
  String get galleries_field_created_at => 'Creado el';

  @override
  String get galleries_field_updated_at => 'Actualizado el';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'Título';

  @override
  String get images_field_details => 'Detalles';

  @override
  String get images_field_path => 'Ruta';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'Número de archivos';

  @override
  String get images_field_o_counter => 'Contador O';

  @override
  String get studios_field_name => 'Nombre';

  @override
  String get studios_field_details => 'Detalles';

  @override
  String get studios_field_aliases => 'Alias';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'Número de etiquetas';

  @override
  String get studios_field_scene_count => 'Número de escenas';

  @override
  String get studios_field_image_count => 'Número de imágenes';

  @override
  String get studios_field_gallery_count => 'Número de galerías';

  @override
  String get studios_field_sub_studio_count => 'Número de sub-estudios';

  @override
  String get studios_field_created_at => 'Creado el';

  @override
  String get studios_field_updated_at => 'Actualizado el';

  @override
  String get scenes_field_performer_age => 'Edad del artista';

  @override
  String get scenes_field_performer_count => 'Número de artistas';

  @override
  String get scenes_field_tag_count => 'Número de etiquetas';

  @override
  String get scenes_field_code => 'Código';

  @override
  String get scenes_field_details => 'Detalles';

  @override
  String get scenes_field_director => 'Director';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => 'Fecha';

  @override
  String get scenes_field_path => 'Ruta';

  @override
  String get scenes_field_captions => 'Subtítulos';

  @override
  String get scenes_field_duration => 'Duración (segundos)';

  @override
  String get scenes_field_bitrate => 'Tasa de bits';

  @override
  String get scenes_field_video_codec => 'Códec de vídeo';

  @override
  String get scenes_field_audio_codec => 'Códec de audio';

  @override
  String get scenes_field_framerate => 'Frecuencia de cuadros';

  @override
  String get scenes_field_file_count => 'Número de archivos';

  @override
  String get scenes_field_play_count => 'Número de reproducciones';

  @override
  String get scenes_field_play_duration => 'Duración de reproducción';

  @override
  String get scenes_field_o_counter => 'Contador O';

  @override
  String get scenes_field_last_played_at => 'Última reproducción';

  @override
  String get scenes_field_resume_time => 'Tiempo de reanudación';

  @override
  String get scenes_field_interactive_speed => 'Velocidad interactiva';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Recuento de IDs de Stash';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'Suma de comprobación';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => 'Creado el';

  @override
  String get scenes_field_updated_at => 'Actualizado el';

  @override
  String get cast_stopped_resuming_locally =>
      'Transmisión detenida, reanudando localmente';

  @override
  String get cast_stop_casting => 'Detener transmisión';

  @override
  String get cast_cast => 'Transmitir';

  @override
  String get common_add => 'Añadir';

  @override
  String get common_remove => 'Eliminar';

  @override
  String get common_clear => 'Limpiar';

  @override
  String get common_download => 'Descargar';

  @override
  String get common_star => 'Estrella';

  @override
  String get settings_interface_card_title_font_size =>
      'Tamaño de fuente del título de la tarjeta';

  @override
  String get common_hint_date => 'AAAA-MM-DD';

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
  String get saving_video => 'Guardando en galería...';

  @override
  String get saved_to_album => 'Guardado en álbum de StashFlow';

  @override
  String gallery_error(String message) {
    return 'Error de galería: $message';
  }

  @override
  String failed_to_save(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String get saving_image => 'Guardando imagen...';

  @override
  String common_select(String label) {
    return 'Seleccionar $label';
  }

  @override
  String common_saved_to(String path) {
    return 'Guardado en $path';
  }

  @override
  String get recent_searches => 'Búsquedas recientes';

  @override
  String get initializing_player => 'Inicializando reproductor...';

  @override
  String get sort_scenes => 'Ordenar escenas';

  @override
  String get failed_to_load_tap_to_retry =>
      'Error al cargar. Toca para reintentar.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      '¿Te gustaría visitar la página de lanzamiento para descargarlo?';

  @override
  String get to_get_started_configure_stash_server =>
      'Para comenzar, debes configurar los detalles de conexión de tu servidor Stash.';

  @override
  String get loading => 'Cargando';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => 'Filtros de artistas';

  @override
  String get update_download_install_prompt =>
      'Descárgala e instálala ahora, o abre la página de lanzamiento para ver los detalles.';

  @override
  String get update_download_and_install => 'Descargar e instalar';

  @override
  String get update_downloading => 'Descargando actualización…';

  @override
  String update_downloading_progress(int percent) {
    return 'Descargando actualización… $percent %';
  }

  @override
  String get update_ready_to_install =>
      'La actualización está lista para instalarse.';

  @override
  String get update_install => 'Instalar';

  @override
  String get update_install_permission_required =>
      'Permite que StashFlow instale aplicaciones desconocidas y vuelve aquí para continuar.';

  @override
  String get update_download_failed =>
      'No se pudo descargar la actualización. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get update_install_failed =>
      'No se pudo abrir el instalador del sistema.';

  @override
  String update_available(String version) {
    return 'Una nueva versión de StashFlow ($version) está disponible.';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'Error al actualizar favorito: $error';
  }

  @override
  String get scene_info_id => 'ID de escena';

  @override
  String get scene_info_original_file_path => 'Ruta del archivo original';

  @override
  String get scene_info_resume_time => 'Tiempo de reanudación';

  @override
  String get scene_info_play_duration => 'Duración del juego';

  @override
  String get scene_info_urls => 'URL';

  @override
  String get scene_info_resolution => 'Resolución';

  @override
  String get scene_info_bitrate => 'tasa de bits';

  @override
  String get scene_info_frame_rate => 'Velocidad de fotogramas';

  @override
  String get scene_info_format => 'Formato';

  @override
  String get scene_info_video_codec => 'Códec de vídeo';

  @override
  String get scene_info_audio_codec => 'Códec de audio';

  @override
  String get scene_info_stream => 'Arroyo';

  @override
  String get scene_info_preview => 'Avance';

  @override
  String get scene_info_preview_unavailable => 'Video de avance no disponible';

  @override
  String get scene_info_screenshot => 'Captura de pantalla';

  @override
  String get scene_info_cover => 'Portada';

  @override
  String get scene_info_caption => 'Subtítulo';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => 'Duende';

  @override
  String get scene_info_technical => 'Técnico';

  @override
  String scene_studio_id(String id) {
    return 'Identificación: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow no pudo iniciarse';

  @override
  String get main_startup_failed_desc =>
      'Un servicio de inicio falló antes de que la aplicación pudiera terminar de inicializarse.Reinicie la aplicación después de verificar los diagnósticos.';

  @override
  String common_searching_for(String query) {
    return 'Buscando: \"$query\"';
  }

  @override
  String get cast_device => 'Dispositivo';

  @override
  String get auth_enter_passcode => 'Ingrese su contraseña para continuar.';

  @override
  String get auth_unlock => 'Descubrir';

  @override
  String get auth_incorrect_passcode => 'Código de acceso incorrecto';

  @override
  String get auth_app_locked => 'Aplicación bloqueada';

  @override
  String get settings_security_passcode => 'Código de acceso';

  @override
  String get settings_security_passcode_configured => 'Configurado';

  @override
  String get settings_security_passcode_not_configured => 'No configurado';

  @override
  String get settings_security_passcode_saved => 'Código de acceso guardado';

  @override
  String get settings_security_passcode_removed => 'Código de acceso eliminado';

  @override
  String get settings_security_enable_app_lock =>
      'Habilitar bloqueo de aplicaciones';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'Requerir código de acceso al reanudar/iniciar la aplicación.';

  @override
  String get settings_security_lock_on_launch =>
      'Bloquear al iniciar la aplicación';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'Solicite el código de acceso inmediatamente cuando se abra la aplicación.';

  @override
  String get settings_security_biometric_unlock => 'Desbloquear con biometría';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      'Usa la huella digital o el desbloqueo facial. Tu código de acceso sigue disponible como alternativa.';

  @override
  String get auth_use_biometrics => 'Usar biometría';

  @override
  String get auth_biometric_reason => 'Desbloquear StashFlow';

  @override
  String get settings_security_background_lock_timer =>
      'Temporizador de bloqueo de fondo';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'Cuánto tiempo puede permanecer la aplicación en segundo plano antes de bloquearse.';

  @override
  String get settings_security_recents_preview =>
      'Vista previa en apps recientes';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Lo que Android muestra de StashFlow en la pantalla de aplicaciones recientes.';

  @override
  String get settings_security_recents_hidden => 'Oculta';

  @override
  String get settings_security_recents_blurred => 'Borrosa';

  @override
  String get settings_security_recents_normal => 'Normal';

  @override
  String get settings_security_set_passcode => 'Establecer contraseña';

  @override
  String get settings_security_passcode_prompt =>
      'Código de acceso (4-8 dígitos)';

  @override
  String get settings_security_confirm_passcode => 'Confirmar';

  @override
  String get settings_security_error_numeric =>
      'Utilice sólo dígitos, con una longitud de 4 a 8.';

  @override
  String get settings_security_error_mismatch =>
      'Las contraseñas no coinciden.';

  @override
  String get common_change => 'Cambiar';

  @override
  String get common_set => 'Colocar';

  @override
  String get common_immediately => 'Inmediatamente';

  @override
  String common_sec(int value) {
    return '$value seg';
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
  String get settings_security_title => 'Seguridad';

  @override
  String get settings_security_subtitle =>
      'Configuración de bloqueo de aplicación y contraseña';

  @override
  String get settings_security_app_lock => 'Bloqueo de aplicaciones';

  @override
  String get settings_security_app_lock_subtitle =>
      'Proteja el acceso con una contraseña después de ponerlo en segundo plano.';

  @override
  String get common_saved_filters => 'Filtros guardados';

  @override
  String get tools => 'Herramientas';

  @override
  String get tools_section_subtitle =>
      'Flujos de trabajo de mantenimiento y metadatos para escenas.';

  @override
  String get tools_scene_deduplication_subtitle =>
      'Buscar y gestionar escenas duplicadas.';

  @override
  String get tools_scene_tagger_subtitle =>
      'Extraer páginas de escenas actuales con Stash-box.';

  @override
  String get preset_deleted => 'Preestablecido eliminado';

  @override
  String get delete_preset => 'Eliminar preajuste';

  @override
  String get common_delete => 'Borrar';

  @override
  String get save_preset => 'Guardar preestablecido';

  @override
  String get no_saved_presets => 'No hay ajustes preestablecidos guardados';

  @override
  String get scene_tagger => 'Etiquetador de escenas';

  @override
  String get scene_tagger_current_page => 'Página actual';

  @override
  String get scene_tagger_random_unorganized => 'Sin organizar al azar';

  @override
  String get scene_tagger_hide_unmatched => 'Ocultar escenas sin coincidencias';

  @override
  String scene_tagger_create_performers(String names) {
    return 'Crear intérpretes sin coincidencias al aplicar: $names';
  }

  @override
  String get scene_tagger_status => 'Estado';

  @override
  String get scene_tagger_no_match => 'No se encontraron coincidencias';

  @override
  String get scene_tool_scroll_for_more => 'Desplázate para ver más ajustes';

  @override
  String get page_size => 'Tamaño de página';

  @override
  String get mode => 'Modo';

  @override
  String get sort => 'Ordenar';

  @override
  String get desc => 'Desc.';

  @override
  String get asc => 'Asc.';

  @override
  String get filter => 'Filtrar';

  @override
  String get load_preset => 'Cargar preajuste';

  @override
  String get preset => 'Preajuste';

  @override
  String get stash_box_scraper => 'Raspador de caja de almacenamiento';

  @override
  String get start_tagging => 'Empezar a etiquetar';

  @override
  String get stop => 'Detener';

  @override
  String get open_scene => 'Abrir escena';

  @override
  String get skip => 'Saltar';

  @override
  String get apply => 'Aplicar';

  @override
  String get selected => 'Seleccionado';

  @override
  String get select => 'Seleccionar';

  @override
  String get preview => 'Avance';

  @override
  String get delete_scene => 'Eliminar escena';

  @override
  String get metadata_only => 'Solo metadatos';

  @override
  String get files => 'Archivos';

  @override
  String get scene_deleted => 'Escena eliminada';

  @override
  String get delete_metadata => 'Eliminar metadatos';

  @override
  String get delete_files => 'Eliminar archivos';

  @override
  String get scene_deduplication => 'Deduplicación de escenas';

  @override
  String get no_duplicates_found => 'No se encontraron duplicados.';

  @override
  String get search_accuracy => 'Precisión de búsqueda';

  @override
  String get duration_difference => 'Diferencia de duración';

  @override
  String get only_select_matching_codecs =>
      'Seleccione solo códecs coincidentes';

  @override
  String get select_scenes => 'Seleccionar escenas';

  @override
  String get all_but_largest_resolution =>
      'Todas menos la resolución más grande';

  @override
  String get all_but_largest_file => 'Todos los archivos excepto el más grande';

  @override
  String get all_but_oldest => 'Todos menos los más antiguos';

  @override
  String get all_but_youngest => 'Todos menos los más jóvenes';

  @override
  String get select_none => 'No seleccionar ninguno';

  @override
  String get merge => 'Unir';

  @override
  String get previous_page => 'Pagina anterior';

  @override
  String get next_page => 'Página siguiente';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'Página $page de $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return 'Resultado $index de $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '¿Eliminar \"$name\"? Esta acción no se puede deshacer.';
  }

  @override
  String get enter_preset_name => 'Introduce el nombre del preajuste';

  @override
  String get delete_scene_confirm =>
      '¿Estás seguro de que quieres eliminar esta escena?';

  @override
  String delete_selected_count(int selectedCount) {
    return 'Eliminar seleccionados ($selectedCount)';
  }

  @override
  String get saved_presets => 'Preajustes guardados';

  @override
  String get current_settings => 'Configuración actual';

  @override
  String get available_presets => 'Preajustes disponibles';

  @override
  String get existing_names_are_overwritten =>
      'Los nombres existentes se sobrescribirán';

  @override
  String get active_settings_saved_server =>
      'La configuración activa actual se guardará en el servidor.';

  @override
  String failed_to_save_filter(String error) {
    return 'No se pudo guardar el filtro: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'No se pudo eliminar el preajuste: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return 'Ordenar: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'Filtros: $count';
  }

  @override
  String search_label(String query) {
    return 'Buscar: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'No se pudieron cargar los preajustes: $error';
  }

  @override
  String saved_item(String item) {
    return 'Se guardó $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'No se pudieron cargar las Stash Boxes: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '¿Eliminar $count escenas?';
  }

  @override
  String get delete_scenes_help =>
      'Elige si deseas eliminar solo los metadatos de Stash o también los archivos de la escena y los archivos auxiliares generados.';

  @override
  String deleted_n_scenes(int count) {
    return 'Se eliminaron $count escenas';
  }

  @override
  String delete_failed_error(String error) {
    return 'Error al eliminar: $error';
  }

  @override
  String get configuration => 'Configuración';

  @override
  String missing_phashes_for_scenes(int count) {
    return 'Faltan phashes para $count escenas. Ejecuta la tarea de generación de phash.';
  }

  @override
  String get merge_editing_not_wired =>
      'La edición de fusiones aún no está conectada en StashFlow.';

  @override
  String duplicate_sets_count(int count) {
    return '$count conjuntos duplicados';
  }

  @override
  String duplicate_set_number(int number) {
    return 'Conjunto duplicado $number';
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
      other: '$countString etiquetas',
      one: '1 etiqueta',
      zero: 'sin etiquetas',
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
      other: '$countString grupos',
      one: '1 grupo',
      zero: 'sin grupos',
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
      other: '$countString marcadores',
      one: '1 marcador',
      zero: 'sin marcadores',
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
      other: '$countString galerías',
      one: '1 galería',
      zero: 'sin galerías',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked comprobadas • $matches coincidencias';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '$count escenas en esta página';
  }

  @override
  String get no_matched_scenes_yet => 'Todavía no hay escenas coincidentes.';

  @override
  String get no_scenes_match_configuration =>
      'Ninguna escena coincide con esta configuración.';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count comprobadas';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip =>
      'Mantén pulsado para ver las estadísticas de la biblioteca';

  @override
  String get scene_details_marker_created => 'Marcador creado';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'No se pudo crear el marcador: $error';
  }

  @override
  String get scene_details_delete_marker_title => 'Eliminar marcadores';

  @override
  String scene_details_delete_marker_content(String title) {
    return '¿Eliminar el marcador \"$title\"?';
  }

  @override
  String get scene_details_marker_deleted => 'Marcador eliminado';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'No se pudo eliminar el marcador: $error';
  }

  @override
  String get scene_details_add_marker => 'Agregar marcador';

  @override
  String get scene_details_create_marker => 'Crear';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'Eliminar marcador $title';
  }

  @override
  String get scenes_page_markers_tooltip => 'Marcadores';

  @override
  String get auto_marker_name => 'Nombre del marcador';

  @override
  String get auto_missing_field => 'Campo faltante';

  @override
  String get filter_markers_title => 'Marcadores de filtro';

  @override
  String get marker_title => 'Marcador';

  @override
  String get duration_title => 'Duración';

  @override
  String get scene_title => 'Escena';

  @override
  String get dates_title => 'Fechas';

  @override
  String get created_at_title => 'Creado en';

  @override
  String get updated_at_title => 'Actualizado en';

  @override
  String get scene_date_title => 'Escena Fecha';

  @override
  String get scene_created_at_title => 'Escena creada en';

  @override
  String get scene_updated_at_title => 'Escena actualizada en';

  @override
  String get organized_title => 'Organizado';

  @override
  String get interactive_title => 'Interactivo';

  @override
  String get scraped_metadata_title => 'Metadatos eliminados';

  @override
  String get local_scene_title => 'Escena local';

  @override
  String get sort_markers_title => 'Ordenar marcadores';

  @override
  String get markers_title => 'Marcadores';

  @override
  String get sub_group_count_title => 'Recuento de subgrupos';

  @override
  String get markers_browsing_mode_subtitle =>
      'Modo de navegación predeterminado para marcadores';

  @override
  String get stats_subtitle_0_gb => '0,00GB';

  @override
  String get stats_subtitle_0_unique_items => '0 artículos únicos';

  @override
  String get markers_search_hint => 'Marcadores de búsqueda';

  @override
  String get tags_title => 'Etiquetas';

  @override
  String get scenes_title => 'Escenas';

  @override
  String get settings_config_backup_title => 'Configuración de la aplicación';

  @override
  String get settings_config_backup_subtitle =>
      'Guardar o reemplazar la configuración visible y los perfiles de servidor';

  @override
  String get settings_config_export => 'Guardar configuración';

  @override
  String get settings_config_import => 'Importar configuración';

  @override
  String get settings_config_include_credentials =>
      'Incluir credenciales sin cifrar';

  @override
  String get settings_config_credentials_warning =>
      'Cualquiera con este archivo puede leer sus credenciales de servidor y el código de acceso de la app.';

  @override
  String get settings_config_exported => 'Configuración guardada';

  @override
  String get settings_config_import_title =>
      '¿Reemplazar la configuración de la aplicación?';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'Este archivo contiene $profileCount perfiles de servidor. Al importar se reemplazan todas las configuraciones y perfiles actuales.';
  }

  @override
  String get settings_config_import_confirm => 'Reemplazar configuración';

  @override
  String get settings_config_imported =>
      'Configuración importada. Reinicie la aplicación para aplicar todos los ajustes.';

  @override
  String get settings_config_invalid =>
      'El archivo de configuración no es válido o no es compatible.';

  @override
  String get settings_config_plaintext_label =>
      'Las credenciales se almacenan como texto legible en el archivo exportado.';

  @override
  String get scenes_field_production_date => 'Fecha de producción';

  @override
  String get sort_o_count_all => 'Contador O (incluye subsidiarias)';

  @override
  String get sort_performers_count_all =>
      'Número de artistas (incluye subsidiarias)';

  @override
  String get sort_scene_marker_count => 'Número de marcadores de escena';

  @override
  String get sort_sub_group_description => 'Descripción del subgrupo';

  @override
  String get sort_sub_group_order => 'Orden del subgrupo';

  @override
  String get sort_scene_id => 'ID de escena';

  @override
  String get sort_scenes_updated_at => 'Escena actualizada el';

  @override
  String get filter_ids => 'IDs (separados por comas)';

  @override
  String get filter_excluded_ids => 'IDs excluidos (separados por comas)';

  @override
  String get filter_depth => 'Profundidad de jerarquía';

  @override
  String get filter_distance => 'Distancia';

  @override
  String get filter_endpoint => 'Punto de conexión';

  @override
  String get filter_custom_fields => 'Campos personalizados';

  @override
  String get filter_field => 'Campo';

  @override
  String get filter_values => 'Valores (separados por comas)';

  @override
  String get filter_folder => 'Carpeta';

  @override
  String get filter_photographer => 'Fotógrafo';

  @override
  String get settings_playback_mpv_title => 'Decodificación y salida de vídeo';

  @override
  String get settings_playback_mpv_subtitle =>
      'Se aplica a los reproductores nuevos. Reinicia la aplicación para actualizar los vídeos activos y los reproductores precargados del feed.';

  @override
  String get settings_playback_mpv_vo => 'Salida de vídeo (vo)';

  @override
  String get settings_playback_mpv_hwdec =>
      'Decodificación por hardware (hwdec)';

  @override
  String get settings_playback_mpv_default => 'Predeterminado de la plataforma';

  @override
  String get settings_playback_mpv_software =>
      'Decodificación por software (no)';

  @override
  String get settings_playback_mpv_auto => 'Automático (auto)';

  @override
  String get settings_playback_mpv_auto_safe =>
      'Automático, modos seguros (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy =>
      'Automático, copia a RAM (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'Salida GPU (gpu)';

  @override
  String get settings_playback_mpv_libmpv => 'Salida integrada (libmpv)';

  @override
  String get settings_playback_mpv_embed =>
      'Salida directa de Android (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Decodificador de hardware de Android (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Decodificador de Android con copia a RAM (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'La salida directa de Android selecciona mediacodec y no admite subtítulos renderizados por mpv ni filtros de vídeo. Elegir otro decodificador restaura la salida predeterminada.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'Salida GPU next (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => 'Renderizado y movimiento';

  @override
  String get settings_playback_mpv_interpolation =>
      'Interpolación de fotogramas (interpolation)';

  @override
  String get settings_playback_mpv_sync =>
      'Sincronización de vídeo (video-sync)';

  @override
  String get settings_playback_mpv_tscale => 'Filtro de interpolación (tscale)';

  @override
  String get settings_playback_mpv_scale => 'Filtro de ampliación (scale)';

  @override
  String get settings_playback_mpv_dscale => 'Filtro de reducción (dscale)';

  @override
  String get settings_playback_mpv_cscale => 'Filtro de croma (cscale)';

  @override
  String get settings_playback_mpv_deband => 'Reducir bandas (deband)';

  @override
  String get settings_playback_mpv_enabled => 'Activado (yes)';

  @override
  String get settings_playback_mpv_disabled => 'Desactivado (no)';

  @override
  String get settings_playback_mpv_conf => 'Configuración mpv personalizada';

  @override
  String get settings_playback_mpv_rendering_help =>
      'Solo nuevos reproductores. La interpolación usa display-resample; el escritorio puede limitarla. La salida directa de Android ignora el renderizado. Los filtros de calidad aumentan la carga GPU.';

  @override
  String get settings_playback_mpv_conf_help =>
      'Una opción=valor por línea, comentarios # o valores entre comillas. Las opciones compatibles abajo reemplazan los selectores. Sin perfiles, inclusiones, scripts ni opciones de la app. mpv puede ignorar valores inválidos. Vacía y guarda para restablecer; reinicia para actualizar todos los reproductores.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      'Usa líneas opción=valor compatibles (máximo 16.384 caracteres).';

  @override
  String get settings_playback_mpv_conf_saved =>
      'Guardado. Reinicia la app para actualizar todos los reproductores.';

  @override
  String get settings_playback_mpv_libmpv_software =>
      'Salida integrada por software (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'Decodificación VA-API (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'Decodificación VA-API con copia a RAM (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'Decodificación NVIDIA (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'Decodificación NVIDIA con copia a RAM (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'Decodificación VDPAU con copia a RAM (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux usa libmpv integrado, no gpu-next ni salidas en ventanas. La salida por software es más lenta e ignora ajustes GPU. Los decodificadores dependen de la GPU y los controladores; los modos con copia a RAM también funcionan con salida por software. Si no están disponibles, se usa decodificación por software.';

  @override
  String get settings_interface_miniplayer_bottom_spacer =>
      'Espacio inferior del minirreproductor';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'Añade espacio debajo del minirreproductor y los controles flotantes cuando la barra de tareas del sistema los oculta.';

  @override
  String get settings_interface_miniplayer_bottom_offset =>
      'Separación inferior';

  @override
  String get tools_library_scan => 'Escanear biblioteca';

  @override
  String get tools_generate_content => 'Generar contenido';

  @override
  String get tools_scan_description =>
      'Buscar archivos nuevos y modificados en el servidor.';

  @override
  String get tools_generate_description =>
      'Generar medios para la biblioteca con la configuración de vista previa actual del servidor.';

  @override
  String get tools_run_all => 'Ejecutar en toda la biblioteca';

  @override
  String get tools_run_selected => 'Ejecutar en carpetas seleccionadas';

  @override
  String get tools_task_options => 'Opciones de tarea';

  @override
  String get tools_options_sync =>
      'Los cambios se guardan automáticamente en el servidor activo y se comparten con su aplicación web.';

  @override
  String get tools_option_covers => 'Portadas de escenas';

  @override
  String get tools_option_previews => 'Vistas previas de vídeo';

  @override
  String get tools_option_image_previews =>
      'Vistas previas de imágenes animadas';

  @override
  String get tools_option_sprites => 'Sprites y archivos VTT';

  @override
  String get tools_option_phashes => 'Hashes perceptuales de vídeo';

  @override
  String get tools_option_image_thumbnails => 'Miniaturas de imágenes';

  @override
  String get tools_option_image_phashes => 'Hashes perceptuales de imágenes';

  @override
  String get tools_option_clip_previews => 'Vistas previas de clips';

  @override
  String get tools_option_rescan => 'Volver a escanear archivos sin cambios';

  @override
  String get tools_option_markers => 'Vídeos de marcadores';

  @override
  String get tools_option_marker_previews =>
      'Vistas previas animadas de marcadores';

  @override
  String get tools_option_marker_screenshots => 'Capturas de marcadores';

  @override
  String get tools_option_transcodes => 'Transcodificaciones';

  @override
  String get tools_option_heatmaps =>
      'Mapas de calor y velocidades interactivos';

  @override
  String get tools_option_overwrite =>
      'Sobrescribir archivos generados existentes';

  @override
  String get tools_overwrite_warning =>
      'Se reemplazarán los medios generados existentes.';

  @override
  String get tools_load_failed =>
      'No se pudo cargar la configuración de tareas del servidor. Comprueba la conexión y reintenta.';

  @override
  String get tools_save_failed =>
      'No se pudo guardar el cambio en el servidor. Se restauró el valor anterior; reinténtalo.';

  @override
  String get tools_start_failed =>
      'No se pudo confirmar que la tarea se añadiera a la cola. Revisa la cola del servidor antes de reintentar.';

  @override
  String tools_job_queued(String id) {
    return 'Tarea $id añadida a la cola del servidor.';
  }

  @override
  String get tools_select_folders => 'Seleccionar carpetas del servidor';

  @override
  String get tools_server_folders =>
      'Explora o introduce rutas del servidor y añade cada carpeta a la selección.';

  @override
  String get tools_server_path => 'Ruta de carpeta del servidor';

  @override
  String get tools_browse => 'Explorar';

  @override
  String get tools_parent_folder => 'Subir a carpeta superior';

  @override
  String get tools_directory_failed =>
      'No se pudo listar esta carpeta del servidor. Comprueba la ruta y reintenta, o introdúcela manualmente.';

  @override
  String get tools_job_queue => 'Cola de tareas del servidor';

  @override
  String get tools_jobs_empty => 'No hay tareas en la cola del servidor.';

  @override
  String get tools_jobs_failed =>
      'No se pudo cargar la cola del servidor. Comprueba la conexión y reintenta.';

  @override
  String get tools_job_ready => 'En cola';

  @override
  String get tools_job_running => 'En ejecución';

  @override
  String get tools_job_stopping => 'Deteniendo';

  @override
  String get tools_job_finished => 'Finalizada';

  @override
  String get tools_job_cancelled => 'Cancelada';

  @override
  String get tools_job_failed => 'Fallida';

  @override
  String tools_job_eta(int seconds) {
    return 'Aproximadamente $seconds segundos restantes';
  }

  @override
  String get tools_stop_job => 'Detener tarea';

  @override
  String get tools_stop_all_jobs => 'Detener todas las tareas del servidor';

  @override
  String get tools_stop_failed =>
      'No se pudo detener la tarea. Revisa la cola del servidor y reintenta.';

  @override
  String get tv_quick_menu => 'Menú rápido';

  @override
  String get tv_now_playing => 'Reproduciendo ahora';

  @override
  String get tv_scroll_to_top => 'Ir al principio';

  @override
  String get tv_press_back_again_to_exit => 'Pulsa Atrás de nuevo para salir';

  @override
  String get tv_quick_menu_hint =>
      'Mantén OK para detalles · Izquierda para menú · Arriba para barra superior · Atrás para menú rápido';

  @override
  String get tv_watch_fullscreen => 'Ver en pantalla completa';

  @override
  String get tv_player_quick_settings => 'Ajustes del reproductor';

  @override
  String get tv_image_zoom_toggle => 'Alternar zoom';

  @override
  String get tv_toggle_slideshow => 'Alternar presentación';

  @override
  String get tv_navigation_menu => 'Menú de navegación';

  @override
  String mini_player_semantics_label(String title) {
    return 'Reproduciendo ahora: $title. Abrir los detalles de la escena.';
  }

  @override
  String get settings_server_url_required => 'Introduce la URL del servidor.';
}
