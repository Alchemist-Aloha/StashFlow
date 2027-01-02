// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get local_captions_cancel_download => 'Отменить загрузку';

  @override
  String get local_captions_download_speech => 'Скачать речевые модели';

  @override
  String get local_captions_download_translation => 'Скачать модели перевода';

  @override
  String get local_captions_advanced => 'Дополнительные настройки';

  @override
  String get local_captions_auto_model => 'Автоматически (загруженные модели)';

  @override
  String get local_captions_catalog_help =>
      'Ищите совместимые модели Whisper, Transducer, SenseVoice, Paraformer и Marian OPUS-MT на Hugging Face. Проверьте карточку и лицензию; большие модели могут превышать объём памяти устройства.';

  @override
  String get local_captions_catalog_error =>
      'Не удалось загрузить каталог. Проверьте подключение и повторите.';

  @override
  String get local_captions_incompatible =>
      'Этот репозиторий не содержит совместимого формата модели.';

  @override
  String get local_captions_downloaded => 'Загруженные модели';

  @override
  String get local_captions_multilingual => 'Многоязычная';

  @override
  String get local_captions_configure => 'Распознавание и перевод';

  @override
  String get local_captions_transcription => 'Распознавание речи';

  @override
  String get local_captions_translation => 'Перевод';

  @override
  String get local_captions_transcribe_with => 'Распознавать с помощью';

  @override
  String get local_captions_translate_with => 'Переводить с помощью';

  @override
  String get local_captions_engine_local => 'На устройстве';

  @override
  String get local_captions_engine_api => 'OpenAI-совместимый API';

  @override
  String get local_captions_engine_subtitles =>
      'Пропустить — переводить имеющиеся субтитры';

  @override
  String get local_captions_engine_off => 'Пропустить';

  @override
  String get local_captions_subtitle_input => 'Субтитры для перевода';

  @override
  String get local_captions_subtitles_help =>
      'Перевод использует субтитры сцены вместо анализа звука.';

  @override
  String get local_captions_remote_speech_help =>
      'Отправляет аудио на сервер вместо загруженной речевой модели.';

  @override
  String get local_captions_remote_translate_help =>
      'Отправляет текст субтитров на чат-сервер вместо загруженных моделей перевода.';

  @override
  String get local_captions_remote_source_required =>
      'Выберите исходный язык: он нужен загруженным моделям перевода.';

  @override
  String get local_captions_remote_url => 'Базовый URL API';

  @override
  String get local_captions_remote_key => 'Ключ API';

  @override
  String get local_captions_remote_speech_model => 'Модель распознавания';

  @override
  String get local_captions_remote_translation_model => 'Модель перевода';

  @override
  String get local_captions_remote_translation_url =>
      'Базовый URL API перевода';

  @override
  String get local_captions_remote_translation_url_help =>
      'Необязательно. Оставьте пустым, чтобы переводить на сервере транскрипции, или укажите чат-сервер, например llama.cpp.';

  @override
  String get local_captions_remote_translation_key => 'Ключ API перевода';

  @override
  String get local_captions_remote_invalid =>
      'Введите корректный URL http(s) и названия моделей.';

  @override
  String get local_captions_remote_check => 'Проверить сервер';

  @override
  String local_captions_remote_check_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count модели',
      many: '$count моделей',
      few: '$count модели',
      one: '$count модель',
    );
    return 'Подключено · $_temp0';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'Не удалось проверить сервер: $reason';
  }

  @override
  String get local_captions_source => 'Исходный язык';

  @override
  String get local_captions_output => 'Язык вывода';

  @override
  String get local_captions_automatic => 'Определять автоматически';

  @override
  String get local_captions_model_default => 'По умолчанию модели';

  @override
  String get local_captions_auto_help =>
      'Многоязычные Whisper и SenseVoice определяют язык каждого речевого сегмента. Английские модели .en этого не делают. Для смешанной или очень короткой речи может потребоваться указать язык.';

  @override
  String get local_captions_window => 'Окно аудио';

  @override
  String get local_captions_threads => 'Потоки распознавания речи';

  @override
  String get local_captions_threshold => 'Порог обнаружения речи';

  @override
  String get local_captions_threshold_help =>
      'Низкие значения учитывают тихую речь; высокие отсекают больше шума.';

  @override
  String get local_captions_acceleration => 'Аппаратное ускорение';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return 'Использует $accelerator для речевых моделей с неквантованными графами. Квантованные (int8) модели используют ЦП.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'На этом устройстве нет поддерживаемого ускорителя речи; распознавание выполняется на ЦП.';

  @override
  String get local_captions_delay => 'Задержка субтитров';

  @override
  String get local_captions_bilingual => 'Показывать оригинал с переводом';

  @override
  String local_captions_missing_pair(String source, String target) {
    return 'Модель $source → $target не загружена. Выберите подходящую модель перевода в настройках.';
  }

  @override
  String local_captions_detected(String language) {
    return 'Определённый язык: $language';
  }

  @override
  String get local_captions_model_missing =>
      'Загрузите речевую модель, чтобы начать.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'африкаанс',
      'am': 'амхарский',
      'ar': 'арабский',
      'as': 'ассамский',
      'az': 'азербайджанский',
      'ba': 'башкирский',
      'be': 'белорусский',
      'bg': 'болгарский',
      'bn': 'бенгальский',
      'bo': 'тибетский',
      'br': 'бретонский',
      'bs': 'боснийский',
      'ca': 'каталанский',
      'cs': 'чешский',
      'cy': 'валлийский',
      'da': 'датский',
      'de': 'немецкий',
      'el': 'греческий',
      'en': 'английский',
      'es': 'испанский',
      'et': 'эстонский',
      'eu': 'баскский',
      'fa': 'персидский',
      'fi': 'финский',
      'fo': 'фарерский',
      'fr': 'французский',
      'gl': 'галисийский',
      'gu': 'гуджарати',
      'ha': 'хауса',
      'haw': 'гавайский',
      'he': 'иврит',
      'hi': 'хинди',
      'hr': 'хорватский',
      'ht': 'гаитянский',
      'hu': 'венгерский',
      'hy': 'армянский',
      'id': 'индонезийский',
      'is': 'исландский',
      'it': 'итальянский',
      'ja': 'японский',
      'jw': 'яванский',
      'ka': 'грузинский',
      'kk': 'казахский',
      'km': 'кхмерский',
      'kn': 'каннада',
      'ko': 'корейский',
      'la': 'латинский',
      'lb': 'люксембургский',
      'ln': 'лингала',
      'lo': 'лаосский',
      'lt': 'литовский',
      'lv': 'латышский',
      'mg': 'малагасийский',
      'mi': 'маори',
      'mk': 'македонский',
      'ml': 'малаялам',
      'mn': 'монгольский',
      'mr': 'маратхи',
      'ms': 'малайский',
      'mt': 'мальтийский',
      'my': 'бирманский',
      'ne': 'непальский',
      'nl': 'нидерландский',
      'nn': 'нюнорск',
      'no': 'норвежский',
      'oc': 'окситанский',
      'pa': 'панджаби',
      'pl': 'польский',
      'ps': 'пушту',
      'pt': 'португальский',
      'ro': 'румынский',
      'ru': 'русский',
      'sa': 'санскрит',
      'sd': 'синдхи',
      'si': 'сингальский',
      'sk': 'словацкий',
      'sl': 'словенский',
      'sn': 'шона',
      'so': 'сомали',
      'sq': 'албанский',
      'sr': 'сербский',
      'su': 'сунданский',
      'sv': 'шведский',
      'sw': 'суахили',
      'ta': 'тамильский',
      'te': 'телугу',
      'tg': 'таджикский',
      'th': 'тайский',
      'tk': 'туркменский',
      'tl': 'филиппинский',
      'tr': 'турецкий',
      'tt': 'татарский',
      'uk': 'украинский',
      'ur': 'урду',
      'uz': 'узбекский',
      'vi': 'вьетнамский',
      'yi': 'идиш',
      'yo': 'йоруба',
      'zh': 'китайский',
      'yue': 'кантонский',
      'zh_Hant': 'китайский, традиционное письмо',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => 'Созданные субтитры';

  @override
  String get local_captions_help =>
      'Распознавайте речь или переводите субтитры во время просмотра — на этом устройстве или через OpenAI-совместимый сервер. Загрузки могут расходовать мобильный трафик; запуск и перемотка требуют времени на подготовку.';

  @override
  String get local_captions_speech_models => 'Речевые модели';

  @override
  String get local_captions_translation_models => 'Модели перевода';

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
    return '$size МБ · $license';
  }

  @override
  String get local_captions_chinese_simplified => 'Китайский (упрощённый)';

  @override
  String get local_captions_select => 'Использовать модель';

  @override
  String get local_captions_model_error =>
      'Операция с моделью не удалась. Проверьте память и подключение, затем повторите.';

  @override
  String get local_captions_mismatch =>
      'Загрузите модель перевода для исходного языка и языка вывода.';

  @override
  String get local_captions_transcribe => 'Создать субтитры…';

  @override
  String get local_captions_preparing => 'Создание субтитров…';

  @override
  String get local_captions_failed =>
      'Не удалось создать субтитры. Повторите в меню субтитров.';

  @override
  String get local_captions_unsupported =>
      'Локальным субтитрам нужен нативный плеер. Веб и трансляция на другие устройства не поддерживаются.';

  @override
  String get local_captions_manage => 'Управление моделями субтитров';

  @override
  String get video_debug_format => 'Тип MIME';

  @override
  String get video_debug_variant => 'Вариант';

  @override
  String get video_debug_source => 'Источник';

  @override
  String get video_debug_decoder => 'Декодер';

  @override
  String get video_debug_codec => 'Кодек';

  @override
  String get video_debug_hardware => 'Активное аппаратное декодирование';

  @override
  String get video_debug_output => 'Видеовывод';

  @override
  String get video_debug_pixel_format => 'Формат пикселей';

  @override
  String get video_debug_performance => 'Производительность';

  @override
  String get video_debug_source_fps => 'Частота кадров источника';

  @override
  String get video_debug_output_fps => 'Частота кадров вывода';

  @override
  String get video_debug_decoder_drops => 'Пропуски кадров декодера';

  @override
  String get video_debug_output_drops => 'Пропуски кадров вывода';

  @override
  String get video_debug_av_sync => 'Синхронизация A/V';

  @override
  String get video_debug_cache => 'Кэш демультиплексора';

  @override
  String get video_debug_buffer => 'Буфер впереди';

  @override
  String get video_debug_startup => 'Запуск';

  @override
  String get video_debug_prewarm => 'Предзагрузка';

  @override
  String get video_debug_success => 'Успешно';

  @override
  String get video_debug_failed => 'Ошибка';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'Токен';

  @override
  String get filter_value => 'Значение';

  @override
  String get common_yes => 'Да';

  @override
  String get common_no => 'Нет';

  @override
  String get common_clear_history => 'Очистить историю';

  @override
  String get nav_scenes => 'Сцены';

  @override
  String get nav_performers => 'Исполнители';

  @override
  String get nav_studios => 'Студии';

  @override
  String get nav_tags => 'Теги';

  @override
  String get nav_galleries => 'Галереи';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString сцен',
      few: '$countString сцены',
      one: '$countString сцена',
      zero: 'нет сцен',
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
      other: '$countString исполнителей',
      few: '$countString исполнителя',
      one: '$countString исполнитель',
      zero: 'нет исполнителей',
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
  String get common_reset => 'Сбросить';

  @override
  String get common_apply => 'Применить';

  @override
  String get common_save_default => 'Сохранить по умолчанию';

  @override
  String get common_advanced_sort_options =>
      'Дополнительные параметры сортировки';

  @override
  String get common_sort_method => 'Способ сортировки';

  @override
  String get common_direction => 'Направление';

  @override
  String get common_ascending => 'По возрастанию';

  @override
  String get common_descending => 'По убыванию';

  @override
  String get common_favorites_only => 'Только избранное';

  @override
  String get common_apply_sort => 'Применить сортировку';

  @override
  String get common_apply_filters => 'Применить фильтры';

  @override
  String get common_view_all => 'Посмотреть все';

  @override
  String get common_default => 'По умолчанию';

  @override
  String get common_later => 'Позже';

  @override
  String get common_release_details => 'Сведения о релизе';

  @override
  String get common_configure_now => 'Настроить сейчас';

  @override
  String get common_clear_rating => 'очистить рейтинг';

  @override
  String get common_no_media => 'Медиафайлы отсутствуют';

  @override
  String get common_show => 'показать';

  @override
  String get common_hide => 'скрыть';

  @override
  String get galleries_filter_saved =>
      'Настройки фильтра сохранены по умолчанию';

  @override
  String get common_setup_required => 'Требуется настройка';

  @override
  String get common_update_available => 'Доступно обновление';

  @override
  String get details_studio => 'Подробности о студии';

  @override
  String get details_performer => 'Подробности об исполнителе';

  @override
  String get details_tag => 'Подробности о теге';

  @override
  String get details_scene => 'Подробности о сцене';

  @override
  String get details_gallery => 'Подробности о галерее';

  @override
  String get details_image => 'Подробности об изображении';

  @override
  String get studios_filter_title => 'Фильтр студий';

  @override
  String get studios_filter_saved => 'Настройки фильтра сохранены по умолчанию';

  @override
  String get sort_name => 'Имя';

  @override
  String get sort_scene_count => 'Количество сцен';

  @override
  String get sort_rating => 'Рейтинг';

  @override
  String get sort_updated_at => 'Обновлено';

  @override
  String get sort_created_at => 'Создано';

  @override
  String get sort_random => 'Случайно';

  @override
  String get sort_file_mod_time => 'Время изменения файла';

  @override
  String get sort_filesize => 'Размер файла';

  @override
  String get sort_o_count => 'Счётчик O';

  @override
  String get sort_height => 'Рост';

  @override
  String get sort_birthdate => 'Дата рождения';

  @override
  String get sort_tag_count => 'Количество тегов';

  @override
  String get sort_play_count => 'Количество воспроизведений';

  @override
  String get sort_o_counter => 'Счётчик O';

  @override
  String get sort_zip_file_count => 'Количество ZIP-файлов';

  @override
  String get sort_last_o_at => 'Последний O';

  @override
  String get sort_latest_scene => 'Последняя сцена';

  @override
  String get sort_career_start => 'Начало карьеры';

  @override
  String get sort_career_end => 'Окончание карьеры';

  @override
  String get sort_weight => 'Вес';

  @override
  String get sort_measurements => 'Размеры';

  @override
  String get sort_scenes_duration => 'Общая длительность сцен';

  @override
  String get sort_scenes_size => 'Общий размер сцен';

  @override
  String get sort_images_count => 'Количество изображений';

  @override
  String get sort_galleries_count => 'Количество галерей';

  @override
  String get sort_child_count => 'Количество суб-студий';

  @override
  String get sort_performers_count => 'Количество исполнителей';

  @override
  String get sort_groups_count => 'Количество групп';

  @override
  String get sort_marker_count => 'Количество меток';

  @override
  String get sort_studios_count => 'Количество студий';

  @override
  String get sort_penis_length => 'Длина пениса';

  @override
  String get sort_last_played_at => 'Последнее воспроизведение';

  @override
  String get studios_sort_saved =>
      'Настройки сортировки сохранены по умолчанию';

  @override
  String get studios_no_random => 'Нет доступных студий для случайного выбора';

  @override
  String get tags_filter_title => 'Фильтр тегов';

  @override
  String get tags_filter_saved => 'Настройки фильтра сохранены по умолчанию';

  @override
  String get tags_sort_title => 'Сортировать теги';

  @override
  String get tags_sort_saved => 'Настройки сортировки сохранены по умолчанию';

  @override
  String get tags_no_random => 'Нет доступных тегов для случайного выбора';

  @override
  String get scenes_no_random => 'Нет доступных сцен для случайного выбора';

  @override
  String get performers_no_random =>
      'Нет доступных исполнителей для случайного выбора';

  @override
  String get galleries_no_random =>
      'Нет доступных галерей для случайного выбора';

  @override
  String common_error(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get common_no_media_available => 'нет доступных медиа';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => 'Поиск...';

  @override
  String get common_pause => 'пауза';

  @override
  String get common_play => 'играть';

  @override
  String get common_refresh => 'Обновить';

  @override
  String get common_close => 'закрыть';

  @override
  String get common_save => 'сохранить';

  @override
  String get common_unmute => 'включить звук';

  @override
  String get common_mute => 'без звука';

  @override
  String get common_back => 'назад';

  @override
  String get common_rate => 'оценить';

  @override
  String get common_previous => 'предыд.';

  @override
  String get common_next => 'след.';

  @override
  String get common_favorite => 'избранное';

  @override
  String get common_unfavorite => 'убрать из избр.';

  @override
  String get common_version => 'версия';

  @override
  String get common_loading => 'Загрузка';

  @override
  String get common_unavailable => 'недоступно';

  @override
  String get common_details => 'детали';

  @override
  String get gallery_chapters_title => 'Главы';

  @override
  String gallery_chapter_image(int index) {
    return 'Изображение $index';
  }

  @override
  String get gallery_code_title => 'Код';

  @override
  String get gallery_photographer_title => 'Фотограф';

  @override
  String get studio_hierarchy_title => 'Иерархия';

  @override
  String get studio_parent_title => 'Родительская студия';

  @override
  String get studio_children_title => 'Дочерние студии';

  @override
  String get common_title => 'название';

  @override
  String get common_release_date => 'дата выхода';

  @override
  String get common_url => 'Ссылка';

  @override
  String get common_no_url => 'нет URL';

  @override
  String get common_sort => 'сорт.';

  @override
  String get common_filter => 'фильтр';

  @override
  String get common_search => 'поиск';

  @override
  String get common_settings => 'настройки';

  @override
  String get common_reset_to_1x => 'сброс до 1x';

  @override
  String get common_skip_next => 'пропустить';

  @override
  String get common_skip_previous => 'Пропустить назад';

  @override
  String get common_select_subtitle => 'выбрать субтитры';

  @override
  String get common_playback_speed => 'скор. воспр.';

  @override
  String get common_pip => 'картинка в карт.';

  @override
  String get common_exit_pip => 'выйти из «картинки в картинке»';

  @override
  String get common_toggle_fullscreen => 'весь экран';

  @override
  String get common_exit_fullscreen => 'выйти из полноэкр.';

  @override
  String get common_copy_logs => 'коп. логи';

  @override
  String get common_clear_logs => 'очистить логи';

  @override
  String get common_enable_autoscroll => 'автопрокрутка вкл';

  @override
  String get common_disable_autoscroll => 'автопрокрутка выкл';

  @override
  String get request_timed_out =>
      'Время ожидания запроса истекло. Попробуйте ещё раз.';

  @override
  String get request_network_failed =>
      'Не удалось связаться с сервером. Проверьте адрес и подключение.';

  @override
  String get request_access_denied =>
      'Доступ запрещён. Проверьте учётные данные и разрешения на сервере.';

  @override
  String get request_invalid_response => 'Сервер прислал неожиданный ответ.';

  @override
  String get request_server_failed => 'Сервер не смог выполнить запрос.';

  @override
  String get request_error_check_log =>
      'Ошибка сервера. Проверьте журнал отладки.';

  @override
  String get request_failed => 'Не удалось выполнить запрос.';

  @override
  String get common_retry => 'Повторить';

  @override
  String get common_no_items => 'Элементы не найдены';

  @override
  String get common_none => 'Нет';

  @override
  String get common_any => 'Любой';

  @override
  String get common_name => 'Имя';

  @override
  String get common_date => 'Дата';

  @override
  String get common_rating => 'Рейтинг';

  @override
  String get common_image_count => 'Количество изображений';

  @override
  String get common_filepath => 'Путь к файлу';

  @override
  String get common_random => 'Случайно';

  @override
  String get common_no_media_found => 'Медиа не найдены';

  @override
  String common_not_found(String item) {
    return '$item не найден';
  }

  @override
  String get common_add_favorite => 'Добавить в избранное';

  @override
  String get common_remove_favorite => 'Удалить из избранного';

  @override
  String get details_group => 'детали группы';

  @override
  String get details_synopsis => 'Синопсис';

  @override
  String get details_media => 'Медиа';

  @override
  String get details_galleries => 'Галереи';

  @override
  String get details_tags => 'Теги';

  @override
  String get details_links => 'Ссылки';

  @override
  String get details_appears_with => 'Снимается с';

  @override
  String get details_scene_scrape => 'собрать метаданные';

  @override
  String get details_show_more => 'Показать больше';

  @override
  String get common_more => 'Ещё';

  @override
  String get details_show_less => 'Показать меньше';

  @override
  String get details_more_from_studio => 'Еще от студии';

  @override
  String get details_more_from_folder => 'Еще из этой папки';

  @override
  String get details_more_from_performers => 'Больше от исполнителей';

  @override
  String details_more_from_performer(String performer) {
    return 'Больше от $performer';
  }

  @override
  String get details_o_count_incremented => 'Счет O увеличен';

  @override
  String details_failed_update_rating(String error) {
    return 'Не удалось обновить рейтинг: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return 'Не удалось обновить исполнителя: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Не удалось увеличить счет O: $error';
  }

  @override
  String get details_scene_add_performer => 'добавить исполнителя';

  @override
  String get details_scene_add_tag => 'добавить тег';

  @override
  String get details_scene_add_url => 'добавить URL';

  @override
  String get details_scene_remove_url => 'удалить URL';

  @override
  String get groups_title => 'Группы';

  @override
  String get groups_unnamed => 'Группа без имени';

  @override
  String get groups_untitled => 'Группа без названия';

  @override
  String get studios_title => 'Студии';

  @override
  String get studios_galleries_title => 'Галереи студии';

  @override
  String get studios_media_title => 'Медиа студии';

  @override
  String get studios_sort_title => 'Сортировать студии';

  @override
  String get galleries_title => 'Галереи';

  @override
  String get galleries_sort_title => 'Сортировать галереи';

  @override
  String get galleries_all_images => 'Все изображения';

  @override
  String get galleries_filter_title => 'Фильтр галерей';

  @override
  String get galleries_min_rating => 'Минимальный рейтинг';

  @override
  String get galleries_image_count => 'Количество изображений';

  @override
  String get galleries_organization => 'Организация';

  @override
  String get galleries_organized_only => 'Только организованные';

  @override
  String get scenes_filter_title => 'Фильтровать сцены';

  @override
  String get scenes_filter_saved => 'Настройки фильтра сохранены по умолчанию';

  @override
  String get scenes_watched => 'Просмотрено';

  @override
  String get scenes_unwatched => 'Не просмотрено';

  @override
  String get scenes_search_hint => 'Поиск сцен...';

  @override
  String get scenes_sort_header => 'Сортировать сцены';

  @override
  String get scenes_sort_duration => 'Длительность';

  @override
  String get scenes_sort_bitrate => 'Битрейт';

  @override
  String get scenes_sort_framerate => 'Частота кадров';

  @override
  String get scenes_sort_file_count => 'Количество файлов';

  @override
  String get scenes_sort_filesize => 'Размер файла';

  @override
  String get scenes_sort_resolution => 'Разрешение';

  @override
  String get scenes_sort_last_played_at => 'Последний просмотр';

  @override
  String get scenes_sort_resume_time => 'Время возобновления';

  @override
  String get scenes_sort_play_duration => 'Время воспроизведения';

  @override
  String get scenes_sort_interactive => 'Интерактивный';

  @override
  String get scenes_sort_interactive_speed => 'Интерактивная скорость';

  @override
  String get scenes_sort_perceptual_similarity => 'Перцептивное сходство';

  @override
  String get scenes_sort_performer_age => 'Возраст исполнителя';

  @override
  String get scenes_sort_studio => 'Студия';

  @override
  String get scenes_sort_path => 'Путь';

  @override
  String get scenes_sort_file_mod_time => 'Время изменения файла';

  @override
  String get scenes_sort_tag_count => 'Количество тегов';

  @override
  String get scenes_sort_performer_count => 'Количество исполнителей';

  @override
  String get scenes_sort_o_counter => 'Счетчик O';

  @override
  String get scenes_sort_last_o_at => 'Последняя активность O';

  @override
  String get scenes_sort_group_scene_number => 'Номер сцены в группе/фильме';

  @override
  String get scenes_sort_code => 'Код';

  @override
  String get scenes_sort_saved_default =>
      'Настройки сортировки сохранены по умолчанию';

  @override
  String get scenes_sort_tooltip => 'Параметры сортировки';

  @override
  String get tags_search_hint => 'Поиск тегов...';

  @override
  String get tags_sort_tooltip => 'Параметры сортировки';

  @override
  String get tags_filter_tooltip => 'Параметры фильтрации';

  @override
  String get performers_title => 'Исполнители';

  @override
  String get performers_sort_title => 'Сортировать исполнителей';

  @override
  String get performers_filter_title => 'Фильтр исполнителей';

  @override
  String get performers_galleries_title => 'Все галереи исполнителя';

  @override
  String get performers_media_title => 'Все медиа исполнителя';

  @override
  String get performers_gender => 'Пол';

  @override
  String get performers_gender_any => 'Любой';

  @override
  String get performers_gender_female => 'Женский';

  @override
  String get performers_gender_male => 'Мужской';

  @override
  String get performers_gender_trans_female => 'Транс-женщина';

  @override
  String get performers_gender_trans_male => 'Транс-мужчина';

  @override
  String get performers_gender_intersex => 'Интерсекс';

  @override
  String get performers_gender_non_binary => 'Небинарный';

  @override
  String get performers_circumcised => 'Обрезан';

  @override
  String get performers_circumcised_cut => 'Обрезан';

  @override
  String get performers_circumcised_uncut => 'Необрезан';

  @override
  String get performers_play_count => 'Количество воспроизведений';

  @override
  String get performers_field_disambiguation => 'Разрешение неоднозначности';

  @override
  String get performers_field_birthdate => 'Дата рождения';

  @override
  String get performers_field_deathdate => 'Дата смерти';

  @override
  String get performers_field_height_cm => 'Рост (см)';

  @override
  String get performers_field_weight_kg => 'Вес (кг)';

  @override
  String get performers_field_measurements => 'Замеры';

  @override
  String get performers_field_fake_tits => 'Искусственная грудь';

  @override
  String get performers_field_penis_length => 'Длина пениса';

  @override
  String get performers_field_ethnicity => 'Этничность';

  @override
  String get performers_field_country => 'Страна';

  @override
  String get performers_field_eye_color => 'Цвет глаз';

  @override
  String get performers_field_hair_color => 'Цвет волос';

  @override
  String get performers_field_career_start => 'Начало карьеры';

  @override
  String get performers_field_career_end => 'Конец карьеры';

  @override
  String get performers_field_tattoos => 'Татуировки';

  @override
  String get performers_field_piercings => 'Пирсинг';

  @override
  String get performers_field_aliases => 'Псевдонимы';

  @override
  String get common_organized => 'Организовано';

  @override
  String get scenes_duplicated => 'Дублировано';

  @override
  String get random_studio => 'случайная студия';

  @override
  String get random_gallery => 'случайная галерея';

  @override
  String get random_tag => 'случайный тег';

  @override
  String get random_scene => 'случайная сцена';

  @override
  String get random_performer => 'случайный исполнитель';

  @override
  String get filter_modifier => 'Модификатор';

  @override
  String get filter_group_general => 'Общие';

  @override
  String get filter_group_performer => 'Исполнитель';

  @override
  String get filter_group_library => 'Библиотека';

  @override
  String get filter_group_metadata => 'Метаданные';

  @override
  String get filter_group_media_info => 'Инфо о медиа';

  @override
  String get filter_group_usage => 'Использование';

  @override
  String get filter_group_system => 'Система';

  @override
  String get filter_group_physical => 'Физический';

  @override
  String get common_aliases => 'Псевдонимы';

  @override
  String get common_description => 'Описание';

  @override
  String get common_stash_id => 'ID Stash';

  @override
  String get filter_ignore_auto_tag => 'Игнорировать авто-теги';

  @override
  String get tags_field_sort_name => 'Имя сортировки';

  @override
  String get tags_field_parent_tags => 'Родительские теги';

  @override
  String get tags_field_child_tags => 'Подтеги';

  @override
  String get tags_field_parent_count => 'Количество родительских тегов';

  @override
  String get tags_field_child_count => 'Количество подтегов';

  @override
  String get groups_field_containing_groups => 'Содержащие группы';

  @override
  String get groups_field_sub_groups => 'Подгруппы';

  @override
  String get groups_field_containing_group_count =>
      'Количество содержащих групп';

  @override
  String get groups_field_front_image => 'Переднее изображение';

  @override
  String get groups_field_back_image => 'Заднее изображение';

  @override
  String get filter_equals => 'Равно';

  @override
  String get filter_not_equals => 'Не равно';

  @override
  String get filter_greater_than => 'Больше чем';

  @override
  String get filter_less_than => 'Меньше чем';

  @override
  String get filter_includes => 'Включает';

  @override
  String get filter_excludes => 'Исключает';

  @override
  String get filter_includes_all => 'Включает все';

  @override
  String get filter_is_null => 'Null';

  @override
  String get filter_not_null => 'Не null';

  @override
  String get filter_matches_regex => 'Соответствует регулярному выражению';

  @override
  String get filter_not_matches_regex =>
      'Не соответствует регулярному выражению';

  @override
  String get filter_between => 'Между';

  @override
  String get filter_not_between => 'Не между';

  @override
  String get filter_value_secondary => 'Второе значение';

  @override
  String get images_resolution_title => 'Разрешение';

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
  String get images_orientation_title => 'Ориентация';

  @override
  String get common_or => 'ИЛИ';

  @override
  String get scrape_from_url => 'Собрать с URL';

  @override
  String get scenes_phash_started => 'Генерация pHash начата';

  @override
  String scenes_phash_failed(Object error) {
    return 'Не удалось сгенерировать phash: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'Не удалось обновить студию: $error';
  }

  @override
  String get settings_title => 'Настройки';

  @override
  String get settings_customize => 'Настройка StashFlow';

  @override
  String get settings_customize_subtitle =>
      'Настройте воспроизведение, внешний вид, макет и инструменты поддержки в одном месте.';

  @override
  String get settings_core_section => 'Основные настройки';

  @override
  String get settings_core_subtitle =>
      'Самые используемые страницы конфигурации';

  @override
  String get settings_server => 'Сервер';

  @override
  String get settings_server_subtitle => 'Конфигурация подключения и API';

  @override
  String get settings_playback => 'Воспроизведение';

  @override
  String get settings_playback_subtitle => 'Поведение плеера и взаимодействия';

  @override
  String get settings_keyboard => 'Клавиатура';

  @override
  String get settings_keyboard_subtitle => 'Настраиваемые сочетания клавиш';

  @override
  String get settings_keyboard_title => 'Горячие клавиши';

  @override
  String get settings_keyboard_reset_defaults => 'Сбросить настройки';

  @override
  String get settings_keyboard_not_bound => 'Не назначено';

  @override
  String get settings_keyboard_volume_up => 'Увеличить громкость';

  @override
  String get settings_keyboard_volume_down => 'Уменьшить громкость';

  @override
  String get settings_keyboard_toggle_mute => 'Вкл/выкл звук';

  @override
  String get settings_keyboard_toggle_fullscreen => 'Полноэкранный режим';

  @override
  String get settings_keyboard_next_scene => 'Следующая сцена';

  @override
  String get settings_keyboard_prev_scene => 'Предыдущая сцена';

  @override
  String get settings_keyboard_increase_speed => 'Увеличить скорость';

  @override
  String get settings_keyboard_decrease_speed => 'Уменьшить скорость';

  @override
  String get settings_keyboard_reset_speed => 'Сбросить скорость';

  @override
  String get settings_keyboard_close_player => 'Закрыть плеер';

  @override
  String get settings_keyboard_next_image => 'Следующее изображение';

  @override
  String get settings_keyboard_prev_image => 'Предыдущее изображение';

  @override
  String get settings_keyboard_go_back => 'Назад';

  @override
  String get settings_keyboard_play_pause_desc =>
      'Переключение между воспроизведением и паузой';

  @override
  String get settings_keyboard_seek_forward_5_desc => 'Вперед на 5 секунд';

  @override
  String get settings_keyboard_seek_backward_5_desc => 'Назад на 5 секунд';

  @override
  String get settings_keyboard_seek_forward_10_desc => 'Вперед на 10 секунд';

  @override
  String get settings_keyboard_seek_backward_10_desc => 'Назад на 10 секунд';

  @override
  String get settings_keyboard_global_section => 'Глобальная навигация';

  @override
  String get settings_keyboard_video_section => 'Видеоплеер';

  @override
  String get settings_keyboard_image_section => 'Просмотр изображений';

  @override
  String get settings_keyboard_next_tab => 'Следующая вкладка';

  @override
  String get settings_keyboard_previous_tab => 'Предыдущая вкладка';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'Вкладка $number';
  }

  @override
  String get settings_keyboard_first_image => 'Первое изображение';

  @override
  String get settings_keyboard_last_image => 'Последнее изображение';

  @override
  String get settings_keyboard_close_image => 'Закрыть просмотр изображений';

  @override
  String get settings_keyboard_unbind => 'Отвязать сочетание клавиш';

  @override
  String get settings_keyboard_reset_confirm_title =>
      'Сбросить сочетания клавиш?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'Все настраиваемые сочетания клавиш будут заменены значениями по умолчанию.';

  @override
  String get settings_keyboard_reserved =>
      'Это сочетание клавиш зарезервировано браузером или операционной системой.';

  @override
  String get settings_keyboard_tab_reserved =>
      'Клавиша Tab зарезервирована для навигации с помощью клавиатуры.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return 'Сочетание клавиш перемещено из $action.';
  }

  @override
  String get settings_appearance => 'Внешний вид';

  @override
  String get settings_appearance_subtitle => 'Тема и цвета';

  @override
  String get settings_interface => 'Интерфейс';

  @override
  String get settings_interface_subtitle =>
      'Навигация и настройки макета по умолчанию';

  @override
  String get settings_support => 'Поддержка';

  @override
  String get settings_support_subtitle => 'Диагностика и информация';

  @override
  String get settings_develop => 'Разработка';

  @override
  String get settings_develop_subtitle =>
      'Расширенные инструменты и переопределения';

  @override
  String get settings_appearance_title => 'Настройки внешнего вида';

  @override
  String get settings_appearance_theme_mode => 'Режим темы';

  @override
  String get settings_appearance_theme_mode_subtitle =>
      'Выберите, как приложение следует за изменениями яркости';

  @override
  String get settings_appearance_theme_system => 'Системная';

  @override
  String get settings_appearance_theme_light => 'Светлая';

  @override
  String get settings_appearance_theme_dark => 'Темная';

  @override
  String get settings_appearance_primary_color => 'Основной цвет';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Выберите базовый цвет для палитры Material 3';

  @override
  String get settings_appearance_advanced_theming => 'Расширенная темизация';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      'Оптимизация для конкретных типов экранов';

  @override
  String get settings_appearance_true_black => 'Истинный черный (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'Использовать чисто черный фон в темном режиме для экономии заряда батареи на OLED-экранах';

  @override
  String get settings_appearance_custom_hex => 'Пользовательский Hex-цвет';

  @override
  String get settings_appearance_color_hue => 'Цветовой тон';

  @override
  String get settings_appearance_color_saturation => 'Насыщенность';

  @override
  String get settings_appearance_color_brightness => 'Яркость';

  @override
  String get settings_appearance_custom_hex_helper =>
      'Введите 6-значный RGB или 8-значный ARGB-код цвета';

  @override
  String get settings_appearance_font_family => 'Шрифт';

  @override
  String get settings_appearance_font_family_subtitle =>
      'Выберите семейство шрифтов приложения';

  @override
  String get settings_appearance_font_system => 'Системный';

  @override
  String get settings_appearance_font_serif => 'С засечками';

  @override
  String get settings_appearance_font_monospace => 'Моноширинный';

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
      'Глобальный масштаб пользовательского интерфейса';

  @override
  String get settings_appearance_font_size_subtitle =>
      'Пропорционально масштабируйте типографику и интервалы.';

  @override
  String get settings_interface_title => 'Настройки интерфейса';

  @override
  String get settings_interface_language => 'Язык';

  @override
  String get settings_interface_language_subtitle =>
      'Переопределить язык системы по умолчанию';

  @override
  String get settings_interface_app_language => 'Язык приложения';

  @override
  String get settings_interface_navigation => 'Навигация';

  @override
  String get settings_interface_navigation_subtitle =>
      'Видимость глобальных ярлыков навигации';

  @override
  String get settings_interface_show_random =>
      'Показывать кнопки случайной навигации';

  @override
  String get settings_interface_show_random_subtitle =>
      'Включить или отключить плавающие кнопки казино на страницах списков и деталей';

  @override
  String get settings_interface_auto_hide_app_bar =>
      'Скрывать верхнюю панель при прокрутке';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      'Скрывать при прокрутке вниз и снова показывать при прокрутке вверх.';

  @override
  String get settings_interface_show_scene_metadata_section =>
      'Показывать раздел метаданных сцены';

  @override
  String get settings_interface_hide_scene_metadata =>
      'Скрывать метаданные сцены по умолчанию';

  @override
  String get settings_interface_show_scene_progress =>
      'Показывать прогресс воспроизведения';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'Показывать сохранённую позицию воспроизведения под миниатюрами сцен.';

  @override
  String get scene_playback_progress => 'Прогресс воспроизведения';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      'Показывать технические метаданные сцены только после нажатия «Показать метаданные».';

  @override
  String get settings_interface_random_scene_filter =>
      'Учитывать активные фильтры для случайной сцены';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      'Если включено, случайная навигация по сценам использует текущие фильтры сцен.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      'Ориентация, управляемая гравитацией (основные страницы)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'Разрешить основным страницам поворачиваться с помощью датчика устройства. Полноэкранное воспроизведение видео использует собственные настройки ориентации.';

  @override
  String get settings_interface_show_edit => 'Показывать кнопку редактирования';

  @override
  String get settings_interface_show_edit_subtitle =>
      'Включить или отключить кнопку редактирования на странице деталей сцены';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'Использовать настоящее видео сцены в мини-плеере';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      'Показывать живую видеоповерхность вместо скриншота сцены, когда воспроизведение активно.';

  @override
  String get details_show_metadata => 'Показать метаданные';

  @override
  String get settings_interface_entity_image_filtering =>
      'Фильтрация изображений сущностей';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'Выберите, должны ли страницы изображений сущностей соответствовать метаданным изображений или связанным галереям.';

  @override
  String get settings_interface_entity_image_filtering_direct =>
      'Прямая сущность';

  @override
  String get settings_interface_entity_image_filtering_galleries =>
      'Связанные галереи';

  @override
  String get settings_interface_customize_tabs => 'Настройка вкладок';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'Изменить порядок или скрыть элементы меню навигации';

  @override
  String get settings_interface_detail_strips =>
      'Порядок на страницах сведений';

  @override
  String get settings_interface_detail_strips_subtitle =>
      'Изменить порядок горизонтальных рядов на каждой странице сведений';

  @override
  String get settings_interface_scenes_layout => 'Макет сцен';

  @override
  String get settings_interface_scenes_layout_subtitle =>
      'Режим просмотра по умолчанию для сцен';

  @override
  String get settings_interface_galleries_layout => 'Макет галерей';

  @override
  String get settings_interface_galleries_layout_subtitle =>
      'Режим просмотра по умолчанию для галерей';

  @override
  String get settings_interface_max_performer_avatars =>
      'Максимальное количество аватаров исполнителей';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'Максимальное количество аватаров исполнителей, отображаемых в карточке сцены.';

  @override
  String get settings_interface_show_performer_avatars =>
      'Показывать аватары исполнителей';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'Отображать иконки исполнителей на карточках сцен на всех платформах.';

  @override
  String get settings_interface_performer_avatar_size =>
      'Размер аватара исполнителя';

  @override
  String get settings_interface_layout_default => 'Макет по умолчанию';

  @override
  String get settings_interface_layout_default_desc =>
      'Выберите макет по умолчанию для страницы';

  @override
  String get settings_interface_layout_grid => 'Сетка';

  @override
  String get settings_interface_layout_tiktok => 'Бесконечная прокрутка';

  @override
  String get settings_interface_scene_details_layout => 'Макет страницы сцены';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      'Макет страниц сцен, когда хватает места для двух колонок. Кнопка режима кинотеатра в плеере тоже меняет эту настройку.';

  @override
  String get settings_interface_scene_details_two_columns => 'Две колонки';

  @override
  String get scene_view_mode_prompt_title => 'Выберите вид сцен';

  @override
  String get scene_view_mode_prompt_grid_desc =>
      'Сцены в сетке из двух колонок.';

  @override
  String get scene_view_mode_prompt_feed_desc =>
      'По одной сцене в бесконечной ленте с пролистыванием.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'Это можно изменить позже в разделе Настройки › Настройки интерфейса.';

  @override
  String get onboarding_got_it => 'Понятно';

  @override
  String get onboarding_gallery_images_title => 'Просмотр изображений';

  @override
  String get onboarding_gallery_images_button =>
      'Кнопка изображения на панели действий внизу раздела «Галереи» показывает все изображения одним списком.';

  @override
  String get onboarding_gallery_images_button_tv =>
      'Выберите кнопку изображения на панели инструментов вверху раздела «Галереи», чтобы увидеть все изображения одним списком.';

  @override
  String get onboarding_gallery_images_details =>
      'На страницах исполнителей, студий и тегов тоже есть ряд их изображений. Выберите «Посмотреть все», чтобы увидеть остальные.';

  @override
  String get onboarding_gallery_images_tabs =>
      'Предпочитаете изображения галереям? Включите вкладку «Изображения» в Настройки › Интерфейс › Настройка вкладок.';

  @override
  String get onboarding_grid_title => 'Просмотр сцен';

  @override
  String get onboarding_grid_long_press =>
      'Нажмите и удерживайте карточку сцены, чтобы увидеть сведения и действия.';

  @override
  String get onboarding_feed_title => 'Как пользоваться лентой';

  @override
  String get onboarding_feed_long_press =>
      'Нажмите и удерживайте видео для перемотки вперёд. Проведите вверх, не отпуская, чтобы ускорить ещё больше.';

  @override
  String get onboarding_feed_title_tap =>
      'Нажмите на название, чтобы скрыть элементы управления. Нажмите на видео, чтобы вернуть их.';

  @override
  String get onboarding_feed_chevron =>
      'Нажмите на стрелку вверх, чтобы открыть другие действия.';

  @override
  String get onboarding_details_title => 'Просмотр сцены';

  @override
  String get onboarding_details_swipe_title =>
      'Проведите по названию влево или вправо, чтобы перейти к предыдущей или следующей сцене.';

  @override
  String get onboarding_image_title => 'Выберите направление пролистывания';

  @override
  String get settings_develop_reset_onboarding =>
      'Сбросить подсказки первого запуска';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      'Снова показать одноразовые подсказки и выборы.';

  @override
  String get settings_develop_reset_onboarding_done =>
      'Подсказки первого запуска будут показаны снова.';

  @override
  String get settings_interface_grid_columns => 'Колонки сетки';

  @override
  String get settings_interface_image_viewer => 'Просмотр изображений';

  @override
  String get settings_interface_image_viewer_subtitle =>
      'Настроить поведение полноэкранного просмотра изображений';

  @override
  String get settings_interface_swipe_direction =>
      'Направление свайпа в полноэкранном режиме';

  @override
  String get settings_interface_swipe_direction_desc =>
      'Выберите способ перелистывания изображений в полноэкранном режиме';

  @override
  String get settings_interface_swipe_vertical => 'Вертикально';

  @override
  String get settings_interface_swipe_horizontal => 'Горизонтально';

  @override
  String get settings_interface_waterfall_columns => 'Колонки сетки «Водопад»';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'Настройки медиа и галерей для исполнителей по умолчанию';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'Настройки медиа и галерей для студий по умолчанию';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'Настройки медиа и галерей для тегов по умолчанию';

  @override
  String get settings_server_title => 'Настройки сервера';

  @override
  String get settings_server_status => 'Статус подключения';

  @override
  String get settings_server_status_subtitle =>
      'Текущее состояние подключения к настроенному серверу';

  @override
  String get settings_server_details => 'Детали сервера';

  @override
  String get settings_server_details_subtitle =>
      'Настройте адрес и метод аутентификации';

  @override
  String get settings_server_url => 'URL-адрес Stash';

  @override
  String get settings_server_url_helper =>
      'Введите URL-адрес вашего сервера Stash. Если настроен пользовательский путь, укажите его здесь.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'Ошибка входа';

  @override
  String get settings_server_auth_method => 'Метод аутентификации';

  @override
  String get settings_server_allow_self_signed =>
      'Разрешить самоподписанные сертификаты HTTPS';

  @override
  String get settings_server_auth_apikey => 'API-ключ';

  @override
  String get settings_server_auth_password => 'Имя пользователя и пароль';

  @override
  String get settings_server_auth_password_desc =>
      'Рекомендуется: используйте имя пользователя и пароль Stash.';

  @override
  String get settings_server_auth_apikey_desc =>
      'Используйте API-ключ для аутентификации по статическому токену.';

  @override
  String get settings_server_username => 'Имя пользователя';

  @override
  String get settings_server_password => 'Пароль';

  @override
  String get settings_server_login_test => 'Войти и проверить';

  @override
  String get settings_server_test => 'Проверить подключение';

  @override
  String get settings_server_logout => 'Выйти';

  @override
  String get settings_server_clear => 'Очистить настройки';

  @override
  String settings_server_connected(String version) {
    return 'Подключено (Stash $version)';
  }

  @override
  String get settings_server_checking => 'Проверка подключения...';

  @override
  String settings_server_failed(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get settings_server_invalid_url => 'Недопустимый URL сервера';

  @override
  String get settings_server_resolve_error =>
      'Не удалось разрешить URL сервера. Проверьте хост, порт и учетные данные.';

  @override
  String get settings_server_logout_confirm =>
      'Выход выполнен, файлы cookie очищены.';

  @override
  String get settings_server_profile_add => 'Добавить профиль';

  @override
  String get settings_server_profile_edit => 'Изменить профиль';

  @override
  String get settings_server_profile_name => 'Имя профиля';

  @override
  String get settings_server_profile_delete => 'Удалить профиль';

  @override
  String get settings_server_profile_delete_confirm =>
      'Вы уверены, что хотите удалить этот профиль? Это действие нельзя отменить.';

  @override
  String get settings_server_profile_active => 'Активен';

  @override
  String get settings_server_timeout => 'Время ожидания запроса';

  @override
  String get settings_server_timeout_subtitle =>
      'Сколько ждать ответа сервера. Увеличьте, если страницы не загружаются с медленного сервера.';

  @override
  String get settings_server_redirect_check =>
      'Проверять перенаправления видео';

  @override
  String get settings_server_redirect_check_subtitle =>
      'Перед открытием видео проверять, не ведёт ли его адрес на другой сайт, чтобы не отправить туда ваши данные для входа. Отключите, чтобы видео запускались быстрее, но только если доверяете перенаправлениям своего сервера.';

  @override
  String get settings_server_profile_empty => 'Серверные профили не настроены';

  @override
  String get settings_server_profiles => 'Профили сервера';

  @override
  String get settings_server_profiles_subtitle =>
      'Управление несколькими подключениями к серверу Stash';

  @override
  String get settings_server_auth_status_logging_in =>
      'Статус аутентификации: выполняется вход...';

  @override
  String get settings_server_auth_status_logged_in =>
      'Статус аутентификации: вход выполнен';

  @override
  String get settings_server_auth_status_logged_out =>
      'Статус аутентификации: выход выполнен';

  @override
  String get settings_playback_title => 'Настройки воспроизведения';

  @override
  String get settings_playback_behavior => 'Поведение воспроизведения';

  @override
  String get settings_playback_behavior_subtitle =>
      'Настройки воспроизведения и фонового режима по умолчанию';

  @override
  String get settings_playback_feed_random =>
      'Начать Ленту со случайного места';

  @override
  String get settings_playback_feed_random_subtitle =>
      'При воспроизведении сцен в режиме Ленты начинать со случайного места между 0% и 90% длины видео';

  @override
  String get settings_playback_resume_position =>
      'Возобновить с последней игровой позиции';

  @override
  String get settings_playback_resume_position_subtitle =>
      'При открытии видео автоматически возобновляется с того места, на котором вы остановились.';

  @override
  String get settings_playback_controls_auto_hide =>
      'Задержка скрытия элементов управления';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      'Как долго элементы управления видны во время воспроизведения видео.';

  @override
  String get settings_playback_timeout => 'Время ожидания потока';

  @override
  String get settings_playback_timeout_subtitle =>
      'Сколько ждать видеоданных от сервера. Увеличьте, если видео не запускается с медленного сервера. Применяется к следующему открытому видео.';

  @override
  String get settings_playback_swipe_seek =>
      'Чувствительность перемотки свайпом';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      'Насколько перематывается видео при свайпе или перетаскивании. Чем больше значение, тем дальше переход.';

  @override
  String get settings_playback_end_behavior =>
      'Поведение при завершении воспроизведения';

  @override
  String get settings_playback_end_behavior_subtitle =>
      'Что делать, когда текущее воспроизведение заканчивается';

  @override
  String get settings_playback_end_behavior_stop => 'Останавливаться';

  @override
  String get settings_playback_end_behavior_loop => 'Зациклить текущую сцену';

  @override
  String get settings_playback_end_behavior_next =>
      'Воспроизвести следующую сцену';

  @override
  String get settings_playback_autoplay =>
      'Автовоспроизведение следующей сцены';

  @override
  String get settings_playback_autoplay_subtitle =>
      'Автоматически воспроизводить следующую сцену по завершении текущей';

  @override
  String get settings_playback_background => 'Фоновое воспроизведение';

  @override
  String get settings_playback_background_subtitle =>
      'Продолжать воспроизведение звука видео при сворачивании приложения';

  @override
  String get settings_playback_audio_focus =>
      'Пауза при воспроизведении в других приложениях';

  @override
  String get settings_playback_audio_focus_subtitle =>
      'Приостанавливать StashFlow, когда другое приложение получает аудиофокус. Отключите для одновременного воспроизведения.';

  @override
  String get settings_playback_system_controls =>
      'Системные элементы управления';

  @override
  String get settings_playback_system_controls_subtitle =>
      'Показывать воспроизведение в шторке уведомлений и на экране блокировки и принимать кнопки гарнитуры. Если отключить, Android может остановить фоновое воспроизведение.';

  @override
  String get settings_playback_auto_pip => '«Картинка в картинке» при выходе';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'Если выйти из StashFlow во время воспроизведения сцены, просмотр продолжится в окне «картинка в картинке». При возврате откроется прежняя страница.';

  @override
  String get settings_playback_subtitles => 'Настройки субтитров';

  @override
  String get settings_playback_subtitles_subtitle =>
      'Автоматическая загрузка и внешний вид';

  @override
  String get settings_playback_subtitle_lang => 'Язык субтитров по умолчанию';

  @override
  String get player_stream_resolution => 'Разрешение';

  @override
  String get player_stream_original => 'Оригинал';

  @override
  String get player_stream_source => 'Источник потока';

  @override
  String get player_stream_direct => 'Прямой';

  @override
  String get settings_playback_stream_source => 'Источник потока по умолчанию';

  @override
  String get settings_playback_stream_source_subtitle =>
      'Используется при запуске; иначе Прямой';

  @override
  String get settings_playback_stream_resolution => 'Разрешение по умолчанию';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'Для перекодированных источников; если недоступно, используется ближайшее меньшее';

  @override
  String get settings_playback_subtitle_lang_subtitle =>
      'Автозагрузка при наличии';

  @override
  String get settings_playback_subtitle_size => 'Размер шрифта субтитров';

  @override
  String get settings_playback_subtitle_pos =>
      'Вертикальное положение субтитров';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '$percent% снизу';
  }

  @override
  String get settings_playback_subtitle_align =>
      'Выравнивание текста субтитров';

  @override
  String get settings_playback_subtitle_align_subtitle =>
      'Выравнивание для многострочных субтитров';

  @override
  String get settings_playback_seek_double_tap =>
      'Двойное нажатие влево/вправо для перемотки на 10с';

  @override
  String get settings_playback_seek_drag =>
      'Перетаскивание временной шкалы для перемотки';

  @override
  String get settings_playback_gravity_orientation =>
      'Ориентация, управляемая гравитацией';

  @override
  String get settings_playback_open_fullscreen =>
      'Открывать сцены в полноэкранном режиме';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      'Открывать выбранные и случайные сцены в полноэкранном режиме. Переходы назад и вперёд сохраняют текущий вид.';

  @override
  String get settings_playback_controls_layout => 'Элементы управления плеером';

  @override
  String get settings_playback_controls_layout_subtitle =>
      'Выберите, какие кнопки плеера показывать, их порядок и расположение';

  @override
  String get settings_playback_controls_inline => 'Встроенный';

  @override
  String get settings_playback_controls_fullscreen => 'Полноэкранный';

  @override
  String get settings_playback_controls_bottom => 'Нижняя панель';

  @override
  String get settings_playback_controls_top_right => 'Справа вверху';

  @override
  String get player_control_playlist => 'Плейлист';

  @override
  String get player_control_theater => 'Режим кинотеатра';

  @override
  String get scene_details_pull_fullscreen => 'Потяните для полного экрана';

  @override
  String get scene_details_release_fullscreen => 'Отпустите для полного экрана';

  @override
  String get player_control_volume => 'Громкость';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'Разрешить поворот между совпадающими ориентациями с помощью датчика устройства (например, переворачивать альбомную ориентацию влево/вправо).';

  @override
  String get settings_playback_subtitle_lang_none_disabled => 'Нет (Отключено)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one =>
      'Авто (если только один)';

  @override
  String get settings_playback_subtitle_lang_english => 'Английский';

  @override
  String get settings_playback_subtitle_lang_chinese => 'Китайский';

  @override
  String get settings_playback_subtitle_lang_german => 'Немецкий';

  @override
  String get settings_playback_subtitle_lang_french => 'Французский';

  @override
  String get settings_playback_subtitle_lang_spanish => 'Испанский';

  @override
  String get settings_playback_subtitle_lang_italian => 'Итальянский';

  @override
  String get settings_playback_subtitle_lang_japanese => 'Японский';

  @override
  String get settings_playback_subtitle_lang_korean => 'Корейский';

  @override
  String get settings_playback_subtitle_align_left => 'Слева';

  @override
  String get settings_playback_subtitle_align_center => 'По центру';

  @override
  String get settings_playback_subtitle_align_right => 'Справа';

  @override
  String get settings_support_title => 'Поддержка';

  @override
  String get settings_support_diagnostics =>
      'Диагностика и информация о проекте';

  @override
  String get settings_support_diagnostics_subtitle =>
      'Открыть журналы работы или перейти в репозиторий за помощью.';

  @override
  String get settings_support_update_available => 'Доступно обновление';

  @override
  String get settings_support_update_available_subtitle =>
      'На GitHub доступна более новая версия';

  @override
  String settings_support_update_to(String version) {
    return 'Обновить до $version';
  }

  @override
  String get settings_support_update_to_subtitle =>
      'Вас ждут новые функции и улучшения.';

  @override
  String get settings_support_update_channel => 'Канал обновлений';

  @override
  String get settings_support_update_channel_subtitle =>
      'Какие выпуски отслеживает встроенная проверка обновлений';

  @override
  String get settings_support_update_channel_stable => 'Стабильный';

  @override
  String get settings_support_update_channel_nightly => 'Ночной';

  @override
  String get settings_develop_force_update_dialog =>
      'Всегда показывать окно обновления при запуске';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      'Показывать окно обновления при каждом запуске, даже если версия актуальна';

  @override
  String get settings_support_about => 'О программе';

  @override
  String get settings_support_about_subtitle =>
      'Информация о проекте и исходном коде';

  @override
  String get settings_support_version => 'Версия';

  @override
  String get settings_support_version_loading =>
      'Загрузка информации о версии...';

  @override
  String get settings_support_version_unavailable =>
      'Информация о версии недоступна';

  @override
  String get settings_support_github => 'Репозиторий GitHub';

  @override
  String get settings_support_github_subtitle =>
      'Просмотр исходного кода и сообщение об ошибках';

  @override
  String get settings_support_github_error =>
      'Не удалось открыть ссылку на GitHub';

  @override
  String get settings_support_issues => 'Сообщить о проблеме';

  @override
  String get settings_support_issues_subtitle =>
      'Помогите улучшить StashFlow, сообщая об ошибках.';

  @override
  String get settings_develop_title => 'Разработка';

  @override
  String get settings_develop_enable_logging =>
      'Включить отладочное логирование';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'Записывать логи приложения для устранения неполадок';

  @override
  String get settings_develop_save_error_logs =>
      'Автосохранение лога при ошибках сервера';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      'Сохранять лог, предшествующий каждой ошибке, в защищённом хранилище, оставляя 20 последних. Требуется отладочное логирование.';

  @override
  String get settings_develop_clear_error_logs =>
      'Очистить сохранённые логи ошибок сервера';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      'Удалить все сохранённые логи из защищённого хранилища.';

  @override
  String get settings_develop_clear_error_logs_done =>
      'Сохранённые логи удалены.';

  @override
  String get settings_develop_clear_error_logs_failed =>
      'Не удалось удалить сохранённые логи.';

  @override
  String get settings_develop_error_log_lines =>
      'Сколько строк сохранять до ошибки';

  @override
  String get settings_develop_saved_error_logs =>
      'Сохранённые логи ошибок сервера';

  @override
  String get settings_develop_no_saved_error_logs =>
      'Нет сохранённых логов ошибок сервера.';

  @override
  String get settings_develop_saved_error_logs_failed =>
      'Не удалось прочитать сохранённые логи.';

  @override
  String get settings_develop_diagnostics => 'Инструменты диагностики';

  @override
  String get settings_develop_diagnostics_subtitle =>
      'Устранение неполадок и производительность';

  @override
  String get settings_develop_video_debug =>
      'Показывать отладочную информацию видео';

  @override
  String get settings_develop_video_debug_subtitle =>
      'Отображать технические детали воспроизведения поверх видеоплеера.';

  @override
  String get settings_develop_log_viewer => 'Просмотр журнала отладки';

  @override
  String get settings_develop_log_viewer_subtitle =>
      'Открыть просмотр журналов приложения в реальном времени.';

  @override
  String get settings_develop_logs_copied => 'Логи скопированы в буфер обмена';

  @override
  String get settings_develop_no_logs =>
      'Журналы отсутствуют. Взаимодействуйте с приложением, чтобы собрать логи.';

  @override
  String get settings_server_auth_basic => 'Базовая аутентификация';

  @override
  String get settings_server_auth_bearer => 'Токен носителя';

  @override
  String get settings_server_auth_basic_desc =>
      'Отправляет заголовок \'Authorization: Basic <base64(user:pass)>\'.';

  @override
  String get settings_server_auth_bearer_desc =>
      'Отправляет заголовок \'Authorization: Bearer <token>\'.';

  @override
  String get common_edit => 'Редактировать';

  @override
  String get common_resolution => 'Разрешение';

  @override
  String get common_orientation => 'Ориентация';

  @override
  String get common_landscape => 'Альбомная';

  @override
  String get common_portrait => 'Портретная';

  @override
  String get common_square => 'Квадрат';

  @override
  String get performers_filter_saved =>
      'Параметры фильтра сохранены как по умолчанию';

  @override
  String get images_title => 'Изображения';

  @override
  String get images_filter_title => 'Фильтровать изображения';

  @override
  String get images_filter_saved => 'Настройки фильтра сохранены по умолчанию';

  @override
  String get images_sort_title => 'Сортировать изображения';

  @override
  String get images_sort_saved =>
      'Параметры сортировки сохранены как по умолчанию';

  @override
  String get image_rating_updated => 'Рейтинг изображения обновлен.';

  @override
  String get gallery_rating_updated => 'Рейтинг галереи обновлен.';

  @override
  String get common_image => 'Изображение';

  @override
  String get common_gallery => 'Галерея';

  @override
  String get images_gallery_rating_unavailable =>
      'Рейтинг галереи доступен только при просмотре галереи.';

  @override
  String images_rating(String rating) {
    return 'Рейтинг: $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'Отфильтровано по галерее';

  @override
  String get images_slideshow_need_two =>
      'Требуется как минимум 2 изображения для слайд-шоу.';

  @override
  String get images_slideshow_start_title => 'Запустить слайд-шоу';

  @override
  String images_slideshow_interval(num seconds) {
    return 'Интервал: $secondsс';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'Переход: $msмс';
  }

  @override
  String get common_forward => 'Вперед';

  @override
  String get common_backward => 'Назад';

  @override
  String get images_slideshow_loop_title => 'Зациклить слайд-шоу';

  @override
  String get common_cancel => 'Отмена';

  @override
  String get common_start => 'Начать';

  @override
  String get common_done => 'Готово';

  @override
  String get settings_keybind_assign_shortcut => 'Назначить сочетание клавиш';

  @override
  String get settings_keybind_press_any => 'Нажмите любую комбинацию клавиш...';

  @override
  String get scenes_select_tags => 'Выбрать теги';

  @override
  String get scenes_no_scrapers => 'Нет доступных скрейперов';

  @override
  String get scenes_select_scraper => 'Выбрать скрейпер';

  @override
  String get scenes_no_results_found => 'Результаты не найдены';

  @override
  String get scenes_select_result => 'Выбрать результат';

  @override
  String scenes_scrape_failed(String error) {
    return 'Сбор данных не удался: $error';
  }

  @override
  String get scenes_updated_successfully => 'Сцена успешно обновлена';

  @override
  String scenes_update_failed(String error) {
    return 'Не удалось обновить сцену: $error';
  }

  @override
  String get scenes_edit_title => 'Редактировать сцену';

  @override
  String get scenes_field_studio => 'Студия';

  @override
  String get scenes_field_tags => 'Теги';

  @override
  String get scenes_field_urls => 'Ссылки';

  @override
  String get scenes_edit_performer => 'Редактировать исполнителя';

  @override
  String get scenes_edit_studio => 'Редактировать студию';

  @override
  String get common_no_title => 'Без названия';

  @override
  String get scenes_select_studio => 'Выбрать студию';

  @override
  String get scenes_select_performers => 'Выбрать исполнителей';

  @override
  String get scenes_unmatched_scraped_tags =>
      'Несопоставленные полученные теги';

  @override
  String get scenes_unmatched_scraped_performers =>
      'Несопоставленные полученные исполнители';

  @override
  String get scenes_no_matching_performer_found =>
      'Не найден подходящий исполнитель в библиотеке';

  @override
  String get common_unknown => 'Неизвестно';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'ID студии: $id';
  }

  @override
  String get tags_search_placeholder => 'Поиск тегов...';

  @override
  String get scenes_duration_short => '< 5 мин.';

  @override
  String get scenes_duration_medium => '5-20 мин.';

  @override
  String get scenes_duration_long => '> 20 мин.';

  @override
  String get details_scene_fingerprint_query => 'Запрос отпечатка сцены';

  @override
  String get scenes_available_scrapers => 'Доступные скрейперы';

  @override
  String get scrape_results_existing => 'Существующие результаты';

  @override
  String get scrape_results_scraped => 'Полученные результаты';

  @override
  String get stats_refresh_statistics => 'Обновить статистику';

  @override
  String get stats_library_stats => 'Статистика библиотеки';

  @override
  String get stats_stash_glance => 'Ваш тайник с первого взгляда';

  @override
  String get stats_content => 'Содержание';

  @override
  String get stats_organization => 'Организация';

  @override
  String get stats_activity => 'Активность';

  @override
  String get stats_scenes => 'Сцены';

  @override
  String get stats_galleries => 'Галереи';

  @override
  String get stats_performers => 'Исполнители';

  @override
  String get stats_studios => 'Студии';

  @override
  String get stats_groups => 'Группы';

  @override
  String get stats_tags => 'Теги';

  @override
  String get stats_total_plays => 'Всего игр';

  @override
  String stats_unique_items(int count) {
    return '$count уникальных элементов';
  }

  @override
  String get stats_total_o_count => 'Общее количество O';

  @override
  String get cast_airplay_pairing => 'Сопряжение AirPlay';

  @override
  String get cast_enter_pin =>
      'Введите 4-значный PIN-код, показанный на вашем телевизоре.';

  @override
  String get cast_pair => 'Пара';

  @override
  String cast_connecting_to(String deviceName) {
    return 'Подключение к $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return 'Трансляция на $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'Сбой сопряжения: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'Не удалось начать трансляцию: $error';
  }

  @override
  String get cast_searching => 'Ищем устройства...';

  @override
  String get cast_cast_to_device => 'Трансляция на устройство';

  @override
  String get settings_storage_images => 'Изображения';

  @override
  String get settings_storage_videos => 'Видео';

  @override
  String get settings_storage_database => 'База данных';

  @override
  String get settings_storage_clearing_image => 'Очистка кэша изображений...';

  @override
  String get settings_storage_clearing_video => 'Очистка видеокеша...';

  @override
  String get settings_storage_clearing_database =>
      'Очистка кэша базы данных...';

  @override
  String get settings_storage_cleared_image => 'Кэш изображений очищен.';

  @override
  String get settings_storage_cleared_video => 'Кэш видео очищен.';

  @override
  String get settings_storage_cleared_database => 'Кэш базы данных очищен';

  @override
  String get settings_storage_clear => 'Прозрачный';

  @override
  String get settings_storage_error_loading => 'Ошибка загрузки размеров.';

  @override
  String settings_storage_mb(num value) {
    return '$value MB';
  }

  @override
  String settings_storage_gb(num value) {
    return '$value GB';
  }

  @override
  String get settings_storage_100_mb => '100 МБ';

  @override
  String get settings_storage_500_mb => '500 МБ';

  @override
  String get settings_storage_1_gb => '1 ГБ';

  @override
  String get settings_storage_2_gb => '2 ГБ';

  @override
  String get settings_storage_unlimited => 'Безлимитный';

  @override
  String get settings_storage_limits => 'Пределы';

  @override
  String get settings_storage_limits_subtitle =>
      'Установить максимальные размеры кэша';

  @override
  String get settings_storage_max_image_cache =>
      'Максимальный кэш изображений (МБ)';

  @override
  String get settings_storage_max_video_cache => 'Макс. видеокэш (МБ)';

  @override
  String get settings_storage => 'Хранилище и кэш';

  @override
  String get settings_storage_usage => 'Использование диска';

  @override
  String get settings_storage_usage_subtitle => 'Место, занятое кэшем';

  @override
  String get settings_storage_subtitle =>
      'Управление кэшем и лимитами хранилища';

  @override
  String get performers_field_name => 'Имя';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => 'Подробности';

  @override
  String get performers_field_birth_year => 'Год рождения';

  @override
  String get performers_field_age => 'Возраст';

  @override
  String get performers_field_death_year => 'Год смерти';

  @override
  String get performers_field_scene_count => 'Количество сцен';

  @override
  String get performers_field_image_count => 'Количество изображений';

  @override
  String get performers_field_gallery_count => 'Количество галерей';

  @override
  String get performers_field_play_count => 'Количество воспроизведений';

  @override
  String get performers_field_o_counter => 'О-счетчик';

  @override
  String get performers_field_tag_count => 'Количество тегов';

  @override
  String get performers_field_created_at => 'Создано';

  @override
  String get performers_field_updated_at => 'Обновлено';

  @override
  String get galleries_field_title => 'Название';

  @override
  String get galleries_field_details => 'Подробности';

  @override
  String get galleries_field_date => 'Дата';

  @override
  String get galleries_field_performer_age => 'Возраст исполнителя';

  @override
  String get galleries_field_performer_count => 'Количество исполнителей';

  @override
  String get galleries_field_tag_count => 'Количество тегов';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'Путь';

  @override
  String get galleries_field_checksum => 'Контрольная сумма';

  @override
  String get galleries_field_image_count => 'Количество изображений';

  @override
  String get galleries_field_file_count => 'Количество файлов';

  @override
  String get galleries_field_created_at => 'Создано';

  @override
  String get galleries_field_updated_at => 'Обновлено';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'Название';

  @override
  String get images_field_details => 'Подробности';

  @override
  String get images_field_path => 'Путь';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'Количество файлов';

  @override
  String get images_field_o_counter => 'О-счетчик';

  @override
  String get studios_field_name => 'Название';

  @override
  String get studios_field_details => 'Подробности';

  @override
  String get studios_field_aliases => 'Псевдонимы';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'Количество тегов';

  @override
  String get studios_field_scene_count => 'Количество сцен';

  @override
  String get studios_field_image_count => 'Количество изображений';

  @override
  String get studios_field_gallery_count => 'Количество галерей';

  @override
  String get studios_field_sub_studio_count => 'Количество подстудий';

  @override
  String get studios_field_created_at => 'Создано';

  @override
  String get studios_field_updated_at => 'Обновлено';

  @override
  String get scenes_field_performer_age => 'Возраст исполнителя';

  @override
  String get scenes_field_performer_count => 'Количество исполнителей';

  @override
  String get scenes_field_tag_count => 'Количество тегов';

  @override
  String get scenes_field_code => 'Код';

  @override
  String get scenes_field_details => 'Подробности';

  @override
  String get scenes_field_director => 'Режиссер';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => 'Дата';

  @override
  String get scenes_field_path => 'Путь';

  @override
  String get scenes_field_captions => 'Субтитры';

  @override
  String get scenes_field_duration => 'Продолжительность (секунды)';

  @override
  String get scenes_field_bitrate => 'Битрейт';

  @override
  String get scenes_field_video_codec => 'Видео кодек';

  @override
  String get scenes_field_audio_codec => 'Аудио кодек';

  @override
  String get scenes_field_framerate => 'Частота кадров';

  @override
  String get scenes_field_file_count => 'Количество файлов';

  @override
  String get scenes_field_play_count => 'Количество воспроизведений';

  @override
  String get scenes_field_play_duration => 'Длительность воспроизведения';

  @override
  String get scenes_field_o_counter => 'О-счетчик';

  @override
  String get scenes_field_last_played_at => 'Последнее воспроизведение';

  @override
  String get scenes_field_resume_time => 'Время возобновления';

  @override
  String get scenes_field_interactive_speed => 'Интерактивная скорость';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Количество ID Stash';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'Контрольная сумма';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => 'Создано';

  @override
  String get scenes_field_updated_at => 'Обновлено';

  @override
  String get cast_stopped_resuming_locally =>
      'Трансляция остановлена, возобновление локально';

  @override
  String get cast_stop_casting => 'Остановить трансляцию';

  @override
  String get cast_cast => 'Транслировать';

  @override
  String get common_add => 'Добавить';

  @override
  String get common_remove => 'Удалить';

  @override
  String get common_clear => 'Очистить';

  @override
  String get common_download => 'Скачать';

  @override
  String get common_star => 'Звезда';

  @override
  String get settings_interface_card_title_font_size =>
      'Размер шрифта заголовка карточки';

  @override
  String get common_hint_date => 'ГГГГ-ММ-ДД';

  @override
  String get common_hint_url => 'https://...';

  @override
  String get common_hint_hex => 'FF0F766E';

  @override
  String common_px(int value) {
    return '$value пкс';
  }

  @override
  String common_pt(int value) {
    return '$value пт';
  }

  @override
  String common_percent(int value) {
    return '$value%';
  }

  @override
  String get saving_video => 'Сохранение в галерею...';

  @override
  String get saved_to_album => 'Сохранено в альбом StashFlow';

  @override
  String gallery_error(String message) {
    return 'Ошибка галереи: $message';
  }

  @override
  String failed_to_save(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get saving_image => 'Сохранение изображения...';

  @override
  String common_select(String label) {
    return 'Выберите $label';
  }

  @override
  String common_saved_to(String path) {
    return 'Сохранено в $path';
  }

  @override
  String get recent_searches => 'Недавние поиски';

  @override
  String get initializing_player => 'Инициализация плеера...';

  @override
  String get sort_scenes => 'Сортировать сцены';

  @override
  String get failed_to_load_tap_to_retry =>
      'Не удалось загрузить. Нажмите, чтобы повторить.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      'Хотите посетить страницу релиза, чтобы скачать его?';

  @override
  String get to_get_started_configure_stash_server =>
      'Для начала вам необходимо настроить данные подключения к серверу Stash.';

  @override
  String get loading => 'Загрузка';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => 'Фильтры исполнителей';

  @override
  String get update_download_install_prompt =>
      'Скачайте и установите её сейчас или откройте страницу релиза, чтобы узнать подробности.';

  @override
  String get update_download_and_install => 'Скачать и установить';

  @override
  String get update_downloading => 'Загрузка обновления…';

  @override
  String update_downloading_progress(int percent) {
    return 'Загрузка обновления… $percent%';
  }

  @override
  String get update_ready_to_install => 'Обновление готово к установке.';

  @override
  String get update_install => 'Установить';

  @override
  String get update_install_permission_required =>
      'Разрешите StashFlow устанавливать неизвестные приложения, затем вернитесь сюда, чтобы продолжить.';

  @override
  String get update_download_failed =>
      'Не удалось скачать обновление. Проверьте подключение и повторите попытку.';

  @override
  String get update_install_failed =>
      'Не удалось открыть системный установщик.';

  @override
  String update_available(String version) {
    return 'Доступна новая версия StashFlow ($version).';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'Не удалось обновить избранное: $error';
  }

  @override
  String get scene_info_id => 'Идентификатор сцены';

  @override
  String get scene_info_original_file_path => 'Исходный путь к файлу';

  @override
  String get scene_info_resume_time => 'Время возобновления';

  @override
  String get scene_info_play_duration => 'Продолжительность воспроизведения';

  @override
  String get scene_info_urls => 'URL-адреса';

  @override
  String get scene_info_resolution => 'Разрешение';

  @override
  String get scene_info_bitrate => 'Битрейт';

  @override
  String get scene_info_frame_rate => 'Частота кадров';

  @override
  String get scene_info_format => 'Формат';

  @override
  String get scene_info_video_codec => 'Видеокодек';

  @override
  String get scene_info_audio_codec => 'Аудиокодек';

  @override
  String get scene_info_stream => 'Транслировать';

  @override
  String get scene_info_preview => 'Предварительный просмотр';

  @override
  String get scene_info_preview_unavailable =>
      'Видео предварительного просмотра недоступно';

  @override
  String get scene_info_screenshot => 'Скриншот';

  @override
  String get scene_info_cover => 'Обложка';

  @override
  String get scene_info_caption => 'Подпись';

  @override
  String get scene_info_vtt => 'ВТТ';

  @override
  String get scene_info_sprite => 'Спрайт';

  @override
  String get scene_info_technical => 'Технический';

  @override
  String scene_studio_id(String id) {
    return 'Идентификатор: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Звезды',
      one: '1 звезда',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow не удалось запустить';

  @override
  String get main_startup_failed_desc =>
      'Служба запуска завершилась сбоем до того, как приложение смогло завершить инициализацию.Перезапустите приложение после проверки диагностики.';

  @override
  String common_searching_for(String query) {
    return 'Поиск: \"$query\"';
  }

  @override
  String get cast_device => 'Устройство';

  @override
  String get auth_enter_passcode => 'Введите свой пароль, чтобы продолжить.';

  @override
  String get auth_unlock => 'Разблокировать';

  @override
  String get auth_incorrect_passcode => 'Неправильный пароль';

  @override
  String get auth_app_locked => 'Приложение заблокировано';

  @override
  String get settings_security_passcode => 'Код доступа';

  @override
  String get settings_security_passcode_configured => 'Настроено';

  @override
  String get settings_security_passcode_not_configured => 'Не настроено';

  @override
  String get settings_security_passcode_saved => 'Код доступа сохранен.';

  @override
  String get settings_security_passcode_removed => 'Код доступа удален.';

  @override
  String get settings_security_enable_app_lock =>
      'Включить блокировку приложения';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'Требовать пароль при возобновлении/запуске приложения.';

  @override
  String get settings_security_lock_on_launch =>
      'Блокировка запуска приложения';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'Запросите пароль сразу после открытия приложения.';

  @override
  String get settings_security_biometric_unlock => 'Разблокировка по биометрии';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      'Используйте отпечаток пальца или распознавание лица. Код доступа остаётся запасным вариантом.';

  @override
  String get auth_use_biometrics => 'Использовать биометрию';

  @override
  String get auth_biometric_reason => 'Разблокировать StashFlow';

  @override
  String get settings_security_background_lock_timer =>
      'Таймер блокировки фона';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'Как долго приложение может оставаться в фоновом режиме перед блокировкой.';

  @override
  String get settings_security_recents_preview =>
      'Превью в недавних приложениях';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Что Android показывает для StashFlow на экране недавних приложений.';

  @override
  String get settings_security_recents_hidden => 'Скрыто';

  @override
  String get settings_security_recents_blurred => 'Размыто';

  @override
  String get settings_security_recents_normal => 'Обычное';

  @override
  String get settings_security_set_passcode => 'Установить пароль';

  @override
  String get settings_security_passcode_prompt => 'Код доступа (4–8 цифр)';

  @override
  String get settings_security_confirm_passcode => 'Подтверждать';

  @override
  String get settings_security_error_numeric =>
      'Используйте только цифры длиной 4–8.';

  @override
  String get settings_security_error_mismatch => 'Пароли не совпадают.';

  @override
  String get common_change => 'Изменять';

  @override
  String get common_set => 'Набор';

  @override
  String get common_immediately => 'Немедленно';

  @override
  String common_sec(int value) {
    return '$value сек.';
  }

  @override
  String common_min(int value) {
    return '$value мин.';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => 'Безопасность';

  @override
  String get settings_security_subtitle =>
      'Настройки блокировки приложения и пароля';

  @override
  String get settings_security_app_lock => 'Блокировка приложения';

  @override
  String get settings_security_app_lock_subtitle =>
      'Защитите доступ с помощью пароля после фонового режима.';

  @override
  String get common_saved_filters => 'Сохраненные фильтры';

  @override
  String get tools => 'Инструменты';

  @override
  String get tools_section_subtitle =>
      'Рабочие процессы обслуживания и метаданных для сцен.';

  @override
  String get tools_scene_deduplication_subtitle =>
      'Поиск и управление дубликатами сцен.';

  @override
  String get tools_scene_tagger_subtitle =>
      'Скрапинг страниц текущих сцен с помощью Stash-box.';

  @override
  String get preset_deleted => 'Предустановка удалена.';

  @override
  String get delete_preset => 'Удалить предустановку';

  @override
  String get common_delete => 'Удалить';

  @override
  String get save_preset => 'Сохранить предустановку';

  @override
  String get no_saved_presets => 'Нет сохраненных пресетов';

  @override
  String get scene_tagger => 'Теги сцен';

  @override
  String get scene_tagger_current_page => 'Текущая страница';

  @override
  String get scene_tagger_random_unorganized => 'Неупорядоченные вперемешку';

  @override
  String get scene_tagger_hide_unmatched => 'Скрыть сцены без совпадений';

  @override
  String scene_tagger_create_performers(String names) {
    return 'При применении создать отсутствующих исполнителей: $names';
  }

  @override
  String get scene_tagger_status => 'Статус';

  @override
  String get scene_tagger_no_match => 'Совпадений не найдено';

  @override
  String get scene_tool_scroll_for_more =>
      'Прокрутите, чтобы увидеть все настройки';

  @override
  String get page_size => 'Размер страницы';

  @override
  String get mode => 'Режим';

  @override
  String get sort => 'Сортировка';

  @override
  String get desc => 'Убыв.';

  @override
  String get asc => 'По возрастанию';

  @override
  String get filter => 'Фильтр';

  @override
  String get load_preset => 'Загрузить пресет';

  @override
  String get preset => 'Предустановка';

  @override
  String get stash_box_scraper => 'Скребок для тайника';

  @override
  String get start_tagging => 'Начать отмечать';

  @override
  String get stop => 'Остановить';

  @override
  String get open_scene => 'Открыть сцену';

  @override
  String get skip => 'Пропускать';

  @override
  String get apply => 'Применить';

  @override
  String get selected => 'Выбрано';

  @override
  String get select => 'Выбрать';

  @override
  String get preview => 'Предварительный просмотр';

  @override
  String get delete_scene => 'Удалить сцену';

  @override
  String get metadata_only => 'Только метаданные';

  @override
  String get files => 'Файлы';

  @override
  String get scene_deleted => 'Сцена удалена';

  @override
  String get delete_metadata => 'Удалить метаданные';

  @override
  String get delete_files => 'Удалить файлы';

  @override
  String get scene_deduplication => 'Дедупликация сцены';

  @override
  String get no_duplicates_found => 'Дубликатов не обнаружено.';

  @override
  String get search_accuracy => 'Точность поиска';

  @override
  String get duration_difference => 'Разница в продолжительности';

  @override
  String get only_select_matching_codecs =>
      'Выбирайте только соответствующие кодеки';

  @override
  String get select_scenes => 'Выберите сцены';

  @override
  String get all_but_largest_resolution =>
      'Все, кроме самого большого разрешения';

  @override
  String get all_but_largest_file => 'Все, кроме самого большого файла';

  @override
  String get all_but_oldest => 'Все, кроме самого старого';

  @override
  String get all_but_youngest => 'Все, кроме самого нового';

  @override
  String get select_none => 'Ничего не выбирать';

  @override
  String get merge => 'Объединить';

  @override
  String get previous_page => 'Предыдущая страница';

  @override
  String get next_page => 'Следующая страница';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'Страница $page из $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return 'Результат $index из $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return 'Удалить \"$name\"? Это действие невозможно отменить.';
  }

  @override
  String get enter_preset_name => 'Введите имя пресета';

  @override
  String get delete_scene_confirm =>
      'Вы уверены, что хотите удалить эту сцену?';

  @override
  String delete_selected_count(int selectedCount) {
    return 'Удалить выбранное ($selectedCount)';
  }

  @override
  String get saved_presets => 'Сохранённые пресеты';

  @override
  String get current_settings => 'Текущие настройки';

  @override
  String get available_presets => 'Доступные пресеты';

  @override
  String get existing_names_are_overwritten =>
      'Существующие имена будут перезаписаны';

  @override
  String get active_settings_saved_server =>
      'Текущие активные настройки будут сохранены на сервере.';

  @override
  String failed_to_save_filter(String error) {
    return 'Не удалось сохранить фильтр: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'Не удалось удалить пресет: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return 'Сортировка: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'Фильтры: $count';
  }

  @override
  String search_label(String query) {
    return 'Поиск: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'Не удалось загрузить пресеты: $error';
  }

  @override
  String saved_item(String item) {
    return 'Сохранено: $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Не удалось загрузить Stash Boxes: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return 'Удалить $count сцен?';
  }

  @override
  String get delete_scenes_help =>
      'Выберите, удалить только метаданные Stash или также удалить файлы сцен и созданные вспомогательные файлы.';

  @override
  String deleted_n_scenes(int count) {
    return 'Удалено сцен: $count';
  }

  @override
  String delete_failed_error(String error) {
    return 'Ошибка удаления: $error';
  }

  @override
  String get configuration => 'Конфигурация';

  @override
  String missing_phashes_for_scenes(int count) {
    return 'Отсутствуют phash для $count сцен. Пожалуйста, запустите задачу генерации phash.';
  }

  @override
  String get merge_editing_not_wired =>
      'Редактирование слияния в StashFlow пока не подключено.';

  @override
  String duplicate_sets_count(int count) {
    return '$count наборов дубликатов';
  }

  @override
  String duplicate_set_number(int number) {
    return 'Набор дубликатов $number';
  }

  @override
  String resolution_dimensions(int width, int height) {
    return '${width}x$height';
  }

  @override
  String duration_seconds_format(String seconds) {
    return '$secondsс';
  }

  @override
  String bitrate_bps(int bitrate) {
    return '$bitrate бит/с';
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
      other: '$countString тегов',
      one: '1 тег',
      zero: 'нет тегов',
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
      other: '$countString групп',
      one: '1 группа',
      zero: 'нет групп',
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
      other: '$countString маркеров',
      one: '1 маркер',
      zero: 'нет маркеров',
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
      other: '$countString галерей',
      one: '1 галерея',
      zero: 'нет галерей',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return 'Проверено: $checked • совпадений: $matches';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return 'Сцен на этой странице: $count';
  }

  @override
  String get no_matched_scenes_yet => 'Пока нет совпавших сцен.';

  @override
  String get no_scenes_match_configuration =>
      'Нет сцен, соответствующих этой конфигурации.';

  @override
  String scene_tagger_checked_count(int count) {
    return 'Проверено: $count';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip =>
      'Удерживайте для статистики библиотеки';

  @override
  String get scene_details_marker_created => 'Маркер создан';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'Не удалось создать маркер: $error.';
  }

  @override
  String get scene_details_delete_marker_title => 'Удалить маркеры';

  @override
  String scene_details_delete_marker_content(String title) {
    return 'Удалить маркер \"$title\"?';
  }

  @override
  String get scene_details_marker_deleted => 'Маркер удален.';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'Не удалось удалить маркер: $error.';
  }

  @override
  String get scene_details_add_marker => 'Добавить маркер';

  @override
  String get scene_details_create_marker => 'Создавать';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'Удалить маркер $title';
  }

  @override
  String get scenes_page_markers_tooltip => 'Маркеры';

  @override
  String get auto_marker_name => 'Имя маркера';

  @override
  String get auto_missing_field => 'Отсутствует поле';

  @override
  String get filter_markers_title => 'Фильтровать маркеры';

  @override
  String get marker_title => 'Маркер';

  @override
  String get duration_title => 'Продолжительность';

  @override
  String get scene_title => 'Сцена';

  @override
  String get dates_title => 'Даты';

  @override
  String get created_at_title => 'Создано в';

  @override
  String get updated_at_title => 'Обновлено в';

  @override
  String get scene_date_title => 'Дата сцены';

  @override
  String get scene_created_at_title => 'Сцена создана в';

  @override
  String get scene_updated_at_title => 'Сцена обновлена ​​в';

  @override
  String get organized_title => 'Организованный';

  @override
  String get interactive_title => 'Интерактивный';

  @override
  String get scraped_metadata_title => 'Удаленные метаданные';

  @override
  String get local_scene_title => 'Местная сцена';

  @override
  String get sort_markers_title => 'Сортировка маркеров';

  @override
  String get markers_title => 'Маркеры';

  @override
  String get sub_group_count_title => 'Количество подгрупп';

  @override
  String get markers_browsing_mode_subtitle =>
      'Режим просмотра по умолчанию для маркеров';

  @override
  String get stats_subtitle_0_gb => '0,00 ГБ';

  @override
  String get stats_subtitle_0_unique_items => '0 уникальных предметов';

  @override
  String get markers_search_hint => 'Маркеры поиска';

  @override
  String get tags_title => 'Теги';

  @override
  String get scenes_title => 'Сцены';

  @override
  String get settings_config_backup_title => 'Конфигурация приложения';

  @override
  String get settings_config_backup_subtitle =>
      'Сохранить или заменить настройки приложения и профили серверов';

  @override
  String get settings_config_export => 'Сохранить конфигурацию';

  @override
  String get settings_config_import => 'Импортировать конфигурацию';

  @override
  String get settings_config_include_credentials =>
      'Включить учётные данные без шифрования';

  @override
  String get settings_config_credentials_warning =>
      'Любой, у кого есть этот файл, сможет прочитать ваши учётные данные сервера и код блокировки приложения.';

  @override
  String get settings_config_exported => 'Конфигурация сохранена';

  @override
  String get settings_config_import_title =>
      'Заменить конфигурацию приложения?';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'Этот файл содержит $profileCount профилей серверов. Импорт заменяет все текущие настройки и профили.';
  }

  @override
  String get settings_config_import_confirm => 'Заменить конфигурацию';

  @override
  String get settings_config_imported =>
      'Конфигурация импортирована. Перезапустите приложение, чтобы применить все настройки.';

  @override
  String get settings_config_invalid =>
      'Файл конфигурации недействителен или не поддерживается.';

  @override
  String get settings_config_plaintext_label =>
      'Учётные данные сохраняются в виде читаемого текста в экспортированном файле.';

  @override
  String get scenes_field_production_date => 'Дата производства';

  @override
  String get sort_o_count_all => 'Счётчик O (включая дочерние студии)';

  @override
  String get sort_performers_count_all =>
      'Количество исполнителей (включая дочерние студии)';

  @override
  String get sort_scene_marker_count => 'Количество маркеров сцен';

  @override
  String get sort_sub_group_description => 'Описание подгруппы';

  @override
  String get sort_sub_group_order => 'Порядок подгруппы';

  @override
  String get sort_scene_id => 'ID сцены';

  @override
  String get sort_scenes_updated_at => 'Сцена обновлена';

  @override
  String get filter_ids => 'ID (через запятую)';

  @override
  String get filter_excluded_ids => 'Исключённые ID (через запятую)';

  @override
  String get filter_depth => 'Глубина иерархии';

  @override
  String get filter_distance => 'Дистанция';

  @override
  String get filter_endpoint => 'Конечная точка';

  @override
  String get filter_custom_fields => 'Пользовательские поля';

  @override
  String get filter_field => 'Поле';

  @override
  String get filter_values => 'Значения (через запятую)';

  @override
  String get filter_folder => 'Папка';

  @override
  String get filter_photographer => 'Фотограф';

  @override
  String get settings_playback_mpv_title => 'Декодирование и вывод видео';

  @override
  String get settings_playback_mpv_subtitle =>
      'Применяется к новым плеерам. Перезапустите приложение, чтобы обновить активные видео и предварительно загруженные плееры ленты.';

  @override
  String get settings_playback_mpv_vo => 'Вывод видео (vo)';

  @override
  String get settings_playback_mpv_hwdec => 'Аппаратное декодирование (hwdec)';

  @override
  String get settings_playback_mpv_default => 'По умолчанию для платформы';

  @override
  String get settings_playback_mpv_software => 'Программное декодирование (no)';

  @override
  String get settings_playback_mpv_auto => 'Автоматически (auto)';

  @override
  String get settings_playback_mpv_auto_safe =>
      'Автоматически, безопасные режимы (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy =>
      'Автоматически, копирование в ОЗУ (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'Вывод через GPU (gpu)';

  @override
  String get settings_playback_mpv_libmpv => 'Встроенный вывод (libmpv)';

  @override
  String get settings_playback_mpv_embed =>
      'Прямой вывод Android (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Аппаратный декодер Android (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Декодер Android с копированием в ОЗУ (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Прямой вывод Android выбирает декодер mediacodec и не поддерживает отрисовку субтитров mpv и видеофильтры. Выбор другого декодера восстанавливает вывод по умолчанию.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'Вывод GPU next (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => 'Рендеринг и движение';

  @override
  String get settings_playback_mpv_interpolation =>
      'Интерполяция кадров (interpolation)';

  @override
  String get settings_playback_mpv_sync => 'Синхронизация видео (video-sync)';

  @override
  String get settings_playback_mpv_tscale => 'Фильтр интерполяции (tscale)';

  @override
  String get settings_playback_mpv_scale => 'Фильтр увеличения (scale)';

  @override
  String get settings_playback_mpv_dscale => 'Фильтр уменьшения (dscale)';

  @override
  String get settings_playback_mpv_cscale => 'Фильтр цветности (cscale)';

  @override
  String get settings_playback_mpv_deband => 'Устранение полос (deband)';

  @override
  String get settings_playback_mpv_enabled => 'Включено (yes)';

  @override
  String get settings_playback_mpv_disabled => 'Выключено (no)';

  @override
  String get settings_playback_mpv_conf => 'Пользовательская конфигурация mpv';

  @override
  String get settings_playback_mpv_rendering_help =>
      'Только новые плееры. Интерполяция использует display-resample; тайминг рабочего стола может её ограничить. Прямой вывод Android игнорирует рендеринг. Качественные фильтры увеличивают нагрузку GPU.';

  @override
  String get settings_playback_mpv_conf_help =>
      'Одна строка option=value, комментарии # или значения в кавычках. Доступные параметры ниже заменяют выбранные. Без профилей, подключений файлов, скриптов и параметров приложения. mpv может игнорировать неверные значения. Очистите и сохраните для сброса; перезапустите для обновления всех плееров.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      'Используйте поддерживаемые строки option=value (не более 16 384 символов).';

  @override
  String get settings_playback_mpv_conf_saved =>
      'Сохранено. Перезапустите приложение для обновления всех плееров.';

  @override
  String get settings_playback_mpv_libmpv_software =>
      'Встроенный программный вывод (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'Декодирование VA-API (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'Декодирование VA-API с копированием в RAM (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'Декодирование NVIDIA (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'Декодирование NVIDIA с копированием в RAM (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'Декодирование VDPAU с копированием в RAM (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux использует встроенный libmpv, а не gpu-next или оконный вывод. Программный вывод медленнее и игнорирует настройки GPU. Поддержка декодеров зависит от GPU и драйверов; режимы копирования в RAM работают и с программным выводом. Недоступные декодеры заменяются программным декодированием.';

  @override
  String get settings_interface_miniplayer_bottom_spacer =>
      'Отступ под мини-плеером';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'Добавляет место под мини-плеером и плавающими элементами управления, если их перекрывает системная панель задач.';

  @override
  String get settings_interface_miniplayer_bottom_offset => 'Отступ снизу';

  @override
  String get tools_library_scan => 'Сканирование библиотеки';

  @override
  String get tools_generate_content => 'Генерация содержимого';

  @override
  String get tools_scan_description =>
      'Поиск новых и изменённых файлов на сервере.';

  @override
  String get tools_generate_description =>
      'Генерация медиа с текущими настройками предпросмотра сервера.';

  @override
  String get tools_run_all => 'Запустить для всей библиотеки';

  @override
  String get tools_run_selected => 'Запустить для выбранных папок';

  @override
  String get tools_task_options => 'Параметры задачи';

  @override
  String get tools_options_sync =>
      'Изменения автоматически сохраняются на активном сервере и доступны в его веб-приложении.';

  @override
  String get tools_option_covers => 'Обложки сцен';

  @override
  String get tools_option_previews => 'Видеопревью';

  @override
  String get tools_option_image_previews => 'Анимированные превью';

  @override
  String get tools_option_sprites => 'Спрайты и файлы VTT';

  @override
  String get tools_option_phashes => 'Перцептивные хеши видео';

  @override
  String get tools_option_image_thumbnails => 'Миниатюры изображений';

  @override
  String get tools_option_image_phashes => 'Перцептивные хеши изображений';

  @override
  String get tools_option_clip_previews => 'Превью клипов';

  @override
  String get tools_option_rescan => 'Пересканировать неизменённые файлы';

  @override
  String get tools_option_markers => 'Видео маркеров';

  @override
  String get tools_option_marker_previews => 'Анимированные превью маркеров';

  @override
  String get tools_option_marker_screenshots => 'Снимки маркеров';

  @override
  String get tools_option_transcodes => 'Перекодирование';

  @override
  String get tools_option_heatmaps => 'Интерактивные тепловые карты и скорости';

  @override
  String get tools_option_overwrite => 'Перезаписать созданные файлы';

  @override
  String get tools_overwrite_warning => 'Ранее созданные медиа будут заменены.';

  @override
  String get tools_load_failed =>
      'Не удалось загрузить настройки задач сервера. Проверьте соединение и повторите попытку.';

  @override
  String get tools_save_failed =>
      'Не удалось сохранить изменение на сервере. Восстановлено предыдущее значение; попробуйте ещё раз.';

  @override
  String get tools_start_failed =>
      'Не удалось подтвердить добавление задачи. Перед повтором проверьте очередь сервера.';

  @override
  String tools_job_queued(String id) {
    return 'Задача $id добавлена в очередь сервера.';
  }

  @override
  String get tools_select_folders => 'Выбор папок сервера';

  @override
  String get tools_server_folders =>
      'Выберите или введите пути на сервере, затем добавьте папки в список.';

  @override
  String get tools_server_path => 'Путь к папке сервера';

  @override
  String get tools_browse => 'Обзор';

  @override
  String get tools_parent_folder => 'В родительскую папку';

  @override
  String get tools_directory_failed =>
      'Не удалось получить список папок сервера. Проверьте путь и повторите попытку или введите путь вручную.';

  @override
  String get tools_job_queue => 'Очередь задач сервера';

  @override
  String get tools_jobs_empty => 'Очередь задач сервера пуста.';

  @override
  String get tools_jobs_failed =>
      'Не удалось загрузить очередь сервера. Проверьте соединение и повторите попытку.';

  @override
  String get tools_job_ready => 'В очереди';

  @override
  String get tools_job_running => 'Выполняется';

  @override
  String get tools_job_stopping => 'Останавливается';

  @override
  String get tools_job_finished => 'Завершено';

  @override
  String get tools_job_cancelled => 'Отменено';

  @override
  String get tools_job_failed => 'Ошибка';

  @override
  String tools_job_eta(int seconds) {
    return 'Осталось примерно $seconds сек.';
  }

  @override
  String get tools_stop_job => 'Остановить задачу';

  @override
  String get tools_stop_all_jobs => 'Остановить все задачи сервера';

  @override
  String get tools_stop_failed =>
      'Не удалось остановить задачу. Проверьте очередь сервера и повторите попытку.';

  @override
  String get tv_quick_menu => 'Быстрое меню';

  @override
  String get tv_now_playing => 'Сейчас воспроизводится';

  @override
  String get tv_scroll_to_top => 'В начало';

  @override
  String get tv_press_back_again_to_exit =>
      'Нажмите «Назад» ещё раз для выхода';

  @override
  String get tv_quick_menu_hint =>
      'Удерживайте OK: инфо · Влево: меню · Вверх: верхняя панель · Назад: быстрое меню';

  @override
  String get tv_watch_fullscreen => 'На весь экран';

  @override
  String get tv_player_quick_settings => 'Настройки плеера';

  @override
  String get tv_image_zoom_toggle => 'Переключить масштаб';

  @override
  String get tv_toggle_slideshow => 'Переключить слайд-шоу';

  @override
  String get tv_navigation_menu => 'Меню навигации';

  @override
  String mini_player_semantics_label(String title) {
    return 'Сейчас воспроизводится: $title. Открыть сведения о сцене.';
  }

  @override
  String get settings_server_url_required => 'Введите URL сервера.';
}
