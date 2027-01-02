// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get local_captions_cancel_download => '取消下载';

  @override
  String get local_captions_download_speech => '下载语音模型';

  @override
  String get local_captions_download_translation => '下载翻译模型';

  @override
  String get local_captions_advanced => '高级设置';

  @override
  String get local_captions_auto_model => '自动选择（已下载模型）';

  @override
  String get local_captions_catalog_help =>
      '浏览 Hugging Face 上兼容的 Whisper、Transducer、SenseVoice、Paraformer 和 Marian OPUS-MT 模型。下载前请检查模型说明和许可证；大模型可能超出设备内存。';

  @override
  String get local_captions_catalog_error => '无法加载模型目录。请检查网络连接后重试。';

  @override
  String get local_captions_incompatible => '此仓库不包含兼容的模型格式。';

  @override
  String get local_captions_downloaded => '已下载的模型';

  @override
  String get local_captions_multilingual => '多语言';

  @override
  String get local_captions_configure => '转录与翻译';

  @override
  String get local_captions_transcription => '转写';

  @override
  String get local_captions_translation => '翻译';

  @override
  String get local_captions_transcribe_with => '转写方式';

  @override
  String get local_captions_translate_with => '翻译方式';

  @override
  String get local_captions_engine_local => '本机';

  @override
  String get local_captions_engine_api => 'OpenAI 兼容 API';

  @override
  String get local_captions_engine_subtitles => '跳过（翻译现有字幕）';

  @override
  String get local_captions_engine_off => '跳过';

  @override
  String get local_captions_subtitle_input => '要翻译的字幕';

  @override
  String get local_captions_subtitles_help => '不分析音频，直接翻译场景已有的字幕。';

  @override
  String get local_captions_remote_speech_help => '将音频发送到服务器，而不使用已下载的语音模型。';

  @override
  String get local_captions_remote_translate_help =>
      '将字幕文本发送到聊天服务器，而不使用已下载的翻译模型。';

  @override
  String get local_captions_remote_source_required => '请选择源语言：已下载的翻译模型需要它。';

  @override
  String get local_captions_remote_url => 'API 基础 URL';

  @override
  String get local_captions_remote_key => 'API 密钥';

  @override
  String get local_captions_remote_speech_model => '转录模型';

  @override
  String get local_captions_remote_translation_model => '翻译模型';

  @override
  String get local_captions_remote_translation_url => '翻译 API 基础 URL';

  @override
  String get local_captions_remote_translation_url_help =>
      '可选。留空则使用转写服务器翻译，也可填写 llama.cpp 等聊天服务器。';

  @override
  String get local_captions_remote_translation_key => '翻译 API 密钥';

  @override
  String get local_captions_remote_invalid => '请输入有效的 http(s) URL 和模型名称。';

  @override
  String get local_captions_remote_check => '检查服务器';

  @override
  String local_captions_remote_check_ok(int count) {
    return '已连接 · $count 个模型';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return '服务器检查失败：$reason';
  }

  @override
  String get local_captions_source => '源语言';

  @override
  String get local_captions_output => '输出语言';

  @override
  String get local_captions_automatic => '自动识别';

  @override
  String get local_captions_model_default => '模型默认值';

  @override
  String get local_captions_auto_help =>
      '多语言 Whisper 和 SenseVoice 可逐段识别语种，英语专用 .en 模型不支持。混合语言或很短的语音可能需要手动指定语种。';

  @override
  String get local_captions_window => '音频窗口';

  @override
  String get local_captions_threads => '语音识别线程数';

  @override
  String get local_captions_threshold => '语音检测阈值';

  @override
  String get local_captions_threshold_help => '较低值可识别更轻的声音；较高值可排除更多噪声。';

  @override
  String get local_captions_acceleration => '硬件加速';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return '对未量化的语音模型使用 $accelerator。量化（int8）模型使用 CPU。';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      '此设备没有受支持的语音加速器；识别将使用 CPU。';

  @override
  String get local_captions_delay => '字幕延迟';

  @override
  String get local_captions_bilingual => '同时显示原文与译文';

  @override
  String local_captions_missing_pair(String source, String target) {
    return '尚未下载 $source → $target 模型。请在设置中选择匹配的翻译模型。';
  }

  @override
  String local_captions_detected(String language) {
    return '识别到的语言：$language';
  }

  @override
  String get local_captions_model_missing => '请下载语音模型以开始。';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': '南非荷兰语',
      'am': '阿姆哈拉语',
      'ar': '阿拉伯语',
      'as': '阿萨姆语',
      'az': '阿塞拜疆语',
      'ba': '巴什基尔语',
      'be': '白俄罗斯语',
      'bg': '保加利亚语',
      'bn': '孟加拉语',
      'bo': '藏语',
      'br': '布列塔尼语',
      'bs': '波斯尼亚语',
      'ca': '加泰罗尼亚语',
      'cs': '捷克语',
      'cy': '威尔士语',
      'da': '丹麦语',
      'de': '德语',
      'el': '希腊语',
      'en': '英语',
      'es': '西班牙语',
      'et': '爱沙尼亚语',
      'eu': '巴斯克语',
      'fa': '波斯语',
      'fi': '芬兰语',
      'fo': '法罗语',
      'fr': '法语',
      'gl': '加利西亚语',
      'gu': '古吉拉特语',
      'ha': '豪萨语',
      'haw': '夏威夷语',
      'he': '希伯来语',
      'hi': '印地语',
      'hr': '克罗地亚语',
      'ht': '海地克里奥尔语',
      'hu': '匈牙利语',
      'hy': '亚美尼亚语',
      'id': '印度尼西亚语',
      'is': '冰岛语',
      'it': '意大利语',
      'ja': '日语',
      'jw': '爪哇语',
      'ka': '格鲁吉亚语',
      'kk': '哈萨克语',
      'km': '高棉语',
      'kn': '卡纳达语',
      'ko': '韩语',
      'la': '拉丁语',
      'lb': '卢森堡语',
      'ln': '林加拉语',
      'lo': '老挝语',
      'lt': '立陶宛语',
      'lv': '拉脱维亚语',
      'mg': '马拉加斯语',
      'mi': '毛利语',
      'mk': '马其顿语',
      'ml': '马拉雅拉姆语',
      'mn': '蒙古语',
      'mr': '马拉地语',
      'ms': '马来语',
      'mt': '马耳他语',
      'my': '缅甸语',
      'ne': '尼泊尔语',
      'nl': '荷兰语',
      'nn': '挪威尼诺斯克语',
      'no': '挪威语',
      'oc': '奥克语',
      'pa': '旁遮普语',
      'pl': '波兰语',
      'ps': '普什图语',
      'pt': '葡萄牙语',
      'ro': '罗马尼亚语',
      'ru': '俄语',
      'sa': '梵语',
      'sd': '信德语',
      'si': '僧伽罗语',
      'sk': '斯洛伐克语',
      'sl': '斯洛文尼亚语',
      'sn': '绍纳语',
      'so': '索马里语',
      'sq': '阿尔巴尼亚语',
      'sr': '塞尔维亚语',
      'su': '巽他语',
      'sv': '瑞典语',
      'sw': '斯瓦希里语',
      'ta': '泰米尔语',
      'te': '泰卢固语',
      'tg': '塔吉克语',
      'th': '泰语',
      'tk': '土库曼语',
      'tl': '菲律宾语',
      'tr': '土耳其语',
      'tt': '鞑靼语',
      'uk': '乌克兰语',
      'ur': '乌尔都语',
      'uz': '乌兹别克语',
      'vi': '越南语',
      'yi': '意第绪语',
      'yo': '约鲁巴语',
      'zh': '中文',
      'yue': '粤语',
      'zh_Hant': '繁体中文',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => '生成字幕';

  @override
  String get local_captions_help =>
      '观看时转写音频或翻译字幕，可在本机处理，也可通过 OpenAI 兼容服务器。下载可能消耗移动数据；开始播放和跳转需要准备时间。';

  @override
  String get local_captions_speech_models => '语音模型';

  @override
  String get local_captions_translation_models => '翻译模型';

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
  String get local_captions_chinese_simplified => '中文（简体）';

  @override
  String get local_captions_select => '使用模型';

  @override
  String get local_captions_model_error => '模型操作失败。请检查存储空间和网络连接后重试。';

  @override
  String get local_captions_mismatch => '请下载匹配源语言和输出语言的翻译模型。';

  @override
  String get local_captions_transcribe => '生成字幕…';

  @override
  String get local_captions_preparing => '正在生成字幕…';

  @override
  String get local_captions_failed => '字幕生成失败。请从字幕菜单重试。';

  @override
  String get local_captions_unsupported => '设备端字幕需要原生播放器。不支持网页和投屏。';

  @override
  String get local_captions_manage => '管理字幕模型';

  @override
  String get video_debug_format => 'MIME 类型';

  @override
  String get video_debug_variant => '版本';

  @override
  String get video_debug_source => '来源';

  @override
  String get video_debug_decoder => '解码器';

  @override
  String get video_debug_codec => '编解码器';

  @override
  String get video_debug_hardware => '当前硬件解码';

  @override
  String get video_debug_output => '视频输出';

  @override
  String get video_debug_pixel_format => '像素格式';

  @override
  String get video_debug_performance => '性能';

  @override
  String get video_debug_source_fps => '源帧率';

  @override
  String get video_debug_output_fps => '输出帧率';

  @override
  String get video_debug_decoder_drops => '解码丢帧';

  @override
  String get video_debug_output_drops => '输出丢帧';

  @override
  String get video_debug_av_sync => '音视频同步';

  @override
  String get video_debug_cache => '解复用缓存';

  @override
  String get video_debug_buffer => '提前缓冲';

  @override
  String get video_debug_startup => '启动';

  @override
  String get video_debug_prewarm => '预热';

  @override
  String get video_debug_success => '成功';

  @override
  String get video_debug_failed => '失败';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => '令牌';

  @override
  String get filter_value => '值';

  @override
  String get common_yes => '是';

  @override
  String get common_no => '否';

  @override
  String get common_clear_history => '清除历史记录';

  @override
  String get nav_scenes => '场景';

  @override
  String get nav_performers => '演员';

  @override
  String get nav_studios => '制片商';

  @override
  String get nav_tags => '标签';

  @override
  String get nav_galleries => '图库';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个场景',
      zero: '无场景',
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
      other: '$countString 位演员',
      zero: '无演员',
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
      other: '播放 $countString 次',
      one: '播放 1 次',
      zero: '没有播放',
    );
    return '$_temp0';
  }

  @override
  String get common_reset => '重置';

  @override
  String get common_apply => '应用';

  @override
  String get common_save_default => '保存为默认';

  @override
  String get common_advanced_sort_options => '高级排序选项';

  @override
  String get common_sort_method => '排序方式';

  @override
  String get common_direction => '方向';

  @override
  String get common_ascending => '升序';

  @override
  String get common_descending => '降序';

  @override
  String get common_favorites_only => '仅收藏';

  @override
  String get common_apply_sort => '应用排序';

  @override
  String get common_apply_filters => '应用筛选';

  @override
  String get common_view_all => '查看全部';

  @override
  String get common_default => '默认';

  @override
  String get common_later => '以后';

  @override
  String get common_release_details => '发布详情';

  @override
  String get common_configure_now => '立即配置';

  @override
  String get common_clear_rating => '清除评分';

  @override
  String get common_no_media => '暂无媒体';

  @override
  String get common_show => '显示';

  @override
  String get common_hide => '隐藏';

  @override
  String get galleries_filter_saved => '筛选偏好已保存为默认';

  @override
  String get common_setup_required => '需要设置';

  @override
  String get common_update_available => '有可用更新';

  @override
  String get details_studio => '制片商详情';

  @override
  String get details_performer => '演员详情';

  @override
  String get details_tag => '标签详情';

  @override
  String get details_scene => '场景详情';

  @override
  String get details_gallery => '图库详情';

  @override
  String get details_image => '图片详情';

  @override
  String get studios_filter_title => '筛选制片商';

  @override
  String get studios_filter_saved => '筛选偏好已保存为默认';

  @override
  String get sort_name => '名称';

  @override
  String get sort_scene_count => '场景数量';

  @override
  String get sort_rating => '评分';

  @override
  String get sort_updated_at => '更新时间';

  @override
  String get sort_created_at => '创建时间';

  @override
  String get sort_random => '随机';

  @override
  String get sort_file_mod_time => '文件修改时间';

  @override
  String get sort_filesize => '文件大小';

  @override
  String get sort_o_count => 'O 计数器';

  @override
  String get sort_height => '身高';

  @override
  String get sort_birthdate => '出生日期';

  @override
  String get sort_tag_count => '标签数量';

  @override
  String get sort_play_count => '播放次数';

  @override
  String get sort_o_counter => 'O 计数';

  @override
  String get sort_zip_file_count => 'ZIP 文件数';

  @override
  String get sort_last_o_at => '上次 O 时间';

  @override
  String get sort_latest_scene => '最新场景';

  @override
  String get sort_career_start => '职业开始';

  @override
  String get sort_career_end => '职业结束';

  @override
  String get sort_weight => '体重';

  @override
  String get sort_measurements => '三围';

  @override
  String get sort_scenes_duration => '场景总时长';

  @override
  String get sort_scenes_size => '场景总大小';

  @override
  String get sort_images_count => '图片数量';

  @override
  String get sort_galleries_count => '图库数量';

  @override
  String get sort_child_count => '下级制片商数量';

  @override
  String get sort_performers_count => '演员数量';

  @override
  String get sort_groups_count => '分组数量';

  @override
  String get sort_marker_count => '标记数量';

  @override
  String get sort_studios_count => '制片商数量';

  @override
  String get sort_penis_length => '阴茎长度';

  @override
  String get sort_last_played_at => '上次播放时间';

  @override
  String get studios_sort_saved => '排序偏好已保存为默认';

  @override
  String get studios_no_random => '没有可用于随机导航的制片商';

  @override
  String get tags_filter_title => '筛选标签';

  @override
  String get tags_filter_saved => '筛选偏好已保存为默认';

  @override
  String get tags_sort_title => '排序标签';

  @override
  String get tags_sort_saved => '排序偏好已保存为默认';

  @override
  String get tags_no_random => '没有可用于随机导航的标签';

  @override
  String get scenes_no_random => '没有可用于随机导航的场景';

  @override
  String get performers_no_random => '没有可用于随机导航的演员';

  @override
  String get galleries_no_random => '没有可用于随机导航的图库';

  @override
  String common_error(String message) {
    return '错误：$message';
  }

  @override
  String get common_no_media_available => '无可用媒体';

  @override
  String common_id(Object id) {
    return 'ID：$id';
  }

  @override
  String get common_search_placeholder => '搜索...';

  @override
  String get common_pause => '暂停';

  @override
  String get common_play => '播放';

  @override
  String get common_refresh => '刷新';

  @override
  String get common_close => '关闭';

  @override
  String get common_save => '保存';

  @override
  String get common_unmute => '取消静音';

  @override
  String get common_mute => '静音';

  @override
  String get common_back => '返回';

  @override
  String get common_rate => '评分';

  @override
  String get common_previous => '上一个';

  @override
  String get common_next => '下一个';

  @override
  String get common_favorite => '收藏';

  @override
  String get common_unfavorite => '取消收藏';

  @override
  String get common_version => '版本';

  @override
  String get common_loading => '加载中';

  @override
  String get common_unavailable => '不可用';

  @override
  String get common_details => '详情';

  @override
  String get gallery_chapters_title => '章节';

  @override
  String gallery_chapter_image(int index) {
    return '图片 $index';
  }

  @override
  String get gallery_code_title => '代码';

  @override
  String get gallery_photographer_title => '摄影师';

  @override
  String get studio_hierarchy_title => '层级';

  @override
  String get studio_parent_title => '上级制片商';

  @override
  String get studio_children_title => '下级制片商';

  @override
  String get common_title => '标题';

  @override
  String get common_release_date => '发布日期';

  @override
  String get common_url => '链接';

  @override
  String get common_no_url => '无 URL';

  @override
  String get common_sort => '排序';

  @override
  String get common_filter => '筛选';

  @override
  String get common_search => '搜索';

  @override
  String get common_settings => '设置';

  @override
  String get common_reset_to_1x => '重置为 1x';

  @override
  String get common_skip_next => '跳过下一个';

  @override
  String get common_skip_previous => '跳过上一个';

  @override
  String get common_select_subtitle => '选择字幕';

  @override
  String get common_playback_speed => '播放速度';

  @override
  String get common_pip => '画中画';

  @override
  String get common_exit_pip => '退出画中画';

  @override
  String get common_toggle_fullscreen => '切换全屏';

  @override
  String get common_exit_fullscreen => '退出全屏';

  @override
  String get common_copy_logs => '复制日志';

  @override
  String get common_clear_logs => '清除日志';

  @override
  String get common_enable_autoscroll => '启用自动滚动';

  @override
  String get common_disable_autoscroll => '禁用自动滚动';

  @override
  String get request_timed_out => '请求超时，请重试。';

  @override
  String get request_network_failed => '无法连接到服务器，请检查地址和网络连接。';

  @override
  String get request_access_denied => '访问被拒绝，请检查服务器凭据和权限。';

  @override
  String get request_invalid_response => '服务器返回了意外的响应。';

  @override
  String get request_server_failed => '服务器无法完成请求。';

  @override
  String get request_error_check_log => '服务器错误。请查看调试日志。';

  @override
  String get request_failed => '无法完成请求。';

  @override
  String get common_retry => '重试';

  @override
  String get common_no_items => '未找到项目';

  @override
  String get common_none => '无';

  @override
  String get common_any => '任意';

  @override
  String get common_name => '名称';

  @override
  String get common_date => '日期';

  @override
  String get common_rating => '评分';

  @override
  String get common_image_count => '图片数量';

  @override
  String get common_filepath => '文件路径';

  @override
  String get common_random => '随机';

  @override
  String get common_no_media_found => '未找到媒体';

  @override
  String common_not_found(String item) {
    return '未找到 $item';
  }

  @override
  String get common_add_favorite => '添加收藏';

  @override
  String get common_remove_favorite => '取消收藏';

  @override
  String get details_group => '小组详情';

  @override
  String get details_synopsis => '剧情简介';

  @override
  String get details_media => '媒体';

  @override
  String get details_galleries => '图库';

  @override
  String get details_tags => '标签';

  @override
  String get details_links => '链接';

  @override
  String get details_appears_with => '合作演员';

  @override
  String get details_scene_scrape => '抓取元数据';

  @override
  String get details_show_more => '显示更多';

  @override
  String get common_more => '更多';

  @override
  String get details_show_less => '显示较少';

  @override
  String get details_more_from_studio => '更多来自该制片商';

  @override
  String get details_more_from_folder => '更多来自该文件夹';

  @override
  String get details_more_from_performers => '更多来自演员';

  @override
  String details_more_from_performer(String performer) {
    return '更多来自$performer';
  }

  @override
  String get details_o_count_incremented => 'O 计数已增加';

  @override
  String details_failed_update_rating(String error) {
    return '更新评分失败：$error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return '更新演员失败：$error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return '增加 O 计数失败：$error';
  }

  @override
  String get details_scene_add_performer => '添加演员';

  @override
  String get details_scene_add_tag => '添加标签';

  @override
  String get details_scene_add_url => '添加 URL';

  @override
  String get details_scene_remove_url => '移除 URL';

  @override
  String get groups_title => '小组';

  @override
  String get groups_unnamed => '未命名小组';

  @override
  String get groups_untitled => '无标题小组';

  @override
  String get studios_title => '制片商';

  @override
  String get studios_galleries_title => '制片商图库';

  @override
  String get studios_media_title => '制片商媒体';

  @override
  String get studios_sort_title => '制片商排序';

  @override
  String get galleries_title => '图库';

  @override
  String get galleries_sort_title => '图库排序';

  @override
  String get galleries_all_images => '所有图片';

  @override
  String get galleries_filter_title => '图库筛选';

  @override
  String get galleries_min_rating => '最低评分';

  @override
  String get galleries_image_count => '图片数量';

  @override
  String get galleries_organization => '整理';

  @override
  String get galleries_organized_only => '仅已整理';

  @override
  String get scenes_filter_title => '筛选场景';

  @override
  String get scenes_filter_saved => '筛选偏好已保存为默认设置';

  @override
  String get scenes_watched => '已看';

  @override
  String get scenes_unwatched => '未看';

  @override
  String get scenes_search_hint => '搜索场景...';

  @override
  String get scenes_sort_header => '排序场景';

  @override
  String get scenes_sort_duration => '时长';

  @override
  String get scenes_sort_bitrate => '比特率';

  @override
  String get scenes_sort_framerate => '帧率';

  @override
  String get scenes_sort_file_count => '文件数量';

  @override
  String get scenes_sort_filesize => '文件大小';

  @override
  String get scenes_sort_resolution => '分辨率';

  @override
  String get scenes_sort_last_played_at => '最后播放时间';

  @override
  String get scenes_sort_resume_time => '恢复时间';

  @override
  String get scenes_sort_play_duration => '播放时长';

  @override
  String get scenes_sort_interactive => '交互式';

  @override
  String get scenes_sort_interactive_speed => '交互速度';

  @override
  String get scenes_sort_perceptual_similarity => '感知相似度';

  @override
  String get scenes_sort_performer_age => '演员年龄';

  @override
  String get scenes_sort_studio => '制片商';

  @override
  String get scenes_sort_path => '路径';

  @override
  String get scenes_sort_file_mod_time => '文件修改时间';

  @override
  String get scenes_sort_tag_count => '标签数量';

  @override
  String get scenes_sort_performer_count => '演员数量';

  @override
  String get scenes_sort_o_counter => 'O计数器';

  @override
  String get scenes_sort_last_o_at => '上次 O 活动';

  @override
  String get scenes_sort_group_scene_number => '合集/电影场景编号';

  @override
  String get scenes_sort_code => '代码';

  @override
  String get scenes_sort_saved_default => '排序偏好已保存为默认';

  @override
  String get scenes_sort_tooltip => '排序选项';

  @override
  String get tags_search_hint => '搜索标签...';

  @override
  String get tags_sort_tooltip => '排序选项';

  @override
  String get tags_filter_tooltip => '筛选选项';

  @override
  String get performers_title => '演员';

  @override
  String get performers_sort_title => '演员排序';

  @override
  String get performers_filter_title => '演员筛选';

  @override
  String get performers_galleries_title => '所有演员图库';

  @override
  String get performers_media_title => '所有演员媒体';

  @override
  String get performers_gender => '性别';

  @override
  String get performers_gender_any => '任意';

  @override
  String get performers_gender_female => '女性';

  @override
  String get performers_gender_male => '男性';

  @override
  String get performers_gender_trans_female => '跨性别女性';

  @override
  String get performers_gender_trans_male => '跨性别男性';

  @override
  String get performers_gender_intersex => '双性人';

  @override
  String get performers_gender_non_binary => '非二元';

  @override
  String get performers_circumcised => '割礼';

  @override
  String get performers_circumcised_cut => '已割礼';

  @override
  String get performers_circumcised_uncut => '未割礼';

  @override
  String get performers_play_count => '播放次数';

  @override
  String get performers_field_disambiguation => '消歧义';

  @override
  String get performers_field_birthdate => '出生日期';

  @override
  String get performers_field_deathdate => '死亡日期';

  @override
  String get performers_field_height_cm => '身高（cm）';

  @override
  String get performers_field_weight_kg => '体重（kg）';

  @override
  String get performers_field_measurements => '三围';

  @override
  String get performers_field_fake_tits => '假胸';

  @override
  String get performers_field_penis_length => '阴茎长度';

  @override
  String get performers_field_ethnicity => '族裔';

  @override
  String get performers_field_country => '国家';

  @override
  String get performers_field_eye_color => '眼睛颜色';

  @override
  String get performers_field_hair_color => '头发颜色';

  @override
  String get performers_field_career_start => '职业开始';

  @override
  String get performers_field_career_end => '职业结束';

  @override
  String get performers_field_tattoos => '纹身';

  @override
  String get performers_field_piercings => '穿孔';

  @override
  String get performers_field_aliases => '别名';

  @override
  String get common_organized => '已整理';

  @override
  String get scenes_duplicated => '重复';

  @override
  String get random_studio => '随机制片商';

  @override
  String get random_gallery => '随机图库';

  @override
  String get random_tag => '随机标签';

  @override
  String get random_scene => '随机场景';

  @override
  String get random_performer => '随机演员';

  @override
  String get filter_modifier => '修饰符';

  @override
  String get filter_group_general => '常规';

  @override
  String get filter_group_performer => '演员';

  @override
  String get filter_group_library => '媒体库';

  @override
  String get filter_group_metadata => '元数据';

  @override
  String get filter_group_media_info => '媒体信息';

  @override
  String get filter_group_usage => '使用情况';

  @override
  String get filter_group_system => '系统';

  @override
  String get filter_group_physical => '物理';

  @override
  String get common_aliases => '别名';

  @override
  String get common_description => '描述';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => '忽略自动标签';

  @override
  String get tags_field_sort_name => '排序名称';

  @override
  String get tags_field_parent_tags => '父标签';

  @override
  String get tags_field_child_tags => '子标签';

  @override
  String get tags_field_parent_count => '父标签数量';

  @override
  String get tags_field_child_count => '子标签数量';

  @override
  String get groups_field_containing_groups => '所属组';

  @override
  String get groups_field_sub_groups => '子组';

  @override
  String get groups_field_containing_group_count => '所属组数量';

  @override
  String get groups_field_front_image => '正面图片';

  @override
  String get groups_field_back_image => '背面图片';

  @override
  String get filter_equals => '等于';

  @override
  String get filter_not_equals => '不等于';

  @override
  String get filter_greater_than => '大于';

  @override
  String get filter_less_than => '小于';

  @override
  String get filter_includes => '包括';

  @override
  String get filter_excludes => '不包括';

  @override
  String get filter_includes_all => '全部包括';

  @override
  String get filter_is_null => '为空';

  @override
  String get filter_not_null => '不为空';

  @override
  String get filter_matches_regex => '匹配正则表达式';

  @override
  String get filter_not_matches_regex => '不匹配正则表达式';

  @override
  String get filter_between => '介于两者之间';

  @override
  String get filter_not_between => '不在两者之间';

  @override
  String get filter_value_secondary => '第二个值';

  @override
  String get images_resolution_title => '分辨率';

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
  String get images_orientation_title => '方向';

  @override
  String get common_or => '或';

  @override
  String get scrape_from_url => '从 URL 抓取';

  @override
  String get scenes_phash_started => '开始生成 pHash';

  @override
  String scenes_phash_failed(Object error) {
    return '生成 pHash 失败：$error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return '更新制片商失败：$error';
  }

  @override
  String get settings_title => '设置';

  @override
  String get settings_customize => '自定义 StashFlow';

  @override
  String get settings_customize_subtitle => '集中调整播放、外观、布局和支持工具。';

  @override
  String get settings_core_section => '核心设置';

  @override
  String get settings_core_subtitle => '最常用的配置页面';

  @override
  String get settings_server => '服务器';

  @override
  String get settings_server_subtitle => '连接和 API 配置';

  @override
  String get settings_playback => '播放';

  @override
  String get settings_playback_subtitle => '播放器行为和交互';

  @override
  String get settings_keyboard => '键盘';

  @override
  String get settings_keyboard_subtitle => '可自定义的快捷键';

  @override
  String get settings_keyboard_title => '键盘快捷键';

  @override
  String get settings_keyboard_reset_defaults => '重置为默认值';

  @override
  String get settings_keyboard_not_bound => '未绑定';

  @override
  String get settings_keyboard_volume_up => '提高音量';

  @override
  String get settings_keyboard_volume_down => '降低音量';

  @override
  String get settings_keyboard_toggle_mute => '切换静音';

  @override
  String get settings_keyboard_toggle_fullscreen => '切换全屏';

  @override
  String get settings_keyboard_next_scene => '下一个场景';

  @override
  String get settings_keyboard_prev_scene => '上一个场景';

  @override
  String get settings_keyboard_increase_speed => '提高播放速度';

  @override
  String get settings_keyboard_decrease_speed => '降低播放速度';

  @override
  String get settings_keyboard_reset_speed => '重置播放速度';

  @override
  String get settings_keyboard_close_player => '关闭播放器';

  @override
  String get settings_keyboard_next_image => '下一张图片';

  @override
  String get settings_keyboard_prev_image => '上一张图片';

  @override
  String get settings_keyboard_go_back => '返回';

  @override
  String get settings_keyboard_play_pause_desc => '在播放和暂停视频之间切换';

  @override
  String get settings_keyboard_seek_forward_5_desc => '快进 5 秒';

  @override
  String get settings_keyboard_seek_backward_5_desc => '快退 5 秒';

  @override
  String get settings_keyboard_seek_forward_10_desc => '快进 10 秒';

  @override
  String get settings_keyboard_seek_backward_10_desc => '快退 10 秒';

  @override
  String get settings_keyboard_global_section => '全局导航';

  @override
  String get settings_keyboard_video_section => '视频播放器';

  @override
  String get settings_keyboard_image_section => '图片查看器';

  @override
  String get settings_keyboard_next_tab => '下一个标签页';

  @override
  String get settings_keyboard_previous_tab => '上一个标签页';

  @override
  String settings_keyboard_tab_number(int number) {
    return '标签页 $number';
  }

  @override
  String get settings_keyboard_first_image => '第一张图片';

  @override
  String get settings_keyboard_last_image => '最后一张图片';

  @override
  String get settings_keyboard_close_image => '关闭图片查看器';

  @override
  String get settings_keyboard_unbind => '取消绑定快捷键';

  @override
  String get settings_keyboard_reset_confirm_title => '重置键盘快捷键？';

  @override
  String get settings_keyboard_reset_confirm_body => '所有自定义键盘快捷键都将替换为默认值。';

  @override
  String get settings_keyboard_reserved => '此快捷键已被浏览器或操作系统保留。';

  @override
  String get settings_keyboard_tab_reserved => 'Tab 键保留用于键盘焦点导航。';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return '快捷键从 $action 移出。';
  }

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_appearance_subtitle => '主题和颜色';

  @override
  String get settings_interface => '界面';

  @override
  String get settings_interface_subtitle => '导航和布局默认值';

  @override
  String get settings_support => '支持';

  @override
  String get settings_support_subtitle => '诊断与关于';

  @override
  String get settings_develop => '开发';

  @override
  String get settings_develop_subtitle => '高级工具和覆盖';

  @override
  String get settings_appearance_title => '外观设置';

  @override
  String get settings_appearance_theme_mode => '主题模式';

  @override
  String get settings_appearance_theme_mode_subtitle => '选择应用如何跟随亮度变化';

  @override
  String get settings_appearance_theme_system => '系统默认';

  @override
  String get settings_appearance_theme_light => '浅色';

  @override
  String get settings_appearance_theme_dark => '深色';

  @override
  String get settings_appearance_primary_color => '主色调';

  @override
  String get settings_appearance_primary_color_subtitle =>
      '为 Material 3 调色板选择种子颜色';

  @override
  String get settings_appearance_advanced_theming => '高级主题';

  @override
  String get settings_appearance_advanced_theming_subtitle => '针对特定屏幕类型的优化';

  @override
  String get settings_appearance_true_black => '纯黑 (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      '在深色模式下使用纯黑背景以节省 OLED 屏幕电量';

  @override
  String get settings_appearance_custom_hex => '自定义 Hex 颜色';

  @override
  String get settings_appearance_color_hue => '色相';

  @override
  String get settings_appearance_color_saturation => '饱和度';

  @override
  String get settings_appearance_color_brightness => '亮度';

  @override
  String get settings_appearance_custom_hex_helper =>
      '输入 6 位 RGB 或 8 位 ARGB 十六进制颜色代码';

  @override
  String get settings_appearance_font_family => '字体';

  @override
  String get settings_appearance_font_family_subtitle => '选择应用字体';

  @override
  String get settings_appearance_font_system => '系统默认';

  @override
  String get settings_appearance_font_serif => '衬线字体';

  @override
  String get settings_appearance_font_monospace => '等宽字体';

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
  String get settings_appearance_font_size => '全局字体大小';

  @override
  String get settings_appearance_font_size_subtitle => '按比例缩放版式和间距';

  @override
  String get settings_interface_title => '界面设置';

  @override
  String get settings_interface_language => '语言';

  @override
  String get settings_interface_language_subtitle => '覆盖默认系统语言';

  @override
  String get settings_interface_app_language => '应用语言';

  @override
  String get settings_interface_navigation => '导航';

  @override
  String get settings_interface_navigation_subtitle => '全局导航快捷方式的可见性';

  @override
  String get settings_interface_show_random => '显示随机导航按钮';

  @override
  String get settings_interface_show_random_subtitle => '在列表和详情页启用或禁用悬浮随机按钮';

  @override
  String get settings_interface_auto_hide_app_bar => '滚动时隐藏顶部应用栏';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      '向下滚动时隐藏，向上滚动时重新显示。';

  @override
  String get settings_interface_show_scene_metadata_section => '显示场景元数据区块';

  @override
  String get settings_interface_hide_scene_metadata => '默认隐藏场景元数据';

  @override
  String get settings_interface_show_scene_progress => '显示场景播放进度';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      '在场景缩略图下方显示已保存的播放位置。';

  @override
  String get scene_playback_progress => '播放进度';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      '点击“显示元数据”后才显示场景技术元数据。';

  @override
  String get settings_interface_random_scene_filter => '随机场景遵循当前筛选条件';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      '启用后，随机场景导航会使用当前场景筛选条件。';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      '重力控制的方向（主页面）';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      '允许主页面使用设备传感器旋转。全屏视频播放将使用其自己的方向设置。';

  @override
  String get settings_interface_show_edit => '显示编辑按钮';

  @override
  String get settings_interface_show_edit_subtitle => '在场景详情页启用或禁用编辑按钮';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      '在迷你播放器中使用实际场景视频';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      '播放时显示实时场景视频画面，而不是场景截图。';

  @override
  String get details_show_metadata => '显示元数据';

  @override
  String get settings_interface_entity_image_filtering => '实体图像筛选';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      '选择实体图像页面是匹配图像元数据还是关联图库。';

  @override
  String get settings_interface_entity_image_filtering_direct => '直接实体';

  @override
  String get settings_interface_entity_image_filtering_galleries => '关联图库';

  @override
  String get settings_interface_customize_tabs => '自定义标签页';

  @override
  String get settings_interface_customize_tabs_subtitle => '重新排序或隐藏导航菜单项';

  @override
  String get settings_interface_detail_strips => '排列详情页';

  @override
  String get settings_interface_detail_strips_subtitle => '调整各详情页中横向栏目的顺序';

  @override
  String get settings_interface_scenes_layout => '场景布局';

  @override
  String get settings_interface_scenes_layout_subtitle => '场景的默认浏览模式';

  @override
  String get settings_interface_galleries_layout => '图库布局';

  @override
  String get settings_interface_galleries_layout_subtitle => '图库的默认浏览模式';

  @override
  String get settings_interface_max_performer_avatars => '最多显示的演员头像';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      '场景卡上显示的演员头像的最大数量。';

  @override
  String get settings_interface_show_performer_avatars => '显示演员头像';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      '在所有平台的场景卡上显示演员图标。';

  @override
  String get settings_interface_performer_avatar_size => '演员头像大小';

  @override
  String get settings_interface_layout_default => '默认布局';

  @override
  String get settings_interface_layout_default_desc => '选择页面的默认布局';

  @override
  String get settings_interface_layout_grid => '网格';

  @override
  String get settings_interface_layout_tiktok => '无限滚动';

  @override
  String get settings_interface_scene_details_layout => '场景详情布局';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      '宽度足够显示两栏时场景页面的布局。播放器中的影院模式按钮也会更改此设置。';

  @override
  String get settings_interface_scene_details_two_columns => '双栏';

  @override
  String get scene_view_mode_prompt_title => '选择场景浏览方式';

  @override
  String get scene_view_mode_prompt_grid_desc => '以两列网格显示场景。';

  @override
  String get scene_view_mode_prompt_feed_desc => '在无限滑动的信息流中逐个浏览场景。';

  @override
  String get scene_view_mode_prompt_settings_hint => '之后可在 设置 › 界面设置 中更改。';

  @override
  String get onboarding_got_it => '知道了';

  @override
  String get onboarding_gallery_images_title => '浏览图片';

  @override
  String get onboarding_gallery_images_button =>
      '使用图库底部操作栏中的图片按钮，即可在一个列表中查看所有图片。';

  @override
  String get onboarding_gallery_images_button_tv =>
      '选择图库顶部工具栏中的图片按钮，即可在一个列表中查看所有图片。';

  @override
  String get onboarding_gallery_images_details =>
      '演员、工作室和标签页面也会显示一行其图片。选择“查看全部”查看其余图片。';

  @override
  String get onboarding_gallery_images_tabs =>
      '更喜欢图片而不是图库？可在 设置 › 界面 › 自定义标签页 中显示图片标签页。';

  @override
  String get onboarding_grid_title => '浏览场景';

  @override
  String get onboarding_grid_long_press => '长按场景卡片可查看详情和操作。';

  @override
  String get onboarding_feed_title => '使用信息流';

  @override
  String get onboarding_feed_long_press => '长按视频可快进，按住并上滑可进一步加速。';

  @override
  String get onboarding_feed_title_tap => '点击标题可隐藏控件，点击视频可重新显示。';

  @override
  String get onboarding_feed_chevron => '点击向上箭头可显示更多操作。';

  @override
  String get onboarding_details_title => '观看场景';

  @override
  String get onboarding_details_swipe_title => '在标题上左右滑动可切换到上一个或下一个场景。';

  @override
  String get onboarding_image_title => '选择滑动方向';

  @override
  String get settings_develop_reset_onboarding => '重置首次使用提示';

  @override
  String get settings_develop_reset_onboarding_subtitle => '重新显示一次性提示和选项。';

  @override
  String get settings_develop_reset_onboarding_done => '首次使用提示将再次显示。';

  @override
  String get settings_interface_grid_columns => '网格列数';

  @override
  String get settings_interface_image_viewer => '图片查看器';

  @override
  String get settings_interface_image_viewer_subtitle => '配置全屏图片浏览行为';

  @override
  String get settings_interface_swipe_direction => '全屏滑动方向';

  @override
  String get settings_interface_swipe_direction_desc => '选择全屏模式下图片的切换方式';

  @override
  String get settings_interface_swipe_vertical => '垂直';

  @override
  String get settings_interface_swipe_horizontal => '水平';

  @override
  String get settings_interface_waterfall_columns => '瀑布流网格列数';

  @override
  String get settings_interface_performer_layouts_subtitle => '演员的媒体和图库默认设置';

  @override
  String get settings_interface_studio_layouts_subtitle => '制片商的媒体和图库默认设置';

  @override
  String get settings_interface_tag_layouts_subtitle => '标签的媒体和图库默认设置';

  @override
  String get settings_server_title => '服务器设置';

  @override
  String get settings_server_status => '连接状态';

  @override
  String get settings_server_status_subtitle => '与配置服务器的实时连接状态';

  @override
  String get settings_server_details => '服务器详情';

  @override
  String get settings_server_details_subtitle => '配置端点和身份验证方式';

  @override
  String get settings_server_url => 'Stash 地址';

  @override
  String get settings_server_url_helper =>
      '输入 Stash 服务器的 URL。如果配置了自定义路径，请在此处包含它。';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => '登录失败';

  @override
  String get settings_server_auth_method => '身份验证方式';

  @override
  String get settings_server_allow_self_signed => '允许自签名 HTTPS 证书';

  @override
  String get settings_server_auth_apikey => 'API 密钥';

  @override
  String get settings_server_auth_password => '用户名和密码';

  @override
  String get settings_server_auth_password_desc => '推荐：使用您的 Stash 用户名/密码会话。';

  @override
  String get settings_server_auth_apikey_desc => '使用 API 密钥进行静态令牌身份验证。';

  @override
  String get settings_server_username => '用户名';

  @override
  String get settings_server_password => '密码';

  @override
  String get settings_server_login_test => '登录并测试';

  @override
  String get settings_server_test => '测试连接';

  @override
  String get settings_server_logout => '退出登录';

  @override
  String get settings_server_clear => '清除设置';

  @override
  String settings_server_connected(String version) {
    return '已连接 (Stash $version)';
  }

  @override
  String get settings_server_checking => '正在检查连接...';

  @override
  String settings_server_failed(String error) {
    return '失败：$error';
  }

  @override
  String get settings_server_invalid_url => '无效的服务器 URL';

  @override
  String get settings_server_resolve_error => '无法解析服务器 URL。请检查主机、端口和凭据。';

  @override
  String get settings_server_logout_confirm => '已退出登录并清除 Cookie。';

  @override
  String get settings_server_profile_add => '添加配置文件';

  @override
  String get settings_server_profile_edit => '编辑配置文件';

  @override
  String get settings_server_profile_name => '配置文件名称';

  @override
  String get settings_server_profile_delete => '删除配置文件';

  @override
  String get settings_server_profile_delete_confirm => '您确定要删除此配置文件吗？此操作无法撤销。';

  @override
  String get settings_server_profile_active => '激活';

  @override
  String get settings_server_timeout => '请求超时';

  @override
  String get settings_server_timeout_subtitle =>
      '等待服务器响应的时间。如果服务器较慢导致页面无法加载，请调高此值。';

  @override
  String get settings_server_redirect_check => '检查视频重定向';

  @override
  String get settings_server_redirect_check_subtitle =>
      '打开视频前，检查其地址是否会跳转到其他网站，避免将您的登录凭据发送到那里。关闭后视频启动更快，但请仅在信任服务器的跳转目标时关闭。';

  @override
  String get settings_server_profile_empty => '未配置服务器配置文件';

  @override
  String get settings_server_profiles => '服务器配置文件';

  @override
  String get settings_server_profiles_subtitle => '管理多个 Stash 服务器连接';

  @override
  String get settings_server_auth_status_logging_in => '身份验证状态：正在登录...';

  @override
  String get settings_server_auth_status_logged_in => '身份验证状态：已登录';

  @override
  String get settings_server_auth_status_logged_out => '身份验证状态：已登出';

  @override
  String get settings_playback_title => '播放设置';

  @override
  String get settings_playback_behavior => '播放行为';

  @override
  String get settings_playback_behavior_subtitle => '默认播放和后台处理';

  @override
  String get settings_playback_feed_random => '从随机位置开始播放Feed';

  @override
  String get settings_playback_feed_random_subtitle =>
      '在Feed模式下播放场景时，从视频长度的0%到90%之间的随机位置开始播放';

  @override
  String get settings_playback_resume_position => '从上次播放位置恢复';

  @override
  String get settings_playback_resume_position_subtitle =>
      '打开视频时，自动从上次中断的地方继续播放';

  @override
  String get settings_playback_controls_auto_hide => '播放器控件自动隐藏延迟';

  @override
  String get settings_playback_controls_auto_hide_subtitle => '视频播放时控件保持可见的时长。';

  @override
  String get settings_playback_timeout => '视频流超时';

  @override
  String get settings_playback_timeout_subtitle =>
      '等待服务器发送视频数据的时间。如果服务器较慢导致视频无法开始播放，请调高此值。从下一个打开的视频起生效。';

  @override
  String get settings_playback_swipe_seek => '滑动跳转灵敏度';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      '在视频上滑动或拖动时跳转的距离。数值越大，跳转越远。';

  @override
  String get settings_playback_end_behavior => '播放结束时的行为';

  @override
  String get settings_playback_end_behavior_subtitle => '当前视频播放结束时的操作';

  @override
  String get settings_playback_end_behavior_stop => '停止';

  @override
  String get settings_playback_end_behavior_loop => '循环播放当前场景';

  @override
  String get settings_playback_end_behavior_next => '播放下一个场景';

  @override
  String get settings_playback_autoplay => '自动播放下一个场景';

  @override
  String get settings_playback_autoplay_subtitle => '当前播放结束时自动播放下一个场景';

  @override
  String get settings_playback_background => '后台播放';

  @override
  String get settings_playback_background_subtitle => '应用在后台时继续播放视频音频';

  @override
  String get settings_playback_audio_focus => '其他应用播放媒体时暂停';

  @override
  String get settings_playback_audio_focus_subtitle =>
      '当其他应用获取音频焦点时暂停 StashFlow。关闭后允许同时播放。';

  @override
  String get settings_playback_system_controls => '系统媒体控件';

  @override
  String get settings_playback_system_controls_subtitle =>
      '在通知栏和锁屏显示播放控件，并响应耳机按键。关闭后 Android 可能会停止后台播放。';

  @override
  String get settings_playback_auto_pip => '离开时画中画';

  @override
  String get settings_playback_auto_pip_subtitle =>
      '播放场景时离开 StashFlow，会在画中画窗口中继续观看。返回后恢复到之前所在的页面。';

  @override
  String get settings_playback_subtitles => '字幕设置';

  @override
  String get settings_playback_subtitles_subtitle => '自动加载和外观';

  @override
  String get settings_playback_subtitle_lang => '默认字幕语言';

  @override
  String get player_stream_resolution => '分辨率';

  @override
  String get player_stream_original => '原画';

  @override
  String get player_stream_source => '串流来源';

  @override
  String get player_stream_direct => '直连';

  @override
  String get settings_playback_stream_source => '默认串流来源';

  @override
  String get settings_playback_stream_source_subtitle => '开始播放时使用；不可用时回退到直连';

  @override
  String get settings_playback_stream_resolution => '默认分辨率';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      '用于转码来源；不可用时使用较低的分辨率';

  @override
  String get settings_playback_subtitle_lang_subtitle => '如果可用则自动加载';

  @override
  String get settings_playback_subtitle_size => '字幕字体大小';

  @override
  String get settings_playback_subtitle_pos => '字幕垂直位置';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '距离底部 $percent%';
  }

  @override
  String get settings_playback_subtitle_align => '字幕文本对齐';

  @override
  String get settings_playback_subtitle_align_subtitle => '多行字幕的对齐方式';

  @override
  String get settings_playback_seek_double_tap => '双击左/右侧快进/快退 10 秒';

  @override
  String get settings_playback_seek_drag => '拖动时间轴进行快进/快退';

  @override
  String get settings_playback_gravity_orientation => '重力控制的方向';

  @override
  String get settings_playback_open_fullscreen => '以全屏模式打开场景';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      '以全屏模式打开所选和随机场景。上一个和下一个场景会保持当前视图。';

  @override
  String get settings_playback_controls_layout => '播放器控件';

  @override
  String get settings_playback_controls_layout_subtitle =>
      '选择显示哪些播放器按钮、它们的顺序和位置';

  @override
  String get settings_playback_controls_inline => '内嵌';

  @override
  String get settings_playback_controls_fullscreen => '全屏';

  @override
  String get settings_playback_controls_bottom => '底部栏';

  @override
  String get settings_playback_controls_top_right => '右上角';

  @override
  String get player_control_playlist => '播放列表';

  @override
  String get player_control_theater => '影院模式';

  @override
  String get scene_details_pull_fullscreen => '下拉进入全屏';

  @override
  String get scene_details_release_fullscreen => '松开进入全屏';

  @override
  String get player_control_volume => '音量';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      '允许使用设备传感器在匹配的方向之间旋转（例如：左右翻转横向）。';

  @override
  String get settings_playback_subtitle_lang_none_disabled => '无（禁用）';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one => '自动（仅有一个时）';

  @override
  String get settings_playback_subtitle_lang_english => '英语';

  @override
  String get settings_playback_subtitle_lang_chinese => '中文';

  @override
  String get settings_playback_subtitle_lang_german => '德语';

  @override
  String get settings_playback_subtitle_lang_french => '法语';

  @override
  String get settings_playback_subtitle_lang_spanish => '西班牙语';

  @override
  String get settings_playback_subtitle_lang_italian => '意大利语';

  @override
  String get settings_playback_subtitle_lang_japanese => '日语';

  @override
  String get settings_playback_subtitle_lang_korean => '韩语';

  @override
  String get settings_playback_subtitle_align_left => '左对齐';

  @override
  String get settings_playback_subtitle_align_center => '居中';

  @override
  String get settings_playback_subtitle_align_right => '右对齐';

  @override
  String get settings_support_title => '支持';

  @override
  String get settings_support_diagnostics => '诊断和项目信息';

  @override
  String get settings_support_diagnostics_subtitle => '在需要帮助时打开运行日志或跳转到存储库。';

  @override
  String get settings_support_update_available => '有可用更新';

  @override
  String get settings_support_update_available_subtitle => 'GitHub 上有新版本可用';

  @override
  String settings_support_update_to(String version) {
    return '更新至 $version';
  }

  @override
  String get settings_support_update_to_subtitle => '新功能和改进正等着您。';

  @override
  String get settings_support_update_channel => '更新通道';

  @override
  String get settings_support_update_channel_subtitle => '内置版本检查所跟随的发布版本';

  @override
  String get settings_support_update_channel_stable => '稳定版';

  @override
  String get settings_support_update_channel_nightly => '每夜版';

  @override
  String get settings_develop_force_update_dialog => '启动时始终显示更新对话框';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      '即使已是最新版本，每次启动时也显示更新对话框';

  @override
  String get settings_support_about => '关于';

  @override
  String get settings_support_about_subtitle => '项目和源代码信息';

  @override
  String get settings_support_version => '版本';

  @override
  String get settings_support_version_loading => '正在加载版本信息...';

  @override
  String get settings_support_version_unavailable => '版本信息不可用';

  @override
  String get settings_support_github => 'GitHub 存储库';

  @override
  String get settings_support_github_subtitle => '查看源代码并报告问题';

  @override
  String get settings_support_github_error => '无法打开 GitHub 链接';

  @override
  String get settings_support_issues => '报告问题';

  @override
  String get settings_support_issues_subtitle => '通过报告错误帮助改进 StashFlow';

  @override
  String get settings_develop_title => '开发';

  @override
  String get settings_develop_enable_logging => '启用调试日志';

  @override
  String get settings_develop_enable_logging_subtitle => '记录应用日志以供排查问题';

  @override
  String get settings_develop_save_error_logs => '服务器出错时自动保存日志';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      '将错误发生前的日志保存到安全存储，仅保留最新的 20 份。需要启用调试日志。';

  @override
  String get settings_develop_clear_error_logs => '清除已保存的服务器错误日志';

  @override
  String get settings_develop_clear_error_logs_subtitle => '从安全存储中删除所有已保存的日志。';

  @override
  String get settings_develop_clear_error_logs_done => '已清除保存的日志。';

  @override
  String get settings_develop_clear_error_logs_failed => '无法清除已保存的日志。';

  @override
  String get settings_develop_error_log_lines => '保存错误前的行数';

  @override
  String get settings_develop_saved_error_logs => '已保存的服务器错误日志';

  @override
  String get settings_develop_no_saved_error_logs => '没有已保存的服务器错误日志。';

  @override
  String get settings_develop_saved_error_logs_failed => '无法读取已保存的日志。';

  @override
  String get settings_develop_diagnostics => '诊断工具';

  @override
  String get settings_develop_diagnostics_subtitle => '故障排除和性能';

  @override
  String get settings_develop_video_debug => '显示视频调试信息';

  @override
  String get settings_develop_video_debug_subtitle => '在视频播放器上以叠加层形式显示技术播放详情。';

  @override
  String get settings_develop_log_viewer => '调试日志查看器';

  @override
  String get settings_develop_log_viewer_subtitle => '打开应用内日志的实时视图。';

  @override
  String get settings_develop_logs_copied => '日志已复制到剪贴板';

  @override
  String get settings_develop_no_logs => '尚无日志。与应用交互以捕获日志。';

  @override
  String get settings_server_auth_basic => '基础认证';

  @override
  String get settings_server_auth_bearer => 'Bearer 令牌';

  @override
  String get settings_server_auth_basic_desc =>
      '发送 \'Authorization: Basic <base64(user:pass)>\' 请求头。';

  @override
  String get settings_server_auth_bearer_desc =>
      '发送 \'Authorization: Bearer <token>\' 请求头。';

  @override
  String get common_edit => '编辑';

  @override
  String get common_resolution => '分辨率';

  @override
  String get common_orientation => '方向';

  @override
  String get common_landscape => '横向';

  @override
  String get common_portrait => '纵向';

  @override
  String get common_square => '正方形';

  @override
  String get performers_filter_saved => '筛选首选项已保存为默认值';

  @override
  String get images_title => '图片';

  @override
  String get images_filter_title => '筛选图片';

  @override
  String get images_filter_saved => '筛选偏好已保存为默认设置';

  @override
  String get images_sort_title => '对图片排序';

  @override
  String get images_sort_saved => '排序首选项已保存为默认值';

  @override
  String get image_rating_updated => '图片评分已更新。';

  @override
  String get gallery_rating_updated => '图库评分已更新。';

  @override
  String get common_image => '图片';

  @override
  String get common_gallery => '图库';

  @override
  String get images_gallery_rating_unavailable => '图库评分仅在浏览图库时可用。';

  @override
  String images_rating(String rating) {
    return '评分：$rating / 5';
  }

  @override
  String get images_filtered_by_gallery => '按图库筛选';

  @override
  String get images_slideshow_need_two => '幻灯片放映至少需要 2 张图片。';

  @override
  String get images_slideshow_start_title => '开始幻灯片放映';

  @override
  String images_slideshow_interval(num seconds) {
    return '间隔：${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return '过渡：${ms}ms';
  }

  @override
  String get common_forward => '前进';

  @override
  String get common_backward => '后退';

  @override
  String get images_slideshow_loop_title => '循环幻灯片放映';

  @override
  String get common_cancel => '取消';

  @override
  String get common_start => '开始';

  @override
  String get common_done => '完成';

  @override
  String get settings_keybind_assign_shortcut => '分配快捷键';

  @override
  String get settings_keybind_press_any => '按任意键组合...';

  @override
  String get scenes_select_tags => '选择标签';

  @override
  String get scenes_no_scrapers => '没有可用的抓取器';

  @override
  String get scenes_select_scraper => '选择抓取器';

  @override
  String get scenes_no_results_found => '未找到结果';

  @override
  String get scenes_select_result => '选择结果';

  @override
  String scenes_scrape_failed(String error) {
    return '抓取失败：$error';
  }

  @override
  String get scenes_updated_successfully => '场景更新成功';

  @override
  String scenes_update_failed(String error) {
    return '场景更新失败：$error';
  }

  @override
  String get scenes_edit_title => '编辑场景';

  @override
  String get scenes_field_studio => '制片商';

  @override
  String get scenes_field_tags => '标签';

  @override
  String get scenes_field_urls => '链接';

  @override
  String get scenes_edit_performer => '编辑演员';

  @override
  String get scenes_edit_studio => '编辑制片商';

  @override
  String get common_no_title => '无标题';

  @override
  String get scenes_select_studio => '选择制片商';

  @override
  String get scenes_select_performers => '选择演员';

  @override
  String get scenes_unmatched_scraped_tags => '未匹配的抓取标签';

  @override
  String get scenes_unmatched_scraped_performers => '未匹配的抓取演员';

  @override
  String get scenes_no_matching_performer_found => '在库中未找到匹配的演员';

  @override
  String get common_unknown => '未知';

  @override
  String scenes_studio_id_prefix(String id) {
    return '制片商 ID：$id';
  }

  @override
  String get tags_search_placeholder => '搜索标签...';

  @override
  String get scenes_duration_short => '< 5分钟';

  @override
  String get scenes_duration_medium => '5-20分钟';

  @override
  String get scenes_duration_long => '> 20分钟';

  @override
  String get details_scene_fingerprint_query => '场景指纹查询';

  @override
  String get scenes_available_scrapers => '可用抓取器';

  @override
  String get scrape_results_existing => '已存在';

  @override
  String get scrape_results_scraped => '已抓取';

  @override
  String get stats_refresh_statistics => '刷新统计数据';

  @override
  String get stats_library_stats => '图书馆统计';

  @override
  String get stats_stash_glance => '您的藏品一目了然';

  @override
  String get stats_content => '内容';

  @override
  String get stats_organization => '组织';

  @override
  String get stats_activity => '活动';

  @override
  String get stats_scenes => '场景';

  @override
  String get stats_galleries => '图库';

  @override
  String get stats_performers => '演员';

  @override
  String get stats_studios => '制片商';

  @override
  String get stats_groups => '团体';

  @override
  String get stats_tags => '标签';

  @override
  String get stats_total_plays => '总播放次数';

  @override
  String stats_unique_items(int count) {
    return '$count 个唯一项目';
  }

  @override
  String get stats_total_o_count => '总 O 计数';

  @override
  String get cast_airplay_pairing => '隔空播放配对';

  @override
  String get cast_enter_pin => '输入电视上显示的 4 位 PIN 码';

  @override
  String get cast_pair => '配对';

  @override
  String cast_connecting_to(String deviceName) {
    return '正在连接到 $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return '正在投放到 $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return '配对失败：$error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return '投放失败：$error';
  }

  @override
  String get cast_searching => '正在搜索设备...';

  @override
  String get cast_cast_to_device => '投射到设备';

  @override
  String get settings_storage_images => '图片';

  @override
  String get settings_storage_videos => '视频';

  @override
  String get settings_storage_database => '数据库';

  @override
  String get settings_storage_clearing_image => '正在清除图像缓存...';

  @override
  String get settings_storage_clearing_video => '清除视频缓存...';

  @override
  String get settings_storage_clearing_database => '清除数据库缓存...';

  @override
  String get settings_storage_cleared_image => '图像缓存已清除';

  @override
  String get settings_storage_cleared_video => '视频缓存已清除';

  @override
  String get settings_storage_cleared_database => '数据库缓存已清除';

  @override
  String get settings_storage_clear => '清除';

  @override
  String get settings_storage_error_loading => '加载尺寸时出错';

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
  String get settings_storage_unlimited => '无限';

  @override
  String get settings_storage_limits => '限制';

  @override
  String get settings_storage_limits_subtitle => '设置最大缓存大小';

  @override
  String get settings_storage_max_image_cache => '最大图像缓存 (MB)';

  @override
  String get settings_storage_max_video_cache => '最大视频缓存 (MB)';

  @override
  String get settings_storage => '存储与缓存';

  @override
  String get settings_storage_usage => '存储占用';

  @override
  String get settings_storage_usage_subtitle => '当前缓存占用空间';

  @override
  String get settings_storage_subtitle => '管理本地缓存和存储限制';

  @override
  String get performers_field_name => '姓名';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => '详情';

  @override
  String get performers_field_birth_year => '出生年份';

  @override
  String get performers_field_age => '年龄';

  @override
  String get performers_field_death_year => '去世年份';

  @override
  String get performers_field_scene_count => '场景数';

  @override
  String get performers_field_image_count => '图片数';

  @override
  String get performers_field_gallery_count => '图库数';

  @override
  String get performers_field_play_count => '播放次数';

  @override
  String get performers_field_o_counter => 'O-计数器';

  @override
  String get performers_field_tag_count => '标签数';

  @override
  String get performers_field_created_at => '创建于';

  @override
  String get performers_field_updated_at => '更新于';

  @override
  String get galleries_field_title => '标题';

  @override
  String get galleries_field_details => '详情';

  @override
  String get galleries_field_date => '日期';

  @override
  String get galleries_field_performer_age => '演员年龄';

  @override
  String get galleries_field_performer_count => '演员人数';

  @override
  String get galleries_field_tag_count => '标签数';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => '路径';

  @override
  String get galleries_field_checksum => '校验和';

  @override
  String get galleries_field_image_count => '图片数';

  @override
  String get galleries_field_file_count => '文件数';

  @override
  String get galleries_field_created_at => '创建于';

  @override
  String get galleries_field_updated_at => '更新于';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => '标题';

  @override
  String get images_field_details => '详情';

  @override
  String get images_field_path => '路径';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => '文件数';

  @override
  String get images_field_o_counter => 'O-计数器';

  @override
  String get studios_field_name => '名称';

  @override
  String get studios_field_details => '详情';

  @override
  String get studios_field_aliases => '别名';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => '标签数';

  @override
  String get studios_field_scene_count => '场景数';

  @override
  String get studios_field_image_count => '图片数';

  @override
  String get studios_field_gallery_count => '图库数';

  @override
  String get studios_field_sub_studio_count => '下级制片商数量';

  @override
  String get studios_field_created_at => '创建于';

  @override
  String get studios_field_updated_at => '更新于';

  @override
  String get scenes_field_performer_age => '演员年龄';

  @override
  String get scenes_field_performer_count => '演员人数';

  @override
  String get scenes_field_tag_count => '标签数';

  @override
  String get scenes_field_code => '代码';

  @override
  String get scenes_field_details => '详情';

  @override
  String get scenes_field_director => '导演';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => '日期';

  @override
  String get scenes_field_path => '路径';

  @override
  String get scenes_field_captions => '字幕';

  @override
  String get scenes_field_duration => '时长（秒）';

  @override
  String get scenes_field_bitrate => '比特率';

  @override
  String get scenes_field_video_codec => '视频编码';

  @override
  String get scenes_field_audio_codec => '音频编码';

  @override
  String get scenes_field_framerate => '帧率';

  @override
  String get scenes_field_file_count => '文件数';

  @override
  String get scenes_field_play_count => '播放次数';

  @override
  String get scenes_field_play_duration => '播放时长';

  @override
  String get scenes_field_o_counter => 'O-计数器';

  @override
  String get scenes_field_last_played_at => '最后播放于';

  @override
  String get scenes_field_resume_time => '恢复时间';

  @override
  String get scenes_field_interactive_speed => '交互速度';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID 数量';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => '校验和';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => '创建于';

  @override
  String get scenes_field_updated_at => '更新于';

  @override
  String get cast_stopped_resuming_locally => '投放已停止，在本地恢复播放';

  @override
  String get cast_stop_casting => '停止投放';

  @override
  String get cast_cast => '投放';

  @override
  String get common_add => '添加';

  @override
  String get common_remove => '移除';

  @override
  String get common_clear => '清除';

  @override
  String get common_download => '下载';

  @override
  String get common_star => '收藏';

  @override
  String get settings_interface_card_title_font_size => '卡片标题字体大小';

  @override
  String get common_hint_date => 'YYYY-MM-DD';

  @override
  String get common_hint_url => 'https://...';

  @override
  String get common_hint_hex => 'FF0F766E';

  @override
  String common_px(int value) {
    return '$value 像素';
  }

  @override
  String common_pt(int value) {
    return '$value 点';
  }

  @override
  String common_percent(int value) {
    return '$value%';
  }

  @override
  String get saving_video => '正在保存到相册...';

  @override
  String get saved_to_album => '已保存到 StashFlow 相册';

  @override
  String gallery_error(String message) {
    return '相册错误：$message';
  }

  @override
  String failed_to_save(String error) {
    return '保存失败：$error';
  }

  @override
  String get saving_image => '正在保存图片...';

  @override
  String common_select(String label) {
    return '选择 $label';
  }

  @override
  String common_saved_to(String path) {
    return '已保存到 $path';
  }

  @override
  String get recent_searches => '最近搜索';

  @override
  String get initializing_player => '正在初始化播放器...';

  @override
  String get sort_scenes => '排序场景';

  @override
  String get failed_to_load_tap_to_retry => '加载失败。点击重试。';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      '您想访问发布页面下载吗？';

  @override
  String get to_get_started_configure_stash_server =>
      '要开始使用，您需要配置您的 Stash 服务器连接详细信息。';

  @override
  String get loading => '加载中';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => '演员筛选';

  @override
  String get update_download_install_prompt => '立即下载并安装，或打开发布页面查看详情。';

  @override
  String get update_download_and_install => '下载并安装';

  @override
  String get update_downloading => '正在下载更新…';

  @override
  String update_downloading_progress(int percent) {
    return '正在下载更新… $percent%';
  }

  @override
  String get update_ready_to_install => '更新已准备好安装。';

  @override
  String get update_install => '安装';

  @override
  String get update_install_permission_required =>
      '请允许 StashFlow 安装未知应用，然后返回此处继续。';

  @override
  String get update_download_failed => '无法下载更新。请检查网络连接后重试。';

  @override
  String get update_install_failed => '无法打开系统安装程序。';

  @override
  String update_available(String version) {
    return 'StashFlow 的新版本（$version）已发布。';
  }

  @override
  String details_failed_update_favorite(String error) {
    return '更新收藏失败：$error';
  }

  @override
  String get scene_info_id => '场景ID';

  @override
  String get scene_info_original_file_path => '原始文件路径';

  @override
  String get scene_info_resume_time => '恢复时间';

  @override
  String get scene_info_play_duration => '播放时长';

  @override
  String get scene_info_urls => '网址';

  @override
  String get scene_info_resolution => '分辨率';

  @override
  String get scene_info_bitrate => '比特率';

  @override
  String get scene_info_frame_rate => '帧率';

  @override
  String get scene_info_format => '格式';

  @override
  String get scene_info_video_codec => '视频编解码器';

  @override
  String get scene_info_audio_codec => '音频编解码器';

  @override
  String get scene_info_stream => '流';

  @override
  String get scene_info_preview => '预览';

  @override
  String get scene_info_preview_unavailable => '预览视频不可用';

  @override
  String get scene_info_screenshot => '截屏';

  @override
  String get scene_info_cover => '封面';

  @override
  String get scene_info_caption => '标题';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => '预览图';

  @override
  String get scene_info_technical => '技术信息';

  @override
  String scene_studio_id(String id) {
    return 'ID：$id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 星星',
      one: '1 星',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow 启动失败';

  @override
  String get main_startup_failed_desc => '在应用程序完成初始化之前启动服务失败。检查诊断后重新启动应用程序。';

  @override
  String common_searching_for(String query) {
    return '正在搜索：“$query”';
  }

  @override
  String get cast_device => '设备';

  @override
  String get auth_enter_passcode => '输入您的密码以继续。';

  @override
  String get auth_unlock => '解锁';

  @override
  String get auth_incorrect_passcode => '密码不正确';

  @override
  String get auth_app_locked => '应用程序已锁定';

  @override
  String get settings_security_passcode => '密码';

  @override
  String get settings_security_passcode_configured => '已配置';

  @override
  String get settings_security_passcode_not_configured => '未配置';

  @override
  String get settings_security_passcode_saved => '密码已保存';

  @override
  String get settings_security_passcode_removed => '密码已删除';

  @override
  String get settings_security_enable_app_lock => '启用应用程序锁定';

  @override
  String get settings_security_enable_app_lock_subtitle => '应用程序恢复/启动时需要密码。';

  @override
  String get settings_security_lock_on_launch => '锁定应用程序启动';

  @override
  String get settings_security_lock_on_launch_subtitle => '应用程序打开时立即询问密码。';

  @override
  String get settings_security_biometric_unlock => '使用生物识别解锁';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      '使用指纹或面部解锁。密码仍可作为备用方式。';

  @override
  String get auth_use_biometrics => '使用生物识别';

  @override
  String get auth_biometric_reason => '解锁 StashFlow';

  @override
  String get settings_security_background_lock_timer => '后台锁定定时器';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      '应用程序在锁定之前可以在后台停留多长时间。';

  @override
  String get settings_security_recents_preview => '最近任务预览';

  @override
  String get settings_security_recents_preview_subtitle =>
      'StashFlow 在 Android 最近任务界面中的显示方式。';

  @override
  String get settings_security_recents_hidden => '隐藏';

  @override
  String get settings_security_recents_blurred => '模糊';

  @override
  String get settings_security_recents_normal => '正常';

  @override
  String get settings_security_set_passcode => '设置密码';

  @override
  String get settings_security_passcode_prompt => '密码（4–8 位数字）';

  @override
  String get settings_security_confirm_passcode => '确认';

  @override
  String get settings_security_error_numeric => '仅使用 4–8 位数字。';

  @override
  String get settings_security_error_mismatch => '密码不匹配。';

  @override
  String get common_change => '改变';

  @override
  String get common_set => '设置';

  @override
  String get common_immediately => '立即';

  @override
  String common_sec(int value) {
    return '$value 秒';
  }

  @override
  String common_min(int value) {
    return '$value 分钟';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => '安全';

  @override
  String get settings_security_subtitle => '应用锁和密码设置';

  @override
  String get settings_security_app_lock => '应用锁';

  @override
  String get settings_security_app_lock_subtitle => '应用转入后台后，需使用密码才能访问。';

  @override
  String get common_saved_filters => '已保存的筛选';

  @override
  String get tools => '工具';

  @override
  String get tools_section_subtitle => '场景的维护和元数据工作流。';

  @override
  String get tools_scene_deduplication_subtitle => '查找并管理重复场景。';

  @override
  String get tools_scene_tagger_subtitle => '使用 Stash-box 抓取当前场景页面。';

  @override
  String get preset_deleted => '预设已删除';

  @override
  String get delete_preset => '删除预设';

  @override
  String get common_delete => '删除';

  @override
  String get save_preset => '保存预设';

  @override
  String get no_saved_presets => '没有已保存的预设';

  @override
  String get scene_tagger => '场景标注';

  @override
  String get scene_tagger_current_page => '当前页';

  @override
  String get scene_tagger_random_unorganized => '随机未整理场景';

  @override
  String get scene_tagger_hide_unmatched => '隐藏未匹配的场景';

  @override
  String scene_tagger_create_performers(String names) {
    return '应用时创建未匹配的演员：$names';
  }

  @override
  String get scene_tagger_status => '状态';

  @override
  String get scene_tagger_no_match => '未找到匹配项';

  @override
  String get scene_tool_scroll_for_more => '向下滚动查看更多设置';

  @override
  String get page_size => '每页数量';

  @override
  String get mode => '模式';

  @override
  String get sort => '排序';

  @override
  String get desc => '降序';

  @override
  String get asc => '升序';

  @override
  String get filter => '筛选';

  @override
  String get load_preset => '加载预设';

  @override
  String get preset => '预设';

  @override
  String get stash_box_scraper => 'Stash Box 抓取器';

  @override
  String get start_tagging => '开始标注';

  @override
  String get stop => '停止';

  @override
  String get open_scene => '打开场景';

  @override
  String get skip => '跳过';

  @override
  String get apply => '应用';

  @override
  String get selected => '已选择';

  @override
  String get select => '选择';

  @override
  String get preview => '预览';

  @override
  String get delete_scene => '删除场景';

  @override
  String get metadata_only => '仅元数据';

  @override
  String get files => '文件';

  @override
  String get scene_deleted => '场景已删除';

  @override
  String get delete_metadata => '删除元数据';

  @override
  String get delete_files => '删除文件';

  @override
  String get scene_deduplication => '场景去重';

  @override
  String get no_duplicates_found => '未发现重复项。';

  @override
  String get search_accuracy => '搜索精度';

  @override
  String get duration_difference => '时长差异';

  @override
  String get only_select_matching_codecs => '仅选择匹配的编解码器';

  @override
  String get select_scenes => '选择场景';

  @override
  String get all_but_largest_resolution => '除最大分辨率外的所有分辨率';

  @override
  String get all_but_largest_file => '除最大文件外的所有文件';

  @override
  String get all_but_oldest => '除最旧项外全部';

  @override
  String get all_but_youngest => '除最新项外全部';

  @override
  String get select_none => '取消全选';

  @override
  String get merge => '合并';

  @override
  String get previous_page => '上一页';

  @override
  String get next_page => '下一页';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return '第 $page 页，共 $totalPages 页';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return '结果 $index / $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '删除“$name”？此操作无法撤销。';
  }

  @override
  String get enter_preset_name => '输入预设名称';

  @override
  String get delete_scene_confirm => '您确定要删除此场景吗？';

  @override
  String delete_selected_count(int selectedCount) {
    return '删除所选内容 ($selectedCount)';
  }

  @override
  String get saved_presets => '已保存的预设';

  @override
  String get current_settings => '当前设置';

  @override
  String get available_presets => '可用预设';

  @override
  String get existing_names_are_overwritten => '已有名称将被覆盖';

  @override
  String get active_settings_saved_server => '当前生效的设置将保存到服务器。';

  @override
  String failed_to_save_filter(String error) {
    return '无法保存筛选器：$error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return '无法删除预设：$error';
  }

  @override
  String sort_label(String sortLabel) {
    return '排序：$sortLabel';
  }

  @override
  String filters_count(int count) {
    return '筛选器：$count';
  }

  @override
  String search_label(String query) {
    return '搜索：$query';
  }

  @override
  String failed_to_load_presets(String error) {
    return '无法加载预设：$error';
  }

  @override
  String saved_item(String item) {
    return '已保存 $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return '无法加载 Stash Box：$error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '删除 $count 个场景？';
  }

  @override
  String get delete_scenes_help => '选择仅删除 Stash 元数据，还是同时删除场景文件及其生成的辅助文件。';

  @override
  String deleted_n_scenes(int count) {
    return '已删除 $count 个场景';
  }

  @override
  String delete_failed_error(String error) {
    return '删除失败：$error';
  }

  @override
  String get configuration => '配置';

  @override
  String missing_phashes_for_scenes(int count) {
    return '$count 个场景缺少感知哈希。请运行感知哈希生成任务。';
  }

  @override
  String get merge_editing_not_wired => 'StashFlow 尚未支持合并编辑。';

  @override
  String duplicate_sets_count(int count) {
    return '$count 组重复项';
  }

  @override
  String duplicate_set_number(int number) {
    return '重复组 $number';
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
      other: '$countString 个标签',
      zero: '无标签',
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
      other: '$countString 个分组',
      zero: '无分组',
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
      other: '$countString 个标记',
      zero: '无标记',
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
      other: '$countString 个图库',
      zero: '无图库',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '已检查 $checked 项 • $matches 个匹配';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '本页 $count 个场景';
  }

  @override
  String get no_matched_scenes_yet => '还没有匹配到的场景。';

  @override
  String get no_scenes_match_configuration => '没有场景符合此配置。';

  @override
  String scene_tagger_checked_count(int count) {
    return '已检查 $count 项';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => '长按查看资料库统计';

  @override
  String get scene_details_marker_created => '标记已创建';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return '无法创建标记：$error';
  }

  @override
  String get scene_details_delete_marker_title => '删除标记';

  @override
  String scene_details_delete_marker_content(String title) {
    return '删除标记“$title”吗？';
  }

  @override
  String get scene_details_marker_deleted => '标记已删除';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return '无法删除标记：$error';
  }

  @override
  String get scene_details_add_marker => '添加标记';

  @override
  String get scene_details_create_marker => '创建';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return '删除标记 $title';
  }

  @override
  String get scenes_page_markers_tooltip => '标记';

  @override
  String get auto_marker_name => '标记名称';

  @override
  String get auto_missing_field => '缺失字段';

  @override
  String get filter_markers_title => '筛选标记';

  @override
  String get marker_title => '标记';

  @override
  String get duration_title => '时长';

  @override
  String get scene_title => '场景';

  @override
  String get dates_title => '日期';

  @override
  String get created_at_title => '创建于';

  @override
  String get updated_at_title => '更新于';

  @override
  String get scene_date_title => '场景日期';

  @override
  String get scene_created_at_title => '场景创建于';

  @override
  String get scene_updated_at_title => '场景更新于';

  @override
  String get organized_title => '已整理';

  @override
  String get interactive_title => '互动';

  @override
  String get scraped_metadata_title => '抓取的元数据';

  @override
  String get local_scene_title => '本地场景';

  @override
  String get sort_markers_title => '对标记进行排序';

  @override
  String get markers_title => '标记';

  @override
  String get sub_group_count_title => '子组计数';

  @override
  String get markers_browsing_mode_subtitle => '标记的默认浏览模式';

  @override
  String get stats_subtitle_0_gb => '0.00GB';

  @override
  String get stats_subtitle_0_unique_items => '0 件独特物品';

  @override
  String get markers_search_hint => '搜索标记';

  @override
  String get tags_title => '标签';

  @override
  String get scenes_title => '场景';

  @override
  String get settings_config_backup_title => '应用配置';

  @override
  String get settings_config_backup_subtitle => '保存或替换用户可见的设置和服务器配置文件';

  @override
  String get settings_config_export => '保存配置';

  @override
  String get settings_config_import => '导入配置';

  @override
  String get settings_config_include_credentials => '以明文包含凭据';

  @override
  String get settings_config_credentials_warning =>
      '任何拥有此文件的人都可以读取你的服务器凭据和应用锁密码。';

  @override
  String get settings_config_exported => '配置已保存';

  @override
  String get settings_config_import_title => '替换应用配置？';

  @override
  String settings_config_import_summary(int profileCount) {
    return '此文件包含 $profileCount 个服务器配置文件。导入将替换当前所有用户可见的设置和配置。';
  }

  @override
  String get settings_config_import_confirm => '替换配置';

  @override
  String get settings_config_imported => '配置已导入。重启应用以应用所有设置。';

  @override
  String get settings_config_invalid => '配置文件无效或不受支持。';

  @override
  String get settings_config_plaintext_label => '凭据将以可读文本形式存储在导出的文件中。';

  @override
  String get scenes_field_production_date => '制作日期';

  @override
  String get sort_o_count_all => '高潮次数（含下属制片商）';

  @override
  String get sort_performers_count_all => '演员数量（含下属制片商）';

  @override
  String get sort_scene_marker_count => '场景标记数量';

  @override
  String get sort_sub_group_description => '子集合说明';

  @override
  String get sort_sub_group_order => '子集合排序';

  @override
  String get sort_scene_id => '场景 ID';

  @override
  String get sort_scenes_updated_at => '场景更新时间';

  @override
  String get filter_ids => 'ID（以逗号分隔）';

  @override
  String get filter_excluded_ids => '排除的 ID（以逗号分隔）';

  @override
  String get filter_depth => '层级深度';

  @override
  String get filter_distance => '距离';

  @override
  String get filter_endpoint => '端点';

  @override
  String get filter_custom_fields => '自定义字段';

  @override
  String get filter_field => '字段';

  @override
  String get filter_values => '值（以逗号分隔）';

  @override
  String get filter_folder => '文件夹';

  @override
  String get filter_photographer => '摄影师';

  @override
  String get settings_playback_mpv_title => '视频解码与输出';

  @override
  String get settings_playback_mpv_subtitle =>
      '应用于新建的播放器。请重启应用，以更新正在播放的视频和已预加载的信息流播放器。';

  @override
  String get settings_playback_mpv_vo => '视频输出 (vo)';

  @override
  String get settings_playback_mpv_hwdec => '硬件解码 (hwdec)';

  @override
  String get settings_playback_mpv_default => '平台默认值';

  @override
  String get settings_playback_mpv_software => '软件解码 (no)';

  @override
  String get settings_playback_mpv_auto => '自动 (auto)';

  @override
  String get settings_playback_mpv_auto_safe => '自动选择安全模式 (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy => '自动回拷 (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU 输出 (gpu)';

  @override
  String get settings_playback_mpv_libmpv => '嵌入式输出 (libmpv)';

  @override
  String get settings_playback_mpv_embed => 'Android 直接输出 (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec => 'Android 硬件解码器 (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android 硬件解码器，回拷模式 (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Android 直接输出会选择 mediacodec 解码，不支持 mpv 渲染的字幕或视频滤镜。选择其他解码器将恢复默认输出。';

  @override
  String get settings_playback_mpv_gpu_next => 'GPU next 输出（gpu-next，Android）';

  @override
  String get settings_playback_mpv_rendering => '渲染与动态效果';

  @override
  String get settings_playback_mpv_interpolation => '帧插值（interpolation）';

  @override
  String get settings_playback_mpv_sync => '视频同步（video-sync）';

  @override
  String get settings_playback_mpv_tscale => '插值滤镜（tscale）';

  @override
  String get settings_playback_mpv_scale => '放大滤镜（scale）';

  @override
  String get settings_playback_mpv_dscale => '缩小滤镜（dscale）';

  @override
  String get settings_playback_mpv_cscale => '色度滤镜（cscale）';

  @override
  String get settings_playback_mpv_deband => '去色带（deband）';

  @override
  String get settings_playback_mpv_enabled => '启用（yes）';

  @override
  String get settings_playback_mpv_disabled => '禁用（no）';

  @override
  String get settings_playback_mpv_conf => '自定义 mpv 配置';

  @override
  String get settings_playback_mpv_rendering_help =>
      '仅应用于新建播放器。插值默认使用 display-resample；桌面输出时序可能限制插值。Android 直接输出忽略渲染选项。高质量滤镜会增加 GPU 负载。';

  @override
  String get settings_playback_mpv_conf_help =>
      '每行输入 option=value，支持 # 注释行和带引号的值。下方支持的选项会覆盖上方选择。不支持配置档、外部文件、脚本或应用管理的选项。mpv 可能忽略无效值。清空并保存可重置；重启应用以更新所有播放器。';

  @override
  String get settings_playback_mpv_conf_invalid =>
      '请使用支持的 option=value 行（最多 16,384 个字符）。';

  @override
  String get settings_playback_mpv_conf_saved => '已保存。重启应用以更新所有播放器。';

  @override
  String get settings_playback_mpv_libmpv_software => '嵌入式软件输出（libmpv）';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API 解码（vaapi）';

  @override
  String get settings_playback_mpv_vaapi_copy => 'VA-API 解码并回拷（vaapi-copy）';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA 解码（nvdec）';

  @override
  String get settings_playback_mpv_nvdec_copy => 'NVIDIA 解码并回拷（nvdec-copy）';

  @override
  String get settings_playback_mpv_vdpau_copy => 'VDPAU 解码并回拷（vdpau-copy）';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux 使用嵌入式 libmpv，不支持 gpu-next 或独立窗口输出。软件输出较慢，会忽略 GPU 渲染设置。解码器支持取决于 GPU 和驱动；回拷模式也适用于软件输出。不可用的解码器会回退到软件解码。';

  @override
  String get settings_interface_miniplayer_bottom_spacer => '迷你播放器底部留白';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      '当系统任务栏遮挡迷你播放器和悬浮控件时，在它们下方添加空白。';

  @override
  String get settings_interface_miniplayer_bottom_offset => '底部偏移量';

  @override
  String get tools_library_scan => '扫描媒体库';

  @override
  String get tools_generate_content => '生成内容';

  @override
  String get tools_scan_description => '查找服务器上新增和更改的文件。';

  @override
  String get tools_generate_description => '使用服务器当前的预览设置为媒体库生成内容。';

  @override
  String get tools_run_all => '对整个媒体库运行';

  @override
  String get tools_run_selected => '对所选文件夹运行';

  @override
  String get tools_task_options => '任务选项';

  @override
  String get tools_options_sync => '更改会自动保存到当前服务器，并与其网页应用共享。';

  @override
  String get tools_option_covers => '场景封面';

  @override
  String get tools_option_previews => '视频预览';

  @override
  String get tools_option_image_previews => '动态图像预览';

  @override
  String get tools_option_sprites => '精灵图和 VTT 文件';

  @override
  String get tools_option_phashes => '视频感知哈希';

  @override
  String get tools_option_image_thumbnails => '图像缩略图';

  @override
  String get tools_option_image_phashes => '图像感知哈希';

  @override
  String get tools_option_clip_previews => '片段预览';

  @override
  String get tools_option_rescan => '重新扫描未更改的文件';

  @override
  String get tools_option_markers => '标记视频';

  @override
  String get tools_option_marker_previews => '标记动画预览';

  @override
  String get tools_option_marker_screenshots => '标记截图';

  @override
  String get tools_option_transcodes => '转码';

  @override
  String get tools_option_heatmaps => '交互式热力图和速度';

  @override
  String get tools_option_overwrite => '覆盖已生成的文件';

  @override
  String get tools_overwrite_warning => '将替换现有的已生成媒体。';

  @override
  String get tools_load_failed => '无法加载服务器任务设置。请检查连接后重试。';

  @override
  String get tools_save_failed => '无法将更改保存到服务器。已恢复原值，请重试。';

  @override
  String get tools_start_failed => '无法确认任务是否已加入队列。请先检查服务器队列再重试。';

  @override
  String tools_job_queued(String id) {
    return '任务 $id 已加入服务器队列。';
  }

  @override
  String get tools_select_folders => '选择服务器文件夹';

  @override
  String get tools_server_folders => '浏览或输入服务器上的路径，然后逐个添加文件夹。';

  @override
  String get tools_server_path => '服务器文件夹路径';

  @override
  String get tools_browse => '浏览';

  @override
  String get tools_parent_folder => '上一级文件夹';

  @override
  String get tools_directory_failed => '无法列出此服务器文件夹。请检查路径后重试，或手动输入路径。';

  @override
  String get tools_job_queue => '服务器任务队列';

  @override
  String get tools_jobs_empty => '服务器队列中没有任务。';

  @override
  String get tools_jobs_failed => '无法加载服务器队列。请检查连接后重试。';

  @override
  String get tools_job_ready => '排队中';

  @override
  String get tools_job_running => '运行中';

  @override
  String get tools_job_stopping => '正在停止';

  @override
  String get tools_job_finished => '已完成';

  @override
  String get tools_job_cancelled => '已取消';

  @override
  String get tools_job_failed => '失败';

  @override
  String tools_job_eta(int seconds) {
    return '预计还需 $seconds 秒';
  }

  @override
  String get tools_stop_job => '停止任务';

  @override
  String get tools_stop_all_jobs => '停止服务器上的所有任务';

  @override
  String get tools_stop_failed => '无法停止任务。请检查服务器队列后重试。';

  @override
  String get tv_quick_menu => '快捷菜单';

  @override
  String get tv_now_playing => '正在播放';

  @override
  String get tv_scroll_to_top => '返回顶部';

  @override
  String get tv_press_back_again_to_exit => '再按一次返回键退出';

  @override
  String get tv_quick_menu_hint =>
      '长按确认查看详情 · 长按左键打开导航 · 长按上键回到顶栏 · 长按返回打开快捷菜单';

  @override
  String get tv_watch_fullscreen => '全屏观看';

  @override
  String get tv_player_quick_settings => '播放器设置';

  @override
  String get tv_image_zoom_toggle => '切换缩放';

  @override
  String get tv_toggle_slideshow => '切换幻灯片';

  @override
  String get tv_navigation_menu => '导航菜单';

  @override
  String mini_player_semantics_label(String title) {
    return '正在播放：$title。打开场景详情。';
  }

  @override
  String get settings_server_url_required => '请输入服务器 URL。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get local_captions_cancel_download => '取消下载';

  @override
  String get local_captions_download_speech => '下载语音模型';

  @override
  String get local_captions_download_translation => '下载翻译模型';

  @override
  String get local_captions_advanced => '高级设置';

  @override
  String get local_captions_auto_model => '自动选择（已下载模型）';

  @override
  String get local_captions_catalog_help =>
      '浏览 Hugging Face 上兼容的 Whisper、Transducer、SenseVoice、Paraformer 和 Marian OPUS-MT 模型。下载前请检查模型说明和许可证；大模型可能超出设备内存。';

  @override
  String get local_captions_catalog_error => '无法加载模型目录。请检查网络连接后重试。';

  @override
  String get local_captions_incompatible => '此仓库不包含兼容的模型格式。';

  @override
  String get local_captions_downloaded => '已下载的模型';

  @override
  String get local_captions_multilingual => '多语言';

  @override
  String get local_captions_configure => '转录与翻译';

  @override
  String get local_captions_transcription => '转写';

  @override
  String get local_captions_translation => '翻译';

  @override
  String get local_captions_transcribe_with => '转写方式';

  @override
  String get local_captions_translate_with => '翻译方式';

  @override
  String get local_captions_engine_local => '本机';

  @override
  String get local_captions_engine_api => 'OpenAI 兼容 API';

  @override
  String get local_captions_engine_subtitles => '跳过（翻译现有字幕）';

  @override
  String get local_captions_engine_off => '跳过';

  @override
  String get local_captions_subtitle_input => '要翻译的字幕';

  @override
  String get local_captions_subtitles_help => '不分析音频，直接翻译场景已有的字幕。';

  @override
  String get local_captions_remote_speech_help => '将音频发送到服务器，而不使用已下载的语音模型。';

  @override
  String get local_captions_remote_translate_help =>
      '将字幕文本发送到聊天服务器，而不使用已下载的翻译模型。';

  @override
  String get local_captions_remote_source_required => '请选择源语言：已下载的翻译模型需要它。';

  @override
  String get local_captions_remote_url => 'API 基础 URL';

  @override
  String get local_captions_remote_key => 'API 密钥';

  @override
  String get local_captions_remote_speech_model => '转录模型';

  @override
  String get local_captions_remote_translation_model => '翻译模型';

  @override
  String get local_captions_remote_translation_url => '翻译 API 基础 URL';

  @override
  String get local_captions_remote_translation_url_help =>
      '可选。留空则使用转写服务器翻译，也可填写 llama.cpp 等聊天服务器。';

  @override
  String get local_captions_remote_translation_key => '翻译 API 密钥';

  @override
  String get local_captions_remote_invalid => '请输入有效的 http(s) URL 和模型名称。';

  @override
  String get local_captions_remote_check => '检查服务器';

  @override
  String local_captions_remote_check_ok(int count) {
    return '已连接 · $count 个模型';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return '服务器检查失败：$reason';
  }

  @override
  String get local_captions_source => '源语言';

  @override
  String get local_captions_output => '输出语言';

  @override
  String get local_captions_automatic => '自动识别';

  @override
  String get local_captions_model_default => '模型默认值';

  @override
  String get local_captions_auto_help =>
      '多语言 Whisper 和 SenseVoice 可逐段识别语种，英语专用 .en 模型不支持。混合语言或很短的语音可能需要手动指定语种。';

  @override
  String get local_captions_window => '音频窗口';

  @override
  String get local_captions_threads => '语音识别线程数';

  @override
  String get local_captions_threshold => '语音检测阈值';

  @override
  String get local_captions_threshold_help => '较低值可识别更轻的声音；较高值可排除更多噪声。';

  @override
  String get local_captions_acceleration => '硬件加速';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return '对未量化的语音模型使用 $accelerator。量化（int8）模型使用 CPU。';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      '此设备没有受支持的语音加速器；识别将使用 CPU。';

  @override
  String get local_captions_delay => '字幕延迟';

  @override
  String get local_captions_bilingual => '同时显示原文与译文';

  @override
  String local_captions_missing_pair(String source, String target) {
    return '尚未下载 $source → $target 模型。请在设置中选择匹配的翻译模型。';
  }

  @override
  String local_captions_detected(String language) {
    return '识别到的语言：$language';
  }

  @override
  String get local_captions_model_missing => '请下载语音模型以开始。';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': '南非荷兰语',
      'am': '阿姆哈拉语',
      'ar': '阿拉伯语',
      'as': '阿萨姆语',
      'az': '阿塞拜疆语',
      'ba': '巴什基尔语',
      'be': '白俄罗斯语',
      'bg': '保加利亚语',
      'bn': '孟加拉语',
      'bo': '藏语',
      'br': '布列塔尼语',
      'bs': '波斯尼亚语',
      'ca': '加泰罗尼亚语',
      'cs': '捷克语',
      'cy': '威尔士语',
      'da': '丹麦语',
      'de': '德语',
      'el': '希腊语',
      'en': '英语',
      'es': '西班牙语',
      'et': '爱沙尼亚语',
      'eu': '巴斯克语',
      'fa': '波斯语',
      'fi': '芬兰语',
      'fo': '法罗语',
      'fr': '法语',
      'gl': '加利西亚语',
      'gu': '古吉拉特语',
      'ha': '豪萨语',
      'haw': '夏威夷语',
      'he': '希伯来语',
      'hi': '印地语',
      'hr': '克罗地亚语',
      'ht': '海地克里奥尔语',
      'hu': '匈牙利语',
      'hy': '亚美尼亚语',
      'id': '印度尼西亚语',
      'is': '冰岛语',
      'it': '意大利语',
      'ja': '日语',
      'jw': '爪哇语',
      'ka': '格鲁吉亚语',
      'kk': '哈萨克语',
      'km': '高棉语',
      'kn': '卡纳达语',
      'ko': '韩语',
      'la': '拉丁语',
      'lb': '卢森堡语',
      'ln': '林加拉语',
      'lo': '老挝语',
      'lt': '立陶宛语',
      'lv': '拉脱维亚语',
      'mg': '马拉加斯语',
      'mi': '毛利语',
      'mk': '马其顿语',
      'ml': '马拉雅拉姆语',
      'mn': '蒙古语',
      'mr': '马拉地语',
      'ms': '马来语',
      'mt': '马耳他语',
      'my': '缅甸语',
      'ne': '尼泊尔语',
      'nl': '荷兰语',
      'nn': '挪威尼诺斯克语',
      'no': '挪威语',
      'oc': '奥克语',
      'pa': '旁遮普语',
      'pl': '波兰语',
      'ps': '普什图语',
      'pt': '葡萄牙语',
      'ro': '罗马尼亚语',
      'ru': '俄语',
      'sa': '梵语',
      'sd': '信德语',
      'si': '僧伽罗语',
      'sk': '斯洛伐克语',
      'sl': '斯洛文尼亚语',
      'sn': '绍纳语',
      'so': '索马里语',
      'sq': '阿尔巴尼亚语',
      'sr': '塞尔维亚语',
      'su': '巽他语',
      'sv': '瑞典语',
      'sw': '斯瓦希里语',
      'ta': '泰米尔语',
      'te': '泰卢固语',
      'tg': '塔吉克语',
      'th': '泰语',
      'tk': '土库曼语',
      'tl': '菲律宾语',
      'tr': '土耳其语',
      'tt': '鞑靼语',
      'uk': '乌克兰语',
      'ur': '乌尔都语',
      'uz': '乌兹别克语',
      'vi': '越南语',
      'yi': '意第绪语',
      'yo': '约鲁巴语',
      'zh': '中文',
      'yue': '粤语',
      'zh_Hant': '繁体中文',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => '生成字幕';

  @override
  String get local_captions_help =>
      '观看时转写音频或翻译字幕，可在本机处理，也可通过 OpenAI 兼容服务器。下载可能消耗移动数据；开始播放和跳转需要准备时间。';

  @override
  String get local_captions_speech_models => '语音模型';

  @override
  String get local_captions_translation_models => '翻译模型';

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
  String get local_captions_chinese_simplified => '中文（简体）';

  @override
  String get local_captions_select => '使用模型';

  @override
  String get local_captions_model_error => '模型操作失败。请检查存储空间和网络连接后重试。';

  @override
  String get local_captions_mismatch => '请下载匹配源语言和输出语言的翻译模型。';

  @override
  String get local_captions_transcribe => '生成字幕…';

  @override
  String get local_captions_preparing => '正在生成字幕…';

  @override
  String get local_captions_failed => '字幕生成失败。请从字幕菜单重试。';

  @override
  String get local_captions_unsupported => '设备端字幕需要原生播放器。不支持网页和投屏。';

  @override
  String get local_captions_manage => '管理字幕模型';

  @override
  String get video_debug_format => 'MIME 类型';

  @override
  String get video_debug_variant => '版本';

  @override
  String get video_debug_source => '来源';

  @override
  String get video_debug_decoder => '解码器';

  @override
  String get video_debug_codec => '编解码器';

  @override
  String get video_debug_hardware => '当前硬件解码';

  @override
  String get video_debug_output => '视频输出';

  @override
  String get video_debug_pixel_format => '像素格式';

  @override
  String get video_debug_performance => '性能';

  @override
  String get video_debug_source_fps => '源帧率';

  @override
  String get video_debug_output_fps => '输出帧率';

  @override
  String get video_debug_decoder_drops => '解码丢帧';

  @override
  String get video_debug_output_drops => '输出丢帧';

  @override
  String get video_debug_av_sync => '音视频同步';

  @override
  String get video_debug_cache => '解复用缓存';

  @override
  String get video_debug_buffer => '提前缓冲';

  @override
  String get video_debug_startup => '启动';

  @override
  String get video_debug_prewarm => '预热';

  @override
  String get video_debug_success => '成功';

  @override
  String get video_debug_failed => '失败';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => '令牌';

  @override
  String get filter_value => '值';

  @override
  String get common_yes => '是';

  @override
  String get common_no => '否';

  @override
  String get common_clear_history => '清除历史记录';

  @override
  String get nav_scenes => '场景';

  @override
  String get nav_performers => '演员';

  @override
  String get nav_studios => '制片商';

  @override
  String get nav_tags => '标签';

  @override
  String get nav_galleries => '图库';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个场景',
      zero: '无场景',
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
      other: '$countString 位演员',
      zero: '无演员',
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
      other: '播放 $countString 次',
      one: '播放 1 次',
      zero: '没有播放',
    );
    return '$_temp0';
  }

  @override
  String get common_reset => '重置';

  @override
  String get common_apply => '应用';

  @override
  String get common_save_default => '保存为默认';

  @override
  String get common_advanced_sort_options => '高级排序选项';

  @override
  String get common_sort_method => '排序方式';

  @override
  String get common_direction => '方向';

  @override
  String get common_ascending => '升序';

  @override
  String get common_descending => '降序';

  @override
  String get common_favorites_only => '仅收藏';

  @override
  String get common_apply_sort => '应用排序';

  @override
  String get common_apply_filters => '应用筛选';

  @override
  String get common_view_all => '查看全部';

  @override
  String get common_default => '默认';

  @override
  String get common_later => '以后';

  @override
  String get common_release_details => '发布详情';

  @override
  String get common_configure_now => '立即配置';

  @override
  String get common_clear_rating => '清除评分';

  @override
  String get common_no_media => '暂无媒体';

  @override
  String get common_show => '显示';

  @override
  String get common_hide => '隐藏';

  @override
  String get galleries_filter_saved => '筛选偏好已保存为默认';

  @override
  String get common_setup_required => '需要设置';

  @override
  String get common_update_available => '有可用更新';

  @override
  String get details_studio => '制片商详情';

  @override
  String get details_performer => '演员详情';

  @override
  String get details_tag => '标签详情';

  @override
  String get details_scene => '场景详情';

  @override
  String get details_gallery => '图库详情';

  @override
  String get details_image => '图片详情';

  @override
  String get studios_filter_title => '筛选制片商';

  @override
  String get studios_filter_saved => '筛选偏好已保存为默认';

  @override
  String get sort_name => '名称';

  @override
  String get sort_scene_count => '场景数量';

  @override
  String get sort_rating => '评分';

  @override
  String get sort_updated_at => '更新时间';

  @override
  String get sort_created_at => '创建时间';

  @override
  String get sort_random => '随机';

  @override
  String get sort_file_mod_time => '文件修改时间';

  @override
  String get sort_filesize => '文件大小';

  @override
  String get sort_o_count => 'O 计数器';

  @override
  String get sort_height => '身高';

  @override
  String get sort_birthdate => '出生日期';

  @override
  String get sort_tag_count => '标签数量';

  @override
  String get sort_play_count => '播放次数';

  @override
  String get sort_o_counter => 'O 计数';

  @override
  String get sort_zip_file_count => 'ZIP 文件数';

  @override
  String get sort_last_o_at => '上次 O 时间';

  @override
  String get sort_latest_scene => '最新场景';

  @override
  String get sort_career_start => '职业开始';

  @override
  String get sort_career_end => '职业结束';

  @override
  String get sort_weight => '体重';

  @override
  String get sort_measurements => '三围';

  @override
  String get sort_scenes_duration => '场景总时长';

  @override
  String get sort_scenes_size => '场景总大小';

  @override
  String get sort_images_count => '图片数量';

  @override
  String get sort_galleries_count => '图库数量';

  @override
  String get sort_child_count => '下级制片商数量';

  @override
  String get sort_performers_count => '演员数量';

  @override
  String get sort_groups_count => '分组数量';

  @override
  String get sort_marker_count => '标记数量';

  @override
  String get sort_studios_count => '制片商数量';

  @override
  String get sort_penis_length => '阴茎长度';

  @override
  String get sort_last_played_at => '上次播放时间';

  @override
  String get studios_sort_saved => '排序偏好已保存为默认';

  @override
  String get studios_no_random => '没有可用于随机导航的制片商';

  @override
  String get tags_filter_title => '筛选标签';

  @override
  String get tags_filter_saved => '筛选偏好已保存为默认';

  @override
  String get tags_sort_title => '排序标签';

  @override
  String get tags_sort_saved => '排序偏好已保存为默认';

  @override
  String get tags_no_random => '没有可用于随机导航的标签';

  @override
  String get scenes_no_random => '没有可用于随机导航的场景';

  @override
  String get performers_no_random => '没有可用于随机导航的演员';

  @override
  String get galleries_no_random => '没有可用于随机导航的图库';

  @override
  String common_error(String message) {
    return '错误：$message';
  }

  @override
  String get common_no_media_available => '无可用媒体';

  @override
  String common_id(Object id) {
    return 'ID：$id';
  }

  @override
  String get common_search_placeholder => '搜索...';

  @override
  String get common_pause => '暂停';

  @override
  String get common_play => '播放';

  @override
  String get common_refresh => '刷新';

  @override
  String get common_close => '关闭';

  @override
  String get common_save => '保存';

  @override
  String get common_unmute => '取消静音';

  @override
  String get common_mute => '静音';

  @override
  String get common_back => '返回';

  @override
  String get common_rate => '评分';

  @override
  String get common_previous => '上一个';

  @override
  String get common_next => '下一个';

  @override
  String get common_favorite => '收藏';

  @override
  String get common_unfavorite => '取消收藏';

  @override
  String get common_version => '版本';

  @override
  String get common_loading => '加载中';

  @override
  String get common_unavailable => '不可用';

  @override
  String get common_details => '详情';

  @override
  String get gallery_chapters_title => '章节';

  @override
  String gallery_chapter_image(int index) {
    return '图片 $index';
  }

  @override
  String get gallery_code_title => '代码';

  @override
  String get gallery_photographer_title => '摄影师';

  @override
  String get studio_hierarchy_title => '层级';

  @override
  String get studio_parent_title => '上级制片商';

  @override
  String get studio_children_title => '下级制片商';

  @override
  String get common_title => '标题';

  @override
  String get common_release_date => '发布日期';

  @override
  String get common_url => '链接';

  @override
  String get common_no_url => '无 URL';

  @override
  String get common_sort => '排序';

  @override
  String get common_filter => '筛选';

  @override
  String get common_search => '搜索';

  @override
  String get common_settings => '设置';

  @override
  String get common_reset_to_1x => '重置为 1x';

  @override
  String get common_skip_next => '跳过下一个';

  @override
  String get common_skip_previous => '跳过上一个';

  @override
  String get common_select_subtitle => '选择字幕';

  @override
  String get common_playback_speed => '播放速度';

  @override
  String get common_pip => '画中画';

  @override
  String get common_exit_pip => '退出画中画';

  @override
  String get common_toggle_fullscreen => '切换全屏';

  @override
  String get common_exit_fullscreen => '退出全屏';

  @override
  String get common_copy_logs => '复制日志';

  @override
  String get common_clear_logs => '清除日志';

  @override
  String get common_enable_autoscroll => '启用自动滚动';

  @override
  String get common_disable_autoscroll => '禁用自动滚动';

  @override
  String get request_timed_out => '请求超时，请重试。';

  @override
  String get request_network_failed => '无法连接到服务器，请检查地址和网络连接。';

  @override
  String get request_access_denied => '访问被拒绝，请检查服务器凭据和权限。';

  @override
  String get request_invalid_response => '服务器返回了意外的响应。';

  @override
  String get request_server_failed => '服务器无法完成请求。';

  @override
  String get request_error_check_log => '服务器错误。请查看调试日志。';

  @override
  String get request_failed => '无法完成请求。';

  @override
  String get common_retry => '重试';

  @override
  String get common_no_items => '未找到项目';

  @override
  String get common_none => '无';

  @override
  String get common_any => '任意';

  @override
  String get common_name => '名称';

  @override
  String get common_date => '日期';

  @override
  String get common_rating => '评分';

  @override
  String get common_image_count => '图片数量';

  @override
  String get common_filepath => '文件路径';

  @override
  String get common_random => '随机';

  @override
  String get common_no_media_found => '未找到媒体';

  @override
  String common_not_found(String item) {
    return '未找到 $item';
  }

  @override
  String get common_add_favorite => '添加收藏';

  @override
  String get common_remove_favorite => '取消收藏';

  @override
  String get details_group => '小组详情';

  @override
  String get details_synopsis => '剧情简介';

  @override
  String get details_media => '媒体';

  @override
  String get details_galleries => '图库';

  @override
  String get details_tags => '标签';

  @override
  String get details_links => '链接';

  @override
  String get details_appears_with => '合作演员';

  @override
  String get details_scene_scrape => '抓取元数据';

  @override
  String get details_show_more => '显示更多';

  @override
  String get common_more => '更多';

  @override
  String get details_show_less => '显示较少';

  @override
  String get details_more_from_studio => '更多来自该制片商';

  @override
  String get details_more_from_folder => '更多来自该文件夹';

  @override
  String get details_more_from_performers => '更多来自演员';

  @override
  String details_more_from_performer(String performer) {
    return '更多来自$performer';
  }

  @override
  String get details_o_count_incremented => 'O 计数已增加';

  @override
  String details_failed_update_rating(String error) {
    return '更新评分失败：$error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return '更新演员失败：$error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return '增加 O 计数失败：$error';
  }

  @override
  String get details_scene_add_performer => '添加演员';

  @override
  String get details_scene_add_tag => '添加标签';

  @override
  String get details_scene_add_url => '添加 URL';

  @override
  String get details_scene_remove_url => '移除 URL';

  @override
  String get groups_title => '小组';

  @override
  String get groups_unnamed => '未命名小组';

  @override
  String get groups_untitled => '无标题小组';

  @override
  String get studios_title => '制片商';

  @override
  String get studios_galleries_title => '制片商图库';

  @override
  String get studios_media_title => '制片商媒体';

  @override
  String get studios_sort_title => '制片商排序';

  @override
  String get galleries_title => '图库';

  @override
  String get galleries_sort_title => '图库排序';

  @override
  String get galleries_all_images => '所有图片';

  @override
  String get galleries_filter_title => '图库筛选';

  @override
  String get galleries_min_rating => '最低评分';

  @override
  String get galleries_image_count => '图片数量';

  @override
  String get galleries_organization => '整理';

  @override
  String get galleries_organized_only => '仅已整理';

  @override
  String get scenes_filter_title => '筛选场景';

  @override
  String get scenes_filter_saved => '筛选偏好已保存为默认设置';

  @override
  String get scenes_watched => '已看';

  @override
  String get scenes_unwatched => '未看';

  @override
  String get scenes_search_hint => '搜索场景...';

  @override
  String get scenes_sort_header => '排序场景';

  @override
  String get scenes_sort_duration => '时长';

  @override
  String get scenes_sort_bitrate => '比特率';

  @override
  String get scenes_sort_framerate => '帧率';

  @override
  String get scenes_sort_file_count => '文件数量';

  @override
  String get scenes_sort_filesize => '文件大小';

  @override
  String get scenes_sort_resolution => '分辨率';

  @override
  String get scenes_sort_last_played_at => '最后播放时间';

  @override
  String get scenes_sort_resume_time => '恢复时间';

  @override
  String get scenes_sort_play_duration => '播放时长';

  @override
  String get scenes_sort_interactive => '交互式';

  @override
  String get scenes_sort_interactive_speed => '交互速度';

  @override
  String get scenes_sort_perceptual_similarity => '感知相似度';

  @override
  String get scenes_sort_performer_age => '演员年龄';

  @override
  String get scenes_sort_studio => '制片商';

  @override
  String get scenes_sort_path => '路径';

  @override
  String get scenes_sort_file_mod_time => '文件修改时间';

  @override
  String get scenes_sort_tag_count => '标签数量';

  @override
  String get scenes_sort_performer_count => '演员数量';

  @override
  String get scenes_sort_o_counter => 'O计数器';

  @override
  String get scenes_sort_last_o_at => '上次 O 活动';

  @override
  String get scenes_sort_group_scene_number => '合集/电影场景编号';

  @override
  String get scenes_sort_code => '代码';

  @override
  String get scenes_sort_saved_default => '排序偏好已保存为默认';

  @override
  String get scenes_sort_tooltip => '排序选项';

  @override
  String get tags_search_hint => '搜索标签...';

  @override
  String get tags_sort_tooltip => '排序选项';

  @override
  String get tags_filter_tooltip => '筛选选项';

  @override
  String get performers_title => '演员';

  @override
  String get performers_sort_title => '演员排序';

  @override
  String get performers_filter_title => '演员筛选';

  @override
  String get performers_galleries_title => '所有演员图库';

  @override
  String get performers_media_title => '所有演员媒体';

  @override
  String get performers_gender => '性别';

  @override
  String get performers_gender_any => '任意';

  @override
  String get performers_gender_female => '女性';

  @override
  String get performers_gender_male => '男性';

  @override
  String get performers_gender_trans_female => '跨性别女性';

  @override
  String get performers_gender_trans_male => '跨性别男性';

  @override
  String get performers_gender_intersex => '双性人';

  @override
  String get performers_gender_non_binary => '非二元';

  @override
  String get performers_circumcised => '割礼';

  @override
  String get performers_circumcised_cut => '已割礼';

  @override
  String get performers_circumcised_uncut => '未割礼';

  @override
  String get performers_play_count => '播放次数';

  @override
  String get performers_field_disambiguation => '消歧义';

  @override
  String get performers_field_birthdate => '出生日期';

  @override
  String get performers_field_deathdate => '死亡日期';

  @override
  String get performers_field_height_cm => '身高（cm）';

  @override
  String get performers_field_weight_kg => '体重（kg）';

  @override
  String get performers_field_measurements => '三围';

  @override
  String get performers_field_fake_tits => '假胸';

  @override
  String get performers_field_penis_length => '阴茎长度';

  @override
  String get performers_field_ethnicity => '族裔';

  @override
  String get performers_field_country => '国家';

  @override
  String get performers_field_eye_color => '眼睛颜色';

  @override
  String get performers_field_hair_color => '头发颜色';

  @override
  String get performers_field_career_start => '职业开始';

  @override
  String get performers_field_career_end => '职业结束';

  @override
  String get performers_field_tattoos => '纹身';

  @override
  String get performers_field_piercings => '穿孔';

  @override
  String get performers_field_aliases => '别名';

  @override
  String get common_organized => '已整理';

  @override
  String get scenes_duplicated => '重复';

  @override
  String get random_studio => '随机制片商';

  @override
  String get random_gallery => '随机图库';

  @override
  String get random_tag => '随机标签';

  @override
  String get random_scene => '随机场景';

  @override
  String get random_performer => '随机演员';

  @override
  String get filter_modifier => '修饰符';

  @override
  String get filter_group_general => '常规';

  @override
  String get filter_group_performer => '演员';

  @override
  String get filter_group_library => '媒体库';

  @override
  String get filter_group_metadata => '元数据';

  @override
  String get filter_group_media_info => '媒体信息';

  @override
  String get filter_group_usage => '使用情况';

  @override
  String get filter_group_system => '系统';

  @override
  String get filter_group_physical => '物理';

  @override
  String get common_aliases => '别名';

  @override
  String get common_description => '描述';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => '忽略自动标签';

  @override
  String get tags_field_sort_name => '排序名称';

  @override
  String get tags_field_parent_tags => '父标签';

  @override
  String get tags_field_child_tags => '子标签';

  @override
  String get tags_field_parent_count => '父标签数量';

  @override
  String get tags_field_child_count => '子标签数量';

  @override
  String get groups_field_containing_groups => '所属组';

  @override
  String get groups_field_sub_groups => '子组';

  @override
  String get groups_field_containing_group_count => '所属组数量';

  @override
  String get groups_field_front_image => '正面图片';

  @override
  String get groups_field_back_image => '背面图片';

  @override
  String get filter_equals => '等于';

  @override
  String get filter_not_equals => '不等于';

  @override
  String get filter_greater_than => '大于';

  @override
  String get filter_less_than => '小于';

  @override
  String get filter_includes => '包括';

  @override
  String get filter_excludes => '不包括';

  @override
  String get filter_includes_all => '包括全部';

  @override
  String get filter_is_null => '为空';

  @override
  String get filter_not_null => '不为空';

  @override
  String get filter_matches_regex => '匹配正则表达式';

  @override
  String get filter_not_matches_regex => '与正则表达式不匹配';

  @override
  String get filter_between => '之间';

  @override
  String get filter_not_between => '不在之间';

  @override
  String get filter_value_secondary => '第二个值';

  @override
  String get images_resolution_title => '分辨率';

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
  String get images_orientation_title => '方向';

  @override
  String get common_or => '或';

  @override
  String get scrape_from_url => '从 URL 抓取';

  @override
  String get scenes_phash_started => '开始生成 pHash';

  @override
  String scenes_phash_failed(Object error) {
    return '生成 pHash 失败：$error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return '更新制片商失败：$error';
  }

  @override
  String get settings_title => '设置';

  @override
  String get settings_customize => '自定义 StashFlow';

  @override
  String get settings_customize_subtitle => '集中调整播放、外观、布局和支持工具。';

  @override
  String get settings_core_section => '核心设置';

  @override
  String get settings_core_subtitle => '最常用的配置页面';

  @override
  String get settings_server => '服务器';

  @override
  String get settings_server_subtitle => '连接和 API 配置';

  @override
  String get settings_playback => '播放';

  @override
  String get settings_playback_subtitle => '播放器行为和交互';

  @override
  String get settings_keyboard => '键盘';

  @override
  String get settings_keyboard_subtitle => '可自定义的快捷键';

  @override
  String get settings_keyboard_title => '键盘快捷键';

  @override
  String get settings_keyboard_reset_defaults => '重置为默认值';

  @override
  String get settings_keyboard_not_bound => '未绑定';

  @override
  String get settings_keyboard_volume_up => '提高音量';

  @override
  String get settings_keyboard_volume_down => '降低音量';

  @override
  String get settings_keyboard_toggle_mute => '切换静音';

  @override
  String get settings_keyboard_toggle_fullscreen => '切换全屏';

  @override
  String get settings_keyboard_next_scene => '下一个场景';

  @override
  String get settings_keyboard_prev_scene => '上一个场景';

  @override
  String get settings_keyboard_increase_speed => '提高播放速度';

  @override
  String get settings_keyboard_decrease_speed => '降低播放速度';

  @override
  String get settings_keyboard_reset_speed => '重置播放速度';

  @override
  String get settings_keyboard_close_player => '关闭播放器';

  @override
  String get settings_keyboard_next_image => '下一张图片';

  @override
  String get settings_keyboard_prev_image => '上一张图片';

  @override
  String get settings_keyboard_go_back => '返回';

  @override
  String get settings_keyboard_play_pause_desc => '在播放和暂停视频之间切换';

  @override
  String get settings_keyboard_seek_forward_5_desc => '快进 5 秒';

  @override
  String get settings_keyboard_seek_backward_5_desc => '快退 5 秒';

  @override
  String get settings_keyboard_seek_forward_10_desc => '快进 10 秒';

  @override
  String get settings_keyboard_seek_backward_10_desc => '快退 10 秒';

  @override
  String get settings_keyboard_global_section => '全局导航';

  @override
  String get settings_keyboard_video_section => '视频播放器';

  @override
  String get settings_keyboard_image_section => '图片查看器';

  @override
  String get settings_keyboard_next_tab => '下一个标签页';

  @override
  String get settings_keyboard_previous_tab => '上一个标签页';

  @override
  String settings_keyboard_tab_number(int number) {
    return '标签页 $number';
  }

  @override
  String get settings_keyboard_first_image => '第一张图片';

  @override
  String get settings_keyboard_last_image => '最后一张图片';

  @override
  String get settings_keyboard_close_image => '关闭图片查看器';

  @override
  String get settings_keyboard_unbind => '取消绑定快捷键';

  @override
  String get settings_keyboard_reset_confirm_title => '重置键盘快捷键？';

  @override
  String get settings_keyboard_reset_confirm_body => '所有自定义键盘快捷键都将替换为默认值。';

  @override
  String get settings_keyboard_reserved => '此快捷键已被浏览器或操作系统保留。';

  @override
  String get settings_keyboard_tab_reserved => 'Tab 键保留用于键盘焦点导航。';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return '快捷键从 $action 移出。';
  }

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_appearance_subtitle => '主题和颜色';

  @override
  String get settings_interface => '界面';

  @override
  String get settings_interface_subtitle => '导航和布局默认值';

  @override
  String get settings_support => '支持';

  @override
  String get settings_support_subtitle => '诊断与关于';

  @override
  String get settings_develop => '开发';

  @override
  String get settings_develop_subtitle => '高级工具和覆盖';

  @override
  String get settings_appearance_title => '外观设置';

  @override
  String get settings_appearance_theme_mode => '主题模式';

  @override
  String get settings_appearance_theme_mode_subtitle => '选择应用如何跟随亮度变化';

  @override
  String get settings_appearance_theme_system => '系统默认';

  @override
  String get settings_appearance_theme_light => '浅色';

  @override
  String get settings_appearance_theme_dark => '深色';

  @override
  String get settings_appearance_primary_color => '主色调';

  @override
  String get settings_appearance_primary_color_subtitle =>
      '为 Material 3 调色板选择种子颜色';

  @override
  String get settings_appearance_advanced_theming => '高级主题';

  @override
  String get settings_appearance_advanced_theming_subtitle => '针对特定屏幕类型的优化';

  @override
  String get settings_appearance_true_black => '纯黑 (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      '在深色模式下使用纯黑背景以节省 OLED 屏幕电量';

  @override
  String get settings_appearance_custom_hex => '自定义 Hex 颜色';

  @override
  String get settings_appearance_color_hue => '色相';

  @override
  String get settings_appearance_color_saturation => '饱和度';

  @override
  String get settings_appearance_color_brightness => '亮度';

  @override
  String get settings_appearance_custom_hex_helper =>
      '输入 6 位 RGB 或 8 位 ARGB 十六进制颜色代码';

  @override
  String get settings_appearance_font_family => '字体';

  @override
  String get settings_appearance_font_family_subtitle => '选择应用字体';

  @override
  String get settings_appearance_font_system => '系统默认';

  @override
  String get settings_appearance_font_serif => '衬线字体';

  @override
  String get settings_appearance_font_monospace => '等宽字体';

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
  String get settings_appearance_font_size => '全局字体大小';

  @override
  String get settings_appearance_font_size_subtitle => '按比例缩放版式和间距';

  @override
  String get settings_interface_title => '界面设置';

  @override
  String get settings_interface_language => '语言';

  @override
  String get settings_interface_language_subtitle => '覆盖默认系统语言';

  @override
  String get settings_interface_app_language => '应用语言';

  @override
  String get settings_interface_navigation => '导航';

  @override
  String get settings_interface_navigation_subtitle => '全局导航快捷方式的可见性';

  @override
  String get settings_interface_show_random => '显示随机导航按钮';

  @override
  String get settings_interface_show_random_subtitle => '在列表和详情页启用或禁用悬浮随机按钮';

  @override
  String get settings_interface_auto_hide_app_bar => '滚动时隐藏顶部应用栏';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      '向下滚动时隐藏，向上滚动时重新显示。';

  @override
  String get settings_interface_show_scene_metadata_section => '显示场景元数据区块';

  @override
  String get settings_interface_hide_scene_metadata => '默认隐藏场景元数据';

  @override
  String get settings_interface_show_scene_progress => '显示场景播放进度';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      '在场景缩略图下方显示已保存的播放位置。';

  @override
  String get scene_playback_progress => '播放进度';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      '点击“显示元数据”后才显示场景技术元数据。';

  @override
  String get settings_interface_random_scene_filter => '随机场景遵循当前筛选条件';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      '启用后，随机场景导航会使用当前场景筛选条件。';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      '重力控制的方向（主页面）';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      '允许主页面使用设备传感器旋转。全屏视频播放将使用其自己的方向设置。';

  @override
  String get settings_interface_show_edit => '显示编辑按钮';

  @override
  String get settings_interface_show_edit_subtitle => '在场景详情页启用或禁用编辑按钮';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      '在迷你播放器中使用实际场景视频';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      '播放时显示实时场景视频画面，而不是场景截图。';

  @override
  String get details_show_metadata => '显示元数据';

  @override
  String get settings_interface_entity_image_filtering => '实体图像筛选';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      '选择实体图像页面是匹配图像元数据还是关联图库。';

  @override
  String get settings_interface_entity_image_filtering_direct => '直接实体';

  @override
  String get settings_interface_entity_image_filtering_galleries => '关联图库';

  @override
  String get settings_interface_customize_tabs => '自定义标签页';

  @override
  String get settings_interface_customize_tabs_subtitle => '重新排序或隐藏导航菜单项';

  @override
  String get settings_interface_detail_strips => '排列详情页';

  @override
  String get settings_interface_detail_strips_subtitle => '调整各详情页中横向栏目的顺序';

  @override
  String get settings_interface_scenes_layout => '场景布局';

  @override
  String get settings_interface_scenes_layout_subtitle => '场景的默认浏览模式';

  @override
  String get settings_interface_galleries_layout => '图库布局';

  @override
  String get settings_interface_galleries_layout_subtitle => '图库的默认浏览模式';

  @override
  String get settings_interface_max_performer_avatars => '最多显示的演员头像';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      '场景卡上显示的演员头像的最大数量。';

  @override
  String get settings_interface_show_performer_avatars => '显示演员头像';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      '在所有平台的场景卡上显示演员图标。';

  @override
  String get settings_interface_performer_avatar_size => '演员头像大小';

  @override
  String get settings_interface_layout_default => '默认布局';

  @override
  String get settings_interface_layout_default_desc => '选择页面的默认布局';

  @override
  String get settings_interface_layout_grid => '网格';

  @override
  String get settings_interface_layout_tiktok => '无限滚动';

  @override
  String get settings_interface_scene_details_layout => '场景详情布局';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      '宽度足够显示两栏时场景页面的布局。播放器中的影院模式按钮也会更改此设置。';

  @override
  String get settings_interface_scene_details_two_columns => '双栏';

  @override
  String get scene_view_mode_prompt_title => '选择场景浏览方式';

  @override
  String get scene_view_mode_prompt_grid_desc => '以两列网格显示场景。';

  @override
  String get scene_view_mode_prompt_feed_desc => '在无限滑动的信息流中逐个浏览场景。';

  @override
  String get scene_view_mode_prompt_settings_hint => '之后可在 设置 › 界面设置 中更改。';

  @override
  String get onboarding_got_it => '知道了';

  @override
  String get onboarding_gallery_images_title => '浏览图片';

  @override
  String get onboarding_gallery_images_button =>
      '使用图库底部操作栏中的图片按钮，即可在一个列表中查看所有图片。';

  @override
  String get onboarding_gallery_images_button_tv =>
      '选择图库顶部工具栏中的图片按钮，即可在一个列表中查看所有图片。';

  @override
  String get onboarding_gallery_images_details =>
      '演员、工作室和标签页面也会显示一行其图片。选择“查看全部”查看其余图片。';

  @override
  String get onboarding_gallery_images_tabs =>
      '更喜欢图片而不是图库？可在 设置 › 界面 › 自定义标签页 中显示图片标签页。';

  @override
  String get onboarding_grid_title => '浏览场景';

  @override
  String get onboarding_grid_long_press => '长按场景卡片可查看详情和操作。';

  @override
  String get onboarding_feed_title => '使用信息流';

  @override
  String get onboarding_feed_long_press => '长按视频可快进，按住并上滑可进一步加速。';

  @override
  String get onboarding_feed_title_tap => '点击标题可隐藏控件，点击视频可重新显示。';

  @override
  String get onboarding_feed_chevron => '点击向上箭头可显示更多操作。';

  @override
  String get onboarding_details_title => '观看场景';

  @override
  String get onboarding_details_swipe_title => '在标题上左右滑动可切换到上一个或下一个场景。';

  @override
  String get onboarding_image_title => '选择滑动方向';

  @override
  String get settings_develop_reset_onboarding => '重置首次使用提示';

  @override
  String get settings_develop_reset_onboarding_subtitle => '重新显示一次性提示和选项。';

  @override
  String get settings_develop_reset_onboarding_done => '首次使用提示将再次显示。';

  @override
  String get settings_interface_grid_columns => '网格列数';

  @override
  String get settings_interface_image_viewer => '图片查看器';

  @override
  String get settings_interface_image_viewer_subtitle => '配置全屏图片浏览行为';

  @override
  String get settings_interface_swipe_direction => '全屏滑动方向';

  @override
  String get settings_interface_swipe_direction_desc => '选择全屏模式下图片的切换方式';

  @override
  String get settings_interface_swipe_vertical => '垂直';

  @override
  String get settings_interface_swipe_horizontal => '水平';

  @override
  String get settings_interface_waterfall_columns => '瀑布流网格列数';

  @override
  String get settings_interface_performer_layouts_subtitle => '演员的媒体和图库默认设置';

  @override
  String get settings_interface_studio_layouts_subtitle => '制片商的媒体和图库默认设置';

  @override
  String get settings_interface_tag_layouts_subtitle => '标签的媒体和图库默认设置';

  @override
  String get settings_server_title => '服务器设置';

  @override
  String get settings_server_status => '连接状态';

  @override
  String get settings_server_status_subtitle => '与配置服务器的实时连接状态';

  @override
  String get settings_server_details => '服务器详情';

  @override
  String get settings_server_details_subtitle => '配置端点和身份验证方式';

  @override
  String get settings_server_url => 'Stash 地址';

  @override
  String get settings_server_url_helper =>
      '输入 Stash 服务器的 URL。如果配置了自定义路径，请在此处包含它。';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => '登录失败';

  @override
  String get settings_server_auth_method => '身份验证方式';

  @override
  String get settings_server_allow_self_signed => '允许自签名 HTTPS 证书';

  @override
  String get settings_server_auth_apikey => 'API 密钥';

  @override
  String get settings_server_auth_password => '用户名和密码';

  @override
  String get settings_server_auth_password_desc => '推荐：使用您的 Stash 用户名/密码会话。';

  @override
  String get settings_server_auth_apikey_desc => '使用 API 密钥进行静态令牌身份验证。';

  @override
  String get settings_server_username => '用户名';

  @override
  String get settings_server_password => '密码';

  @override
  String get settings_server_login_test => '登录并测试';

  @override
  String get settings_server_test => '测试连接';

  @override
  String get settings_server_logout => '退出登录';

  @override
  String get settings_server_clear => '清除设置';

  @override
  String settings_server_connected(String version) {
    return '已连接 (Stash $version)';
  }

  @override
  String get settings_server_checking => '正在检查连接...';

  @override
  String settings_server_failed(String error) {
    return '失败：$error';
  }

  @override
  String get settings_server_invalid_url => '无效的服务器 URL';

  @override
  String get settings_server_resolve_error => '无法解析服务器 URL。请检查主机、端口和凭据。';

  @override
  String get settings_server_logout_confirm => '已退出登录并清除 Cookie。';

  @override
  String get settings_server_profile_add => '添加配置文件';

  @override
  String get settings_server_profile_edit => '编辑配置文件';

  @override
  String get settings_server_profile_name => '配置文件名称';

  @override
  String get settings_server_profile_delete => '删除配置文件';

  @override
  String get settings_server_profile_delete_confirm => '您确定要删除此配置文件吗？此操作无法撤销。';

  @override
  String get settings_server_profile_active => '激活';

  @override
  String get settings_server_timeout => '请求超时';

  @override
  String get settings_server_timeout_subtitle =>
      '等待服务器响应的时间。如果服务器较慢导致页面无法加载，请调高此值。';

  @override
  String get settings_server_redirect_check => '检查视频重定向';

  @override
  String get settings_server_redirect_check_subtitle =>
      '打开视频前，检查其地址是否会跳转到其他网站，避免将您的登录凭据发送到那里。关闭后视频启动更快，但请仅在信任服务器的跳转目标时关闭。';

  @override
  String get settings_server_profile_empty => '未配置服务器配置文件';

  @override
  String get settings_server_profiles => '服务器配置文件';

  @override
  String get settings_server_profiles_subtitle => '管理多个 Stash 服务器连接';

  @override
  String get settings_server_auth_status_logging_in => '身份验证状态：正在登录...';

  @override
  String get settings_server_auth_status_logged_in => '身份验证状态：已登录';

  @override
  String get settings_server_auth_status_logged_out => '身份验证状态：已登出';

  @override
  String get settings_playback_title => '播放设置';

  @override
  String get settings_playback_behavior => '播放行为';

  @override
  String get settings_playback_behavior_subtitle => '默认播放和后台处理';

  @override
  String get settings_playback_feed_random => '从随机位置开始播放Feed';

  @override
  String get settings_playback_feed_random_subtitle =>
      '在Feed模式下播放场景时，从视频长度的0%到90%之间的随机位置开始播放';

  @override
  String get settings_playback_resume_position => '从上次播放位置恢复';

  @override
  String get settings_playback_resume_position_subtitle =>
      '打开视频时，自动从上次中断的地方继续播放';

  @override
  String get settings_playback_controls_auto_hide => '播放器控件自动隐藏延迟';

  @override
  String get settings_playback_controls_auto_hide_subtitle => '视频播放时控件保持可见的时长。';

  @override
  String get settings_playback_timeout => '视频流超时';

  @override
  String get settings_playback_timeout_subtitle =>
      '等待服务器发送视频数据的时间。如果服务器较慢导致视频无法开始播放，请调高此值。从下一个打开的视频起生效。';

  @override
  String get settings_playback_swipe_seek => '滑动跳转灵敏度';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      '在视频上滑动或拖动时跳转的距离。数值越大，跳转越远。';

  @override
  String get settings_playback_end_behavior => '播放结束时的行为';

  @override
  String get settings_playback_end_behavior_subtitle => '当前视频播放结束时的操作';

  @override
  String get settings_playback_end_behavior_stop => '停止';

  @override
  String get settings_playback_end_behavior_loop => '循环播放当前场景';

  @override
  String get settings_playback_end_behavior_next => '播放下一个场景';

  @override
  String get settings_playback_autoplay => '自动播放下一个场景';

  @override
  String get settings_playback_autoplay_subtitle => '当前播放结束时自动播放下一个场景';

  @override
  String get settings_playback_background => '后台播放';

  @override
  String get settings_playback_background_subtitle => '应用在后台时继续播放视频音频';

  @override
  String get settings_playback_audio_focus => '其他应用播放媒体时暂停';

  @override
  String get settings_playback_audio_focus_subtitle =>
      '当其他应用获取音频焦点时暂停 StashFlow。关闭后允许同时播放。';

  @override
  String get settings_playback_system_controls => '系统媒体控件';

  @override
  String get settings_playback_system_controls_subtitle =>
      '在通知栏和锁屏显示播放控件，并响应耳机按键。关闭后 Android 可能会停止后台播放。';

  @override
  String get settings_playback_auto_pip => '离开时画中画';

  @override
  String get settings_playback_auto_pip_subtitle =>
      '播放场景时离开 StashFlow，会在画中画窗口中继续观看。返回后恢复到之前所在的页面。';

  @override
  String get settings_playback_subtitles => '字幕设置';

  @override
  String get settings_playback_subtitles_subtitle => '自动加载和外观';

  @override
  String get settings_playback_subtitle_lang => '默认字幕语言';

  @override
  String get player_stream_resolution => '分辨率';

  @override
  String get player_stream_original => '原画';

  @override
  String get player_stream_source => '串流来源';

  @override
  String get player_stream_direct => '直连';

  @override
  String get settings_playback_stream_source => '默认串流来源';

  @override
  String get settings_playback_stream_source_subtitle => '开始播放时使用；不可用时回退到直连';

  @override
  String get settings_playback_stream_resolution => '默认分辨率';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      '用于转码来源；不可用时使用较低的分辨率';

  @override
  String get settings_playback_subtitle_lang_subtitle => '如果可用则自动加载';

  @override
  String get settings_playback_subtitle_size => '字幕字体大小';

  @override
  String get settings_playback_subtitle_pos => '字幕垂直位置';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '距离底部 $percent%';
  }

  @override
  String get settings_playback_subtitle_align => '字幕文本对齐';

  @override
  String get settings_playback_subtitle_align_subtitle => '多行字幕的对齐方式';

  @override
  String get settings_playback_seek_double_tap => '双击左/右侧快进/快退 10 秒';

  @override
  String get settings_playback_seek_drag => '拖动时间轴进行快进/快退';

  @override
  String get settings_playback_gravity_orientation => '重力控制的方向';

  @override
  String get settings_playback_open_fullscreen => '以全屏模式打开场景';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      '以全屏模式打开所选和随机场景。上一个和下一个场景会保持当前视图。';

  @override
  String get settings_playback_controls_layout => '播放器控件';

  @override
  String get settings_playback_controls_layout_subtitle =>
      '选择显示哪些播放器按钮、它们的顺序和位置';

  @override
  String get settings_playback_controls_inline => '内嵌';

  @override
  String get settings_playback_controls_fullscreen => '全屏';

  @override
  String get settings_playback_controls_bottom => '底部栏';

  @override
  String get settings_playback_controls_top_right => '右上角';

  @override
  String get player_control_playlist => '播放列表';

  @override
  String get player_control_theater => '影院模式';

  @override
  String get scene_details_pull_fullscreen => '下拉进入全屏';

  @override
  String get scene_details_release_fullscreen => '松开进入全屏';

  @override
  String get player_control_volume => '音量';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      '允许使用设备传感器在匹配的方向之间旋转（例如：左右翻转横向）。';

  @override
  String get settings_playback_subtitle_lang_none_disabled => '无（禁用）';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one => '自动（仅有一个时）';

  @override
  String get settings_playback_subtitle_lang_english => '英语';

  @override
  String get settings_playback_subtitle_lang_chinese => '中文';

  @override
  String get settings_playback_subtitle_lang_german => '德语';

  @override
  String get settings_playback_subtitle_lang_french => '法语';

  @override
  String get settings_playback_subtitle_lang_spanish => '西班牙语';

  @override
  String get settings_playback_subtitle_lang_italian => '意大利语';

  @override
  String get settings_playback_subtitle_lang_japanese => '日语';

  @override
  String get settings_playback_subtitle_lang_korean => '韩语';

  @override
  String get settings_playback_subtitle_align_left => '左对齐';

  @override
  String get settings_playback_subtitle_align_center => '居中';

  @override
  String get settings_playback_subtitle_align_right => '右对齐';

  @override
  String get settings_support_title => '支持';

  @override
  String get settings_support_diagnostics => '诊断和项目信息';

  @override
  String get settings_support_diagnostics_subtitle => '在需要帮助时打开运行日志或跳转到存储库。';

  @override
  String get settings_support_update_available => '有可用更新';

  @override
  String get settings_support_update_available_subtitle => 'GitHub 上有新版本可用';

  @override
  String settings_support_update_to(String version) {
    return '更新至 $version';
  }

  @override
  String get settings_support_update_to_subtitle => '新功能和改进正等着您。';

  @override
  String get settings_support_update_channel => '更新通道';

  @override
  String get settings_support_update_channel_subtitle => '内置版本检查所跟随的发布版本';

  @override
  String get settings_support_update_channel_stable => '稳定版';

  @override
  String get settings_support_update_channel_nightly => '每夜版';

  @override
  String get settings_develop_force_update_dialog => '启动时始终显示更新对话框';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      '即使已是最新版本，每次启动时也显示更新对话框';

  @override
  String get settings_support_about => '关于';

  @override
  String get settings_support_about_subtitle => '项目和源代码信息';

  @override
  String get settings_support_version => '版本';

  @override
  String get settings_support_version_loading => '正在加载版本信息...';

  @override
  String get settings_support_version_unavailable => '版本信息不可用';

  @override
  String get settings_support_github => 'GitHub 存储库';

  @override
  String get settings_support_github_subtitle => '查看源代码并报告问题';

  @override
  String get settings_support_github_error => '无法打开 GitHub 链接';

  @override
  String get settings_support_issues => '报告问题';

  @override
  String get settings_support_issues_subtitle => '通过报告错误帮助改进 StashFlow';

  @override
  String get settings_develop_title => '开发';

  @override
  String get settings_develop_enable_logging => '启用调试日志';

  @override
  String get settings_develop_enable_logging_subtitle => '记录应用日志以供排查问题';

  @override
  String get settings_develop_save_error_logs => '服务器出错时自动保存日志';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      '将错误发生前的日志保存到安全存储，仅保留最新的 20 份。需要启用调试日志。';

  @override
  String get settings_develop_clear_error_logs => '清除已保存的服务器错误日志';

  @override
  String get settings_develop_clear_error_logs_subtitle => '从安全存储中删除所有已保存的日志。';

  @override
  String get settings_develop_clear_error_logs_done => '已清除保存的日志。';

  @override
  String get settings_develop_clear_error_logs_failed => '无法清除已保存的日志。';

  @override
  String get settings_develop_error_log_lines => '保存错误前的行数';

  @override
  String get settings_develop_saved_error_logs => '已保存的服务器错误日志';

  @override
  String get settings_develop_no_saved_error_logs => '没有已保存的服务器错误日志。';

  @override
  String get settings_develop_saved_error_logs_failed => '无法读取已保存的日志。';

  @override
  String get settings_develop_diagnostics => '诊断工具';

  @override
  String get settings_develop_diagnostics_subtitle => '故障排除和性能';

  @override
  String get settings_develop_video_debug => '显示视频调试信息';

  @override
  String get settings_develop_video_debug_subtitle => '在视频播放器上以叠加层形式显示技术播放详情。';

  @override
  String get settings_develop_log_viewer => '调试日志查看器';

  @override
  String get settings_develop_log_viewer_subtitle => '打开应用内日志的实时视图。';

  @override
  String get settings_develop_logs_copied => '日志已复制到剪贴板';

  @override
  String get settings_develop_no_logs => '尚无日志。与应用交互以捕获日志。';

  @override
  String get settings_server_auth_basic => '基础认证';

  @override
  String get settings_server_auth_bearer => 'Bearer 令牌';

  @override
  String get settings_server_auth_basic_desc =>
      '发送 \'Authorization: Basic <base64(user:pass)>\' 请求头。';

  @override
  String get settings_server_auth_bearer_desc =>
      '发送 \'Authorization: Bearer <token>\' 请求头。';

  @override
  String get common_edit => '编辑';

  @override
  String get common_resolution => '分辨率';

  @override
  String get common_orientation => '方向';

  @override
  String get common_landscape => '横向';

  @override
  String get common_portrait => '纵向';

  @override
  String get common_square => '正方形';

  @override
  String get performers_filter_saved => '筛选首选项已保存为默认值';

  @override
  String get images_title => '图片';

  @override
  String get images_filter_title => '筛选图片';

  @override
  String get images_filter_saved => '筛选偏好已保存为默认设置';

  @override
  String get images_sort_title => '对图片排序';

  @override
  String get images_sort_saved => '排序首选项已保存为默认值';

  @override
  String get image_rating_updated => '图片评分已更新。';

  @override
  String get gallery_rating_updated => '图库评分已更新。';

  @override
  String get common_image => '图片';

  @override
  String get common_gallery => '图库';

  @override
  String get images_gallery_rating_unavailable => '图库评分仅在浏览图库时可用。';

  @override
  String images_rating(String rating) {
    return '评分：$rating / 5';
  }

  @override
  String get images_filtered_by_gallery => '按图库筛选';

  @override
  String get images_slideshow_need_two => '幻灯片放映至少需要 2 张图片。';

  @override
  String get images_slideshow_start_title => '开始幻灯片放映';

  @override
  String images_slideshow_interval(num seconds) {
    return '间隔：${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return '过渡：${ms}ms';
  }

  @override
  String get common_forward => '前进';

  @override
  String get common_backward => '后退';

  @override
  String get images_slideshow_loop_title => '循环幻灯片放映';

  @override
  String get common_cancel => '取消';

  @override
  String get common_start => '开始';

  @override
  String get common_done => '完成';

  @override
  String get settings_keybind_assign_shortcut => '分配快捷键';

  @override
  String get settings_keybind_press_any => '按任意键组合...';

  @override
  String get scenes_select_tags => '选择标签';

  @override
  String get scenes_no_scrapers => '没有可用的抓取器';

  @override
  String get scenes_select_scraper => '选择抓取器';

  @override
  String get scenes_no_results_found => '未找到结果';

  @override
  String get scenes_select_result => '选择结果';

  @override
  String scenes_scrape_failed(String error) {
    return '抓取失败：$error';
  }

  @override
  String get scenes_updated_successfully => '场景更新成功';

  @override
  String scenes_update_failed(String error) {
    return '场景更新失败：$error';
  }

  @override
  String get scenes_edit_title => '编辑场景';

  @override
  String get scenes_field_studio => '制片商';

  @override
  String get scenes_field_tags => '标签';

  @override
  String get scenes_field_urls => '链接';

  @override
  String get scenes_edit_performer => '编辑演员';

  @override
  String get scenes_edit_studio => '编辑制片商';

  @override
  String get common_no_title => '无标题';

  @override
  String get scenes_select_studio => '选择制片商';

  @override
  String get scenes_select_performers => '选择演员';

  @override
  String get scenes_unmatched_scraped_tags => '未匹配的抓取标签';

  @override
  String get scenes_unmatched_scraped_performers => '未匹配的抓取演员';

  @override
  String get scenes_no_matching_performer_found => '在库中未找到匹配的演员';

  @override
  String get common_unknown => '未知';

  @override
  String scenes_studio_id_prefix(String id) {
    return '制片商 ID：$id';
  }

  @override
  String get tags_search_placeholder => '搜索标签...';

  @override
  String get scenes_duration_short => '< 5分钟';

  @override
  String get scenes_duration_medium => '5-20分钟';

  @override
  String get scenes_duration_long => '> 20分钟';

  @override
  String get details_scene_fingerprint_query => '场景指纹查询';

  @override
  String get scenes_available_scrapers => '可用抓取器';

  @override
  String get scrape_results_existing => '已存在';

  @override
  String get scrape_results_scraped => '已抓取';

  @override
  String get stats_refresh_statistics => '刷新统计数据';

  @override
  String get stats_library_stats => '图书馆统计';

  @override
  String get stats_stash_glance => '您的藏品一目了然';

  @override
  String get stats_content => '内容';

  @override
  String get stats_organization => '组织';

  @override
  String get stats_activity => '活动';

  @override
  String get stats_scenes => '场景';

  @override
  String get stats_galleries => '图库';

  @override
  String get stats_performers => '演员';

  @override
  String get stats_studios => '制片商';

  @override
  String get stats_groups => '团体';

  @override
  String get stats_tags => '标签';

  @override
  String get stats_total_plays => '总播放次数';

  @override
  String stats_unique_items(int count) {
    return '$count 个唯一项目';
  }

  @override
  String get stats_total_o_count => '总 O 计数';

  @override
  String get cast_airplay_pairing => '隔空播放配对';

  @override
  String get cast_enter_pin => '输入电视上显示的 4 位 PIN 码';

  @override
  String get cast_pair => '配对';

  @override
  String cast_connecting_to(String deviceName) {
    return '正在连接到 $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return '正在投放到 $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return '配对失败：$error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return '投放失败：$error';
  }

  @override
  String get cast_searching => '正在搜索设备...';

  @override
  String get cast_cast_to_device => '投射到设备';

  @override
  String get settings_storage_images => '图片';

  @override
  String get settings_storage_videos => '视频';

  @override
  String get settings_storage_database => '数据库';

  @override
  String get settings_storage_clearing_image => '正在清除图像缓存...';

  @override
  String get settings_storage_clearing_video => '清除视频缓存...';

  @override
  String get settings_storage_clearing_database => '清除数据库缓存...';

  @override
  String get settings_storage_cleared_image => '图像缓存已清除';

  @override
  String get settings_storage_cleared_video => '视频缓存已清除';

  @override
  String get settings_storage_cleared_database => '数据库缓存已清除';

  @override
  String get settings_storage_clear => '清除';

  @override
  String get settings_storage_error_loading => '加载尺寸时出错';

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
  String get settings_storage_unlimited => '无限';

  @override
  String get settings_storage_limits => '限制';

  @override
  String get settings_storage_limits_subtitle => '设置最大缓存大小';

  @override
  String get settings_storage_max_image_cache => '最大图像缓存 (MB)';

  @override
  String get settings_storage_max_video_cache => '最大视频缓存 (MB)';

  @override
  String get settings_storage => '存储与缓存';

  @override
  String get settings_storage_usage => '存储占用';

  @override
  String get settings_storage_usage_subtitle => '当前缓存占用空间';

  @override
  String get settings_storage_subtitle => '管理本地缓存和存储限制';

  @override
  String get performers_field_name => '姓名';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => '详情';

  @override
  String get performers_field_birth_year => '出生年份';

  @override
  String get performers_field_age => '年龄';

  @override
  String get performers_field_death_year => '去世年份';

  @override
  String get performers_field_scene_count => '场景数';

  @override
  String get performers_field_image_count => '图片数';

  @override
  String get performers_field_gallery_count => '图库数';

  @override
  String get performers_field_play_count => '播放次数';

  @override
  String get performers_field_o_counter => 'O-计数器';

  @override
  String get performers_field_tag_count => '标签数';

  @override
  String get performers_field_created_at => '创建于';

  @override
  String get performers_field_updated_at => '更新于';

  @override
  String get galleries_field_title => '标题';

  @override
  String get galleries_field_details => '详情';

  @override
  String get galleries_field_date => '日期';

  @override
  String get galleries_field_performer_age => '演员年龄';

  @override
  String get galleries_field_performer_count => '演员人数';

  @override
  String get galleries_field_tag_count => '标签数';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => '路径';

  @override
  String get galleries_field_checksum => '校验和';

  @override
  String get galleries_field_image_count => '图片数';

  @override
  String get galleries_field_file_count => '文件数';

  @override
  String get galleries_field_created_at => '创建于';

  @override
  String get galleries_field_updated_at => '更新于';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => '标题';

  @override
  String get images_field_details => '详情';

  @override
  String get images_field_path => '路径';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => '文件数';

  @override
  String get images_field_o_counter => 'O-计数器';

  @override
  String get studios_field_name => '名称';

  @override
  String get studios_field_details => '详情';

  @override
  String get studios_field_aliases => '别名';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => '标签数';

  @override
  String get studios_field_scene_count => '场景数';

  @override
  String get studios_field_image_count => '图片数';

  @override
  String get studios_field_gallery_count => '图库数';

  @override
  String get studios_field_sub_studio_count => '下级制片商数量';

  @override
  String get studios_field_created_at => '创建于';

  @override
  String get studios_field_updated_at => '更新于';

  @override
  String get scenes_field_performer_age => '演员年龄';

  @override
  String get scenes_field_performer_count => '演员人数';

  @override
  String get scenes_field_tag_count => '标签数';

  @override
  String get scenes_field_code => '代码';

  @override
  String get scenes_field_details => '详情';

  @override
  String get scenes_field_director => '导演';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => '日期';

  @override
  String get scenes_field_path => '路径';

  @override
  String get scenes_field_captions => '字幕';

  @override
  String get scenes_field_duration => '时长（秒）';

  @override
  String get scenes_field_bitrate => '比特率';

  @override
  String get scenes_field_video_codec => '视频编码';

  @override
  String get scenes_field_audio_codec => '音频编码';

  @override
  String get scenes_field_framerate => '帧率';

  @override
  String get scenes_field_file_count => '文件数';

  @override
  String get scenes_field_play_count => '播放次数';

  @override
  String get scenes_field_play_duration => '播放时长';

  @override
  String get scenes_field_o_counter => 'O-计数器';

  @override
  String get scenes_field_last_played_at => '最后播放于';

  @override
  String get scenes_field_resume_time => '恢复时间';

  @override
  String get scenes_field_interactive_speed => '交互速度';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID 数量';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => '校验和';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => '创建于';

  @override
  String get scenes_field_updated_at => '更新于';

  @override
  String get cast_stopped_resuming_locally => '投放已停止，在本地恢复播放';

  @override
  String get cast_stop_casting => '停止投放';

  @override
  String get cast_cast => '投放';

  @override
  String get common_add => '添加';

  @override
  String get common_remove => '移除';

  @override
  String get common_clear => '清除';

  @override
  String get common_download => '下载';

  @override
  String get common_star => '收藏';

  @override
  String get settings_interface_card_title_font_size => '卡片标题字体大小';

  @override
  String get common_hint_date => 'YYYY-MM-DD';

  @override
  String get common_hint_url => 'https://...';

  @override
  String get common_hint_hex => 'FF0F766E';

  @override
  String common_px(int value) {
    return '$value 像素';
  }

  @override
  String common_pt(int value) {
    return '$value 点';
  }

  @override
  String common_percent(int value) {
    return '$value%';
  }

  @override
  String get saving_video => '正在保存到相册...';

  @override
  String get saved_to_album => '已保存到 StashFlow 相册';

  @override
  String gallery_error(String message) {
    return '相册错误：$message';
  }

  @override
  String failed_to_save(String error) {
    return '保存失败：$error';
  }

  @override
  String get saving_image => '正在保存图片...';

  @override
  String common_select(String label) {
    return '选择 $label';
  }

  @override
  String common_saved_to(String path) {
    return '保存至 $path';
  }

  @override
  String get recent_searches => '最近搜索';

  @override
  String get initializing_player => '正在初始化播放器...';

  @override
  String get sort_scenes => '排序场景';

  @override
  String get failed_to_load_tap_to_retry => '加载失败。点击重试。';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      '您想访问发布页面下载吗？';

  @override
  String get to_get_started_configure_stash_server =>
      '要开始使用，您需要配置您的 Stash 服务器连接详细信息。';

  @override
  String get loading => '加载中';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => '演员筛选';

  @override
  String get update_download_install_prompt => '立即下载并安装，或打开发布页面查看详情。';

  @override
  String get update_download_and_install => '下载并安装';

  @override
  String get update_downloading => '正在下载更新…';

  @override
  String update_downloading_progress(int percent) {
    return '正在下载更新… $percent%';
  }

  @override
  String get update_ready_to_install => '更新已准备好安装。';

  @override
  String get update_install => '安装';

  @override
  String get update_install_permission_required =>
      '请允许 StashFlow 安装未知应用，然后返回此处继续。';

  @override
  String get update_download_failed => '无法下载更新。请检查网络连接后重试。';

  @override
  String get update_install_failed => '无法打开系统安装程序。';

  @override
  String update_available(String version) {
    return 'StashFlow 的新版本（$version）已发布。';
  }

  @override
  String details_failed_update_favorite(String error) {
    return '更新收藏失败：$error';
  }

  @override
  String get scene_info_id => '场景ID';

  @override
  String get scene_info_original_file_path => '原始文件路径';

  @override
  String get scene_info_resume_time => '恢复时间';

  @override
  String get scene_info_play_duration => '播放时长';

  @override
  String get scene_info_urls => '网址';

  @override
  String get scene_info_resolution => '分辨率';

  @override
  String get scene_info_bitrate => '比特率';

  @override
  String get scene_info_frame_rate => '帧率';

  @override
  String get scene_info_format => '格式';

  @override
  String get scene_info_video_codec => '视频编解码器';

  @override
  String get scene_info_audio_codec => '音频编解码器';

  @override
  String get scene_info_stream => '流';

  @override
  String get scene_info_preview => '预览';

  @override
  String get scene_info_preview_unavailable => '预览视频不可用';

  @override
  String get scene_info_screenshot => '截屏';

  @override
  String get scene_info_cover => '封面';

  @override
  String get scene_info_caption => '标题';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => '预览图';

  @override
  String get scene_info_technical => '技术信息';

  @override
  String scene_studio_id(String id) {
    return 'ID：$id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 星星',
      one: '1 星',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow 启动失败';

  @override
  String get main_startup_failed_desc => '在应用程序完成初始化之前启动服务失败。检查诊断后重新启动应用程序。';

  @override
  String common_searching_for(String query) {
    return '正在搜索：“$query”';
  }

  @override
  String get cast_device => '设备';

  @override
  String get auth_enter_passcode => '输入您的密码以继续。';

  @override
  String get auth_unlock => '解锁';

  @override
  String get auth_incorrect_passcode => '密码不正确';

  @override
  String get auth_app_locked => '应用程序已锁定';

  @override
  String get settings_security_passcode => '密码';

  @override
  String get settings_security_passcode_configured => '已配置';

  @override
  String get settings_security_passcode_not_configured => '未配置';

  @override
  String get settings_security_passcode_saved => '密码已保存';

  @override
  String get settings_security_passcode_removed => '密码已删除';

  @override
  String get settings_security_enable_app_lock => '启用应用程序锁定';

  @override
  String get settings_security_enable_app_lock_subtitle => '应用程序恢复/启动时需要密码。';

  @override
  String get settings_security_lock_on_launch => '锁定应用程序启动';

  @override
  String get settings_security_lock_on_launch_subtitle => '应用程序打开时立即询问密码。';

  @override
  String get settings_security_biometric_unlock => '使用生物识别解锁';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      '使用指纹或面部解锁。密码仍可作为备用方式。';

  @override
  String get auth_use_biometrics => '使用生物识别';

  @override
  String get auth_biometric_reason => '解锁 StashFlow';

  @override
  String get settings_security_background_lock_timer => '后台锁定定时器';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      '应用程序在锁定之前可以在后台停留多长时间。';

  @override
  String get settings_security_recents_preview => '最近任务预览';

  @override
  String get settings_security_recents_preview_subtitle =>
      'StashFlow 在 Android 最近任务界面中的显示方式。';

  @override
  String get settings_security_recents_hidden => '隐藏';

  @override
  String get settings_security_recents_blurred => '模糊';

  @override
  String get settings_security_recents_normal => '正常';

  @override
  String get settings_security_set_passcode => '设置密码';

  @override
  String get settings_security_passcode_prompt => '密码（4–8 位数字）';

  @override
  String get settings_security_confirm_passcode => '确认';

  @override
  String get settings_security_error_numeric => '仅使用 4–8 位数字。';

  @override
  String get settings_security_error_mismatch => '密码不匹配。';

  @override
  String get common_change => '改变';

  @override
  String get common_set => '设置';

  @override
  String get common_immediately => '立即';

  @override
  String common_sec(int value) {
    return '$value 秒';
  }

  @override
  String common_min(int value) {
    return '$value 分钟';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => '安全';

  @override
  String get settings_security_subtitle => '应用锁和密码设置';

  @override
  String get settings_security_app_lock => '应用锁';

  @override
  String get settings_security_app_lock_subtitle => '应用转入后台后，需使用密码才能访问。';

  @override
  String get common_saved_filters => '已保存的筛选';

  @override
  String get tools => '工具';

  @override
  String get tools_section_subtitle => '场景的维护和元数据工作流。';

  @override
  String get tools_scene_deduplication_subtitle => '查找并管理重复场景。';

  @override
  String get tools_scene_tagger_subtitle => '使用 Stash-box 抓取当前场景页面。';

  @override
  String get preset_deleted => '预设已删除';

  @override
  String get delete_preset => '删除预设';

  @override
  String get common_delete => '删除';

  @override
  String get save_preset => '保存预设';

  @override
  String get no_saved_presets => '没有保存的预设';

  @override
  String get scene_tagger => '场景标注';

  @override
  String get scene_tagger_current_page => '当前页';

  @override
  String get scene_tagger_random_unorganized => '随机未整理场景';

  @override
  String get scene_tagger_hide_unmatched => '隐藏未匹配的场景';

  @override
  String scene_tagger_create_performers(String names) {
    return '应用时创建未匹配的演员：$names';
  }

  @override
  String get scene_tagger_status => '状态';

  @override
  String get scene_tagger_no_match => '未找到匹配项';

  @override
  String get scene_tool_scroll_for_more => '向下滚动查看更多设置';

  @override
  String get page_size => '每页数量';

  @override
  String get mode => '模式';

  @override
  String get sort => '排序';

  @override
  String get desc => '降序';

  @override
  String get asc => '升序';

  @override
  String get filter => '筛选';

  @override
  String get load_preset => '加载预设';

  @override
  String get preset => '预设';

  @override
  String get stash_box_scraper => 'Stash Box 抓取器';

  @override
  String get start_tagging => '开始标注';

  @override
  String get stop => '停止';

  @override
  String get open_scene => '打开场景';

  @override
  String get skip => '跳过';

  @override
  String get apply => '应用';

  @override
  String get selected => '已选择';

  @override
  String get select => '选择';

  @override
  String get preview => '预览';

  @override
  String get delete_scene => '删除场景';

  @override
  String get metadata_only => '仅元数据';

  @override
  String get files => '文件';

  @override
  String get scene_deleted => '场景已删除';

  @override
  String get delete_metadata => '删除元数据';

  @override
  String get delete_files => '删除文件';

  @override
  String get scene_deduplication => '场景去重';

  @override
  String get no_duplicates_found => '没有发现重复项。';

  @override
  String get search_accuracy => '搜索准确率';

  @override
  String get duration_difference => '时长差异';

  @override
  String get only_select_matching_codecs => '仅选择匹配的编解码器';

  @override
  String get select_scenes => '选择场景';

  @override
  String get all_but_largest_resolution => '除最大分辨率外的所有分辨率';

  @override
  String get all_but_largest_file => '除最大文件外的所有文件';

  @override
  String get all_but_oldest => '除最旧项外全部';

  @override
  String get all_but_youngest => '除最新项外全部';

  @override
  String get select_none => '取消全选';

  @override
  String get merge => '合并';

  @override
  String get previous_page => '上一页';

  @override
  String get next_page => '下一页';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return '第 $page 页，共 $totalPages 页';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return '结果 $index / $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '删除“$name”？此操作无法撤销。';
  }

  @override
  String get enter_preset_name => '输入预设名称';

  @override
  String get delete_scene_confirm => '您确定要删除该场景吗？';

  @override
  String delete_selected_count(int selectedCount) {
    return '删除所选内容 ($selectedCount)';
  }

  @override
  String get saved_presets => '已保存的预设';

  @override
  String get current_settings => '当前设置';

  @override
  String get available_presets => '可用预设';

  @override
  String get existing_names_are_overwritten => '已有名称将被覆盖';

  @override
  String get active_settings_saved_server => '当前生效的设置将保存到服务器。';

  @override
  String failed_to_save_filter(String error) {
    return '无法保存筛选器：$error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return '无法删除预设：$error';
  }

  @override
  String sort_label(String sortLabel) {
    return '排序：$sortLabel';
  }

  @override
  String filters_count(int count) {
    return '筛选器：$count';
  }

  @override
  String search_label(String query) {
    return '搜索：$query';
  }

  @override
  String failed_to_load_presets(String error) {
    return '无法加载预设：$error';
  }

  @override
  String saved_item(String item) {
    return '已保存 $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return '无法加载 Stash Box：$error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '删除 $count 个场景？';
  }

  @override
  String get delete_scenes_help => '选择仅删除 Stash 元数据，还是同时删除场景文件及其生成的辅助文件。';

  @override
  String deleted_n_scenes(int count) {
    return '已删除 $count 个场景';
  }

  @override
  String delete_failed_error(String error) {
    return '删除失败：$error';
  }

  @override
  String get configuration => '配置';

  @override
  String missing_phashes_for_scenes(int count) {
    return '$count 个场景缺少感知哈希。请运行感知哈希生成任务。';
  }

  @override
  String get merge_editing_not_wired => 'StashFlow 尚未支持合并编辑。';

  @override
  String duplicate_sets_count(int count) {
    return '$count 组重复项';
  }

  @override
  String duplicate_set_number(int number) {
    return '重复组 $number';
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
      other: '$countString 个标签',
      zero: '无标签',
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
      other: '$countString 个分组',
      zero: '无分组',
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
      other: '$countString 个标记',
      zero: '无标记',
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
      other: '$countString 个图库',
      zero: '无图库',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '已检查 $checked 项 • $matches 个匹配';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '本页 $count 个场景';
  }

  @override
  String get no_matched_scenes_yet => '还没有匹配到的场景。';

  @override
  String get no_scenes_match_configuration => '没有场景符合此配置。';

  @override
  String scene_tagger_checked_count(int count) {
    return '已检查 $count 项';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => '长按查看资料库统计';

  @override
  String get scene_details_marker_created => '标记已创建';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return '无法创建标记：$error';
  }

  @override
  String get scene_details_delete_marker_title => '删除标记';

  @override
  String scene_details_delete_marker_content(String title) {
    return '删除标记“$title”吗？';
  }

  @override
  String get scene_details_marker_deleted => '标记已删除';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return '无法删除标记：$error';
  }

  @override
  String get scene_details_add_marker => '添加标记';

  @override
  String get scene_details_create_marker => '创建';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return '删除标记 $title';
  }

  @override
  String get scenes_page_markers_tooltip => '标记';

  @override
  String get auto_marker_name => '标记名称';

  @override
  String get auto_missing_field => '缺失字段';

  @override
  String get filter_markers_title => '筛选标记';

  @override
  String get marker_title => '标记';

  @override
  String get duration_title => '时长';

  @override
  String get scene_title => '场景';

  @override
  String get dates_title => '日期';

  @override
  String get created_at_title => '创建于';

  @override
  String get updated_at_title => '更新于';

  @override
  String get scene_date_title => '场景日期';

  @override
  String get scene_created_at_title => '场景创建于';

  @override
  String get scene_updated_at_title => '场景更新于';

  @override
  String get organized_title => '已整理';

  @override
  String get interactive_title => '互动';

  @override
  String get scraped_metadata_title => '抓取的元数据';

  @override
  String get local_scene_title => '本地场景';

  @override
  String get sort_markers_title => '对标记进行排序';

  @override
  String get markers_title => '标记';

  @override
  String get sub_group_count_title => '子组计数';

  @override
  String get markers_browsing_mode_subtitle => '标记的默认浏览模式';

  @override
  String get stats_subtitle_0_gb => '0.00GB';

  @override
  String get stats_subtitle_0_unique_items => '0 件独特物品';

  @override
  String get markers_search_hint => '搜索标记';

  @override
  String get tags_title => '标签';

  @override
  String get scenes_title => '场景';

  @override
  String get settings_config_backup_title => '应用配置';

  @override
  String get settings_config_backup_subtitle => '保存或替换用户可见的设置和服务器配置文件';

  @override
  String get settings_config_export => '保存配置';

  @override
  String get settings_config_import => '导入配置';

  @override
  String get settings_config_include_credentials => '以明文包含凭据';

  @override
  String get settings_config_credentials_warning =>
      '任何拥有此文件的人都可以读取你的服务器凭据和应用锁密码。';

  @override
  String get settings_config_exported => '配置已保存';

  @override
  String get settings_config_import_title => '替换应用配置？';

  @override
  String settings_config_import_summary(int profileCount) {
    return '此文件包含 $profileCount 个服务器配置文件。导入将替换当前所有用户可见的设置和配置。';
  }

  @override
  String get settings_config_import_confirm => '替换配置';

  @override
  String get settings_config_imported => '配置已导入。重启应用以应用所有设置。';

  @override
  String get settings_config_invalid => '配置文件无效或不受支持。';

  @override
  String get settings_config_plaintext_label => '凭据将以可读文本形式存储在导出的文件中。';

  @override
  String get scenes_field_production_date => '制作日期';

  @override
  String get sort_o_count_all => '高潮次数（含下属制片商）';

  @override
  String get sort_performers_count_all => '演员数量（含下属制片商）';

  @override
  String get sort_scene_marker_count => '场景标记数量';

  @override
  String get sort_sub_group_description => '子集合说明';

  @override
  String get sort_sub_group_order => '子集合排序';

  @override
  String get sort_scene_id => '场景 ID';

  @override
  String get sort_scenes_updated_at => '场景更新时间';

  @override
  String get filter_ids => 'ID（以逗号分隔）';

  @override
  String get filter_excluded_ids => '排除的 ID（以逗号分隔）';

  @override
  String get filter_depth => '层级深度';

  @override
  String get filter_distance => '距离';

  @override
  String get filter_endpoint => '端点';

  @override
  String get filter_custom_fields => '自定义字段';

  @override
  String get filter_field => '字段';

  @override
  String get filter_values => '值（以逗号分隔）';

  @override
  String get filter_folder => '文件夹';

  @override
  String get filter_photographer => '摄影师';

  @override
  String get settings_playback_mpv_title => '视频解码与输出';

  @override
  String get settings_playback_mpv_subtitle =>
      '应用于新建的播放器。请重启应用，以更新正在播放的视频和已预加载的信息流播放器。';

  @override
  String get settings_playback_mpv_vo => '视频输出 (vo)';

  @override
  String get settings_playback_mpv_hwdec => '硬件解码 (hwdec)';

  @override
  String get settings_playback_mpv_default => '平台默认值';

  @override
  String get settings_playback_mpv_software => '软件解码 (no)';

  @override
  String get settings_playback_mpv_auto => '自动 (auto)';

  @override
  String get settings_playback_mpv_auto_safe => '自动选择安全模式 (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy => '自动回拷 (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU 输出 (gpu)';

  @override
  String get settings_playback_mpv_libmpv => '嵌入式输出 (libmpv)';

  @override
  String get settings_playback_mpv_embed => 'Android 直接输出 (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec => 'Android 硬件解码器 (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android 硬件解码器，回拷模式 (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Android 直接输出会选择 mediacodec 解码，不支持 mpv 渲染的字幕或视频滤镜。选择其他解码器将恢复默认输出。';

  @override
  String get settings_playback_mpv_gpu_next => 'GPU next 输出（gpu-next，Android）';

  @override
  String get settings_playback_mpv_rendering => '渲染与动态效果';

  @override
  String get settings_playback_mpv_interpolation => '帧插值（interpolation）';

  @override
  String get settings_playback_mpv_sync => '视频同步（video-sync）';

  @override
  String get settings_playback_mpv_tscale => '插值滤镜（tscale）';

  @override
  String get settings_playback_mpv_scale => '放大滤镜（scale）';

  @override
  String get settings_playback_mpv_dscale => '缩小滤镜（dscale）';

  @override
  String get settings_playback_mpv_cscale => '色度滤镜（cscale）';

  @override
  String get settings_playback_mpv_deband => '去色带（deband）';

  @override
  String get settings_playback_mpv_enabled => '启用（yes）';

  @override
  String get settings_playback_mpv_disabled => '禁用（no）';

  @override
  String get settings_playback_mpv_conf => '自定义 mpv 配置';

  @override
  String get settings_playback_mpv_rendering_help =>
      '仅应用于新建播放器。插值默认使用 display-resample；桌面输出时序可能限制插值。Android 直接输出忽略渲染选项。高质量滤镜会增加 GPU 负载。';

  @override
  String get settings_playback_mpv_conf_help =>
      '每行输入 option=value，支持 # 注释行和带引号的值。下方支持的选项会覆盖上方选择。不支持配置档、外部文件、脚本或应用管理的选项。mpv 可能忽略无效值。清空并保存可重置；重启应用以更新所有播放器。';

  @override
  String get settings_playback_mpv_conf_invalid =>
      '请使用支持的 option=value 行（最多 16,384 个字符）。';

  @override
  String get settings_playback_mpv_conf_saved => '已保存。重启应用以更新所有播放器。';

  @override
  String get settings_playback_mpv_libmpv_software => '嵌入式软件输出（libmpv）';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API 解码（vaapi）';

  @override
  String get settings_playback_mpv_vaapi_copy => 'VA-API 解码并回拷（vaapi-copy）';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA 解码（nvdec）';

  @override
  String get settings_playback_mpv_nvdec_copy => 'NVIDIA 解码并回拷（nvdec-copy）';

  @override
  String get settings_playback_mpv_vdpau_copy => 'VDPAU 解码并回拷（vdpau-copy）';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux 使用嵌入式 libmpv，不支持 gpu-next 或独立窗口输出。软件输出较慢，会忽略 GPU 渲染设置。解码器支持取决于 GPU 和驱动；回拷模式也适用于软件输出。不可用的解码器会回退到软件解码。';

  @override
  String get settings_interface_miniplayer_bottom_spacer => '迷你播放器底部留白';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      '当系统任务栏遮挡迷你播放器和悬浮控件时，在它们下方添加空白。';

  @override
  String get settings_interface_miniplayer_bottom_offset => '底部偏移量';

  @override
  String get tools_library_scan => '扫描媒体库';

  @override
  String get tools_generate_content => '生成内容';

  @override
  String get tools_scan_description => '查找服务器上新增和更改的文件。';

  @override
  String get tools_generate_description => '使用服务器当前的预览设置为媒体库生成内容。';

  @override
  String get tools_run_all => '对整个媒体库运行';

  @override
  String get tools_run_selected => '对所选文件夹运行';

  @override
  String get tools_task_options => '任务选项';

  @override
  String get tools_options_sync => '更改会自动保存到当前服务器，并与其网页应用共享。';

  @override
  String get tools_option_covers => '场景封面';

  @override
  String get tools_option_previews => '视频预览';

  @override
  String get tools_option_image_previews => '动态图像预览';

  @override
  String get tools_option_sprites => '精灵图和 VTT 文件';

  @override
  String get tools_option_phashes => '视频感知哈希';

  @override
  String get tools_option_image_thumbnails => '图像缩略图';

  @override
  String get tools_option_image_phashes => '图像感知哈希';

  @override
  String get tools_option_clip_previews => '片段预览';

  @override
  String get tools_option_rescan => '重新扫描未更改的文件';

  @override
  String get tools_option_markers => '标记视频';

  @override
  String get tools_option_marker_previews => '标记动画预览';

  @override
  String get tools_option_marker_screenshots => '标记截图';

  @override
  String get tools_option_transcodes => '转码';

  @override
  String get tools_option_heatmaps => '交互式热力图和速度';

  @override
  String get tools_option_overwrite => '覆盖已生成的文件';

  @override
  String get tools_overwrite_warning => '将替换现有的已生成媒体。';

  @override
  String get tools_load_failed => '无法加载服务器任务设置。请检查连接后重试。';

  @override
  String get tools_save_failed => '无法将更改保存到服务器。已恢复原值，请重试。';

  @override
  String get tools_start_failed => '无法确认任务是否已加入队列。请先检查服务器队列再重试。';

  @override
  String tools_job_queued(String id) {
    return '任务 $id 已加入服务器队列。';
  }

  @override
  String get tools_select_folders => '选择服务器文件夹';

  @override
  String get tools_server_folders => '浏览或输入服务器上的路径，然后逐个添加文件夹。';

  @override
  String get tools_server_path => '服务器文件夹路径';

  @override
  String get tools_browse => '浏览';

  @override
  String get tools_parent_folder => '上一级文件夹';

  @override
  String get tools_directory_failed => '无法列出此服务器文件夹。请检查路径后重试，或手动输入路径。';

  @override
  String get tools_job_queue => '服务器任务队列';

  @override
  String get tools_jobs_empty => '服务器队列中没有任务。';

  @override
  String get tools_jobs_failed => '无法加载服务器队列。请检查连接后重试。';

  @override
  String get tools_job_ready => '排队中';

  @override
  String get tools_job_running => '运行中';

  @override
  String get tools_job_stopping => '正在停止';

  @override
  String get tools_job_finished => '已完成';

  @override
  String get tools_job_cancelled => '已取消';

  @override
  String get tools_job_failed => '失败';

  @override
  String tools_job_eta(int seconds) {
    return '预计还需 $seconds 秒';
  }

  @override
  String get tools_stop_job => '停止任务';

  @override
  String get tools_stop_all_jobs => '停止服务器上的所有任务';

  @override
  String get tools_stop_failed => '无法停止任务。请检查服务器队列后重试。';

  @override
  String get tv_quick_menu => '快捷菜单';

  @override
  String get tv_now_playing => '正在播放';

  @override
  String get tv_scroll_to_top => '返回顶部';

  @override
  String get tv_press_back_again_to_exit => '再按一次返回键退出';

  @override
  String get tv_quick_menu_hint =>
      '长按确认查看详情 · 长按左键打开导航 · 长按上键回到顶栏 · 长按返回打开快捷菜单';

  @override
  String get tv_watch_fullscreen => '全屏观看';

  @override
  String get tv_player_quick_settings => '播放器设置';

  @override
  String get tv_image_zoom_toggle => '切换缩放';

  @override
  String get tv_toggle_slideshow => '切换幻灯片';

  @override
  String get tv_navigation_menu => '导航菜单';

  @override
  String mini_player_semantics_label(String title) {
    return '正在播放：$title。打开场景详情。';
  }

  @override
  String get settings_server_url_required => '请输入服务器 URL。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get local_captions_cancel_download => '取消下載';

  @override
  String get local_captions_download_speech => '下載語音模型';

  @override
  String get local_captions_download_translation => '下載翻譯模型';

  @override
  String get local_captions_advanced => '進階設定';

  @override
  String get local_captions_auto_model => '自動選擇（已下載模型）';

  @override
  String get local_captions_catalog_help =>
      '瀏覽 Hugging Face 上相容的 Whisper、Transducer、SenseVoice、Paraformer 與 Marian OPUS-MT 模型。下載前請檢查模型說明與授權；大型模型可能超出裝置記憶體。';

  @override
  String get local_captions_catalog_error => '無法載入模型目錄。請檢查網路連線後重試。';

  @override
  String get local_captions_incompatible => '此儲存庫不包含相容的模型格式。';

  @override
  String get local_captions_downloaded => '已下載的模型';

  @override
  String get local_captions_multilingual => '多語言';

  @override
  String get local_captions_configure => '轉錄與翻譯';

  @override
  String get local_captions_transcription => '轉寫';

  @override
  String get local_captions_translation => '翻譯';

  @override
  String get local_captions_transcribe_with => '轉寫方式';

  @override
  String get local_captions_translate_with => '翻譯方式';

  @override
  String get local_captions_engine_local => '本機';

  @override
  String get local_captions_engine_api => 'OpenAI 相容 API';

  @override
  String get local_captions_engine_subtitles => '略過（翻譯現有字幕）';

  @override
  String get local_captions_engine_off => '略過';

  @override
  String get local_captions_subtitle_input => '要翻譯的字幕';

  @override
  String get local_captions_subtitles_help => '不分析音訊，直接翻譯場景既有的字幕。';

  @override
  String get local_captions_remote_speech_help => '將音訊傳送到伺服器，而不使用已下載的語音模型。';

  @override
  String get local_captions_remote_translate_help =>
      '將字幕文字傳送到聊天伺服器，而不使用已下載的翻譯模型。';

  @override
  String get local_captions_remote_source_required => '請選擇來源語言：已下載的翻譯模型需要它。';

  @override
  String get local_captions_remote_url => 'API 基礎 URL';

  @override
  String get local_captions_remote_key => 'API 金鑰';

  @override
  String get local_captions_remote_speech_model => '轉錄模型';

  @override
  String get local_captions_remote_translation_model => '翻譯模型';

  @override
  String get local_captions_remote_translation_url => '翻譯 API 基礎 URL';

  @override
  String get local_captions_remote_translation_url_help =>
      '選填。留空則使用轉寫伺服器翻譯，也可填寫 llama.cpp 等聊天伺服器。';

  @override
  String get local_captions_remote_translation_key => '翻譯 API 金鑰';

  @override
  String get local_captions_remote_invalid => '請輸入有效的 http(s) URL 和模型名稱。';

  @override
  String get local_captions_remote_check => '檢查伺服器';

  @override
  String local_captions_remote_check_ok(int count) {
    return '已連線 · $count 個模型';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return '伺服器檢查失敗：$reason';
  }

  @override
  String get local_captions_source => '來源語言';

  @override
  String get local_captions_output => '輸出語言';

  @override
  String get local_captions_automatic => '自動辨識';

  @override
  String get local_captions_model_default => '模型預設值';

  @override
  String get local_captions_auto_help =>
      '多語言 Whisper 與 SenseVoice 可逐段辨識語種，英語專用 .en 模型不支援。混合語言或很短的語音可能需要手動指定語種。';

  @override
  String get local_captions_window => '音訊視窗';

  @override
  String get local_captions_threads => '語音辨識執行緒數';

  @override
  String get local_captions_threshold => '語音偵測閾值';

  @override
  String get local_captions_threshold_help => '較低值可辨識更輕的聲音；較高值可排除更多雜訊。';

  @override
  String get local_captions_acceleration => '硬體加速';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return '對未量化的語音模型使用 $accelerator。量化（int8）模型使用 CPU。';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      '此裝置沒有支援的語音加速器；辨識將使用 CPU。';

  @override
  String get local_captions_delay => '字幕延遲';

  @override
  String get local_captions_bilingual => '同時顯示原文與譯文';

  @override
  String local_captions_missing_pair(String source, String target) {
    return '尚未下載 $source → $target 模型。請在設定中選擇相符的翻譯模型。';
  }

  @override
  String local_captions_detected(String language) {
    return '辨識到的語言：$language';
  }

  @override
  String get local_captions_model_missing => '請下載語音模型以開始。';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': '南非荷蘭文',
      'am': '阿姆哈拉文',
      'ar': '阿拉伯文',
      'as': '阿薩姆文',
      'az': '亞塞拜然文',
      'ba': '巴什喀爾文',
      'be': '白俄羅斯文',
      'bg': '保加利亞文',
      'bn': '孟加拉文',
      'bo': '藏文',
      'br': '布列塔尼文',
      'bs': '波士尼亞文',
      'ca': '加泰蘭文',
      'cs': '捷克文',
      'cy': '威爾斯文',
      'da': '丹麥文',
      'de': '德文',
      'el': '希臘文',
      'en': '英文',
      'es': '西班牙文',
      'et': '愛沙尼亞文',
      'eu': '巴斯克文',
      'fa': '波斯文',
      'fi': '芬蘭文',
      'fo': '法羅文',
      'fr': '法文',
      'gl': '加利西亞文',
      'gu': '古吉拉特文',
      'ha': '豪薩文',
      'haw': '夏威夷文',
      'he': '希伯來文',
      'hi': '印地文',
      'hr': '克羅埃西亞文',
      'ht': '海地文',
      'hu': '匈牙利文',
      'hy': '亞美尼亞文',
      'id': '印尼文',
      'is': '冰島文',
      'it': '義大利文',
      'ja': '日文',
      'jw': '爪哇文',
      'ka': '喬治亞文',
      'kk': '哈薩克文',
      'km': '高棉文',
      'kn': '坎那達文',
      'ko': '韓文',
      'la': '拉丁文',
      'lb': '盧森堡文',
      'ln': '林加拉文',
      'lo': '寮文',
      'lt': '立陶宛文',
      'lv': '拉脫維亞文',
      'mg': '馬達加斯加文',
      'mi': '毛利文',
      'mk': '馬其頓文',
      'ml': '馬來亞拉姆文',
      'mn': '蒙古文',
      'mr': '馬拉地文',
      'ms': '馬來文',
      'mt': '馬爾他文',
      'my': '緬甸文',
      'ne': '尼泊爾文',
      'nl': '荷蘭文',
      'nn': '新挪威文',
      'no': '挪威文',
      'oc': '奧克西坦文',
      'pa': '旁遮普文',
      'pl': '波蘭文',
      'ps': '普什圖文',
      'pt': '葡萄牙文',
      'ro': '羅馬尼亞文',
      'ru': '俄文',
      'sa': '梵文',
      'sd': '信德文',
      'si': '僧伽羅文',
      'sk': '斯洛伐克文',
      'sl': '斯洛維尼亞文',
      'sn': '紹納文',
      'so': '索馬利文',
      'sq': '阿爾巴尼亞文',
      'sr': '塞爾維亞文',
      'su': '巽他文',
      'sv': '瑞典文',
      'sw': '史瓦希里文',
      'ta': '坦米爾文',
      'te': '泰盧固文',
      'tg': '塔吉克文',
      'th': '泰文',
      'tk': '土庫曼文',
      'tl': '菲律賓文',
      'tr': '土耳其文',
      'tt': '韃靼文',
      'uk': '烏克蘭文',
      'ur': '烏都文',
      'uz': '烏茲別克文',
      'vi': '越南文',
      'yi': '意第緒文',
      'yo': '約魯巴文',
      'zh': '中文',
      'yue': '粵語',
      'zh_Hant': '繁體中文',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => '產生的字幕';

  @override
  String get local_captions_help =>
      '觀看時轉寫音訊或翻譯字幕，可在本機處理，也可透過 OpenAI 相容伺服器。下載可能耗用行動數據；開始播放與跳轉需要準備時間。';

  @override
  String get local_captions_speech_models => '語音模型';

  @override
  String get local_captions_translation_models => '翻譯模型';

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
  String get local_captions_chinese_simplified => '中文（簡體）';

  @override
  String get local_captions_select => '使用模型';

  @override
  String get local_captions_model_error => '模型操作失敗。請檢查儲存空間與網路連線後重試。';

  @override
  String get local_captions_mismatch => '請下載符合來源語言與輸出語言的翻譯模型。';

  @override
  String get local_captions_transcribe => '產生字幕…';

  @override
  String get local_captions_preparing => '正在產生字幕…';

  @override
  String get local_captions_failed => '字幕產生失敗。請從字幕選單重試。';

  @override
  String get local_captions_unsupported => '裝置端字幕需要原生播放器。不支援網頁與投放。';

  @override
  String get local_captions_manage => '管理字幕模型';

  @override
  String get video_debug_format => 'MIME 類型';

  @override
  String get video_debug_variant => '版本';

  @override
  String get video_debug_source => '來源';

  @override
  String get video_debug_decoder => '解碼器';

  @override
  String get video_debug_codec => '編解碼器';

  @override
  String get video_debug_hardware => '目前硬體解碼';

  @override
  String get video_debug_output => '視訊輸出';

  @override
  String get video_debug_pixel_format => '像素格式';

  @override
  String get video_debug_performance => '效能';

  @override
  String get video_debug_source_fps => '來源影格率';

  @override
  String get video_debug_output_fps => '輸出影格率';

  @override
  String get video_debug_decoder_drops => '解碼丟幀';

  @override
  String get video_debug_output_drops => '輸出丟幀';

  @override
  String get video_debug_av_sync => '影音同步';

  @override
  String get video_debug_cache => '解多工快取';

  @override
  String get video_debug_buffer => '提前緩衝';

  @override
  String get video_debug_startup => '啟動';

  @override
  String get video_debug_prewarm => '預熱';

  @override
  String get video_debug_success => '成功';

  @override
  String get video_debug_failed => '失敗';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => '權杖';

  @override
  String get filter_value => '值';

  @override
  String get common_yes => '是';

  @override
  String get common_no => '否';

  @override
  String get common_clear_history => '清除歷史記錄';

  @override
  String get nav_scenes => '場景';

  @override
  String get nav_performers => '演員';

  @override
  String get nav_studios => '製片商';

  @override
  String get nav_tags => '標籤';

  @override
  String get nav_galleries => '圖庫';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 個場景',
      one: '1 個場景',
      zero: '沒有場景',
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
      other: '$countString 位演員',
      one: '1 位演員',
      zero: '沒有演員',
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
      other: '播放 $countString 次',
      one: '播放 1 次',
      zero: '沒有播放',
    );
    return '$_temp0';
  }

  @override
  String get common_reset => '重設';

  @override
  String get common_apply => '套用';

  @override
  String get common_save_default => '儲存為預設';

  @override
  String get common_advanced_sort_options => '進階排序選項';

  @override
  String get common_sort_method => '排序方式';

  @override
  String get common_direction => '方向';

  @override
  String get common_ascending => '遞增';

  @override
  String get common_descending => '遞減';

  @override
  String get common_favorites_only => '僅限收藏';

  @override
  String get common_apply_sort => '套用排序';

  @override
  String get common_apply_filters => '套用篩選';

  @override
  String get common_view_all => '查看全部';

  @override
  String get common_default => '預設';

  @override
  String get common_later => '稍後';

  @override
  String get common_release_details => '發佈詳情';

  @override
  String get common_configure_now => '立即設定';

  @override
  String get common_clear_rating => '清除評分';

  @override
  String get common_no_media => '沒有可用的媒體';

  @override
  String get common_show => '顯示';

  @override
  String get common_hide => '隱藏';

  @override
  String get galleries_filter_saved => '篩選偏好已儲存為預設';

  @override
  String get common_setup_required => '需要設定';

  @override
  String get common_update_available => '有可用更新';

  @override
  String get details_studio => '製片商詳情';

  @override
  String get details_performer => '演員詳情';

  @override
  String get details_tag => '標籤詳情';

  @override
  String get details_scene => '場景詳情';

  @override
  String get details_gallery => '圖庫詳情';

  @override
  String get details_image => '圖片詳情';

  @override
  String get studios_filter_title => '篩選製片商';

  @override
  String get studios_filter_saved => '篩選偏好已儲存為預設';

  @override
  String get sort_name => '名稱';

  @override
  String get sort_scene_count => '場景數量';

  @override
  String get sort_rating => '評分';

  @override
  String get sort_updated_at => '更新於';

  @override
  String get sort_created_at => '建立於';

  @override
  String get sort_random => '隨機';

  @override
  String get sort_file_mod_time => '檔案修改時間';

  @override
  String get sort_filesize => '檔案大小';

  @override
  String get sort_o_count => 'O 計數器';

  @override
  String get sort_height => '身高';

  @override
  String get sort_birthdate => '出生日期';

  @override
  String get sort_tag_count => '標籤數';

  @override
  String get sort_play_count => '播放次數';

  @override
  String get sort_o_counter => 'O 計數器';

  @override
  String get sort_zip_file_count => 'ZIP 檔案數';

  @override
  String get sort_last_o_at => '上次 O 時間';

  @override
  String get sort_latest_scene => '最新場景';

  @override
  String get sort_career_start => '職業開始';

  @override
  String get sort_career_end => '職業結束';

  @override
  String get sort_weight => '體重';

  @override
  String get sort_measurements => '三圍';

  @override
  String get sort_scenes_duration => '場景總時長';

  @override
  String get sort_scenes_size => '場景總大小';

  @override
  String get sort_images_count => '圖片數';

  @override
  String get sort_galleries_count => '圖庫數';

  @override
  String get sort_child_count => '下級製片商數';

  @override
  String get sort_performers_count => '演員數';

  @override
  String get sort_groups_count => '分組數';

  @override
  String get sort_marker_count => '標記數';

  @override
  String get sort_studios_count => '製片商數';

  @override
  String get sort_penis_length => '陰莖長度';

  @override
  String get sort_last_played_at => '上次播放時間';

  @override
  String get studios_sort_saved => '排序偏好已儲存為預設';

  @override
  String get studios_no_random => '沒有可用的製片商進行隨機導航';

  @override
  String get tags_filter_title => '篩選標籤';

  @override
  String get tags_filter_saved => '篩選偏好已儲存為預設';

  @override
  String get tags_sort_title => '排序標籤';

  @override
  String get tags_sort_saved => '排序偏好已儲存為預設';

  @override
  String get tags_no_random => '沒有可用的標籤進行隨機導航';

  @override
  String get scenes_no_random => '沒有可用的場景進行隨機導航';

  @override
  String get performers_no_random => '沒有可用的演員進行隨機導覽';

  @override
  String get galleries_no_random => '沒有可用的圖庫進行隨機導航';

  @override
  String common_error(String message) {
    return '錯誤：$message';
  }

  @override
  String get common_no_media_available => '無可用媒體';

  @override
  String common_id(Object id) {
    return 'ID：$id';
  }

  @override
  String get common_search_placeholder => '搜尋...';

  @override
  String get common_pause => '暫停';

  @override
  String get common_play => '播放';

  @override
  String get common_refresh => '重新整理';

  @override
  String get common_close => '關閉';

  @override
  String get common_save => '儲存';

  @override
  String get common_unmute => '取消靜音';

  @override
  String get common_mute => '靜音';

  @override
  String get common_back => '返回';

  @override
  String get common_rate => '評分';

  @override
  String get common_previous => '上一個';

  @override
  String get common_next => '下一個';

  @override
  String get common_favorite => '收藏';

  @override
  String get common_unfavorite => '取消收藏';

  @override
  String get common_version => '版本';

  @override
  String get common_loading => '載入中';

  @override
  String get common_unavailable => '不可用';

  @override
  String get common_details => '詳情';

  @override
  String get gallery_chapters_title => '章節';

  @override
  String gallery_chapter_image(int index) {
    return '圖片 $index';
  }

  @override
  String get gallery_code_title => '代碼';

  @override
  String get gallery_photographer_title => '攝影師';

  @override
  String get studio_hierarchy_title => '層級';

  @override
  String get studio_parent_title => '上級製片商';

  @override
  String get studio_children_title => '下級製片商';

  @override
  String get common_title => '標題';

  @override
  String get common_release_date => '發佈日期';

  @override
  String get common_url => '連結';

  @override
  String get common_no_url => '無 URL';

  @override
  String get common_sort => '排序';

  @override
  String get common_filter => '篩選';

  @override
  String get common_search => '搜尋';

  @override
  String get common_settings => '設定';

  @override
  String get common_reset_to_1x => '重設為 1x';

  @override
  String get common_skip_next => '跳過下一個';

  @override
  String get common_skip_previous => '跳過上一個';

  @override
  String get common_select_subtitle => '選擇字幕';

  @override
  String get common_playback_speed => '播放速度';

  @override
  String get common_pip => '子母畫面';

  @override
  String get common_exit_pip => '退出子母畫面';

  @override
  String get common_toggle_fullscreen => '切換全螢幕';

  @override
  String get common_exit_fullscreen => '退出全螢幕';

  @override
  String get common_copy_logs => '複製日誌';

  @override
  String get common_clear_logs => '清除日誌';

  @override
  String get common_enable_autoscroll => '啟用自動捲動';

  @override
  String get common_disable_autoscroll => '停用自動捲動';

  @override
  String get request_timed_out => '請求逾時，請重試。';

  @override
  String get request_network_failed => '無法連線至伺服器，請檢查位址和網路連線。';

  @override
  String get request_access_denied => '存取遭拒，請檢查伺服器憑證和權限。';

  @override
  String get request_invalid_response => '伺服器傳回了非預期的回應。';

  @override
  String get request_server_failed => '伺服器無法完成請求。';

  @override
  String get request_error_check_log => '伺服器錯誤。請查看偵錯記錄。';

  @override
  String get request_failed => '無法完成請求。';

  @override
  String get common_retry => '重試';

  @override
  String get common_no_items => '未找到項目';

  @override
  String get common_none => '無';

  @override
  String get common_any => '任意';

  @override
  String get common_name => '名稱';

  @override
  String get common_date => '日期';

  @override
  String get common_rating => '評分';

  @override
  String get common_image_count => '圖片數量';

  @override
  String get common_filepath => '檔案路徑';

  @override
  String get common_random => '隨機';

  @override
  String get common_no_media_found => '未找到媒體';

  @override
  String common_not_found(String item) {
    return '未找到 $item';
  }

  @override
  String get common_add_favorite => '加入收藏';

  @override
  String get common_remove_favorite => '取消收藏';

  @override
  String get details_group => '小組詳情';

  @override
  String get details_synopsis => '劇情簡介';

  @override
  String get details_media => '媒體';

  @override
  String get details_galleries => '圖庫';

  @override
  String get details_tags => '標籤';

  @override
  String get details_links => '連結';

  @override
  String get details_appears_with => '合作演員';

  @override
  String get details_scene_scrape => '擷取中繼資料';

  @override
  String get details_show_more => '顯示更多';

  @override
  String get common_more => '更多';

  @override
  String get details_show_less => '顯示較少';

  @override
  String get details_more_from_studio => '來自該製片商的更多內容';

  @override
  String get details_more_from_folder => '來自該資料夾的更多內容';

  @override
  String get details_more_from_performers => '更多來自演員';

  @override
  String details_more_from_performer(String performer) {
    return '更多來自$performer';
  }

  @override
  String get details_o_count_incremented => 'O 計數已增加';

  @override
  String details_failed_update_rating(String error) {
    return '更新評分失敗：$error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return '更新演員失敗：$error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return '增加 O 計數失敗：$error';
  }

  @override
  String get details_scene_add_performer => '新增演員';

  @override
  String get details_scene_add_tag => '新增標籤';

  @override
  String get details_scene_add_url => '新增 URL';

  @override
  String get details_scene_remove_url => '移除 URL';

  @override
  String get groups_title => '小組';

  @override
  String get groups_unnamed => '未命名小組';

  @override
  String get groups_untitled => '無標題小組';

  @override
  String get studios_title => '製片商';

  @override
  String get studios_galleries_title => '製片商圖庫';

  @override
  String get studios_media_title => '製片商媒體';

  @override
  String get studios_sort_title => '製片商排序';

  @override
  String get galleries_title => '圖庫';

  @override
  String get galleries_sort_title => '圖庫排序';

  @override
  String get galleries_all_images => '所有圖片';

  @override
  String get galleries_filter_title => '圖庫篩選';

  @override
  String get galleries_min_rating => '最低評分';

  @override
  String get galleries_image_count => '圖片數量';

  @override
  String get galleries_organization => '整理';

  @override
  String get galleries_organized_only => '僅已整理';

  @override
  String get scenes_filter_title => '篩選場景';

  @override
  String get scenes_filter_saved => '篩選偏好已儲存為預設設定';

  @override
  String get scenes_watched => '已看';

  @override
  String get scenes_unwatched => '未看';

  @override
  String get scenes_search_hint => '搜尋場景...';

  @override
  String get scenes_sort_header => '排序場景';

  @override
  String get scenes_sort_duration => '時長';

  @override
  String get scenes_sort_bitrate => '比特率';

  @override
  String get scenes_sort_framerate => '幀率';

  @override
  String get scenes_sort_file_count => '檔案數量';

  @override
  String get scenes_sort_filesize => '檔案大小';

  @override
  String get scenes_sort_resolution => '解析度';

  @override
  String get scenes_sort_last_played_at => '最後播放時間';

  @override
  String get scenes_sort_resume_time => '恢復時間';

  @override
  String get scenes_sort_play_duration => '播放時長';

  @override
  String get scenes_sort_interactive => '互動式';

  @override
  String get scenes_sort_interactive_speed => '交互速度';

  @override
  String get scenes_sort_perceptual_similarity => '感知相似度';

  @override
  String get scenes_sort_performer_age => '演員年齡';

  @override
  String get scenes_sort_studio => '製片商';

  @override
  String get scenes_sort_path => '路徑';

  @override
  String get scenes_sort_file_mod_time => '檔案修改時間';

  @override
  String get scenes_sort_tag_count => '標籤數量';

  @override
  String get scenes_sort_performer_count => '演員數量';

  @override
  String get scenes_sort_o_counter => 'O計數器';

  @override
  String get scenes_sort_last_o_at => '上次 O 活動';

  @override
  String get scenes_sort_group_scene_number => '合集/電影場景編號';

  @override
  String get scenes_sort_code => '代碼';

  @override
  String get scenes_sort_saved_default => '排序偏好已儲存為預設';

  @override
  String get scenes_sort_tooltip => '排序選項';

  @override
  String get tags_search_hint => '搜尋標籤...';

  @override
  String get tags_sort_tooltip => '排序選項';

  @override
  String get tags_filter_tooltip => '篩選選項';

  @override
  String get performers_title => '演員';

  @override
  String get performers_sort_title => '演員排序';

  @override
  String get performers_filter_title => '演員篩選';

  @override
  String get performers_galleries_title => '所有演員圖庫';

  @override
  String get performers_media_title => '所有演員媒體';

  @override
  String get performers_gender => '性別';

  @override
  String get performers_gender_any => '任意';

  @override
  String get performers_gender_female => '女性';

  @override
  String get performers_gender_male => '男性';

  @override
  String get performers_gender_trans_female => '跨性別女性';

  @override
  String get performers_gender_trans_male => '跨性別男性';

  @override
  String get performers_gender_intersex => '雙性人';

  @override
  String get performers_gender_non_binary => '非二元';

  @override
  String get performers_circumcised => '割禮';

  @override
  String get performers_circumcised_cut => '已割禮';

  @override
  String get performers_circumcised_uncut => '未割禮';

  @override
  String get performers_play_count => '播放次數';

  @override
  String get performers_field_disambiguation => '消歧義';

  @override
  String get performers_field_birthdate => '出生日期';

  @override
  String get performers_field_deathdate => '死亡日期';

  @override
  String get performers_field_height_cm => '身高（cm）';

  @override
  String get performers_field_weight_kg => '體重（kg）';

  @override
  String get performers_field_measurements => '三圍';

  @override
  String get performers_field_fake_tits => '假胸';

  @override
  String get performers_field_penis_length => '陰莖長度';

  @override
  String get performers_field_ethnicity => '族裔';

  @override
  String get performers_field_country => '國家';

  @override
  String get performers_field_eye_color => '眼睛顏色';

  @override
  String get performers_field_hair_color => '髮色';

  @override
  String get performers_field_career_start => '職業開始';

  @override
  String get performers_field_career_end => '職業結束';

  @override
  String get performers_field_tattoos => '紋身';

  @override
  String get performers_field_piercings => '穿孔';

  @override
  String get performers_field_aliases => '別名';

  @override
  String get common_organized => '已整理';

  @override
  String get scenes_duplicated => '重複';

  @override
  String get random_studio => '隨機製片商';

  @override
  String get random_gallery => '隨機圖庫';

  @override
  String get random_tag => '隨機標籤';

  @override
  String get random_scene => '隨機場景';

  @override
  String get random_performer => '隨機演員';

  @override
  String get filter_modifier => '修飾符';

  @override
  String get filter_group_general => '一般';

  @override
  String get filter_group_performer => '演員';

  @override
  String get filter_group_library => '媒體庫';

  @override
  String get filter_group_metadata => '中繼資料';

  @override
  String get filter_group_media_info => '媒體資訊';

  @override
  String get filter_group_usage => '使用情況';

  @override
  String get filter_group_system => '系統';

  @override
  String get filter_group_physical => '實體';

  @override
  String get common_aliases => '別名';

  @override
  String get common_description => '描述';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => '忽略自動標籤';

  @override
  String get tags_field_sort_name => '排序名稱';

  @override
  String get tags_field_parent_tags => '父標籤';

  @override
  String get tags_field_child_tags => '子標籤';

  @override
  String get tags_field_parent_count => '父標籤數量';

  @override
  String get tags_field_child_count => '子標籤數量';

  @override
  String get groups_field_containing_groups => '所屬群組';

  @override
  String get groups_field_sub_groups => '子群組';

  @override
  String get groups_field_containing_group_count => '所屬群組數量';

  @override
  String get groups_field_front_image => '正面圖片';

  @override
  String get groups_field_back_image => '背面圖片';

  @override
  String get filter_equals => '等於';

  @override
  String get filter_not_equals => '不等於';

  @override
  String get filter_greater_than => '大於';

  @override
  String get filter_less_than => '小於';

  @override
  String get filter_includes => '包括';

  @override
  String get filter_excludes => '不包括';

  @override
  String get filter_includes_all => '包括全部';

  @override
  String get filter_is_null => '為空';

  @override
  String get filter_not_null => '不為空';

  @override
  String get filter_matches_regex => '符合正規表示式';

  @override
  String get filter_not_matches_regex => '與正規表示式不符';

  @override
  String get filter_between => '之間';

  @override
  String get filter_not_between => '不在之間';

  @override
  String get filter_value_secondary => '第二個值';

  @override
  String get images_resolution_title => '解析度';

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
  String get images_orientation_title => '方向';

  @override
  String get common_or => '或';

  @override
  String get scrape_from_url => '從 URL 擷取';

  @override
  String get scenes_phash_started => '開始產生 pHash';

  @override
  String scenes_phash_failed(Object error) {
    return '產生 pHash 失敗：$error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return '更新製片商失敗：$error';
  }

  @override
  String get settings_title => '設定';

  @override
  String get settings_customize => '自訂 StashFlow';

  @override
  String get settings_customize_subtitle => '在一個地方調整播放、外觀、佈局和支援工具。';

  @override
  String get settings_core_section => '核心設定';

  @override
  String get settings_core_subtitle => '最常用的設定頁面';

  @override
  String get settings_server => '伺服器';

  @override
  String get settings_server_subtitle => '連線和 API 設定';

  @override
  String get settings_playback => '播放';

  @override
  String get settings_playback_subtitle => '播放器行為和互動';

  @override
  String get settings_keyboard => '鍵盤';

  @override
  String get settings_keyboard_subtitle => '可自訂的捷徑和熱鍵';

  @override
  String get settings_keyboard_title => '鍵盤快捷鍵';

  @override
  String get settings_keyboard_reset_defaults => '重設為預設值';

  @override
  String get settings_keyboard_not_bound => '未綁定';

  @override
  String get settings_keyboard_volume_up => '提高音量';

  @override
  String get settings_keyboard_volume_down => '降低音量';

  @override
  String get settings_keyboard_toggle_mute => '切換靜音';

  @override
  String get settings_keyboard_toggle_fullscreen => '切換全螢幕';

  @override
  String get settings_keyboard_next_scene => '下一個場景';

  @override
  String get settings_keyboard_prev_scene => '上一個場景';

  @override
  String get settings_keyboard_increase_speed => '提高播放速度';

  @override
  String get settings_keyboard_decrease_speed => '降低播放速度';

  @override
  String get settings_keyboard_reset_speed => '重設播放速度';

  @override
  String get settings_keyboard_close_player => '關閉播放器';

  @override
  String get settings_keyboard_next_image => '下一張圖片';

  @override
  String get settings_keyboard_prev_image => '上一張圖片';

  @override
  String get settings_keyboard_go_back => '返回';

  @override
  String get settings_keyboard_play_pause_desc => '在播放和暫停影片之間切換';

  @override
  String get settings_keyboard_seek_forward_5_desc => '快進 5 秒';

  @override
  String get settings_keyboard_seek_backward_5_desc => '快退 5 秒';

  @override
  String get settings_keyboard_seek_forward_10_desc => '快進 10 秒';

  @override
  String get settings_keyboard_seek_backward_10_desc => '快退 10 秒';

  @override
  String get settings_keyboard_global_section => '全域導覽';

  @override
  String get settings_keyboard_video_section => '影片播放器';

  @override
  String get settings_keyboard_image_section => '圖片檢視器';

  @override
  String get settings_keyboard_next_tab => '下一個分頁';

  @override
  String get settings_keyboard_previous_tab => '上一個分頁';

  @override
  String settings_keyboard_tab_number(int number) {
    return '分頁 $number';
  }

  @override
  String get settings_keyboard_first_image => '第一張圖片';

  @override
  String get settings_keyboard_last_image => '最後一張圖片';

  @override
  String get settings_keyboard_close_image => '關閉圖片檢視器';

  @override
  String get settings_keyboard_unbind => '取消綁定快速鍵';

  @override
  String get settings_keyboard_reset_confirm_title => '重設鍵盤快速鍵？';

  @override
  String get settings_keyboard_reset_confirm_body => '所有自訂鍵盤快速鍵都將替換為預設值。';

  @override
  String get settings_keyboard_reserved => '此快速鍵已由瀏覽器或作業系統保留。';

  @override
  String get settings_keyboard_tab_reserved => 'Tab 鍵保留用於鍵盤焦點導覽。';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return '快速鍵已從 $action 移出。';
  }

  @override
  String get settings_appearance => '外觀';

  @override
  String get settings_appearance_subtitle => '佈景主題和顏色';

  @override
  String get settings_interface => '介面';

  @override
  String get settings_interface_subtitle => '導航和佈局預設';

  @override
  String get settings_support => '支援';

  @override
  String get settings_support_subtitle => '診斷和關於';

  @override
  String get settings_develop => '開發';

  @override
  String get settings_develop_subtitle => '進階工具和覆寫';

  @override
  String get settings_appearance_title => '外觀設定';

  @override
  String get settings_appearance_theme_mode => '主題模式';

  @override
  String get settings_appearance_theme_mode_subtitle => '選擇應用程式如何跟隨亮度變化';

  @override
  String get settings_appearance_theme_system => '系統';

  @override
  String get settings_appearance_theme_light => '淺色';

  @override
  String get settings_appearance_theme_dark => '深色';

  @override
  String get settings_appearance_primary_color => '主要顏色';

  @override
  String get settings_appearance_primary_color_subtitle =>
      '為 Material 3 調色盤挑選種子顏色';

  @override
  String get settings_appearance_advanced_theming => '進階主題';

  @override
  String get settings_appearance_advanced_theming_subtitle => '針對特定螢幕類型的最佳化';

  @override
  String get settings_appearance_true_black => '純黑 (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      '在深色模式下使用純黑背景，以節省 OLED 螢幕的電量';

  @override
  String get settings_appearance_custom_hex => '自訂 Hex 顏色';

  @override
  String get settings_appearance_color_hue => '色相';

  @override
  String get settings_appearance_color_saturation => '飽和度';

  @override
  String get settings_appearance_color_brightness => '亮度';

  @override
  String get settings_appearance_custom_hex_helper =>
      '輸入 6 位 RGB 或 8 位 ARGB 十六進位色彩代碼';

  @override
  String get settings_appearance_font_family => '字型';

  @override
  String get settings_appearance_font_family_subtitle => '選擇應用程式字型';

  @override
  String get settings_appearance_font_system => '系統預設';

  @override
  String get settings_appearance_font_serif => '襯線字型';

  @override
  String get settings_appearance_font_monospace => '等寬字型';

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
  String get settings_appearance_font_size => '全局字型大小';

  @override
  String get settings_appearance_font_size_subtitle => '按比例縮放版式和間距';

  @override
  String get settings_interface_title => '介面設定';

  @override
  String get settings_interface_language => '語言';

  @override
  String get settings_interface_language_subtitle => '覆寫預設系統語言';

  @override
  String get settings_interface_app_language => '應用程式語言';

  @override
  String get settings_interface_navigation => '導航';

  @override
  String get settings_interface_navigation_subtitle => '全域導航捷徑的可見度';

  @override
  String get settings_interface_show_random => '顯示隨機導航按鈕';

  @override
  String get settings_interface_show_random_subtitle => '在列表和詳情頁面啟用或停用浮動隨機按鈕';

  @override
  String get settings_interface_auto_hide_app_bar => '捲動時隱藏頂端應用程式列';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      '向下捲動時隱藏，向上捲動時重新顯示。';

  @override
  String get settings_interface_show_scene_metadata_section => '顯示場景中繼資料區塊';

  @override
  String get settings_interface_hide_scene_metadata => '預設隱藏場景中繼資料';

  @override
  String get settings_interface_show_scene_progress => '顯示場景播放進度';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      '在場景縮圖下方顯示已儲存的播放位置。';

  @override
  String get scene_playback_progress => '播放進度';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      '點選「顯示中繼資料」後才顯示場景技術中繼資料。';

  @override
  String get settings_interface_random_scene_filter => '隨機場景遵循目前篩選條件';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      '啟用後，隨機場景導覽會使用目前的場景篩選條件。';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      '重力控制的方向（主頁面）';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      '允許主頁面使用裝置感測器旋轉。全螢幕影片播放將使用其自己的方向設定。';

  @override
  String get settings_interface_show_edit => '顯示編輯按鈕';

  @override
  String get settings_interface_show_edit_subtitle => '在場景詳情頁面上啟用或停用編輯按鈕';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      '在迷你播放器中使用實際場景影片';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      '播放時顯示即時場景影片畫面，而不是場景截圖。';

  @override
  String get details_show_metadata => '顯示中繼資料';

  @override
  String get settings_interface_entity_image_filtering => '實體圖像篩選';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      '選擇實體圖像頁面要依照圖像中繼資料或關聯圖庫進行比對。';

  @override
  String get settings_interface_entity_image_filtering_direct => '直接實體';

  @override
  String get settings_interface_entity_image_filtering_galleries => '關聯圖庫';

  @override
  String get settings_interface_customize_tabs => '自訂分頁';

  @override
  String get settings_interface_customize_tabs_subtitle => '重新排序或隱藏導航選單項目';

  @override
  String get settings_interface_detail_strips => '排列詳情頁';

  @override
  String get settings_interface_detail_strips_subtitle => '調整各詳情頁中橫向欄目的順序';

  @override
  String get settings_interface_scenes_layout => '場景佈局';

  @override
  String get settings_interface_scenes_layout_subtitle => '場景的預設瀏覽模式';

  @override
  String get settings_interface_galleries_layout => '圖庫佈局';

  @override
  String get settings_interface_galleries_layout_subtitle => '圖庫的預設瀏覽模式';

  @override
  String get settings_interface_max_performer_avatars => '最多顯示的演員頭像';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      '場景卡上顯示的演員頭像最大數量。';

  @override
  String get settings_interface_show_performer_avatars => '顯示演員頭像';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      '在所有平台的場景卡上顯示演員圖示。';

  @override
  String get settings_interface_performer_avatar_size => '演員頭像大小';

  @override
  String get settings_interface_layout_default => '預設佈局';

  @override
  String get settings_interface_layout_default_desc => '選擇頁面的預設佈局';

  @override
  String get settings_interface_layout_grid => '網格';

  @override
  String get settings_interface_layout_tiktok => '無限捲動';

  @override
  String get settings_interface_scene_details_layout => '場景詳細資訊佈局';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      '寬度足以顯示兩欄時場景頁面的佈局。播放器中的劇院模式按鈕也會變更此設定。';

  @override
  String get settings_interface_scene_details_two_columns => '雙欄';

  @override
  String get scene_view_mode_prompt_title => '選擇場景瀏覽方式';

  @override
  String get scene_view_mode_prompt_grid_desc => '以兩欄網格顯示場景。';

  @override
  String get scene_view_mode_prompt_feed_desc => '在無限滑動的資訊流中逐一瀏覽場景。';

  @override
  String get scene_view_mode_prompt_settings_hint => '之後可在 設定 › 介面設定 中變更。';

  @override
  String get onboarding_got_it => '知道了';

  @override
  String get onboarding_gallery_images_title => '瀏覽圖片';

  @override
  String get onboarding_gallery_images_button =>
      '使用圖庫底部操作列中的圖片按鈕，即可在一個列表中查看所有圖片。';

  @override
  String get onboarding_gallery_images_button_tv =>
      '選擇圖庫頂部工具列中的圖片按鈕，即可在一個列表中查看所有圖片。';

  @override
  String get onboarding_gallery_images_details =>
      '演員、工作室和標籤頁面也會顯示一列其圖片。選擇「查看全部」查看其餘圖片。';

  @override
  String get onboarding_gallery_images_tabs =>
      '更喜歡圖片而不是圖庫？可在 設定 › 介面 › 自訂分頁 中顯示圖片分頁。';

  @override
  String get onboarding_grid_title => '瀏覽場景';

  @override
  String get onboarding_grid_long_press => '長按場景卡片可查看詳情與操作。';

  @override
  String get onboarding_feed_title => '使用資訊流';

  @override
  String get onboarding_feed_long_press => '長按影片可快轉，按住並上滑可進一步加速。';

  @override
  String get onboarding_feed_title_tap => '點擊標題可隱藏控制項，點擊影片可重新顯示。';

  @override
  String get onboarding_feed_chevron => '點擊向上箭頭可顯示更多操作。';

  @override
  String get onboarding_details_title => '觀看場景';

  @override
  String get onboarding_details_swipe_title => '在標題上左右滑動可切換到上一個或下一個場景。';

  @override
  String get onboarding_image_title => '選擇滑動方向';

  @override
  String get settings_develop_reset_onboarding => '重設首次使用提示';

  @override
  String get settings_develop_reset_onboarding_subtitle => '重新顯示一次性提示與選項。';

  @override
  String get settings_develop_reset_onboarding_done => '首次使用提示將再次顯示。';

  @override
  String get settings_interface_grid_columns => '網格欄數';

  @override
  String get settings_interface_image_viewer => '圖片查看器';

  @override
  String get settings_interface_image_viewer_subtitle => '設定全螢幕圖片瀏覽行為';

  @override
  String get settings_interface_swipe_direction => '全螢幕滑動方向';

  @override
  String get settings_interface_swipe_direction_desc => '選擇圖片在全螢幕模式下如何切換';

  @override
  String get settings_interface_swipe_vertical => '垂直';

  @override
  String get settings_interface_swipe_horizontal => '水平';

  @override
  String get settings_interface_waterfall_columns => '瀑布流網格欄數';

  @override
  String get settings_interface_performer_layouts_subtitle => '演員的媒體和圖庫預設';

  @override
  String get settings_interface_studio_layouts_subtitle => '製片商的媒體和圖庫預設';

  @override
  String get settings_interface_tag_layouts_subtitle => '標籤的媒體和圖庫預設';

  @override
  String get settings_server_title => '伺服器設定';

  @override
  String get settings_server_status => '連線狀態';

  @override
  String get settings_server_status_subtitle => '與設定伺服器的即時連線情況';

  @override
  String get settings_server_details => '伺服器詳情';

  @override
  String get settings_server_details_subtitle => '設定端點和驗證方式';

  @override
  String get settings_server_url => 'Stash 位址';

  @override
  String get settings_server_url_helper =>
      '輸入 Stash 伺服器的 URL。如果設定了自訂路徑，請在此處一併填入。';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => '登入失敗';

  @override
  String get settings_server_auth_method => '驗證方式';

  @override
  String get settings_server_allow_self_signed => '允許自簽署 HTTPS 憑證';

  @override
  String get settings_server_auth_apikey => 'API 金鑰';

  @override
  String get settings_server_auth_password => '使用者名稱和密碼';

  @override
  String get settings_server_auth_password_desc =>
      '建議：使用您的 Stash 使用者名稱/密碼工作階段。';

  @override
  String get settings_server_auth_apikey_desc => '使用 API 金鑰進行靜態權杖驗證。';

  @override
  String get settings_server_username => '使用者名稱';

  @override
  String get settings_server_password => '密碼';

  @override
  String get settings_server_login_test => '登入並測試';

  @override
  String get settings_server_test => '測試連線';

  @override
  String get settings_server_logout => '登出';

  @override
  String get settings_server_clear => '清除設定';

  @override
  String settings_server_connected(String version) {
    return '已連線 (Stash $version)';
  }

  @override
  String get settings_server_checking => '正在檢查連線...';

  @override
  String settings_server_failed(String error) {
    return '失敗：$error';
  }

  @override
  String get settings_server_invalid_url => '無效的伺服器網址';

  @override
  String get settings_server_resolve_error => '無法解析伺服器網址。請檢查主機、連接埠和認證。';

  @override
  String get settings_server_logout_confirm => '已登出且 Cookie 已清除。';

  @override
  String get settings_server_profile_add => '新增設定檔';

  @override
  String get settings_server_profile_edit => '編輯設定檔';

  @override
  String get settings_server_profile_name => '設定檔名稱';

  @override
  String get settings_server_profile_delete => '刪除設定檔';

  @override
  String get settings_server_profile_delete_confirm => '您確定要刪除此設定檔嗎？此動作無法復原。';

  @override
  String get settings_server_profile_active => '使用中';

  @override
  String get settings_server_timeout => '請求逾時';

  @override
  String get settings_server_timeout_subtitle =>
      '等待伺服器回應的時間。如果伺服器較慢導致頁面無法載入，請調高此值。';

  @override
  String get settings_server_redirect_check => '檢查影片重新導向';

  @override
  String get settings_server_redirect_check_subtitle =>
      '開啟影片前，檢查其位址是否會轉往其他網站，避免將您的登入憑證傳送到那裡。關閉後影片啟動更快，但請僅在信任伺服器的轉址目標時關閉。';

  @override
  String get settings_server_profile_empty => '未設定伺服器設定檔';

  @override
  String get settings_server_profiles => '伺服器設定檔';

  @override
  String get settings_server_profiles_subtitle => '管理多個 Stash 伺服器連線';

  @override
  String get settings_server_auth_status_logging_in => '驗證狀態：正在登入...';

  @override
  String get settings_server_auth_status_logged_in => '驗證狀態：已登入';

  @override
  String get settings_server_auth_status_logged_out => '驗證狀態：已登出';

  @override
  String get settings_playback_title => '播放設定';

  @override
  String get settings_playback_behavior => '播放行為';

  @override
  String get settings_playback_behavior_subtitle => '預設播放和背景處理';

  @override
  String get settings_playback_feed_random => '從隨機位置開始播放Feed';

  @override
  String get settings_playback_feed_random_subtitle =>
      '在Feed模式下播放場景時，從影片長度的0%到90%之間的隨機位置開始播放';

  @override
  String get settings_playback_resume_position => '從上次播放位置恢復';

  @override
  String get settings_playback_resume_position_subtitle =>
      '打開影片時，自動從上次中斷的地方繼續播放';

  @override
  String get settings_playback_controls_auto_hide => '播放器控制項自動隱藏延遲';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      '影片播放時控制項保持顯示的時間。';

  @override
  String get settings_playback_timeout => '影片串流逾時';

  @override
  String get settings_playback_timeout_subtitle =>
      '等待伺服器傳送影片資料的時間。如果伺服器較慢導致影片無法開始播放，請調高此值。從下一個開啟的影片起生效。';

  @override
  String get settings_playback_swipe_seek => '滑動跳轉靈敏度';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      '在影片上滑動或拖曳時跳轉的距離。數值越大，跳轉越遠。';

  @override
  String get settings_playback_end_behavior => '播放結束時的行為';

  @override
  String get settings_playback_end_behavior_subtitle => '目前播放結束後該怎麼辦';

  @override
  String get settings_playback_end_behavior_stop => '停止';

  @override
  String get settings_playback_end_behavior_loop => '循環當前場景';

  @override
  String get settings_playback_end_behavior_next => '播放下一個場景';

  @override
  String get settings_playback_autoplay => '自動播放下一個場景';

  @override
  String get settings_playback_autoplay_subtitle => '當目前播放結束時自動播放下一個場景';

  @override
  String get settings_playback_background => '背景播放';

  @override
  String get settings_playback_background_subtitle => '應用程式在背景執行時保持音訊播放';

  @override
  String get settings_playback_audio_focus => '其他應用程式播放媒體時暫停';

  @override
  String get settings_playback_audio_focus_subtitle =>
      '當其他應用程式取得音訊焦點時暫停 StashFlow。關閉後允許同時播放。';

  @override
  String get settings_playback_system_controls => '系統媒體控制項';

  @override
  String get settings_playback_system_controls_subtitle =>
      '在通知欄和鎖定畫面顯示播放控制項，並回應耳機按鍵。關閉後 Android 可能會停止背景播放。';

  @override
  String get settings_playback_auto_pip => '離開時子母畫面';

  @override
  String get settings_playback_auto_pip_subtitle =>
      '播放場景時離開 StashFlow，會在子母畫面視窗中繼續觀看。返回後恢復到先前所在的頁面。';

  @override
  String get settings_playback_subtitles => '字幕設定';

  @override
  String get settings_playback_subtitles_subtitle => '自動載入和外觀';

  @override
  String get settings_playback_subtitle_lang => '預設字幕語言';

  @override
  String get player_stream_resolution => '解析度';

  @override
  String get player_stream_original => '原始畫質';

  @override
  String get player_stream_source => '串流來源';

  @override
  String get player_stream_direct => '直連';

  @override
  String get settings_playback_stream_source => '預設串流來源';

  @override
  String get settings_playback_stream_source_subtitle => '開始播放時使用；無法使用時改用直連';

  @override
  String get settings_playback_stream_resolution => '預設解析度';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      '用於轉碼來源；不可用時使用較低的解析度';

  @override
  String get settings_playback_subtitle_lang_subtitle => '如果可用則自動載入';

  @override
  String get settings_playback_subtitle_size => '字幕字體大小';

  @override
  String get settings_playback_subtitle_pos => '字幕垂直位置';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '距離底部 $percent%';
  }

  @override
  String get settings_playback_subtitle_align => '字幕文字對齊方式';

  @override
  String get settings_playback_subtitle_align_subtitle => '多行字幕的對齊方式';

  @override
  String get settings_playback_seek_double_tap => '雙擊左/右尋找 10 秒';

  @override
  String get settings_playback_seek_drag => '拖動時間軸進行尋找';

  @override
  String get settings_playback_gravity_orientation => '重力控制的方向';

  @override
  String get settings_playback_open_fullscreen => '以全螢幕模式開啟場景';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      '以全螢幕模式開啟所選和隨機場景。上一個和下一個場景會保留目前檢視。';

  @override
  String get settings_playback_controls_layout => '播放器控制項';

  @override
  String get settings_playback_controls_layout_subtitle =>
      '選擇要顯示哪些播放器按鈕、它們的順序與位置';

  @override
  String get settings_playback_controls_inline => '內嵌';

  @override
  String get settings_playback_controls_fullscreen => '全螢幕';

  @override
  String get settings_playback_controls_bottom => '底部列';

  @override
  String get settings_playback_controls_top_right => '右上角';

  @override
  String get player_control_playlist => '播放清單';

  @override
  String get player_control_theater => '劇院模式';

  @override
  String get scene_details_pull_fullscreen => '下拉進入全螢幕';

  @override
  String get scene_details_release_fullscreen => '放開進入全螢幕';

  @override
  String get player_control_volume => '音量';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      '允許使用裝置感測器在相符方向之間旋轉（例如：將橫向向左/向右翻轉）。';

  @override
  String get settings_playback_subtitle_lang_none_disabled => '無（停用）';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one => '自動（僅有一個時）';

  @override
  String get settings_playback_subtitle_lang_english => '英語';

  @override
  String get settings_playback_subtitle_lang_chinese => '中文';

  @override
  String get settings_playback_subtitle_lang_german => '德語';

  @override
  String get settings_playback_subtitle_lang_french => '法語';

  @override
  String get settings_playback_subtitle_lang_spanish => '西班牙語';

  @override
  String get settings_playback_subtitle_lang_italian => '義大利語';

  @override
  String get settings_playback_subtitle_lang_japanese => '日語';

  @override
  String get settings_playback_subtitle_lang_korean => '韓語';

  @override
  String get settings_playback_subtitle_align_left => '靠左';

  @override
  String get settings_playback_subtitle_align_center => '置中';

  @override
  String get settings_playback_subtitle_align_right => '靠右';

  @override
  String get settings_support_title => '支援';

  @override
  String get settings_support_diagnostics => '診斷和專案資訊';

  @override
  String get settings_support_diagnostics_subtitle =>
      '當您需要協助時，開啟執行階段記錄或跳轉至儲存庫。';

  @override
  String get settings_support_update_available => '有可用更新';

  @override
  String get settings_support_update_available_subtitle => 'GitHub 上有較新版本';

  @override
  String settings_support_update_to(String version) {
    return '更新至 $version';
  }

  @override
  String get settings_support_update_to_subtitle => '新功能和改進正在等著您。';

  @override
  String get settings_support_update_channel => '更新通道';

  @override
  String get settings_support_update_channel_subtitle => '內建版本檢查所跟隨的發佈版本';

  @override
  String get settings_support_update_channel_stable => '穩定版';

  @override
  String get settings_support_update_channel_nightly => '每夜版';

  @override
  String get settings_develop_force_update_dialog => '啟動時始終顯示更新對話框';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      '即使已是最新版本，每次啟動時也顯示更新對話框';

  @override
  String get settings_support_about => '關於';

  @override
  String get settings_support_about_subtitle => '專案和原始碼資訊';

  @override
  String get settings_support_version => '版本';

  @override
  String get settings_support_version_loading => '正在載入版本資訊...';

  @override
  String get settings_support_version_unavailable => '無法取得版本資訊';

  @override
  String get settings_support_github => 'GitHub 儲存庫';

  @override
  String get settings_support_github_subtitle => '查看原始碼並回報問題';

  @override
  String get settings_support_github_error => '無法開啟 GitHub 連結';

  @override
  String get settings_support_issues => '報告問題';

  @override
  String get settings_support_issues_subtitle => '透過報告錯誤幫助改進 StashFlow';

  @override
  String get settings_develop_title => '開發';

  @override
  String get settings_develop_enable_logging => '啟用調試日誌';

  @override
  String get settings_develop_enable_logging_subtitle => '記錄應用程式日誌以供排查問題';

  @override
  String get settings_develop_save_error_logs => '伺服器發生錯誤時自動儲存日誌';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      '將錯誤發生前的日誌儲存到安全儲存空間，僅保留最新的 20 份。需要啟用調試日誌。';

  @override
  String get settings_develop_clear_error_logs => '清除已儲存的伺服器錯誤日誌';

  @override
  String get settings_develop_clear_error_logs_subtitle => '從安全儲存空間刪除所有已儲存的日誌。';

  @override
  String get settings_develop_clear_error_logs_done => '已清除儲存的日誌。';

  @override
  String get settings_develop_clear_error_logs_failed => '無法清除已儲存的日誌。';

  @override
  String get settings_develop_error_log_lines => '儲存錯誤前的行數';

  @override
  String get settings_develop_saved_error_logs => '已儲存的伺服器錯誤日誌';

  @override
  String get settings_develop_no_saved_error_logs => '沒有已儲存的伺服器錯誤日誌。';

  @override
  String get settings_develop_saved_error_logs_failed => '無法讀取已儲存的日誌。';

  @override
  String get settings_develop_diagnostics => '診斷工具';

  @override
  String get settings_develop_diagnostics_subtitle => '疑難排解和效能';

  @override
  String get settings_develop_video_debug => '顯示視訊偵錯資訊';

  @override
  String get settings_develop_video_debug_subtitle => '在視訊播放器上以疊加層方式顯示技術播放細節。';

  @override
  String get settings_develop_log_viewer => '偵錯記錄檢視器';

  @override
  String get settings_develop_log_viewer_subtitle => '開啟應用程式內記錄的即時檢視。';

  @override
  String get settings_develop_logs_copied => '日誌已複製到剪貼簿';

  @override
  String get settings_develop_no_logs => '尚無日誌。與應用互動以捕捉日誌。';

  @override
  String get settings_server_auth_basic => '基礎認證';

  @override
  String get settings_server_auth_bearer => 'Bearer 權杖';

  @override
  String get settings_server_auth_basic_desc =>
      '發送 \'Authorization: Basic <base64(user:pass)>\' 請求頭。';

  @override
  String get settings_server_auth_bearer_desc =>
      '發送 \'Authorization: Bearer <token>\' 請求頭。';

  @override
  String get common_edit => '編輯';

  @override
  String get common_resolution => '解析度';

  @override
  String get common_orientation => '方向';

  @override
  String get common_landscape => '橫向';

  @override
  String get common_portrait => '縱向';

  @override
  String get common_square => '正方形';

  @override
  String get performers_filter_saved => '篩選偏好已儲存為預設值';

  @override
  String get images_title => '圖片';

  @override
  String get images_filter_title => '篩選圖片';

  @override
  String get images_filter_saved => '篩選偏好已儲存為預設設定';

  @override
  String get images_sort_title => '排序圖片';

  @override
  String get images_sort_saved => '排序首選項已儲存為預設值';

  @override
  String get image_rating_updated => '圖片評分已更新。';

  @override
  String get gallery_rating_updated => '圖庫評分已更新。';

  @override
  String get common_image => '圖片';

  @override
  String get common_gallery => '圖庫';

  @override
  String get images_gallery_rating_unavailable => '圖庫評分僅在瀏覽圖庫時可用。';

  @override
  String images_rating(String rating) {
    return '評分：$rating / 5';
  }

  @override
  String get images_filtered_by_gallery => '按圖庫篩選';

  @override
  String get images_slideshow_need_two => '幻燈片播放至少需要 2 張圖片。';

  @override
  String get images_slideshow_start_title => '開始幻燈片播放';

  @override
  String images_slideshow_interval(num seconds) {
    return '間隔：${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return '過渡：${ms}ms';
  }

  @override
  String get common_forward => '向前';

  @override
  String get common_backward => '向後';

  @override
  String get images_slideshow_loop_title => '循環幻燈片播放';

  @override
  String get common_cancel => '取消';

  @override
  String get common_start => '開始';

  @override
  String get common_done => '完成';

  @override
  String get settings_keybind_assign_shortcut => '分配快速鍵';

  @override
  String get settings_keybind_press_any => '按任何鍵組合...';

  @override
  String get scenes_select_tags => '選取標籤';

  @override
  String get scenes_no_scrapers => '沒有可用的抓取器';

  @override
  String get scenes_select_scraper => '選取抓取器';

  @override
  String get scenes_no_results_found => '未找到結果';

  @override
  String get scenes_select_result => '選擇結果';

  @override
  String scenes_scrape_failed(String error) {
    return '抓取失敗：$error';
  }

  @override
  String get scenes_updated_successfully => '場景更新成功';

  @override
  String scenes_update_failed(String error) {
    return '場景更新失敗：$error';
  }

  @override
  String get scenes_edit_title => '編輯場景';

  @override
  String get scenes_field_studio => '製片商';

  @override
  String get scenes_field_tags => '標籤';

  @override
  String get scenes_field_urls => '連結';

  @override
  String get scenes_edit_performer => '編輯演員';

  @override
  String get scenes_edit_studio => '編輯製片商';

  @override
  String get common_no_title => '無標題';

  @override
  String get scenes_select_studio => '選取製片商';

  @override
  String get scenes_select_performers => '選取演員';

  @override
  String get scenes_unmatched_scraped_tags => '未符合的擷取標籤';

  @override
  String get scenes_unmatched_scraped_performers => '未符合的擷取演員';

  @override
  String get scenes_no_matching_performer_found => '在資料庫中找不到符合的演員';

  @override
  String get common_unknown => '未知';

  @override
  String scenes_studio_id_prefix(String id) {
    return '製片商 ID：$id';
  }

  @override
  String get tags_search_placeholder => '搜尋標籤...';

  @override
  String get scenes_duration_short => '< 5分鐘';

  @override
  String get scenes_duration_medium => '5-20分鐘';

  @override
  String get scenes_duration_long => '> 20分鐘';

  @override
  String get details_scene_fingerprint_query => '場景指紋查詢';

  @override
  String get scenes_available_scrapers => '可用的抓取器';

  @override
  String get scrape_results_existing => '已存在';

  @override
  String get scrape_results_scraped => '已抓取';

  @override
  String get stats_refresh_statistics => '重新整理統計數據';

  @override
  String get stats_library_stats => '圖書館統計';

  @override
  String get stats_stash_glance => '您的藏品一目了然';

  @override
  String get stats_content => '內容';

  @override
  String get stats_organization => '組織';

  @override
  String get stats_activity => '活動';

  @override
  String get stats_scenes => '場景';

  @override
  String get stats_galleries => '圖庫';

  @override
  String get stats_performers => '演員';

  @override
  String get stats_studios => '製片商';

  @override
  String get stats_groups => '團體';

  @override
  String get stats_tags => '標籤';

  @override
  String get stats_total_plays => '總播放次數';

  @override
  String stats_unique_items(int count) {
    return '$count 個唯一項目';
  }

  @override
  String get stats_total_o_count => '總 O 計數';

  @override
  String get cast_airplay_pairing => '隔空播放配對';

  @override
  String get cast_enter_pin => '輸入電視上顯示的 4 位 PIN 碼';

  @override
  String get cast_pair => '配對';

  @override
  String cast_connecting_to(String deviceName) {
    return '正在連線到 $deviceName...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return '正在投放到 $deviceName';
  }

  @override
  String cast_pairing_failed(String error) {
    return '配對失敗：$error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return '投放失敗：$error';
  }

  @override
  String get cast_searching => '正在搜尋設備...';

  @override
  String get cast_cast_to_device => '投射到設備';

  @override
  String get settings_storage_images => '圖片';

  @override
  String get settings_storage_videos => '影片';

  @override
  String get settings_storage_database => '資料庫';

  @override
  String get settings_storage_clearing_image => '正在清除圖像快取...';

  @override
  String get settings_storage_clearing_video => '清除視訊快取...';

  @override
  String get settings_storage_clearing_database => '清除資料庫快取...';

  @override
  String get settings_storage_cleared_image => '影像快取已清除';

  @override
  String get settings_storage_cleared_video => '視訊快取已清除';

  @override
  String get settings_storage_cleared_database => '資料庫快取已清除';

  @override
  String get settings_storage_clear => '清除';

  @override
  String get settings_storage_error_loading => '載入大小時發生錯誤';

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
  String get settings_storage_unlimited => '無限';

  @override
  String get settings_storage_limits => '限制';

  @override
  String get settings_storage_limits_subtitle => '設定最大快取大小';

  @override
  String get settings_storage_max_image_cache => '最大圖像快取 (MB)';

  @override
  String get settings_storage_max_video_cache => '最大視訊快取 (MB)';

  @override
  String get settings_storage => '儲存與快取';

  @override
  String get settings_storage_usage => '儲存佔用';

  @override
  String get settings_storage_usage_subtitle => '目前快取佔用空間';

  @override
  String get settings_storage_subtitle => '管理本地快取和儲存限制';

  @override
  String get performers_field_name => '姓名';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => '詳情';

  @override
  String get performers_field_birth_year => '出生年份';

  @override
  String get performers_field_age => '年齡';

  @override
  String get performers_field_death_year => '去世年份';

  @override
  String get performers_field_scene_count => '場景數';

  @override
  String get performers_field_image_count => '圖片數';

  @override
  String get performers_field_gallery_count => '圖庫數';

  @override
  String get performers_field_play_count => '播放次數';

  @override
  String get performers_field_o_counter => 'O-計數器';

  @override
  String get performers_field_tag_count => '標籤數';

  @override
  String get performers_field_created_at => '建立於';

  @override
  String get performers_field_updated_at => '更新於';

  @override
  String get galleries_field_title => '標題';

  @override
  String get galleries_field_details => '詳情';

  @override
  String get galleries_field_date => '日期';

  @override
  String get galleries_field_performer_age => '演員年齡';

  @override
  String get galleries_field_performer_count => '演員人數';

  @override
  String get galleries_field_tag_count => '標籤數';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => '路徑';

  @override
  String get galleries_field_checksum => '校驗和';

  @override
  String get galleries_field_image_count => '圖片數';

  @override
  String get galleries_field_file_count => '檔案數';

  @override
  String get galleries_field_created_at => '建立於';

  @override
  String get galleries_field_updated_at => '更新於';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => '標題';

  @override
  String get images_field_details => '詳情';

  @override
  String get images_field_path => '路徑';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => '檔案數';

  @override
  String get images_field_o_counter => 'O-計數器';

  @override
  String get studios_field_name => '名稱';

  @override
  String get studios_field_details => '詳情';

  @override
  String get studios_field_aliases => '別名';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => '標籤數';

  @override
  String get studios_field_scene_count => '場景數';

  @override
  String get studios_field_image_count => '圖片數';

  @override
  String get studios_field_gallery_count => '圖庫數';

  @override
  String get studios_field_sub_studio_count => '下級製片商數量';

  @override
  String get studios_field_created_at => '建立於';

  @override
  String get studios_field_updated_at => '更新於';

  @override
  String get scenes_field_performer_age => '演員年齡';

  @override
  String get scenes_field_performer_count => '演員人數';

  @override
  String get scenes_field_tag_count => '標籤數';

  @override
  String get scenes_field_code => '代碼';

  @override
  String get scenes_field_details => '詳情';

  @override
  String get scenes_field_director => '導演';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => '日期';

  @override
  String get scenes_field_path => '路徑';

  @override
  String get scenes_field_captions => '字幕';

  @override
  String get scenes_field_duration => '時長（秒）';

  @override
  String get scenes_field_bitrate => '位元率';

  @override
  String get scenes_field_video_codec => '視訊編碼';

  @override
  String get scenes_field_audio_codec => '音訊編碼';

  @override
  String get scenes_field_framerate => '幀率';

  @override
  String get scenes_field_file_count => '檔案數';

  @override
  String get scenes_field_play_count => '播放次數';

  @override
  String get scenes_field_play_duration => '播放時長';

  @override
  String get scenes_field_o_counter => 'O-計數器';

  @override
  String get scenes_field_last_played_at => '最後播放於';

  @override
  String get scenes_field_resume_time => '恢復時間';

  @override
  String get scenes_field_interactive_speed => '交互速度';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID 數量';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => '校驗和';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => '建立於';

  @override
  String get scenes_field_updated_at => '更新於';

  @override
  String get cast_stopped_resuming_locally => '投放已停止，將在本機恢復播放';

  @override
  String get cast_stop_casting => '停止投放';

  @override
  String get cast_cast => '投放';

  @override
  String get common_add => '新增';

  @override
  String get common_remove => '移除';

  @override
  String get common_clear => '清除';

  @override
  String get common_download => '下載';

  @override
  String get common_star => '收藏';

  @override
  String get settings_interface_card_title_font_size => '卡片標題字體大小';

  @override
  String get common_hint_date => 'YYYY-MM-DD';

  @override
  String get common_hint_url => 'https://...';

  @override
  String get common_hint_hex => 'FF0F766E';

  @override
  String common_px(int value) {
    return '$value 像素';
  }

  @override
  String common_pt(int value) {
    return '$value 點';
  }

  @override
  String common_percent(int value) {
    return '$value%';
  }

  @override
  String get saving_video => '正在儲存到相簿...';

  @override
  String get saved_to_album => '已儲存到 StashFlow 相簿';

  @override
  String gallery_error(String message) {
    return '相簿錯誤：$message';
  }

  @override
  String failed_to_save(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get saving_image => '正在儲存圖片...';

  @override
  String common_select(String label) {
    return '選擇 $label';
  }

  @override
  String common_saved_to(String path) {
    return '儲存至 $path';
  }

  @override
  String get recent_searches => '最近搜尋';

  @override
  String get initializing_player => '正在初始化播放器...';

  @override
  String get sort_scenes => '排序場景';

  @override
  String get failed_to_load_tap_to_retry => '載入失敗。點擊重試。';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      '您要前往發佈頁面下載嗎？';

  @override
  String get to_get_started_configure_stash_server =>
      '要開始使用，您需要設定 Stash 伺服器的連線詳細資訊。';

  @override
  String get loading => '載入中';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => '演員篩選';

  @override
  String get update_download_install_prompt => '立即下載並安裝，或開啟發佈頁面查看詳細資訊。';

  @override
  String get update_download_and_install => '下載並安裝';

  @override
  String get update_downloading => '正在下載更新…';

  @override
  String update_downloading_progress(int percent) {
    return '正在下載更新… $percent%';
  }

  @override
  String get update_ready_to_install => '更新已準備好安裝。';

  @override
  String get update_install => '安裝';

  @override
  String get update_install_permission_required =>
      '請允許 StashFlow 安裝不明的應用程式，然後返回此處繼續。';

  @override
  String get update_download_failed => '無法下載更新。請檢查網路連線後再試一次。';

  @override
  String get update_install_failed => '無法開啟系統安裝程式。';

  @override
  String update_available(String version) {
    return 'StashFlow 的新版本（$version）已發佈。';
  }

  @override
  String details_failed_update_favorite(String error) {
    return '更新收藏失敗：$error';
  }

  @override
  String get scene_info_id => '場景ID';

  @override
  String get scene_info_original_file_path => '原始檔案路徑';

  @override
  String get scene_info_resume_time => '恢復時間';

  @override
  String get scene_info_play_duration => '播放時長';

  @override
  String get scene_info_urls => '網址';

  @override
  String get scene_info_resolution => '解析度';

  @override
  String get scene_info_bitrate => '位元率';

  @override
  String get scene_info_frame_rate => '幀率';

  @override
  String get scene_info_format => '格式';

  @override
  String get scene_info_video_codec => '視訊編解碼器';

  @override
  String get scene_info_audio_codec => '音訊編解碼器';

  @override
  String get scene_info_stream => '串流';

  @override
  String get scene_info_preview => '預覽';

  @override
  String get scene_info_preview_unavailable => '預覽影片無法使用';

  @override
  String get scene_info_screenshot => '螢幕截圖';

  @override
  String get scene_info_cover => '封面';

  @override
  String get scene_info_caption => '標題';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => '精靈圖';

  @override
  String get scene_info_technical => '技術資訊';

  @override
  String scene_studio_id(String id) {
    return 'ID：$id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 星星',
      one: '1 顆星',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow 啟動失敗';

  @override
  String get main_startup_failed_desc => '在應用程式完成初始化之前啟動服務失敗。檢查診斷後重新啟動應用程式。';

  @override
  String common_searching_for(String query) {
    return '正在搜尋：“$query”';
  }

  @override
  String get cast_device => '裝置';

  @override
  String get auth_enter_passcode => '輸入您的密碼以繼續。';

  @override
  String get auth_unlock => '解鎖';

  @override
  String get auth_incorrect_passcode => '密碼不正確';

  @override
  String get auth_app_locked => '應用程式已鎖定';

  @override
  String get settings_security_passcode => '密碼';

  @override
  String get settings_security_passcode_configured => '已設定';

  @override
  String get settings_security_passcode_not_configured => '未設定';

  @override
  String get settings_security_passcode_saved => '密碼已儲存';

  @override
  String get settings_security_passcode_removed => '密碼已刪除';

  @override
  String get settings_security_enable_app_lock => '啟用應用程式鎖定';

  @override
  String get settings_security_enable_app_lock_subtitle => '應用程式恢復/啟動時需要密碼。';

  @override
  String get settings_security_lock_on_launch => '鎖定應用程式啟動';

  @override
  String get settings_security_lock_on_launch_subtitle => '應用程式開啟時立即詢問密碼。';

  @override
  String get settings_security_biometric_unlock => '使用生物辨識解鎖';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      '使用指紋或臉部解鎖。密碼仍可作為備用方式。';

  @override
  String get auth_use_biometrics => '使用生物辨識';

  @override
  String get auth_biometric_reason => '解鎖 StashFlow';

  @override
  String get settings_security_background_lock_timer => '背景鎖定計時器';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      '應用程式在鎖定之前可以在背景停留多長時間。';

  @override
  String get settings_security_recents_preview => '最近使用的應用程式預覽';

  @override
  String get settings_security_recents_preview_subtitle =>
      'StashFlow 在 Android 最近使用的應用程式畫面中的顯示方式。';

  @override
  String get settings_security_recents_hidden => '隱藏';

  @override
  String get settings_security_recents_blurred => '模糊';

  @override
  String get settings_security_recents_normal => '正常';

  @override
  String get settings_security_set_passcode => '設定密碼';

  @override
  String get settings_security_passcode_prompt => '密碼（4–8 位數字）';

  @override
  String get settings_security_confirm_passcode => '確認';

  @override
  String get settings_security_error_numeric => '僅使用 4–8 位數字。';

  @override
  String get settings_security_error_mismatch => '密碼不符。';

  @override
  String get common_change => '變更';

  @override
  String get common_set => '設定';

  @override
  String get common_immediately => '立即';

  @override
  String common_sec(int value) {
    return '$value 秒';
  }

  @override
  String common_min(int value) {
    return '$value 分鐘';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => '安全';

  @override
  String get settings_security_subtitle => '應用鎖和密碼設定';

  @override
  String get settings_security_app_lock => '應用鎖';

  @override
  String get settings_security_app_lock_subtitle => '應用程式進入背景後，需使用密碼才能存取。';

  @override
  String get common_saved_filters => '已儲存的篩選條件';

  @override
  String get tools => '工具';

  @override
  String get tools_section_subtitle => '場景維護與中繼資料工作流程。';

  @override
  String get tools_scene_deduplication_subtitle => '查找並管理重複的場景。';

  @override
  String get tools_scene_tagger_subtitle => '使用 Stash-box 擷取目前場景頁面。';

  @override
  String get preset_deleted => '預設已刪除';

  @override
  String get delete_preset => '刪除預設';

  @override
  String get common_delete => '刪除';

  @override
  String get save_preset => '儲存預設';

  @override
  String get no_saved_presets => '沒有儲存的預設';

  @override
  String get scene_tagger => '場景標註';

  @override
  String get scene_tagger_current_page => '目前頁面';

  @override
  String get scene_tagger_random_unorganized => '隨機未整理場景';

  @override
  String get scene_tagger_hide_unmatched => '隱藏未配對的場景';

  @override
  String scene_tagger_create_performers(String names) {
    return '套用時建立未配對的演員：$names';
  }

  @override
  String get scene_tagger_status => '狀態';

  @override
  String get scene_tagger_no_match => '找不到相符的項目';

  @override
  String get scene_tool_scroll_for_more => '向下捲動以查看更多設定';

  @override
  String get page_size => '每頁數量';

  @override
  String get mode => '模式';

  @override
  String get sort => '排序';

  @override
  String get desc => '降冪';

  @override
  String get asc => '升冪';

  @override
  String get filter => '篩選';

  @override
  String get load_preset => '載入預設';

  @override
  String get preset => '預設';

  @override
  String get stash_box_scraper => 'Stash Box 擷取器';

  @override
  String get start_tagging => '開始標註';

  @override
  String get stop => '停止';

  @override
  String get open_scene => '開啟場景';

  @override
  String get skip => '跳過';

  @override
  String get apply => '套用';

  @override
  String get selected => '已選擇';

  @override
  String get select => '選擇';

  @override
  String get preview => '預覽';

  @override
  String get delete_scene => '刪除場景';

  @override
  String get metadata_only => '僅中繼資料';

  @override
  String get files => '檔案';

  @override
  String get scene_deleted => '場景已刪除';

  @override
  String get delete_metadata => '刪除中繼資料';

  @override
  String get delete_files => '刪除檔案';

  @override
  String get scene_deduplication => '場景去重';

  @override
  String get no_duplicates_found => '沒有發現重複項。';

  @override
  String get search_accuracy => '搜尋準確率';

  @override
  String get duration_difference => '持續時間差異';

  @override
  String get only_select_matching_codecs => '僅選擇相符的編解碼器';

  @override
  String get select_scenes => '選擇場景';

  @override
  String get all_but_largest_resolution => '除最大解析度外的所有解析度';

  @override
  String get all_but_largest_file => '除最大檔案外的所有檔案';

  @override
  String get all_but_oldest => '除最舊項外全部';

  @override
  String get all_but_youngest => '除最新項外全部';

  @override
  String get select_none => '取消全選';

  @override
  String get merge => '合併';

  @override
  String get previous_page => '上一頁';

  @override
  String get next_page => '下一頁';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return '第 $page 頁，共 $totalPages 頁';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return '結果 $index / $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '刪除“$name”？此操作無法撤銷。';
  }

  @override
  String get enter_preset_name => '輸入預設名稱';

  @override
  String get delete_scene_confirm => '您確定要刪除該場景嗎？';

  @override
  String delete_selected_count(int selectedCount) {
    return '刪除所選內容 ($selectedCount)';
  }

  @override
  String get saved_presets => '已儲存的預設';

  @override
  String get current_settings => '目前設定';

  @override
  String get available_presets => '可用預設';

  @override
  String get existing_names_are_overwritten => '現有名稱將會被覆寫';

  @override
  String get active_settings_saved_server => '目前生效的設定將儲存到伺服器。';

  @override
  String failed_to_save_filter(String error) {
    return '無法儲存篩選器：$error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return '無法刪除預設：$error';
  }

  @override
  String sort_label(String sortLabel) {
    return '排序：$sortLabel';
  }

  @override
  String filters_count(int count) {
    return '篩選器：$count';
  }

  @override
  String search_label(String query) {
    return '搜尋：$query';
  }

  @override
  String failed_to_load_presets(String error) {
    return '無法載入預設：$error';
  }

  @override
  String saved_item(String item) {
    return '已儲存 $item';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return '無法載入 Stash Box：$error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '刪除 $count 個場景？';
  }

  @override
  String get delete_scenes_help => '選擇僅刪除 Stash 中繼資料，還是同時刪除場景檔案及其產生的輔助檔案。';

  @override
  String deleted_n_scenes(int count) {
    return '已刪除 $count 個場景';
  }

  @override
  String delete_failed_error(String error) {
    return '刪除失敗：$error';
  }

  @override
  String get configuration => '設定';

  @override
  String missing_phashes_for_scenes(int count) {
    return '$count 個場景缺少感知雜湊。請執行感知雜湊產生任務。';
  }

  @override
  String get merge_editing_not_wired => 'StashFlow 尚未支援合併編輯。';

  @override
  String duplicate_sets_count(int count) {
    return '$count 組重複項';
  }

  @override
  String duplicate_set_number(int number) {
    return '重複組 $number';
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
      other: '$countString 個標籤',
      one: '1 個標籤',
      zero: '無標籤',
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
      other: '$countString 個分組',
      one: '1 個分組',
      zero: '無分組',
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
      other: '$countString 個標記',
      one: '1 個標記',
      zero: '無標記',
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
      other: '$countString 個圖庫',
      one: '1 個圖庫',
      zero: '無圖庫',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '已檢查 $checked 項 • $matches 個符合項目';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return '本頁 $count 個場景';
  }

  @override
  String get no_matched_scenes_yet => '還沒有符合的場景。';

  @override
  String get no_scenes_match_configuration => '沒有場景符合此設定。';

  @override
  String scene_tagger_checked_count(int count) {
    return '已檢查 $count 項';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => '長按查看資料庫統計';

  @override
  String get scene_details_marker_created => '標記已建立';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return '無法建立標記：$error';
  }

  @override
  String get scene_details_delete_marker_title => '刪除標記';

  @override
  String scene_details_delete_marker_content(String title) {
    return '刪除標記“$title”嗎？';
  }

  @override
  String get scene_details_marker_deleted => '標記已刪除';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return '無法刪除標記：$error';
  }

  @override
  String get scene_details_add_marker => '新增標記';

  @override
  String get scene_details_create_marker => '建立';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return '刪除標記 $title';
  }

  @override
  String get scenes_page_markers_tooltip => '標記';

  @override
  String get auto_marker_name => '標記名稱';

  @override
  String get auto_missing_field => '缺少欄位';

  @override
  String get filter_markers_title => '篩選標記';

  @override
  String get marker_title => '標記';

  @override
  String get duration_title => '時長';

  @override
  String get scene_title => '場景';

  @override
  String get dates_title => '日期';

  @override
  String get created_at_title => '建立於';

  @override
  String get updated_at_title => '更新於';

  @override
  String get scene_date_title => '場景日期';

  @override
  String get scene_created_at_title => '場景建立於';

  @override
  String get scene_updated_at_title => '場景更新於';

  @override
  String get organized_title => '已整理';

  @override
  String get interactive_title => '互動';

  @override
  String get scraped_metadata_title => '擷取的中繼資料';

  @override
  String get local_scene_title => '本機場景';

  @override
  String get sort_markers_title => '對標記進行排序';

  @override
  String get markers_title => '標記';

  @override
  String get sub_group_count_title => '子組計數';

  @override
  String get markers_browsing_mode_subtitle => '標記的預設瀏覽模式';

  @override
  String get stats_subtitle_0_gb => '0.00GB';

  @override
  String get stats_subtitle_0_unique_items => '0 件獨特物品';

  @override
  String get markers_search_hint => '搜尋標記';

  @override
  String get tags_title => '標籤';

  @override
  String get scenes_title => '場景';

  @override
  String get settings_config_backup_title => '應用程式設定';

  @override
  String get settings_config_backup_subtitle => '儲存或取代使用者可見的設定與伺服器設定檔';

  @override
  String get settings_config_export => '儲存設定';

  @override
  String get settings_config_import => '匯入設定';

  @override
  String get settings_config_include_credentials => '以明文包含憑證';

  @override
  String get settings_config_credentials_warning =>
      '任何擁有此檔案的人都可以讀取你的伺服器憑證和應用程式鎖定密碼。';

  @override
  String get settings_config_exported => '設定已儲存';

  @override
  String get settings_config_import_title => '取代應用程式設定？';

  @override
  String settings_config_import_summary(int profileCount) {
    return '此檔案包含 $profileCount 個伺服器設定檔。匯入會取代目前所有使用者可見的設定與設定檔。';
  }

  @override
  String get settings_config_import_confirm => '取代設定';

  @override
  String get settings_config_imported => '設定已匯入。重新啟動應用程式以套用所有設定。';

  @override
  String get settings_config_invalid => '設定檔無效或不受支援。';

  @override
  String get settings_config_plaintext_label => '憑證會以可讀文字形式儲存在匯出的檔案中。';

  @override
  String get scenes_field_production_date => '製作日期';

  @override
  String get sort_o_count_all => '高潮次數（含下屬製片商）';

  @override
  String get sort_performers_count_all => '演員數量（含下屬製片商）';

  @override
  String get sort_scene_marker_count => '場景標記數量';

  @override
  String get sort_sub_group_description => '子集合說明';

  @override
  String get sort_sub_group_order => '子集合排序';

  @override
  String get sort_scene_id => '場景 ID';

  @override
  String get sort_scenes_updated_at => '場景更新時間';

  @override
  String get filter_ids => 'ID（以逗號分隔）';

  @override
  String get filter_excluded_ids => '排除的 ID（以逗號分隔）';

  @override
  String get filter_depth => '階層深度';

  @override
  String get filter_distance => '距離';

  @override
  String get filter_endpoint => '端點';

  @override
  String get filter_custom_fields => '自訂欄位';

  @override
  String get filter_field => '欄位';

  @override
  String get filter_values => '值（以逗號分隔）';

  @override
  String get filter_folder => '資料夾';

  @override
  String get filter_photographer => '攝影師';

  @override
  String get settings_playback_mpv_title => '影片解碼與輸出';

  @override
  String get settings_playback_mpv_subtitle =>
      '套用至新建立的播放器。請重新啟動應用程式，以更新播放中的影片和已預載的動態牆播放器。';

  @override
  String get settings_playback_mpv_vo => '影片輸出 (vo)';

  @override
  String get settings_playback_mpv_hwdec => '硬體解碼 (hwdec)';

  @override
  String get settings_playback_mpv_default => '平台預設';

  @override
  String get settings_playback_mpv_software => '軟體解碼 (no)';

  @override
  String get settings_playback_mpv_auto => '自動 (auto)';

  @override
  String get settings_playback_mpv_auto_safe => '自動選擇安全模式 (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy => '自動回拷 (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU 輸出 (gpu)';

  @override
  String get settings_playback_mpv_libmpv => '嵌入式輸出 (libmpv)';

  @override
  String get settings_playback_mpv_embed => 'Android 直接輸出 (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec => 'Android 硬體解碼器 (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android 硬體解碼器，回拷模式 (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Android 直接輸出會選擇 mediacodec 解碼，不支援 mpv 繪製的字幕或影片濾鏡。選擇其他解碼器將恢復預設輸出。';

  @override
  String get settings_playback_mpv_gpu_next => 'GPU next 輸出（gpu-next，Android）';

  @override
  String get settings_playback_mpv_rendering => '算繪與動態效果';

  @override
  String get settings_playback_mpv_interpolation => '影格插值（interpolation）';

  @override
  String get settings_playback_mpv_sync => '影片同步（video-sync）';

  @override
  String get settings_playback_mpv_tscale => '插值濾鏡（tscale）';

  @override
  String get settings_playback_mpv_scale => '放大濾鏡（scale）';

  @override
  String get settings_playback_mpv_dscale => '縮小濾鏡（dscale）';

  @override
  String get settings_playback_mpv_cscale => '色度濾鏡（cscale）';

  @override
  String get settings_playback_mpv_deband => '去色帶（deband）';

  @override
  String get settings_playback_mpv_enabled => '啟用（yes）';

  @override
  String get settings_playback_mpv_disabled => '停用（no）';

  @override
  String get settings_playback_mpv_conf => '自訂 mpv 設定';

  @override
  String get settings_playback_mpv_rendering_help =>
      '僅套用於新建播放器。插值預設使用 display-resample；桌面輸出時序可能限制插值。Android 直接輸出忽略算繪選項。高品質濾鏡會增加 GPU 負載。';

  @override
  String get settings_playback_mpv_conf_help =>
      '每行輸入 option=value，支援 # 註解行及帶引號的值。下方支援的選項會覆蓋上方選擇。不支援設定檔、外部檔案、指令碼或應用程式管理的選項。mpv 可能忽略無效值。清空並儲存可重設；重新啟動應用程式以更新所有播放器。';

  @override
  String get settings_playback_mpv_conf_invalid =>
      '請使用支援的 option=value 行（最多 16,384 個字元）。';

  @override
  String get settings_playback_mpv_conf_saved => '已儲存。重新啟動應用程式以更新所有播放器。';

  @override
  String get settings_playback_mpv_libmpv_software => '嵌入式軟體輸出（libmpv）';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API 解碼（vaapi）';

  @override
  String get settings_playback_mpv_vaapi_copy => 'VA-API 解碼並回拷（vaapi-copy）';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA 解碼（nvdec）';

  @override
  String get settings_playback_mpv_nvdec_copy => 'NVIDIA 解碼並回拷（nvdec-copy）';

  @override
  String get settings_playback_mpv_vdpau_copy => 'VDPAU 解碼並回拷（vdpau-copy）';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux 使用嵌入式 libmpv，不支援 gpu-next 或獨立視窗輸出。軟體輸出較慢，會忽略 GPU 算繪設定。解碼器支援取決於 GPU 和驅動程式；回拷模式也適用於軟體輸出。不可用的解碼器會回退到軟體解碼。';

  @override
  String get settings_interface_miniplayer_bottom_spacer => '迷你播放器底部留白';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      '當系統工作列遮擋迷你播放器和浮動控制項時，在它們下方加入空白。';

  @override
  String get settings_interface_miniplayer_bottom_offset => '底部位移量';

  @override
  String get tools_library_scan => '掃描媒體庫';

  @override
  String get tools_generate_content => '產生內容';

  @override
  String get tools_scan_description => '尋找伺服器上新增和變更的檔案。';

  @override
  String get tools_generate_description => '使用伺服器目前的預覽設定為媒體庫產生內容。';

  @override
  String get tools_run_all => '對整個媒體庫執行';

  @override
  String get tools_run_selected => '對所選資料夾執行';

  @override
  String get tools_task_options => '工作選項';

  @override
  String get tools_options_sync => '變更會自動儲存至目前的伺服器，並與其網頁應用程式共用。';

  @override
  String get tools_option_covers => '場景封面';

  @override
  String get tools_option_previews => '影片預覽';

  @override
  String get tools_option_image_previews => '動態影像預覽';

  @override
  String get tools_option_sprites => '精靈圖與 VTT 檔案';

  @override
  String get tools_option_phashes => '影片感知雜湊';

  @override
  String get tools_option_image_thumbnails => '影像縮圖';

  @override
  String get tools_option_image_phashes => '影像感知雜湊';

  @override
  String get tools_option_clip_previews => '片段預覽';

  @override
  String get tools_option_rescan => '重新掃描未變更的檔案';

  @override
  String get tools_option_markers => '標記影片';

  @override
  String get tools_option_marker_previews => '標記動畫預覽';

  @override
  String get tools_option_marker_screenshots => '標記擷取畫面';

  @override
  String get tools_option_transcodes => '轉碼';

  @override
  String get tools_option_heatmaps => '互動式熱圖與速度';

  @override
  String get tools_option_overwrite => '覆寫已產生的檔案';

  @override
  String get tools_overwrite_warning => '將取代現有的已產生媒體。';

  @override
  String get tools_load_failed => '無法載入伺服器工作設定。請檢查連線後重試。';

  @override
  String get tools_save_failed => '無法將變更儲存至伺服器。已還原原值，請重試。';

  @override
  String get tools_start_failed => '無法確認工作是否已加入佇列。請先檢查伺服器佇列再重試。';

  @override
  String tools_job_queued(String id) {
    return '工作 $id 已加入伺服器佇列。';
  }

  @override
  String get tools_select_folders => '選擇伺服器資料夾';

  @override
  String get tools_server_folders => '瀏覽或輸入伺服器上的路徑，然後逐一新增資料夾。';

  @override
  String get tools_server_path => '伺服器資料夾路徑';

  @override
  String get tools_browse => '瀏覽';

  @override
  String get tools_parent_folder => '上一層資料夾';

  @override
  String get tools_directory_failed => '無法列出此伺服器資料夾。請檢查路徑後重試，或手動輸入路徑。';

  @override
  String get tools_job_queue => '伺服器工作佇列';

  @override
  String get tools_jobs_empty => '伺服器佇列中沒有工作。';

  @override
  String get tools_jobs_failed => '無法載入伺服器佇列。請檢查連線後重試。';

  @override
  String get tools_job_ready => '排隊中';

  @override
  String get tools_job_running => '執行中';

  @override
  String get tools_job_stopping => '正在停止';

  @override
  String get tools_job_finished => '已完成';

  @override
  String get tools_job_cancelled => '已取消';

  @override
  String get tools_job_failed => '失敗';

  @override
  String tools_job_eta(int seconds) {
    return '預計還需 $seconds 秒';
  }

  @override
  String get tools_stop_job => '停止工作';

  @override
  String get tools_stop_all_jobs => '停止伺服器上的所有工作';

  @override
  String get tools_stop_failed => '無法停止工作。請檢查伺服器佇列後重試。';

  @override
  String get tv_quick_menu => '快捷選單';

  @override
  String get tv_now_playing => '正在播放';

  @override
  String get tv_scroll_to_top => '返回頂部';

  @override
  String get tv_press_back_again_to_exit => '再按一次返回鍵退出';

  @override
  String get tv_quick_menu_hint =>
      '長按確認查看詳情 · 長按左鍵開啟導覽 · 長按上鍵回到頂列 · 長按返回開啟快捷選單';

  @override
  String get tv_watch_fullscreen => '全螢幕觀看';

  @override
  String get tv_player_quick_settings => '播放器設定';

  @override
  String get tv_image_zoom_toggle => '切換縮放';

  @override
  String get tv_toggle_slideshow => '切換投影片';

  @override
  String get tv_navigation_menu => '導覽選單';

  @override
  String mini_player_semantics_label(String title) {
    return '正在播放：$title。開啟場景詳細資料。';
  }

  @override
  String get settings_server_url_required => '請輸入伺服器 URL。';
}
