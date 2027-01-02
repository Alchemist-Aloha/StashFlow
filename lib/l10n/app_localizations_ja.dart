// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get local_captions_cancel_download => 'ダウンロードをキャンセル';

  @override
  String get local_captions_download_speech => '音声モデルをダウンロード';

  @override
  String get local_captions_download_translation => '翻訳モデルをダウンロード';

  @override
  String get local_captions_advanced => '詳細設定';

  @override
  String get local_captions_auto_model => '自動（ダウンロード済みモデル）';

  @override
  String get local_captions_catalog_help =>
      'Hugging Face の対応する Whisper、Transducer、SenseVoice、Paraformer、Marian OPUS-MT モデルを検索できます。モデルカードとライセンスを確認してください。大きいモデルは端末のメモリ容量を超える場合があります。';

  @override
  String get local_captions_catalog_error => 'モデル一覧を読み込めません。接続を確認して再試行してください。';

  @override
  String get local_captions_incompatible => 'このリポジトリのモデル形式には対応していません。';

  @override
  String get local_captions_downloaded => 'ダウンロード済みモデル';

  @override
  String get local_captions_multilingual => '多言語';

  @override
  String get local_captions_configure => '文字起こしと翻訳';

  @override
  String get local_captions_transcription => '文字起こし';

  @override
  String get local_captions_translation => '翻訳';

  @override
  String get local_captions_transcribe_with => '文字起こしの方法';

  @override
  String get local_captions_translate_with => '翻訳の方法';

  @override
  String get local_captions_engine_local => 'この端末';

  @override
  String get local_captions_engine_api => 'OpenAI 互換 API';

  @override
  String get local_captions_engine_subtitles => 'スキップ（既存の字幕を翻訳）';

  @override
  String get local_captions_engine_off => 'スキップ';

  @override
  String get local_captions_subtitle_input => '翻訳する字幕';

  @override
  String get local_captions_subtitles_help => '音声を解析せず、シーンにある字幕を翻訳します。';

  @override
  String get local_captions_remote_speech_help =>
      'ダウンロード済みの音声モデルの代わりに、音声をサーバーに送信します。';

  @override
  String get local_captions_remote_translate_help =>
      'ダウンロード済みの翻訳モデルの代わりに、字幕テキストをチャットサーバーに送信します。';

  @override
  String get local_captions_remote_source_required =>
      '入力言語を選んでください。ダウンロード済みの翻訳モデルに必要です。';

  @override
  String get local_captions_remote_url => 'API ベース URL';

  @override
  String get local_captions_remote_key => 'API キー';

  @override
  String get local_captions_remote_speech_model => '文字起こしモデル';

  @override
  String get local_captions_remote_translation_model => '翻訳モデル';

  @override
  String get local_captions_remote_translation_url => '翻訳 API のベース URL';

  @override
  String get local_captions_remote_translation_url_help =>
      '任意。空欄にすると文字起こしサーバーで翻訳します。llama.cpp などのチャットサーバーも指定できます。';

  @override
  String get local_captions_remote_translation_key => '翻訳 API キー';

  @override
  String get local_captions_remote_invalid => '有効な http(s) URL とモデル名を入力してください。';

  @override
  String get local_captions_remote_check => 'サーバーを確認';

  @override
  String local_captions_remote_check_ok(int count) {
    return '接続済み · $count 個のモデル';
  }

  @override
  String local_captions_remote_check_failed(String reason) {
    return 'サーバーの確認に失敗しました: $reason';
  }

  @override
  String get local_captions_source => '入力言語';

  @override
  String get local_captions_output => '出力言語';

  @override
  String get local_captions_automatic => '自動検出';

  @override
  String get local_captions_model_default => 'モデルの既定値';

  @override
  String get local_captions_auto_help =>
      '多言語 Whisper と SenseVoice は音声区間ごとに言語を検出します。英語専用の .en モデルには対応しません。複数言語が混ざる音声や短い音声では言語の指定が必要な場合があります。';

  @override
  String get local_captions_window => '音声ウィンドウ';

  @override
  String get local_captions_threads => '音声認識スレッド数';

  @override
  String get local_captions_threshold => '音声検出のしきい値';

  @override
  String get local_captions_threshold_help => '低くすると小さな声も含め、高くすると雑音をより多く除外します。';

  @override
  String get local_captions_acceleration => 'ハードウェアアクセラレーション';

  @override
  String local_captions_acceleration_help(String accelerator) {
    return '量子化されていない音声モデルには $accelerator を使用します。量子化 (int8) モデルは CPU を使用します。';
  }

  @override
  String get local_captions_acceleration_unavailable =>
      'このデバイスには対応する音声アクセラレータがないため、認識には CPU を使用します。';

  @override
  String get local_captions_delay => '字幕の遅延';

  @override
  String get local_captions_bilingual => '原文と翻訳を併記';

  @override
  String local_captions_missing_pair(String source, String target) {
    return '$source → $target のモデルが未ダウンロードです。設定で対応する翻訳モデルを選択してください。';
  }

  @override
  String local_captions_detected(String language) {
    return '検出された言語：$language';
  }

  @override
  String get local_captions_model_missing => '開始するには音声モデルをダウンロードしてください。';

  @override
  String local_captions_language_name(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'af': 'アフリカーンス語',
      'am': 'アムハラ語',
      'ar': 'アラビア語',
      'as': 'アッサム語',
      'az': 'アゼルバイジャン語',
      'ba': 'バシキール語',
      'be': 'ベラルーシ語',
      'bg': 'ブルガリア語',
      'bn': 'ベンガル語',
      'bo': 'チベット語',
      'br': 'ブルトン語',
      'bs': 'ボスニア語',
      'ca': 'カタロニア語',
      'cs': 'チェコ語',
      'cy': 'ウェールズ語',
      'da': 'デンマーク語',
      'de': 'ドイツ語',
      'el': 'ギリシャ語',
      'en': '英語',
      'es': 'スペイン語',
      'et': 'エストニア語',
      'eu': 'バスク語',
      'fa': 'ペルシア語',
      'fi': 'フィンランド語',
      'fo': 'フェロー語',
      'fr': 'フランス語',
      'gl': 'ガリシア語',
      'gu': 'グジャラート語',
      'ha': 'ハウサ語',
      'haw': 'ハワイ語',
      'he': 'ヘブライ語',
      'hi': 'ヒンディー語',
      'hr': 'クロアチア語',
      'ht': 'ハイチ・クレオール語',
      'hu': 'ハンガリー語',
      'hy': 'アルメニア語',
      'id': 'インドネシア語',
      'is': 'アイスランド語',
      'it': 'イタリア語',
      'ja': '日本語',
      'jw': 'ジャワ語',
      'ka': 'ジョージア語',
      'kk': 'カザフ語',
      'km': 'クメール語',
      'kn': 'カンナダ語',
      'ko': '韓国語',
      'la': 'ラテン語',
      'lb': 'ルクセンブルク語',
      'ln': 'リンガラ語',
      'lo': 'ラオ語',
      'lt': 'リトアニア語',
      'lv': 'ラトビア語',
      'mg': 'マダガスカル語',
      'mi': 'マオリ語',
      'mk': 'マケドニア語',
      'ml': 'マラヤーラム語',
      'mn': 'モンゴル語',
      'mr': 'マラーティー語',
      'ms': 'マレー語',
      'mt': 'マルタ語',
      'my': 'ミャンマー語',
      'ne': 'ネパール語',
      'nl': 'オランダ語',
      'nn': 'ノルウェー語(ニーノシュク)',
      'no': 'ノルウェー語',
      'oc': 'オック語',
      'pa': 'パンジャブ語',
      'pl': 'ポーランド語',
      'ps': 'パシュトゥー語',
      'pt': 'ポルトガル語',
      'ro': 'ルーマニア語',
      'ru': 'ロシア語',
      'sa': 'サンスクリット語',
      'sd': 'シンド語',
      'si': 'シンハラ語',
      'sk': 'スロバキア語',
      'sl': 'スロベニア語',
      'sn': 'ショナ語',
      'so': 'ソマリ語',
      'sq': 'アルバニア語',
      'sr': 'セルビア語',
      'su': 'スンダ語',
      'sv': 'スウェーデン語',
      'sw': 'スワヒリ語',
      'ta': 'タミル語',
      'te': 'テルグ語',
      'tg': 'タジク語',
      'th': 'タイ語',
      'tk': 'トルクメン語',
      'tl': 'フィリピノ語',
      'tr': 'トルコ語',
      'tt': 'タタール語',
      'uk': 'ウクライナ語',
      'ur': 'ウルドゥー語',
      'uz': 'ウズベク語',
      'vi': 'ベトナム語',
      'yi': 'イディッシュ語',
      'yo': 'ヨルバ語',
      'zh': '中国語',
      'yue': '広東語',
      'zh_Hant': '繁体中国語',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get local_captions_title => '生成字幕';

  @override
  String get local_captions_help =>
      '視聴中に音声を文字起こししたり字幕を翻訳したりします。この端末または OpenAI 互換サーバーで処理します。ダウンロードにモバイルデータを使う場合があり、開始やシークには準備時間がかかります。';

  @override
  String get local_captions_speech_models => '音声モデル';

  @override
  String get local_captions_translation_models => '翻訳モデル';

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
  String get local_captions_chinese_simplified => '中国語（簡体字）';

  @override
  String get local_captions_select => 'このモデルを使用';

  @override
  String get local_captions_model_error =>
      'モデルの操作に失敗しました。空き容量と接続を確認して再試行してください。';

  @override
  String get local_captions_mismatch => '入力言語と出力言語に対応する翻訳モデルをダウンロードしてください。';

  @override
  String get local_captions_transcribe => '字幕を生成…';

  @override
  String get local_captions_preparing => '字幕を生成中…';

  @override
  String get local_captions_failed => '字幕の生成に失敗しました。字幕メニューから再試行してください。';

  @override
  String get local_captions_unsupported =>
      '端末内字幕にはネイティブプレーヤーが必要です。Webとキャストには対応していません。';

  @override
  String get local_captions_manage => '字幕モデルを管理';

  @override
  String get video_debug_format => 'MIME タイプ';

  @override
  String get video_debug_variant => 'バリアント';

  @override
  String get video_debug_source => 'ソース';

  @override
  String get video_debug_decoder => 'デコーダー';

  @override
  String get video_debug_codec => 'コーデック';

  @override
  String get video_debug_hardware => '使用中のハードウェアデコード';

  @override
  String get video_debug_output => '映像出力';

  @override
  String get video_debug_pixel_format => 'ピクセル形式';

  @override
  String get video_debug_performance => 'パフォーマンス';

  @override
  String get video_debug_source_fps => 'ソースフレームレート';

  @override
  String get video_debug_output_fps => '出力フレームレート';

  @override
  String get video_debug_decoder_drops => 'デコード時のフレーム落ち';

  @override
  String get video_debug_output_drops => '出力時のフレーム落ち';

  @override
  String get video_debug_av_sync => '音声・映像同期';

  @override
  String get video_debug_cache => 'デマルチプレクサーキャッシュ';

  @override
  String get video_debug_buffer => '先行バッファ';

  @override
  String get video_debug_startup => '起動';

  @override
  String get video_debug_prewarm => '事前読み込み';

  @override
  String get video_debug_success => '成功';

  @override
  String get video_debug_failed => '失敗';

  @override
  String get appTitle => 'StashFlow';

  @override
  String get common_token => 'トークン';

  @override
  String get filter_value => '値';

  @override
  String get common_yes => 'はい';

  @override
  String get common_no => 'いいえ';

  @override
  String get common_clear_history => '履歴をクリアする';

  @override
  String get nav_scenes => 'シーン';

  @override
  String get nav_performers => 'パフォーマー';

  @override
  String get nav_studios => 'スタジオ';

  @override
  String get nav_tags => 'タグ';

  @override
  String get nav_galleries => 'ギャラリー';

  @override
  String nScenes(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString シーン',
      one: '1 シーン',
      zero: 'シーンなし',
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
      other: '$countString パフォーマー',
      one: '1 パフォーマー',
      zero: 'パフォーマーなし',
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
  String get common_reset => 'リセット';

  @override
  String get common_apply => '適用';

  @override
  String get common_save_default => 'デフォルトとして保存';

  @override
  String get common_advanced_sort_options => '詳細な並べ替えオプション';

  @override
  String get common_sort_method => '並べ替え方法';

  @override
  String get common_direction => '方向';

  @override
  String get common_ascending => '昇順';

  @override
  String get common_descending => '降順';

  @override
  String get common_favorites_only => 'お気に入りのみ';

  @override
  String get common_apply_sort => '並べ替えを適用';

  @override
  String get common_apply_filters => 'フィルターを適用';

  @override
  String get common_view_all => 'すべて表示';

  @override
  String get common_default => 'デフォルト';

  @override
  String get common_later => '後で';

  @override
  String get common_release_details => 'リリース詳細';

  @override
  String get common_configure_now => '今すぐ設定';

  @override
  String get common_clear_rating => '評価をクリア';

  @override
  String get common_no_media => 'メディアがありません';

  @override
  String get common_show => '表示';

  @override
  String get common_hide => '非表示';

  @override
  String get galleries_filter_saved => 'ギャラリーフィルターの設定がデフォルトとして保存されました';

  @override
  String get common_setup_required => '設定が必要です';

  @override
  String get common_update_available => 'アップデートがあります';

  @override
  String get details_studio => 'スタジオ詳細';

  @override
  String get details_performer => 'パフォーマー詳細';

  @override
  String get details_tag => 'タグ詳細';

  @override
  String get details_scene => 'シーン詳細';

  @override
  String get details_gallery => 'ギャラリー詳細';

  @override
  String get details_image => '画像詳細';

  @override
  String get studios_filter_title => 'スタジオをフィルター';

  @override
  String get studios_filter_saved => 'フィルター設定をデフォルトとして保存しました';

  @override
  String get sort_name => '名前';

  @override
  String get sort_scene_count => 'シーン数';

  @override
  String get sort_rating => '評価';

  @override
  String get sort_updated_at => '更新日';

  @override
  String get sort_created_at => '作成日';

  @override
  String get sort_random => 'ランダム';

  @override
  String get sort_file_mod_time => 'ファイル更新日時';

  @override
  String get sort_filesize => 'ファイルサイズ';

  @override
  String get sort_o_count => 'Oカウンター';

  @override
  String get sort_height => '身長';

  @override
  String get sort_birthdate => '生年月日';

  @override
  String get sort_tag_count => 'タグ数';

  @override
  String get sort_play_count => '再生回数';

  @override
  String get sort_o_counter => 'Oカウンター';

  @override
  String get sort_zip_file_count => 'ZIPファイル数';

  @override
  String get sort_last_o_at => '最終Oアクティビティ';

  @override
  String get sort_latest_scene => '最新シーン';

  @override
  String get sort_career_start => 'キャリア開始';

  @override
  String get sort_career_end => 'キャリア終了';

  @override
  String get sort_weight => '体重';

  @override
  String get sort_measurements => 'スリーサイズ';

  @override
  String get sort_scenes_duration => 'シーンの合計時間';

  @override
  String get sort_scenes_size => 'シーンのサイズ';

  @override
  String get sort_images_count => '画像数';

  @override
  String get sort_galleries_count => 'ギャラリー数';

  @override
  String get sort_child_count => 'サブスタジオ数';

  @override
  String get sort_performers_count => '出演者数';

  @override
  String get sort_groups_count => 'グループ数';

  @override
  String get sort_marker_count => 'マーカー数';

  @override
  String get sort_studios_count => 'スタジオ数';

  @override
  String get sort_penis_length => 'ペニスの長さ';

  @override
  String get sort_last_played_at => '最終再生日時';

  @override
  String get studios_sort_saved => '並べ替え設定をデフォルトとして保存しました';

  @override
  String get studios_no_random => 'ランダムナビゲーションに使用できるスタジオがありません';

  @override
  String get tags_filter_title => 'タグをフィルター';

  @override
  String get tags_filter_saved => 'フィルター設定をデフォルトとして保存しました';

  @override
  String get tags_sort_title => 'タグを並べ替え';

  @override
  String get tags_sort_saved => '並べ替え設定をデフォルトとして保存しました';

  @override
  String get tags_no_random => 'ランダムナビゲーションに使用できるタグがありません';

  @override
  String get scenes_no_random => 'ランダムナビゲーションに使用できるシーンがありません';

  @override
  String get performers_no_random => 'ランダムナビゲーションに使用できるパフォーマーがありません';

  @override
  String get galleries_no_random => 'ランダムナビゲーションに使用できるギャラリーがありません';

  @override
  String common_error(String message) {
    return 'エラー: $message';
  }

  @override
  String get common_no_media_available => 'メディアなし';

  @override
  String common_id(Object id) {
    return 'ID: $id';
  }

  @override
  String get common_search_placeholder => '検索...';

  @override
  String get common_pause => '一時停止';

  @override
  String get common_play => '再生';

  @override
  String get common_refresh => 'リフレッシュ';

  @override
  String get common_close => '閉じる';

  @override
  String get common_save => '保存';

  @override
  String get common_unmute => 'ミュート解除';

  @override
  String get common_mute => 'ミュート';

  @override
  String get common_back => '戻る';

  @override
  String get common_rate => '評価する';

  @override
  String get common_previous => '前へ';

  @override
  String get common_next => '次へ';

  @override
  String get common_favorite => 'お気に入り';

  @override
  String get common_unfavorite => 'お気に入り解除';

  @override
  String get common_version => 'バージョン';

  @override
  String get common_loading => '読み込み中';

  @override
  String get common_unavailable => '利用不可';

  @override
  String get common_details => '詳細';

  @override
  String get gallery_chapters_title => 'チャプター';

  @override
  String gallery_chapter_image(int index) {
    return '画像 $index';
  }

  @override
  String get gallery_code_title => 'コード';

  @override
  String get gallery_photographer_title => '撮影者';

  @override
  String get studio_hierarchy_title => '階層';

  @override
  String get studio_parent_title => '親スタジオ';

  @override
  String get studio_children_title => '子スタジオ';

  @override
  String get common_title => 'タイトル';

  @override
  String get common_release_date => '公開日';

  @override
  String get common_url => 'リンク';

  @override
  String get common_no_url => 'URLなし';

  @override
  String get common_sort => '並べ替え';

  @override
  String get common_filter => 'フィルター';

  @override
  String get common_search => '検索';

  @override
  String get common_settings => '設定';

  @override
  String get common_reset_to_1x => '1倍にリセット';

  @override
  String get common_skip_next => '次をスキップ';

  @override
  String get common_skip_previous => '前へスキップ';

  @override
  String get common_select_subtitle => '字幕を選択';

  @override
  String get common_playback_speed => '再生速度';

  @override
  String get common_pip => 'ピクチャーインピクチャー';

  @override
  String get common_exit_pip => 'ピクチャーインピクチャーを終了';

  @override
  String get common_toggle_fullscreen => '全画面切替';

  @override
  String get common_exit_fullscreen => '全画面終了';

  @override
  String get common_copy_logs => 'ログをコピー';

  @override
  String get common_clear_logs => 'ログをクリア';

  @override
  String get common_enable_autoscroll => '自動スクロール有効';

  @override
  String get common_disable_autoscroll => '自動スクロール無効';

  @override
  String get request_timed_out => 'リクエストがタイムアウトしました。もう一度お試しください。';

  @override
  String get request_network_failed => 'サーバーに接続できません。アドレスとネットワーク接続を確認してください。';

  @override
  String get request_access_denied => 'アクセスが拒否されました。サーバーの認証情報と権限を確認してください。';

  @override
  String get request_invalid_response => 'サーバーから予期しない応答がありました。';

  @override
  String get request_server_failed => 'サーバーがリクエストを完了できませんでした。';

  @override
  String get request_error_check_log => 'サーバーエラーが発生しました。デバッグログを確認してください。';

  @override
  String get request_failed => 'リクエストを完了できませんでした。';

  @override
  String get common_retry => '再試行';

  @override
  String get common_no_items => '項目が見つかりませんでした';

  @override
  String get common_none => 'なし';

  @override
  String get common_any => '任意';

  @override
  String get common_name => '名前';

  @override
  String get common_date => '日付';

  @override
  String get common_rating => '評価';

  @override
  String get common_image_count => '画像数';

  @override
  String get common_filepath => 'ファイルパス';

  @override
  String get common_random => 'ランダム';

  @override
  String get common_no_media_found => 'メディアが見つかりませんでした';

  @override
  String common_not_found(String item) {
    return '$item が見つかりません';
  }

  @override
  String get common_add_favorite => 'お気に入りに追加';

  @override
  String get common_remove_favorite => 'お気に入りから削除';

  @override
  String get details_group => 'グループ詳細';

  @override
  String get details_synopsis => 'あらすじ';

  @override
  String get details_media => 'メディア';

  @override
  String get details_galleries => 'ギャラリー';

  @override
  String get details_tags => 'タグ';

  @override
  String get details_links => 'リンク';

  @override
  String get details_appears_with => '共演者';

  @override
  String get details_scene_scrape => 'メタデータ取得';

  @override
  String get details_show_more => 'もっと見る';

  @override
  String get common_more => 'もっと見る';

  @override
  String get details_show_less => '簡易表示';

  @override
  String get details_more_from_studio => 'スタジオのその他';

  @override
  String get details_more_from_folder => 'このフォルダのその他';

  @override
  String get details_more_from_performers => 'パフォーマーのその他';

  @override
  String details_more_from_performer(String performer) {
    return '$performerのその他';
  }

  @override
  String get details_o_count_incremented => 'Oカウントが増えました';

  @override
  String details_failed_update_rating(String error) {
    return '評価の更新に失敗しました: $error';
  }

  @override
  String details_failed_update_performer(Object error) {
    return '出演者の更新に失敗しました: $error';
  }

  @override
  String details_failed_increment_o_count(String error) {
    return 'Oカウントの増加に失敗しました: $error';
  }

  @override
  String get details_scene_add_performer => '出演者を追加';

  @override
  String get details_scene_add_tag => 'タグを追加';

  @override
  String get details_scene_add_url => 'URLを追加';

  @override
  String get details_scene_remove_url => 'URLを削除';

  @override
  String get groups_title => 'グループ';

  @override
  String get groups_unnamed => '名前なしグループ';

  @override
  String get groups_untitled => '無題のグループ';

  @override
  String get studios_title => 'スタジオ';

  @override
  String get studios_galleries_title => 'スタジオギャラリー';

  @override
  String get studios_media_title => 'スタジオメディア';

  @override
  String get studios_sort_title => 'スタジオを並べ替え';

  @override
  String get galleries_title => 'ギャラリー';

  @override
  String get galleries_sort_title => 'ギャラリーを並べ替え';

  @override
  String get galleries_all_images => 'すべての画像';

  @override
  String get galleries_filter_title => 'ギャラリーをフィルター';

  @override
  String get galleries_min_rating => '最小評価';

  @override
  String get galleries_image_count => '画像数';

  @override
  String get galleries_organization => '整理状態';

  @override
  String get galleries_organized_only => '整理済みのみ';

  @override
  String get scenes_filter_title => 'シーンをフィルター';

  @override
  String get scenes_filter_saved => 'フィルター設定をデフォルトとして保存しました';

  @override
  String get scenes_watched => '視聴済み';

  @override
  String get scenes_unwatched => '未視聴';

  @override
  String get scenes_search_hint => 'シーンを検索...';

  @override
  String get scenes_sort_header => 'シーンを並べ替え';

  @override
  String get scenes_sort_duration => '長さ';

  @override
  String get scenes_sort_bitrate => 'ビットレート';

  @override
  String get scenes_sort_framerate => 'フレームレート';

  @override
  String get scenes_sort_file_count => 'ファイル数';

  @override
  String get scenes_sort_filesize => 'ファイルサイズ';

  @override
  String get scenes_sort_resolution => '解像度';

  @override
  String get scenes_sort_last_played_at => '最終再生日時';

  @override
  String get scenes_sort_resume_time => 'レジューム時間';

  @override
  String get scenes_sort_play_duration => '再生時間';

  @override
  String get scenes_sort_interactive => 'インタラクティブ';

  @override
  String get scenes_sort_interactive_speed => 'インタラクティブスピード';

  @override
  String get scenes_sort_perceptual_similarity => '知覚的類似性';

  @override
  String get scenes_sort_performer_age => '出演者年齢';

  @override
  String get scenes_sort_studio => 'スタジオ';

  @override
  String get scenes_sort_path => 'パス';

  @override
  String get scenes_sort_file_mod_time => 'ファイル更新日時';

  @override
  String get scenes_sort_tag_count => 'タグ数';

  @override
  String get scenes_sort_performer_count => '出演者数';

  @override
  String get scenes_sort_o_counter => 'Oカウンター';

  @override
  String get scenes_sort_last_o_at => '最終O日時';

  @override
  String get scenes_sort_group_scene_number => 'グループ/映画シーン番号';

  @override
  String get scenes_sort_code => 'コード';

  @override
  String get scenes_sort_saved_default => '並べ替えの設定がデフォルトとして保存されました';

  @override
  String get scenes_sort_tooltip => 'ソートオプション';

  @override
  String get tags_search_hint => 'タグを検索...';

  @override
  String get tags_sort_tooltip => 'ソートオプション';

  @override
  String get tags_filter_tooltip => 'フィルターオプション';

  @override
  String get performers_title => 'パフォーマー';

  @override
  String get performers_sort_title => 'パフォーマーを並べ替え';

  @override
  String get performers_filter_title => 'パフォーマーをフィルター';

  @override
  String get performers_galleries_title => 'すべてのパフォーマーギャラリー';

  @override
  String get performers_media_title => 'すべてのパフォーマーメディア';

  @override
  String get performers_gender => '性別';

  @override
  String get performers_gender_any => '任意';

  @override
  String get performers_gender_female => '女性';

  @override
  String get performers_gender_male => '男性';

  @override
  String get performers_gender_trans_female => 'トランス女性';

  @override
  String get performers_gender_trans_male => 'トランス男性';

  @override
  String get performers_gender_intersex => 'インターセックス';

  @override
  String get performers_gender_non_binary => 'ノンバイナリー';

  @override
  String get performers_circumcised => '包茎';

  @override
  String get performers_circumcised_cut => '切除';

  @override
  String get performers_circumcised_uncut => '非切除';

  @override
  String get performers_play_count => '再生回数';

  @override
  String get performers_field_disambiguation => '識別';

  @override
  String get performers_field_birthdate => '生年月日';

  @override
  String get performers_field_deathdate => '死亡日';

  @override
  String get performers_field_height_cm => '身長 (cm)';

  @override
  String get performers_field_weight_kg => '体重 (kg)';

  @override
  String get performers_field_measurements => 'サイズ';

  @override
  String get performers_field_fake_tits => '豊胸';

  @override
  String get performers_field_penis_length => 'ペニスの長さ';

  @override
  String get performers_field_ethnicity => '人種';

  @override
  String get performers_field_country => '国';

  @override
  String get performers_field_eye_color => '目の色';

  @override
  String get performers_field_hair_color => '髪の色';

  @override
  String get performers_field_career_start => 'キャリア開始';

  @override
  String get performers_field_career_end => 'キャリア終了';

  @override
  String get performers_field_tattoos => 'タトゥー';

  @override
  String get performers_field_piercings => 'ピアス';

  @override
  String get performers_field_aliases => '別名';

  @override
  String get common_organized => '整理済み';

  @override
  String get scenes_duplicated => '重複';

  @override
  String get random_studio => 'ランダムなスタジオ';

  @override
  String get random_gallery => 'ランダムなギャラリー';

  @override
  String get random_tag => 'ランダムなタグ';

  @override
  String get random_scene => 'ランダムなシーン';

  @override
  String get random_performer => 'ランダムな出演者';

  @override
  String get filter_modifier => '修飾子';

  @override
  String get filter_group_general => '全般';

  @override
  String get filter_group_performer => '出演者';

  @override
  String get filter_group_library => 'ライブラリ';

  @override
  String get filter_group_metadata => 'メタデータ';

  @override
  String get filter_group_media_info => 'メディア情報';

  @override
  String get filter_group_usage => '使用状況';

  @override
  String get filter_group_system => 'システム';

  @override
  String get filter_group_physical => '物理';

  @override
  String get common_aliases => '別名';

  @override
  String get common_description => '説明';

  @override
  String get common_stash_id => 'Stash ID';

  @override
  String get filter_ignore_auto_tag => '自動タグ付けを無視';

  @override
  String get tags_field_sort_name => '並べ替え名';

  @override
  String get tags_field_parent_tags => '親タグ';

  @override
  String get tags_field_child_tags => 'サブタグ';

  @override
  String get tags_field_parent_count => '親タグ数';

  @override
  String get tags_field_child_count => 'サブタグ数';

  @override
  String get groups_field_containing_groups => '所属グループ';

  @override
  String get groups_field_sub_groups => 'サブグループ';

  @override
  String get groups_field_containing_group_count => '所属グループ数';

  @override
  String get groups_field_front_image => '表画像';

  @override
  String get groups_field_back_image => '裏画像';

  @override
  String get filter_equals => '等しい';

  @override
  String get filter_not_equals => '等しくない';

  @override
  String get filter_greater_than => 'より大きい';

  @override
  String get filter_less_than => 'より小さい';

  @override
  String get filter_includes => '含まれるもの';

  @override
  String get filter_excludes => '除く';

  @override
  String get filter_includes_all => 'すべてを含む';

  @override
  String get filter_is_null => 'ヌルです';

  @override
  String get filter_not_null => 'ヌルではありません';

  @override
  String get filter_matches_regex => '正規表現と一致します';

  @override
  String get filter_not_matches_regex => '正規表現と一致しません';

  @override
  String get filter_between => '間';

  @override
  String get filter_not_between => '間にはありません';

  @override
  String get filter_value_secondary => '2 番目の値';

  @override
  String get images_resolution_title => '解像度';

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
  String get images_orientation_title => '画像の向き';

  @override
  String get common_or => 'または';

  @override
  String get scrape_from_url => 'URLからスクレイプ';

  @override
  String get scenes_phash_started => 'pHashの生成を開始しました';

  @override
  String scenes_phash_failed(Object error) {
    return 'Phashの生成に失敗しました: $error';
  }

  @override
  String details_failed_update_studio(Object error) {
    return 'スタジオの更新に失敗しました: $error';
  }

  @override
  String get settings_title => '設定';

  @override
  String get settings_customize => 'StashFlowをカスタマイズ';

  @override
  String get settings_customize_subtitle => '再生、外観、レイアウト、サポートツールを1か所で調整します。';

  @override
  String get settings_core_section => '基本設定';

  @override
  String get settings_core_subtitle => 'よく使われる設定ページ';

  @override
  String get settings_server => 'サーバー';

  @override
  String get settings_server_subtitle => '接続とAPIの設定';

  @override
  String get settings_playback => '再生';

  @override
  String get settings_playback_subtitle => 'プレーヤーの動作と操作';

  @override
  String get settings_keyboard => 'キーボード';

  @override
  String get settings_keyboard_subtitle => 'カスタマイズ可能なショートカットとホットキー';

  @override
  String get settings_keyboard_title => 'キーボードショートカット';

  @override
  String get settings_keyboard_reset_defaults => 'デフォルトに戻す';

  @override
  String get settings_keyboard_not_bound => '未割り当て';

  @override
  String get settings_keyboard_volume_up => '音量を上げる';

  @override
  String get settings_keyboard_volume_down => '音量を下げる';

  @override
  String get settings_keyboard_toggle_mute => 'ミュート切替';

  @override
  String get settings_keyboard_toggle_fullscreen => '全画面切替';

  @override
  String get settings_keyboard_next_scene => '次のシーン';

  @override
  String get settings_keyboard_prev_scene => '前のシーン';

  @override
  String get settings_keyboard_increase_speed => '再生速度を上げる';

  @override
  String get settings_keyboard_decrease_speed => '再生速度を下げる';

  @override
  String get settings_keyboard_reset_speed => '再生速度をリセット';

  @override
  String get settings_keyboard_close_player => 'プレーヤーを閉じる';

  @override
  String get settings_keyboard_next_image => '次の画像';

  @override
  String get settings_keyboard_prev_image => '前の画像';

  @override
  String get settings_keyboard_go_back => '戻る';

  @override
  String get settings_keyboard_play_pause_desc => '動画の再生と一時停止を切り替えます';

  @override
  String get settings_keyboard_seek_forward_5_desc => '5秒進む';

  @override
  String get settings_keyboard_seek_backward_5_desc => '5秒戻る';

  @override
  String get settings_keyboard_seek_forward_10_desc => '10秒進む';

  @override
  String get settings_keyboard_seek_backward_10_desc => '10秒戻る';

  @override
  String get settings_keyboard_global_section => 'グローバルナビゲーション';

  @override
  String get settings_keyboard_video_section => 'ビデオプレーヤー';

  @override
  String get settings_keyboard_image_section => '画像ビューア';

  @override
  String get settings_keyboard_next_tab => '次のタブ';

  @override
  String get settings_keyboard_previous_tab => '前のタブ';

  @override
  String settings_keyboard_tab_number(int number) {
    return 'タブ $number';
  }

  @override
  String get settings_keyboard_first_image => '最初の画像';

  @override
  String get settings_keyboard_last_image => '最後の画像';

  @override
  String get settings_keyboard_close_image => '画像ビューアを閉じる';

  @override
  String get settings_keyboard_unbind => 'ショートカットを解除';

  @override
  String get settings_keyboard_reset_confirm_title => 'キーボードショートカットをリセットしますか？';

  @override
  String get settings_keyboard_reset_confirm_body =>
      'すべてのカスタムキーボードショートカットがデフォルトに置き換えられます。';

  @override
  String get settings_keyboard_reserved =>
      'このショートカットはブラウザまたはオペレーティングシステムによって予約されています。';

  @override
  String get settings_keyboard_tab_reserved =>
      'Tabキーはキーボードフォーカスナビゲーション用に予約されています。';

  @override
  String settings_keyboard_conflict_moved(String action) {
    return '$action から移動したショートカット';
  }

  @override
  String get settings_appearance => '外観';

  @override
  String get settings_appearance_subtitle => 'テーマと色';

  @override
  String get settings_interface => 'インターフェース';

  @override
  String get settings_interface_subtitle => 'ナビゲーションとレイアウトのデフォルト';

  @override
  String get settings_support => 'サポート';

  @override
  String get settings_support_subtitle => '診断と情報';

  @override
  String get settings_develop => '開発';

  @override
  String get settings_develop_subtitle => '高度なツールとオーバーライド';

  @override
  String get settings_appearance_title => '外観設定';

  @override
  String get settings_appearance_theme_mode => 'テーマモード';

  @override
  String get settings_appearance_theme_mode_subtitle => 'アプリが明るさの変化に従う方法を選択します';

  @override
  String get settings_appearance_theme_system => 'システム';

  @override
  String get settings_appearance_theme_light => 'ライト';

  @override
  String get settings_appearance_theme_dark => 'ダーク';

  @override
  String get settings_appearance_primary_color => 'プライマリーカラー';

  @override
  String get settings_appearance_primary_color_subtitle =>
      'Material 3パレットのシードカラーを選択します';

  @override
  String get settings_appearance_advanced_theming => '高度なテーマ設定';

  @override
  String get settings_appearance_advanced_theming_subtitle => '特定の画面タイプ向けの最適化';

  @override
  String get settings_appearance_true_black => 'トゥルーブラック (AMOLED)';

  @override
  String get settings_appearance_true_black_subtitle =>
      'ダークモードで純粋な黒の背景を使用し、OLED画面のバッテリーを節約します';

  @override
  String get settings_appearance_custom_hex => 'カスタム16進数カラー';

  @override
  String get settings_appearance_color_hue => '色相';

  @override
  String get settings_appearance_color_saturation => '彩度';

  @override
  String get settings_appearance_color_brightness => '明度';

  @override
  String get settings_appearance_custom_hex_helper =>
      '6桁のRGBまたは8桁のARGBの16進カラーコードを入力';

  @override
  String get settings_appearance_font_family => 'フォント';

  @override
  String get settings_appearance_font_family_subtitle => 'アプリのフォントを選択';

  @override
  String get settings_appearance_font_system => 'システム標準';

  @override
  String get settings_appearance_font_serif => 'セリフ体';

  @override
  String get settings_appearance_font_monospace => '等幅';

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
  String get settings_appearance_font_size => 'グローバルUIスケール';

  @override
  String get settings_appearance_font_size_subtitle => 'タイポグラフィと間隔を比例的に拡大縮小する';

  @override
  String get settings_interface_title => 'インターフェース設定';

  @override
  String get settings_interface_language => '言語';

  @override
  String get settings_interface_language_subtitle => 'デフォルトのシステム言語を上書きします';

  @override
  String get settings_interface_app_language => 'アプリの言語';

  @override
  String get settings_interface_navigation => 'ナビゲーション';

  @override
  String get settings_interface_navigation_subtitle =>
      'グローバルナビゲーションショートカットの表示設定';

  @override
  String get settings_interface_show_random => 'ランダムナビゲーションボタンを表示';

  @override
  String get settings_interface_show_random_subtitle =>
      'リストおよび詳細ページでフローティングカジノボタンを有効または無効にします';

  @override
  String get settings_interface_auto_hide_app_bar => 'スクロール中に上部アプリバーを隠す';

  @override
  String get settings_interface_auto_hide_app_bar_subtitle =>
      '下にスクロールすると隠れ、上にスクロールすると再表示されます。';

  @override
  String get settings_interface_show_scene_metadata_section => 'シーンのメタデータ欄を表示';

  @override
  String get settings_interface_hide_scene_metadata => 'シーンのメタデータをデフォルトで非表示';

  @override
  String get settings_interface_show_scene_progress => 'シーンの再生状況を表示';

  @override
  String get settings_interface_show_scene_progress_subtitle =>
      'シーンのサムネイルの下に保存された再生位置を表示します。';

  @override
  String get scene_playback_progress => '再生状況';

  @override
  String get settings_interface_hide_scene_metadata_subtitle =>
      '「メタデータを表示」をタップした後にのみ、シーンの技術メタデータを表示します。';

  @override
  String get settings_interface_random_scene_filter => 'ランダムシーンで現在のフィルターを適用';

  @override
  String get settings_interface_random_scene_filter_subtitle =>
      '有効にすると、ランダムシーンのナビゲーションは現在のシーンフィルターを使用します。';

  @override
  String get settings_interface_main_pages_gravity_orientation =>
      '重力制御の画面向き（メインページ）';

  @override
  String get settings_interface_main_pages_gravity_orientation_subtitle =>
      'デバイスセンサーを使ってメインページの向きを回転できるようにします。全画面動画再生は専用の画面向き設定に従います。';

  @override
  String get settings_interface_show_edit => '編集ボタンを表示';

  @override
  String get settings_interface_show_edit_subtitle =>
      'シーン詳細ページの編集ボタンを有効または無効にします';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer =>
      'ミニプレーヤーで実際のシーン動画を使用';

  @override
  String get settings_interface_use_actual_scene_video_miniplayer_subtitle =>
      '再生中はシーンのスクリーンショットの代わりにライブ動画サーフェスを表示します。';

  @override
  String get details_show_metadata => 'メタデータを表示';

  @override
  String get settings_interface_entity_image_filtering => 'エンティティ画像フィルタリング';

  @override
  String get settings_interface_entity_image_filtering_subtitle =>
      'エンティティ画像ページが画像メタデータと一致するか、関連ギャラリーと一致するかを選択します。';

  @override
  String get settings_interface_entity_image_filtering_direct => '直接エンティティ';

  @override
  String get settings_interface_entity_image_filtering_galleries => '関連ギャラリー';

  @override
  String get settings_interface_customize_tabs => 'タブをカスタマイズ';

  @override
  String get settings_interface_customize_tabs_subtitle =>
      'ナビゲーションメニュー項目の並べ替えや非表示を行います';

  @override
  String get settings_interface_detail_strips => '詳細ページの並び替え';

  @override
  String get settings_interface_detail_strips_subtitle =>
      '各詳細ページの横スクロール行を並べ替えます';

  @override
  String get settings_interface_scenes_layout => 'シーンのレイアウト';

  @override
  String get settings_interface_scenes_layout_subtitle => 'シーンのデフォルト閲覧モード';

  @override
  String get settings_interface_galleries_layout => 'ギャラリーのレイアウト';

  @override
  String get settings_interface_galleries_layout_subtitle => 'ギャラリーのデフォルト閲覧モード';

  @override
  String get settings_interface_max_performer_avatars => 'パフォーマーの最大アバター数';

  @override
  String get settings_interface_max_performer_avatars_subtitle =>
      'シーンカードに表示するパフォーマーのアバターの最大数。';

  @override
  String get settings_interface_show_performer_avatars => 'パフォーマーのアバターを表示';

  @override
  String get settings_interface_show_performer_avatars_subtitle =>
      'すべてのプラットフォームでシーンカードにパフォーマーのアイコンを表示します。';

  @override
  String get settings_interface_performer_avatar_size => 'パフォーマーのアバターのサイズ';

  @override
  String get settings_interface_layout_default => 'デフォルトレイアウト';

  @override
  String get settings_interface_layout_default_desc => 'ページのデフォルトレイアウトを選択します';

  @override
  String get settings_interface_layout_grid => 'グリッド';

  @override
  String get settings_interface_layout_tiktok => '無限スクロール';

  @override
  String get settings_interface_scene_details_layout => 'シーン詳細のレイアウト';

  @override
  String get settings_interface_scene_details_layout_subtitle =>
      '2 列表示できる幅があるときのシーンページのレイアウトです。プレーヤーのシアターモードボタンでも切り替わります。';

  @override
  String get settings_interface_scene_details_two_columns => '2 列';

  @override
  String get scene_view_mode_prompt_title => 'シーンの表示方法を選択';

  @override
  String get scene_view_mode_prompt_grid_desc => '2列のグリッドでシーンを表示します。';

  @override
  String get scene_view_mode_prompt_feed_desc => 'シーンを1つずつ、スワイプで無限に表示します。';

  @override
  String get scene_view_mode_prompt_settings_hint =>
      'この設定は後で「設定 › インターフェース設定」から変更できます。';

  @override
  String get onboarding_got_it => '了解';

  @override
  String get onboarding_gallery_images_title => '画像の閲覧';

  @override
  String get onboarding_gallery_images_button =>
      'ギャラリー下部のアクションバーにある画像ボタンを使うと、すべての画像を1つのリストで表示できます。';

  @override
  String get onboarding_gallery_images_button_tv =>
      'ギャラリー上部のツールバーにある画像ボタンを選択すると、すべての画像を1つのリストで表示できます。';

  @override
  String get onboarding_gallery_images_details =>
      '出演者・スタジオ・タグのページにも画像が一列に表示されます。「すべて表示」を選ぶと残りを見られます。';

  @override
  String get onboarding_gallery_images_tabs =>
      'ギャラリーより画像を見たい場合は、設定 › インターフェース › タブをカスタマイズ で画像タブを表示できます。';

  @override
  String get onboarding_grid_title => 'シーンの閲覧';

  @override
  String get onboarding_grid_long_press => 'シーンカードを長押しすると、詳細と操作を表示できます。';

  @override
  String get onboarding_feed_title => 'フィードの使い方';

  @override
  String get onboarding_feed_long_press =>
      '動画を長押しすると早送りします。押したまま上にスライドするとさらに速くなります。';

  @override
  String get onboarding_feed_title_tap =>
      'タイトルをタップすると操作ボタンを非表示にします。動画をタップすると再表示します。';

  @override
  String get onboarding_feed_chevron => '上向き矢印をタップすると、その他の操作を表示します。';

  @override
  String get onboarding_details_title => 'シーンの視聴';

  @override
  String get onboarding_details_swipe_title => 'タイトルを左右にスワイプすると、前後のシーンに移動します。';

  @override
  String get onboarding_image_title => 'スワイプ方向を選択';

  @override
  String get settings_develop_reset_onboarding => '初回ヒントをリセット';

  @override
  String get settings_develop_reset_onboarding_subtitle =>
      '1回限りのヒントと選択を再表示します。';

  @override
  String get settings_develop_reset_onboarding_done => '初回ヒントが再表示されます。';

  @override
  String get settings_interface_grid_columns => 'グリッドの列数';

  @override
  String get settings_interface_image_viewer => '画像ビューアー';

  @override
  String get settings_interface_image_viewer_subtitle => 'フルスクリーン画像閲覧の動作を設定します';

  @override
  String get settings_interface_swipe_direction => 'フルスクリーンスワイプ方向';

  @override
  String get settings_interface_swipe_direction_desc =>
      'フルスクリーンモードで画像を切り替える方法を選択します';

  @override
  String get settings_interface_swipe_vertical => '垂直';

  @override
  String get settings_interface_swipe_horizontal => '水平';

  @override
  String get settings_interface_waterfall_columns => 'ウォーターフォールグリッドの列数';

  @override
  String get settings_interface_performer_layouts_subtitle =>
      'パフォーマーのメディアおよびギャラリーのデフォルト設定';

  @override
  String get settings_interface_studio_layouts_subtitle =>
      'スタジオのメディアおよびギャラリーのデフォルト設定';

  @override
  String get settings_interface_tag_layouts_subtitle =>
      'タグのメディアおよびギャラリーのデフォルト設定';

  @override
  String get settings_server_title => 'サーバー設定';

  @override
  String get settings_server_status => '接続ステータス';

  @override
  String get settings_server_status_subtitle => '設定されたサーバーへのライブ接続確認';

  @override
  String get settings_server_details => 'サーバー詳細';

  @override
  String get settings_server_details_subtitle => 'エンドポイントと認証方法を設定します';

  @override
  String get settings_server_url => 'StashのURL';

  @override
  String get settings_server_url_helper =>
      'StashサーバーのURLを入力してください。カスタムパスが設定されている場合は、それを含めてください。';

  @override
  String get settings_server_url_example => 'http://192.168.1.100:9999';

  @override
  String get settings_server_login_failed => 'ログインに失敗しました';

  @override
  String get settings_server_auth_method => '認証方法';

  @override
  String get settings_server_allow_self_signed => '自己署名の HTTPS 証明書を許可する';

  @override
  String get settings_server_auth_apikey => 'APIキー';

  @override
  String get settings_server_auth_password => 'ユーザー名とパスワード';

  @override
  String get settings_server_auth_password_desc =>
      '推奨: Stashのユーザー名/パスワードセッションを使用します。';

  @override
  String get settings_server_auth_apikey_desc => '静的トークン認証にAPIキーを使用します。';

  @override
  String get settings_server_username => 'ユーザー名';

  @override
  String get settings_server_password => 'パスワード';

  @override
  String get settings_server_login_test => 'ログインとテスト';

  @override
  String get settings_server_test => '接続テスト';

  @override
  String get settings_server_logout => 'ログアウト';

  @override
  String get settings_server_clear => '設定をクリア';

  @override
  String settings_server_connected(String version) {
    return '接続済み (Stash $version)';
  }

  @override
  String get settings_server_checking => '接続を確認中...';

  @override
  String settings_server_failed(String error) {
    return '失敗: $error';
  }

  @override
  String get settings_server_invalid_url => '無効なサーバーURL';

  @override
  String get settings_server_resolve_error =>
      'サーバーURLを解決できませんでした。ホスト、ポート、認証情報を確認してください。';

  @override
  String get settings_server_logout_confirm => 'ログアウトし、クッキーをクリアしました。';

  @override
  String get settings_server_profile_add => 'プロファイルを追加';

  @override
  String get settings_server_profile_edit => 'プロファイルを編集';

  @override
  String get settings_server_profile_name => 'プロファイル名';

  @override
  String get settings_server_profile_delete => 'プロファイルを削除';

  @override
  String get settings_server_profile_delete_confirm =>
      'このプロファイルを削除してもよろしいですか？この操作は取り消せません。';

  @override
  String get settings_server_profile_active => '有効';

  @override
  String get settings_server_timeout => 'リクエストのタイムアウト';

  @override
  String get settings_server_timeout_subtitle =>
      'サーバーの応答を待つ時間です。低速なサーバーでページを読み込めない場合は長くしてください。';

  @override
  String get settings_server_redirect_check => '動画のリダイレクトを確認';

  @override
  String get settings_server_redirect_check_subtitle =>
      '動画を開く前に、アドレスが別のサイトに転送されるかを確認し、認証情報がそこへ送信されるのを防ぎます。オフにすると動画の開始が速くなりますが、サーバーの転送先を信頼できる場合のみにしてください。';

  @override
  String get settings_server_profile_empty => 'サーバープロファイルが設定されていません';

  @override
  String get settings_server_profiles => 'サーバープロファイル';

  @override
  String get settings_server_profiles_subtitle => '複数のStashサーバー接続を管理します';

  @override
  String get settings_server_auth_status_logging_in => '認証状態: ログイン中...';

  @override
  String get settings_server_auth_status_logged_in => '認証状態: ログイン済み';

  @override
  String get settings_server_auth_status_logged_out => '認証状態: ログアウト';

  @override
  String get settings_playback_title => '再生設定';

  @override
  String get settings_playback_behavior => '再生動作';

  @override
  String get settings_playback_behavior_subtitle => 'デフォルトの再生とバックグラウンド処理';

  @override
  String get settings_playback_feed_random => 'フィードをランダムな位置から開始';

  @override
  String get settings_playback_feed_random_subtitle =>
      'フィードモードでシーンを再生するとき、動画の長さの0%から90%の間のランダムな位置から開始します';

  @override
  String get settings_playback_resume_position => '最後に再生した位置から再開';

  @override
  String get settings_playback_resume_position_subtitle =>
      'ビデオを開くと、中断したところから自動的に再開します';

  @override
  String get settings_playback_controls_auto_hide => 'プレーヤー操作の自動非表示までの時間';

  @override
  String get settings_playback_controls_auto_hide_subtitle =>
      '動画の再生中に操作ボタンを表示しておく時間です。';

  @override
  String get settings_playback_timeout => 'ストリームのタイムアウト';

  @override
  String get settings_playback_timeout_subtitle =>
      'サーバーから動画データが届くのを待つ時間です。低速なサーバーで動画が始まらない場合は長くしてください。次に開く動画から適用されます。';

  @override
  String get settings_playback_swipe_seek => 'スワイプシークの感度';

  @override
  String get settings_playback_swipe_seek_subtitle =>
      '動画上をスワイプまたはドラッグしたときに移動する長さです。値が大きいほど大きく移動します。';

  @override
  String get settings_playback_end_behavior => '再生終了時の動作';

  @override
  String get settings_playback_end_behavior_subtitle => '現在の再生が終了したらどうするか';

  @override
  String get settings_playback_end_behavior_stop => '停止';

  @override
  String get settings_playback_end_behavior_loop => '現在のシーンをループする';

  @override
  String get settings_playback_end_behavior_next => '次のシーンを再生する';

  @override
  String get settings_playback_autoplay => '次のシーンを自動再生';

  @override
  String get settings_playback_autoplay_subtitle =>
      '現在の再生が終了したときに次のシーンを自動的に再生します';

  @override
  String get settings_playback_background => 'バックグラウンド再生';

  @override
  String get settings_playback_background_subtitle =>
      'アプリがバックグラウンドに移動しても動画の音声を再生し続けます';

  @override
  String get settings_playback_audio_focus => '他のアプリの再生時に一時停止';

  @override
  String get settings_playback_audio_focus_subtitle =>
      '他のアプリがオーディオフォーカスを取得したらStashFlowを一時停止します。オフにすると同時再生を許可します。';

  @override
  String get settings_playback_system_controls => 'システムのメディアコントロール';

  @override
  String get settings_playback_system_controls_subtitle =>
      '通知シェードとロック画面に再生コントロールを表示し、ヘッドセットのボタンに応答します。オフにすると、Android がバックグラウンド再生を停止することがあります。';

  @override
  String get settings_playback_auto_pip => '離れるときにピクチャー・イン・ピクチャー';

  @override
  String get settings_playback_auto_pip_subtitle =>
      'シーンの再生中に StashFlow を離れると、ピクチャー・イン・ピクチャーのウィンドウで視聴を続けます。戻ると元のページに戻ります。';

  @override
  String get settings_playback_subtitles => '字幕設定';

  @override
  String get settings_playback_subtitles_subtitle => '自動読み込みと外観';

  @override
  String get settings_playback_subtitle_lang => 'デフォルトの字幕言語';

  @override
  String get player_stream_resolution => '解像度';

  @override
  String get player_stream_original => 'オリジナル';

  @override
  String get player_stream_source => 'ストリームソース';

  @override
  String get player_stream_direct => 'ダイレクト';

  @override
  String get settings_playback_stream_source => 'デフォルトのストリームソース';

  @override
  String get settings_playback_stream_source_subtitle =>
      '再生開始時に使用。利用できない場合はダイレクト';

  @override
  String get settings_playback_stream_resolution => 'デフォルトの解像度';

  @override
  String get settings_playback_stream_resolution_subtitle =>
      'トランスコードされたソースに使用。利用できない場合は次に低い解像度を使用';

  @override
  String get settings_playback_subtitle_lang_subtitle => '利用可能な場合に自動読み込み';

  @override
  String get settings_playback_subtitle_size => '字幕フォントサイズ';

  @override
  String get settings_playback_subtitle_pos => '字幕の垂直位置';

  @override
  String settings_playback_subtitle_pos_desc(String percent) {
    return '下から $percent%';
  }

  @override
  String get settings_playback_subtitle_align => '字幕テキストの配置';

  @override
  String get settings_playback_subtitle_align_subtitle => '複数行字幕の配置設定';

  @override
  String get settings_playback_seek_double_tap => '左右をダブルタップして10秒シーク';

  @override
  String get settings_playback_seek_drag => 'タイムラインをドラッグしてシーク';

  @override
  String get settings_playback_gravity_orientation => '重力制御の画面向き';

  @override
  String get settings_playback_open_fullscreen => 'シーンを全画面で開く';

  @override
  String get settings_playback_open_fullscreen_subtitle =>
      '選択したシーンやランダムシーンを全画面で開きます。前へ／次へでは現在の表示を維持します。';

  @override
  String get settings_playback_controls_layout => 'プレーヤーのコントロール';

  @override
  String get settings_playback_controls_layout_subtitle =>
      '表示するプレーヤーボタン、その順序と配置を選択します';

  @override
  String get settings_playback_controls_inline => 'インライン';

  @override
  String get settings_playback_controls_fullscreen => '全画面';

  @override
  String get settings_playback_controls_bottom => '下部の列';

  @override
  String get settings_playback_controls_top_right => '右上';

  @override
  String get player_control_playlist => 'プレイリスト';

  @override
  String get player_control_theater => 'シアターモード';

  @override
  String get scene_details_pull_fullscreen => '引き下げて全画面表示';

  @override
  String get scene_details_release_fullscreen => '離して全画面表示';

  @override
  String get player_control_volume => '音量';

  @override
  String get settings_playback_gravity_orientation_subtitle =>
      'デバイスのセンサーを使って一致する向きに回転できるようにします（例：左右の横向きに反転）。';

  @override
  String get settings_playback_subtitle_lang_none_disabled => 'なし（無効）';

  @override
  String get settings_playback_subtitle_lang_auto_if_only_one => '自動（1つだけの場合）';

  @override
  String get settings_playback_subtitle_lang_english => '英語';

  @override
  String get settings_playback_subtitle_lang_chinese => '中国語';

  @override
  String get settings_playback_subtitle_lang_german => 'ドイツ語';

  @override
  String get settings_playback_subtitle_lang_french => 'フランス語';

  @override
  String get settings_playback_subtitle_lang_spanish => 'スペイン語';

  @override
  String get settings_playback_subtitle_lang_italian => 'イタリア語';

  @override
  String get settings_playback_subtitle_lang_japanese => '日本語';

  @override
  String get settings_playback_subtitle_lang_korean => '韓国語';

  @override
  String get settings_playback_subtitle_align_left => '左';

  @override
  String get settings_playback_subtitle_align_center => '中央';

  @override
  String get settings_playback_subtitle_align_right => '右';

  @override
  String get settings_support_title => 'サポート';

  @override
  String get settings_support_diagnostics => '診断とプロジェクト情報';

  @override
  String get settings_support_diagnostics_subtitle =>
      'ヘルプが必要なときに実行ログを開いたり、リポジトリに移動したりします。';

  @override
  String get settings_support_update_available => 'アップデートがあります';

  @override
  String get settings_support_update_available_subtitle =>
      'GitHubで新しいバージョンが利用可能です';

  @override
  String settings_support_update_to(String version) {
    return '$version に更新';
  }

  @override
  String get settings_support_update_to_subtitle => '新しい機能と改善が用意されています。';

  @override
  String get settings_support_update_channel => 'アップデートチャンネル';

  @override
  String get settings_support_update_channel_subtitle =>
      '組み込みのアップデート確認が追跡するリリース';

  @override
  String get settings_support_update_channel_stable => '安定版';

  @override
  String get settings_support_update_channel_nightly => 'ナイトリー';

  @override
  String get settings_develop_force_update_dialog => '起動時に常にアップデートダイアログを表示';

  @override
  String get settings_develop_force_update_dialog_subtitle =>
      '最新の場合でも、起動するたびにアップデートダイアログを表示します';

  @override
  String get settings_support_about => 'アプリについて';

  @override
  String get settings_support_about_subtitle => 'プロジェクトとソース情報';

  @override
  String get settings_support_version => 'バージョン';

  @override
  String get settings_support_version_loading => 'バージョン情報を読み込み中...';

  @override
  String get settings_support_version_unavailable => 'バージョン情報が利用できません';

  @override
  String get settings_support_github => 'GitHub リポジトリ';

  @override
  String get settings_support_github_subtitle => 'ソースコードの表示と問題の報告';

  @override
  String get settings_support_github_error => 'GitHubリンクを開けませんでした';

  @override
  String get settings_support_issues => '問題を報告する';

  @override
  String get settings_support_issues_subtitle =>
      'バグを報告して StashFlow の改善にご協力ください';

  @override
  String get settings_develop_title => '開発';

  @override
  String get settings_develop_enable_logging => 'デバッグログを有効にする';

  @override
  String get settings_develop_enable_logging_subtitle =>
      'トラブルシューティング用にアプリのログを記録します';

  @override
  String get settings_develop_save_error_logs => 'サーバーエラー時にログを自動保存';

  @override
  String get settings_develop_save_error_logs_subtitle =>
      '各エラー直前のログを安全なストレージに保存し、最新の20件を保持します。デバッグログの有効化が必要です。';

  @override
  String get settings_develop_clear_error_logs => '保存済みのサーバーエラーログを消去';

  @override
  String get settings_develop_clear_error_logs_subtitle =>
      '安全なストレージから保存済みのログをすべて削除します。';

  @override
  String get settings_develop_clear_error_logs_done => '保存済みのログを消去しました。';

  @override
  String get settings_develop_clear_error_logs_failed => '保存済みのログを消去できませんでした。';

  @override
  String get settings_develop_error_log_lines => 'エラー前に保存する行数';

  @override
  String get settings_develop_saved_error_logs => '保存済みのサーバーエラーログ';

  @override
  String get settings_develop_no_saved_error_logs => '保存済みのサーバーエラーログはありません。';

  @override
  String get settings_develop_saved_error_logs_failed => '保存済みのログを読み込めませんでした。';

  @override
  String get settings_develop_diagnostics => '診断ツール';

  @override
  String get settings_develop_diagnostics_subtitle => 'トラブルシューティングとパフォーマンス';

  @override
  String get settings_develop_video_debug => 'ビデオデバッグ情報を表示';

  @override
  String get settings_develop_video_debug_subtitle =>
      '技術的な再生詳細を動画プレーヤー上にオーバーレイ表示します。';

  @override
  String get settings_develop_log_viewer => 'デバッグログビューアー';

  @override
  String get settings_develop_log_viewer_subtitle => 'アプリ内ログをリアルタイムで表示します。';

  @override
  String get settings_develop_logs_copied => 'ログをクリップボードにコピーしました';

  @override
  String get settings_develop_no_logs => 'まだログはありません。アプリを操作してログを取得してください。';

  @override
  String get settings_server_auth_basic => 'Basic認証';

  @override
  String get settings_server_auth_bearer => 'Bearerトークン';

  @override
  String get settings_server_auth_basic_desc =>
      '\'Authorization: Basic <base64(user:pass)>\' ヘッダーを送信します。';

  @override
  String get settings_server_auth_bearer_desc =>
      '\'Authorization: Bearer <token>\' ヘッダーを送信します。';

  @override
  String get common_edit => '編集';

  @override
  String get common_resolution => '解像度';

  @override
  String get common_orientation => '方向';

  @override
  String get common_landscape => '横向き';

  @override
  String get common_portrait => '縦向き';

  @override
  String get common_square => '正方形';

  @override
  String get performers_filter_saved => 'フィルタ設定をデフォルトとして保存しました';

  @override
  String get images_title => '画像';

  @override
  String get images_filter_title => '画像をフィルター';

  @override
  String get images_filter_saved => 'フィルター設定をデフォルトとして保存しました';

  @override
  String get images_sort_title => '画像を並べ替え';

  @override
  String get images_sort_saved => '並べ替えの設定を既定として保存しました';

  @override
  String get image_rating_updated => '画像の評価が更新されました。';

  @override
  String get gallery_rating_updated => 'ギャラリーの評価が更新されました。';

  @override
  String get common_image => '画像';

  @override
  String get common_gallery => 'ギャラリー';

  @override
  String get images_gallery_rating_unavailable =>
      'ギャラリーの評価は、ギャラリーを閲覧しているときにのみ利用できます。';

  @override
  String images_rating(String rating) {
    return '評価：$rating / 5';
  }

  @override
  String get images_filtered_by_gallery => 'ギャラリーでフィルタ済み';

  @override
  String get images_slideshow_need_two => 'スライドショーには少なくとも画像が2枚必要です。';

  @override
  String get images_slideshow_start_title => 'スライドショーを開始';

  @override
  String images_slideshow_interval(num seconds) {
    return '間隔: ${seconds}s';
  }

  @override
  String images_slideshow_transition_ms(num ms) {
    return 'トランジション: ${ms}ms';
  }

  @override
  String get common_forward => '進む';

  @override
  String get common_backward => '戻る';

  @override
  String get images_slideshow_loop_title => 'スライドショーをループ';

  @override
  String get common_cancel => 'キャンセル';

  @override
  String get common_start => '開始';

  @override
  String get common_done => '完了';

  @override
  String get settings_keybind_assign_shortcut => 'ショートカットを割り当て';

  @override
  String get settings_keybind_press_any => '任意のキーの組み合わせを押してください...';

  @override
  String get scenes_select_tags => 'タグを選択';

  @override
  String get scenes_no_scrapers => '使用可能なスクレイパーがありません';

  @override
  String get scenes_select_scraper => 'スクレイパーを選択';

  @override
  String get scenes_no_results_found => '結果が見つかりませんでした';

  @override
  String get scenes_select_result => '結果を選択';

  @override
  String scenes_scrape_failed(String error) {
    return 'スクレイプに失敗しました: $error';
  }

  @override
  String get scenes_updated_successfully => 'シーンが正常に更新されました';

  @override
  String scenes_update_failed(String error) {
    return 'シーンの更新に失敗しました: $error';
  }

  @override
  String get scenes_edit_title => 'シーンを編集';

  @override
  String get scenes_field_studio => 'スタジオ';

  @override
  String get scenes_field_tags => 'タグ';

  @override
  String get scenes_field_urls => 'リンク';

  @override
  String get scenes_edit_performer => '出演者を編集';

  @override
  String get scenes_edit_studio => 'スタジオを編集';

  @override
  String get common_no_title => 'タイトルなし';

  @override
  String get scenes_select_studio => 'スタジオを選択';

  @override
  String get scenes_select_performers => '出演者を選択';

  @override
  String get scenes_unmatched_scraped_tags => '一致しないスクレイプ済みタグ';

  @override
  String get scenes_unmatched_scraped_performers => '一致しないスクレイプ済み出演者';

  @override
  String get scenes_no_matching_performer_found => 'ライブラリに一致する出演者が見つかりません';

  @override
  String get common_unknown => '不明';

  @override
  String scenes_studio_id_prefix(String id) {
    return 'スタジオID: $id';
  }

  @override
  String get tags_search_placeholder => 'タグを検索...';

  @override
  String get scenes_duration_short => '< 5分';

  @override
  String get scenes_duration_medium => '5-20分';

  @override
  String get scenes_duration_long => '> 20分';

  @override
  String get details_scene_fingerprint_query => 'シーンのフィンガープリントクエリ';

  @override
  String get scenes_available_scrapers => '使用可能なスクレイパー';

  @override
  String get scrape_results_existing => '既存の結果';

  @override
  String get scrape_results_scraped => '取得済み結果';

  @override
  String get stats_refresh_statistics => '統計を更新する';

  @override
  String get stats_library_stats => '図書館統計';

  @override
  String get stats_stash_glance => 'スタッシュの概要';

  @override
  String get stats_content => 'コンテンツ';

  @override
  String get stats_organization => '組織';

  @override
  String get stats_activity => '活動';

  @override
  String get stats_scenes => 'シーン';

  @override
  String get stats_galleries => 'ギャラリー';

  @override
  String get stats_performers => '出演者';

  @override
  String get stats_studios => 'スタジオ';

  @override
  String get stats_groups => 'グループ';

  @override
  String get stats_tags => 'タグ';

  @override
  String get stats_total_plays => '総再生数';

  @override
  String stats_unique_items(int count) {
    return '固有アイテム数 $count';
  }

  @override
  String get stats_total_o_count => '合計 O カウント';

  @override
  String get cast_airplay_pairing => 'AirPlay ペアリング';

  @override
  String get cast_enter_pin => 'テレビに表示されている4桁のPINを入力してください';

  @override
  String get cast_pair => 'ペア';

  @override
  String cast_connecting_to(String deviceName) {
    return '$deviceName に接続中...';
  }

  @override
  String cast_casting_to(String deviceName) {
    return '$deviceName で再生中';
  }

  @override
  String cast_pairing_failed(String error) {
    return 'ペアリングに失敗しました: $error';
  }

  @override
  String cast_failed_to_cast(String error) {
    return 'キャストに失敗しました: $error';
  }

  @override
  String get cast_searching => 'デバイスを検索しています...';

  @override
  String get cast_cast_to_device => 'デバイスへのキャスト';

  @override
  String get settings_storage_images => '画像';

  @override
  String get settings_storage_videos => '動画';

  @override
  String get settings_storage_database => 'データベース';

  @override
  String get settings_storage_clearing_image => '画像キャッシュをクリアしています...';

  @override
  String get settings_storage_clearing_video => 'ビデオキャッシュをクリアしています...';

  @override
  String get settings_storage_clearing_database => 'データベースキャッシュをクリアしています...';

  @override
  String get settings_storage_cleared_image => '画像キャッシュがクリアされました';

  @override
  String get settings_storage_cleared_video => 'ビデオキャッシュがクリアされました';

  @override
  String get settings_storage_cleared_database => 'データベースキャッシュがクリアされました';

  @override
  String get settings_storage_clear => 'クリア';

  @override
  String get settings_storage_error_loading => 'サイズの読み込みエラー';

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
  String get settings_storage_unlimited => '無制限';

  @override
  String get settings_storage_limits => '限界';

  @override
  String get settings_storage_limits_subtitle => '最大キャッシュ サイズを設定する';

  @override
  String get settings_storage_max_image_cache => '最大画像キャッシュ (MB)';

  @override
  String get settings_storage_max_video_cache => '最大ビデオ キャッシュ (MB)';

  @override
  String get settings_storage => 'ストレージとキャッシュ';

  @override
  String get settings_storage_usage => 'ストレージ使用量';

  @override
  String get settings_storage_usage_subtitle => 'キャッシュの使用容量';

  @override
  String get settings_storage_subtitle => 'ローカルキャッシュとストレージ制限の管理';

  @override
  String get performers_field_name => '名前';

  @override
  String get performers_field_url => 'URL';

  @override
  String get performers_field_details => '詳細';

  @override
  String get performers_field_birth_year => '誕生年';

  @override
  String get performers_field_age => '年齢';

  @override
  String get performers_field_death_year => '没年';

  @override
  String get performers_field_scene_count => 'シーン数';

  @override
  String get performers_field_image_count => '画像数';

  @override
  String get performers_field_gallery_count => 'ギャラリー数';

  @override
  String get performers_field_play_count => '再生回数';

  @override
  String get performers_field_o_counter => 'Oカウンター';

  @override
  String get performers_field_tag_count => 'タグ数';

  @override
  String get performers_field_created_at => '作成日時';

  @override
  String get performers_field_updated_at => '更新日時';

  @override
  String get galleries_field_title => 'タイトル';

  @override
  String get galleries_field_details => '詳細';

  @override
  String get galleries_field_date => '日付';

  @override
  String get galleries_field_performer_age => '出演者年齢';

  @override
  String get galleries_field_performer_count => '出演者数';

  @override
  String get galleries_field_tag_count => 'タグ数';

  @override
  String get galleries_field_url => 'URL';

  @override
  String get galleries_field_id => 'ID';

  @override
  String get galleries_field_path => 'パス';

  @override
  String get galleries_field_checksum => 'チェックサム';

  @override
  String get galleries_field_image_count => '画像数';

  @override
  String get galleries_field_file_count => 'ファイル数';

  @override
  String get galleries_field_created_at => '作成日時';

  @override
  String get galleries_field_updated_at => '更新日時';

  @override
  String get images_field_id => 'ID';

  @override
  String get images_field_title => 'タイトル';

  @override
  String get images_field_details => '詳細';

  @override
  String get images_field_path => 'パス';

  @override
  String get images_field_url => 'URL';

  @override
  String get images_field_file_count => 'ファイル数';

  @override
  String get images_field_o_counter => 'Oカウンター';

  @override
  String get studios_field_name => '名前';

  @override
  String get studios_field_details => '詳細';

  @override
  String get studios_field_aliases => '別名';

  @override
  String get studios_field_url => 'URL';

  @override
  String get studios_field_tag_count => 'タグ数';

  @override
  String get studios_field_scene_count => 'シーン数';

  @override
  String get studios_field_image_count => '画像数';

  @override
  String get studios_field_gallery_count => 'ギャラリー数';

  @override
  String get studios_field_sub_studio_count => 'サブスタジオ数';

  @override
  String get studios_field_created_at => '作成日時';

  @override
  String get studios_field_updated_at => '更新日時';

  @override
  String get scenes_field_performer_age => '出演者年齢';

  @override
  String get scenes_field_performer_count => '出演者数';

  @override
  String get scenes_field_tag_count => 'タグ数';

  @override
  String get scenes_field_code => 'コード';

  @override
  String get scenes_field_details => '詳細';

  @override
  String get scenes_field_director => '監督';

  @override
  String get scenes_field_url => 'URL';

  @override
  String get scenes_field_date => '日付';

  @override
  String get scenes_field_path => 'パス';

  @override
  String get scenes_field_captions => '字幕';

  @override
  String get scenes_field_duration => '時間（秒）';

  @override
  String get scenes_field_bitrate => 'ビットレート';

  @override
  String get scenes_field_video_codec => 'ビデオコーデック';

  @override
  String get scenes_field_audio_codec => 'オーディオコーデック';

  @override
  String get scenes_field_framerate => 'フレームレート';

  @override
  String get scenes_field_file_count => 'ファイル数';

  @override
  String get scenes_field_play_count => '再生回数';

  @override
  String get scenes_field_play_duration => '再生時間';

  @override
  String get scenes_field_o_counter => 'Oカウンター';

  @override
  String get scenes_field_last_played_at => '最終再生日時';

  @override
  String get scenes_field_resume_time => 'レジューム時間';

  @override
  String get scenes_field_interactive_speed => 'インタラクティブスピード';

  @override
  String get scenes_field_id => 'ID';

  @override
  String get scenes_field_stash_id_count => 'Stash ID数';

  @override
  String get scenes_field_oshash => 'OSHash';

  @override
  String get scenes_field_checksum => 'チェックサム';

  @override
  String get scenes_field_phash => 'pHash';

  @override
  String get scenes_field_created_at => '作成日時';

  @override
  String get scenes_field_updated_at => '更新日時';

  @override
  String get cast_stopped_resuming_locally => 'キャストが停止しました。ローカルで再生を再開します';

  @override
  String get cast_stop_casting => 'キャストを停止';

  @override
  String get cast_cast => 'キャスト';

  @override
  String get common_add => '追加';

  @override
  String get common_remove => '削除';

  @override
  String get common_clear => 'クリア';

  @override
  String get common_download => 'ダウンロード';

  @override
  String get common_star => 'スター';

  @override
  String get settings_interface_card_title_font_size => 'カードタイトルのフォントサイズ';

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
  String get saving_video => 'ギャラリーに保存中...';

  @override
  String get saved_to_album => 'StashFlowアルバムに保存しました';

  @override
  String gallery_error(String message) {
    return 'ギャラリーエラー: $message';
  }

  @override
  String failed_to_save(String error) {
    return '保存に失敗しました: $error';
  }

  @override
  String get saving_image => '画像を保存中...';

  @override
  String common_select(String label) {
    return '$labelを選択';
  }

  @override
  String common_saved_to(String path) {
    return '$path に保存されました';
  }

  @override
  String get recent_searches => '最近の検索';

  @override
  String get initializing_player => 'プレーヤーを初期化しています...';

  @override
  String get sort_scenes => 'シーンを並べ替え';

  @override
  String get failed_to_load_tap_to_retry => '読み込みに失敗しました。タップして再試行してください。';

  @override
  String get would_you_like_to_visit_the_release_page_to_download_it =>
      'リリース ページにアクセスしてダウンロードしますか？';

  @override
  String get to_get_started_configure_stash_server =>
      '開始するには、Stash サーバーの接続設定を行う必要があります。';

  @override
  String get loading => '読み込み中';

  @override
  String get wip => 'WIP';

  @override
  String get performer_filters => '出演者フィルター';

  @override
  String get update_download_install_prompt =>
      '今すぐダウンロードしてインストールするか、リリース ページで詳細を確認してください。';

  @override
  String get update_download_and_install => 'ダウンロードしてインストール';

  @override
  String get update_downloading => 'アップデートをダウンロード中…';

  @override
  String update_downloading_progress(int percent) {
    return 'アップデートをダウンロード中… $percent%';
  }

  @override
  String get update_ready_to_install => 'アップデートをインストールする準備ができました。';

  @override
  String get update_install => 'インストール';

  @override
  String get update_install_permission_required =>
      'StashFlow に不明なアプリのインストールを許可してから、ここに戻って続行してください。';

  @override
  String get update_download_failed =>
      'アップデートをダウンロードできませんでした。接続を確認してもう一度お試しください。';

  @override
  String get update_install_failed => 'システムのインストーラーを開けませんでした。';

  @override
  String update_available(String version) {
    return 'StashFlowの新しいバージョン ($version) が利用可能です。';
  }

  @override
  String details_failed_update_favorite(String error) {
    return 'お気に入りの更新に失敗しました: $error';
  }

  @override
  String get scene_info_id => 'シーンID';

  @override
  String get scene_info_original_file_path => '元のファイルパス';

  @override
  String get scene_info_resume_time => '再開時間';

  @override
  String get scene_info_play_duration => '再生時間';

  @override
  String get scene_info_urls => 'URL';

  @override
  String get scene_info_resolution => '解決';

  @override
  String get scene_info_bitrate => 'ビットレート';

  @override
  String get scene_info_frame_rate => 'フレームレート';

  @override
  String get scene_info_format => '形式';

  @override
  String get scene_info_video_codec => 'ビデオコーデック';

  @override
  String get scene_info_audio_codec => 'オーディオコーデック';

  @override
  String get scene_info_stream => 'ストリーム';

  @override
  String get scene_info_preview => 'プレビュー';

  @override
  String get scene_info_preview_unavailable => 'プレビュー動画を利用できません';

  @override
  String get scene_info_screenshot => 'スクリーンショット';

  @override
  String get scene_info_cover => 'カバー';

  @override
  String get scene_info_caption => 'キャプション';

  @override
  String get scene_info_vtt => 'VTT';

  @override
  String get scene_info_sprite => 'スプライト';

  @override
  String get scene_info_technical => 'テクニカル';

  @override
  String scene_studio_id(String id) {
    return 'ID: $id';
  }

  @override
  String scene_rating_stars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count スター',
      one: '1 つ星',
    );
    return '$_temp0';
  }

  @override
  String get main_startup_failed => 'StashFlow の開始に失敗しました';

  @override
  String get main_startup_failed_desc =>
      'アプリの初期化が完了する前に、スタートアップ サービスが失敗しました。診断を確認した後、アプリを再起動します。';

  @override
  String common_searching_for(String query) {
    return '検索中:「$query」';
  }

  @override
  String get cast_device => 'デバイス';

  @override
  String get auth_enter_passcode => '続行するにはパスコードを入力してください。';

  @override
  String get auth_unlock => 'ロックを解除する';

  @override
  String get auth_incorrect_passcode => '間違ったパスコード';

  @override
  String get auth_app_locked => 'アプリがロックされました';

  @override
  String get settings_security_passcode => 'パスコード';

  @override
  String get settings_security_passcode_configured => '設定済み';

  @override
  String get settings_security_passcode_not_configured => '未設定';

  @override
  String get settings_security_passcode_saved => 'パスコードが保存されました';

  @override
  String get settings_security_passcode_removed => 'パスコードが削除されました';

  @override
  String get settings_security_enable_app_lock => 'アプリロックを有効にする';

  @override
  String get settings_security_enable_app_lock_subtitle =>
      'アプリの再開/起動時にパスコードを要求します。';

  @override
  String get settings_security_lock_on_launch => 'アプリ起動時にロックする';

  @override
  String get settings_security_lock_on_launch_subtitle =>
      'アプリを開いたらすぐにパスコードを要求します。';

  @override
  String get settings_security_biometric_unlock => '生体認証でロック解除';

  @override
  String get settings_security_biometric_unlock_subtitle =>
      '指紋認証または顔認証を使用します。パスコードは引き続き代替手段として使用できます。';

  @override
  String get auth_use_biometrics => '生体認証を使用';

  @override
  String get auth_biometric_reason => 'StashFlow のロックを解除';

  @override
  String get settings_security_background_lock_timer => 'バックグラウンドロックタイマー';

  @override
  String get settings_security_background_lock_timer_subtitle =>
      'アプリがロックされるまでにバックグラウンドに留まることができる時間。';

  @override
  String get settings_security_recents_preview => '最近使ったアプリのプレビュー';

  @override
  String get settings_security_recents_preview_subtitle =>
      'Android の最近使ったアプリ画面での StashFlow の表示方法。';

  @override
  String get settings_security_recents_hidden => '非表示';

  @override
  String get settings_security_recents_blurred => 'ぼかし';

  @override
  String get settings_security_recents_normal => '通常';

  @override
  String get settings_security_set_passcode => 'パスコードを設定する';

  @override
  String get settings_security_passcode_prompt => 'パスコード（4～8桁）';

  @override
  String get settings_security_confirm_passcode => '確認する';

  @override
  String get settings_security_error_numeric => '長さ 4 ～ 8 の数字のみを使用してください。';

  @override
  String get settings_security_error_mismatch => 'パスコードが一致しません。';

  @override
  String get common_change => '変化';

  @override
  String get common_set => 'セット';

  @override
  String get common_immediately => 'すぐに';

  @override
  String common_sec(int value) {
    return '$value 秒';
  }

  @override
  String common_min(int value) {
    return '$value分';
  }

  @override
  String common_s(int value) {
    return '${value}s';
  }

  @override
  String get settings_security_title => '安全';

  @override
  String get settings_security_subtitle => 'アプリロックとパスコードの設定';

  @override
  String get settings_security_app_lock => 'アプリロック';

  @override
  String get settings_security_app_lock_subtitle =>
      'バックグラウンド化後はパスコードでアクセスを保護します。';

  @override
  String get common_saved_filters => '保存されたフィルター';

  @override
  String get tools => 'ツール';

  @override
  String get tools_section_subtitle => 'シーンのメンテナンスとメタデータのワークフロー。';

  @override
  String get tools_scene_deduplication_subtitle => '重複するシーンを見つけて管理します。';

  @override
  String get tools_scene_tagger_subtitle =>
      'Stash-boxを使用して現在のシーンページをスクレイピングします。';

  @override
  String get preset_deleted => 'プリセットが削除されました';

  @override
  String get delete_preset => 'プリセットの削除';

  @override
  String get common_delete => '消去';

  @override
  String get save_preset => 'プリセットの保存';

  @override
  String get no_saved_presets => '保存されたプリセットはありません';

  @override
  String get scene_tagger => 'シーンタグ付け';

  @override
  String get scene_tagger_current_page => '現在のページ';

  @override
  String get scene_tagger_random_unorganized => '未整理のシーンをランダムに選択';

  @override
  String get scene_tagger_hide_unmatched => '一致しないシーンを非表示';

  @override
  String scene_tagger_create_performers(String names) {
    return '適用時に未登録の出演者を作成する：$names';
  }

  @override
  String get scene_tagger_status => '状態';

  @override
  String get scene_tagger_no_match => '一致するシーンはありません';

  @override
  String get scene_tool_scroll_for_more => 'スクロールして他の設定を表示';

  @override
  String get page_size => 'ページサイズ';

  @override
  String get mode => 'モード';

  @override
  String get sort => '並び替え';

  @override
  String get desc => '降順';

  @override
  String get asc => '昇順';

  @override
  String get filter => 'フィルター';

  @override
  String get load_preset => 'プリセットをロードする';

  @override
  String get preset => 'プリセット';

  @override
  String get stash_box_scraper => 'スタッシュボックススクレーパー';

  @override
  String get start_tagging => 'タグ付けを開始する';

  @override
  String get stop => '停止';

  @override
  String get open_scene => 'シーンを開く';

  @override
  String get skip => 'スキップ';

  @override
  String get apply => '適用する';

  @override
  String get selected => '選択済み';

  @override
  String get select => '選択';

  @override
  String get preview => 'プレビュー';

  @override
  String get delete_scene => 'シーンの削除';

  @override
  String get metadata_only => 'メタデータのみ';

  @override
  String get files => 'ファイル';

  @override
  String get scene_deleted => 'シーンが削除されました';

  @override
  String get delete_metadata => 'メタデータの削除';

  @override
  String get delete_files => 'ファイルの削除';

  @override
  String get scene_deduplication => 'シーンの重複排除';

  @override
  String get no_duplicates_found => '重複は見つかりませんでした。';

  @override
  String get search_accuracy => '検索精度';

  @override
  String get duration_difference => '期間の違い';

  @override
  String get only_select_matching_codecs => '一致するコーデックのみを選択する';

  @override
  String get select_scenes => 'シーンを選択する';

  @override
  String get all_but_largest_resolution => '最大解像度以外のすべて';

  @override
  String get all_but_largest_file => '最大のファイルを除くすべてのファイル';

  @override
  String get all_but_oldest => '最古以外はすべて';

  @override
  String get all_but_youngest => '最年少以外全員';

  @override
  String get select_none => '何も選択しない';

  @override
  String get merge => 'マージ';

  @override
  String get previous_page => '前のページへ';

  @override
  String get next_page => '次のページ';

  @override
  String scene_deduplication_page_count(int page, int totalPages) {
    return 'ページ $page / $totalPages';
  }

  @override
  String scene_tagger_result_count(int index, int total) {
    return '結果 $index / $total';
  }

  @override
  String delete_preset_confirm(String name) {
    return '「$name」を削除しますか?この操作は元に戻すことができません。';
  }

  @override
  String get enter_preset_name => 'プリセット名を入力してください';

  @override
  String get delete_scene_confirm => 'このシーンを削除してもよろしいですか?';

  @override
  String delete_selected_count(int selectedCount) {
    return '選択したものを削除 ($selectedCount)';
  }

  @override
  String get saved_presets => '保存済みプリセット';

  @override
  String get current_settings => '現在の設定';

  @override
  String get available_presets => '利用可能なプリセット';

  @override
  String get existing_names_are_overwritten => '既存の名前は上書きされます';

  @override
  String get active_settings_saved_server => '現在有効な設定がサーバーに保存されます。';

  @override
  String failed_to_save_filter(String error) {
    return 'フィルターの保存に失敗しました: $error';
  }

  @override
  String failed_to_delete_preset(String error) {
    return 'プリセットの削除に失敗しました: $error';
  }

  @override
  String sort_label(String sortLabel) {
    return '並び順: $sortLabel';
  }

  @override
  String filters_count(int count) {
    return 'フィルター: $count';
  }

  @override
  String search_label(String query) {
    return '検索: $query';
  }

  @override
  String failed_to_load_presets(String error) {
    return 'プリセットの読み込みに失敗しました: $error';
  }

  @override
  String saved_item(String item) {
    return '$item を保存しました';
  }

  @override
  String unable_to_load_stash_boxes(String error) {
    return 'Stash Box を読み込めません: $error';
  }

  @override
  String delete_n_scenes_question(int count) {
    return '$count 件のシーンを削除しますか？';
  }

  @override
  String get delete_scenes_help =>
      'Stash のメタデータのみを削除するか、シーンファイルと生成された補助ファイルも削除するかを選択してください。';

  @override
  String deleted_n_scenes(int count) {
    return '$count 件のシーンを削除しました';
  }

  @override
  String delete_failed_error(String error) {
    return '削除に失敗しました: $error';
  }

  @override
  String get configuration => '設定';

  @override
  String missing_phashes_for_scenes(int count) {
    return '$count 件のシーンで phash が不足しています。phash 生成タスクを実行してください。';
  }

  @override
  String get merge_editing_not_wired => 'マージ編集はまだ StashFlow に実装されていません。';

  @override
  String duplicate_sets_count(int count) {
    return '$count 件の重複セット';
  }

  @override
  String duplicate_set_number(int number) {
    return '重複セット $number';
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
      other: '$countString 件のタグ',
      one: '1 件のタグ',
      zero: 'タグなし',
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
      other: '$countString 件のグループ',
      one: '1 件のグループ',
      zero: 'グループなし',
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
      other: '$countString 件のマーカー',
      one: '1 件のマーカー',
      zero: 'マーカーなし',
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
      other: '$countString 件のギャラリー',
      one: '1 件のギャラリー',
      zero: 'ギャラリーなし',
    );
    return '$_temp0';
  }

  @override
  String scene_tagger_checked_matches_summary(int checked, int matches) {
    return '$checked 件確認 • $matches 件一致';
  }

  @override
  String scene_tagger_page_summary(int count) {
    return 'このページのシーン数: $count';
  }

  @override
  String get no_matched_scenes_yet => '一致したシーンはまだありません。';

  @override
  String get no_scenes_match_configuration => 'この設定に一致するシーンはありません。';

  @override
  String scene_tagger_checked_count(int count) {
    return '$count 件確認済み';
  }

  @override
  String scene_tagger_progress(int checked, int total) {
    return '$checked / $total';
  }

  @override
  String get stats_library_stats_tooltip => '長押しでライブラリ統計を表示';

  @override
  String get scene_details_marker_created => 'マーカーが作成されました';

  @override
  String scene_details_failed_to_create_marker(String error) {
    return 'マーカーの作成に失敗しました: $error';
  }

  @override
  String get scene_details_delete_marker_title => 'マーカーの削除';

  @override
  String scene_details_delete_marker_content(String title) {
    return 'マーカー「$title」を削除しますか?';
  }

  @override
  String get scene_details_marker_deleted => 'マーカーが削除されました';

  @override
  String scene_details_failed_to_delete_marker(String error) {
    return 'マーカーの削除に失敗しました: $error';
  }

  @override
  String get scene_details_add_marker => 'マーカーを追加する';

  @override
  String get scene_details_create_marker => '作成する';

  @override
  String scene_details_delete_marker_tooltip(String title) {
    return 'マーカー $title を削除';
  }

  @override
  String get scenes_page_markers_tooltip => 'マーカー';

  @override
  String get auto_marker_name => 'マーカー名';

  @override
  String get auto_missing_field => '不足しているフィールド';

  @override
  String get filter_markers_title => 'フィルターマーカー';

  @override
  String get marker_title => 'マーカー';

  @override
  String get duration_title => '間隔';

  @override
  String get scene_title => 'シーン';

  @override
  String get dates_title => '日付';

  @override
  String get created_at_title => '作成日';

  @override
  String get updated_at_title => '更新日';

  @override
  String get scene_date_title => 'シーンの日付';

  @override
  String get scene_created_at_title => 'シーンの作成日';

  @override
  String get scene_updated_at_title => 'シーンの更新日時';

  @override
  String get organized_title => '整頓された';

  @override
  String get interactive_title => '相互の作用';

  @override
  String get scraped_metadata_title => 'スクレイピングされたメタデータ';

  @override
  String get local_scene_title => '現地の様子';

  @override
  String get sort_markers_title => 'ソートマーカー';

  @override
  String get markers_title => 'マーカー';

  @override
  String get sub_group_count_title => 'サブグループ数';

  @override
  String get markers_browsing_mode_subtitle => 'マーカーのデフォルトの閲覧モード';

  @override
  String get stats_subtitle_0_gb => '0.00GB';

  @override
  String get stats_subtitle_0_unique_items => '0 個のユニークなアイテム';

  @override
  String get markers_search_hint => '検索マーカー';

  @override
  String get tags_title => 'タグ';

  @override
  String get scenes_title => 'シーン';

  @override
  String get settings_config_backup_title => 'アプリ設定';

  @override
  String get settings_config_backup_subtitle => 'ユーザー向け設定とサーバープロファイルを保存または置換';

  @override
  String get settings_config_export => '設定を保存';

  @override
  String get settings_config_import => '設定をインポート';

  @override
  String get settings_config_include_credentials => '認証情報を暗号化せずに含める';

  @override
  String get settings_config_credentials_warning =>
      'このファイルを持っている人は誰でも、サーバーの認証情報とアプリロックのパスコードを読むことができます。';

  @override
  String get settings_config_exported => '設定を保存しました';

  @override
  String get settings_config_import_title => 'アプリ設定を置き換えますか？';

  @override
  String settings_config_import_summary(int profileCount) {
    return 'このファイルには $profileCount 個のサーバープロファイルが含まれています。インポートすると、現在のユーザー向け設定とプロファイルがすべて置き換えられます。';
  }

  @override
  String get settings_config_import_confirm => '設定を置き換え';

  @override
  String get settings_config_imported =>
      '設定をインポートしました。すべての設定を適用するにはアプリを再起動してください。';

  @override
  String get settings_config_invalid => '設定ファイルが無効またはサポートされていません。';

  @override
  String get settings_config_plaintext_label =>
      '認証情報はエクスポートしたファイルに読み取り可能なテキストとして保存されます。';

  @override
  String get scenes_field_production_date => '制作日';

  @override
  String get sort_o_count_all => 'Oカウンター（子スタジオを含む）';

  @override
  String get sort_performers_count_all => '出演者数（子スタジオを含む）';

  @override
  String get sort_scene_marker_count => 'シーンマーカー数';

  @override
  String get sort_sub_group_description => 'サブグループの説明';

  @override
  String get sort_sub_group_order => 'サブグループの順序';

  @override
  String get sort_scene_id => 'シーンID';

  @override
  String get sort_scenes_updated_at => 'シーン更新日時';

  @override
  String get filter_ids => 'ID（カンマ区切り）';

  @override
  String get filter_excluded_ids => '除外ID（カンマ区切り）';

  @override
  String get filter_depth => '階層の深さ';

  @override
  String get filter_distance => '距離';

  @override
  String get filter_endpoint => 'エンドポイント';

  @override
  String get filter_custom_fields => 'カスタムフィールド';

  @override
  String get filter_field => 'フィールド';

  @override
  String get filter_values => '値（カンマ区切り）';

  @override
  String get filter_folder => 'フォルダー';

  @override
  String get filter_photographer => '写真家';

  @override
  String get settings_playback_mpv_title => '動画のデコードと出力';

  @override
  String get settings_playback_mpv_subtitle =>
      '新しく作成されるプレーヤーに適用されます。再生中の動画や読み込み済みのフィードプレーヤーに適用するには、アプリを再起動してください。';

  @override
  String get settings_playback_mpv_vo => '映像出力 (vo)';

  @override
  String get settings_playback_mpv_hwdec => 'ハードウェアデコード (hwdec)';

  @override
  String get settings_playback_mpv_default => 'プラットフォームの既定値';

  @override
  String get settings_playback_mpv_software => 'ソフトウェアデコード (no)';

  @override
  String get settings_playback_mpv_auto => '自動 (auto)';

  @override
  String get settings_playback_mpv_auto_safe => '自動・安全なモード (auto-safe)';

  @override
  String get settings_playback_mpv_auto_copy => '自動・コピーバック (auto-copy)';

  @override
  String get settings_playback_mpv_gpu => 'GPU 出力 (gpu)';

  @override
  String get settings_playback_mpv_libmpv => '埋め込み出力 (libmpv)';

  @override
  String get settings_playback_mpv_embed => 'Android 直接出力 (mediacodec_embed)';

  @override
  String get settings_playback_mpv_mediacodec =>
      'Android ハードウェアデコーダー (mediacodec)';

  @override
  String get settings_playback_mpv_mediacodec_copy =>
      'Android ハードウェアデコーダー・コピーバック (mediacodec-copy)';

  @override
  String get settings_playback_mpv_embed_help =>
      'Android 直接出力を選択するとデコーダーは mediacodec になります。mpv による字幕描画や映像フィルターには対応していません。別のデコーダーを選ぶと、出力は既定値に戻ります。';

  @override
  String get settings_playback_mpv_gpu_next => 'GPU next 出力 (gpu-next、Android)';

  @override
  String get settings_playback_mpv_rendering => '描画と動き';

  @override
  String get settings_playback_mpv_interpolation => 'フレーム補間 (interpolation)';

  @override
  String get settings_playback_mpv_sync => '映像同期 (video-sync)';

  @override
  String get settings_playback_mpv_tscale => '補間フィルター (tscale)';

  @override
  String get settings_playback_mpv_scale => '拡大フィルター (scale)';

  @override
  String get settings_playback_mpv_dscale => '縮小フィルター (dscale)';

  @override
  String get settings_playback_mpv_cscale => '色差フィルター (cscale)';

  @override
  String get settings_playback_mpv_deband => 'バンディング軽減 (deband)';

  @override
  String get settings_playback_mpv_enabled => '有効 (yes)';

  @override
  String get settings_playback_mpv_disabled => '無効 (no)';

  @override
  String get settings_playback_mpv_conf => 'カスタム mpv 設定';

  @override
  String get settings_playback_mpv_rendering_help =>
      '新しいプレーヤーのみ。補間は標準で display-resample を使いますが、デスクトップのタイミングにより制限される場合があります。Android 直接出力は描画設定を無視します。高品質フィルターは GPU 負荷を増やします。';

  @override
  String get settings_playback_mpv_conf_help =>
      '1 行に option=value を入力。# コメント行と引用符付きの値に対応します。下の対応設定は選択項目より優先されます。プロファイル、外部ファイル、スクリプト、アプリ管理の設定には対応しません。無効な値は mpv に無視される場合があります。空にして保存するとリセットされます。全プレーヤーへの反映にはアプリを再起動してください。';

  @override
  String get settings_playback_mpv_conf_invalid =>
      '対応する option=value 行を使ってください（最大 16,384 文字）。';

  @override
  String get settings_playback_mpv_conf_saved =>
      '保存しました。全プレーヤーへの反映にはアプリを再起動してください。';

  @override
  String get settings_playback_mpv_libmpv_software => '埋め込みソフトウェア出力 (libmpv)';

  @override
  String get settings_playback_mpv_vaapi => 'VA-API デコード (vaapi)';

  @override
  String get settings_playback_mpv_vaapi_copy =>
      'VA-API デコード・コピーバック (vaapi-copy)';

  @override
  String get settings_playback_mpv_nvdec => 'NVIDIA デコード (nvdec)';

  @override
  String get settings_playback_mpv_nvdec_copy =>
      'NVIDIA デコード・コピーバック (nvdec-copy)';

  @override
  String get settings_playback_mpv_vdpau_copy =>
      'VDPAU デコード・コピーバック (vdpau-copy)';

  @override
  String get settings_playback_mpv_linux_help =>
      'Linux は埋め込み libmpv を使用し、gpu-next やウィンドウ出力は使用しません。ソフトウェア出力は低速で GPU 描画設定を無視します。デコーダー対応は GPU とドライバーによって異なります。コピーバック方式はソフトウェア出力でも使えます。非対応の場合はソフトウェアデコードに切り替わります。';

  @override
  String get settings_interface_miniplayer_bottom_spacer => 'ミニプレーヤー下部の余白';

  @override
  String get settings_interface_miniplayer_bottom_spacer_subtitle =>
      'システムのタスクバーに隠れる場合に、ミニプレーヤーとフローティング操作ボタンの下に余白を追加します。';

  @override
  String get settings_interface_miniplayer_bottom_offset => '下端からの距離';

  @override
  String get tools_library_scan => 'ライブラリをスキャン';

  @override
  String get tools_generate_content => 'コンテンツを生成';

  @override
  String get tools_scan_description => 'サーバー上の新規・変更ファイルを検出します。';

  @override
  String get tools_generate_description => 'サーバーの現在のプレビュー設定でライブラリのメディアを生成します。';

  @override
  String get tools_run_all => 'ライブラリ全体で実行';

  @override
  String get tools_run_selected => '選択したフォルダーで実行';

  @override
  String get tools_task_options => 'タスクのオプション';

  @override
  String get tools_options_sync => '変更は使用中のサーバーに自動保存され、ウェブアプリと共有されます。';

  @override
  String get tools_option_covers => 'シーンのカバー';

  @override
  String get tools_option_previews => '動画プレビュー';

  @override
  String get tools_option_image_previews => 'アニメーション画像プレビュー';

  @override
  String get tools_option_sprites => 'スプライトとVTTファイル';

  @override
  String get tools_option_phashes => '動画の知覚ハッシュ';

  @override
  String get tools_option_image_thumbnails => '画像のサムネイル';

  @override
  String get tools_option_image_phashes => '画像の知覚ハッシュ';

  @override
  String get tools_option_clip_previews => 'クリップのプレビュー';

  @override
  String get tools_option_rescan => '未変更のファイルも再スキャン';

  @override
  String get tools_option_markers => 'マーカー動画';

  @override
  String get tools_option_marker_previews => 'マーカーのアニメーションプレビュー';

  @override
  String get tools_option_marker_screenshots => 'マーカーのスクリーンショット';

  @override
  String get tools_option_transcodes => 'トランスコード';

  @override
  String get tools_option_heatmaps => 'インタラクティブヒートマップと速度';

  @override
  String get tools_option_overwrite => '既存の生成ファイルを上書き';

  @override
  String get tools_overwrite_warning => '既存の生成メディアは置き換えられます。';

  @override
  String get tools_load_failed => 'サーバーのタスク設定を読み込めませんでした。接続を確認して再試行してください。';

  @override
  String get tools_save_failed => '変更をサーバーに保存できませんでした。元の値に戻しました。再試行してください。';

  @override
  String get tools_start_failed =>
      'ジョブの登録を確認できませんでした。再試行する前にサーバーのキューを確認してください。';

  @override
  String tools_job_queued(String id) {
    return 'ジョブ $id をサーバーのキューに登録しました。';
  }

  @override
  String get tools_select_folders => 'サーバーのフォルダーを選択';

  @override
  String get tools_server_folders => 'サーバーのパスを参照または入力し、フォルダーを選択に追加してください。';

  @override
  String get tools_server_path => 'サーバーのフォルダーパス';

  @override
  String get tools_browse => '参照';

  @override
  String get tools_parent_folder => '親フォルダーへ';

  @override
  String get tools_directory_failed =>
      'サーバーのフォルダー一覧を取得できませんでした。パスを確認して再試行するか、手動で入力してください。';

  @override
  String get tools_job_queue => 'サーバーのジョブキュー';

  @override
  String get tools_jobs_empty => 'サーバーのキューにジョブはありません。';

  @override
  String get tools_jobs_failed => 'サーバーのキューを読み込めませんでした。接続を確認して再試行してください。';

  @override
  String get tools_job_ready => '待機中';

  @override
  String get tools_job_running => '実行中';

  @override
  String get tools_job_stopping => '停止中';

  @override
  String get tools_job_finished => '完了';

  @override
  String get tools_job_cancelled => 'キャンセル済み';

  @override
  String get tools_job_failed => '失敗';

  @override
  String tools_job_eta(int seconds) {
    return '残り約 $seconds 秒';
  }

  @override
  String get tools_stop_job => 'ジョブを停止';

  @override
  String get tools_stop_all_jobs => 'サーバーの全ジョブを停止';

  @override
  String get tools_stop_failed => 'ジョブを停止できませんでした。サーバーのキューを確認して再試行してください。';

  @override
  String get tv_quick_menu => 'クイックメニュー';

  @override
  String get tv_now_playing => '再生中';

  @override
  String get tv_scroll_to_top => '先頭へ戻る';

  @override
  String get tv_press_back_again_to_exit => '終了するにはもう一度「戻る」を押してください';

  @override
  String get tv_quick_menu_hint =>
      '決定長押し: 詳細 · 左長押し: メニュー · 上長押し: 上部バー · 戻る長押し: クイックメニュー';

  @override
  String get tv_watch_fullscreen => 'フルスクリーンで再生';

  @override
  String get tv_player_quick_settings => 'プレーヤー設定';

  @override
  String get tv_image_zoom_toggle => 'ズーム切り替え';

  @override
  String get tv_toggle_slideshow => 'スライドショー切り替え';

  @override
  String get tv_navigation_menu => 'ナビゲーションメニュー';

  @override
  String mini_player_semantics_label(String title) {
    return '再生中: $title。シーンの詳細を開く。';
  }

  @override
  String get settings_server_url_required => 'サーバーの URL を入力してください。';
}
