// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ja';

  static String m0(count) => "非表示の送信者 (${count})";

  static String m1(count) => "${count} 件のクラウドルールを同期済み";

  static String m2(count) => "すべて再生 (${count})";

  static String m3(count) => "${count}再生";

  static String m4(count) => "${count}万再生";

  static String m5(title) => "${title}がありません。Bilibili で作成してください。";

  static String m6(title) => "「${title}」をローカルプレイリストに複製しますか？";

  static String m7(error) => "複製に失敗しました: ${error}";

  static String m8(title) => "「${title}」をこのお気に入りから削除しますか？";

  static String m9(title) => "プレイリスト「${title}」を削除しますか？";

  static String m10(category) => "色の設定 - ${category}";

  static String m11(category) => "スキップ: ${category}";

  static String m12(category) => "投票と修正 - ${category}";

  static String m13(count) => "${count} 件をダウンロードキューに追加しました";

  static String m14(count) => "全 ${count} 件をダウンロードしますか？";

  static String m15(selected, total) => "パート選択 (${selected}/${total})";

  static String m16(count) => "選択をダウンロード (${count})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "collection_replace_ordered": MessageLookupByLibrary.simpleMessage(
      "順番通りにキューを置換",
    ),
    "collection_replaced_ordered": MessageLookupByLibrary.simpleMessage(
      "順番通りにキューを置換しループを有効にしました",
    ),
    "collection_save_local_parts": MessageLookupByLibrary.simpleMessage(
      "ローカルに保存",
    ),
    "collection_saved_locally": MessageLookupByLibrary.simpleMessage(
      "パート集をローカルに保存しました",
    ),
    "collection_update_local_parts": MessageLookupByLibrary.simpleMessage(
      "ローカル更新",
    ),
    "common_add": MessageLookupByLibrary.simpleMessage("追加"),
    "common_ai_subtitle": MessageLookupByLibrary.simpleMessage("AI/字幕"),
    "common_alert": MessageLookupByLibrary.simpleMessage("警告"),
    "common_at_bottom": MessageLookupByLibrary.simpleMessage("これ以上データはありません"),
    "common_audio_quality": MessageLookupByLibrary.simpleMessage("音質"),
    "common_audio_speed": MessageLookupByLibrary.simpleMessage("再生速度"),
    "common_author": MessageLookupByLibrary.simpleMessage("UtopiaXC"),
    "common_cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "common_clean": MessageLookupByLibrary.simpleMessage("クリア"),
    "common_clone": MessageLookupByLibrary.simpleMessage("複製"),
    "common_close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "common_collection": MessageLookupByLibrary.simpleMessage("シリーズ"),
    "common_collection_and_parts": MessageLookupByLibrary.simpleMessage(
      "シリーズ・パート",
    ),
    "common_comment": MessageLookupByLibrary.simpleMessage("コメント"),
    "common_confirm": MessageLookupByLibrary.simpleMessage("確認"),
    "common_confirm_title": MessageLookupByLibrary.simpleMessage("確認"),
    "common_confirm_to": MessageLookupByLibrary.simpleMessage("本当に"),
    "common_confirm_to_end": MessageLookupByLibrary.simpleMessage("しますか？"),
    "common_count_of_songs": MessageLookupByLibrary.simpleMessage("曲"),
    "common_create": MessageLookupByLibrary.simpleMessage("作成"),
    "common_custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "common_danmuku": MessageLookupByLibrary.simpleMessage("弾幕"),
    "common_deselect_all": MessageLookupByLibrary.simpleMessage("選択解除"),
    "common_detail": MessageLookupByLibrary.simpleMessage("詳細"),
    "common_disable": MessageLookupByLibrary.simpleMessage("無効"),
    "common_done": MessageLookupByLibrary.simpleMessage("完了"),
    "common_download": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "common_downloaded": MessageLookupByLibrary.simpleMessage("ダウンロード済み"),
    "common_failed": MessageLookupByLibrary.simpleMessage("失敗"),
    "common_favourite": MessageLookupByLibrary.simpleMessage("お気に入り"),
    "common_favourite_folder": MessageLookupByLibrary.simpleMessage("お気に入り"),
    "common_github": MessageLookupByLibrary.simpleMessage("GitHub"),
    "common_history": MessageLookupByLibrary.simpleMessage("履歴"),
    "common_int": MessageLookupByLibrary.simpleMessage("整数"),
    "common_intro": MessageLookupByLibrary.simpleMessage("概要"),
    "common_limitation": MessageLookupByLibrary.simpleMessage("上限"),
    "common_load_more": MessageLookupByLibrary.simpleMessage("さらに読み込む"),
    "common_loaded_failed": MessageLookupByLibrary.simpleMessage("読み込み失敗"),
    "common_local_song_list": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリスト",
    ),
    "common_lyrics": MessageLookupByLibrary.simpleMessage("歌詞"),
    "common_more": MessageLookupByLibrary.simpleMessage("もっと見る"),
    "common_network_error": MessageLookupByLibrary.simpleMessage("ネットワークエラー"),
    "common_new_title": MessageLookupByLibrary.simpleMessage("新しいタイトル"),
    "common_new_title_input": MessageLookupByLibrary.simpleMessage(
      "タイトルを入力してください",
    ),
    "common_no_comment": MessageLookupByLibrary.simpleMessage("コメントなし"),
    "common_no_data": MessageLookupByLibrary.simpleMessage("データなし"),
    "common_no_lyrics": MessageLookupByLibrary.simpleMessage("歌詞なし"),
    "common_no_title": MessageLookupByLibrary.simpleMessage("タイトルなし"),
    "common_no_uploaded": MessageLookupByLibrary.simpleMessage("投稿なし"),
    "common_none": MessageLookupByLibrary.simpleMessage("なし"),
    "common_open_in_bilibili": MessageLookupByLibrary.simpleMessage(
      "Bilibili で開く",
    ),
    "common_parts": MessageLookupByLibrary.simpleMessage("パート"),
    "common_play": MessageLookupByLibrary.simpleMessage("再生"),
    "common_play_all": MessageLookupByLibrary.simpleMessage("すべて再生"),
    "common_please_input": MessageLookupByLibrary.simpleMessage("入力してください"),
    "common_private": MessageLookupByLibrary.simpleMessage("非公開"),
    "common_public": MessageLookupByLibrary.simpleMessage("公開"),
    "common_recommend": MessageLookupByLibrary.simpleMessage("おすすめ"),
    "common_refresh": MessageLookupByLibrary.simpleMessage("更新"),
    "common_replace": MessageLookupByLibrary.simpleMessage("置換"),
    "common_replace_playlist": MessageLookupByLibrary.simpleMessage(
      "プレイリストを置換",
    ),
    "common_reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "common_retract": MessageLookupByLibrary.simpleMessage("折りたたむ"),
    "common_retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "common_save_in_bilibili_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Bilibili お気に入りに保存"),
    "common_search": MessageLookupByLibrary.simpleMessage("検索"),
    "common_select_all": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "common_subscribe": MessageLookupByLibrary.simpleMessage("フォロー"),
    "common_succeed": MessageLookupByLibrary.simpleMessage("成功"),
    "common_tap_to_login": MessageLookupByLibrary.simpleMessage("タップしてログイン"),
    "common_time": MessageLookupByLibrary.simpleMessage("時間"),
    "common_tips": MessageLookupByLibrary.simpleMessage("ヒント"),
    "common_title": MessageLookupByLibrary.simpleMessage("Utopia Music"),
    "common_under_development": MessageLookupByLibrary.simpleMessage("開発中"),
    "common_unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "common_unsubscribe": MessageLookupByLibrary.simpleMessage("フォロー解除"),
    "common_uploaded": MessageLookupByLibrary.simpleMessage("投稿"),
    "connection_error_code": MessageLookupByLibrary.simpleMessage("エラーコード"),
    "connection_error_detail": MessageLookupByLibrary.simpleMessage("詳細"),
    "connection_error_login_invalid": MessageLookupByLibrary.simpleMessage(
      "ログイン状態が無効です",
    ),
    "connection_error_login_invalid_description":
        MessageLookupByLibrary.simpleMessage(
          "ログインの有効期限が切れたか、制限されている可能性があります。再ログインをおすすめします。",
        ),
    "connection_error_message": MessageLookupByLibrary.simpleMessage("メッセージ"),
    "connection_error_update_no_github_connection":
        MessageLookupByLibrary.simpleMessage(
          "GitHub に接続できません。ネットワーク接続をご確認ください。",
        ),
    "connection_error_update_no_release": MessageLookupByLibrary.simpleMessage(
      "リリースが見つかりません",
    ),
    "danmaku_add_keyword_hint": MessageLookupByLibrary.simpleMessage(
      "NGワードを追加",
    ),
    "danmaku_block_bottom": MessageLookupByLibrary.simpleMessage("下部非表示"),
    "danmaku_block_color": MessageLookupByLibrary.simpleMessage("カラー非表示"),
    "danmaku_block_scroll": MessageLookupByLibrary.simpleMessage("スクロール非表示"),
    "danmaku_block_sender": MessageLookupByLibrary.simpleMessage("送信者を非表示"),
    "danmaku_block_text": MessageLookupByLibrary.simpleMessage("このテキストを非表示"),
    "danmaku_block_top": MessageLookupByLibrary.simpleMessage("上部非表示"),
    "danmaku_blocked_senders_count": m0,
    "danmaku_filter_settings": MessageLookupByLibrary.simpleMessage("フィルター設定"),
    "danmaku_filter_title": MessageLookupByLibrary.simpleMessage("弾幕フィルターと同期"),
    "danmaku_list_title": MessageLookupByLibrary.simpleMessage("弾幕リスト"),
    "danmaku_local_keywords": MessageLookupByLibrary.simpleMessage("ローカルNGワード"),
    "danmaku_merge_duplicates": MessageLookupByLibrary.simpleMessage("重複を結合"),
    "danmaku_merge_on_screen": MessageLookupByLibrary.simpleMessage(
      "画面内の重複弾幕を統合",
    ),
    "danmaku_merge_on_screen_desc": MessageLookupByLibrary.simpleMessage(
      "同じ内容の弾幕をまとめる",
    ),
    "danmaku_no_match": MessageLookupByLibrary.simpleMessage("一致する弾幕がありません"),
    "danmaku_none": MessageLookupByLibrary.simpleMessage("弾幕がありません"),
    "danmaku_search_hint": MessageLookupByLibrary.simpleMessage("弾幕を検索..."),
    "danmaku_sync_cloud": MessageLookupByLibrary.simpleMessage(
      "BilibiliクラウドNGを同期",
    ),
    "danmaku_sync_cloud_count": m1,
    "danmaku_sync_cloud_desc": MessageLookupByLibrary.simpleMessage(
      "アカウントのNGワード等を同期",
    ),
    "danmaku_sync_cloud_done": MessageLookupByLibrary.simpleMessage(
      "クラウドルールを同期しました",
    ),
    "danmaku_sync_cloud_login_required": MessageLookupByLibrary.simpleMessage(
      "同期失敗：先にログインしてください",
    ),
    "danmaku_sync_cloud_now": MessageLookupByLibrary.simpleMessage("今すぐ同期"),
    "desktop_always_on_top": MessageLookupByLibrary.simpleMessage("常に最前面に表示"),
    "desktop_always_on_top_desc": MessageLookupByLibrary.simpleMessage(
      "ウィンドウを常に手前に表示",
    ),
    "desktop_close_action": MessageLookupByLibrary.simpleMessage("閉じるボタンの動作"),
    "desktop_close_action_ask": MessageLookupByLibrary.simpleMessage("毎回確認"),
    "desktop_close_action_desc": MessageLookupByLibrary.simpleMessage(
      "ウィンドウを閉じる時の動作",
    ),
    "desktop_close_action_exit": MessageLookupByLibrary.simpleMessage("終了"),
    "desktop_close_action_tray": MessageLookupByLibrary.simpleMessage(
      "トレイに最小化",
    ),
    "desktop_context_add_queue": MessageLookupByLibrary.simpleMessage(
      "再生キューに追加",
    ),
    "desktop_context_copied": MessageLookupByLibrary.simpleMessage(
      "リンクをクリップボードにコピーしました",
    ),
    "desktop_context_copy_link": MessageLookupByLibrary.simpleMessage(
      "Bilibili リンクをコピー",
    ),
    "desktop_context_play_next": MessageLookupByLibrary.simpleMessage("次に再生"),
    "desktop_context_play_now": MessageLookupByLibrary.simpleMessage("今すぐ再生"),
    "desktop_context_remove_from_queue": MessageLookupByLibrary.simpleMessage(
      "キューから削除",
    ),
    "desktop_context_view_detail": MessageLookupByLibrary.simpleMessage(
      "動画の詳細を表示",
    ),
    "desktop_lyrics_color": MessageLookupByLibrary.simpleMessage(
      "デスクトップ歌詞の文字色",
    ),
    "desktop_lyrics_enable": MessageLookupByLibrary.simpleMessage(
      "デスクトップ歌詞を有効化",
    ),
    "desktop_lyrics_enable_desc": MessageLookupByLibrary.simpleMessage(
      "デスクトップに透明歌詞オーバーレイを表示",
    ),
    "desktop_lyrics_font_size": MessageLookupByLibrary.simpleMessage(
      "デスクトップ歌詞の文字サイズ",
    ),
    "desktop_lyrics_lock": MessageLookupByLibrary.simpleMessage(
      "デスクトップ歌詞をロック（クリックスルー）",
    ),
    "desktop_lyrics_lock_desc": MessageLookupByLibrary.simpleMessage(
      "ロック中はクリック透過（トレイ等で解除）",
    ),
    "desktop_lyrics_opacity": MessageLookupByLibrary.simpleMessage(
      "デスクトップ歌詞の不透明度",
    ),
    "desktop_lyrics_section": MessageLookupByLibrary.simpleMessage("デスクトップ歌詞"),
    "desktop_minimize_to_tray": MessageLookupByLibrary.simpleMessage(
      "閉じる時にタスクトレイに最小化",
    ),
    "desktop_minimize_to_tray_desc": MessageLookupByLibrary.simpleMessage(
      "閉じるとトレイに最小化して再生を継続",
    ),
    "desktop_nav_position": MessageLookupByLibrary.simpleMessage("ナビゲーションの位置"),
    "desktop_nav_position_desc": MessageLookupByLibrary.simpleMessage(
      "上部またはサイドナビを切り替え",
    ),
    "desktop_nav_position_side": MessageLookupByLibrary.simpleMessage("サイド"),
    "desktop_nav_position_top": MessageLookupByLibrary.simpleMessage("上部"),
    "desktop_player_lyrics": MessageLookupByLibrary.simpleMessage("歌詞"),
    "desktop_player_speed": MessageLookupByLibrary.simpleMessage("再生速度"),
    "desktop_sidebar_channels_section": MessageLookupByLibrary.simpleMessage(
      "チャンネル",
    ),
    "desktop_sidebar_downloads": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "desktop_sidebar_music_section": MessageLookupByLibrary.simpleMessage("音楽"),
    "desktop_sidebar_my_music": MessageLookupByLibrary.simpleMessage(
      "マイミュージック",
    ),
    "desktop_sidebar_playlists": MessageLookupByLibrary.simpleMessage("プレイリスト"),
    "desktop_top_back": MessageLookupByLibrary.simpleMessage("戻る"),
    "desktop_tray_quit": MessageLookupByLibrary.simpleMessage(
      "Utopia Music を終了",
    ),
    "desktop_tray_show_hide": MessageLookupByLibrary.simpleMessage(
      "ウィンドウを表示 / 非表示",
    ),
    "desktop_ui_scale": MessageLookupByLibrary.simpleMessage("UI スケール"),
    "desktop_ui_scale_desc": MessageLookupByLibrary.simpleMessage(
      "UIと文字の拡大縮小（80%–150%）",
    ),
    "desktop_ui_scale_reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "desktop_volume": MessageLookupByLibrary.simpleMessage("音量"),
    "dialog_source_invalid": MessageLookupByLibrary.simpleMessage("無効な音源"),
    "dialog_source_invalid_description": MessageLookupByLibrary.simpleMessage(
      "再生できないリソースです。自動でスキップして削除しますか？",
    ),
    "discover_badge_music_pick": MessageLookupByLibrary.simpleMessage("厳選"),
    "discover_featured": MessageLookupByLibrary.simpleMessage("注目"),
    "discover_featured_podcasts": MessageLookupByLibrary.simpleMessage(
      "注目ポッドキャスト",
    ),
    "discover_new_tab_debut": MessageLookupByLibrary.simpleMessage("新曲リリース"),
    "discover_new_tab_kichiku_zone": MessageLookupByLibrary.simpleMessage(
      "音MADエリア",
    ),
    "discover_new_tab_music_zone": MessageLookupByLibrary.simpleMessage(
      "音楽エリア",
    ),
    "discover_play_all_count": m2,
    "discover_podcast_acg": MessageLookupByLibrary.simpleMessage("ACGトーク"),
    "discover_podcast_audiobooks": MessageLookupByLibrary.simpleMessage(
      "オーディオブック",
    ),
    "discover_podcast_radio": MessageLookupByLibrary.simpleMessage("ラジオ"),
    "discover_podcast_storytelling": MessageLookupByLibrary.simpleMessage(
      "講談・落語",
    ),
    "discover_podcast_tech_culture": MessageLookupByLibrary.simpleMessage(
      "テック・カルチャー",
    ),
    "discover_refresh_last_read": MessageLookupByLibrary.simpleMessage(
      "ここまで閲覧・タップで更新",
    ),
    "discover_section_bili_feed_subtitle": MessageLookupByLibrary.simpleMessage(
      "パーソナライズ",
    ),
    "discover_section_bili_feed_title": MessageLookupByLibrary.simpleMessage(
      "おすすめ",
    ),
    "discover_section_hot_subtitle": MessageLookupByLibrary.simpleMessage(
      "Bilibili人気音楽",
    ),
    "discover_section_hot_title": MessageLookupByLibrary.simpleMessage("ヒット曲"),
    "discover_section_new_zone": MessageLookupByLibrary.simpleMessage(
      "新曲＆音楽エリア",
    ),
    "discover_section_podcasts_subtitle": MessageLookupByLibrary.simpleMessage(
      "トーク・ラジオ",
    ),
    "discover_section_roam_subtitle": MessageLookupByLibrary.simpleMessage(
      "新曲と音楽エリア",
    ),
    "discover_section_roam_title": MessageLookupByLibrary.simpleMessage(
      "ミュージック探索",
    ),
    "discover_tab_channels": MessageLookupByLibrary.simpleMessage("チャンネル"),
    "discover_tab_for_you": MessageLookupByLibrary.simpleMessage("おすすめ"),
    "discover_tab_hot": MessageLookupByLibrary.simpleMessage("人気"),
    "discover_tab_new": MessageLookupByLibrary.simpleMessage("新曲"),
    "discover_tab_podcasts": MessageLookupByLibrary.simpleMessage("ポッドキャスト"),
    "discover_views_count": m3,
    "discover_views_ten_thousand": m4,
    "item_options_add_to_play_list": MessageLookupByLibrary.simpleMessage(
      "プレイリストに追加",
    ),
    "live_badge_followed": MessageLookupByLibrary.simpleMessage("フォロー中"),
    "live_badge_live": MessageLookupByLibrary.simpleMessage("配信中"),
    "live_enter_room": MessageLookupByLibrary.simpleMessage("ライブ配信に入る"),
    "live_followed_empty": MessageLookupByLibrary.simpleMessage(
      "現在配信中のフォロー済み配信者はいません",
    ),
    "live_followed_section": MessageLookupByLibrary.simpleMessage("フォロー中のライブ"),
    "live_recommend_section": MessageLookupByLibrary.simpleMessage("おすすめのライブ"),
    "live_search_hint": MessageLookupByLibrary.simpleMessage("配信ルームを検索"),
    "live_stop_listening": MessageLookupByLibrary.simpleMessage("視聴を停止"),
    "live_stream_load_failed": MessageLookupByLibrary.simpleMessage(
      "ライブ音声ストリームの読み込みに失敗しました",
    ),
    "number_hundred_million": MessageLookupByLibrary.simpleMessage("億"),
    "number_million": MessageLookupByLibrary.simpleMessage("百万"),
    "number_ten_million": MessageLookupByLibrary.simpleMessage("千万"),
    "number_ten_thousand": MessageLookupByLibrary.simpleMessage("万"),
    "number_thousand": MessageLookupByLibrary.simpleMessage("千"),
    "pages_discover_category_feed": MessageLookupByLibrary.simpleMessage(
      "フォロー中",
    ),
    "pages_discover_category_history": MessageLookupByLibrary.simpleMessage(
      "履歴",
    ),
    "pages_discover_category_kichiku_rank":
        MessageLookupByLibrary.simpleMessage("鬼畜ランキング"),
    "pages_discover_category_live": MessageLookupByLibrary.simpleMessage("ライブ"),
    "pages_discover_category_music_rank": MessageLookupByLibrary.simpleMessage(
      "音楽ランキング",
    ),
    "pages_discover_category_rank": MessageLookupByLibrary.simpleMessage(
      "総合ランキング",
    ),
    "pages_discover_category_recommend": MessageLookupByLibrary.simpleMessage(
      "おすすめ",
    ),
    "pages_discover_category_subscribe": MessageLookupByLibrary.simpleMessage(
      "フォローリスト",
    ),
    "pages_discover_error_network": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーまたは API 制限です。再試行してください。",
    ),
    "pages_discover_error_rank_risk": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーまたは API 制限です。再試行してください。\nランキングは制限が厳しいため、未ログインの場合はログインしてお試しください。",
    ),
    "pages_discover_feed_not_logged_in": MessageLookupByLibrary.simpleMessage(
      "未ログインのためフォロー中の投稿を表示できません。",
    ),
    "pages_discover_history_not_logged_in":
        MessageLookupByLibrary.simpleMessage("未ログインのため履歴を表示できません。"),
    "pages_discover_live_developing": MessageLookupByLibrary.simpleMessage(
      "ライブ機能は現在開発中です",
    ),
    "pages_discover_refresh_toast": MessageLookupByLibrary.simpleMessage(
      "もう一度タップして更新",
    ),
    "pages_discover_refresh_too_frequent": MessageLookupByLibrary.simpleMessage(
      "もう一度タップして更新",
    ),
    "pages_discover_subscribe_not_logged_in":
        MessageLookupByLibrary.simpleMessage("未ログインのためフォローリストを表示できません。"),
    "pages_discover_tag_feed": MessageLookupByLibrary.simpleMessage("フォロー中"),
    "pages_discover_tag_live": MessageLookupByLibrary.simpleMessage("ライブ"),
    "pages_discover_tag_ranking": MessageLookupByLibrary.simpleMessage("ランキング"),
    "pages_discover_tag_ranking_category_kichiku":
        MessageLookupByLibrary.simpleMessage("鬼畜ランキング"),
    "pages_discover_tag_ranking_category_music":
        MessageLookupByLibrary.simpleMessage("音楽ランキング"),
    "pages_libiray_create_local_song_list":
        MessageLookupByLibrary.simpleMessage("ローカルプレイリストを作成"),
    "pages_libiray_create_online_bilibili_folder":
        MessageLookupByLibrary.simpleMessage("Bilibili お気に入りを作成"),
    "pages_library_category_collections": MessageLookupByLibrary.simpleMessage(
      "シリーズ",
    ),
    "pages_library_category_create_local": MessageLookupByLibrary.simpleMessage(
      "新規プレイリスト",
    ),
    "pages_library_category_empty_local": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリストがありません",
    ),
    "pages_library_category_empty_online": m5,
    "pages_library_category_empty_parts": MessageLookupByLibrary.simpleMessage(
      "ローカルのパートリストはまだありません。複数パート動画の再生中にプレーヤーから保存できます。",
    ),
    "pages_library_category_favorites": MessageLookupByLibrary.simpleMessage(
      "お気に入り",
    ),
    "pages_library_category_go_bilibili": MessageLookupByLibrary.simpleMessage(
      "Bilibili へ移動",
    ),
    "pages_library_category_local": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリスト",
    ),
    "pages_library_category_login": MessageLookupByLibrary.simpleMessage(
      "ログイン",
    ),
    "pages_library_category_not_logged_in":
        MessageLookupByLibrary.simpleMessage("未ログインです。表示するにはログインしてください。"),
    "pages_library_download_action_add_to_playlist":
        MessageLookupByLibrary.simpleMessage("再生キューに追加"),
    "pages_library_download_action_add_to_sheet":
        MessageLookupByLibrary.simpleMessage("プレイリストに追加"),
    "pages_library_download_action_cancel":
        MessageLookupByLibrary.simpleMessage("ダウンロードをキャンセル"),
    "pages_library_download_action_delete":
        MessageLookupByLibrary.simpleMessage("削除"),
    "pages_library_download_action_detail":
        MessageLookupByLibrary.simpleMessage("詳細を表示"),
    "pages_library_download_delete_all": MessageLookupByLibrary.simpleMessage(
      "すべて削除",
    ),
    "pages_library_download_delete_all_confirm":
        MessageLookupByLibrary.simpleMessage("すべてのダウンロードタスクとファイルを削除しますか？"),
    "pages_library_download_empty": MessageLookupByLibrary.simpleMessage(
      "ダウンロードはありません",
    ),
    "pages_library_download_manager": MessageLookupByLibrary.simpleMessage(
      "ダウンロード管理",
    ),
    "pages_library_download_pause_all": MessageLookupByLibrary.simpleMessage(
      "すべて一時停止",
    ),
    "pages_library_download_pause_all_confirm":
        MessageLookupByLibrary.simpleMessage("進行中のすべてのダウンロードを一時停止しますか？"),
    "pages_library_download_resume_all": MessageLookupByLibrary.simpleMessage(
      "すべて再開",
    ),
    "pages_library_download_resume_all_confirm":
        MessageLookupByLibrary.simpleMessage("すべてのダウンロードを再開しますか？"),
    "pages_library_download_status_completed":
        MessageLookupByLibrary.simpleMessage("ダウンロード済み"),
    "pages_library_download_status_downloading":
        MessageLookupByLibrary.simpleMessage("ダウンロード中"),
    "pages_library_download_status_failed":
        MessageLookupByLibrary.simpleMessage("失敗"),
    "pages_library_download_status_queued":
        MessageLookupByLibrary.simpleMessage("待機中"),
    "pages_library_online_clone": MessageLookupByLibrary.simpleMessage(
      "プレイリストを複製",
    ),
    "pages_library_online_clone_confirm": m6,
    "pages_library_online_clone_failed": m7,
    "pages_library_online_clone_success": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリストに複製しました",
    ),
    "pages_library_online_delete_failed": MessageLookupByLibrary.simpleMessage(
      "削除に失敗しました",
    ),
    "pages_library_online_delete_fav": MessageLookupByLibrary.simpleMessage(
      "お気に入りを削除",
    ),
    "pages_library_online_delete_fav_confirm":
        MessageLookupByLibrary.simpleMessage(
          "このお気に入りフォルダを削除しますか？この操作は元に戻せません。",
        ),
    "pages_library_online_delete_success": MessageLookupByLibrary.simpleMessage(
      "削除しました",
    ),
    "pages_library_online_edit_failed": MessageLookupByLibrary.simpleMessage(
      "更新に失敗しました",
    ),
    "pages_library_online_edit_fav": MessageLookupByLibrary.simpleMessage(
      "お気に入りを編集",
    ),
    "pages_library_online_edit_intro": MessageLookupByLibrary.simpleMessage(
      "概要",
    ),
    "pages_library_online_edit_public": MessageLookupByLibrary.simpleMessage(
      "公開お気に入り",
    ),
    "pages_library_online_edit_save": MessageLookupByLibrary.simpleMessage(
      "保存",
    ),
    "pages_library_online_edit_success": MessageLookupByLibrary.simpleMessage(
      "更新しました",
    ),
    "pages_library_online_edit_title": MessageLookupByLibrary.simpleMessage(
      "タイトル",
    ),
    "pages_library_online_remove_failed": MessageLookupByLibrary.simpleMessage(
      "削除に失敗しました",
    ),
    "pages_library_online_remove_success": MessageLookupByLibrary.simpleMessage(
      "削除しました",
    ),
    "pages_library_online_remove_video": MessageLookupByLibrary.simpleMessage(
      "動画を削除",
    ),
    "pages_library_online_remove_video_confirm": m8,
    "pages_library_playlist_create": MessageLookupByLibrary.simpleMessage(
      "プレイリストを作成",
    ),
    "pages_library_playlist_delete_confirm": m9,
    "pages_library_playlist_desc": MessageLookupByLibrary.simpleMessage(
      "説明（任意）",
    ),
    "pages_library_playlist_download_confirm":
        MessageLookupByLibrary.simpleMessage("このプレイリストをダウンロードしますか？"),
    "pages_library_playlist_download_started":
        MessageLookupByLibrary.simpleMessage("すべてダウンロードキューに追加しました"),
    "pages_library_playlist_edit": MessageLookupByLibrary.simpleMessage(
      "プレイリストを編集",
    ),
    "pages_library_playlist_empty": MessageLookupByLibrary.simpleMessage(
      "曲がありません",
    ),
    "pages_library_playlist_menu_remove": MessageLookupByLibrary.simpleMessage(
      "プレイリストから削除",
    ),
    "pages_library_playlist_menu_rename": MessageLookupByLibrary.simpleMessage(
      "名前を変更",
    ),
    "pages_library_playlist_menu_reset_title":
        MessageLookupByLibrary.simpleMessage("元のタイトルに戻す"),
    "pages_library_playlist_name": MessageLookupByLibrary.simpleMessage(
      "プレイリスト名",
    ),
    "pages_library_playlist_play_replace_confirm":
        MessageLookupByLibrary.simpleMessage("現在のプレイリストは空ではありません。置き換えますか？"),
    "pages_library_playlist_rename_dialog_label":
        MessageLookupByLibrary.simpleMessage("タイトル"),
    "pages_library_playlist_rename_dialog_title":
        MessageLookupByLibrary.simpleMessage("名前を変更"),
    "pages_lock_screen_locked": MessageLookupByLibrary.simpleMessage(
      "アプリはロックされています",
    ),
    "pages_lock_screen_unlock": MessageLookupByLibrary.simpleMessage("ロック解除"),
    "pages_search_hint_search_input": MessageLookupByLibrary.simpleMessage(
      "検索...",
    ),
    "pages_search_no_result": MessageLookupByLibrary.simpleMessage(
      "結果が見つかりませんでした。ネットワークの問題または API 制限の可能性があります。再試行してください。\n未ログインの場合は、ログインしてからお試しください。",
    ),
    "pages_search_tag_collection": MessageLookupByLibrary.simpleMessage("シリーズ"),
    "pages_search_tag_live": MessageLookupByLibrary.simpleMessage("ライブ"),
    "pages_search_tag_user": MessageLookupByLibrary.simpleMessage("ユーザー"),
    "pages_search_tag_video": MessageLookupByLibrary.simpleMessage("動画"),
    "pages_search_tag_video_hint": MessageLookupByLibrary.simpleMessage(
      "キーワードを入力して検索",
    ),
    "pages_settings_about_agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "pages_settings_about_check_update": MessageLookupByLibrary.simpleMessage(
      "アップデートを確認",
    ),
    "pages_settings_about_developer": MessageLookupByLibrary.simpleMessage(
      "開発者",
    ),
    "pages_settings_about_disagree_and_exit":
        MessageLookupByLibrary.simpleMessage("同意せず終了"),
    "pages_settings_about_eurl": MessageLookupByLibrary.simpleMessage("EULA"),
    "pages_settings_about_github": MessageLookupByLibrary.simpleMessage(
      "GitHub",
    ),
    "pages_settings_about_open_source_license":
        MessageLookupByLibrary.simpleMessage("オープンソースライセンス"),
    "pages_settings_about_qa": MessageLookupByLibrary.simpleMessage("Q&A"),
    "pages_settings_appearance_always_turn_on":
        MessageLookupByLibrary.simpleMessage("画面を常時点灯"),
    "pages_settings_appearance_always_turn_on_description":
        MessageLookupByLibrary.simpleMessage("再生中は画面をオフにしません"),
    "pages_settings_appearance_dark_mode": MessageLookupByLibrary.simpleMessage(
      "ダークモード",
    ),
    "pages_settings_appearance_dark_mode_dark":
        MessageLookupByLibrary.simpleMessage("常にダーク"),
    "pages_settings_appearance_dark_mode_light":
        MessageLookupByLibrary.simpleMessage("常にライト"),
    "pages_settings_appearance_dark_mode_system":
        MessageLookupByLibrary.simpleMessage("システムに合わせる"),
    "pages_settings_appearance_experimental":
        MessageLookupByLibrary.simpleMessage("実験的機能"),
    "pages_settings_appearance_global": MessageLookupByLibrary.simpleMessage(
      "全般",
    ),
    "pages_settings_appearance_legacy_ui": MessageLookupByLibrary.simpleMessage(
      "旧版 UI",
    ),
    "pages_settings_appearance_legacy_ui_desc":
        MessageLookupByLibrary.simpleMessage("1.0.0以前の旧UIを使用"),
    "pages_settings_appearance_liquid_glass":
        MessageLookupByLibrary.simpleMessage("リキッドグラス"),
    "pages_settings_appearance_liquid_glass_desc":
        MessageLookupByLibrary.simpleMessage("iOS 26 Liquid GlassデザインでUIを再構築"),
    "pages_settings_appearance_liquid_glass_low_power":
        MessageLookupByLibrary.simpleMessage("低消費電力モード"),
    "pages_settings_appearance_liquid_glass_low_power_desc":
        MessageLookupByLibrary.simpleMessage("ガラス効果を抑えて描画負荷を軽減します"),
    "pages_settings_appearance_liquid_glass_quality":
        MessageLookupByLibrary.simpleMessage("Liquid Glass 品質"),
    "pages_settings_appearance_liquid_glass_quality_balanced":
        MessageLookupByLibrary.simpleMessage("バランス（標準）"),
    "pages_settings_appearance_liquid_glass_quality_desc":
        MessageLookupByLibrary.simpleMessage("すりガラスの視認性・屈折効果・省電力性を調整します"),
    "pages_settings_appearance_liquid_glass_quality_high":
        MessageLookupByLibrary.simpleMessage("高画質"),
    "pages_settings_appearance_liquid_glass_quality_low":
        MessageLookupByLibrary.simpleMessage("省電力"),
    "pages_settings_appearance_monet_active":
        MessageLookupByLibrary.simpleMessage("システムの壁紙カラーを使用中"),
    "pages_settings_appearance_monet_color":
        MessageLookupByLibrary.simpleMessage("ダイナミックカラー"),
    "pages_settings_appearance_monet_color_desc":
        MessageLookupByLibrary.simpleMessage("システムの壁紙に合わせてテーマ配色を生成します"),
    "pages_settings_appearance_monet_disabled_by_glass":
        MessageLookupByLibrary.simpleMessage("リキッドグラス有効時は無効になります"),
    "pages_settings_appearance_music_player_mode":
        MessageLookupByLibrary.simpleMessage("音楽プレーヤー風レイアウト"),
    "pages_settings_appearance_music_player_mode_desc":
        MessageLookupByLibrary.simpleMessage(
          "Bilibili チャンネルを保ちつつ、発見ページを音楽・ポッドキャストプレーヤー風のレイアウトに切り替えます",
        ),
    "pages_settings_appearance_pages": MessageLookupByLibrary.simpleMessage(
      "ページ",
    ),
    "pages_settings_appearance_pickup_color":
        MessageLookupByLibrary.simpleMessage("色を選択"),
    "pages_settings_appearance_player": MessageLookupByLibrary.simpleMessage(
      "プレーヤー",
    ),
    "pages_settings_appearance_player_background":
        MessageLookupByLibrary.simpleMessage("プレーヤー背景"),
    "pages_settings_appearance_player_background_blur":
        MessageLookupByLibrary.simpleMessage("ぼかし"),
    "pages_settings_appearance_player_background_description":
        MessageLookupByLibrary.simpleMessage("再生画面の背景スタイルを選択します"),
    "pages_settings_appearance_player_background_gaussian_blur":
        MessageLookupByLibrary.simpleMessage("ガウスぼかし"),
    "pages_settings_appearance_player_background_gradient":
        MessageLookupByLibrary.simpleMessage("グラデーション"),
    "pages_settings_appearance_player_background_none":
        MessageLookupByLibrary.simpleMessage("なし"),
    "pages_settings_appearance_startup_page":
        MessageLookupByLibrary.simpleMessage("起動ページ"),
    "pages_settings_appearance_startup_page_discover":
        MessageLookupByLibrary.simpleMessage("発見"),
    "pages_settings_appearance_startup_page_discover_order":
        MessageLookupByLibrary.simpleMessage("発見ページの並び順"),
    "pages_settings_appearance_startup_page_discover_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("このウィジェットを発見から非表示にしますか？"),
    "pages_settings_appearance_startup_page_discover_order_show_ask":
        MessageLookupByLibrary.simpleMessage("このウィジェットを発見に表示しますか？"),
    "pages_settings_appearance_startup_page_library":
        MessageLookupByLibrary.simpleMessage("ライブラリ"),
    "pages_settings_appearance_startup_page_library_order":
        MessageLookupByLibrary.simpleMessage("ライブラリページの並び順"),
    "pages_settings_appearance_startup_page_library_order_collection":
        MessageLookupByLibrary.simpleMessage("シリーズ"),
    "pages_settings_appearance_startup_page_library_order_folder":
        MessageLookupByLibrary.simpleMessage("お気に入り"),
    "pages_settings_appearance_startup_page_library_order_hide":
        MessageLookupByLibrary.simpleMessage("ウィジェットを非表示"),
    "pages_settings_appearance_startup_page_library_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("このウィジェットをライブラリから非表示にしますか？"),
    "pages_settings_appearance_startup_page_library_order_show":
        MessageLookupByLibrary.simpleMessage("ウィジェットを表示"),
    "pages_settings_appearance_startup_page_library_order_show_ask":
        MessageLookupByLibrary.simpleMessage("このウィジェットをライブラリに表示しますか？"),
    "pages_settings_appearance_startup_page_library_order_songlist":
        MessageLookupByLibrary.simpleMessage("ローカルプレイリスト"),
    "pages_settings_appearance_theme_color":
        MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "pages_settings_appearance_track_list_style":
        MessageLookupByLibrary.simpleMessage("トラックリストのスタイル"),
    "pages_settings_appearance_track_list_style_card":
        MessageLookupByLibrary.simpleMessage("カードリスト"),
    "pages_settings_appearance_track_list_style_grid":
        MessageLookupByLibrary.simpleMessage("カードグリッド"),
    "pages_settings_appearance_track_list_style_seamless":
        MessageLookupByLibrary.simpleMessage("シームレスリスト"),
    "pages_settings_tag_about": MessageLookupByLibrary.simpleMessage(
      "このアプリについて",
    ),
    "pages_settings_tag_appearance": MessageLookupByLibrary.simpleMessage("外観"),
    "pages_settings_tag_download": MessageLookupByLibrary.simpleMessage(
      "ダウンロード",
    ),
    "pages_settings_tag_download_cache_clear_cache":
        MessageLookupByLibrary.simpleMessage("音楽キャッシュをクリア"),
    "pages_settings_tag_download_cache_clear_cache_cleared":
        MessageLookupByLibrary.simpleMessage("キャッシュをクリアしました"),
    "pages_settings_tag_download_cache_clear_cache_description":
        MessageLookupByLibrary.simpleMessage("キャッシュ曲と統計を削除しますか？"),
    "pages_settings_tag_download_cache_used":
        MessageLookupByLibrary.simpleMessage("使用中"),
    "pages_settings_tag_download_clear": MessageLookupByLibrary.simpleMessage(
      "すべてのダウンロードを削除",
    ),
    "pages_settings_tag_download_default_quality":
        MessageLookupByLibrary.simpleMessage("デフォルトのダウンロード音質"),
    "pages_settings_tag_download_download_clear_downloaded":
        MessageLookupByLibrary.simpleMessage("すべてのダウンロードを削除"),
    "pages_settings_tag_download_download_clear_downloaded_cleared":
        MessageLookupByLibrary.simpleMessage("ダウンロードを削除しました"),
    "pages_settings_tag_download_download_clear_downloaded_description":
        MessageLookupByLibrary.simpleMessage("ダウンロード済みの曲をすべて削除しますか？"),
    "pages_settings_tag_download_other_cache_cannot_less_than_10":
        MessageLookupByLibrary.simpleMessage("キャッシュ上限は 10MB 未満にできません"),
    "pages_settings_tag_download_other_cache_clean_cleaned":
        MessageLookupByLibrary.simpleMessage("クリアしました"),
    "pages_settings_tag_download_other_cache_clean_description_dialog":
        MessageLookupByLibrary.simpleMessage("画像とページのキャッシュを削除しますか？"),
    "pages_settings_tag_download_other_cache_clean_dialog":
        MessageLookupByLibrary.simpleMessage("その他のキャッシュをクリア"),
    "pages_settings_tag_download_other_limitation_description":
        MessageLookupByLibrary.simpleMessage("画像・状態・データベースのキャッシュ"),
    "pages_settings_tag_download_other_limitation_title":
        MessageLookupByLibrary.simpleMessage("その他のキャッシュ上限"),
    "pages_settings_tag_download_other_set_limitation_dialog_title":
        MessageLookupByLibrary.simpleMessage("その他のキャッシュ上限を設定"),
    "pages_settings_tag_download_other_set_limitation_min":
        MessageLookupByLibrary.simpleMessage("最小値"),
    "pages_settings_tag_download_other_title":
        MessageLookupByLibrary.simpleMessage("その他のキャッシュ"),
    "pages_settings_tag_download_performance":
        MessageLookupByLibrary.simpleMessage("パフォーマンスとダウンロード"),
    "pages_settings_tag_download_performance_cache":
        MessageLookupByLibrary.simpleMessage("キャッシュ"),
    "pages_settings_tag_download_performance_cache_limit":
        MessageLookupByLibrary.simpleMessage("キャッシュ上限"),
    "pages_settings_tag_download_performance_cache_limit_description":
        MessageLookupByLibrary.simpleMessage("キャッシュによりデータ通信量を節約できます"),
    "pages_settings_tag_general": MessageLookupByLibrary.simpleMessage("一般"),
    "pages_settings_tag_general_development":
        MessageLookupByLibrary.simpleMessage("開発者オプション"),
    "pages_settings_tag_general_development_debug":
        MessageLookupByLibrary.simpleMessage("デバッグモード"),
    "pages_settings_tag_general_development_enable_alert":
        MessageLookupByLibrary.simpleMessage(
          "デバッグモードを有効にするとログがコンソールに出力され、機密情報が含まれる可能性があります。テストやバグ報告のためのログ出力時のみ有効にしてください。",
        ),
    "pages_settings_tag_general_development_enabled_toast":
        MessageLookupByLibrary.simpleMessage(
          "デバッグモードを有効にしました。コンソール出力を反映するには再起動をおすすめします。",
        ),
    "pages_settings_tag_general_development_log_export":
        MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "pages_settings_tag_general_development_log_level":
        MessageLookupByLibrary.simpleMessage("ログレベル"),
    "pages_settings_tag_general_development_log_level_debug":
        MessageLookupByLibrary.simpleMessage("デバッグ"),
    "pages_settings_tag_general_development_log_level_error":
        MessageLookupByLibrary.simpleMessage("エラー"),
    "pages_settings_tag_general_development_log_level_info":
        MessageLookupByLibrary.simpleMessage("情報"),
    "pages_settings_tag_general_development_log_level_verbose":
        MessageLookupByLibrary.simpleMessage("詳細"),
    "pages_settings_tag_general_development_log_level_warning":
        MessageLookupByLibrary.simpleMessage("警告"),
    "pages_settings_tag_general_global": MessageLookupByLibrary.simpleMessage(
      "全般",
    ),
    "pages_settings_tag_general_global_language":
        MessageLookupByLibrary.simpleMessage("言語"),
    "pages_settings_tag_general_global_language_system":
        MessageLookupByLibrary.simpleMessage("システムに合わせる"),
    "pages_settings_tag_general_initial": MessageLookupByLibrary.simpleMessage(
      "初期化",
    ),
    "pages_settings_tag_general_initial_reset_app":
        MessageLookupByLibrary.simpleMessage("アプリをリセット"),
    "pages_settings_tag_general_initial_reset_app_alert_message":
        MessageLookupByLibrary.simpleMessage("全データと設定を消去して再起動しますか？"),
    "pages_settings_tag_general_initial_reset_settings":
        MessageLookupByLibrary.simpleMessage("設定をリセット"),
    "pages_settings_tag_general_initial_reset_settings_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "設定を初期状態にリセットしますか？\n（ログイン状態やローカルプレイリストは削除されません）",
        ),
    "pages_settings_tag_general_update": MessageLookupByLibrary.simpleMessage(
      "アップデート",
    ),
    "pages_settings_tag_general_update_auto_check":
        MessageLookupByLibrary.simpleMessage("自動でアップデートを確認"),
    "pages_settings_tag_general_update_check_beta":
        MessageLookupByLibrary.simpleMessage("ベータ版の更新を確認"),
    "pages_settings_tag_network": MessageLookupByLibrary.simpleMessage(
      "ネットワーク",
    ),
    "pages_settings_tag_network_interface_request":
        MessageLookupByLibrary.simpleMessage("API リクエスト"),
    "pages_settings_tag_network_interface_request_retry":
        MessageLookupByLibrary.simpleMessage("リトライ回数"),
    "pages_settings_tag_network_interface_request_retry_description":
        MessageLookupByLibrary.simpleMessage("ネットワークエラーや解析失敗時の再試行回数"),
    "pages_settings_tag_network_play_history":
        MessageLookupByLibrary.simpleMessage("履歴"),
    "pages_settings_tag_network_play_history_location":
        MessageLookupByLibrary.simpleMessage("オンライン再生履歴を取得"),
    "pages_settings_tag_network_play_history_location_description":
        MessageLookupByLibrary.simpleMessage("クラウド履歴から再生位置を復元"),
    "pages_settings_tag_network_play_history_report":
        MessageLookupByLibrary.simpleMessage("再生履歴を同期"),
    "pages_settings_tag_network_play_history_report_delay":
        MessageLookupByLibrary.simpleMessage("同期遅延"),
    "pages_settings_tag_network_play_history_report_delay_description":
        MessageLookupByLibrary.simpleMessage("再生開始後の履歴送信遅延"),
    "pages_settings_tag_network_play_history_report_description":
        MessageLookupByLibrary.simpleMessage("再生履歴を Bilibili に送信します"),
    "pages_settings_tag_network_request_delay":
        MessageLookupByLibrary.simpleMessage("リクエスト遅延"),
    "pages_settings_tag_network_request_delay_description":
        MessageLookupByLibrary.simpleMessage("ブロックされるリスクを軽減します"),
    "pages_settings_tag_player": MessageLookupByLibrary.simpleMessage("プレーヤー"),
    "pages_settings_tag_player_auto_next": MessageLookupByLibrary.simpleMessage(
      "連続再生",
    ),
    "pages_settings_tag_player_auto_next_suggest":
        MessageLookupByLibrary.simpleMessage("おすすめ連続再生"),
    "pages_settings_tag_player_auto_next_suggest_description":
        MessageLookupByLibrary.simpleMessage("次の動画のおすすめを自動読み込み"),
    "pages_settings_tag_player_auto_next_suggest_dialog_msg":
        MessageLookupByLibrary.simpleMessage(
          "有効にすると、次の動画に切り替える際におすすめを自動取得して現在のプレイリストを置き換えます。\n\nこの機能はリピートモードと競合するため、有効にするとリピートモードは無効になり、プレイリストが自動的に管理されます。",
        ),
    "pages_settings_tag_player_codec": MessageLookupByLibrary.simpleMessage(
      "コーデック",
    ),
    "pages_settings_tag_player_codec_clear_unavailable":
        MessageLookupByLibrary.simpleMessage("利用不可の曲をスキップ"),
    "pages_settings_tag_player_codec_clear_unavailable_description":
        MessageLookupByLibrary.simpleMessage("再生不可の曲をスキップして削除"),
    "pages_settings_tag_player_codec_online_default_quality":
        MessageLookupByLibrary.simpleMessage("デフォルトのオンライン音質"),
    "pages_settings_tag_player_comment": MessageLookupByLibrary.simpleMessage(
      "コメント",
    ),
    "pages_settings_tag_player_comment_description":
        MessageLookupByLibrary.simpleMessage("動画詳細にコメントページを表示します"),
    "pages_settings_tag_player_comment_title":
        MessageLookupByLibrary.simpleMessage("コメントを表示"),
    "pages_settings_tag_player_control": MessageLookupByLibrary.simpleMessage(
      "操作",
    ),
    "pages_settings_tag_player_control_auto_play":
        MessageLookupByLibrary.simpleMessage("自動再生"),
    "pages_settings_tag_player_control_auto_play_description":
        MessageLookupByLibrary.simpleMessage("終了時に再生中なら起動時に再開"),
    "pages_settings_tag_player_control_quick_play":
        MessageLookupByLibrary.simpleMessage("クイック再生"),
    "pages_settings_tag_player_control_quick_play_description":
        MessageLookupByLibrary.simpleMessage("曲をタップしてすぐ再生"),
    "pages_settings_tag_player_control_quick_playlist_replace":
        MessageLookupByLibrary.simpleMessage("クイックプレイリスト置換"),
    "pages_settings_tag_player_control_quick_playlist_replace_description":
        MessageLookupByLibrary.simpleMessage("キュー置換の確認をスキップ"),
    "pages_settings_tag_player_control_save_progress":
        MessageLookupByLibrary.simpleMessage("再生位置を保存"),
    "pages_settings_tag_player_control_save_progress_description":
        MessageLookupByLibrary.simpleMessage("起動時に前回の再生位置を復元"),
    "pages_settings_tag_search": MessageLookupByLibrary.simpleMessage("検索"),
    "pages_settings_tag_search_local_history":
        MessageLookupByLibrary.simpleMessage("ローカル検索履歴"),
    "pages_settings_tag_search_local_history_limit":
        MessageLookupByLibrary.simpleMessage("履歴の保存上限"),
    "pages_settings_tag_search_local_history_limit_now":
        MessageLookupByLibrary.simpleMessage("現在の上限"),
    "pages_settings_tag_search_suggest": MessageLookupByLibrary.simpleMessage(
      "検索候補",
    ),
    "pages_settings_tag_search_suggest_hint":
        MessageLookupByLibrary.simpleMessage("入力中に検索候補を表示します"),
    "pages_settings_tag_search_suggest_title":
        MessageLookupByLibrary.simpleMessage("検索候補を表示"),
    "pages_settings_tag_security": MessageLookupByLibrary.simpleMessage(
      "セキュリティ",
    ),
    "pages_settings_tag_security_biometrics":
        MessageLookupByLibrary.simpleMessage("生体認証"),
    "pages_settings_tag_security_biometrics_windows_inapplicable":
        MessageLookupByLibrary.simpleMessage("Windows では利用できません"),
    "pages_settings_tag_security_hide_in_task":
        MessageLookupByLibrary.simpleMessage("マルチタスク画面でぼかす"),
    "pages_settings_tag_security_lock": MessageLookupByLibrary.simpleMessage(
      "ロック",
    ),
    "pages_settings_tag_security_lock_delay":
        MessageLookupByLibrary.simpleMessage("ロックまでの時間"),
    "pages_settings_tag_security_lock_delay_custom_input":
        MessageLookupByLibrary.simpleMessage("分数を入力"),
    "pages_settings_tag_security_lock_delay_everytime":
        MessageLookupByLibrary.simpleMessage("切り替えごと"),
    "pages_tag_discover": MessageLookupByLibrary.simpleMessage("発見"),
    "pages_tag_library": MessageLookupByLibrary.simpleMessage("ライブラリ"),
    "pages_tag_settings": MessageLookupByLibrary.simpleMessage("設定"),
    "play_control_mode_loop": MessageLookupByLibrary.simpleMessage("リストリピート"),
    "play_control_mode_random_continue": MessageLookupByLibrary.simpleMessage(
      "おすすめ連続再生",
    ),
    "play_control_mode_sequence": MessageLookupByLibrary.simpleMessage("順次再生"),
    "play_control_mode_shuffle": MessageLookupByLibrary.simpleMessage("シャッフル"),
    "play_control_mode_single": MessageLookupByLibrary.simpleMessage("1曲リピート"),
    "play_control_mode_timer_stop": MessageLookupByLibrary.simpleMessage(
      "タイマー停止",
    ),
    "play_control_next": MessageLookupByLibrary.simpleMessage("次の曲"),
    "play_control_pause": MessageLookupByLibrary.simpleMessage("一時停止"),
    "play_control_previous": MessageLookupByLibrary.simpleMessage("前の曲"),
    "play_control_resume": MessageLookupByLibrary.simpleMessage("再開"),
    "play_control_stop": MessageLookupByLibrary.simpleMessage("停止"),
    "player_confirm_cancel_timer": MessageLookupByLibrary.simpleMessage(
      "スリープタイマーを解除しますか？",
    ),
    "sb_about": MessageLookupByLibrary.simpleMessage("SponsorBlockについて"),
    "sb_advanced_section": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "sb_categories_section": MessageLookupByLibrary.simpleMessage("カテゴリと動作"),
    "sb_category_update_failed": MessageLookupByLibrary.simpleMessage(
      "カテゴリ変更に失敗しました",
    ),
    "sb_category_updated": MessageLookupByLibrary.simpleMessage("カテゴリを変更しました"),
    "sb_change_category": MessageLookupByLibrary.simpleMessage("カテゴリ変更"),
    "sb_choose_action": MessageLookupByLibrary.simpleMessage("動作を選択"),
    "sb_downvote": MessageLookupByLibrary.simpleMessage("反対"),
    "sb_enable": MessageLookupByLibrary.simpleMessage("SponsorBlockを有効化"),
    "sb_enable_desc": MessageLookupByLibrary.simpleMessage(
      "スポンサーやOP/EDを自動スキップ",
    ),
    "sb_input_seconds": MessageLookupByLibrary.simpleMessage("秒数"),
    "sb_jump_to_segment": MessageLookupByLibrary.simpleMessage("この位置へ移動"),
    "sb_min_duration": MessageLookupByLibrary.simpleMessage("最小セグメント長"),
    "sb_min_duration_desc": MessageLookupByLibrary.simpleMessage("これより短い区間を無視"),
    "sb_no_segments": MessageLookupByLibrary.simpleMessage("この曲にセグメントはありません"),
    "sb_not_generated": MessageLookupByLibrary.simpleMessage("未生成"),
    "sb_random": MessageLookupByLibrary.simpleMessage("ランダム"),
    "sb_reset_categories": MessageLookupByLibrary.simpleMessage("カテゴリ設定を初期化"),
    "sb_reset_categories_done": MessageLookupByLibrary.simpleMessage(
      "デフォルト設定に戻しました",
    ),
    "sb_segment_info": MessageLookupByLibrary.simpleMessage("セグメント情報"),
    "sb_select_new_category": MessageLookupByLibrary.simpleMessage(
      "新しいカテゴリを選択",
    ),
    "sb_server_status": MessageLookupByLibrary.simpleMessage("サーバー状態"),
    "sb_server_status_desc": MessageLookupByLibrary.simpleMessage("タップして接続テスト"),
    "sb_server_url": MessageLookupByLibrary.simpleMessage("サーバーURL"),
    "sb_set_color_title": m10,
    "sb_settings": MessageLookupByLibrary.simpleMessage("SponsorBlock詳細設定"),
    "sb_settings_desc": MessageLookupByLibrary.simpleMessage(
      "スキップ動作・カテゴリ・色を設定",
    ),
    "sb_show_skip_toast": MessageLookupByLibrary.simpleMessage("スキップ通知を表示"),
    "sb_show_skip_toast_desc": MessageLookupByLibrary.simpleMessage(
      "自動スキップ時にトースト表示",
    ),
    "sb_skip_prompt": m11,
    "sb_skip_segment": MessageLookupByLibrary.simpleMessage("この区間をスキップ"),
    "sb_status_checking": MessageLookupByLibrary.simpleMessage("確認中..."),
    "sb_status_error": MessageLookupByLibrary.simpleMessage("異常"),
    "sb_status_ok": MessageLookupByLibrary.simpleMessage("正常"),
    "sb_title": MessageLookupByLibrary.simpleMessage("Bilibili SponsorBlock"),
    "sb_track_skip_count": MessageLookupByLibrary.simpleMessage("スキップ統計の送信"),
    "sb_track_skip_count_desc": MessageLookupByLibrary.simpleMessage(
      "サーバーへスキップ数を送信",
    ),
    "sb_upvote": MessageLookupByLibrary.simpleMessage("賛成"),
    "sb_user_id": MessageLookupByLibrary.simpleMessage("ユーザーID"),
    "sb_user_id_hint": MessageLookupByLibrary.simpleMessage("30文字以上"),
    "sb_user_id_min_error": MessageLookupByLibrary.simpleMessage(
      "ユーザーIDは30文字以上必要です",
    ),
    "sb_user_stats": MessageLookupByLibrary.simpleMessage("貢献と統計"),
    "sb_user_stats_loading": MessageLookupByLibrary.simpleMessage(
      "統計を読み込み中...",
    ),
    "sb_user_stats_tap": MessageLookupByLibrary.simpleMessage("タップして統計を取得"),
    "sb_vote_failed": MessageLookupByLibrary.simpleMessage("投票に失敗しました"),
    "sb_vote_success": MessageLookupByLibrary.simpleMessage("投票しました"),
    "sb_vote_title": m12,
    "sheet_option_append_to_end": MessageLookupByLibrary.simpleMessage("末尾に追加"),
    "sheet_option_insert_after": MessageLookupByLibrary.simpleMessage(
      "現在の曲の次に挿入",
    ),
    "sheet_option_insert_after_and_play": MessageLookupByLibrary.simpleMessage(
      "現在の曲の次に挿入して再生",
    ),
    "sheet_option_replace_by_single_song": MessageLookupByLibrary.simpleMessage(
      "この曲でプレイリストを置換",
    ),
    "sheet_option_replace_play_list_by_song_list":
        MessageLookupByLibrary.simpleMessage("現在のリストでプレイリストを置換して再生"),
    "subtitle_none_available": MessageLookupByLibrary.simpleMessage(
      "切り替え可能な字幕がありません",
    ),
    "subtitle_switch_title": MessageLookupByLibrary.simpleMessage("字幕を切り替え"),
    "subtitle_type_ai": MessageLookupByLibrary.simpleMessage("AI"),
    "subtitle_type_ai_summary": MessageLookupByLibrary.simpleMessage("AI 要約"),
    "subtitle_type_manual": MessageLookupByLibrary.simpleMessage("手動"),
    "time_day": MessageLookupByLibrary.simpleMessage("日"),
    "time_hour": MessageLookupByLibrary.simpleMessage("時間"),
    "time_minute": MessageLookupByLibrary.simpleMessage("分"),
    "time_second": MessageLookupByLibrary.simpleMessage("秒"),
    "util_audio_quality_dolby": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos",
    ),
    "util_audio_quality_dolby_detail": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos（大会員）",
    ),
    "util_audio_quality_high": MessageLookupByLibrary.simpleMessage("高音質"),
    "util_audio_quality_high_detail": MessageLookupByLibrary.simpleMessage(
      "高音質 (192k)",
    ),
    "util_audio_quality_hires": MessageLookupByLibrary.simpleMessage("Hi-Res"),
    "util_audio_quality_hires_detail": MessageLookupByLibrary.simpleMessage(
      "Hi-Res（大会員）",
    ),
    "util_audio_quality_low": MessageLookupByLibrary.simpleMessage("低音質"),
    "util_audio_quality_low_detail": MessageLookupByLibrary.simpleMessage(
      "低音質 (64k)",
    ),
    "util_audio_quality_middle": MessageLookupByLibrary.simpleMessage("標準"),
    "util_audio_quality_middle_detail": MessageLookupByLibrary.simpleMessage(
      "標準 (132K)",
    ),
    "util_scheme_launch_fail": MessageLookupByLibrary.simpleMessage(
      "リンクを開けませんでした",
    ),
    "util_update_already_newest": MessageLookupByLibrary.simpleMessage(
      "すでに最新バージョンです",
    ),
    "util_update_checking": MessageLookupByLibrary.simpleMessage(
      "アップデートを確認中...",
    ),
    "video_detail_added_to_queue_count": m13,
    "video_detail_download_all_confirm": m14,
    "video_detail_download_all_parts": MessageLookupByLibrary.simpleMessage(
      "全パートをダウンロード",
    ),
    "video_detail_download_all_tracks": MessageLookupByLibrary.simpleMessage(
      "全曲をダウンロード",
    ),
    "video_detail_download_parts_title": m15,
    "video_detail_download_selected_count": m16,
    "video_detail_select_parts_hint": MessageLookupByLibrary.simpleMessage(
      "パートを選択",
    ),
    "weight_login_cookie": MessageLookupByLibrary.simpleMessage("Cookie ログイン"),
    "weight_login_cookie_hint": MessageLookupByLibrary.simpleMessage(
      "ブラウザから完全な Cookie 文字列をコピーして下に貼り付けてください。",
    ),
    "weight_login_cookie_tips": MessageLookupByLibrary.simpleMessage(
      "Cookie 手動入力",
    ),
    "weight_login_logout": MessageLookupByLibrary.simpleMessage("ログアウト"),
    "weight_login_manual_confirm": MessageLookupByLibrary.simpleMessage(
      "ログインを確認",
    ),
    "weight_login_over": MessageLookupByLibrary.simpleMessage(
      "ログインしました。音楽をお楽しみください！",
    ),
    "weight_login_qr_expired": MessageLookupByLibrary.simpleMessage(
      "QR コードの有効期限が切れました",
    ),
    "weight_login_refresh_qr": MessageLookupByLibrary.simpleMessage(
      "QR コードを更新",
    ),
    "weight_login_scan_confirm": MessageLookupByLibrary.simpleMessage(
      "スキャン完了。スマートフォン側で確認してください",
    ),
    "weight_login_scan_qr": MessageLookupByLibrary.simpleMessage("QR スキャン"),
    "weight_login_screenshoot_to_qr_hint": MessageLookupByLibrary.simpleMessage(
      "スクリーンショットを撮り、Bilibili アプリでスキャンしてください",
    ),
    "weight_login_web_httponly_warning": MessageLookupByLibrary.simpleMessage(
      "ログインは確認できましたが、完全な Cookie を取得できませんでした。Cookie ログインまたは QR ログインをご利用ください。",
    ),
    "weight_login_web_login": MessageLookupByLibrary.simpleMessage("Web ログイン"),
    "weight_login_web_login_button": MessageLookupByLibrary.simpleMessage(
      "クリックしてログイン",
    ),
    "weight_login_web_login_hint": MessageLookupByLibrary.simpleMessage(
      "ボタンをクリックしてログイン用 Web ページを開きます",
    ),
    "weight_login_web_no_cookie": MessageLookupByLibrary.simpleMessage(
      "Cookie が見つかりません。ログインが完了しているかご確認ください",
    ),
    "weight_login_web_no_login_info": MessageLookupByLibrary.simpleMessage(
      "ログイン情報が見つかりません。ログインが完了しているかご確認ください",
    ),
    "weight_login_web_not_supported": MessageLookupByLibrary.simpleMessage(
      "このプラットフォームでは Web ログインに対応していません",
    ),
    "weight_login_welcome_back": MessageLookupByLibrary.simpleMessage(
      "おかえりなさい",
    ),
    "weight_play_control_label_switch_paly_mode":
        MessageLookupByLibrary.simpleMessage("再生モードを切り替え"),
    "weight_play_list_label_confirm_clean_message":
        MessageLookupByLibrary.simpleMessage("現在のプレイリストをクリアしますか？"),
    "weight_play_list_label_confirm_clean_playlist_title":
        MessageLookupByLibrary.simpleMessage("プレイリストをクリア"),
    "weight_play_list_label_name": MessageLookupByLibrary.simpleMessage(
      "プレイリスト",
    ),
    "weight_player_audio_quilty_default": MessageLookupByLibrary.simpleMessage(
      "デフォルト音質",
    ),
    "weight_player_audio_quilty_for_this": MessageLookupByLibrary.simpleMessage(
      "利用可能な音質",
    ),
    "weight_player_audio_quilty_for_this_message":
        MessageLookupByLibrary.simpleMessage("利用可能な音質はアカウントと音源に依存します。"),
    "weight_player_audio_quilty_for_this_using":
        MessageLookupByLibrary.simpleMessage("現在の音質"),
    "weight_player_audio_quilty_no_available":
        MessageLookupByLibrary.simpleMessage("利用可能な音質情報がありません"),
    "weight_player_loading_danmuku": MessageLookupByLibrary.simpleMessage(
      "弾幕を読み込み中...",
    ),
    "weight_player_no_danmuku": MessageLookupByLibrary.simpleMessage(
      "弾幕はありません",
    ),
    "weight_player_no_user_fetched": MessageLookupByLibrary.simpleMessage(
      "ユーザー情報を取得できませんでした",
    ),
    "weight_player_no_video_fetched": MessageLookupByLibrary.simpleMessage(
      "動画情報を取得できませんでした",
    ),
    "weight_player_saved_as_local": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリストとして保存しました",
    ),
    "weight_player_saved_as_local_playlist":
        MessageLookupByLibrary.simpleMessage("ローカルプレイリストとして保存"),
    "weight_player_select_speed": MessageLookupByLibrary.simpleMessage(
      "再生速度を選択",
    ),
    "weight_player_stop_timer": MessageLookupByLibrary.simpleMessage("タイマーを停止"),
    "weight_player_timer_custom": MessageLookupByLibrary.simpleMessage(
      "カスタムタイマー",
    ),
    "weight_player_timer_discount_stop": MessageLookupByLibrary.simpleMessage(
      "カウントダウン",
    ),
    "weight_player_timer_over_at": MessageLookupByLibrary.simpleMessage(
      "（再生終了後）",
    ),
    "weight_player_timer_over_discount": MessageLookupByLibrary.simpleMessage(
      "停止まで",
    ),
    "weight_player_timer_select_time": MessageLookupByLibrary.simpleMessage(
      "時刻を選択",
    ),
    "weight_player_timer_stop_at": MessageLookupByLibrary.simpleMessage("停止時刻"),
    "weight_player_timer_stop_at_end": MessageLookupByLibrary.simpleMessage(
      "この曲の終了後に停止",
    ),
    "weight_player_timer_stop_at_end_message":
        MessageLookupByLibrary.simpleMessage("現在の曲が終わったら停止"),
    "weight_player_timer_timestamp_stop": MessageLookupByLibrary.simpleMessage(
      "時刻を指定",
    ),
    "weight_search_label_confirm_clean_history_message":
        MessageLookupByLibrary.simpleMessage("履歴をクリアしますか？"),
    "weight_search_label_serach_history": MessageLookupByLibrary.simpleMessage(
      "検索履歴",
    ),
    "weight_song_list_add_to_list": MessageLookupByLibrary.simpleMessage(
      "プレイリストに追加",
    ),
    "weight_song_list_add_to_local": MessageLookupByLibrary.simpleMessage(
      "ローカルプレイリストに追加",
    ),
    "weight_song_list_added_to_list": MessageLookupByLibrary.simpleMessage(
      "プレイリストに追加しました",
    ),
    "weight_song_list_new_list": MessageLookupByLibrary.simpleMessage(
      "新規プレイリスト",
    ),
    "weight_song_list_rename_add": MessageLookupByLibrary.simpleMessage(
      "ローカルで名前を変更",
    ),
    "weight_update_from": MessageLookupByLibrary.simpleMessage("配信元"),
    "weight_update_ignore_this_version": MessageLookupByLibrary.simpleMessage(
      "このバージョンを無視",
    ),
    "weight_update_ignore_this_version_message":
        MessageLookupByLibrary.simpleMessage("このバージョンの更新を無視しますか？"),
    "weight_update_new_version_found": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "weight_update_release_version": MessageLookupByLibrary.simpleMessage(
      "正式版",
    ),
    "weight_update_test_version": MessageLookupByLibrary.simpleMessage("ベータ版"),
    "weight_user_space_annual_vip": MessageLookupByLibrary.simpleMessage(
      "年間大会員",
    ),
    "weight_user_space_created_favourite_folder":
        MessageLookupByLibrary.simpleMessage("作成したお気に入り"),
    "weight_user_space_logout_conntent": MessageLookupByLibrary.simpleMessage(
      "本当にログアウトしますか？",
    ),
    "weight_user_space_logout_title": MessageLookupByLibrary.simpleMessage(
      "ログアウト",
    ),
    "weight_user_space_most_play": MessageLookupByLibrary.simpleMessage(
      "再生回数順",
    ),
    "weight_user_space_newest": MessageLookupByLibrary.simpleMessage("新着順"),
    "weight_user_space_no_favourite_folder":
        MessageLookupByLibrary.simpleMessage("お気に入りはありません"),
    "weight_user_space_no_public_connection":
        MessageLookupByLibrary.simpleMessage("公開されているシリーズはありません"),
    "weight_user_space_normal": MessageLookupByLibrary.simpleMessage("一般ユーザー"),
    "weight_user_space_subscribe_favourite_folder":
        MessageLookupByLibrary.simpleMessage("登録済みのお気に入り・シリーズ"),
    "weight_user_space_vip": MessageLookupByLibrary.simpleMessage("大会員"),
    "weight_video_detail_added_to_download_queue":
        MessageLookupByLibrary.simpleMessage("ダウンロードキューに追加しました"),
    "weight_video_detail_cannot_load_detail":
        MessageLookupByLibrary.simpleMessage("動画の詳細を読み込めませんでした"),
    "weight_video_detail_contants": MessageLookupByLibrary.simpleMessage("件"),
    "weight_video_detail_download_confirm_message":
        MessageLookupByLibrary.simpleMessage("この曲をダウンロードしますか？"),
    "weight_video_detail_download_downloaded":
        MessageLookupByLibrary.simpleMessage("ダウンロード済み"),
    "weight_video_detail_enable_auto_continue_message":
        MessageLookupByLibrary.simpleMessage(
          "曲変更時におすすめを自動取得しキューを置換します（ループ無効）。",
        ),
    "weight_video_detail_enable_auto_continue_title":
        MessageLookupByLibrary.simpleMessage("おすすめ連続再生を有効化"),
    "weight_video_detail_more_comments": MessageLookupByLibrary.simpleMessage(
      "返信をもっと見る >",
    ),
    "weight_video_detail_please_login_first":
        MessageLookupByLibrary.simpleMessage("先にログインしてください"),
    "weight_video_detail_replace_by_this_collection_recommend_alert":
        MessageLookupByLibrary.simpleMessage(
          "\n\n注意：おすすめ連続再生が有効なため、シリーズの再生が中断されます。シリーズを最後まで再生するにはおすすめ連続再生をオフにしてください。",
        ),
    "weight_video_detail_replace_by_this_collection_title":
        MessageLookupByLibrary.simpleMessage("このシリーズでプレイリストを置き換えますか？"),
  };
}
