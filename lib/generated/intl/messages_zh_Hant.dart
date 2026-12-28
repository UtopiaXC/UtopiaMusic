// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_Hant locale. All the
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
  String get localeName => 'zh_Hant';

  static String m0(count) => "已封鎖發送者 (${count})";

  static String m1(count) => "已同步 ${count} 條雲端規則";

  static String m2(count) => "播放全部 (${count})";

  static String m3(count) => "${count}播放";

  static String m4(count) => "${count}萬播放";

  static String m5(title) => "尚無${title}，請前往 Bilibili 建立。";

  static String m6(title) => "確定要將「${title}」複製為本機歌單嗎？";

  static String m7(error) => "複製失敗：${error}";

  static String m8(title) => "確定要將「${title}」從此收藏夾移除嗎？";

  static String m9(title) => "確定要刪除歌單「${title}」嗎？";

  static String m10(category) => "設定顏色 - ${category}";

  static String m11(category) => "跳過: ${category}";

  static String m12(category) => "投票與修正 - ${category}";

  static String m13(count) => "已新增 ${count} 項到下載佇列";

  static String m14(count) => "確定要下載全部 ${count} 項嗎？";

  static String m15(selected, total) => "下載分P (${selected}/${total})";

  static String m16(count) => "下載已選 (${count})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "collection_replace_ordered": MessageLookupByLibrary.simpleMessage(
      "順序替換目前播放清單",
    ),
    "collection_replaced_ordered": MessageLookupByLibrary.simpleMessage(
      "已順序替換播放清單並開啟列表循環",
    ),
    "collection_save_local_parts": MessageLookupByLibrary.simpleMessage(
      "儲存至本機分P",
    ),
    "collection_saved_locally": MessageLookupByLibrary.simpleMessage(
      "已儲存分P合集至本機",
    ),
    "collection_update_local_parts": MessageLookupByLibrary.simpleMessage(
      "更新本機分P",
    ),
    "common_add": MessageLookupByLibrary.simpleMessage("新增"),
    "common_ai_subtitle": MessageLookupByLibrary.simpleMessage("AI / 字幕"),
    "common_alert": MessageLookupByLibrary.simpleMessage("警告"),
    "common_at_bottom": MessageLookupByLibrary.simpleMessage("已無更多資料"),
    "common_audio_quality": MessageLookupByLibrary.simpleMessage("音質"),
    "common_audio_speed": MessageLookupByLibrary.simpleMessage("播放速度"),
    "common_author": MessageLookupByLibrary.simpleMessage("UtopiaXC"),
    "common_cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "common_clean": MessageLookupByLibrary.simpleMessage("清除"),
    "common_clone": MessageLookupByLibrary.simpleMessage("複製"),
    "common_close": MessageLookupByLibrary.simpleMessage("關閉"),
    "common_collection": MessageLookupByLibrary.simpleMessage("合集"),
    "common_collection_and_parts": MessageLookupByLibrary.simpleMessage(
      "合集與分P",
    ),
    "common_comment": MessageLookupByLibrary.simpleMessage("留言"),
    "common_confirm": MessageLookupByLibrary.simpleMessage("確認"),
    "common_confirm_title": MessageLookupByLibrary.simpleMessage("確認"),
    "common_confirm_to": MessageLookupByLibrary.simpleMessage("確定要"),
    "common_confirm_to_end": MessageLookupByLibrary.simpleMessage("嗎？"),
    "common_count_of_songs": MessageLookupByLibrary.simpleMessage("首"),
    "common_create": MessageLookupByLibrary.simpleMessage("建立"),
    "common_custom": MessageLookupByLibrary.simpleMessage("自訂"),
    "common_danmuku": MessageLookupByLibrary.simpleMessage("彈幕"),
    "common_deselect_all": MessageLookupByLibrary.simpleMessage("取消全選"),
    "common_detail": MessageLookupByLibrary.simpleMessage("詳細資訊"),
    "common_disable": MessageLookupByLibrary.simpleMessage("停用"),
    "common_done": MessageLookupByLibrary.simpleMessage("完成"),
    "common_download": MessageLookupByLibrary.simpleMessage("下載"),
    "common_downloaded": MessageLookupByLibrary.simpleMessage("已下載"),
    "common_failed": MessageLookupByLibrary.simpleMessage("失敗"),
    "common_favourite": MessageLookupByLibrary.simpleMessage("收藏"),
    "common_favourite_folder": MessageLookupByLibrary.simpleMessage("收藏夾"),
    "common_github": MessageLookupByLibrary.simpleMessage("GitHub"),
    "common_history": MessageLookupByLibrary.simpleMessage("歷史紀錄"),
    "common_int": MessageLookupByLibrary.simpleMessage("整數"),
    "common_intro": MessageLookupByLibrary.simpleMessage("簡介"),
    "common_limitation": MessageLookupByLibrary.simpleMessage("上限"),
    "common_load_more": MessageLookupByLibrary.simpleMessage("載入更多"),
    "common_loaded_failed": MessageLookupByLibrary.simpleMessage("載入失敗"),
    "common_local_song_list": MessageLookupByLibrary.simpleMessage("本機歌單"),
    "common_lyrics": MessageLookupByLibrary.simpleMessage("歌詞"),
    "common_more": MessageLookupByLibrary.simpleMessage("更多"),
    "common_network_error": MessageLookupByLibrary.simpleMessage("網路錯誤"),
    "common_new_title": MessageLookupByLibrary.simpleMessage("新標題"),
    "common_new_title_input": MessageLookupByLibrary.simpleMessage("請輸入標題"),
    "common_no_comment": MessageLookupByLibrary.simpleMessage("尚無留言"),
    "common_no_data": MessageLookupByLibrary.simpleMessage("尚無資料"),
    "common_no_lyrics": MessageLookupByLibrary.simpleMessage("尚無歌詞"),
    "common_no_title": MessageLookupByLibrary.simpleMessage("無標題"),
    "common_no_uploaded": MessageLookupByLibrary.simpleMessage("尚無投稿"),
    "common_none": MessageLookupByLibrary.simpleMessage("無"),
    "common_open_in_bilibili": MessageLookupByLibrary.simpleMessage(
      "在 Bilibili 開啟",
    ),
    "common_parts": MessageLookupByLibrary.simpleMessage("分P"),
    "common_play": MessageLookupByLibrary.simpleMessage("播放"),
    "common_play_all": MessageLookupByLibrary.simpleMessage("全部播放"),
    "common_please_input": MessageLookupByLibrary.simpleMessage("請輸入"),
    "common_private": MessageLookupByLibrary.simpleMessage("私密"),
    "common_public": MessageLookupByLibrary.simpleMessage("公開"),
    "common_recommend": MessageLookupByLibrary.simpleMessage("推薦"),
    "common_refresh": MessageLookupByLibrary.simpleMessage("重新整理"),
    "common_replace": MessageLookupByLibrary.simpleMessage("取代"),
    "common_replace_playlist": MessageLookupByLibrary.simpleMessage("取代播放清單"),
    "common_reset": MessageLookupByLibrary.simpleMessage("重設"),
    "common_retract": MessageLookupByLibrary.simpleMessage("收合"),
    "common_retry": MessageLookupByLibrary.simpleMessage("重試"),
    "common_save_in_bilibili_favourite_folder":
        MessageLookupByLibrary.simpleMessage("儲存至 Bilibili 收藏夾"),
    "common_search": MessageLookupByLibrary.simpleMessage("搜尋"),
    "common_select_all": MessageLookupByLibrary.simpleMessage("全選"),
    "common_subscribe": MessageLookupByLibrary.simpleMessage("追蹤"),
    "common_succeed": MessageLookupByLibrary.simpleMessage("成功"),
    "common_tap_to_login": MessageLookupByLibrary.simpleMessage("點擊登入"),
    "common_time": MessageLookupByLibrary.simpleMessage("時間"),
    "common_tips": MessageLookupByLibrary.simpleMessage("提示"),
    "common_title": MessageLookupByLibrary.simpleMessage("Utopia Music"),
    "common_under_development": MessageLookupByLibrary.simpleMessage("開發中"),
    "common_unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "common_unsubscribe": MessageLookupByLibrary.simpleMessage("取消追蹤"),
    "common_uploaded": MessageLookupByLibrary.simpleMessage("已投稿"),
    "connection_error_code": MessageLookupByLibrary.simpleMessage("錯誤代碼"),
    "connection_error_detail": MessageLookupByLibrary.simpleMessage("詳細內容"),
    "connection_error_login_invalid": MessageLookupByLibrary.simpleMessage(
      "登入狀態失效或受限",
    ),
    "connection_error_login_invalid_description":
        MessageLookupByLibrary.simpleMessage("您的登入狀態可能已過期或受到限制，建議重新登入。"),
    "connection_error_message": MessageLookupByLibrary.simpleMessage("資訊"),
    "connection_error_update_no_github_connection":
        MessageLookupByLibrary.simpleMessage("無法連線至 GitHub，請檢查您的網路環境。"),
    "connection_error_update_no_release": MessageLookupByLibrary.simpleMessage(
      "尚無發佈版本",
    ),
    "danmaku_add_keyword_hint": MessageLookupByLibrary.simpleMessage(
      "新增本機封鎖關鍵詞",
    ),
    "danmaku_block_bottom": MessageLookupByLibrary.simpleMessage("封鎖底部"),
    "danmaku_block_color": MessageLookupByLibrary.simpleMessage("封鎖彩色"),
    "danmaku_block_scroll": MessageLookupByLibrary.simpleMessage("封鎖滾動"),
    "danmaku_block_sender": MessageLookupByLibrary.simpleMessage("封鎖該發送者"),
    "danmaku_block_text": MessageLookupByLibrary.simpleMessage("封鎖此彈幕文字"),
    "danmaku_block_top": MessageLookupByLibrary.simpleMessage("封鎖頂部"),
    "danmaku_blocked_senders_count": m0,
    "danmaku_filter_settings": MessageLookupByLibrary.simpleMessage("彈幕封鎖設定"),
    "danmaku_filter_title": MessageLookupByLibrary.simpleMessage("彈幕封鎖與雲端同步"),
    "danmaku_list_title": MessageLookupByLibrary.simpleMessage("彈幕列表"),
    "danmaku_local_keywords": MessageLookupByLibrary.simpleMessage("本機封鎖關鍵詞"),
    "danmaku_merge_duplicates": MessageLookupByLibrary.simpleMessage("合併重複彈幕"),
    "danmaku_merge_on_screen": MessageLookupByLibrary.simpleMessage(
      "合併同螢幕相同彈幕",
    ),
    "danmaku_merge_on_screen_desc": MessageLookupByLibrary.simpleMessage(
      "合併同螢幕重複彈幕",
    ),
    "danmaku_no_match": MessageLookupByLibrary.simpleMessage("無符合彈幕"),
    "danmaku_none": MessageLookupByLibrary.simpleMessage("沒有彈幕"),
    "danmaku_search_hint": MessageLookupByLibrary.simpleMessage("搜尋彈幕內容..."),
    "danmaku_sync_cloud": MessageLookupByLibrary.simpleMessage("同步 B 站雲端封鎖詞"),
    "danmaku_sync_cloud_count": m1,
    "danmaku_sync_cloud_desc": MessageLookupByLibrary.simpleMessage(
      "同步帳號封鎖詞、正則與使用者",
    ),
    "danmaku_sync_cloud_done": MessageLookupByLibrary.simpleMessage(
      "雲端彈幕規則已同步",
    ),
    "danmaku_sync_cloud_login_required": MessageLookupByLibrary.simpleMessage(
      "同步失敗，請先登入 B 站帳號",
    ),
    "danmaku_sync_cloud_now": MessageLookupByLibrary.simpleMessage(
      "立即同步雲端封鎖規則",
    ),
    "desktop_always_on_top": MessageLookupByLibrary.simpleMessage("視窗置頂"),
    "desktop_always_on_top_desc": MessageLookupByLibrary.simpleMessage(
      "保持視窗置頂",
    ),
    "desktop_close_action": MessageLookupByLibrary.simpleMessage("關閉主視窗行為"),
    "desktop_close_action_ask": MessageLookupByLibrary.simpleMessage("每次詢問"),
    "desktop_close_action_desc": MessageLookupByLibrary.simpleMessage(
      "點擊關閉按鈕時的行為",
    ),
    "desktop_close_action_exit": MessageLookupByLibrary.simpleMessage("結束程式"),
    "desktop_close_action_tray": MessageLookupByLibrary.simpleMessage(
      "最小化到系統匣",
    ),
    "desktop_context_add_queue": MessageLookupByLibrary.simpleMessage("加入播放佇列"),
    "desktop_context_copied": MessageLookupByLibrary.simpleMessage("已複製連結至剪貼簿"),
    "desktop_context_copy_link": MessageLookupByLibrary.simpleMessage(
      "複製 Bilibili 連結",
    ),
    "desktop_context_play_next": MessageLookupByLibrary.simpleMessage("下一首播放"),
    "desktop_context_play_now": MessageLookupByLibrary.simpleMessage("立即播放"),
    "desktop_context_remove_from_queue": MessageLookupByLibrary.simpleMessage(
      "從佇列中移除",
    ),
    "desktop_context_view_detail": MessageLookupByLibrary.simpleMessage(
      "檢視影片詳細資訊",
    ),
    "desktop_lyrics_color": MessageLookupByLibrary.simpleMessage("桌面歌詞顏色"),
    "desktop_lyrics_enable": MessageLookupByLibrary.simpleMessage("開啟桌面歌詞"),
    "desktop_lyrics_enable_desc": MessageLookupByLibrary.simpleMessage(
      "顯示桌面透明懸浮歌詞",
    ),
    "desktop_lyrics_font_size": MessageLookupByLibrary.simpleMessage(
      "桌面歌詞字體大小",
    ),
    "desktop_lyrics_lock": MessageLookupByLibrary.simpleMessage("鎖定桌面歌詞（滑鼠穿透）"),
    "desktop_lyrics_lock_desc": MessageLookupByLibrary.simpleMessage(
      "鎖定後滑鼠穿透，可在系統匣或播放列解鎖",
    ),
    "desktop_lyrics_opacity": MessageLookupByLibrary.simpleMessage("桌面歌詞不透明度"),
    "desktop_lyrics_section": MessageLookupByLibrary.simpleMessage("桌面歌詞"),
    "desktop_minimize_to_tray": MessageLookupByLibrary.simpleMessage(
      "關閉時最小化至系統匣",
    ),
    "desktop_minimize_to_tray_desc": MessageLookupByLibrary.simpleMessage(
      "關閉視窗時最小化到系統匣並繼續播放",
    ),
    "desktop_nav_position": MessageLookupByLibrary.simpleMessage("導覽列位置"),
    "desktop_nav_position_desc": MessageLookupByLibrary.simpleMessage(
      "切換頂部或側邊導覽",
    ),
    "desktop_nav_position_side": MessageLookupByLibrary.simpleMessage("側邊"),
    "desktop_nav_position_top": MessageLookupByLibrary.simpleMessage("頂部"),
    "desktop_player_lyrics": MessageLookupByLibrary.simpleMessage("歌詞"),
    "desktop_player_speed": MessageLookupByLibrary.simpleMessage("播放速度"),
    "desktop_sidebar_channels_section": MessageLookupByLibrary.simpleMessage(
      "B站頻道",
    ),
    "desktop_sidebar_downloads": MessageLookupByLibrary.simpleMessage("下載管理"),
    "desktop_sidebar_music_section": MessageLookupByLibrary.simpleMessage(
      "發現音樂",
    ),
    "desktop_sidebar_my_music": MessageLookupByLibrary.simpleMessage("我的音樂"),
    "desktop_sidebar_playlists": MessageLookupByLibrary.simpleMessage("歌單"),
    "desktop_top_back": MessageLookupByLibrary.simpleMessage("返回"),
    "desktop_tray_quit": MessageLookupByLibrary.simpleMessage(
      "結束 Utopia Music",
    ),
    "desktop_tray_show_hide": MessageLookupByLibrary.simpleMessage("顯示 / 隱藏視窗"),
    "desktop_ui_scale": MessageLookupByLibrary.simpleMessage("介面縮放"),
    "desktop_ui_scale_desc": MessageLookupByLibrary.simpleMessage(
      "縮放文字與控制項（80%–150%）",
    ),
    "desktop_ui_scale_reset": MessageLookupByLibrary.simpleMessage("重設"),
    "desktop_volume": MessageLookupByLibrary.simpleMessage("音量"),
    "dialog_source_invalid": MessageLookupByLibrary.simpleMessage("資源無效"),
    "dialog_source_invalid_description": MessageLookupByLibrary.simpleMessage(
      "目前資源無法播放，是否自動跳過並清理無效資源？",
    ),
    "discover_badge_music_pick": MessageLookupByLibrary.simpleMessage("音樂精選"),
    "discover_featured": MessageLookupByLibrary.simpleMessage("熱門精選"),
    "discover_featured_podcasts": MessageLookupByLibrary.simpleMessage("精選播客"),
    "discover_new_tab_debut": MessageLookupByLibrary.simpleMessage("新歌首發"),
    "discover_new_tab_kichiku_zone": MessageLookupByLibrary.simpleMessage(
      "鬼畜分區",
    ),
    "discover_new_tab_music_zone": MessageLookupByLibrary.simpleMessage("音樂分區"),
    "discover_play_all_count": m2,
    "discover_podcast_acg": MessageLookupByLibrary.simpleMessage("ACG雜談"),
    "discover_podcast_audiobooks": MessageLookupByLibrary.simpleMessage("有聲書"),
    "discover_podcast_radio": MessageLookupByLibrary.simpleMessage("故事電台"),
    "discover_podcast_storytelling": MessageLookupByLibrary.simpleMessage(
      "相聲評書",
    ),
    "discover_podcast_tech_culture": MessageLookupByLibrary.simpleMessage(
      "科技人文",
    ),
    "discover_refresh_last_read": MessageLookupByLibrary.simpleMessage(
      "上次看到這裡，點擊重新整理",
    ),
    "discover_section_bili_feed_subtitle": MessageLookupByLibrary.simpleMessage(
      "個性首頁與動態",
    ),
    "discover_section_bili_feed_title": MessageLookupByLibrary.simpleMessage(
      "B站推薦",
    ),
    "discover_section_hot_subtitle": MessageLookupByLibrary.simpleMessage(
      "B站高熱度音樂榜",
    ),
    "discover_section_hot_title": MessageLookupByLibrary.simpleMessage("熱歌精選"),
    "discover_section_new_zone": MessageLookupByLibrary.simpleMessage(
      "新歌與音樂分區推薦",
    ),
    "discover_section_podcasts_subtitle": MessageLookupByLibrary.simpleMessage(
      "有聲電台長音訊",
    ),
    "discover_section_roam_subtitle": MessageLookupByLibrary.simpleMessage(
      "新歌首發與音樂區",
    ),
    "discover_section_roam_title": MessageLookupByLibrary.simpleMessage("音樂漫遊"),
    "discover_tab_channels": MessageLookupByLibrary.simpleMessage("B站頻道"),
    "discover_tab_for_you": MessageLookupByLibrary.simpleMessage("精選"),
    "discover_tab_hot": MessageLookupByLibrary.simpleMessage("熱歌"),
    "discover_tab_new": MessageLookupByLibrary.simpleMessage("新歌"),
    "discover_tab_podcasts": MessageLookupByLibrary.simpleMessage("播客"),
    "discover_views_count": m3,
    "discover_views_ten_thousand": m4,
    "item_options_add_to_play_list": MessageLookupByLibrary.simpleMessage(
      "新增至播放清單",
    ),
    "live_badge_followed": MessageLookupByLibrary.simpleMessage("已追蹤"),
    "live_badge_live": MessageLookupByLibrary.simpleMessage("直播中"),
    "live_enter_room": MessageLookupByLibrary.simpleMessage("進入直播間"),
    "live_followed_empty": MessageLookupByLibrary.simpleMessage(
      "目前沒有追蹤的實況主正在直播",
    ),
    "live_followed_section": MessageLookupByLibrary.simpleMessage("追蹤中的直播間"),
    "live_recommend_section": MessageLookupByLibrary.simpleMessage("推薦直播間"),
    "live_search_hint": MessageLookupByLibrary.simpleMessage("搜尋直播間"),
    "live_stop_listening": MessageLookupByLibrary.simpleMessage("停止收聽"),
    "live_stream_load_failed": MessageLookupByLibrary.simpleMessage(
      "直播音訊串流載入失敗",
    ),
    "number_hundred_million": MessageLookupByLibrary.simpleMessage("億"),
    "number_million": MessageLookupByLibrary.simpleMessage("百萬"),
    "number_ten_million": MessageLookupByLibrary.simpleMessage("千萬"),
    "number_ten_thousand": MessageLookupByLibrary.simpleMessage("萬"),
    "number_thousand": MessageLookupByLibrary.simpleMessage("千"),
    "pages_discover_category_feed": MessageLookupByLibrary.simpleMessage("動態"),
    "pages_discover_category_history": MessageLookupByLibrary.simpleMessage(
      "觀看紀錄",
    ),
    "pages_discover_category_kichiku_rank":
        MessageLookupByLibrary.simpleMessage("鬼畜區排行"),
    "pages_discover_category_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_discover_category_music_rank": MessageLookupByLibrary.simpleMessage(
      "音樂區排行",
    ),
    "pages_discover_category_rank": MessageLookupByLibrary.simpleMessage(
      "全站排行",
    ),
    "pages_discover_category_recommend": MessageLookupByLibrary.simpleMessage(
      "推薦",
    ),
    "pages_discover_category_subscribe": MessageLookupByLibrary.simpleMessage(
      "追蹤中",
    ),
    "pages_discover_error_network": MessageLookupByLibrary.simpleMessage(
      "網路錯誤或受 API 存取限制，請重試。",
    ),
    "pages_discover_error_rank_risk": MessageLookupByLibrary.simpleMessage(
      "網路錯誤或受 API 存取限制，請重試。\n排行榜風控較嚴格，若尚未登入可嘗試登入後再試。",
    ),
    "pages_discover_feed_not_logged_in": MessageLookupByLibrary.simpleMessage(
      "尚未登入，無法檢視動態。",
    ),
    "pages_discover_history_not_logged_in":
        MessageLookupByLibrary.simpleMessage("尚未登入，無法檢視觀看紀錄。"),
    "pages_discover_live_developing": MessageLookupByLibrary.simpleMessage(
      "直播功能開發中",
    ),
    "pages_discover_refresh_toast": MessageLookupByLibrary.simpleMessage(
      "再次點擊以重新整理清單",
    ),
    "pages_discover_refresh_too_frequent": MessageLookupByLibrary.simpleMessage(
      "再次點擊以重新整理清單",
    ),
    "pages_discover_subscribe_not_logged_in":
        MessageLookupByLibrary.simpleMessage("尚未登入，無法檢視追蹤清單。"),
    "pages_discover_tag_feed": MessageLookupByLibrary.simpleMessage("動態"),
    "pages_discover_tag_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_discover_tag_ranking": MessageLookupByLibrary.simpleMessage("全站排行"),
    "pages_discover_tag_ranking_category_kichiku":
        MessageLookupByLibrary.simpleMessage("鬼畜區排行"),
    "pages_discover_tag_ranking_category_music":
        MessageLookupByLibrary.simpleMessage("音樂區排行"),
    "pages_libiray_create_local_song_list":
        MessageLookupByLibrary.simpleMessage("建立本機歌單"),
    "pages_libiray_create_online_bilibili_folder":
        MessageLookupByLibrary.simpleMessage("建立 Bilibili 收藏夾"),
    "pages_library_category_collections": MessageLookupByLibrary.simpleMessage(
      "合集",
    ),
    "pages_library_category_create_local": MessageLookupByLibrary.simpleMessage(
      "新增歌單",
    ),
    "pages_library_category_empty_local": MessageLookupByLibrary.simpleMessage(
      "尚無本機歌單",
    ),
    "pages_library_category_empty_online": m5,
    "pages_library_category_empty_parts": MessageLookupByLibrary.simpleMessage(
      "尚無本機分P合集，您可在播放分P影片時將其儲存至本機分P清單。",
    ),
    "pages_library_category_favorites": MessageLookupByLibrary.simpleMessage(
      "收藏夾",
    ),
    "pages_library_category_go_bilibili": MessageLookupByLibrary.simpleMessage(
      "前往 Bilibili",
    ),
    "pages_library_category_local": MessageLookupByLibrary.simpleMessage(
      "本機歌單",
    ),
    "pages_library_category_login": MessageLookupByLibrary.simpleMessage("登入"),
    "pages_library_category_not_logged_in":
        MessageLookupByLibrary.simpleMessage("尚未登入，請登入後檢視。"),
    "pages_library_download_action_add_to_playlist":
        MessageLookupByLibrary.simpleMessage("新增至播放清單"),
    "pages_library_download_action_add_to_sheet":
        MessageLookupByLibrary.simpleMessage("新增至歌單"),
    "pages_library_download_action_cancel":
        MessageLookupByLibrary.simpleMessage("取消下載"),
    "pages_library_download_action_delete":
        MessageLookupByLibrary.simpleMessage("刪除"),
    "pages_library_download_action_detail":
        MessageLookupByLibrary.simpleMessage("檢視詳細資訊"),
    "pages_library_download_delete_all": MessageLookupByLibrary.simpleMessage(
      "全部刪除",
    ),
    "pages_library_download_delete_all_confirm":
        MessageLookupByLibrary.simpleMessage("確定要刪除所有下載任務與檔案嗎？"),
    "pages_library_download_empty": MessageLookupByLibrary.simpleMessage(
      "尚無下載項目",
    ),
    "pages_library_download_manager": MessageLookupByLibrary.simpleMessage(
      "下載管理",
    ),
    "pages_library_download_pause_all": MessageLookupByLibrary.simpleMessage(
      "全部暫停",
    ),
    "pages_library_download_pause_all_confirm":
        MessageLookupByLibrary.simpleMessage("確定要暫停所有進行中的下載嗎？"),
    "pages_library_download_resume_all": MessageLookupByLibrary.simpleMessage(
      "全部繼續",
    ),
    "pages_library_download_resume_all_confirm":
        MessageLookupByLibrary.simpleMessage("確定要繼續所有下載嗎？"),
    "pages_library_download_status_completed":
        MessageLookupByLibrary.simpleMessage("已下載"),
    "pages_library_download_status_downloading":
        MessageLookupByLibrary.simpleMessage("下載中"),
    "pages_library_download_status_failed":
        MessageLookupByLibrary.simpleMessage("下載失敗"),
    "pages_library_download_status_queued":
        MessageLookupByLibrary.simpleMessage("佇列中"),
    "pages_library_online_clone": MessageLookupByLibrary.simpleMessage("複製歌單"),
    "pages_library_online_clone_confirm": m6,
    "pages_library_online_clone_failed": m7,
    "pages_library_online_clone_success": MessageLookupByLibrary.simpleMessage(
      "已複製至本機歌單",
    ),
    "pages_library_online_delete_failed": MessageLookupByLibrary.simpleMessage(
      "刪除失敗",
    ),
    "pages_library_online_delete_fav": MessageLookupByLibrary.simpleMessage(
      "刪除收藏夾",
    ),
    "pages_library_online_delete_fav_confirm":
        MessageLookupByLibrary.simpleMessage("確定要刪除此收藏夾嗎？此操作無法復原。"),
    "pages_library_online_delete_success": MessageLookupByLibrary.simpleMessage(
      "刪除成功",
    ),
    "pages_library_online_edit_failed": MessageLookupByLibrary.simpleMessage(
      "修改失敗",
    ),
    "pages_library_online_edit_fav": MessageLookupByLibrary.simpleMessage(
      "編輯收藏夾",
    ),
    "pages_library_online_edit_intro": MessageLookupByLibrary.simpleMessage(
      "簡介",
    ),
    "pages_library_online_edit_public": MessageLookupByLibrary.simpleMessage(
      "公開收藏夾",
    ),
    "pages_library_online_edit_save": MessageLookupByLibrary.simpleMessage(
      "儲存",
    ),
    "pages_library_online_edit_success": MessageLookupByLibrary.simpleMessage(
      "修改成功",
    ),
    "pages_library_online_edit_title": MessageLookupByLibrary.simpleMessage(
      "標題",
    ),
    "pages_library_online_remove_failed": MessageLookupByLibrary.simpleMessage(
      "移除失敗",
    ),
    "pages_library_online_remove_success": MessageLookupByLibrary.simpleMessage(
      "已移除",
    ),
    "pages_library_online_remove_video": MessageLookupByLibrary.simpleMessage(
      "移除影片",
    ),
    "pages_library_online_remove_video_confirm": m8,
    "pages_library_playlist_create": MessageLookupByLibrary.simpleMessage(
      "建立歌單",
    ),
    "pages_library_playlist_delete_confirm": m9,
    "pages_library_playlist_desc": MessageLookupByLibrary.simpleMessage(
      "說明（選填）",
    ),
    "pages_library_playlist_download_confirm":
        MessageLookupByLibrary.simpleMessage("確定要下載此歌單嗎？"),
    "pages_library_playlist_download_started":
        MessageLookupByLibrary.simpleMessage("已全部加入下載佇列"),
    "pages_library_playlist_edit": MessageLookupByLibrary.simpleMessage("編輯歌單"),
    "pages_library_playlist_empty": MessageLookupByLibrary.simpleMessage(
      "尚無歌曲",
    ),
    "pages_library_playlist_menu_remove": MessageLookupByLibrary.simpleMessage(
      "從歌單中移除",
    ),
    "pages_library_playlist_menu_rename": MessageLookupByLibrary.simpleMessage(
      "重新命名",
    ),
    "pages_library_playlist_menu_reset_title":
        MessageLookupByLibrary.simpleMessage("重設為原標題"),
    "pages_library_playlist_name": MessageLookupByLibrary.simpleMessage("歌單名稱"),
    "pages_library_playlist_play_replace_confirm":
        MessageLookupByLibrary.simpleMessage("目前的播放清單並非空的，要取代嗎？"),
    "pages_library_playlist_rename_dialog_label":
        MessageLookupByLibrary.simpleMessage("標題"),
    "pages_library_playlist_rename_dialog_title":
        MessageLookupByLibrary.simpleMessage("重新命名"),
    "pages_lock_screen_locked": MessageLookupByLibrary.simpleMessage("應用程式已鎖定"),
    "pages_lock_screen_unlock": MessageLookupByLibrary.simpleMessage("解鎖"),
    "pages_search_hint_search_input": MessageLookupByLibrary.simpleMessage(
      "搜尋...",
    ),
    "pages_search_no_result": MessageLookupByLibrary.simpleMessage(
      "找不到結果，可能是網路異常或受 API 存取限制，請重試。\n若尚未登入，可嘗試登入後再試。",
    ),
    "pages_search_tag_collection": MessageLookupByLibrary.simpleMessage("合集"),
    "pages_search_tag_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_search_tag_user": MessageLookupByLibrary.simpleMessage("使用者"),
    "pages_search_tag_video": MessageLookupByLibrary.simpleMessage("影片"),
    "pages_search_tag_video_hint": MessageLookupByLibrary.simpleMessage(
      "輸入關鍵字開始搜尋",
    ),
    "pages_settings_about_agree": MessageLookupByLibrary.simpleMessage("同意"),
    "pages_settings_about_check_update": MessageLookupByLibrary.simpleMessage(
      "檢查更新",
    ),
    "pages_settings_about_developer": MessageLookupByLibrary.simpleMessage(
      "開發者",
    ),
    "pages_settings_about_disagree_and_exit":
        MessageLookupByLibrary.simpleMessage("不同意並結束"),
    "pages_settings_about_eurl": MessageLookupByLibrary.simpleMessage("EULA"),
    "pages_settings_about_github": MessageLookupByLibrary.simpleMessage(
      "GitHub",
    ),
    "pages_settings_about_open_source_license":
        MessageLookupByLibrary.simpleMessage("開放原始碼授權條款"),
    "pages_settings_about_qa": MessageLookupByLibrary.simpleMessage("Q&A"),
    "pages_settings_appearance_always_turn_on":
        MessageLookupByLibrary.simpleMessage("螢幕恆亮"),
    "pages_settings_appearance_always_turn_on_description":
        MessageLookupByLibrary.simpleMessage("播放期間保持螢幕開啟不自動關閉"),
    "pages_settings_appearance_dark_mode": MessageLookupByLibrary.simpleMessage(
      "深色模式",
    ),
    "pages_settings_appearance_dark_mode_dark":
        MessageLookupByLibrary.simpleMessage("一律深色"),
    "pages_settings_appearance_dark_mode_light":
        MessageLookupByLibrary.simpleMessage("一律淺色"),
    "pages_settings_appearance_dark_mode_system":
        MessageLookupByLibrary.simpleMessage("跟隨系統"),
    "pages_settings_appearance_experimental":
        MessageLookupByLibrary.simpleMessage("實驗性功能"),
    "pages_settings_appearance_global": MessageLookupByLibrary.simpleMessage(
      "全域",
    ),
    "pages_settings_appearance_legacy_ui": MessageLookupByLibrary.simpleMessage(
      "舊版 UI",
    ),
    "pages_settings_appearance_legacy_ui_desc":
        MessageLookupByLibrary.simpleMessage("使用1.0.0及以前版本的舊UI"),
    "pages_settings_appearance_liquid_glass":
        MessageLookupByLibrary.simpleMessage("液態玻璃"),
    "pages_settings_appearance_liquid_glass_desc":
        MessageLookupByLibrary.simpleMessage("使用iOS26液態玻璃設計語言重構UI"),
    "pages_settings_appearance_liquid_glass_low_power":
        MessageLookupByLibrary.simpleMessage("低消耗模式"),
    "pages_settings_appearance_liquid_glass_low_power_desc":
        MessageLookupByLibrary.simpleMessage("降低玻璃效果減少渲染壓力"),
    "pages_settings_appearance_liquid_glass_quality":
        MessageLookupByLibrary.simpleMessage("液態玻璃效果檔位"),
    "pages_settings_appearance_liquid_glass_quality_balanced":
        MessageLookupByLibrary.simpleMessage("均衡（預設）"),
    "pages_settings_appearance_liquid_glass_quality_desc":
        MessageLookupByLibrary.simpleMessage("調整毛玻璃襯底、折射強度與耗電表現"),
    "pages_settings_appearance_liquid_glass_quality_high":
        MessageLookupByLibrary.simpleMessage("高畫質"),
    "pages_settings_appearance_liquid_glass_quality_low":
        MessageLookupByLibrary.simpleMessage("省電"),
    "pages_settings_appearance_monet_active":
        MessageLookupByLibrary.simpleMessage("正在使用系統桌布配色"),
    "pages_settings_appearance_monet_color":
        MessageLookupByLibrary.simpleMessage("動態配色"),
    "pages_settings_appearance_monet_color_desc":
        MessageLookupByLibrary.simpleMessage("依據系統桌布自動調整主題配色"),
    "pages_settings_appearance_monet_disabled_by_glass":
        MessageLookupByLibrary.simpleMessage("液態玻璃啟用時已停用"),
    "pages_settings_appearance_music_player_mode":
        MessageLookupByLibrary.simpleMessage("音樂播放器樣式"),
    "pages_settings_appearance_music_player_mode_desc":
        MessageLookupByLibrary.simpleMessage(
          "將探索頁面切換為音樂與 Podcast 播放器排版，同時保留 Bilibili 頻道",
        ),
    "pages_settings_appearance_pages": MessageLookupByLibrary.simpleMessage(
      "頁面",
    ),
    "pages_settings_appearance_pickup_color":
        MessageLookupByLibrary.simpleMessage("選取顏色"),
    "pages_settings_appearance_player": MessageLookupByLibrary.simpleMessage(
      "播放器",
    ),
    "pages_settings_appearance_player_background":
        MessageLookupByLibrary.simpleMessage("播放器背景"),
    "pages_settings_appearance_player_background_blur":
        MessageLookupByLibrary.simpleMessage("模糊"),
    "pages_settings_appearance_player_background_description":
        MessageLookupByLibrary.simpleMessage("選擇播放介面的背景樣式"),
    "pages_settings_appearance_player_background_gaussian_blur":
        MessageLookupByLibrary.simpleMessage("高斯模糊"),
    "pages_settings_appearance_player_background_gradient":
        MessageLookupByLibrary.simpleMessage("漸層"),
    "pages_settings_appearance_player_background_none":
        MessageLookupByLibrary.simpleMessage("無背景"),
    "pages_settings_appearance_startup_page":
        MessageLookupByLibrary.simpleMessage("啟動頁面"),
    "pages_settings_appearance_startup_page_discover":
        MessageLookupByLibrary.simpleMessage("探索"),
    "pages_settings_appearance_startup_page_discover_order":
        MessageLookupByLibrary.simpleMessage("探索頁面排序與顯示"),
    "pages_settings_appearance_startup_page_discover_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("是否在探索頁面隱藏此元件？"),
    "pages_settings_appearance_startup_page_discover_order_show_ask":
        MessageLookupByLibrary.simpleMessage("是否在探索頁面顯示此元件？"),
    "pages_settings_appearance_startup_page_library":
        MessageLookupByLibrary.simpleMessage("音樂庫"),
    "pages_settings_appearance_startup_page_library_order":
        MessageLookupByLibrary.simpleMessage("音樂庫頁面排序與顯示"),
    "pages_settings_appearance_startup_page_library_order_collection":
        MessageLookupByLibrary.simpleMessage("合集"),
    "pages_settings_appearance_startup_page_library_order_folder":
        MessageLookupByLibrary.simpleMessage("收藏夾"),
    "pages_settings_appearance_startup_page_library_order_hide":
        MessageLookupByLibrary.simpleMessage("隱藏元件"),
    "pages_settings_appearance_startup_page_library_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("是否在音樂庫隱藏此元件？"),
    "pages_settings_appearance_startup_page_library_order_show":
        MessageLookupByLibrary.simpleMessage("顯示元件"),
    "pages_settings_appearance_startup_page_library_order_show_ask":
        MessageLookupByLibrary.simpleMessage("是否在音樂庫顯示此元件？"),
    "pages_settings_appearance_startup_page_library_order_songlist":
        MessageLookupByLibrary.simpleMessage("本機歌單"),
    "pages_settings_appearance_theme_color":
        MessageLookupByLibrary.simpleMessage("主題顏色"),
    "pages_settings_appearance_track_list_style":
        MessageLookupByLibrary.simpleMessage("曲目清單樣式"),
    "pages_settings_appearance_track_list_style_card":
        MessageLookupByLibrary.simpleMessage("卡片清單"),
    "pages_settings_appearance_track_list_style_grid":
        MessageLookupByLibrary.simpleMessage("卡片格狀"),
    "pages_settings_appearance_track_list_style_seamless":
        MessageLookupByLibrary.simpleMessage("無縫清單"),
    "pages_settings_tag_about": MessageLookupByLibrary.simpleMessage("關於"),
    "pages_settings_tag_appearance": MessageLookupByLibrary.simpleMessage("外觀"),
    "pages_settings_tag_download": MessageLookupByLibrary.simpleMessage("下載"),
    "pages_settings_tag_download_cache_clear_cache":
        MessageLookupByLibrary.simpleMessage("清除音樂快取"),
    "pages_settings_tag_download_cache_clear_cache_cleared":
        MessageLookupByLibrary.simpleMessage("快取已清除"),
    "pages_settings_tag_download_cache_clear_cache_description":
        MessageLookupByLibrary.simpleMessage("刪除所有快取曲目並重設統計？"),
    "pages_settings_tag_download_cache_used":
        MessageLookupByLibrary.simpleMessage("已使用"),
    "pages_settings_tag_download_clear": MessageLookupByLibrary.simpleMessage(
      "清除全部下載",
    ),
    "pages_settings_tag_download_default_quality":
        MessageLookupByLibrary.simpleMessage("預設下載音質"),
    "pages_settings_tag_download_download_clear_downloaded":
        MessageLookupByLibrary.simpleMessage("清除全部下載"),
    "pages_settings_tag_download_download_clear_downloaded_cleared":
        MessageLookupByLibrary.simpleMessage("已清除所有下載"),
    "pages_settings_tag_download_download_clear_downloaded_description":
        MessageLookupByLibrary.simpleMessage("刪除所有已下載曲目？此操作無法復原。"),
    "pages_settings_tag_download_other_cache_cannot_less_than_10":
        MessageLookupByLibrary.simpleMessage("快取大小不可小於 10MB"),
    "pages_settings_tag_download_other_cache_clean_cleaned":
        MessageLookupByLibrary.simpleMessage("已清除"),
    "pages_settings_tag_download_other_cache_clean_description_dialog":
        MessageLookupByLibrary.simpleMessage("清除圖片與頁面快取？"),
    "pages_settings_tag_download_other_cache_clean_dialog":
        MessageLookupByLibrary.simpleMessage("清除其他快取"),
    "pages_settings_tag_download_other_limitation_description":
        MessageLookupByLibrary.simpleMessage("圖片、狀態與資料庫快取"),
    "pages_settings_tag_download_other_limitation_title":
        MessageLookupByLibrary.simpleMessage("其他快取上限"),
    "pages_settings_tag_download_other_set_limitation_dialog_title":
        MessageLookupByLibrary.simpleMessage("設定其他快取上限"),
    "pages_settings_tag_download_other_set_limitation_min":
        MessageLookupByLibrary.simpleMessage("最小值"),
    "pages_settings_tag_download_other_title":
        MessageLookupByLibrary.simpleMessage("其他快取"),
    "pages_settings_tag_download_performance":
        MessageLookupByLibrary.simpleMessage("效能與下載"),
    "pages_settings_tag_download_performance_cache":
        MessageLookupByLibrary.simpleMessage("快取"),
    "pages_settings_tag_download_performance_cache_limit":
        MessageLookupByLibrary.simpleMessage("快取空間上限"),
    "pages_settings_tag_download_performance_cache_limit_description":
        MessageLookupByLibrary.simpleMessage("快取可減少網路流量消耗"),
    "pages_settings_tag_general": MessageLookupByLibrary.simpleMessage("一般"),
    "pages_settings_tag_general_development":
        MessageLookupByLibrary.simpleMessage("開發人員選項"),
    "pages_settings_tag_general_development_debug":
        MessageLookupByLibrary.simpleMessage("偵錯模式"),
    "pages_settings_tag_general_development_enable_alert":
        MessageLookupByLibrary.simpleMessage(
          "開啟偵錯模式會將日誌輸出至主控台，內容可能包含敏感資訊。請僅於測試環境或需要匯出日誌回報錯誤時啟用。",
        ),
    "pages_settings_tag_general_development_enabled_toast":
        MessageLookupByLibrary.simpleMessage("已開啟偵錯模式，建議重新啟動應用程式以使主控台輸出生效。"),
    "pages_settings_tag_general_development_log_export":
        MessageLookupByLibrary.simpleMessage("匯出日誌"),
    "pages_settings_tag_general_development_log_level":
        MessageLookupByLibrary.simpleMessage("日誌等級"),
    "pages_settings_tag_general_development_log_level_debug":
        MessageLookupByLibrary.simpleMessage("偵錯"),
    "pages_settings_tag_general_development_log_level_error":
        MessageLookupByLibrary.simpleMessage("錯誤"),
    "pages_settings_tag_general_development_log_level_info":
        MessageLookupByLibrary.simpleMessage("資訊"),
    "pages_settings_tag_general_development_log_level_verbose":
        MessageLookupByLibrary.simpleMessage("詳細"),
    "pages_settings_tag_general_development_log_level_warning":
        MessageLookupByLibrary.simpleMessage("警告"),
    "pages_settings_tag_general_global": MessageLookupByLibrary.simpleMessage(
      "全域",
    ),
    "pages_settings_tag_general_global_language":
        MessageLookupByLibrary.simpleMessage("語言"),
    "pages_settings_tag_general_global_language_system":
        MessageLookupByLibrary.simpleMessage("跟隨系統"),
    "pages_settings_tag_general_initial": MessageLookupByLibrary.simpleMessage(
      "初始化",
    ),
    "pages_settings_tag_general_initial_reset_app":
        MessageLookupByLibrary.simpleMessage("重設應用程式"),
    "pages_settings_tag_general_initial_reset_app_alert_message":
        MessageLookupByLibrary.simpleMessage("清空所有資料與設定並重啟應用？"),
    "pages_settings_tag_general_initial_reset_settings":
        MessageLookupByLibrary.simpleMessage("重設設定"),
    "pages_settings_tag_general_initial_reset_settings_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "確定要將設定重設為預設值嗎？\n（帳號登入狀態與本機歌單不會被清除）",
        ),
    "pages_settings_tag_general_update": MessageLookupByLibrary.simpleMessage(
      "更新",
    ),
    "pages_settings_tag_general_update_auto_check":
        MessageLookupByLibrary.simpleMessage("自動檢查更新"),
    "pages_settings_tag_general_update_check_beta":
        MessageLookupByLibrary.simpleMessage("檢查測試版更新"),
    "pages_settings_tag_network": MessageLookupByLibrary.simpleMessage("網路"),
    "pages_settings_tag_network_interface_request":
        MessageLookupByLibrary.simpleMessage("API 請求"),
    "pages_settings_tag_network_interface_request_retry":
        MessageLookupByLibrary.simpleMessage("重試次數"),
    "pages_settings_tag_network_interface_request_retry_description":
        MessageLookupByLibrary.simpleMessage("網路錯誤或解析失敗時的重試次數"),
    "pages_settings_tag_network_play_history":
        MessageLookupByLibrary.simpleMessage("觀看紀錄"),
    "pages_settings_tag_network_play_history_location":
        MessageLookupByLibrary.simpleMessage("同步線上觀看進度"),
    "pages_settings_tag_network_play_history_location_description":
        MessageLookupByLibrary.simpleMessage("從雲端歷史恢復進度"),
    "pages_settings_tag_network_play_history_report":
        MessageLookupByLibrary.simpleMessage("回報觀看紀錄"),
    "pages_settings_tag_network_play_history_report_delay":
        MessageLookupByLibrary.simpleMessage("回報延遲"),
    "pages_settings_tag_network_play_history_report_delay_description":
        MessageLookupByLibrary.simpleMessage("播放開始後延遲上報進度"),
    "pages_settings_tag_network_play_history_report_description":
        MessageLookupByLibrary.simpleMessage("將播放紀錄同步至 Bilibili"),
    "pages_settings_tag_network_request_delay":
        MessageLookupByLibrary.simpleMessage("請求延遲"),
    "pages_settings_tag_network_request_delay_description":
        MessageLookupByLibrary.simpleMessage("降低遭存取限制的風險"),
    "pages_settings_tag_player": MessageLookupByLibrary.simpleMessage("播放"),
    "pages_settings_tag_player_auto_next": MessageLookupByLibrary.simpleMessage(
      "自動連播",
    ),
    "pages_settings_tag_player_auto_next_suggest":
        MessageLookupByLibrary.simpleMessage("推薦連播"),
    "pages_settings_tag_player_auto_next_suggest_description":
        MessageLookupByLibrary.simpleMessage("切歌時自動載入推薦列表"),
    "pages_settings_tag_player_auto_next_suggest_dialog_msg":
        MessageLookupByLibrary.simpleMessage(
          "若啟用推薦連播，切換至下一部影片時將自動取得推薦影片並取代目前的播放清單。\n\n此功能與循環模式互斥，啟用後將會停用循環模式並接管播放清單。",
        ),
    "pages_settings_tag_player_codec": MessageLookupByLibrary.simpleMessage(
      "解碼",
    ),
    "pages_settings_tag_player_codec_clear_unavailable":
        MessageLookupByLibrary.simpleMessage("自動略過無法播放的資源"),
    "pages_settings_tag_player_codec_clear_unavailable_description":
        MessageLookupByLibrary.simpleMessage("自動跳過並清理無效資源"),
    "pages_settings_tag_player_codec_online_default_quality":
        MessageLookupByLibrary.simpleMessage("預設線上播放音質"),
    "pages_settings_tag_player_comment": MessageLookupByLibrary.simpleMessage(
      "留言",
    ),
    "pages_settings_tag_player_comment_description":
        MessageLookupByLibrary.simpleMessage("在影片詳細資訊頁面中顯示留言區"),
    "pages_settings_tag_player_comment_title":
        MessageLookupByLibrary.simpleMessage("顯示留言區"),
    "pages_settings_tag_player_control": MessageLookupByLibrary.simpleMessage(
      "控制",
    ),
    "pages_settings_tag_player_control_auto_play":
        MessageLookupByLibrary.simpleMessage("自動播放"),
    "pages_settings_tag_player_control_auto_play_description":
        MessageLookupByLibrary.simpleMessage("退出時若正在播放，啟動後繼續"),
    "pages_settings_tag_player_control_quick_play":
        MessageLookupByLibrary.simpleMessage("快速播放"),
    "pages_settings_tag_player_control_quick_play_description":
        MessageLookupByLibrary.simpleMessage("點擊曲目直接播放"),
    "pages_settings_tag_player_control_quick_playlist_replace":
        MessageLookupByLibrary.simpleMessage("快速取代播放清單"),
    "pages_settings_tag_player_control_quick_playlist_replace_description":
        MessageLookupByLibrary.simpleMessage("跳過替換列表確認彈窗"),
    "pages_settings_tag_player_control_save_progress":
        MessageLookupByLibrary.simpleMessage("儲存播放進度"),
    "pages_settings_tag_player_control_save_progress_description":
        MessageLookupByLibrary.simpleMessage("重啟後恢復上次播放進度"),
    "pages_settings_tag_search": MessageLookupByLibrary.simpleMessage("搜尋"),
    "pages_settings_tag_search_local_history":
        MessageLookupByLibrary.simpleMessage("本機搜尋紀錄"),
    "pages_settings_tag_search_local_history_limit":
        MessageLookupByLibrary.simpleMessage("搜尋紀錄保留上限"),
    "pages_settings_tag_search_local_history_limit_now":
        MessageLookupByLibrary.simpleMessage("目前上限"),
    "pages_settings_tag_search_suggest": MessageLookupByLibrary.simpleMessage(
      "搜尋建議",
    ),
    "pages_settings_tag_search_suggest_hint":
        MessageLookupByLibrary.simpleMessage("輸入時顯示關聯建議"),
    "pages_settings_tag_search_suggest_title":
        MessageLookupByLibrary.simpleMessage("顯示搜尋建議"),
    "pages_settings_tag_security": MessageLookupByLibrary.simpleMessage("安全性"),
    "pages_settings_tag_security_biometrics":
        MessageLookupByLibrary.simpleMessage("生物辨識"),
    "pages_settings_tag_security_biometrics_windows_inapplicable":
        MessageLookupByLibrary.simpleMessage("Windows 平台不適用"),
    "pages_settings_tag_security_hide_in_task":
        MessageLookupByLibrary.simpleMessage("多工檢視時模糊畫面"),
    "pages_settings_tag_security_lock": MessageLookupByLibrary.simpleMessage(
      "鎖定",
    ),
    "pages_settings_tag_security_lock_delay":
        MessageLookupByLibrary.simpleMessage("鎖定延遲"),
    "pages_settings_tag_security_lock_delay_custom_input":
        MessageLookupByLibrary.simpleMessage("輸入分鐘數"),
    "pages_settings_tag_security_lock_delay_everytime":
        MessageLookupByLibrary.simpleMessage("每次切換"),
    "pages_tag_discover": MessageLookupByLibrary.simpleMessage("探索"),
    "pages_tag_library": MessageLookupByLibrary.simpleMessage("音樂庫"),
    "pages_tag_settings": MessageLookupByLibrary.simpleMessage("設定"),
    "play_control_mode_loop": MessageLookupByLibrary.simpleMessage("清單循環"),
    "play_control_mode_random_continue": MessageLookupByLibrary.simpleMessage(
      "推薦連播",
    ),
    "play_control_mode_sequence": MessageLookupByLibrary.simpleMessage("順序播放"),
    "play_control_mode_shuffle": MessageLookupByLibrary.simpleMessage("隨機播放"),
    "play_control_mode_single": MessageLookupByLibrary.simpleMessage("單曲循環"),
    "play_control_mode_timer_stop": MessageLookupByLibrary.simpleMessage(
      "定時停止",
    ),
    "play_control_next": MessageLookupByLibrary.simpleMessage("下一首"),
    "play_control_pause": MessageLookupByLibrary.simpleMessage("暫停"),
    "play_control_previous": MessageLookupByLibrary.simpleMessage("上一首"),
    "play_control_resume": MessageLookupByLibrary.simpleMessage("繼續播放"),
    "play_control_stop": MessageLookupByLibrary.simpleMessage("停止"),
    "player_confirm_cancel_timer": MessageLookupByLibrary.simpleMessage(
      "是否關閉定時器？",
    ),
    "sb_about": MessageLookupByLibrary.simpleMessage("關於小電視空降助手"),
    "sb_advanced_section": MessageLookupByLibrary.simpleMessage("進階設定"),
    "sb_categories_section": MessageLookupByLibrary.simpleMessage("片段類型與行為"),
    "sb_category_update_failed": MessageLookupByLibrary.simpleMessage("修改類別失敗"),
    "sb_category_updated": MessageLookupByLibrary.simpleMessage("修改類別成功"),
    "sb_change_category": MessageLookupByLibrary.simpleMessage("變更類別"),
    "sb_choose_action": MessageLookupByLibrary.simpleMessage("選擇行為"),
    "sb_downvote": MessageLookupByLibrary.simpleMessage("反對票"),
    "sb_enable": MessageLookupByLibrary.simpleMessage("啟用小電視空降助手"),
    "sb_enable_desc": MessageLookupByLibrary.simpleMessage("自動跳過贊助、片頭片尾等片段"),
    "sb_input_seconds": MessageLookupByLibrary.simpleMessage("輸入秒數"),
    "sb_jump_to_segment": MessageLookupByLibrary.simpleMessage("跳至此片段"),
    "sb_min_duration": MessageLookupByLibrary.simpleMessage("最短片段時長"),
    "sb_min_duration_desc": MessageLookupByLibrary.simpleMessage("忽略短於此時長的片段"),
    "sb_no_segments": MessageLookupByLibrary.simpleMessage("目前曲目無空降片段資料"),
    "sb_not_generated": MessageLookupByLibrary.simpleMessage("未產生"),
    "sb_random": MessageLookupByLibrary.simpleMessage("隨機"),
    "sb_reset_categories": MessageLookupByLibrary.simpleMessage("恢復分類預設設定"),
    "sb_reset_categories_done": MessageLookupByLibrary.simpleMessage(
      "已恢復預設跳過設定",
    ),
    "sb_segment_info": MessageLookupByLibrary.simpleMessage("空降片段資訊"),
    "sb_select_new_category": MessageLookupByLibrary.simpleMessage("選擇新類別"),
    "sb_server_status": MessageLookupByLibrary.simpleMessage("伺服器狀態"),
    "sb_server_status_desc": MessageLookupByLibrary.simpleMessage("點擊測試伺服器連線"),
    "sb_server_url": MessageLookupByLibrary.simpleMessage("伺服器位址"),
    "sb_set_color_title": m10,
    "sb_settings": MessageLookupByLibrary.simpleMessage("空降助手詳細設定"),
    "sb_settings_desc": MessageLookupByLibrary.simpleMessage("設定跳過行為、類別、顏色與統計"),
    "sb_show_skip_toast": MessageLookupByLibrary.simpleMessage("顯示跳過提示"),
    "sb_show_skip_toast_desc": MessageLookupByLibrary.simpleMessage(
      "自動跳過時彈出提示",
    ),
    "sb_skip_prompt": m11,
    "sb_skip_segment": MessageLookupByLibrary.simpleMessage("跳過此片段"),
    "sb_status_checking": MessageLookupByLibrary.simpleMessage("檢測中..."),
    "sb_status_error": MessageLookupByLibrary.simpleMessage("異常"),
    "sb_status_ok": MessageLookupByLibrary.simpleMessage("正常"),
    "sb_title": MessageLookupByLibrary.simpleMessage("小電視空降助手"),
    "sb_track_skip_count": MessageLookupByLibrary.simpleMessage("跳過次數統計"),
    "sb_track_skip_count_desc": MessageLookupByLibrary.simpleMessage(
      "向伺服器發送跳過統計",
    ),
    "sb_upvote": MessageLookupByLibrary.simpleMessage("贊成票"),
    "sb_user_id": MessageLookupByLibrary.simpleMessage("使用者 ID"),
    "sb_user_id_hint": MessageLookupByLibrary.simpleMessage("至少 30 個字元"),
    "sb_user_id_min_error": MessageLookupByLibrary.simpleMessage(
      "使用者 ID 至少需要 30 個字元",
    ),
    "sb_user_stats": MessageLookupByLibrary.simpleMessage("您的貢獻與統計"),
    "sb_user_stats_loading": MessageLookupByLibrary.simpleMessage(
      "正在載入統計資料...",
    ),
    "sb_user_stats_tap": MessageLookupByLibrary.simpleMessage("點擊取得貢獻資訊"),
    "sb_vote_failed": MessageLookupByLibrary.simpleMessage("投票失敗"),
    "sb_vote_success": MessageLookupByLibrary.simpleMessage("投票成功"),
    "sb_vote_title": m12,
    "sheet_option_append_to_end": MessageLookupByLibrary.simpleMessage(
      "加入至清單尾端",
    ),
    "sheet_option_insert_after": MessageLookupByLibrary.simpleMessage(
      "插入至目前曲目後方",
    ),
    "sheet_option_insert_after_and_play": MessageLookupByLibrary.simpleMessage(
      "插入至目前曲目後方並立即播放",
    ),
    "sheet_option_replace_by_single_song": MessageLookupByLibrary.simpleMessage(
      "以此曲目取代播放清單",
    ),
    "sheet_option_replace_play_list_by_song_list":
        MessageLookupByLibrary.simpleMessage("以目前清單取代播放清單並播放"),
    "subtitle_none_available": MessageLookupByLibrary.simpleMessage("沒有可切換的字幕"),
    "subtitle_switch_title": MessageLookupByLibrary.simpleMessage("切換字幕"),
    "subtitle_type_ai": MessageLookupByLibrary.simpleMessage("AI"),
    "subtitle_type_ai_summary": MessageLookupByLibrary.simpleMessage("AI 摘要"),
    "subtitle_type_manual": MessageLookupByLibrary.simpleMessage("人工"),
    "time_day": MessageLookupByLibrary.simpleMessage("天"),
    "time_hour": MessageLookupByLibrary.simpleMessage("小時"),
    "time_minute": MessageLookupByLibrary.simpleMessage("分"),
    "time_second": MessageLookupByLibrary.simpleMessage("秒"),
    "util_audio_quality_dolby": MessageLookupByLibrary.simpleMessage("杜比全景聲"),
    "util_audio_quality_dolby_detail": MessageLookupByLibrary.simpleMessage(
      "杜比全景聲 (大會員)",
    ),
    "util_audio_quality_high": MessageLookupByLibrary.simpleMessage("高音質"),
    "util_audio_quality_high_detail": MessageLookupByLibrary.simpleMessage(
      "高音質 (192k)",
    ),
    "util_audio_quality_hires": MessageLookupByLibrary.simpleMessage(
      "Hi-Res 無損",
    ),
    "util_audio_quality_hires_detail": MessageLookupByLibrary.simpleMessage(
      "Hi-Res 無損 (大會員)",
    ),
    "util_audio_quality_low": MessageLookupByLibrary.simpleMessage("低音質"),
    "util_audio_quality_low_detail": MessageLookupByLibrary.simpleMessage(
      "低音質 (64k)",
    ),
    "util_audio_quality_middle": MessageLookupByLibrary.simpleMessage("標準音質"),
    "util_audio_quality_middle_detail": MessageLookupByLibrary.simpleMessage(
      "標準音質 (132K)",
    ),
    "util_scheme_launch_fail": MessageLookupByLibrary.simpleMessage("無法開啟連結"),
    "util_update_already_newest": MessageLookupByLibrary.simpleMessage(
      "目前已是最新版本",
    ),
    "util_update_checking": MessageLookupByLibrary.simpleMessage("正在檢查更新..."),
    "video_detail_added_to_queue_count": m13,
    "video_detail_download_all_confirm": m14,
    "video_detail_download_all_parts": MessageLookupByLibrary.simpleMessage(
      "下載全部分P",
    ),
    "video_detail_download_all_tracks": MessageLookupByLibrary.simpleMessage(
      "下載全部曲目",
    ),
    "video_detail_download_parts_title": m15,
    "video_detail_download_selected_count": m16,
    "video_detail_select_parts_hint": MessageLookupByLibrary.simpleMessage(
      "請選擇分P",
    ),
    "weight_login_cookie": MessageLookupByLibrary.simpleMessage("Cookie 登入"),
    "weight_login_cookie_hint": MessageLookupByLibrary.simpleMessage(
      "請從瀏覽器複製完整的 Cookie 字串並貼上至下方。",
    ),
    "weight_login_cookie_tips": MessageLookupByLibrary.simpleMessage(
      "手動輸入 Cookie",
    ),
    "weight_login_logout": MessageLookupByLibrary.simpleMessage("登出"),
    "weight_login_manual_confirm": MessageLookupByLibrary.simpleMessage("確認登入"),
    "weight_login_over": MessageLookupByLibrary.simpleMessage("已登入，盡情享受音樂吧！"),
    "weight_login_qr_expired": MessageLookupByLibrary.simpleMessage(
      "QR Code 已過期",
    ),
    "weight_login_refresh_qr": MessageLookupByLibrary.simpleMessage(
      "重新整理 QR Code",
    ),
    "weight_login_scan_confirm": MessageLookupByLibrary.simpleMessage(
      "掃描成功，請於手機上確認登入",
    ),
    "weight_login_scan_qr": MessageLookupByLibrary.simpleMessage(
      "掃描 QR Code 登入",
    ),
    "weight_login_screenshoot_to_qr_hint": MessageLookupByLibrary.simpleMessage(
      "請螢幕截圖並使用 Bilibili App 掃描登入",
    ),
    "weight_login_web_httponly_warning": MessageLookupByLibrary.simpleMessage(
      "登入已驗證，但無法取得完整的 Cookie。請改用 Cookie 登入或掃描 QR Code 登入。",
    ),
    "weight_login_web_login": MessageLookupByLibrary.simpleMessage("網頁登入"),
    "weight_login_web_login_button": MessageLookupByLibrary.simpleMessage(
      "點擊登入",
    ),
    "weight_login_web_login_hint": MessageLookupByLibrary.simpleMessage(
      "點擊按鈕以開啟網頁進行登入",
    ),
    "weight_login_web_no_cookie": MessageLookupByLibrary.simpleMessage(
      "找不到 Cookie，請確認您已完成登入",
    ),
    "weight_login_web_no_login_info": MessageLookupByLibrary.simpleMessage(
      "找不到登入資訊，請確認您已完成登入",
    ),
    "weight_login_web_not_supported": MessageLookupByLibrary.simpleMessage(
      "此平台不支援網頁登入",
    ),
    "weight_login_welcome_back": MessageLookupByLibrary.simpleMessage("歡迎回來"),
    "weight_play_control_label_switch_paly_mode":
        MessageLookupByLibrary.simpleMessage("切換播放模式"),
    "weight_play_list_label_confirm_clean_message":
        MessageLookupByLibrary.simpleMessage("確定要清除目前的播放清單嗎？"),
    "weight_play_list_label_confirm_clean_playlist_title":
        MessageLookupByLibrary.simpleMessage("清除播放清單"),
    "weight_play_list_label_name": MessageLookupByLibrary.simpleMessage("播放清單"),
    "weight_player_audio_quilty_default": MessageLookupByLibrary.simpleMessage(
      "預設音質",
    ),
    "weight_player_audio_quilty_for_this": MessageLookupByLibrary.simpleMessage(
      "可用音質",
    ),
    "weight_player_audio_quilty_for_this_message":
        MessageLookupByLibrary.simpleMessage("可用音質取決於帳號與音源；已下載曲目僅保留下載音質。"),
    "weight_player_audio_quilty_for_this_using":
        MessageLookupByLibrary.simpleMessage("目前使用"),
    "weight_player_audio_quilty_no_available":
        MessageLookupByLibrary.simpleMessage("無可用的音質資訊"),
    "weight_player_loading_danmuku": MessageLookupByLibrary.simpleMessage(
      "彈幕載入中...",
    ),
    "weight_player_no_danmuku": MessageLookupByLibrary.simpleMessage("尚無彈幕"),
    "weight_player_no_user_fetched": MessageLookupByLibrary.simpleMessage(
      "無法取得使用者資訊",
    ),
    "weight_player_no_video_fetched": MessageLookupByLibrary.simpleMessage(
      "無法取得影片資訊",
    ),
    "weight_player_saved_as_local": MessageLookupByLibrary.simpleMessage(
      "已儲存為本機歌單",
    ),
    "weight_player_saved_as_local_playlist":
        MessageLookupByLibrary.simpleMessage("儲存為本機歌單"),
    "weight_player_select_speed": MessageLookupByLibrary.simpleMessage(
      "選擇播放速度",
    ),
    "weight_player_stop_timer": MessageLookupByLibrary.simpleMessage("關閉計時器"),
    "weight_player_timer_custom": MessageLookupByLibrary.simpleMessage("自訂計時器"),
    "weight_player_timer_discount_stop": MessageLookupByLibrary.simpleMessage(
      "倒數計時",
    ),
    "weight_player_timer_over_at": MessageLookupByLibrary.simpleMessage(
      "（播畢後）",
    ),
    "weight_player_timer_over_discount": MessageLookupByLibrary.simpleMessage(
      "距離定時停止還有",
    ),
    "weight_player_timer_select_time": MessageLookupByLibrary.simpleMessage(
      "選擇時間",
    ),
    "weight_player_timer_stop_at": MessageLookupByLibrary.simpleMessage("停止時間"),
    "weight_player_timer_stop_at_end": MessageLookupByLibrary.simpleMessage(
      "播畢目前曲目後停止",
    ),
    "weight_player_timer_stop_at_end_message":
        MessageLookupByLibrary.simpleMessage("將於目前曲目播畢後停止播放"),
    "weight_player_timer_timestamp_stop": MessageLookupByLibrary.simpleMessage(
      "指定時間",
    ),
    "weight_search_label_confirm_clean_history_message":
        MessageLookupByLibrary.simpleMessage("確定要清除搜尋紀錄嗎？"),
    "weight_search_label_serach_history": MessageLookupByLibrary.simpleMessage(
      "搜尋紀錄",
    ),
    "weight_song_list_add_to_list": MessageLookupByLibrary.simpleMessage(
      "新增至歌單",
    ),
    "weight_song_list_add_to_local": MessageLookupByLibrary.simpleMessage(
      "新增至本機歌單",
    ),
    "weight_song_list_added_to_list": MessageLookupByLibrary.simpleMessage(
      "已新增至歌單",
    ),
    "weight_song_list_new_list": MessageLookupByLibrary.simpleMessage("新增歌單"),
    "weight_song_list_rename_add": MessageLookupByLibrary.simpleMessage(
      "於本機重新命名",
    ),
    "weight_update_from": MessageLookupByLibrary.simpleMessage("來源"),
    "weight_update_ignore_this_version": MessageLookupByLibrary.simpleMessage(
      "略過此版本",
    ),
    "weight_update_ignore_this_version_message":
        MessageLookupByLibrary.simpleMessage("確定要略過此版本更新嗎？"),
    "weight_update_new_version_found": MessageLookupByLibrary.simpleMessage(
      "發現新版本",
    ),
    "weight_update_release_version": MessageLookupByLibrary.simpleMessage(
      "正式版",
    ),
    "weight_update_test_version": MessageLookupByLibrary.simpleMessage("測試版"),
    "weight_user_space_annual_vip": MessageLookupByLibrary.simpleMessage(
      "年度大會員",
    ),
    "weight_user_space_created_favourite_folder":
        MessageLookupByLibrary.simpleMessage("建立的收藏夾"),
    "weight_user_space_logout_conntent": MessageLookupByLibrary.simpleMessage(
      "確定要登出嗎？",
    ),
    "weight_user_space_logout_title": MessageLookupByLibrary.simpleMessage(
      "登出",
    ),
    "weight_user_space_most_play": MessageLookupByLibrary.simpleMessage("最多播放"),
    "weight_user_space_newest": MessageLookupByLibrary.simpleMessage("最新發佈"),
    "weight_user_space_no_favourite_folder":
        MessageLookupByLibrary.simpleMessage("尚無收藏夾"),
    "weight_user_space_no_public_connection":
        MessageLookupByLibrary.simpleMessage("尚無公開的合集"),
    "weight_user_space_normal": MessageLookupByLibrary.simpleMessage("一般使用者"),
    "weight_user_space_subscribe_favourite_folder":
        MessageLookupByLibrary.simpleMessage("追蹤的收藏夾與合集"),
    "weight_user_space_vip": MessageLookupByLibrary.simpleMessage("大會員"),
    "weight_video_detail_added_to_download_queue":
        MessageLookupByLibrary.simpleMessage("已加入下載佇列"),
    "weight_video_detail_cannot_load_detail":
        MessageLookupByLibrary.simpleMessage("無法載入影片詳細資訊"),
    "weight_video_detail_contants": MessageLookupByLibrary.simpleMessage("個項目"),
    "weight_video_detail_download_confirm_message":
        MessageLookupByLibrary.simpleMessage("確定要下載此曲目嗎？"),
    "weight_video_detail_download_downloaded":
        MessageLookupByLibrary.simpleMessage("已下載"),
    "weight_video_detail_enable_auto_continue_message":
        MessageLookupByLibrary.simpleMessage("切歌時自動取得推薦並接管播放清單（開啟後將停用循環模式）。"),
    "weight_video_detail_enable_auto_continue_title":
        MessageLookupByLibrary.simpleMessage("啟用推薦連播"),
    "weight_video_detail_more_comments": MessageLookupByLibrary.simpleMessage(
      "更多回覆 >",
    ),
    "weight_video_detail_please_login_first":
        MessageLookupByLibrary.simpleMessage("請先登入"),
    "weight_video_detail_replace_by_this_collection_recommend_alert":
        MessageLookupByLibrary.simpleMessage(
          "\n\n注意：目前已經啟用「推薦連播」，合集播放將會被打斷。若想完整播放此合集，請先關閉推薦連播。",
        ),
    "weight_video_detail_replace_by_this_collection_title":
        MessageLookupByLibrary.simpleMessage("確定要以此合集取代目前的播放清單嗎？"),
  };
}
