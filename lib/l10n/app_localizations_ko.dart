// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get local_captions_cancel_download => '다운로드 취소';

  @override
  String get local_captions_download_speech => '음성 모델 다운로드';

  @override
  String get local_captions_download_translation => '번역 모델 다운로드';

  @override
  String get local_captions_advanced => '고급 설정';

  @override
  String get local_captions_auto_model => '자동(다운로드한 모델)';

  @override
  String get local_captions_catalog_help =>
      'Hugging Face에서 호환되는 Whisper, Transducer, SenseVoice, Paraformer, Marian OPUS-MT 모델을 검색하세요. 모델 카드와 라이선스를 확인하세요. 큰 모델은 기기 메모리 용량을 초과할 수 있습니다.';

  @override
  String get local_captions_catalog_error =>
      '모델 목록을 불러올 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get local_captions_incompatible => '이 저장소의 모델 형식은 지원하지 않습니다.';

  @override
  String get local_captions_downloaded => '다운로드한 모델';

  @override
  String get local_captions_multilingual => '다국어';

  @override
  String get local_captions_configure => '받아쓰기 및 번역';

  @override
  String get local_captions_transcription => '전사';

  @override
  String get local_captions_translation => '번역';

  @override
  String get local_captions_transcribe_with => '전사 방식';

  @override
  String get local_captions_translate_with => '번역 방식';

  @override
  String get local_captions_engine_local => '이 기기';

  @override
  String get local_captions_engine_api => 'OpenAI 호환 API';

  @override
  String get local_captions_engine_subtitles => '건너뛰기 – 기존 자막 번역';

  @override
  String get local_captions_engine_off => '건너뛰기';

  @override
  String get local_captions_subtitle_input => '번역할 자막';

  @override
  String get local_captions_subtitles_help => '오디오를 분석하지 않고 장면의 기존 자막을 번역합니다.';

  @override
  String get local_captions_remote_speech_help =>
      '다운로드한 음성 모델 대신 오디오를 서버로 보냅니다.';

  @override
  String get local_captions_remote_translate_help =>
      '다운로드한 번역 모델 대신 자막 텍스트를 채팅 서버로 보냅니다.';

  @override
  String get local_captions_remote_source_required =>
      '원본 언어를 선택하세요. 다운로드한 번역 모델에 필요합니다.';

  @override
  String get local_captions_remote_url => 'API 기본 URL';

  @override
  String get local_captions_remote_key => 'API 키';

  @override
  String get local_captions_remote_speech_model => '받아쓰기 모델';

  @override
  String get local_captions_remote_translation_model => '번역 모델';

  @override
  String get local_captions_remote_translation_url => '번역 API 기본 URL';

  @override
  String get local_captions_remote_translation_url_help =>
      '선택 사항입니다. 비워 두면 전사 서버에서 번역하며, llama.cpp 같은 채팅 서버를 입력할 수도 있습니다.';

  @override
  String get local_captions_remote_translation_key => '번역 API 키';

  @override
  String get local_captions_remote_invalid => '올바른 http(s) URL과 모델 이름을 입력하세요.';

  @override
  String get local_captions_remote_check => '서버 확인';

  @override
  String local_captions_remote_check_ok(int count) {
    return '연결됨 · 모델 $count개';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return '서버 확인 실패: $reason';
  }

  @override
  String get local_captions_source => '원본 언어';

  @override
  String get local_captions_output => '출력 언어';

  @override
  String get local_captions_automatic => '자동 감지';

  @override
  String get local_captions_model_default => '모델 기본값';

  @override
  String get local_captions_auto_help =>
      '다국어 Whisper와 SenseVoice는 음성 구간마다 언어를 감지합니다. 영어 전용 .en 모델은 지원하지 않습니다. 여러 언어가 섞이거나 매우 짧은 음성은 언어를 지정해야 할 수 있습니다.';

  @override
  String get local_captions_window => '오디오 구간';

  @override
  String get local_captions_threads => '음성 인식 스레드 수';

  @override
  String get local_captions_threshold => '음성 감지 임계값';

  @override
  String get local_captions_threshold_help =>
      '낮추면 작은 목소리도 포함하고, 높이면 더 많은 잡음을 제외합니다.';

  @override
  String get local_captions_acceleration => '하드웨어 가속';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return '양자화되지 않은 음성 모델에는 $accelerator을(를) 사용합니다. 양자화(int8) 모델은 CPU를 사용합니다.';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      '이 기기에는 지원되는 음성 가속기가 없어 인식에 CPU를 사용합니다.';

  @override
  String get local_captions_delay => '자막 지연';

  @override
  String get local_captions_bilingual => '원문과 번역 함께 표시';

  @override
  String local_captions_missing_pair(String source, String target) {
    return '$source → $target 모델을 다운로드하지 않았습니다. 설정에서 호환되는 번역 모델을 선택하세요.';
  }

  @override
  String local_captions_detected(String language) {
    return '감지된 언어: $language';
  }

  @override
  String get local_captions_model_missing => '시작하려면 음성 모델을 다운로드하세요.';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': '아프리칸스어',
      'am': '암하라어',
      'ar': '아랍어',
      'as': '아삼어',
      'az': '아제르바이잔어',
      'ba': '바슈키르어',
      'be': '벨라루스어',
      'bg': '불가리아어',
      'bn': '벵골어',
      'bo': '티베트어',
      'br': '브르타뉴어',
      'bs': '보스니아어',
      'ca': '카탈로니아어',
      'cs': '체코어',
      'cy': '웨일스어',
      'da': '덴마크어',
      'de': '독일어',
      'el': '그리스어',
      'en': '영어',
      'es': '스페인어',
      'et': '에스토니아어',
      'eu': '바스크어',
      'fa': '페르시아어',
      'fi': '핀란드어',
      'fo': '페로어',
      'fr': '프랑스어',
      'gl': '갈리시아어',
      'gu': '구자라트어',
      'ha': '하우사어',
      'haw': '하와이어',
      'he': '히브리어',
      'hi': '힌디어',
      'hr': '크로아티아어',
      'ht': '아이티어',
      'hu': '헝가리어',
      'hy': '아르메니아어',
      'id': '인도네시아어',
      'is': '아이슬란드어',
      'it': '이탈리아어',
      'ja': '일본어',
      'jw': '자바어',
      'ka': '조지아어',
      'kk': '카자흐어',
      'km': '크메르어',
      'kn': '칸나다어',
      'ko': '한국어',
      'la': '라틴어',
      'lb': '룩셈부르크어',
      'ln': '링갈라어',
      'lo': '라오어',
      'lt': '리투아니아어',
      'lv': '라트비아어',
      'mg': '말라가시어',
      'mi': '마오리어',
      'mk': '마케도니아어',
      'ml': '말라얄람어',
      'mn': '몽골어',
      'mr': '마라티어',
      'ms': '말레이어',
      'mt': '몰타어',
      'my': '버마어',
      'ne': '네팔어',
      'nl': '네덜란드어',
      'nn': '노르웨이어(니노르스크)',
      'no': '노르웨이어',
      'oc': '오크어',
      'pa': '펀자브어',
      'pl': '폴란드어',
      'ps': '파슈토어',
      'pt': '포르투갈어',
      'ro': '루마니아어',
      'ru': '러시아어',
      'sa': '산스크리트어',
      'sd': '신디어',
      'si': '싱할라어',
      'sk': '슬로바키아어',
      'sl': '슬로베니아어',
      'sn': '쇼나어',
      'so': '소말리아어',
      'sq': '알바니아어',
      'sr': '세르비아어',
      'su': '순다어',
      'sv': '스웨덴어',
      'sw': '스와힐리어',
      'ta': '타밀어',
      'te': '텔루구어',
      'tg': '타지크어',
      'th': '태국어',
      'tk': '투르크멘어',
      'tl': '필리핀어',
      'tr': '튀르키예어',
      'tt': '타타르어',
      'uk': '우크라이나어',
      'ur': '우르두어',
      'uz': '우즈베크어',
      'vi': '베트남어',
      'yi': '이디시어',
      'yo': '요루바어',
      'zh': '중국어',
      'yue': '광둥어',
      'zh_Hant': '중국어(번체)',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => '생성 자막';

  @override
  String get local_captions_help =>
      '시청 중에 오디오를 전사하거나 자막을 번역합니다. 이 기기 또는 OpenAI 호환 서버에서 처리합니다. 다운로드에 모바일 데이터가 사용될 수 있으며 시작과 탐색에는 준비 시간이 필요합니다.';

  @override
  String get local_captions_speech_models => '음성 모델';

  @override
  String get local_captions_translation_models => '번역 모델';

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
  String get local_captions_chinese_simplified => '중국어(간체)';

  @override
  String get local_captions_select => '모델 사용';

  @override
  String get local_captions_model_error =>
      '모델 작업에 실패했습니다. 저장 공간과 연결을 확인한 후 다시 시도하세요.';

  @override
  String get local_captions_mismatch => '원본 언어와 출력 언어에 맞는 번역 모델을 다운로드하세요.';

  @override
  String get local_captions_transcribe => '자막 생성…';

  @override
  String get local_captions_preparing => '자막 생성 중…';

  @override
  String get local_captions_failed => '자막 생성에 실패했습니다. 자막 메뉴에서 다시 시도하세요.';

  @override
  String get local_captions_unsupported =>
      '기기 내 자막에는 네이티브 플레이어가 필요합니다. 웹과 캐스팅은 지원하지 않습니다.';

  @override
  String get local_captions_manage => '자막 모델 관리';

  @override
  String get video_debug_format => 'MIME 유형';

  @override
  String get video_debug_variant => '변형';

  @override
  String get video_debug_source => '소스';

  @override
  String get video_debug_decoder => '디코더';

  @override
  String get video_debug_codec => '코덱';

  @override
  String get video_debug_hardware => '활성 하드웨어 디코딩';

  @override
  String get video_debug_output => '비디오 출력';

  @override
  String get video_debug_pixel_format => '픽셀 형식';

  @override
  String get video_debug_performance => '성능';

  @override
  String get video_debug_source_fps => '소스 프레임 속도';

  @override
  String get video_debug_output_fps => '출력 프레임 속도';

  @override
  String get video_debug_decoder_drops => '디코더 드롭 프레임';

  @override
  String get video_debug_output_drops => '출력 드롭 프레임';

  @override
  String get video_debug_av_sync => '오디오/비디오 동기화';

  @override
  String get video_debug_cache => '디먹서 캐시';

  @override
  String get video_debug_buffer => '미리 버퍼링됨';

  @override
  String get video_debug_startup => '시작';

  @override
  String get video_debug_prewarm => '사전 로딩';

  @override
  String get video_debug_success => '성공';

  @override
  String get video_debug_failed => '실패';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => '토큰';

  @override
  String get filter_value => '값';

  @override
  String get common_yes => '예';

  @override
  String get common_no => '아니요';

  @override
  String get common_clear_history => '기록 지우기';

  @override
  String get nav_scenes => '장면';

  @override
  String get nav_performers => '출연자';

  @override
  String get nav_studios => '스튜디오';

  @override
  String get nav_tags => '태그';

  @override
  String get nav_galleries => '갤러리';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString개의 장면',
      zero: '장면 없음',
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
      other: '$countString명의 출연자',
      zero: '출연자 없음',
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
  String get common_reset => '초기화';

  @override
  String get common_apply => '적용';

  @override
  String get common_save_default => '기본값으로 저장';

  @override
  String get common_advanced_sort_options => '고급 정렬 옵션';

  @override
  String get common_sort_method => '정렬 방식';

  @override
  String get common_direction => '방향';

  @override
  String get common_ascending => '오름차순';

  @override
  String get common_descending => '내림차순';

  @override
  String get common_favorites_only => '즐겨찾기만';

  @override
  String get common_apply_sort => '정렬 적용';

  @override
  String get common_apply_filters => '필터 적용';

  @override
  String get common_view_all => '전체 보기';

  @override
  String get common_default => '기본값';

  @override
  String get common_later => '나중에';

  @override
  String get common_release_details => '릴리스 세부정보';

  @override
  String get common_configure_now => '지금 설정';

  @override
  String get common_clear_rating => '평가 삭제';

  @override
  String get common_no_media => '미디어가 없습니다';

  @override
  String get common_show => '표시';

  @override
  String get common_hide => '숨기기';

  @override
  String get galleries_filter_saved => '필터 환경설정이 기본값으로 저장되었습니다';

  @override
  String get common_setup_required => '설정이 필요합니다';

  @override
  String get common_update_available => '업데이트 가능';

  @override
  String get details_studio => '스튜디오 상세';

  @override
  String get details_performer => '출연자 상세';

  @override
  String get details_tag => '태그 상세';

  @override
  String get details_scene => '장면 상세';

  @override
  String get details_gallery => '갤러리 상세';

  @override
  String get details_image => '이미지 상세';

  @override
  String get studios_filter_title => '스튜디오 필터';

  @override
  String get studios_filter_saved => '필터 설정이 기본값으로 저장되었습니다';

  @override
  String get sort_name => '이름';

  @override
  String get sort_scene_count => '장면 수';

  @override
  String get sort_rating => '평점';

  @override
  String get sort_updated_at => '업데이트 날짜';

  @override
  String get sort_created_at => '생성 날짜';

  @override
  String get sort_random => '랜덤';

  @override
  String get sort_file_mod_time => '파일 수정 시간';

  @override
  String get sort_filesize => '파일 크기';

  @override
  String get sort_o_count => 'O 카운터';

  @override
  String get sort_height => '키';

  @override
  String get sort_birthdate => '생년월일';

  @override
  String get sort_tag_count => '태그 수';

  @override
  String get sort_play_count => '재생 수';

  @override
  String get sort_o_counter => 'O 카운터';

  @override
  String get sort_zip_file_count => 'ZIP 파일 수';

  @override
  String get sort_last_o_at => '마지막 O';

  @override
  String get sort_latest_scene => '최신 씬';

  @override
  String get sort_career_start => '경력 시작';

  @override
  String get sort_career_end => '경력 종료';

  @override
  String get sort_weight => '체중';

  @override
  String get sort_measurements => '치수';

  @override
  String get sort_scenes_duration => '씬 총 길이';

  @override
  String get sort_scenes_size => '씬 총 크기';

  @override
  String get sort_images_count => '이미지 수';

  @override
  String get sort_galleries_count => '갤러리 수';

  @override
  String get sort_child_count => '하위 스튜디오 수';

  @override
  String get sort_performers_count => '출연자 수';

  @override
  String get sort_groups_count => '그룹 수';

  @override
  String get sort_marker_count => '마커 수';

  @override
  String get sort_studios_count => '스튜디오 수';

  @override
  String get sort_penis_length => '음경 길이';

  @override
  String get sort_last_played_at => '마지막 재생';

  @override
  String get studios_sort_saved => '정렬 설정이 기본값으로 저장되었습니다';

  @override
  String get studios_no_random => '랜덤 탐색에 사용할 수 있는 스튜디오가 없습니다';

  @override
  String get tags_filter_title => '태그 필터';

  @override
  String get tags_filter_saved => '필터 설정이 기본값으로 저장되었습니다';

  @override
  String get tags_sort_title => '태그 정렬';

  @override
  String get tags_sort_saved => '정렬 설정이 기본값으로 저장되었습니다';

  @override
  String get tags_no_random => '랜덤 탐색에 사용할 수 있는 태그가 없습니다';

  @override
  String get scenes_no_random => '랜덤 탐색에 사용할 수 있는 장면이 없습니다';

  @override
  String get performers_no_random => '랜덤 탐색에 사용할 수 있는 출연자가 없습니다';

  @override
  String get galleries_no_random => '랜덤 탐색에 사용할 수 있는 갤러리가 없습니다';

  @override
  String common_error(String message) {
    return '오류: $message';
  }

  @override
  String get common_no_media_available => '미디어 없음';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => '검색...';

  @override
  String get common_pause => '일시정지';

  @override
  String get common_play => '재생';

  @override
  String get common_refresh => '새로 고치다';

  @override
  String get common_close => '닫기';

  @override
  String get common_save => '저장';

  @override
  String get common_unmute => '음소거 해제';

  @override
  String get common_mute => '음소거';

  @override
  String get common_back => '뒤로';

  @override
  String get common_rate => '평가하기';

  @override
  String get common_previous => '이전';

  @override
  String get common_next => '다음';

  @override
  String get common_favorite => '즐겨찾기';

  @override
  String get common_unfavorite => '즐겨찾기 해제';

  @override
  String get common_version => '버전';

  @override
  String get common_loading => '로딩 중';

  @override
  String get common_unavailable => '사용 불가';

  @override
  String get common_details => '상세 정보';

  @override
  String get gallery_chapters_title => '챕터';

  @override
  String gallery_chapter_image(int index) {
    return '이미지 $index';
  }

  @override
  String get gallery_code_title => '코드';

  @override
  String get gallery_photographer_title => '사진가';

  @override
  String get studio_hierarchy_title => '계층';

  @override
  String get studio_parent_title => '상위 스튜디오';

  @override
  String get studio_children_title => '하위 스튜디오';

  @override
  String get common_title => '제목';

  @override
  String get common_release_date => '출시일';

  @override
  String get common_url => '링크';

  @override
  String get common_no_url => 'URL 없음';

  @override
  String get common_sort => '정렬';

  @override
  String get common_filter => '필터';

  @override
  String get common_search => '검색';

  @override
  String get common_settings => '설정';

  @override
  String get common_reset_to_1x => '1배속으로 재설정';

  @override
  String get common_skip_next => '다음 건너뛰기';

  @override
  String get common_skip_previous => '이전으로 건너뛰기';

  @override
  String get common_select_subtitle => '자막 선택';

  @override
  String get common_playback_speed => '재생 속도';

  @override
  String get common_pip => 'PIP';

  @override
  String get common_exit_pip => 'PIP 종료';

  @override
  String get common_toggle_fullscreen => '전체 화면 전환';

  @override
  String get common_exit_fullscreen => '전체 화면 종료';

  @override
  String get common_copy_logs => '로그 복사';

  @override
  String get common_clear_logs => '로그 삭제';

  @override
  String get common_enable_autoscroll => '자동 스크롤 활성화';

  @override
  String get common_disable_autoscroll => '자동 스크롤 비활성화';

  @override
  String get request_timed_out => '요청 시간이 초과되었습니다. 다시 시도하세요.';

  @override
  String get request_network_failed => '서버에 연결할 수 없습니다. 주소와 네트워크 연결을 확인하세요.';

  @override
  String get request_access_denied => '접근이 거부되었습니다. 서버 인증 정보와 권한을 확인하세요.';

  @override
  String get request_invalid_response => '서버에서 예상치 못한 응답을 보냈습니다.';

  @override
  String get request_server_failed => '서버가 요청을 완료하지 못했습니다.';

  @override
  String get request_error_check_log => '서버 오류가 발생했습니다. 디버그 로그를 확인하세요.';

  @override
  String get request_failed => '요청을 완료하지 못했습니다.';

  @override
  String get common_retry => '재시도';

  @override
  String get common_no_items => '항목을 찾을 수 없습니다';

  @override
  String get common_none => '없음';

  @override
  String get common_any => '모두';

  @override
  String get common_name => '이름';

  @override
  String get common_date => '날짜';

  @override
  String get common_rating => '평점';

  @override
  String get common_image_count => '이미지 수';

  @override
  String get common_filepath => '파일 경로';

  @override
  String get common_random => '무작위';

  @override
  String get common_no_media_found => '미디어를 찾을 수 없습니다';

  @override
  String common_not_found(String item) {
    return '$item을(를) 찾을 수 없습니다';
  }

  @override
  String get common_add_favorite => '즐겨찾기에 추가';

  @override
  String get common_remove_favorite => '즐겨찾기에서 삭제';

  @override
  String get details_group => '그룹 상세 정보';

  @override
  String get details_synopsis => '시놉시스';

  @override
  String get details_media => '미디어';

  @override
  String get details_galleries => '갤러리';

  @override
  String get details_tags => '태그';

  @override
  String get details_links => '링크';

  @override
  String get details_appears_with => '함께 출연';

  @override
  String get details_scene_scrape => '메타데이터 스크래핑';

  @override
  String get details_show_more => '더 보기';

  @override
  String get common_more => '더 보기';

  @override
  String get details_show_less => '간략히 보기';

  @override
  String get details_more_from_studio => '스튜디오의 기타';

  @override
  String get details_more_from_folder => '이 폴더의 기타';

  @override
  String get details_more_from_performers => '출연자의 기타 콘텐츠';

  @override
  String details_more_from_performer(String performer) {
    return '$performer의 기타 콘텐츠';
  }

  @override
  String get details_o_count_incremented => 'O 수가 증가했습니다';

  @override
  String details_failed_update_rating(String error) {
    return '평점 업데이트 실패: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return '출연자 업데이트에 실패했습니다: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'O 수 증가 실패: $error';
  }

  @override
  String get details_scene_add_performer => '출연자 추가';

  @override
  String get details_scene_add_tag => '태그 추가';

  @override
  String get details_scene_add_url => 'URL 추가';

  @override
  String get details_scene_remove_url => 'URL 제거';

  @override
  String get groups_title => '그룹';

  @override
  String get groups_unnamed => '이름 없는 그룹';

  @override
  String get groups_untitled => '제목 없는 그룹';

  @override
  String get studios_title => '스튜디오';

  @override
  String get studios_galleries_title => '스튜디오 갤러리';

  @override
  String get studios_media_title => '스튜디오 미디어';

  @override
  String get studios_sort_title => '스튜디오 정렬';

  @override
  String get galleries_title => '갤러리';

  @override
  String get galleries_sort_title => '갤러리 정렬';

  @override
  String get galleries_all_images => '모든 이미지';

  @override
  String get galleries_filter_title => '갤러리 필터';

  @override
  String get galleries_min_rating => '최소 평점';

  @override
  String get galleries_image_count => '이미지 수';

  @override
  String get galleries_organization => '정리';

  @override
  String get galleries_organized_only => '정리된 항목만';

  @override
  String get scenes_filter_title => '장면 필터';

  @override
  String get scenes_filter_saved => '필터 설정이 기본값으로 저장되었습니다';

  @override
  String get scenes_watched => '본 항목';

  @override
  String get scenes_unwatched => '안 본 항목';

  @override
  String get scenes_search_hint => '장면 검색...';

  @override
  String get scenes_sort_header => '장면 정렬';

  @override
  String get scenes_sort_duration => '길이';

  @override
  String get scenes_sort_bitrate => '비트레이트';

  @override
  String get scenes_sort_framerate => '프레임 속도';

  @override
  String get scenes_sort_file_count => '파일 수';

  @override
  String get scenes_sort_filesize => '파일 크기';

  @override
  String get scenes_sort_resolution => '해상도';

  @override
  String get scenes_sort_last_played_at => '최근 재생 일시';

  @override
  String get scenes_sort_resume_time => '이어보기 시간';

  @override
  String get scenes_sort_play_duration => '재생 시간';

  @override
  String get scenes_sort_interactive => '인터랙티브';

  @override
  String get scenes_sort_interactive_speed => '인터랙티브 속도';

  @override
  String get scenes_sort_perceptual_similarity => '지각적 유사성';

  @override
  String get scenes_sort_performer_age => '출연자 나이';

  @override
  String get scenes_sort_studio => '스튜디오';

  @override
  String get scenes_sort_path => '경로';

  @override
  String get scenes_sort_file_mod_time => '파일 수정 시간';

  @override
  String get scenes_sort_tag_count => '태그 수';

  @override
  String get scenes_sort_performer_count => '출연자 수';

  @override
  String get scenes_sort_o_counter => 'O 카운터';

  @override
  String get scenes_sort_last_o_at => '마지막 O 활동';

  @override
  String get scenes_sort_group_scene_number => '그룹/영화 장면 번호';

  @override
  String get scenes_sort_code => '코드';

  @override
  String get scenes_sort_saved_default => '정렬 설정이 기본값으로 저장됨';

  @override
  String get scenes_sort_tooltip => '정렬 옵션';

  @override
  String get tags_search_hint => '태그 검색...';

  @override
  String get tags_sort_tooltip => '정렬 옵션';

  @override
  String get tags_filter_tooltip => '필터 옵션';

  @override
  String get performers_title => '출연자';

  @override
  String get performers_sort_title => '출연자 정렬';

  @override
  String get performers_filter_title => '출연자 필터';

  @override
  String get performers_galleries_title => '모든 출연자 갤러리';

  @override
  String get performers_media_title => '모든 출연자 미디어';

  @override
  String get performers_gender => '성별';

  @override
  String get performers_gender_any => '모두';

  @override
  String get performers_gender_female => '여성';

  @override
  String get performers_gender_male => '남성';

  @override
  String get performers_gender_trans_female => '트랜스 여성';

  @override
  String get performers_gender_trans_male => '트랜스 남성';

  @override
  String get performers_gender_intersex => '인터섹스';

  @override
  String get performers_gender_non_binary => '논바이너리';

  @override
  String get performers_circumcised => '포경';

  @override
  String get performers_circumcised_cut => '포경';

  @override
  String get performers_circumcised_uncut => '비포경';

  @override
  String get performers_play_count => '재생 횟수';

  @override
  String get performers_field_disambiguation => '중복 해소';

  @override
  String get performers_field_birthdate => '생년월일';

  @override
  String get performers_field_deathdate => '사망일';

  @override
  String get performers_field_height_cm => '키 (cm)';

  @override
  String get performers_field_weight_kg => '체중 (kg)';

  @override
  String get performers_field_measurements => '치수';

  @override
  String get performers_field_fake_tits => '가짜 가슴';

  @override
  String get performers_field_penis_length => '음경 길이';

  @override
  String get performers_field_ethnicity => '민족';

  @override
  String get performers_field_country => '국가';

  @override
  String get performers_field_eye_color => '눈 색깔';

  @override
  String get performers_field_hair_color => '머리 색깔';

  @override
  String get performers_field_career_start => '경력 시작';

  @override
  String get performers_field_career_end => '경력 종료';

  @override
  String get performers_field_tattoos => '문신';

  @override
  String get performers_field_piercings => '피어싱';

  @override
  String get performers_field_aliases => '별명';

  @override
  String get common_organized => '정리됨';

  @override
  String get scenes_duplicated => '중복됨';

  @override
  String get random_studio => '랜덤 스튜디오';

  @override
  String get random_gallery => '랜덤 갤러리';

  @override
  String get random_tag => '랜덤 태그';

  @override
  String get random_scene => '랜덤 장면';

  @override
  String get random_performer => '랜덤 출연자';

  @override
  String get filter_modifier => '수정자';

  @override
  String get filter_group_general => '일반';

  @override
  String get filter_group_performer => '출연자';

  @override
  String get filter_group_library => '라이브러리';

  @override
  String get filter_group_metadata => '메타데이터';

  @override
  String get filter_group_media_info => '미디어 정보';

  @override
  String get filter_group_usage => '사용량';

  @override
  String get filter_group_system => '시스템';

  @override
  String get filter_group_physical => '물리적';

  @override
  String get common_aliases => '별칭';

  @override
  String get common_description => '설명';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => '자동 태그 무시';

  @override
  String get tags_field_sort_name => '정렬 이름';

  @override
  String get tags_field_parent_tags => '상위 태그';

  @override
  String get tags_field_child_tags => '하위 태그';

  @override
  String get tags_field_parent_count => '상위 태그 수';

  @override
  String get tags_field_child_count => '하위 태그 수';

  @override
  String get groups_field_containing_groups => '포함 그룹';

  @override
  String get groups_field_sub_groups => '하위 그룹';

  @override
  String get groups_field_containing_group_count => '포함 그룹 수';

  @override
  String get groups_field_front_image => '앞면 이미지';

  @override
  String get groups_field_back_image => '뒷면 이미지';

  @override
  String get filter_equals => '같음';

  @override
  String get filter_not_equals => '같지 않음';

  @override
  String get filter_greater_than => '보다 큼';

  @override
  String get filter_less_than => '보다 작음';

  @override
  String get filter_includes => '포함';

  @override
  String get filter_excludes => '제외';

  @override
  String get filter_includes_all => '모두 포함';

  @override
  String get filter_is_null => '널임';

  @override
  String get filter_not_null => '널 아님';

  @override
  String get filter_matches_regex => '정규식과 일치';

  @override
  String get filter_not_matches_regex => '정규식과 일치하지 않습니다.';

  @override
  String get filter_between => '사이';

  @override
  String get filter_not_between => '사이가 아닌';

  @override
  String get filter_value_secondary => '두 번째 값';

  @override
  String get images_resolution_title => '해상도';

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
  String get images_orientation_title => '방향';

  @override
  String get common_or => '또는';

  @override
  String get scrape_from_url => 'URL에서 스크랩';

  @override
  String get scenes_phash_started => 'pHash 생성 시작됨';

  @override
  String scenes_phash_failed(Object error) {
    return 'Phash 생성 실패: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return '스튜디오 업데이트 실패: $error';
  }

  @override
  String get settings_title => '설정';

  @override
  String get settings_customize => 'StashFlow 사용자 정의';

  @override
  String get settings_customize_subtitle =>
      '재생, 모양, 레이아웃 및 지원 도구를 한 곳에서 조정하세요.';

  @override
  String get settings_core_section => '핵심 설정';

  @override
  String get settings_core_subtitle => '가장 많이 사용되는 설정 페이지';

  @override
  String get settings_server => '서버';

  @override
  String get settings_server_subtitle => '연결 및 API 설정';

  @override
  String get settings_playback => '재생';

  @override
  String get settings_playback_subtitle => '플레이어 동작 및 상호작용';

  @override
  String get settings_keyboard => '키보드';

  @override
  String get settings_keyboard_subtitle => '사용자 정의 가능한 단축키 및 핫키';

  @override
  String get settings_keyboard_title => '키보드 단축키';

  @override
  String get settings_keyboard_reset_defaults => '기본값으로 재설정';

  @override
  String get settings_keyboard_not_bound => '할당되지 않음';

  @override
  String get settings_keyboard_volume_up => '볼륨 높이기';

  @override
  String get settings_keyboard_volume_down => '볼륨 낮추기';

  @override
  String get settings_keyboard_toggle_mute => '음소거 전환';

  @override
  String get settings_keyboard_toggle_fullscreen => '전체 화면 전환';

  @override
  String get settings_keyboard_next_scene => '다음 장면';

  @override
  String get settings_keyboard_prev_scene => '이전 장면';

  @override
  String get settings_keyboard_increase_speed => '재생 속도 증가';

  @override
  String get settings_keyboard_decrease_speed => '재생 속도 감소';

  @override
  String get settings_keyboard_reset_speed => '재생 속도 재설정';

  @override
  String get settings_keyboard_close_player => '플레이어 닫기';

  @override
  String get settings_keyboard_next_image => '다음 이미지';

  @override
  String get settings_keyboard_prev_image => '이전 이미지';

  @override
  String get settings_keyboard_go_back => '뒤로 가기';

  @override
  String get settings_keyboard_play_pause_desc => '동영상 재생/일시중지 전환';

  @override
  String get settings_keyboard_seek_forward_5_desc => '5초 앞으로 이동';

  @override
  String get settings_keyboard_seek_backward_5_desc => '5초 뒤로 이동';

  @override
  String get settings_keyboard_seek_forward_10_desc => '10초 앞으로 이동';

  @override
  String get settings_keyboard_seek_backward_10_desc => '10초 뒤로 이동';

  @override
  String get settings_keyboard_global_section => '전역 탐색';

  @override
  String get settings_keyboard_video_section => '비디오 플레이어';

  @override
  String get settings_keyboard_image_section => '이미지 뷰어';

  @override
  String get settings_keyboard_next_tab => '다음 탭';

  @override
  String get settings_keyboard_previous_tab => '이전 탭';

  @override
  String settings_keyboard_tab_number(int number) {
    return '탭 $number';
  }

  @override
  String get settings_keyboard_first_image => '첫 번째 이미지';

  @override
  String get settings_keyboard_last_image => '마지막 이미지';

  @override
  String get settings_keyboard_close_image => '이미지 뷰어 닫기';

  @override
  String get settings_keyboard_unbind => '단축키 해제';

  @override
  String get settings_keyboard_reset_confirm_title => '키보드 단축키를 재설정하시겠습니까?';

  @override
  String get settings_keyboard_reset_confirm_body =>
      '모든 사용자 지정 키보드 단축키가 기본값으로 대체됩니다.';

  @override
  String get settings_keyboard_reserved => '이 단축키는 브라우저 또는 운영 체제에서 예약되어 있습니다.';

  @override
  String get settings_keyboard_tab_reserved =>
      'Tab 키는 키보드 포커스 탐색용으로 예약되어 있습니다.';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return '$action에서 이동된 단축키';
  }

  @override
  String get settings_appearance => '모양';

  @override
  String get settings_appearance_subtitle => '테마 및 색상';

  @override
  String get settings_interface => '인터페이스';

  @override
  String get settings_interface_subtitle => '탐색 및 레이아웃 기본값';

  @override
  String get settings_support => '지원';

  @override
  String get settings_support_subtitle => '진단 및 정보';

  @override
  String get settings_develop => '개발';

  @override
  String get settings_develop_subtitle => '고급 도구 및 재정의';

  @override
  String get settings_appearance_title => '모양 설정';

  @override
  String get settings_appearance_theme_mode => '테마 모드';

  @override
  String get settings_appearance_theme_mode_subtitle => '앱이 밝기 변화를 따르는 방식 선택';

  @override
  String get settings_appearance_theme_system => '시스템';

  @override
  String get settings_appearance_theme_light => '밝게';

  @override
  String get settings_appearance_theme_dark => '어둡게';

  @override
  String get settings_appearance_primary_color => '기본 색상';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Material 3 팔레트의 시드 색상 선택';

  @override
  String get settings_appearance_advanced_theming => '고급 테마 설정';

  @override
  String get settings_appearance_advanced_theming_subtitle =>
      '특정 화면 유형에 대한 최적화';

  @override
  String get settings_appearance_true_black => '트루 블랙 (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      '어두운 모드에서 순수 검정색 배경을 사용하여 OLED 화면의 배터리 절약';

  @override
  String get settings_appearance_custom_hex => '사용자 정의 헥스 색상';

  @override
  String get settings_appearance_color_hue => '색조';

  @override
  String get settings_appearance_color_saturation => '채도';

  @override
  String get settings_appearance_color_brightness => '명도';

  @override
  String get settings_appearance_custom_hex_helper =>
      '6자리 RGB 또는 8자리 ARGB 16진수 코드를 입력하세요';

  @override
  String get settings_appearance_font_family => '글꼴';

  @override
  String get settings_appearance_font_family_subtitle => '앱 글꼴 선택';

  @override
  String get settings_appearance_font_system => '시스템 기본값';

  @override
  String get settings_appearance_font_serif => '세리프';

  @override
  String get settings_appearance_font_monospace => '고정폭';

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
  String get settings_appearance_font_size => '글로벌 UI 규모';

  @override
  String get settings_appearance_font_size_subtitle => '타이포그래피와 간격을 비례적으로 조정';

  @override
  String get settings_interface_title => '인터페이스 설정';

  @override
  String get settings_interface_language => '언어';

  @override
  String get settings_interface_language_subtitle => '기본 시스템 언어 재정의';

  @override
  String get settings_interface_app_language => '앱 언어';

  @override
  String get settings_interface_navigation => '탐색';

  @override
  String get settings_interface_navigation_subtitle => '전역 탐색 단축키 표시 여부';

  @override
  String get settings_interface_show_random => '랜덤 탐색 버튼 표시';

  @override
  String get settings_interface_show_random_subtitle =>
      '목록 및 상세 페이지에서 부동 카지노 버튼 활성화 또는 비활성화';

  @override
  String get settings_interface_auto_hide_app_bar => '스크롤할 때 상단 앱 바 숨기기';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      '아래로 스크롤하면 숨기고 위로 스크롤하면 다시 표시합니다.';

  @override
  String get settings_interface_show_scene_metadata_section => '장면 메타데이터 섹션 표시';

  @override
  String get settings_interface_hide_scene_metadata => '장면 메타데이터를 기본으로 숨기기';

  @override
  String get settings_interface_show_scene_progress => '장면 재생 진행률 표시';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      '장면 썸네일 아래에 저장된 재생 위치를 표시합니다.';

  @override
  String get scene_playback_progress => '재생 진행률';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      '메타데이터 표시를 탭한 후에만 장면 기술 메타데이터를 표시합니다.';

  @override
  String get settings_interface_random_scene_filter => '랜덤 장면에 현재 필터 적용';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      '활성화하면 랜덤 장면 탐색이 현재 장면 필터를 사용합니다.';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      '중력 제어 화면 방향(메인 페이지)';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      '기기 센서를 사용해 메인 페이지가 회전하도록 허용합니다. 전체 화면 동영상 재생은 별도의 화면 방향 설정을 따릅니다.';

  @override
  String get settings_interface_show_edit => '편집 버튼 표시';

  @override
  String get settings_interface_show_edit_subtitle =>
      '장면 상세 페이지에서 편집 버튼 활성화 또는 비활성화';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      '미니플레이어에서 실제 장면 비디오 사용';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      '재생 중일 때 장면 스크린샷 대신 실시간 비디오 화면을 표시합니다.';

  @override
  String get details_show_metadata => '메타데이터 표시';

  @override
  String get settings_interface_entity_image_filtering => '엔티티 이미지 필터링';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      '엔티티 이미지 페이지가 이미지 메타데이터와 일치하는지 관련 갤러리와 일치하는지 선택하세요.';

  @override
  String get settings_interface_entity_image_filtering_direct => '직접 엔티티';

  @override
  String get settings_interface_entity_image_filtering_galleries => '관련 갤러리';

  @override
  String get settings_interface_customize_tabs => '탭 사용자 정의';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      '탐색 메뉴 항목 순서 변경 또는 숨기기';

  @override
  String get settings_interface_detail_strips => '상세 페이지 배치';

  @override
  String get settings_interface_detail_strips_subtitle =>
      '각 상세 페이지의 가로 행 순서를 변경합니다';

  @override
  String get settings_interface_scenes_layout => '장면 레이아웃';

  @override
  String get settings_interface_scenes_layout_subtitle => '장면의 기본 브라우징 모드';

  @override
  String get settings_interface_galleries_layout => '갤러리 레이아웃';

  @override
  String get settings_interface_galleries_layout_subtitle => '갤러리의 기본 브라우징 모드';

  @override
  String get settings_interface_max_performer_avatars => '출연자 아바타 최대 수';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      '장면 카드에 표시할 출연자 아바타의 최대 수입니다.';

  @override
  String get settings_interface_show_performer_avatars => '출연자 아바타 표시';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      '모든 플랫폼의 장면 카드에 출연자 아이콘을 표시합니다.';

  @override
  String get settings_interface_performer_avatar_size => '출연자 아바타 크기';

  @override
  String get settings_interface_layout_default => '기본 레이아웃';

  @override
  String get settings_interface_layout_default_desc => '페이지의 기본 레이아웃 선택';

  @override
  String get settings_interface_layout_grid => '그리드';

  @override
  String get settings_interface_layout_tiktok => '무한 스크롤';

  @override
  String get settings_interface_scene_details_layout => '장면 세부정보 레이아웃';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      '두 열을 표시할 공간이 있을 때의 장면 페이지 레이아웃입니다. 플레이어의 영화관 모드 버튼으로도 변경됩니다.';

  @override
  String get settings_interface_scene_details_two_columns => '두 열';

  @override
  String get scene_view_mode_prompt_title => '장면 보기 방식 선택';

  @override
  String get scene_view_mode_prompt_grid_desc => '장면을 2열 그리드로 표시합니다.';

  @override
  String get scene_view_mode_prompt_feed_desc => '장면을 하나씩 끝없이 스와이프하며 봅니다.';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      '나중에 설정 › 인터페이스 설정에서 변경할 수 있습니다.';

  @override
  String get onboarding_got_it => '확인';

  @override
  String get onboarding_gallery_images_title => '이미지 둘러보기';

  @override
  String get onboarding_gallery_images_button =>
      '갤러리 하단 작업 표시줄의 이미지 버튼을 사용하면 모든 이미지를 하나의 목록으로 볼 수 있습니다.';

  @override
  String get onboarding_gallery_images_button_tv =>
      '갤러리 상단 도구 모음의 이미지 버튼을 선택하면 모든 이미지를 하나의 목록으로 볼 수 있습니다.';

  @override
  String get onboarding_gallery_images_details =>
      '배우, 스튜디오, 태그 페이지에도 이미지가 한 줄로 표시됩니다. 나머지는 \'전체 보기\'를 선택하세요.';

  @override
  String get onboarding_gallery_images_tabs =>
      '갤러리보다 이미지가 좋다면 설정 › 인터페이스 › 탭 사용자 정의에서 이미지 탭을 표시하세요.';

  @override
  String get onboarding_grid_title => '장면 둘러보기';

  @override
  String get onboarding_grid_long_press => '장면 카드를 길게 누르면 세부 정보와 작업을 볼 수 있습니다.';

  @override
  String get onboarding_feed_title => '피드 사용하기';

  @override
  String get onboarding_feed_long_press =>
      '동영상을 길게 누르면 빨리 감기 됩니다. 누른 채로 위로 밀면 더 빨라집니다.';

  @override
  String get onboarding_feed_title_tap =>
      '제목을 탭하면 컨트롤이 숨겨집니다. 동영상을 탭하면 다시 표시됩니다.';

  @override
  String get onboarding_feed_chevron => '위쪽 화살표를 탭하면 더 많은 작업이 표시됩니다.';

  @override
  String get onboarding_details_title => '장면 시청하기';

  @override
  String get onboarding_details_swipe_title =>
      '제목을 좌우로 스와이프하면 이전 또는 다음 장면으로 이동합니다.';

  @override
  String get onboarding_image_title => '스와이프 방향 선택';

  @override
  String get settings_develop_reset_onboarding => '첫 실행 안내 초기화';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      '일회성 안내와 선택 창을 다시 표시합니다.';

  @override
  String get settings_develop_reset_onboarding_done => '첫 실행 안내가 다시 표시됩니다.';

  @override
  String get settings_interface_grid_columns => '그리드 열';

  @override
  String get settings_interface_image_viewer => '이미지 뷰어';

  @override
  String get settings_interface_image_viewer_subtitle => '전체 화면 이미지 브라우징 동작 설정';

  @override
  String get settings_interface_swipe_direction => '전체 화면 스와이프 방향';

  @override
  String get settings_interface_swipe_direction_desc =>
      '전체 화면 모드에서 이미지가 넘어가는 방식 선택';

  @override
  String get settings_interface_swipe_vertical => '세로';

  @override
  String get settings_interface_swipe_horizontal => '가로';

  @override
  String get settings_interface_waterfall_columns => '폭포수 그리드 열';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      '출연자의 미디어 및 갤러리 기본값';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      '스튜디오의 미디어 및 갤러리 기본값';

  @override
  String get settings_interface_tag_layouts_subtitle => '태그의 미디어 및 갤러리 기본값';

  @override
  String get settings_server_title => '서버 설정';

  @override
  String get settings_server_status => '연결 상태';

  @override
  String get settings_server_status_subtitle => '구성된 서버에 대한 실시간 연결 상태';

  @override
  String get settings_server_details => '서버 상세 정보';

  @override
  String get settings_server_details_subtitle => '엔드포인트 및 인증 방식 설정';

  @override
  String get settings_server_url => 'Stash 주소';

  @override
  String get settings_server_url_helper =>
      'Stash 서버의 URL을 입력하세요. 사용자 정의 경로가 구성된 경우 여기에 포함하세요.';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => '로그인 실패';

  @override
  String get settings_server_auth_method => '인증 방식';

  @override
  String get settings_server_allow_self_signed => '자체 서명된 HTTPS 인증서 허용';

  @override
  String get settings_server_auth_apikey => 'API 키';

  @override
  String get settings_server_auth_password => '사용자 이름 및 비밀번호';

  @override
  String get settings_server_auth_password_desc =>
      '권장: Stash 사용자 이름/비밀번호 세션을 사용하세요.';

  @override
  String get settings_server_auth_apikey_desc => '정적 토큰 인증을 위해 API 키를 사용하세요.';

  @override
  String get settings_server_username => '사용자 이름';

  @override
  String get settings_server_password => '비밀번호';

  @override
  String get settings_server_login_test => '로그인 및 테스트';

  @override
  String get settings_server_test => '연결 테스트';

  @override
  String get settings_server_logout => '로그아웃';

  @override
  String get settings_server_clear => '설정 초기화';

  @override
  String settings_server_connected(String version) {
    return '연결됨 (Stash $version)';
  }

  @override
  String get settings_server_checking => '연결 확인 중...';

  @override
  String settings_server_failed(String error) {
    return '실패: $error';
  }

  @override
  String get settings_server_invalid_url => '잘못된 서버 URL';

  @override
  String get settings_server_resolve_error =>
      '서버 URL을 확인할 수 없습니다. 호스트, 포트 및 자격 증명을 확인하세요.';

  @override
  String get settings_server_logout_confirm => '로그아웃되었으며 쿠키가 삭제되었습니다.';

  @override
  String get settings_server_profile_add => '프로필 추가';

  @override
  String get settings_server_profile_edit => '프로필 편집';

  @override
  String get settings_server_profile_name => '프로필 이름';

  @override
  String get settings_server_profile_delete => '프로필 삭제';

  @override
  String get settings_server_profile_delete_confirm =>
      '이 프로필을 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.';

  @override
  String get settings_server_profile_active => '활성';

  @override
  String get settings_server_timeout => '요청 시간 제한';

  @override
  String get settings_server_timeout_subtitle =>
      '서버의 응답을 기다리는 시간입니다. 느린 서버에서 페이지를 불러오지 못하면 늘리세요.';

  @override
  String get settings_server_redirect_check => '동영상 리디렉션 확인';

  @override
  String get settings_server_redirect_check_subtitle =>
      '동영상을 열기 전에 주소가 다른 사이트로 연결되는지 확인하여 로그인 정보가 그곳으로 전송되지 않게 합니다. 끄면 동영상이 더 빨리 시작되지만, 서버의 리디렉션 대상을 신뢰하는 경우에만 끄세요.';

  @override
  String get settings_server_profile_empty => '구성된 서버 프로필이 없습니다';

  @override
  String get settings_server_profiles => '서버 프로필';

  @override
  String get settings_server_profiles_subtitle => '여러 Stash 서버 연결 관리';

  @override
  String get settings_server_auth_status_logging_in => '인증 상태: 로그인 중...';

  @override
  String get settings_server_auth_status_logged_in => '인증 상태: 로그인됨';

  @override
  String get settings_server_auth_status_logged_out => '인증 상태: 로그아웃됨';

  @override
  String get settings_playback_title => '재생 설정';

  @override
  String get settings_playback_behavior => '재생 동작';

  @override
  String get settings_playback_behavior_subtitle => '기본 재생 및 백그라운드 처리';

  @override
  String get settings_playback_feed_random => '피드를 임의의 위치에서 시작';

  @override
  String get settings_playback_feed_random_subtitle =>
      '피드 모드에서 장면을 재생할 때 비디오 길이의 0%에서 90% 사이의 임의의 위치에서 시작합니다';

  @override
  String get settings_playback_resume_position => '마지막 재생 위치에서 다시 시작';

  @override
  String get settings_playback_resume_position_subtitle =>
      '비디오를 열 때 중단한 부분부터 자동으로 다시 시작';

  @override
  String get settings_playback_controls_auto_hide => '플레이어 컨트롤 자동 숨김 시간';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      '동영상 재생 중 컨트롤이 표시되는 시간입니다.';

  @override
  String get settings_playback_timeout => '스트림 시간 제한';

  @override
  String get settings_playback_timeout_subtitle =>
      '서버가 동영상 데이터를 보낼 때까지 기다리는 시간입니다. 느린 서버에서 동영상이 시작되지 않으면 늘리세요. 다음에 여는 동영상부터 적용됩니다.';

  @override
  String get settings_playback_swipe_seek => '스와이프 탐색 감도';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      '동영상을 스와이프하거나 드래그할 때 이동하는 거리입니다. 값이 클수록 더 멀리 이동합니다.';

  @override
  String get settings_playback_end_behavior => '재생 종료 시 동작';

  @override
  String get settings_playback_end_behavior_subtitle =>
      '현재 재생이 끝나면 어떻게 해야 할까요?';

  @override
  String get settings_playback_end_behavior_stop => '멈추다';

  @override
  String get settings_playback_end_behavior_loop => '현재 장면 반복';

  @override
  String get settings_playback_end_behavior_next => '다음 장면 재생';

  @override
  String get settings_playback_autoplay => '다음 장면 자동 재생';

  @override
  String get settings_playback_autoplay_subtitle =>
      '현재 재생이 끝나면 자동으로 다음 장면을 재생합니다';

  @override
  String get settings_playback_background => '백그라운드 재생';

  @override
  String get settings_playback_background_subtitle =>
      '앱이 백그라운드로 전환되어도 동영상 오디오를 계속 재생합니다';

  @override
  String get settings_playback_audio_focus => '다른 앱에서 미디어 재생 시 일시 정지';

  @override
  String get settings_playback_audio_focus_subtitle =>
      '다른 앱이 오디오 포커스를 가져오면 StashFlow를 일시 정지합니다. 동시 재생을 허용하려면 끄세요.';

  @override
  String get settings_playback_system_controls => '시스템 미디어 컨트롤';

  @override
  String get settings_playback_system_controls_subtitle =>
      '알림 창과 잠금 화면에 재생 컨트롤을 표시하고 헤드셋 버튼에 응답합니다. 끄면 Android가 백그라운드 재생을 중지할 수 있습니다.';

  @override
  String get settings_playback_auto_pip => '나갈 때 화면 속 화면';

  @override
  String get settings_playback_auto_pip_subtitle =>
      '장면 재생 중에 StashFlow에서 나가면 화면 속 화면 창에서 계속 시청합니다. 돌아오면 이전 페이지로 복원됩니다.';

  @override
  String get settings_playback_subtitles => '자막 설정';

  @override
  String get settings_playback_subtitles_subtitle => '자동 로드 및 모양';

  @override
  String get settings_playback_subtitle_lang => '기본 자막 언어';

  @override
  String get player_stream_resolution => '해상도';

  @override
  String get player_stream_original => '원본';

  @override
  String get player_stream_source => '스트림 소스';

  @override
  String get player_stream_direct => '다이렉트';

  @override
  String get settings_playback_stream_source => '기본 스트림 소스';

  @override
  String get settings_playback_stream_source_subtitle => '재생 시작 시 사용, 없으면 다이렉트';

  @override
  String get settings_playback_stream_resolution => '기본 해상도';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      '트랜스코딩된 소스에 사용, 없으면 다음 낮은 해상도 사용';

  @override
  String get settings_playback_subtitle_lang_subtitle => '가능한 경우 자동 로드';

  @override
  String get settings_playback_subtitle_size => '자막 글꼴 크기';

  @override
  String get settings_playback_subtitle_pos => '자막 세로 위치';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '하단에서 $percent%';
  }

  @override
  String get settings_playback_subtitle_align => '자막 텍스트 정렬';

  @override
  String get settings_playback_subtitle_align_subtitle => '다중 행 자막 정렬';

  @override
  String get settings_playback_seek_double_tap => '왼쪽/오른쪽 두 번 탭하여 10초 탐색';

  @override
  String get settings_playback_seek_drag => '타임라인을 드래그하여 탐색';

  @override
  String get settings_playback_gravity_orientation => '중력 제어 화면 방향';

  @override
  String get settings_playback_open_fullscreen => '장면을 전체 화면으로 열기';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      '선택한 장면과 무작위 장면을 전체 화면으로 엽니다. 이전/다음은 현재 보기를 유지합니다.';

  @override
  String get settings_playback_controls_layout => '플레이어 컨트롤';

  @override
  String get settings_playback_controls_layout_subtitle =>
      '표시할 플레이어 버튼과 순서, 위치를 선택합니다';

  @override
  String get settings_playback_controls_inline => '인라인';

  @override
  String get settings_playback_controls_fullscreen => '전체 화면';

  @override
  String get settings_playback_controls_bottom => '하단 줄';

  @override
  String get settings_playback_controls_top_right => '오른쪽 상단';

  @override
  String get player_control_playlist => '재생목록';

  @override
  String get player_control_theater => '영화관 모드';

  @override
  String get scene_details_pull_fullscreen => '당겨서 전체 화면';

  @override
  String get scene_details_release_fullscreen => '놓아서 전체 화면';

  @override
  String get player_control_volume => '볼륨';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      '기기 센서를 사용하여 일치하는 방향으로 회전하도록 허용합니다(예: 좌/우 가로 방향 전환).';

  @override
  String get settings_playback_subtitle_lang_none_disabled => '없음(비활성화)';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one => '자동(하나만 있을 때)';

  @override
  String get settings_playback_subtitle_lang_english => '영어';

  @override
  String get settings_playback_subtitle_lang_chinese => '중국어';

  @override
  String get settings_playback_subtitle_lang_german => '독일어';

  @override
  String get settings_playback_subtitle_lang_french => '프랑스어';

  @override
  String get settings_playback_subtitle_lang_spanish => '스페인어';

  @override
  String get settings_playback_subtitle_lang_italian => '이탈리아어';

  @override
  String get settings_playback_subtitle_lang_japanese => '일본어';

  @override
  String get settings_playback_subtitle_lang_korean => '한국어';

  @override
  String get settings_playback_subtitle_align_left => '왼쪽';

  @override
  String get settings_playback_subtitle_align_center => '가운데';

  @override
  String get settings_playback_subtitle_align_right => '오른쪽';

  @override
  String get settings_support_title => '지원';

  @override
  String get settings_support_diagnostics => '진단 및 프로젝트 정보';

  @override
  String get settings_support_diagnostics_subtitle =>
      '도움이 필요할 때 런타임 로그를 열거나 저장소로 이동하세요.';

  @override
  String get settings_support_update_available => '업데이트 가능';

  @override
  String get settings_support_update_available_subtitle =>
      'GitHub에서 새 버전을 사용할 수 있습니다';

  @override
  String settings_support_update_to(String version) {
    return '$version 버전으로 업데이트';
  }

  @override
  String get settings_support_update_to_subtitle => '새로운 기능과 개선 사항이 기다리고 있습니다.';

  @override
  String get settings_support_update_channel => '업데이트 채널';

  @override
  String get settings_support_update_channel_subtitle => '내장 업데이트 확인이 따르는 릴리스';

  @override
  String get settings_support_update_channel_stable => '안정판';

  @override
  String get settings_support_update_channel_nightly => '나이틀리';

  @override
  String get settings_develop_force_update_dialog => '시작 시 항상 업데이트 대화상자 표시';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      '최신 상태여도 실행할 때마다 업데이트 대화상자를 표시합니다';

  @override
  String get settings_support_about => '정보';

  @override
  String get settings_support_about_subtitle => '프로젝트 및 소스 정보';

  @override
  String get settings_support_version => '버전';

  @override
  String get settings_support_version_loading => '버전 정보 로드 중...';

  @override
  String get settings_support_version_unavailable => '버전 정보를 사용할 수 없음';

  @override
  String get settings_support_github => 'GitHub 저장소';

  @override
  String get settings_support_github_subtitle => '소스 코드를 확인하고 문제를 보고하세요';

  @override
  String get settings_support_github_error => 'GitHub 링크를 열 수 없습니다';

  @override
  String get settings_support_issues => '문제 신고';

  @override
  String get settings_support_issues_subtitle =>
      '버그를 보고하여 StashFlow 개선에 도움을 주세요.';

  @override
  String get settings_develop_title => '개발';

  @override
  String get settings_develop_enable_logging => '디버그 로깅 활성화';

  @override
  String get settings_develop_enable_logging_subtitle =>
      '문제 해결을 위해 앱 로그를 기록합니다';

  @override
  String get settings_develop_save_error_logs => '서버 오류 시 로그 자동 저장';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      '각 오류 직전의 로그를 보안 저장소에 저장하고 최신 20개를 보관합니다. 디버그 로깅이 필요합니다.';

  @override
  String get settings_develop_clear_error_logs => '저장된 서버 오류 로그 삭제';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      '보안 저장소에서 저장된 로그를 모두 삭제합니다.';

  @override
  String get settings_develop_clear_error_logs_done => '저장된 로그를 삭제했습니다.';

  @override
  String get settings_develop_clear_error_logs_failed => '저장된 로그를 삭제할 수 없습니다.';

  @override
  String get settings_develop_error_log_lines => '오류 전 저장할 줄 수';

  @override
  String get settings_develop_saved_error_logs => '저장된 서버 오류 로그';

  @override
  String get settings_develop_no_saved_error_logs => '저장된 서버 오류 로그가 없습니다.';

  @override
  String get settings_develop_saved_error_logs_failed => '저장된 로그를 읽을 수 없습니다.';

  @override
  String get settings_develop_diagnostics => '진단 도구';

  @override
  String get settings_develop_diagnostics_subtitle => '문제 해결 및 성능';

  @override
  String get settings_develop_video_debug => '비디오 디버그 정보 표시';

  @override
  String get settings_develop_video_debug_subtitle =>
      '비디오 플레이어 위에 기술적인 재생 세부 정보를 오버레이로 표시합니다.';

  @override
  String get settings_develop_log_viewer => '디버그 로그 뷰어';

  @override
  String get settings_develop_log_viewer_subtitle => '앱 내 로그의 실시간 보기를 엽니다.';

  @override
  String get settings_develop_logs_copied => '로그가 클립보드에 복사되었습니다';

  @override
  String get settings_develop_no_logs => '아직 로그가 없습니다. 앱과 상호작용하여 로그를 캡처하세요.';

  @override
  String get settings_server_auth_basic => '기본 인증';

  @override
  String get settings_server_auth_bearer => '전달자 토큰';

  @override
  String get settings_server_auth_basic_desc =>
      '\'Authorization: Basic <base64(user:pass)>\' 헤더를 전송합니다.';

  @override
  String get settings_server_auth_bearer_desc =>
      '\'Authorization: Bearer <token>\' 헤더를 전송합니다.';

  @override
  String get common_edit => '편집';

  @override
  String get common_resolution => '해상도';

  @override
  String get common_orientation => '방향';

  @override
  String get common_landscape => '가로';

  @override
  String get common_portrait => '세로';

  @override
  String get common_square => '정사각형';

  @override
  String get performers_filter_saved => '필터 설정을 기본값으로 저장했습니다';

  @override
  String get images_title => '이미지';

  @override
  String get images_filter_title => '이미지 필터링';

  @override
  String get images_filter_saved => '필터 설정이 기본값으로 저장되었습니다';

  @override
  String get images_sort_title => '이미지 정렬';

  @override
  String get images_sort_saved => '정렬 환경설정이 기본값으로 저장되었습니다';

  @override
  String get image_rating_updated => '이미지 평점이 업데이트되었습니다.';

  @override
  String get gallery_rating_updated => '갤러리 평점이 업데이트되었습니다.';

  @override
  String get common_image => '이미지';

  @override
  String get common_gallery => '갤러리';

  @override
  String get images_gallery_rating_unavailable =>
      '갤러리 평점은 갤러리를 탐색할 때만 사용할 수 있습니다.';

  @override
  String images_rating(String rating) {
    return '평점: $rating / 5';
  }

  @override
  String get images_filtered_by_gallery => '갤러리로 필터링됨';

  @override
  String get images_slideshow_need_two => '슬라이드쇼에는 최소 2개의 이미지가 필요합니다.';

  @override
  String get images_slideshow_start_title => '슬라이드쇼 시작';

  @override
  String images_slideshow_interval(num seconds) {
    return '간격: ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return '전환: ${ms}ms';
  }

  @override
  String get common_forward => '앞으로';

  @override
  String get common_backward => '뒤로';

  @override
  String get images_slideshow_loop_title => '슬라이드쇼 반복';

  @override
  String get common_cancel => '취소';

  @override
  String get common_start => '시작';

  @override
  String get common_done => '완료';

  @override
  String get settings_keybind_assign_shortcut => '단축키 할당';

  @override
  String get settings_keybind_press_any => '아무 키 조합이나 누르세요...';

  @override
  String get scenes_select_tags => '태그 선택';

  @override
  String get scenes_no_scrapers => '사용 가능한 스크레이퍼가 없습니다';

  @override
  String get scenes_select_scraper => '스크레이퍼 선택';

  @override
  String get scenes_no_results_found => '결과를 찾을 수 없습니다';

  @override
  String get scenes_select_result => '결과 선택';

  @override
  String scenes_scrape_failed(String error) {
    return '스크랩 실패: $error';
  }

  @override
  String get scenes_updated_successfully => '장면이 성공적으로 업데이트되었습니다';

  @override
  String scenes_update_failed(String error) {
    return '장면 업데이트에 실패했습니다: $error';
  }

  @override
  String get scenes_edit_title => '장면 편집';

  @override
  String get scenes_field_studio => '스튜디오';

  @override
  String get scenes_field_tags => '태그';

  @override
  String get scenes_field_urls => '링크';

  @override
  String get scenes_edit_performer => '출연자 편집';

  @override
  String get scenes_edit_studio => '스튜디오 편집';

  @override
  String get common_no_title => '제목 없음';

  @override
  String get scenes_select_studio => '스튜디오 선택';

  @override
  String get scenes_select_performers => '출연자 선택';

  @override
  String get scenes_unmatched_scraped_tags => '일치하지 않는 스크랩된 태그';

  @override
  String get scenes_unmatched_scraped_performers => '일치하지 않는 스크랩된 출연자';

  @override
  String get scenes_no_matching_performer_found =>
      '라이브러리에서 일치하는 출연자를 찾을 수 없습니다';

  @override
  String get common_unknown => '알 수 없음';

  @override
  String scenes_studio_id_prefix(String id) {
    return '스튜디오 ID: $id';
  }

  @override
  String get tags_search_placeholder => '태그 검색...';

  @override
  String get scenes_duration_short => '< 5분';

  @override
  String get scenes_duration_medium => '5-20분';

  @override
  String get scenes_duration_long => '> 20분';

  @override
  String get details_scene_fingerprint_query => '씬 지문 쿼리';

  @override
  String get scenes_available_scrapers => '사용 가능한 스크레이퍼';

  @override
  String get scrape_results_existing => '기존 결과';

  @override
  String get scrape_results_scraped => '스크랩된 결과';

  @override
  String get stats_refresh_statistics => '통계 새로 고침';

  @override
  String get stats_library_stats => '도서관 통계';

  @override
  String get stats_stash_glance => '귀하의 보관함을 한 눈에 살펴보세요';

  @override
  String get stats_content => '콘텐츠';

  @override
  String get stats_organization => '조직';

  @override
  String get stats_activity => '활동';

  @override
  String get stats_scenes => '장면';

  @override
  String get stats_galleries => '갤러리';

  @override
  String get stats_performers => '출연자';

  @override
  String get stats_studios => '스튜디오';

  @override
  String get stats_groups => '여러 떼';

  @override
  String get stats_tags => '태그';

  @override
  String get stats_total_plays => '총 플레이 횟수';

  @override
  String stats_unique_items(int count) {
    return '고유 항목 $count개';
  }

  @override
  String get stats_total_o_count => '총 O-카운트';

  @override
  String get cast_airplay_pairing => 'AirPlay 페어링';

  @override
  String get cast_enter_pin => 'TV에 표시된 4자리 PIN을 입력하세요.';

  @override
  String get cast_pair => '쌍';

  @override
  String cast_connecting_to(String deviceName) {
    return '$deviceName에 연결 중...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return '$deviceName로 전송 중';
  }

  @override
  String cast_pairing_failed(String error) {
    return '페어링 실패: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return '캐스트 실패: $error';
  }

  @override
  String get cast_searching => '기기 검색 중...';

  @override
  String get cast_cast_to_device => '기기로 전송';

  @override
  String get settings_storage_images => '이미지';

  @override
  String get settings_storage_videos => '비디오';

  @override
  String get settings_storage_database => '데이터 베이스';

  @override
  String get settings_storage_clearing_image => '이미지 캐시를 지우는 중...';

  @override
  String get settings_storage_clearing_video => '비디오 캐시를 지우는 중...';

  @override
  String get settings_storage_clearing_database => '데이터베이스 캐시를 지우는 중...';

  @override
  String get settings_storage_cleared_image => '이미지 캐시가 삭제되었습니다.';

  @override
  String get settings_storage_cleared_video => '비디오 캐시가 삭제되었습니다.';

  @override
  String get settings_storage_cleared_database => '데이터베이스 캐시가 지워졌습니다.';

  @override
  String get settings_storage_clear => '분명한';

  @override
  String get settings_storage_error_loading => '크기를 로드하는 중에 오류가 발생했습니다.';

  @override
  String settings_storage_mb(num value) {
    return '$value MB';
  }

  @override
  String settings_storage_gb(num value) {
    return '$value GB';
  }

  @override
  String get settings_storage_100_mb => '100MB';

  @override
  String get settings_storage_500_mb => '500MB';

  @override
  String get settings_storage_1_gb => '1GB';

  @override
  String get settings_storage_2_gb => '2GB';

  @override
  String get settings_storage_unlimited => '제한 없는';

  @override
  String get settings_storage_limits => '제한';

  @override
  String get settings_storage_limits_subtitle => '최대 캐시 크기 설정';

  @override
  String get settings_storage_max_image_cache => '최대 이미지 캐시(MB)';

  @override
  String get settings_storage_max_video_cache => '최대 비디오 캐시(MB)';

  @override
  String get settings_storage => '저장소 및 캐시';

  @override
  String get settings_storage_usage => '저장소 사용량';

  @override
  String get settings_storage_usage_subtitle => '현재 캐시 사용 공간';

  @override
  String get settings_storage_subtitle => '로컬 캐시 및 저장 용량 제한 관리';

  @override
  String get performers_field_name => '이름';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => '상세 정보';

  @override
  String get performers_field_birth_year => '출생 연도';

  @override
  String get performers_field_age => '나이';

  @override
  String get performers_field_death_year => '사망 연도';

  @override
  String get performers_field_scene_count => '장면 수';

  @override
  String get performers_field_image_count => '이미지 수';

  @override
  String get performers_field_gallery_count => '갤러리 수';

  @override
  String get performers_field_play_count => '재생 횟수';

  @override
  String get performers_field_o_counter => 'O-카운터';

  @override
  String get performers_field_tag_count => '태그 수';

  @override
  String get performers_field_created_at => '생성 일시';

  @override
  String get performers_field_updated_at => '수정 일시';

  @override
  String get galleries_field_title => '제목';

  @override
  String get galleries_field_details => '상세 정보';

  @override
  String get galleries_field_date => '날짜';

  @override
  String get galleries_field_performer_age => '출연자 나이';

  @override
  String get galleries_field_performer_count => '출연자 수';

  @override
  String get galleries_field_tag_count => '태그 수';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => '경로';

  @override
  String get galleries_field_checksum => '체크섬';

  @override
  String get galleries_field_image_count => '이미지 수';

  @override
  String get galleries_field_file_count => '파일 수';

  @override
  String get galleries_field_created_at => '생성 일시';

  @override
  String get galleries_field_updated_at => '수정 일시';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => '제목';

  @override
  String get images_field_details => '상세 정보';

  @override
  String get images_field_path => '경로';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => '파일 수';

  @override
  String get images_field_o_counter => 'O-카운터';

  @override
  String get studios_field_name => '이름';

  @override
  String get studios_field_details => '상세 정보';

  @override
  String get studios_field_aliases => '별칭';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => '태그 수';

  @override
  String get studios_field_scene_count => '장면 수';

  @override
  String get studios_field_image_count => '이미지 수';

  @override
  String get studios_field_gallery_count => '갤러리 수';

  @override
  String get studios_field_sub_studio_count => '하위 스튜디오 수';

  @override
  String get studios_field_created_at => '생성 일시';

  @override
  String get studios_field_updated_at => '수정 일시';

  @override
  String get scenes_field_performer_age => '출연자 나이';

  @override
  String get scenes_field_performer_count => '출연자 수';

  @override
  String get scenes_field_tag_count => '태그 수';

  @override
  String get scenes_field_code => '코드';

  @override
  String get scenes_field_details => '상세 정보';

  @override
  String get scenes_field_director => '감독';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => '날짜';

  @override
  String get scenes_field_path => '경로';

  @override
  String get scenes_field_captions => '자막';

  @override
  String get scenes_field_duration => '길이 (초)';

  @override
  String get scenes_field_bitrate => '비트레이트';

  @override
  String get scenes_field_video_codec => '비디오 코덱';

  @override
  String get scenes_field_audio_codec => '오디오 코덱';

  @override
  String get scenes_field_framerate => '프레임레이트';

  @override
  String get scenes_field_file_count => '파일 수';

  @override
  String get scenes_field_play_count => '재생 횟수';

  @override
  String get scenes_field_play_duration => '재생 시간';

  @override
  String get scenes_field_o_counter => 'O-카운터';

  @override
  String get scenes_field_last_played_at => '최근 재생 일시';

  @override
  String get scenes_field_resume_time => '이어보기 시간';

  @override
  String get scenes_field_interactive_speed => '인터랙티브 속도';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID 수';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => '체크섬';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => '생성 일시';

  @override
  String get scenes_field_updated_at => '수정 일시';

  @override
  String get cast_stopped_resuming_locally => '전송이 중단되었습니다. 로컬에서 재생을 재개합니다';

  @override
  String get cast_stop_casting => '전송 중지';

  @override
  String get cast_cast => '전송';

  @override
  String get common_add => '추가';

  @override
  String get common_remove => '제거';

  @override
  String get common_clear => '비우기';

  @override
  String get common_download => '다운로드';

  @override
  String get common_star => '스타';

  @override
  String get settings_interface_card_title_font_size => '카드 제목 글자 크기';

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
  String get saving_video => '갤러리에 저장 중...';

  @override
  String get saved_to_album => 'StashFlow 앨범에 저장됨';

  @override
  String gallery_error(String message) {
    return '갤러리 오류: $message';
  }

  @override
  String failed_to_save(String error) {
    return '저장 실패: $error';
  }

  @override
  String get saving_image => '이미지 저장 중...';

  @override
  String common_select(String label) {
    return '$label 선택';
  }

  @override
  String common_saved_to(String path) {
    return '$path에 저장됨';
  }

  @override
  String get recent_searches => '최근 검색';

  @override
  String get initializing_player => '플레이어 초기화 중...';

  @override
  String get sort_scenes => '장면 정렬';

  @override
  String get failed_to_load_tap_to_retry => '불러오기 실패. 탭하여 다시 시도하세요.';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      '릴리스 페이지를 방문하여 다운로드하시겠습니까?';

  @override
  String get to_get_started_configure_stash_server =>
      '시작하려면 Stash 서버 연결 세부 정보를 구성해야 합니다.';

  @override
  String get loading => '로딩 중';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => '출연자 필터';

  @override
  String get update_download_install_prompt =>
      '지금 다운로드하여 설치하거나 릴리스 페이지에서 자세한 내용을 확인하세요.';

  @override
  String get update_download_and_install => '다운로드 및 설치';

  @override
  String get update_downloading => '업데이트 다운로드 중…';

  @override
  String update_downloading_progress(int percent) {
    return '업데이트 다운로드 중… $percent%';
  }

  @override
  String get update_ready_to_install => '업데이트를 설치할 준비가 되었습니다.';

  @override
  String get update_install => '설치';

  @override
  String get update_install_permission_required =>
      'StashFlow가 출처를 알 수 없는 앱을 설치하도록 허용한 다음 여기로 돌아와 계속하세요.';

  @override
  String get update_download_failed => '업데이트를 다운로드할 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get update_install_failed => '시스템 설치 프로그램을 열 수 없습니다.';

  @override
  String update_available(String version) {
    return 'StashFlow의 새 버전 ($version)을(를) 사용할 수 있습니다.';
  }

  @override
  String details_failed_update_favorite(String error) {
    return '즐겨찾기 업데이트 실패: $error';
  }

  @override
  String get scene_info_id => '장면 ID';

  @override
  String get scene_info_original_file_path => '원본 파일 경로';

  @override
  String get scene_info_resume_time => '재개 시간';

  @override
  String get scene_info_play_duration => '재생 시간';

  @override
  String get scene_info_urls => 'URL';

  @override
  String get scene_info_resolution => '해결';

  @override
  String get scene_info_bitrate => '비트레이트';

  @override
  String get scene_info_frame_rate => '프레임 속도';

  @override
  String get scene_info_format => '체재';

  @override
  String get scene_info_video_codec => '비디오 코덱';

  @override
  String get scene_info_audio_codec => '오디오 코덱';

  @override
  String get scene_info_stream => '개울';

  @override
  String get scene_info_preview => '시사';

  @override
  String get scene_info_preview_unavailable => '시사 영상을 사용할 수 없습니다';

  @override
  String get scene_info_screenshot => '스크린샷';

  @override
  String get scene_info_cover => '커버';

  @override
  String get scene_info_caption => '표제';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => '요정';

  @override
  String get scene_info_technical => '인위적인';

  @override
  String scene_studio_id(String id) {
    return 'ID: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 별',
      one: '별 1개',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow를 시작하지 못했습니다.';

  @override
  String get main_startup_failed_desc =>
      '앱 초기화가 완료되기 전에 시작 서비스가 실패했습니다.진단을 확인한 후 앱을 다시 시작하세요.';

  @override
  String common_searching_for(String query) {
    return '검색 중: \"$query\"';
  }

  @override
  String get cast_device => '장치';

  @override
  String get auth_enter_passcode => '계속하려면 비밀번호를 입력하세요.';

  @override
  String get auth_unlock => '터놓다';

  @override
  String get auth_incorrect_passcode => '잘못된 비밀번호';

  @override
  String get auth_app_locked => '앱이 잠겼습니다.';

  @override
  String get settings_security_passcode => '비밀번호';

  @override
  String get settings_security_passcode_configured => '구성됨';

  @override
  String get settings_security_passcode_not_configured => '구성되지 않음';

  @override
  String get settings_security_passcode_saved => '비밀번호가 저장되었습니다';

  @override
  String get settings_security_passcode_removed => '비밀번호가 삭제되었습니다.';

  @override
  String get settings_security_enable_app_lock => '앱 잠금 활성화';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      '앱 재개/실행 시 비밀번호가 필요합니다.';

  @override
  String get settings_security_lock_on_launch => '앱 실행 시 잠금';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      '앱이 열리면 즉시 비밀번호를 요청하세요.';

  @override
  String get settings_security_biometric_unlock => '생체 인식으로 잠금 해제';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      '지문 또는 얼굴 인식을 사용합니다. 비밀번호는 대체 수단으로 계속 사용할 수 있습니다.';

  @override
  String get auth_use_biometrics => '생체 인식 사용';

  @override
  String get auth_biometric_reason => 'StashFlow 잠금 해제';

  @override
  String get settings_security_background_lock_timer => '백그라운드 잠금 타이머';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      '앱이 잠기기 전에 백그라운드에 머무를 수 있는 시간입니다.';

  @override
  String get settings_security_recents_preview => '최근 앱 미리보기';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Android 최근 앱 화면에 StashFlow를 표시하는 방식입니다.';

  @override
  String get settings_security_recents_hidden => '숨김';

  @override
  String get settings_security_recents_blurred => '흐리게';

  @override
  String get settings_security_recents_normal => '일반';

  @override
  String get settings_security_set_passcode => '비밀번호 설정';

  @override
  String get settings_security_passcode_prompt => '비밀번호(4~8자리)';

  @override
  String get settings_security_confirm_passcode => '확인하다';

  @override
  String get settings_security_error_numeric => '길이가 4~8인 숫자만 사용하세요.';

  @override
  String get settings_security_error_mismatch => '비밀번호가 일치하지 않습니다.';

  @override
  String get common_change => '변화';

  @override
  String get common_set => '세트';

  @override
  String get common_immediately => '즉시';

  @override
  String common_sec(int value) {
    return '$value초';
  }

  @override
  String common_min(int value) {
    return '$value분';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => '보안';

  @override
  String get settings_security_subtitle => '앱 잠금 및 비밀번호 설정';

  @override
  String get settings_security_app_lock => '앱 잠금';

  @override
  String get settings_security_app_lock_subtitle => '백그라운드 후 비밀번호로 접근을 보호하세요.';

  @override
  String get common_saved_filters => '저장된 필터';

  @override
  String get tools => '도구';

  @override
  String get tools_section_subtitle => '씬에 대한 유지 관리 및 메타데이터 워크플로.';

  @override
  String get tools_scene_deduplication_subtitle => '중복된 씬을 찾아 관리합니다.';

  @override
  String get tools_scene_tagger_subtitle => 'Stash-box로 현재 씬 페이지를 스크랩합니다.';

  @override
  String get preset_deleted => '사전 설정이 삭제되었습니다.';

  @override
  String get delete_preset => '프리셋 삭제';

  @override
  String get common_delete => '삭제';

  @override
  String get save_preset => '사전 설정 저장';

  @override
  String get no_saved_presets => '저장된 사전 설정이 없습니다.';

  @override
  String get scene_tagger => '장면 태깅';

  @override
  String get scene_tagger_current_page => '현재 페이지';

  @override
  String get scene_tagger_random_unorganized => '미정리 장면 무작위 선택';

  @override
  String get scene_tagger_hide_unmatched => '일치 항목이 없는 장면 숨기기';

  @override
  String scene_tagger_create_performers(String names) {
    return '적용할 때 일치하는 항목이 없는 출연자 생성: $names';
  }

  @override
  String get scene_tagger_status => '상태';

  @override
  String get scene_tagger_no_match => '일치하는 항목이 없습니다';

  @override
  String get scene_tool_scroll_for_more => '스크롤하여 더 많은 설정 보기';

  @override
  String get page_size => '페이지 크기';

  @override
  String get mode => '모드';

  @override
  String get sort => '정렬';

  @override
  String get desc => '내림차순';

  @override
  String get asc => '오름차순';

  @override
  String get filter => '필터';

  @override
  String get load_preset => '사전 설정 로드';

  @override
  String get preset => '프리셋';

  @override
  String get stash_box_scraper => '보관함 스크레이퍼';

  @override
  String get start_tagging => '태그 시작';

  @override
  String get stop => '중지';

  @override
  String get open_scene => '장면 열기';

  @override
  String get skip => '건너뛰다';

  @override
  String get apply => '적용';

  @override
  String get selected => '선택됨';

  @override
  String get select => '선택';

  @override
  String get preview => '미리보기';

  @override
  String get delete_scene => '장면 삭제';

  @override
  String get metadata_only => '메타데이터만';

  @override
  String get files => '파일';

  @override
  String get scene_deleted => '장면이 삭제되었습니다.';

  @override
  String get delete_metadata => '메타데이터 삭제';

  @override
  String get delete_files => '파일 삭제';

  @override
  String get scene_deduplication => '장면 중복 제거';

  @override
  String get no_duplicates_found => '중복된 항목이 없습니다.';

  @override
  String get search_accuracy => '검색 정확도';

  @override
  String get duration_difference => '기간 차이';

  @override
  String get only_select_matching_codecs => '일치하는 코덱만 선택';

  @override
  String get select_scenes => '장면 선택';

  @override
  String get all_but_largest_resolution => '가장 큰 해상도를 제외한 모든 것';

  @override
  String get all_but_largest_file => '가장 큰 파일을 제외한 모든 파일';

  @override
  String get all_but_oldest => '가장 오래된 항목만 제외';

  @override
  String get all_but_youngest => '가장 최신 항목만 제외';

  @override
  String get select_none => '선택 해제';

  @override
  String get merge => '병합';

  @override
  String get previous_page => '이전 페이지';

  @override
  String get next_page => '다음 페이지';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return '페이지 $page/$totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return '결과 $index / $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '\"$name\"을(를) 삭제하시겠습니까? 이 작업은 취소할 수 없습니다.';
  }

  @override
  String get enter_preset_name => '프리셋 이름을 입력하세요';

  @override
  String get delete_scene_confirm => '이 장면을 삭제하시겠습니까?';

  @override
  String delete_selected_count(int selectedCount) {
    return '선택 항목 삭제($selectedCount)';
  }

  @override
  String get saved_presets => '저장된 프리셋';

  @override
  String get current_settings => '현재 설정';

  @override
  String get available_presets => '사용 가능한 프리셋';

  @override
  String get existing_names_are_overwritten => '기존 이름은 덮어써집니다';

  @override
  String get active_settings_saved_server => '현재 활성 설정이 서버에 저장됩니다.';

  @override
  String failed_to_save_filter(String error) {
    return '필터를 저장하지 못했습니다: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return '프리셋을 삭제하지 못했습니다: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return '정렬: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return '필터: $count';
  }

  @override
  String search_label(String query) {
    return '검색: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return '프리셋을 불러오지 못했습니다: $error';
  }

  @override
  String saved_item(String item) {
    return '$item 저장됨';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Stash Box를 불러올 수 없습니다: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '장면 $count개를 삭제할까요?';
  }

  @override
  String get delete_scenes_help =>
      'Stash 메타데이터만 제거할지, 장면 파일과 생성된 보조 파일까지 함께 삭제할지 선택하세요.';

  @override
  String deleted_n_scenes(int count) {
    return '장면 $count개를 삭제했습니다';
  }

  @override
  String delete_failed_error(String error) {
    return '삭제 실패: $error';
  }

  @override
  String get configuration => '구성';

  @override
  String missing_phashes_for_scenes(int count) {
    return '장면 $count개에 phash가 없습니다. phash 생성 작업을 실행하세요.';
  }

  @override
  String get merge_editing_not_wired => '병합 편집은 아직 StashFlow에 연결되어 있지 않습니다.';

  @override
  String duplicate_sets_count(int count) {
    return '중복 세트 $count개';
  }

  @override
  String duplicate_set_number(int number) {
    return '중복 세트 $number';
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
      other: '태그 $countString개',
      one: '태그 1개',
      zero: '태그 없음',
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
      other: '그룹 $countString개',
      one: '그룹 1개',
      zero: '그룹 없음',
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
      other: '마커 $countString개',
      one: '마커 1개',
      zero: '마커 없음',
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
      other: '갤러리 $countString개',
      one: '갤러리 1개',
      zero: '갤러리 없음',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked개 확인 • $matches개 일치';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '이 페이지의 장면 $count개';
  }

  @override
  String get no_matched_scenes_yet => '아직 일치하는 장면이 없습니다.';

  @override
  String get no_scenes_match_configuration => '이 구성과 일치하는 장면이 없습니다.';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count개 확인됨';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => '길게 눌러 라이브러리 통계 보기';

  @override
  String get scene_details_marker_created => '마커가 생성되었습니다.';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return '마커 생성 실패: $error';
  }

  @override
  String get scene_details_delete_marker_title => '마커 삭제';

  @override
  String scene_details_delete_marker_content(String title) {
    return '마커 \'$title\'을 삭제하시겠습니까?';
  }

  @override
  String get scene_details_marker_deleted => '마커가 삭제되었습니다.';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return '마커 삭제 실패: $error';
  }

  @override
  String get scene_details_add_marker => '마커 추가';

  @override
  String get scene_details_create_marker => '만들다';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return '마커 $title 삭제';
  }

  @override
  String get scenes_page_markers_tooltip => '마커';

  @override
  String get auto_marker_name => '마커 이름';

  @override
  String get auto_missing_field => '누락된 필드';

  @override
  String get filter_markers_title => '필터 마커';

  @override
  String get marker_title => '채점자';

  @override
  String get duration_title => '지속';

  @override
  String get scene_title => '장면';

  @override
  String get dates_title => '날짜';

  @override
  String get created_at_title => '생성 날짜';

  @override
  String get updated_at_title => '업데이트 날짜';

  @override
  String get scene_date_title => '장면 날짜';

  @override
  String get scene_created_at_title => '장면 생성 시간';

  @override
  String get scene_updated_at_title => '장면 업데이트 시간';

  @override
  String get organized_title => '정리됨';

  @override
  String get interactive_title => '인터랙티브';

  @override
  String get scraped_metadata_title => '스크랩된 메타데이터';

  @override
  String get local_scene_title => '지역 현장';

  @override
  String get sort_markers_title => '정렬 마커';

  @override
  String get markers_title => '마커';

  @override
  String get sub_group_count_title => '하위 그룹 수';

  @override
  String get markers_browsing_mode_subtitle => '마커의 기본 탐색 모드';

  @override
  String get stats_subtitle_0_gb => '0.00GB';

  @override
  String get stats_subtitle_0_unique_items => '0개의 고유 아이템';

  @override
  String get markers_search_hint => '검색 마커';

  @override
  String get tags_title => '태그';

  @override
  String get scenes_title => '장면';

  @override
  String get settings_config_backup_title => '앱 구성';

  @override
  String get settings_config_backup_subtitle => '사용자용 설정 및 서버 프로필 저장 또는 교체';

  @override
  String get settings_config_export => '구성 저장';

  @override
  String get settings_config_import => '구성 가져오기';

  @override
  String get settings_config_include_credentials => '자격 증명을 암호화하지 않고 포함';

  @override
  String get settings_config_credentials_warning =>
      '이 파일을 가진 사람은 누구나 서버 자격 증명과 앱 잠금 암호를 읽을 수 있습니다.';

  @override
  String get settings_config_exported => '구성이 저장되었습니다';

  @override
  String get settings_config_import_title => '앱 구성을 교체하시겠습니까?';

  @override
  String settings_config_import_summary(int profileCount) {
    return '이 파일에는 $profileCount개의 서버 프로필이 포함되어 있습니다. 가져오면 현재 사용자용 설정과 프로필이 모두 교체됩니다.';
  }

  @override
  String get settings_config_import_confirm => '구성 교체';

  @override
  String get settings_config_imported =>
      '구성을 가져왔습니다. 모든 설정을 적용하려면 앱을 다시 시작하세요.';

  @override
  String get settings_config_invalid => '구성 파일이 유효하지 않거나 지원되지 않습니다.';

  @override
  String get settings_config_plaintext_label =>
      '자격 증명은 내보낸 파일에 읽을 수 있는 텍스트로 저장됩니다.';

  @override
  String get scenes_field_production_date => '제작일';

  @override
  String get sort_o_count_all => 'O 카운터(하위 스튜디오 포함)';

  @override
  String get sort_performers_count_all => '출연자 수(하위 스튜디오 포함)';

  @override
  String get sort_scene_marker_count => '영상 마커 수';

  @override
  String get sort_sub_group_description => '하위 그룹 설명';

  @override
  String get sort_sub_group_order => '하위 그룹 순서';

  @override
  String get sort_scene_id => '영상 ID';

  @override
  String get sort_scenes_updated_at => '영상 수정 날짜';

  @override
  String get filter_ids => 'ID(쉼표로 구분)';

  @override
  String get filter_excluded_ids => '제외 ID(쉼표로 구분)';

  @override
  String get filter_depth => '계층 깊이';

  @override
  String get filter_distance => '거리';

  @override
  String get filter_endpoint => '엔드포인트';

  @override
  String get filter_custom_fields => '사용자 지정 필드';

  @override
  String get filter_field => '필드';

  @override
  String get filter_values => '값(쉼표로 구분)';

  @override
  String get filter_folder => '폴더';

  @override
  String get filter_photographer => '사진가';

  @override
  String get settings_playback_mpv_title => '동영상 디코딩 및 출력';

  @override
  String get settings_playback_mpv_subtitle =>
      '새로 생성되는 플레이어에 적용됩니다. 재생 중인 동영상과 미리 로드된 피드 플레이어에 적용하려면 앱을 다시 시작하세요.';

  @override
  String get settings_playback_mpv_vo => '영상 출력 (vo)';

  @override
  String get settings_playback_mpv_hwdec => '하드웨어 디코딩 (hwdec)';

  @override
  String get settings_playback_mpv_default => '플랫폼 기본값';

  @override
  String get settings_playback_mpv_software => '소프트웨어 디코딩 (no)';

  @override
  String get settings_playback_mpv_auto => '자동 (auto)';

  @override
  String get settings_playback_mpv_auto_safe => '자동, 안전 모드 (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy => '자동, 메모리 복사 (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU 출력 (gpu)';

  @override
  String get settings_playback_mpv_libmpv => '내장 출력 (libmpv)';

  @override
  String get settings_playback_mpv_embed => 'Android 직접 출력 (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Android 하드웨어 디코더 (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android 하드웨어 디코더, 메모리 복사 (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Android 직접 출력을 선택하면 mediacodec 디코딩이 사용되며 mpv 자막 렌더링과 영상 필터는 지원되지 않습니다. 다른 디코더를 선택하면 기본 출력으로 돌아갑니다.';

  @override
  String get settings_playback_mpv_gpu_next =>
      'GPU next 출력 (gpu-next, Android)';

  @override
  String get settings_playback_mpv_rendering => '렌더링 및 움직임';

  @override
  String get settings_playback_mpv_interpolation => '프레임 보간 (interpolation)';

  @override
  String get settings_playback_mpv_sync => '영상 동기화 (video-sync)';

  @override
  String get settings_playback_mpv_tscale => '보간 필터 (tscale)';

  @override
  String get settings_playback_mpv_scale => '확대 필터 (scale)';

  @override
  String get settings_playback_mpv_dscale => '축소 필터 (dscale)';

  @override
  String get settings_playback_mpv_cscale => '색차 필터 (cscale)';

  @override
  String get settings_playback_mpv_deband => '밴딩 감소 (deband)';

  @override
  String get settings_playback_mpv_enabled => '사용 (yes)';

  @override
  String get settings_playback_mpv_disabled => '사용 안 함 (no)';

  @override
  String get settings_playback_mpv_conf => '사용자 지정 mpv 설정';

  @override
  String get settings_playback_mpv_rendering_help =>
      '새 플레이어만 적용됩니다. 보간은 기본적으로 display-resample을 사용하며 데스크톱 타이밍으로 제한될 수 있습니다. Android 직접 출력은 렌더링 옵션을 무시합니다. 고품질 필터는 GPU 부하를 늘립니다.';

  @override
  String get settings_playback_mpv_conf_help =>
      '한 줄에 option=value 입력. # 주석 줄과 따옴표 값을 지원합니다. 아래 지원 옵션이 선택 항목보다 우선합니다. 프로필, 외부 파일, 스크립트 및 앱 관리 옵션은 지원하지 않습니다. mpv가 잘못된 값을 무시할 수 있습니다. 비우고 저장하면 초기화됩니다. 모든 플레이어에 적용하려면 앱을 다시 시작하세요.';

  @override
  String get settings_playback_mpv_conf_invalid =>
      '지원하는 option=value 줄을 사용하세요(최대 16,384자).';

  @override
  String get settings_playback_mpv_conf_saved =>
      '저장했습니다. 모든 플레이어에 적용하려면 앱을 다시 시작하세요.';

  @override
  String get settings_playback_mpv_libmpv_software => '내장 소프트웨어 출력 (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API 디코딩 (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'VA-API 디코딩, 복사 방식 (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA 디코딩 (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'NVIDIA 디코딩, 복사 방식 (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'VDPAU 디코딩, 복사 방식 (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux는 gpu-next나 창 출력 대신 내장 libmpv를 사용합니다. 소프트웨어 출력은 느리며 GPU 렌더링 설정을 무시합니다. 디코더 지원은 GPU와 드라이버에 따라 다릅니다. 복사 방식은 소프트웨어 출력에서도 작동합니다. 지원하지 않으면 소프트웨어 디코딩으로 전환합니다.';

  @override
  String get settings_interface_miniplayer_bottom_spacer => '미니 플레이어 하단 여백';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      '시스템 작업 표시줄에 가려질 때 미니 플레이어와 플로팅 컨트롤 아래에 여백을 추가합니다.';

  @override
  String get settings_interface_miniplayer_bottom_offset => '하단 간격';

  @override
  String get tools_library_scan => '라이브러리 스캔';

  @override
  String get tools_generate_content => '콘텐츠 생성';

  @override
  String get tools_scan_description => '서버에서 새 파일과 변경된 파일을 찾습니다.';

  @override
  String get tools_generate_description => '서버의 현재 미리보기 설정으로 라이브러리 미디어를 생성합니다.';

  @override
  String get tools_run_all => '전체 라이브러리에서 실행';

  @override
  String get tools_run_selected => '선택한 폴더에서 실행';

  @override
  String get tools_task_options => '작업 옵션';

  @override
  String get tools_options_sync => '변경 사항은 현재 서버에 자동 저장되며 웹 앱과 공유됩니다.';

  @override
  String get tools_option_covers => '장면 커버';

  @override
  String get tools_option_previews => '동영상 미리보기';

  @override
  String get tools_option_image_previews => '움직이는 이미지 미리보기';

  @override
  String get tools_option_sprites => '스프라이트 및 VTT 파일';

  @override
  String get tools_option_phashes => '동영상 지각 해시';

  @override
  String get tools_option_image_thumbnails => '이미지 썸네일';

  @override
  String get tools_option_image_phashes => '이미지 지각 해시';

  @override
  String get tools_option_clip_previews => '클립 미리보기';

  @override
  String get tools_option_rescan => '변경되지 않은 파일도 다시 스캔';

  @override
  String get tools_option_markers => '마커 동영상';

  @override
  String get tools_option_marker_previews => '움직이는 마커 미리보기';

  @override
  String get tools_option_marker_screenshots => '마커 스크린샷';

  @override
  String get tools_option_transcodes => '트랜스코딩';

  @override
  String get tools_option_heatmaps => '인터랙티브 히트맵 및 속도';

  @override
  String get tools_option_overwrite => '기존 생성 파일 덮어쓰기';

  @override
  String get tools_overwrite_warning => '기존 생성 미디어가 교체됩니다.';

  @override
  String get tools_load_failed => '서버 작업 설정을 불러오지 못했습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get tools_save_failed =>
      '서버에 변경 사항을 저장하지 못했습니다. 이전 값으로 복원했습니다. 다시 시도하세요.';

  @override
  String get tools_start_failed =>
      '작업 대기열 등록을 확인하지 못했습니다. 다시 시도하기 전에 서버 대기열을 확인하세요.';

  @override
  String tools_job_queued(String id) {
    return '작업 $id이(가) 서버 대기열에 등록되었습니다.';
  }

  @override
  String get tools_select_folders => '서버 폴더 선택';

  @override
  String get tools_server_folders => '서버 경로를 탐색하거나 입력한 다음 각 폴더를 선택 목록에 추가하세요.';

  @override
  String get tools_server_path => '서버 폴더 경로';

  @override
  String get tools_browse => '찾아보기';

  @override
  String get tools_parent_folder => '상위 폴더로';

  @override
  String get tools_directory_failed =>
      '서버 폴더 목록을 가져오지 못했습니다. 경로를 확인하고 다시 시도하거나 직접 입력하세요.';

  @override
  String get tools_job_queue => '서버 작업 대기열';

  @override
  String get tools_jobs_empty => '서버 대기열에 작업이 없습니다.';

  @override
  String get tools_jobs_failed => '서버 대기열을 불러오지 못했습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get tools_job_ready => '대기 중';

  @override
  String get tools_job_running => '실행 중';

  @override
  String get tools_job_stopping => '중지 중';

  @override
  String get tools_job_finished => '완료';

  @override
  String get tools_job_cancelled => '취소됨';

  @override
  String get tools_job_failed => '실패';

  @override
  String tools_job_eta(int seconds) {
    return '약 $seconds초 남음';
  }

  @override
  String get tools_stop_job => '작업 중지';

  @override
  String get tools_stop_all_jobs => '서버의 모든 작업 중지';

  @override
  String get tools_stop_failed => '작업을 중지하지 못했습니다. 서버 대기열을 확인하고 다시 시도하세요.';

  @override
  String get tv_quick_menu => '빠른 메뉴';

  @override
  String get tv_now_playing => '지금 재생 중';

  @override
  String get tv_scroll_to_top => '맨 위로 이동';

  @override
  String get tv_press_back_again_to_exit => '종료하려면 뒤로 버튼을 한 번 더 누르세요';

  @override
  String get tv_quick_menu_hint =>
      '확인 길게: 정보 · 왼쪽 길게: 메뉴 · 위 길게: 상단 바 · 뒤로 길게: 빠른 메뉴';

  @override
  String get tv_watch_fullscreen => '전체 화면으로 보기';

  @override
  String get tv_player_quick_settings => '플레이어 설정';

  @override
  String get tv_image_zoom_toggle => '확대/축소 전환';

  @override
  String get tv_toggle_slideshow => '슬라이드쇼 전환';

  @override
  String get tv_navigation_menu => '탐색 메뉴';

  @override
  String mini_player_semantics_label(String title) {
    return '지금 재생 중: $title. 장면 세부 정보 열기.';
  }

  @override
  String get settings_server_url_required => '서버 URL을 입력하세요.';
}
