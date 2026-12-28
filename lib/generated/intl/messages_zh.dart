// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh locale. All the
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
  String get localeName => 'zh';

  static String m0(count) => "已屏蔽发送者 (${count})";

  static String m1(count) => "已同步 ${count} 条云端规则";

  static String m2(count) => "播放全部 (${count})";

  static String m3(count) => "${count}播放";

  static String m4(count) => "${count}万播放";

  static String m5(title) => "当前没有${title}，请前往Bilibili创建";

  static String m6(title) => "确定要将 \"${title}\" 克隆成本地歌单吗？";

  static String m7(error) => "克隆失败: ${error}";

  static String m8(title) => "确定要将 \"${title}\" 从此收藏夹移除吗？";

  static String m9(title) => "确定要删除歌单 \"${title}\" 吗？";

  static String m10(category) => "设置颜色 - ${category}";

  static String m11(category) => "跳过: ${category}";

  static String m12(category) => "投票与修正 - ${category}";

  static String m13(count) => "已添加 ${count} 项到下载队列";

  static String m14(count) => "确定要下载全部 ${count} 项吗？";

  static String m15(selected, total) => "下载分P (${selected}/${total})";

  static String m16(count) => "下载选中 (${count})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "collection_replace_ordered": MessageLookupByLibrary.simpleMessage(
      "顺序替换当前播放列表",
    ),
    "collection_replaced_ordered": MessageLookupByLibrary.simpleMessage(
      "已顺序替换播放列表并开启列表循环",
    ),
    "collection_save_local_parts": MessageLookupByLibrary.simpleMessage(
      "保存到本地分P",
    ),
    "collection_saved_locally": MessageLookupByLibrary.simpleMessage(
      "已保存分P合集到本地",
    ),
    "collection_update_local_parts": MessageLookupByLibrary.simpleMessage(
      "更新本地分P",
    ),
    "common_add": MessageLookupByLibrary.simpleMessage("添加"),
    "common_ai_subtitle": MessageLookupByLibrary.simpleMessage("AI/字幕"),
    "common_alert": MessageLookupByLibrary.simpleMessage("警告"),
    "common_at_bottom": MessageLookupByLibrary.simpleMessage("到底了"),
    "common_audio_quality": MessageLookupByLibrary.simpleMessage("音质"),
    "common_audio_speed": MessageLookupByLibrary.simpleMessage("倍速"),
    "common_author": MessageLookupByLibrary.simpleMessage("UtopiaXC"),
    "common_cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "common_clean": MessageLookupByLibrary.simpleMessage("清空"),
    "common_clone": MessageLookupByLibrary.simpleMessage("克隆"),
    "common_close": MessageLookupByLibrary.simpleMessage("关闭"),
    "common_collection": MessageLookupByLibrary.simpleMessage("合集"),
    "common_collection_and_parts": MessageLookupByLibrary.simpleMessage(
      "合集与分P",
    ),
    "common_comment": MessageLookupByLibrary.simpleMessage("评论"),
    "common_confirm": MessageLookupByLibrary.simpleMessage("确认"),
    "common_confirm_title": MessageLookupByLibrary.simpleMessage("确认"),
    "common_confirm_to": MessageLookupByLibrary.simpleMessage("确定要"),
    "common_confirm_to_end": MessageLookupByLibrary.simpleMessage("吗？"),
    "common_count_of_songs": MessageLookupByLibrary.simpleMessage("首"),
    "common_create": MessageLookupByLibrary.simpleMessage("创建"),
    "common_custom": MessageLookupByLibrary.simpleMessage("自定义"),
    "common_danmuku": MessageLookupByLibrary.simpleMessage("弹幕"),
    "common_deselect_all": MessageLookupByLibrary.simpleMessage("取消全选"),
    "common_detail": MessageLookupByLibrary.simpleMessage("详情"),
    "common_disable": MessageLookupByLibrary.simpleMessage("禁用"),
    "common_done": MessageLookupByLibrary.simpleMessage("完成"),
    "common_download": MessageLookupByLibrary.simpleMessage("下载"),
    "common_downloaded": MessageLookupByLibrary.simpleMessage("已下载"),
    "common_failed": MessageLookupByLibrary.simpleMessage("失败"),
    "common_favourite": MessageLookupByLibrary.simpleMessage("收藏"),
    "common_favourite_folder": MessageLookupByLibrary.simpleMessage("收藏夹"),
    "common_github": MessageLookupByLibrary.simpleMessage("GitHub"),
    "common_history": MessageLookupByLibrary.simpleMessage("历史"),
    "common_int": MessageLookupByLibrary.simpleMessage("整数"),
    "common_intro": MessageLookupByLibrary.simpleMessage("简介"),
    "common_limitation": MessageLookupByLibrary.simpleMessage("上限"),
    "common_load_more": MessageLookupByLibrary.simpleMessage("加载更多"),
    "common_loaded_failed": MessageLookupByLibrary.simpleMessage("加载失败"),
    "common_local_song_list": MessageLookupByLibrary.simpleMessage("本地歌单"),
    "common_lyrics": MessageLookupByLibrary.simpleMessage("字幕"),
    "common_more": MessageLookupByLibrary.simpleMessage("更多"),
    "common_network_error": MessageLookupByLibrary.simpleMessage("网络错误"),
    "common_new_title": MessageLookupByLibrary.simpleMessage("新标题"),
    "common_new_title_input": MessageLookupByLibrary.simpleMessage("请输入标题"),
    "common_no_comment": MessageLookupByLibrary.simpleMessage("无评论"),
    "common_no_data": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "common_no_lyrics": MessageLookupByLibrary.simpleMessage("暂无字幕"),
    "common_no_title": MessageLookupByLibrary.simpleMessage("无标题"),
    "common_no_uploaded": MessageLookupByLibrary.simpleMessage("无投稿"),
    "common_none": MessageLookupByLibrary.simpleMessage("暂无"),
    "common_open_in_bilibili": MessageLookupByLibrary.simpleMessage(
      "在 Bilibili 打开",
    ),
    "common_parts": MessageLookupByLibrary.simpleMessage("分P"),
    "common_play": MessageLookupByLibrary.simpleMessage("播放"),
    "common_play_all": MessageLookupByLibrary.simpleMessage("播放全部"),
    "common_please_input": MessageLookupByLibrary.simpleMessage("请输入"),
    "common_private": MessageLookupByLibrary.simpleMessage("私密"),
    "common_public": MessageLookupByLibrary.simpleMessage("公开"),
    "common_recommend": MessageLookupByLibrary.simpleMessage("推荐"),
    "common_refresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "common_replace": MessageLookupByLibrary.simpleMessage("替换"),
    "common_replace_playlist": MessageLookupByLibrary.simpleMessage("替换播放列表"),
    "common_reset": MessageLookupByLibrary.simpleMessage("重置"),
    "common_retract": MessageLookupByLibrary.simpleMessage("收起"),
    "common_retry": MessageLookupByLibrary.simpleMessage("重试"),
    "common_save_in_bilibili_favourite_folder":
        MessageLookupByLibrary.simpleMessage("添加到 Bilibili 收藏夹"),
    "common_search": MessageLookupByLibrary.simpleMessage("搜索"),
    "common_select_all": MessageLookupByLibrary.simpleMessage("全选"),
    "common_subscribe": MessageLookupByLibrary.simpleMessage("关注"),
    "common_succeed": MessageLookupByLibrary.simpleMessage("成功"),
    "common_tap_to_login": MessageLookupByLibrary.simpleMessage("点击登录"),
    "common_time": MessageLookupByLibrary.simpleMessage("时间"),
    "common_tips": MessageLookupByLibrary.simpleMessage("提示"),
    "common_title": MessageLookupByLibrary.simpleMessage("Utopia Music"),
    "common_under_development": MessageLookupByLibrary.simpleMessage("开发中"),
    "common_unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "common_unsubscribe": MessageLookupByLibrary.simpleMessage("取消关注"),
    "common_uploaded": MessageLookupByLibrary.simpleMessage("投稿"),
    "connection_error_code": MessageLookupByLibrary.simpleMessage("错误码"),
    "connection_error_detail": MessageLookupByLibrary.simpleMessage("详细"),
    "connection_error_login_invalid": MessageLookupByLibrary.simpleMessage(
      "登录失效或受限",
    ),
    "connection_error_login_invalid_description":
        MessageLookupByLibrary.simpleMessage("您的登录状态可能已失效或受到限制。建议重新登录。"),
    "connection_error_message": MessageLookupByLibrary.simpleMessage("信息"),
    "connection_error_update_no_github_connection":
        MessageLookupByLibrary.simpleMessage("当前设备无法连接到GitHub，请检查您的网络环境"),
    "connection_error_update_no_release": MessageLookupByLibrary.simpleMessage(
      "当前仓库没有发布版本",
    ),
    "danmaku_add_keyword_hint": MessageLookupByLibrary.simpleMessage(
      "添加本地屏蔽关键词",
    ),
    "danmaku_block_bottom": MessageLookupByLibrary.simpleMessage("屏蔽底部"),
    "danmaku_block_color": MessageLookupByLibrary.simpleMessage("屏蔽彩色"),
    "danmaku_block_scroll": MessageLookupByLibrary.simpleMessage("屏蔽滚动"),
    "danmaku_block_sender": MessageLookupByLibrary.simpleMessage("屏蔽该发送者"),
    "danmaku_block_text": MessageLookupByLibrary.simpleMessage("屏蔽此弹幕文本"),
    "danmaku_block_top": MessageLookupByLibrary.simpleMessage("屏蔽顶部"),
    "danmaku_blocked_senders_count": m0,
    "danmaku_filter_settings": MessageLookupByLibrary.simpleMessage("弹幕屏蔽设置"),
    "danmaku_filter_title": MessageLookupByLibrary.simpleMessage("弹幕屏蔽与云同步"),
    "danmaku_list_title": MessageLookupByLibrary.simpleMessage("弹幕列表"),
    "danmaku_local_keywords": MessageLookupByLibrary.simpleMessage("本地屏蔽关键词"),
    "danmaku_merge_duplicates": MessageLookupByLibrary.simpleMessage("合并重复弹幕"),
    "danmaku_merge_on_screen": MessageLookupByLibrary.simpleMessage("合并同屏相同弹幕"),
    "danmaku_merge_on_screen_desc": MessageLookupByLibrary.simpleMessage(
      "合并同屏重复弹幕",
    ),
    "danmaku_no_match": MessageLookupByLibrary.simpleMessage("无匹配弹幕"),
    "danmaku_none": MessageLookupByLibrary.simpleMessage("没有弹幕"),
    "danmaku_search_hint": MessageLookupByLibrary.simpleMessage("搜索弹幕内容..."),
    "danmaku_sync_cloud": MessageLookupByLibrary.simpleMessage("同步 B 站云端屏蔽词"),
    "danmaku_sync_cloud_count": m1,
    "danmaku_sync_cloud_desc": MessageLookupByLibrary.simpleMessage(
      "同步账号屏蔽词、正则与用户",
    ),
    "danmaku_sync_cloud_done": MessageLookupByLibrary.simpleMessage(
      "云端弹幕规则已同步",
    ),
    "danmaku_sync_cloud_login_required": MessageLookupByLibrary.simpleMessage(
      "同步失败，请先登录 B 站账号",
    ),
    "danmaku_sync_cloud_now": MessageLookupByLibrary.simpleMessage(
      "立即同步云端屏蔽规则",
    ),
    "desktop_always_on_top": MessageLookupByLibrary.simpleMessage("窗口置顶"),
    "desktop_always_on_top_desc": MessageLookupByLibrary.simpleMessage(
      "保持窗口置顶",
    ),
    "desktop_close_action": MessageLookupByLibrary.simpleMessage("关闭主窗口行为"),
    "desktop_close_action_ask": MessageLookupByLibrary.simpleMessage("每次询问"),
    "desktop_close_action_desc": MessageLookupByLibrary.simpleMessage(
      "点击关闭按钮时的行为",
    ),
    "desktop_close_action_exit": MessageLookupByLibrary.simpleMessage("退出程序"),
    "desktop_close_action_tray": MessageLookupByLibrary.simpleMessage("最小化到托盘"),
    "desktop_context_add_queue": MessageLookupByLibrary.simpleMessage(
      "添加到播放队列",
    ),
    "desktop_context_copied": MessageLookupByLibrary.simpleMessage("已复制链接到剪贴板"),
    "desktop_context_copy_link": MessageLookupByLibrary.simpleMessage(
      "复制 Bilibili 链接",
    ),
    "desktop_context_play_next": MessageLookupByLibrary.simpleMessage("下一首播放"),
    "desktop_context_play_now": MessageLookupByLibrary.simpleMessage("立即播放"),
    "desktop_context_remove_from_queue": MessageLookupByLibrary.simpleMessage(
      "从队列中移除",
    ),
    "desktop_context_view_detail": MessageLookupByLibrary.simpleMessage(
      "查看视频详情",
    ),
    "desktop_lyrics_color": MessageLookupByLibrary.simpleMessage("桌面字幕颜色"),
    "desktop_lyrics_enable": MessageLookupByLibrary.simpleMessage("开启桌面字幕"),
    "desktop_lyrics_enable_desc": MessageLookupByLibrary.simpleMessage(
      "显示桌面透明悬浮歌词",
    ),
    "desktop_lyrics_font_size": MessageLookupByLibrary.simpleMessage("桌面字幕字号"),
    "desktop_lyrics_lock": MessageLookupByLibrary.simpleMessage("锁定桌面字幕（鼠标穿透）"),
    "desktop_lyrics_lock_desc": MessageLookupByLibrary.simpleMessage(
      "锁定后鼠标穿透，可在托盘或播放栏解锁",
    ),
    "desktop_lyrics_opacity": MessageLookupByLibrary.simpleMessage("桌面字幕不透明度"),
    "desktop_lyrics_section": MessageLookupByLibrary.simpleMessage("桌面字幕"),
    "desktop_minimize_to_tray": MessageLookupByLibrary.simpleMessage(
      "关闭时最小化到系统托盘",
    ),
    "desktop_minimize_to_tray_desc": MessageLookupByLibrary.simpleMessage(
      "关闭窗口时最小化到托盘并继续播放",
    ),
    "desktop_nav_position": MessageLookupByLibrary.simpleMessage("导航栏位置"),
    "desktop_nav_position_desc": MessageLookupByLibrary.simpleMessage(
      "切换顶部或侧边导航",
    ),
    "desktop_nav_position_side": MessageLookupByLibrary.simpleMessage("侧边"),
    "desktop_nav_position_top": MessageLookupByLibrary.simpleMessage("顶部"),
    "desktop_player_lyrics": MessageLookupByLibrary.simpleMessage("歌词"),
    "desktop_player_speed": MessageLookupByLibrary.simpleMessage("倍速"),
    "desktop_sidebar_channels_section": MessageLookupByLibrary.simpleMessage(
      "B站频道",
    ),
    "desktop_sidebar_downloads": MessageLookupByLibrary.simpleMessage("下载管理"),
    "desktop_sidebar_music_section": MessageLookupByLibrary.simpleMessage(
      "发现音乐",
    ),
    "desktop_sidebar_my_music": MessageLookupByLibrary.simpleMessage("我的音乐"),
    "desktop_sidebar_playlists": MessageLookupByLibrary.simpleMessage("歌单"),
    "desktop_top_back": MessageLookupByLibrary.simpleMessage("返回"),
    "desktop_tray_quit": MessageLookupByLibrary.simpleMessage(
      "退出 Utopia Music",
    ),
    "desktop_tray_show_hide": MessageLookupByLibrary.simpleMessage(
      "显示 / 隐藏主窗口",
    ),
    "desktop_ui_scale": MessageLookupByLibrary.simpleMessage("界面缩放"),
    "desktop_ui_scale_desc": MessageLookupByLibrary.simpleMessage(
      "缩放文字与控件（80%–150%）",
    ),
    "desktop_ui_scale_reset": MessageLookupByLibrary.simpleMessage("恢复默认"),
    "desktop_volume": MessageLookupByLibrary.simpleMessage("音量"),
    "dialog_source_invalid": MessageLookupByLibrary.simpleMessage("资源无效"),
    "dialog_source_invalid_description": MessageLookupByLibrary.simpleMessage(
      "当前资源无法播放，是否自动跳过并清理无效资源？",
    ),
    "discover_badge_music_pick": MessageLookupByLibrary.simpleMessage("音乐精选"),
    "discover_featured": MessageLookupByLibrary.simpleMessage("热门精选"),
    "discover_featured_podcasts": MessageLookupByLibrary.simpleMessage("精选播客"),
    "discover_new_tab_debut": MessageLookupByLibrary.simpleMessage("新歌首发"),
    "discover_new_tab_kichiku_zone": MessageLookupByLibrary.simpleMessage(
      "鬼畜分区",
    ),
    "discover_new_tab_music_zone": MessageLookupByLibrary.simpleMessage("音乐分区"),
    "discover_play_all_count": m2,
    "discover_podcast_acg": MessageLookupByLibrary.simpleMessage("ACG杂谈"),
    "discover_podcast_audiobooks": MessageLookupByLibrary.simpleMessage("有声书"),
    "discover_podcast_radio": MessageLookupByLibrary.simpleMessage("故事电台"),
    "discover_podcast_storytelling": MessageLookupByLibrary.simpleMessage(
      "相声评书",
    ),
    "discover_podcast_tech_culture": MessageLookupByLibrary.simpleMessage(
      "科技人文",
    ),
    "discover_refresh_last_read": MessageLookupByLibrary.simpleMessage(
      "上次看到这里，点击刷新",
    ),
    "discover_section_bili_feed_subtitle": MessageLookupByLibrary.simpleMessage(
      "个性首页与动态",
    ),
    "discover_section_bili_feed_title": MessageLookupByLibrary.simpleMessage(
      "B站推荐",
    ),
    "discover_section_hot_subtitle": MessageLookupByLibrary.simpleMessage(
      "B站高热度音乐榜",
    ),
    "discover_section_hot_title": MessageLookupByLibrary.simpleMessage("热歌精选"),
    "discover_section_new_zone": MessageLookupByLibrary.simpleMessage(
      "新歌与音乐分区推荐",
    ),
    "discover_section_podcasts_subtitle": MessageLookupByLibrary.simpleMessage(
      "有声电台长音频",
    ),
    "discover_section_roam_subtitle": MessageLookupByLibrary.simpleMessage(
      "新歌首发与音乐区",
    ),
    "discover_section_roam_title": MessageLookupByLibrary.simpleMessage("音乐漫游"),
    "discover_tab_channels": MessageLookupByLibrary.simpleMessage("B站频道"),
    "discover_tab_for_you": MessageLookupByLibrary.simpleMessage("精选"),
    "discover_tab_hot": MessageLookupByLibrary.simpleMessage("热歌"),
    "discover_tab_new": MessageLookupByLibrary.simpleMessage("新歌"),
    "discover_tab_podcasts": MessageLookupByLibrary.simpleMessage("播客"),
    "discover_views_count": m3,
    "discover_views_ten_thousand": m4,
    "item_options_add_to_play_list": MessageLookupByLibrary.simpleMessage(
      "添加播放列表",
    ),
    "live_badge_followed": MessageLookupByLibrary.simpleMessage("已关注"),
    "live_badge_live": MessageLookupByLibrary.simpleMessage("直播中"),
    "live_enter_room": MessageLookupByLibrary.simpleMessage("进入直播间"),
    "live_followed_empty": MessageLookupByLibrary.simpleMessage("暂无关注的主播开播"),
    "live_followed_section": MessageLookupByLibrary.simpleMessage("关注的直播间"),
    "live_recommend_section": MessageLookupByLibrary.simpleMessage("推荐直播间"),
    "live_search_hint": MessageLookupByLibrary.simpleMessage("输入关键词搜索直播间"),
    "live_stop_listening": MessageLookupByLibrary.simpleMessage("停止收听"),
    "live_stream_load_failed": MessageLookupByLibrary.simpleMessage(
      "直播音频流加载失败",
    ),
    "number_hundred_million": MessageLookupByLibrary.simpleMessage("亿"),
    "number_million": MessageLookupByLibrary.simpleMessage("百万"),
    "number_ten_million": MessageLookupByLibrary.simpleMessage("千万"),
    "number_ten_thousand": MessageLookupByLibrary.simpleMessage("万"),
    "number_thousand": MessageLookupByLibrary.simpleMessage("千"),
    "pages_discover_category_feed": MessageLookupByLibrary.simpleMessage("动态"),
    "pages_discover_category_history": MessageLookupByLibrary.simpleMessage(
      "历史",
    ),
    "pages_discover_category_kichiku_rank":
        MessageLookupByLibrary.simpleMessage("鬼畜区排行"),
    "pages_discover_category_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_discover_category_music_rank": MessageLookupByLibrary.simpleMessage(
      "音乐区排行",
    ),
    "pages_discover_category_rank": MessageLookupByLibrary.simpleMessage(
      "全站排行",
    ),
    "pages_discover_category_recommend": MessageLookupByLibrary.simpleMessage(
      "推荐",
    ),
    "pages_discover_category_subscribe": MessageLookupByLibrary.simpleMessage(
      "关注",
    ),
    "pages_discover_error_network": MessageLookupByLibrary.simpleMessage(
      "无网络或接口请求被风控，请重试",
    ),
    "pages_discover_error_rank_risk": MessageLookupByLibrary.simpleMessage(
      "无网络或接口请求被风控，请重试\n排行榜对风控较严，如未登录可尝试登录后重试",
    ),
    "pages_discover_feed_not_logged_in": MessageLookupByLibrary.simpleMessage(
      "用户未登录，无法查看动态",
    ),
    "pages_discover_history_not_logged_in":
        MessageLookupByLibrary.simpleMessage("用户未登录，无法查看历史记录"),
    "pages_discover_live_developing": MessageLookupByLibrary.simpleMessage(
      "直播功能开发中",
    ),
    "pages_discover_refresh_toast": MessageLookupByLibrary.simpleMessage(
      "再次点击刷新列表",
    ),
    "pages_discover_refresh_too_frequent": MessageLookupByLibrary.simpleMessage(
      "再次点击刷新列表",
    ),
    "pages_discover_subscribe_not_logged_in":
        MessageLookupByLibrary.simpleMessage("用户未登录，无法查看关注列表"),
    "pages_discover_tag_feed": MessageLookupByLibrary.simpleMessage("动态"),
    "pages_discover_tag_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_discover_tag_ranking": MessageLookupByLibrary.simpleMessage("全站排行"),
    "pages_discover_tag_ranking_category_kichiku":
        MessageLookupByLibrary.simpleMessage("鬼畜区排行"),
    "pages_discover_tag_ranking_category_music":
        MessageLookupByLibrary.simpleMessage("音乐区排行"),
    "pages_libiray_create_local_song_list":
        MessageLookupByLibrary.simpleMessage("创建本地歌单"),
    "pages_libiray_create_online_bilibili_folder":
        MessageLookupByLibrary.simpleMessage("创建 Bilibili 收藏夹"),
    "pages_library_category_collections": MessageLookupByLibrary.simpleMessage(
      "合集",
    ),
    "pages_library_category_create_local": MessageLookupByLibrary.simpleMessage(
      "新建歌单",
    ),
    "pages_library_category_empty_local": MessageLookupByLibrary.simpleMessage(
      "当前无本地歌单",
    ),
    "pages_library_category_empty_online": m5,
    "pages_library_category_empty_parts": MessageLookupByLibrary.simpleMessage(
      "当前暂无本地分P合集，您可以在播放分P视频时将其保存到本地分P列表。",
    ),
    "pages_library_category_favorites": MessageLookupByLibrary.simpleMessage(
      "收藏夹",
    ),
    "pages_library_category_go_bilibili": MessageLookupByLibrary.simpleMessage(
      "前往Bilibili",
    ),
    "pages_library_category_local": MessageLookupByLibrary.simpleMessage(
      "本地歌单",
    ),
    "pages_library_category_login": MessageLookupByLibrary.simpleMessage("登录"),
    "pages_library_category_not_logged_in":
        MessageLookupByLibrary.simpleMessage("未登录，请登录后查看"),
    "pages_library_download_action_add_to_playlist":
        MessageLookupByLibrary.simpleMessage("添加到播放列表"),
    "pages_library_download_action_add_to_sheet":
        MessageLookupByLibrary.simpleMessage("添加到歌单"),
    "pages_library_download_action_cancel":
        MessageLookupByLibrary.simpleMessage("取消下载"),
    "pages_library_download_action_delete":
        MessageLookupByLibrary.simpleMessage("删除"),
    "pages_library_download_action_detail":
        MessageLookupByLibrary.simpleMessage("查看详细信息"),
    "pages_library_download_delete_all": MessageLookupByLibrary.simpleMessage(
      "全部删除",
    ),
    "pages_library_download_delete_all_confirm":
        MessageLookupByLibrary.simpleMessage("确定要删除所有下载任务和文件吗？"),
    "pages_library_download_empty": MessageLookupByLibrary.simpleMessage(
      "暂无下载内容",
    ),
    "pages_library_download_manager": MessageLookupByLibrary.simpleMessage(
      "下载管理",
    ),
    "pages_library_download_pause_all": MessageLookupByLibrary.simpleMessage(
      "暂停下载",
    ),
    "pages_library_download_pause_all_confirm":
        MessageLookupByLibrary.simpleMessage("确定要暂停所有正在进行的下载吗？"),
    "pages_library_download_resume_all": MessageLookupByLibrary.simpleMessage(
      "继续下载",
    ),
    "pages_library_download_resume_all_confirm":
        MessageLookupByLibrary.simpleMessage("确定要继续所有下载吗？"),
    "pages_library_download_status_completed":
        MessageLookupByLibrary.simpleMessage("已下载"),
    "pages_library_download_status_downloading":
        MessageLookupByLibrary.simpleMessage("下载中"),
    "pages_library_download_status_failed":
        MessageLookupByLibrary.simpleMessage("下载失败"),
    "pages_library_download_status_queued":
        MessageLookupByLibrary.simpleMessage("队列中"),
    "pages_library_online_clone": MessageLookupByLibrary.simpleMessage("克隆歌单"),
    "pages_library_online_clone_confirm": m6,
    "pages_library_online_clone_failed": m7,
    "pages_library_online_clone_success": MessageLookupByLibrary.simpleMessage(
      "已克隆到本地歌单",
    ),
    "pages_library_online_delete_failed": MessageLookupByLibrary.simpleMessage(
      "删除失败",
    ),
    "pages_library_online_delete_fav": MessageLookupByLibrary.simpleMessage(
      "删除收藏夹",
    ),
    "pages_library_online_delete_fav_confirm":
        MessageLookupByLibrary.simpleMessage("确定要删除此收藏夹吗？此操作不可恢复。"),
    "pages_library_online_delete_success": MessageLookupByLibrary.simpleMessage(
      "删除成功",
    ),
    "pages_library_online_edit_failed": MessageLookupByLibrary.simpleMessage(
      "修改失败",
    ),
    "pages_library_online_edit_fav": MessageLookupByLibrary.simpleMessage(
      "编辑收藏夹",
    ),
    "pages_library_online_edit_intro": MessageLookupByLibrary.simpleMessage(
      "简介",
    ),
    "pages_library_online_edit_public": MessageLookupByLibrary.simpleMessage(
      "公开收藏夹",
    ),
    "pages_library_online_edit_save": MessageLookupByLibrary.simpleMessage(
      "保存",
    ),
    "pages_library_online_edit_success": MessageLookupByLibrary.simpleMessage(
      "修改成功",
    ),
    "pages_library_online_edit_title": MessageLookupByLibrary.simpleMessage(
      "标题",
    ),
    "pages_library_online_remove_failed": MessageLookupByLibrary.simpleMessage(
      "移除失败",
    ),
    "pages_library_online_remove_success": MessageLookupByLibrary.simpleMessage(
      "已移除",
    ),
    "pages_library_online_remove_video": MessageLookupByLibrary.simpleMessage(
      "移除视频",
    ),
    "pages_library_online_remove_video_confirm": m8,
    "pages_library_playlist_create": MessageLookupByLibrary.simpleMessage(
      "创建歌单",
    ),
    "pages_library_playlist_delete_confirm": m9,
    "pages_library_playlist_desc": MessageLookupByLibrary.simpleMessage(
      "描述 (可选)",
    ),
    "pages_library_playlist_download_confirm":
        MessageLookupByLibrary.simpleMessage("是否下载该列表？"),
    "pages_library_playlist_download_started":
        MessageLookupByLibrary.simpleMessage("已全部加入下载队列"),
    "pages_library_playlist_edit": MessageLookupByLibrary.simpleMessage("编辑歌单"),
    "pages_library_playlist_empty": MessageLookupByLibrary.simpleMessage(
      "暂无歌曲",
    ),
    "pages_library_playlist_menu_remove": MessageLookupByLibrary.simpleMessage(
      "从歌单中删除",
    ),
    "pages_library_playlist_menu_rename": MessageLookupByLibrary.simpleMessage(
      "重命名",
    ),
    "pages_library_playlist_menu_reset_title":
        MessageLookupByLibrary.simpleMessage("重置为原标题"),
    "pages_library_playlist_name": MessageLookupByLibrary.simpleMessage("歌单名称"),
    "pages_library_playlist_play_replace_confirm":
        MessageLookupByLibrary.simpleMessage("当前播放列表不为空，是否替换？"),
    "pages_library_playlist_rename_dialog_label":
        MessageLookupByLibrary.simpleMessage("标题"),
    "pages_library_playlist_rename_dialog_title":
        MessageLookupByLibrary.simpleMessage("重命名"),
    "pages_lock_screen_locked": MessageLookupByLibrary.simpleMessage("应用已锁定"),
    "pages_lock_screen_unlock": MessageLookupByLibrary.simpleMessage("解锁"),
    "pages_search_hint_search_input": MessageLookupByLibrary.simpleMessage(
      "搜索...",
    ),
    "pages_search_no_result": MessageLookupByLibrary.simpleMessage(
      "无结果，有可能是无网络或接口请求被风控，请重试\n如未登录可尝试登录后重试",
    ),
    "pages_search_tag_collection": MessageLookupByLibrary.simpleMessage("合集"),
    "pages_search_tag_live": MessageLookupByLibrary.simpleMessage("直播"),
    "pages_search_tag_user": MessageLookupByLibrary.simpleMessage("用户"),
    "pages_search_tag_video": MessageLookupByLibrary.simpleMessage("视频"),
    "pages_search_tag_video_hint": MessageLookupByLibrary.simpleMessage(
      "输入关键词开始搜索",
    ),
    "pages_settings_about_agree": MessageLookupByLibrary.simpleMessage("同意"),
    "pages_settings_about_check_update": MessageLookupByLibrary.simpleMessage(
      "检查更新",
    ),
    "pages_settings_about_developer": MessageLookupByLibrary.simpleMessage(
      "开发者",
    ),
    "pages_settings_about_disagree_and_exit":
        MessageLookupByLibrary.simpleMessage("不同意并退出"),
    "pages_settings_about_eurl": MessageLookupByLibrary.simpleMessage("用户协议"),
    "pages_settings_about_github": MessageLookupByLibrary.simpleMessage(
      "GitHub",
    ),
    "pages_settings_about_open_source_license":
        MessageLookupByLibrary.simpleMessage("开源许可证"),
    "pages_settings_about_qa": MessageLookupByLibrary.simpleMessage("常见问题"),
    "pages_settings_appearance_always_turn_on":
        MessageLookupByLibrary.simpleMessage("屏幕常亮"),
    "pages_settings_appearance_always_turn_on_description":
        MessageLookupByLibrary.simpleMessage("播放中阻止息屏"),
    "pages_settings_appearance_dark_mode": MessageLookupByLibrary.simpleMessage(
      "深色模式",
    ),
    "pages_settings_appearance_dark_mode_dark":
        MessageLookupByLibrary.simpleMessage("始终深色"),
    "pages_settings_appearance_dark_mode_light":
        MessageLookupByLibrary.simpleMessage("始终浅色"),
    "pages_settings_appearance_dark_mode_system":
        MessageLookupByLibrary.simpleMessage("跟随系统"),
    "pages_settings_appearance_experimental":
        MessageLookupByLibrary.simpleMessage("实验性"),
    "pages_settings_appearance_global": MessageLookupByLibrary.simpleMessage(
      "全局",
    ),
    "pages_settings_appearance_legacy_ui": MessageLookupByLibrary.simpleMessage(
      "旧版 UI",
    ),
    "pages_settings_appearance_legacy_ui_desc":
        MessageLookupByLibrary.simpleMessage("使用1.0.0及以前版本的旧UI"),
    "pages_settings_appearance_liquid_glass":
        MessageLookupByLibrary.simpleMessage("液态玻璃"),
    "pages_settings_appearance_liquid_glass_desc":
        MessageLookupByLibrary.simpleMessage("使用iOS26液态玻璃设计语言重构UI"),
    "pages_settings_appearance_liquid_glass_low_power":
        MessageLookupByLibrary.simpleMessage("低消耗模式"),
    "pages_settings_appearance_liquid_glass_low_power_desc":
        MessageLookupByLibrary.simpleMessage("降低玻璃效果减少渲染压力"),
    "pages_settings_appearance_liquid_glass_quality":
        MessageLookupByLibrary.simpleMessage("液态玻璃效果档位"),
    "pages_settings_appearance_liquid_glass_quality_balanced":
        MessageLookupByLibrary.simpleMessage("均衡（默认）"),
    "pages_settings_appearance_liquid_glass_quality_desc":
        MessageLookupByLibrary.simpleMessage("调整玻璃毛玻璃衬底、折射强度与功耗表现"),
    "pages_settings_appearance_liquid_glass_quality_high":
        MessageLookupByLibrary.simpleMessage("高画质"),
    "pages_settings_appearance_liquid_glass_quality_low":
        MessageLookupByLibrary.simpleMessage("省电"),
    "pages_settings_appearance_monet_active":
        MessageLookupByLibrary.simpleMessage("当前使用系统壁纸配色"),
    "pages_settings_appearance_monet_color":
        MessageLookupByLibrary.simpleMessage("莫奈取色"),
    "pages_settings_appearance_monet_color_desc":
        MessageLookupByLibrary.simpleMessage("跟随系统壁纸生成配色"),
    "pages_settings_appearance_monet_disabled_by_glass":
        MessageLookupByLibrary.simpleMessage("液态玻璃开启时已禁用"),
    "pages_settings_appearance_music_player_mode":
        MessageLookupByLibrary.simpleMessage("更像音乐播放器"),
    "pages_settings_appearance_music_player_mode_desc":
        MessageLookupByLibrary.simpleMessage(
          "将发现页切换为热歌精选、新歌、播客等音乐播放器样式，并整合B站频道",
        ),
    "pages_settings_appearance_pages": MessageLookupByLibrary.simpleMessage(
      "页面",
    ),
    "pages_settings_appearance_pickup_color":
        MessageLookupByLibrary.simpleMessage("选择颜色"),
    "pages_settings_appearance_player": MessageLookupByLibrary.simpleMessage(
      "播放器",
    ),
    "pages_settings_appearance_player_background":
        MessageLookupByLibrary.simpleMessage("播放器背景"),
    "pages_settings_appearance_player_background_blur":
        MessageLookupByLibrary.simpleMessage("模糊"),
    "pages_settings_appearance_player_background_description":
        MessageLookupByLibrary.simpleMessage("选择播放界面的背景样式"),
    "pages_settings_appearance_player_background_gaussian_blur":
        MessageLookupByLibrary.simpleMessage("高斯模糊"),
    "pages_settings_appearance_player_background_gradient":
        MessageLookupByLibrary.simpleMessage("渐变"),
    "pages_settings_appearance_player_background_none":
        MessageLookupByLibrary.simpleMessage("无背景"),
    "pages_settings_appearance_startup_page":
        MessageLookupByLibrary.simpleMessage("启动页"),
    "pages_settings_appearance_startup_page_discover":
        MessageLookupByLibrary.simpleMessage("发现"),
    "pages_settings_appearance_startup_page_discover_order":
        MessageLookupByLibrary.simpleMessage("发现页面排序与显示"),
    "pages_settings_appearance_startup_page_discover_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("是否在曲库中隐藏该控件"),
    "pages_settings_appearance_startup_page_discover_order_show_ask":
        MessageLookupByLibrary.simpleMessage("是否在曲库中恢复显示该控件"),
    "pages_settings_appearance_startup_page_library":
        MessageLookupByLibrary.simpleMessage("曲库"),
    "pages_settings_appearance_startup_page_library_order":
        MessageLookupByLibrary.simpleMessage("曲库页面排序与显示"),
    "pages_settings_appearance_startup_page_library_order_collection":
        MessageLookupByLibrary.simpleMessage("合集"),
    "pages_settings_appearance_startup_page_library_order_folder":
        MessageLookupByLibrary.simpleMessage("收藏夹"),
    "pages_settings_appearance_startup_page_library_order_hide":
        MessageLookupByLibrary.simpleMessage("隐藏控件"),
    "pages_settings_appearance_startup_page_library_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("是否在曲库中隐藏该控件"),
    "pages_settings_appearance_startup_page_library_order_show":
        MessageLookupByLibrary.simpleMessage("显示控件"),
    "pages_settings_appearance_startup_page_library_order_show_ask":
        MessageLookupByLibrary.simpleMessage("是否在曲库中恢复显示该控件"),
    "pages_settings_appearance_startup_page_library_order_songlist":
        MessageLookupByLibrary.simpleMessage("本地歌单"),
    "pages_settings_appearance_theme_color":
        MessageLookupByLibrary.simpleMessage("主题颜色"),
    "pages_settings_appearance_track_list_style":
        MessageLookupByLibrary.simpleMessage("曲目列表样式"),
    "pages_settings_appearance_track_list_style_card":
        MessageLookupByLibrary.simpleMessage("卡片列表"),
    "pages_settings_appearance_track_list_style_grid":
        MessageLookupByLibrary.simpleMessage("卡片平铺"),
    "pages_settings_appearance_track_list_style_seamless":
        MessageLookupByLibrary.simpleMessage("无缝列表"),
    "pages_settings_tag_about": MessageLookupByLibrary.simpleMessage("关于"),
    "pages_settings_tag_appearance": MessageLookupByLibrary.simpleMessage("外观"),
    "pages_settings_tag_download": MessageLookupByLibrary.simpleMessage("下载"),
    "pages_settings_tag_download_cache_clear_cache":
        MessageLookupByLibrary.simpleMessage("清空音乐缓存"),
    "pages_settings_tag_download_cache_clear_cache_cleared":
        MessageLookupByLibrary.simpleMessage("缓存已清空"),
    "pages_settings_tag_download_cache_clear_cache_description":
        MessageLookupByLibrary.simpleMessage("删除所有缓存曲目并重置统计？"),
    "pages_settings_tag_download_cache_used":
        MessageLookupByLibrary.simpleMessage("当前占用"),
    "pages_settings_tag_download_clear": MessageLookupByLibrary.simpleMessage(
      "清空全部下载",
    ),
    "pages_settings_tag_download_default_quality":
        MessageLookupByLibrary.simpleMessage("默认下载音质"),
    "pages_settings_tag_download_download_clear_downloaded":
        MessageLookupByLibrary.simpleMessage("清空全部下载"),
    "pages_settings_tag_download_download_clear_downloaded_cleared":
        MessageLookupByLibrary.simpleMessage("下载已清空"),
    "pages_settings_tag_download_download_clear_downloaded_description":
        MessageLookupByLibrary.simpleMessage("删除所有已下载曲目？此操作不可恢复。"),
    "pages_settings_tag_download_other_cache_cannot_less_than_10":
        MessageLookupByLibrary.simpleMessage("缓存大小不能小于 10 MB"),
    "pages_settings_tag_download_other_cache_clean_cleaned":
        MessageLookupByLibrary.simpleMessage("其他缓存已清除"),
    "pages_settings_tag_download_other_cache_clean_description_dialog":
        MessageLookupByLibrary.simpleMessage("清除图片和页面缓存？"),
    "pages_settings_tag_download_other_cache_clean_dialog":
        MessageLookupByLibrary.simpleMessage("清空其他缓存"),
    "pages_settings_tag_download_other_limitation_description":
        MessageLookupByLibrary.simpleMessage("图片、页面状态等缓存"),
    "pages_settings_tag_download_other_limitation_title":
        MessageLookupByLibrary.simpleMessage("其他缓存上限"),
    "pages_settings_tag_download_other_set_limitation_dialog_title":
        MessageLookupByLibrary.simpleMessage("设置其他缓存上限"),
    "pages_settings_tag_download_other_set_limitation_min":
        MessageLookupByLibrary.simpleMessage("最小值"),
    "pages_settings_tag_download_other_title":
        MessageLookupByLibrary.simpleMessage("其他缓存"),
    "pages_settings_tag_download_performance":
        MessageLookupByLibrary.simpleMessage("性能与下载"),
    "pages_settings_tag_download_performance_cache":
        MessageLookupByLibrary.simpleMessage("缓存"),
    "pages_settings_tag_download_performance_cache_limit":
        MessageLookupByLibrary.simpleMessage("音乐缓存上限"),
    "pages_settings_tag_download_performance_cache_limit_description":
        MessageLookupByLibrary.simpleMessage("缓存可减少流量消耗"),
    "pages_settings_tag_general": MessageLookupByLibrary.simpleMessage("通用"),
    "pages_settings_tag_general_development":
        MessageLookupByLibrary.simpleMessage("开发者选项"),
    "pages_settings_tag_general_development_debug":
        MessageLookupByLibrary.simpleMessage("调试模式"),
    "pages_settings_tag_general_development_enable_alert":
        MessageLookupByLibrary.simpleMessage(
          "打开调试模式将会把日志输出到控制台，可能会包含敏感信息，请仅在测试环境或遇到Bug希望导出日志的情况下打开该开关。",
        ),
    "pages_settings_tag_general_development_enabled_toast":
        MessageLookupByLibrary.simpleMessage("调试模式已开启，建议重启应用以让控制台输出生效"),
    "pages_settings_tag_general_development_log_export":
        MessageLookupByLibrary.simpleMessage("导出日志"),
    "pages_settings_tag_general_development_log_level":
        MessageLookupByLibrary.simpleMessage("日志等级"),
    "pages_settings_tag_general_development_log_level_debug":
        MessageLookupByLibrary.simpleMessage("调试"),
    "pages_settings_tag_general_development_log_level_error":
        MessageLookupByLibrary.simpleMessage("错误"),
    "pages_settings_tag_general_development_log_level_info":
        MessageLookupByLibrary.simpleMessage("信息"),
    "pages_settings_tag_general_development_log_level_verbose":
        MessageLookupByLibrary.simpleMessage("全部"),
    "pages_settings_tag_general_development_log_level_warning":
        MessageLookupByLibrary.simpleMessage("警告"),
    "pages_settings_tag_general_global": MessageLookupByLibrary.simpleMessage(
      "全局",
    ),
    "pages_settings_tag_general_global_language":
        MessageLookupByLibrary.simpleMessage("语言设置"),
    "pages_settings_tag_general_global_language_system":
        MessageLookupByLibrary.simpleMessage("跟随系统"),
    "pages_settings_tag_general_initial": MessageLookupByLibrary.simpleMessage(
      "初始化",
    ),
    "pages_settings_tag_general_initial_reset_app":
        MessageLookupByLibrary.simpleMessage("重置软件"),
    "pages_settings_tag_general_initial_reset_app_alert_message":
        MessageLookupByLibrary.simpleMessage("清空所有数据与设置并重启应用？"),
    "pages_settings_tag_general_initial_reset_settings":
        MessageLookupByLibrary.simpleMessage("重置为默认设置"),
    "pages_settings_tag_general_initial_reset_settings_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "是否将软件重置为默认设置？\n（账号登录状态和本地歌单不会被清除）",
        ),
    "pages_settings_tag_general_update": MessageLookupByLibrary.simpleMessage(
      "更新",
    ),
    "pages_settings_tag_general_update_auto_check":
        MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "pages_settings_tag_general_update_check_beta":
        MessageLookupByLibrary.simpleMessage("检查测试版更新"),
    "pages_settings_tag_network": MessageLookupByLibrary.simpleMessage("网络"),
    "pages_settings_tag_network_interface_request":
        MessageLookupByLibrary.simpleMessage("接口请求"),
    "pages_settings_tag_network_interface_request_retry":
        MessageLookupByLibrary.simpleMessage("请求重试次数"),
    "pages_settings_tag_network_interface_request_retry_description":
        MessageLookupByLibrary.simpleMessage("网络错误或无法解析时重试的次数"),
    "pages_settings_tag_network_play_history":
        MessageLookupByLibrary.simpleMessage("历史记录"),
    "pages_settings_tag_network_play_history_location":
        MessageLookupByLibrary.simpleMessage("定位在线播放历史"),
    "pages_settings_tag_network_play_history_location_description":
        MessageLookupByLibrary.simpleMessage("从云端历史恢复进度"),
    "pages_settings_tag_network_play_history_report":
        MessageLookupByLibrary.simpleMessage("上报播放记录"),
    "pages_settings_tag_network_play_history_report_delay":
        MessageLookupByLibrary.simpleMessage("上报延迟"),
    "pages_settings_tag_network_play_history_report_delay_description":
        MessageLookupByLibrary.simpleMessage("播放开始后延迟上报进度"),
    "pages_settings_tag_network_play_history_report_description":
        MessageLookupByLibrary.simpleMessage("将播放历史同步到B站"),
    "pages_settings_tag_network_request_delay":
        MessageLookupByLibrary.simpleMessage("延迟请求"),
    "pages_settings_tag_network_request_delay_description":
        MessageLookupByLibrary.simpleMessage("降低风控风险"),
    "pages_settings_tag_player": MessageLookupByLibrary.simpleMessage("播放"),
    "pages_settings_tag_player_auto_next": MessageLookupByLibrary.simpleMessage(
      "连播",
    ),
    "pages_settings_tag_player_auto_next_suggest":
        MessageLookupByLibrary.simpleMessage("推荐连播"),
    "pages_settings_tag_player_auto_next_suggest_description":
        MessageLookupByLibrary.simpleMessage("切歌时自动加载推荐列表"),
    "pages_settings_tag_player_auto_next_suggest_dialog_msg":
        MessageLookupByLibrary.simpleMessage(
          "如果启动推荐视频自由连播，再切换到下一个视频的时候，将会自动获取下一个视频的推荐并替换播放列表，而不是播放本视频的推荐列表。\n\n本选项与循环模式冲突，当启用时，将禁用循环模式，并接管播放列表。",
        ),
    "pages_settings_tag_player_codec": MessageLookupByLibrary.simpleMessage(
      "解码",
    ),
    "pages_settings_tag_player_codec_clear_unavailable":
        MessageLookupByLibrary.simpleMessage("自动跳过失效资源"),
    "pages_settings_tag_player_codec_clear_unavailable_description":
        MessageLookupByLibrary.simpleMessage("自动跳过并清理无效资源"),
    "pages_settings_tag_player_codec_online_default_quality":
        MessageLookupByLibrary.simpleMessage("默认在线播放音质"),
    "pages_settings_tag_player_comment": MessageLookupByLibrary.simpleMessage(
      "评论",
    ),
    "pages_settings_tag_player_comment_description":
        MessageLookupByLibrary.simpleMessage("在视频详情页显示评论页"),
    "pages_settings_tag_player_comment_title":
        MessageLookupByLibrary.simpleMessage("显示评论区"),
    "pages_settings_tag_player_control": MessageLookupByLibrary.simpleMessage(
      "控制",
    ),
    "pages_settings_tag_player_control_auto_play":
        MessageLookupByLibrary.simpleMessage("自动播放"),
    "pages_settings_tag_player_control_auto_play_description":
        MessageLookupByLibrary.simpleMessage("退出时若正在播放，启动后继续"),
    "pages_settings_tag_player_control_quick_play":
        MessageLookupByLibrary.simpleMessage("快速播放列表"),
    "pages_settings_tag_player_control_quick_play_description":
        MessageLookupByLibrary.simpleMessage("点击曲目直接播放"),
    "pages_settings_tag_player_control_quick_playlist_replace":
        MessageLookupByLibrary.simpleMessage("快速列表替换"),
    "pages_settings_tag_player_control_quick_playlist_replace_description":
        MessageLookupByLibrary.simpleMessage("跳过替换列表确认弹窗"),
    "pages_settings_tag_player_control_save_progress":
        MessageLookupByLibrary.simpleMessage("保存播放进度"),
    "pages_settings_tag_player_control_save_progress_description":
        MessageLookupByLibrary.simpleMessage("重启后恢复上次播放进度"),
    "pages_settings_tag_search": MessageLookupByLibrary.simpleMessage("搜索"),
    "pages_settings_tag_search_local_history":
        MessageLookupByLibrary.simpleMessage("本地搜索历史"),
    "pages_settings_tag_search_local_history_limit":
        MessageLookupByLibrary.simpleMessage("历史记录保存上限"),
    "pages_settings_tag_search_local_history_limit_now":
        MessageLookupByLibrary.simpleMessage("当前上限"),
    "pages_settings_tag_search_suggest": MessageLookupByLibrary.simpleMessage(
      "联想推荐",
    ),
    "pages_settings_tag_search_suggest_hint":
        MessageLookupByLibrary.simpleMessage("输入时显示联想词"),
    "pages_settings_tag_search_suggest_title":
        MessageLookupByLibrary.simpleMessage("显示搜索推荐"),
    "pages_settings_tag_security": MessageLookupByLibrary.simpleMessage("安全"),
    "pages_settings_tag_security_biometrics":
        MessageLookupByLibrary.simpleMessage("生物识别"),
    "pages_settings_tag_security_biometrics_windows_inapplicable":
        MessageLookupByLibrary.simpleMessage("Windows平台不适用"),
    "pages_settings_tag_security_hide_in_task":
        MessageLookupByLibrary.simpleMessage("多任务中模糊"),
    "pages_settings_tag_security_lock": MessageLookupByLibrary.simpleMessage(
      "锁定",
    ),
    "pages_settings_tag_security_lock_delay":
        MessageLookupByLibrary.simpleMessage("锁定延迟"),
    "pages_settings_tag_security_lock_delay_custom_input":
        MessageLookupByLibrary.simpleMessage("输入分钟数"),
    "pages_settings_tag_security_lock_delay_everytime":
        MessageLookupByLibrary.simpleMessage("每次切换"),
    "pages_tag_discover": MessageLookupByLibrary.simpleMessage("发现"),
    "pages_tag_library": MessageLookupByLibrary.simpleMessage("曲库"),
    "pages_tag_settings": MessageLookupByLibrary.simpleMessage("设置"),
    "play_control_mode_loop": MessageLookupByLibrary.simpleMessage("列表循环"),
    "play_control_mode_random_continue": MessageLookupByLibrary.simpleMessage(
      "推荐连播",
    ),
    "play_control_mode_sequence": MessageLookupByLibrary.simpleMessage("顺序播放"),
    "play_control_mode_shuffle": MessageLookupByLibrary.simpleMessage("随机播放"),
    "play_control_mode_single": MessageLookupByLibrary.simpleMessage("单曲循环"),
    "play_control_mode_timer_stop": MessageLookupByLibrary.simpleMessage(
      "定时停止",
    ),
    "play_control_next": MessageLookupByLibrary.simpleMessage("下一曲"),
    "play_control_pause": MessageLookupByLibrary.simpleMessage("暂停"),
    "play_control_previous": MessageLookupByLibrary.simpleMessage("上一曲"),
    "play_control_resume": MessageLookupByLibrary.simpleMessage("恢复"),
    "play_control_stop": MessageLookupByLibrary.simpleMessage("停止"),
    "player_confirm_cancel_timer": MessageLookupByLibrary.simpleMessage(
      "是否关闭定时器？",
    ),
    "sb_about": MessageLookupByLibrary.simpleMessage("关于小电视空降助手"),
    "sb_advanced_section": MessageLookupByLibrary.simpleMessage("高级设置"),
    "sb_categories_section": MessageLookupByLibrary.simpleMessage("片段类型与行为"),
    "sb_category_update_failed": MessageLookupByLibrary.simpleMessage("修改类别失败"),
    "sb_category_updated": MessageLookupByLibrary.simpleMessage("修改类别成功"),
    "sb_change_category": MessageLookupByLibrary.simpleMessage("更改类别"),
    "sb_choose_action": MessageLookupByLibrary.simpleMessage("选择行为"),
    "sb_downvote": MessageLookupByLibrary.simpleMessage("反对票"),
    "sb_enable": MessageLookupByLibrary.simpleMessage("启用小电视空降助手"),
    "sb_enable_desc": MessageLookupByLibrary.simpleMessage("自动跳过赞助、片头片尾等片段"),
    "sb_input_seconds": MessageLookupByLibrary.simpleMessage("输入秒数"),
    "sb_jump_to_segment": MessageLookupByLibrary.simpleMessage("跳至此片段"),
    "sb_min_duration": MessageLookupByLibrary.simpleMessage("最短片段时长"),
    "sb_min_duration_desc": MessageLookupByLibrary.simpleMessage("忽略短于此时长的片段"),
    "sb_no_segments": MessageLookupByLibrary.simpleMessage("当前曲目无空降片段数据"),
    "sb_not_generated": MessageLookupByLibrary.simpleMessage("未生成"),
    "sb_random": MessageLookupByLibrary.simpleMessage("随机"),
    "sb_reset_categories": MessageLookupByLibrary.simpleMessage("恢复分类默认设置"),
    "sb_reset_categories_done": MessageLookupByLibrary.simpleMessage(
      "已恢复默认跳过设置",
    ),
    "sb_segment_info": MessageLookupByLibrary.simpleMessage("空降片段信息"),
    "sb_select_new_category": MessageLookupByLibrary.simpleMessage("选择新类别"),
    "sb_server_status": MessageLookupByLibrary.simpleMessage("服务器状态"),
    "sb_server_status_desc": MessageLookupByLibrary.simpleMessage("点击测试服务器连接"),
    "sb_server_url": MessageLookupByLibrary.simpleMessage("服务器地址"),
    "sb_set_color_title": m10,
    "sb_settings": MessageLookupByLibrary.simpleMessage("空降助手详细设置"),
    "sb_settings_desc": MessageLookupByLibrary.simpleMessage("设置跳过行为、类别、颜色与统计"),
    "sb_show_skip_toast": MessageLookupByLibrary.simpleMessage("显示跳过提示"),
    "sb_show_skip_toast_desc": MessageLookupByLibrary.simpleMessage(
      "自动跳过时弹出提示",
    ),
    "sb_skip_prompt": m11,
    "sb_skip_segment": MessageLookupByLibrary.simpleMessage("跳过此片段"),
    "sb_status_checking": MessageLookupByLibrary.simpleMessage("检测中..."),
    "sb_status_error": MessageLookupByLibrary.simpleMessage("异常"),
    "sb_status_ok": MessageLookupByLibrary.simpleMessage("正常"),
    "sb_title": MessageLookupByLibrary.simpleMessage("小电视空降助手"),
    "sb_track_skip_count": MessageLookupByLibrary.simpleMessage("跳过次数统计"),
    "sb_track_skip_count_desc": MessageLookupByLibrary.simpleMessage(
      "向服务器发送跳过统计",
    ),
    "sb_upvote": MessageLookupByLibrary.simpleMessage("赞成票"),
    "sb_user_id": MessageLookupByLibrary.simpleMessage("用户 ID"),
    "sb_user_id_hint": MessageLookupByLibrary.simpleMessage("至少 30 个字符"),
    "sb_user_id_min_error": MessageLookupByLibrary.simpleMessage(
      "用户 ID 至少需要 30 个字符",
    ),
    "sb_user_stats": MessageLookupByLibrary.simpleMessage("您的贡献与统计"),
    "sb_user_stats_loading": MessageLookupByLibrary.simpleMessage(
      "正在加载统计数据...",
    ),
    "sb_user_stats_tap": MessageLookupByLibrary.simpleMessage("点击获取贡献信息"),
    "sb_vote_failed": MessageLookupByLibrary.simpleMessage("投票失败"),
    "sb_vote_success": MessageLookupByLibrary.simpleMessage("投票成功"),
    "sb_vote_title": m12,
    "sheet_option_append_to_end": MessageLookupByLibrary.simpleMessage(
      "将该单曲添加到末尾",
    ),
    "sheet_option_insert_after": MessageLookupByLibrary.simpleMessage(
      "仅将该单曲插入到当前播放音乐后",
    ),
    "sheet_option_insert_after_and_play": MessageLookupByLibrary.simpleMessage(
      "将该单曲插入到当前播放音乐并立刻播放",
    ),
    "sheet_option_replace_by_single_song": MessageLookupByLibrary.simpleMessage(
      "使用该单曲替换播放列表",
    ),
    "sheet_option_replace_play_list_by_song_list":
        MessageLookupByLibrary.simpleMessage("使用当前歌曲列表替换播放列表并播放"),
    "subtitle_none_available": MessageLookupByLibrary.simpleMessage("没有可切换的字幕"),
    "subtitle_switch_title": MessageLookupByLibrary.simpleMessage("切换字幕"),
    "subtitle_type_ai": MessageLookupByLibrary.simpleMessage("AI"),
    "subtitle_type_ai_summary": MessageLookupByLibrary.simpleMessage("AI 总结"),
    "subtitle_type_manual": MessageLookupByLibrary.simpleMessage("人工"),
    "time_day": MessageLookupByLibrary.simpleMessage("日"),
    "time_hour": MessageLookupByLibrary.simpleMessage("时"),
    "time_minute": MessageLookupByLibrary.simpleMessage("分"),
    "time_second": MessageLookupByLibrary.simpleMessage("秒"),
    "util_audio_quality_dolby": MessageLookupByLibrary.simpleMessage("杜比全景声"),
    "util_audio_quality_dolby_detail": MessageLookupByLibrary.simpleMessage(
      "杜比全景声 (大会员)",
    ),
    "util_audio_quality_high": MessageLookupByLibrary.simpleMessage("高音质"),
    "util_audio_quality_high_detail": MessageLookupByLibrary.simpleMessage(
      "高音质 (192k)",
    ),
    "util_audio_quality_hires": MessageLookupByLibrary.simpleMessage(
      "Hi-Res无损",
    ),
    "util_audio_quality_hires_detail": MessageLookupByLibrary.simpleMessage(
      "Hi-Res无损 (大会员)",
    ),
    "util_audio_quality_low": MessageLookupByLibrary.simpleMessage("低音质"),
    "util_audio_quality_low_detail": MessageLookupByLibrary.simpleMessage(
      "低音质 (64k)",
    ),
    "util_audio_quality_middle": MessageLookupByLibrary.simpleMessage("标准音质"),
    "util_audio_quality_middle_detail": MessageLookupByLibrary.simpleMessage(
      "标准音质 (132K)",
    ),
    "util_scheme_launch_fail": MessageLookupByLibrary.simpleMessage("无法打开链接"),
    "util_update_already_newest": MessageLookupByLibrary.simpleMessage(
      "当前已是最新版本",
    ),
    "util_update_checking": MessageLookupByLibrary.simpleMessage("正在检查更新..."),
    "video_detail_added_to_queue_count": m13,
    "video_detail_download_all_confirm": m14,
    "video_detail_download_all_parts": MessageLookupByLibrary.simpleMessage(
      "下载全部分P",
    ),
    "video_detail_download_all_tracks": MessageLookupByLibrary.simpleMessage(
      "下载全部曲目",
    ),
    "video_detail_download_parts_title": m15,
    "video_detail_download_selected_count": m16,
    "video_detail_select_parts_hint": MessageLookupByLibrary.simpleMessage(
      "请选择分P",
    ),
    "weight_login_cookie": MessageLookupByLibrary.simpleMessage("Cookie 登录"),
    "weight_login_cookie_hint": MessageLookupByLibrary.simpleMessage(
      "请从浏览器中复制完整的 Cookie 字符串粘贴到下方。",
    ),
    "weight_login_cookie_tips": MessageLookupByLibrary.simpleMessage(
      "手动输入 Cookie",
    ),
    "weight_login_logout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "weight_login_manual_confirm": MessageLookupByLibrary.simpleMessage(
      "手动确认登录",
    ),
    "weight_login_over": MessageLookupByLibrary.simpleMessage("当前已登录，请尽情使用"),
    "weight_login_qr_expired": MessageLookupByLibrary.simpleMessage("二维码已失效"),
    "weight_login_refresh_qr": MessageLookupByLibrary.simpleMessage("刷新二维码"),
    "weight_login_scan_confirm": MessageLookupByLibrary.simpleMessage(
      "扫描成功，请在手机上确认登录",
    ),
    "weight_login_scan_qr": MessageLookupByLibrary.simpleMessage("扫码登录"),
    "weight_login_screenshoot_to_qr_hint": MessageLookupByLibrary.simpleMessage(
      "请截图并使用 哔哩哔哩客户端 扫码登录",
    ),
    "weight_login_web_httponly_warning": MessageLookupByLibrary.simpleMessage(
      "登录已验证，但无法获取完整的 Cookie。请使用 Cookie 登录方式或扫码登录。",
    ),
    "weight_login_web_login": MessageLookupByLibrary.simpleMessage("网页登录"),
    "weight_login_web_login_button": MessageLookupByLibrary.simpleMessage(
      "点击登录",
    ),
    "weight_login_web_login_hint": MessageLookupByLibrary.simpleMessage(
      "点击按钮将打开网页进行登录",
    ),
    "weight_login_web_no_cookie": MessageLookupByLibrary.simpleMessage(
      "未找到 Cookie，请确保已登录成功",
    ),
    "weight_login_web_no_login_info": MessageLookupByLibrary.simpleMessage(
      "未找到登录信息，请确保已登录成功",
    ),
    "weight_login_web_not_supported": MessageLookupByLibrary.simpleMessage(
      "当前平台不支持网页登录",
    ),
    "weight_login_welcome_back": MessageLookupByLibrary.simpleMessage("欢迎回来"),
    "weight_play_control_label_switch_paly_mode":
        MessageLookupByLibrary.simpleMessage("切换播放模式"),
    "weight_play_list_label_confirm_clean_message":
        MessageLookupByLibrary.simpleMessage("是否清空当前播放列表"),
    "weight_play_list_label_confirm_clean_playlist_title":
        MessageLookupByLibrary.simpleMessage("清空播放列表"),
    "weight_play_list_label_name": MessageLookupByLibrary.simpleMessage("播放列表"),
    "weight_player_audio_quilty_default": MessageLookupByLibrary.simpleMessage(
      "默认音质",
    ),
    "weight_player_audio_quilty_for_this": MessageLookupByLibrary.simpleMessage(
      "该曲可用",
    ),
    "weight_player_audio_quilty_for_this_message":
        MessageLookupByLibrary.simpleMessage("可用音质取决于账号与音源；已下载曲目仅保留下载音质。"),
    "weight_player_audio_quilty_for_this_using":
        MessageLookupByLibrary.simpleMessage("当前使用"),
    "weight_player_audio_quilty_no_available":
        MessageLookupByLibrary.simpleMessage("无可用音质信息"),
    "weight_player_loading_danmuku": MessageLookupByLibrary.simpleMessage(
      "弹幕装载中...",
    ),
    "weight_player_no_danmuku": MessageLookupByLibrary.simpleMessage("该视频暂无弹幕"),
    "weight_player_no_user_fetched": MessageLookupByLibrary.simpleMessage(
      "无法获取用户信息",
    ),
    "weight_player_no_video_fetched": MessageLookupByLibrary.simpleMessage(
      "无法获取视频信息",
    ),
    "weight_player_saved_as_local": MessageLookupByLibrary.simpleMessage(
      "已保存为本地歌单",
    ),
    "weight_player_saved_as_local_playlist":
        MessageLookupByLibrary.simpleMessage("保存为本地歌单"),
    "weight_player_select_speed": MessageLookupByLibrary.simpleMessage("选择倍速"),
    "weight_player_stop_timer": MessageLookupByLibrary.simpleMessage("关闭定时器"),
    "weight_player_timer_custom": MessageLookupByLibrary.simpleMessage(
      "自定义倒计时",
    ),
    "weight_player_timer_discount_stop": MessageLookupByLibrary.simpleMessage(
      "倒计时关闭",
    ),
    "weight_player_timer_over_at": MessageLookupByLibrary.simpleMessage(
      "(完播后)",
    ),
    "weight_player_timer_over_discount": MessageLookupByLibrary.simpleMessage(
      "距离定时关闭还有",
    ),
    "weight_player_timer_select_time": MessageLookupByLibrary.simpleMessage(
      "选择时间",
    ),
    "weight_player_timer_stop_at": MessageLookupByLibrary.simpleMessage(
      "当前停止时间为",
    ),
    "weight_player_timer_stop_at_end": MessageLookupByLibrary.simpleMessage(
      "本曲完播后停止",
    ),
    "weight_player_timer_stop_at_end_message":
        MessageLookupByLibrary.simpleMessage("播放完当前曲目后停止"),
    "weight_player_timer_timestamp_stop": MessageLookupByLibrary.simpleMessage(
      "指定时间关闭",
    ),
    "weight_search_label_confirm_clean_history_message":
        MessageLookupByLibrary.simpleMessage("是否清空历史记录"),
    "weight_search_label_serach_history": MessageLookupByLibrary.simpleMessage(
      "搜索历史",
    ),
    "weight_song_list_add_to_list": MessageLookupByLibrary.simpleMessage(
      "添加到歌单",
    ),
    "weight_song_list_add_to_local": MessageLookupByLibrary.simpleMessage(
      "添加到本地歌单",
    ),
    "weight_song_list_added_to_list": MessageLookupByLibrary.simpleMessage(
      "已添加到歌单",
    ),
    "weight_song_list_new_list": MessageLookupByLibrary.simpleMessage("新建歌单"),
    "weight_song_list_rename_add": MessageLookupByLibrary.simpleMessage(
      "在本地重命名标题",
    ),
    "weight_update_from": MessageLookupByLibrary.simpleMessage("正式版"),
    "weight_update_ignore_this_version": MessageLookupByLibrary.simpleMessage(
      "忽略该版本",
    ),
    "weight_update_ignore_this_version_message":
        MessageLookupByLibrary.simpleMessage("将忽略该版本更新，是否确认？"),
    "weight_update_new_version_found": MessageLookupByLibrary.simpleMessage(
      "发现新版本",
    ),
    "weight_update_release_version": MessageLookupByLibrary.simpleMessage(
      "正式版",
    ),
    "weight_update_test_version": MessageLookupByLibrary.simpleMessage("测试版"),
    "weight_user_space_annual_vip": MessageLookupByLibrary.simpleMessage(
      "年度大会员",
    ),
    "weight_user_space_created_favourite_folder":
        MessageLookupByLibrary.simpleMessage("创建的收藏夹"),
    "weight_user_space_logout_conntent": MessageLookupByLibrary.simpleMessage(
      "确定要退出登录吗？",
    ),
    "weight_user_space_logout_title": MessageLookupByLibrary.simpleMessage(
      "退出登录",
    ),
    "weight_user_space_most_play": MessageLookupByLibrary.simpleMessage("最多播放"),
    "weight_user_space_newest": MessageLookupByLibrary.simpleMessage("最新发布"),
    "weight_user_space_no_favourite_folder":
        MessageLookupByLibrary.simpleMessage("暂无收藏夹"),
    "weight_user_space_no_public_connection":
        MessageLookupByLibrary.simpleMessage("当前用户没有公开的合集"),
    "weight_user_space_normal": MessageLookupByLibrary.simpleMessage("普通用户"),
    "weight_user_space_subscribe_favourite_folder":
        MessageLookupByLibrary.simpleMessage("收藏的收藏夹与合集"),
    "weight_user_space_vip": MessageLookupByLibrary.simpleMessage("大会员"),
    "weight_video_detail_added_to_download_queue":
        MessageLookupByLibrary.simpleMessage("已加入下载队列"),
    "weight_video_detail_cannot_load_detail":
        MessageLookupByLibrary.simpleMessage("无法加载视频详情"),
    "weight_video_detail_contants": MessageLookupByLibrary.simpleMessage("个内容"),
    "weight_video_detail_download_confirm_message":
        MessageLookupByLibrary.simpleMessage("是否下载该曲目？"),
    "weight_video_detail_download_downloaded":
        MessageLookupByLibrary.simpleMessage("已下载"),
    "weight_video_detail_enable_auto_continue_message":
        MessageLookupByLibrary.simpleMessage("切歌时自动获取推荐并接管播放列表（开启后将禁用循环模式）。"),
    "weight_video_detail_enable_auto_continue_title":
        MessageLookupByLibrary.simpleMessage("开启推荐连播"),
    "weight_video_detail_more_comments": MessageLookupByLibrary.simpleMessage(
      "查看更多回复 >",
    ),
    "weight_video_detail_please_login_first":
        MessageLookupByLibrary.simpleMessage("请先登录"),
    "weight_video_detail_replace_by_this_collection_recommend_alert":
        MessageLookupByLibrary.simpleMessage(
          "\n\n注意：自由连播模式已启动，合集播放会被其接管，如果希望完整播放合集，请关闭自由连播。",
        ),
    "weight_video_detail_replace_by_this_collection_title":
        MessageLookupByLibrary.simpleMessage("是否用该合集替换当前的播放列表"),
  };
}
