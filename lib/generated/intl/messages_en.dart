// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(count) => "Blocked Senders (${count})";

  static String m1(count) => "Synced ${count} cloud rules";

  static String m2(count) => "Play All (${count})";

  static String m3(count) => "${count} plays";

  static String m4(count) => "${count}0k plays";

  static String m5(title) => "No ${title}. Go to Bilibili to create one.";

  static String m6(title) => "Clone \"${title}\" to local playlist?";

  static String m7(error) => "Clone failed: ${error}";

  static String m8(title) => "Remove \"${title}\" from this favorite folder?";

  static String m9(title) => "Are you sure to delete playlist \"${title}\"?";

  static String m10(category) => "Set Color - ${category}";

  static String m11(category) => "Skip: ${category}";

  static String m12(category) => "Vote & Edit - ${category}";

  static String m13(count) => "Added ${count} items to download queue";

  static String m14(count) => "Download all ${count} items?";

  static String m15(selected, total) => "Download Parts (${selected}/${total})";

  static String m16(count) => "Download Selected (${count})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "collection_replace_ordered": MessageLookupByLibrary.simpleMessage(
      "Replace Queue in Order",
    ),
    "collection_replaced_ordered": MessageLookupByLibrary.simpleMessage(
      "Replaced queue in order with loop enabled",
    ),
    "collection_save_local_parts": MessageLookupByLibrary.simpleMessage(
      "Save Locally",
    ),
    "collection_saved_locally": MessageLookupByLibrary.simpleMessage(
      "Saved multi-part collection locally",
    ),
    "collection_update_local_parts": MessageLookupByLibrary.simpleMessage(
      "Update Local",
    ),
    "common_add": MessageLookupByLibrary.simpleMessage("Add"),
    "common_ai_subtitle": MessageLookupByLibrary.simpleMessage("AI/Subtitle"),
    "common_alert": MessageLookupByLibrary.simpleMessage("Alert"),
    "common_at_bottom": MessageLookupByLibrary.simpleMessage("No More Data"),
    "common_audio_quality": MessageLookupByLibrary.simpleMessage("Quality"),
    "common_audio_speed": MessageLookupByLibrary.simpleMessage("Speed"),
    "common_author": MessageLookupByLibrary.simpleMessage("UtopiaXC"),
    "common_cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "common_clean": MessageLookupByLibrary.simpleMessage("Clear"),
    "common_clone": MessageLookupByLibrary.simpleMessage("Clone"),
    "common_close": MessageLookupByLibrary.simpleMessage("Close"),
    "common_collection": MessageLookupByLibrary.simpleMessage("Collection"),
    "common_collection_and_parts": MessageLookupByLibrary.simpleMessage(
      "Collection & Parts",
    ),
    "common_comment": MessageLookupByLibrary.simpleMessage("Comment"),
    "common_confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "common_confirm_title": MessageLookupByLibrary.simpleMessage(""),
    "common_confirm_to": MessageLookupByLibrary.simpleMessage(
      "Are you sure to",
    ),
    "common_confirm_to_end": MessageLookupByLibrary.simpleMessage("?"),
    "common_count_of_songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "common_create": MessageLookupByLibrary.simpleMessage("Create"),
    "common_custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "common_danmuku": MessageLookupByLibrary.simpleMessage("Danmuku"),
    "common_deselect_all": MessageLookupByLibrary.simpleMessage("Deselect All"),
    "common_detail": MessageLookupByLibrary.simpleMessage("Detail"),
    "common_disable": MessageLookupByLibrary.simpleMessage("Disable"),
    "common_done": MessageLookupByLibrary.simpleMessage("Done"),
    "common_download": MessageLookupByLibrary.simpleMessage("Download"),
    "common_downloaded": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "common_failed": MessageLookupByLibrary.simpleMessage("Failed"),
    "common_favourite": MessageLookupByLibrary.simpleMessage("Favorite"),
    "common_favourite_folder": MessageLookupByLibrary.simpleMessage(
      "Favorites",
    ),
    "common_github": MessageLookupByLibrary.simpleMessage("GitHub"),
    "common_history": MessageLookupByLibrary.simpleMessage("History"),
    "common_int": MessageLookupByLibrary.simpleMessage("Integer"),
    "common_intro": MessageLookupByLibrary.simpleMessage("Intro"),
    "common_limitation": MessageLookupByLibrary.simpleMessage("Limit"),
    "common_load_more": MessageLookupByLibrary.simpleMessage("Load More"),
    "common_loaded_failed": MessageLookupByLibrary.simpleMessage("Load Failed"),
    "common_local_song_list": MessageLookupByLibrary.simpleMessage(
      "Local Playlist",
    ),
    "common_lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "common_more": MessageLookupByLibrary.simpleMessage("More"),
    "common_network_error": MessageLookupByLibrary.simpleMessage(
      "Network Error",
    ),
    "common_new_title": MessageLookupByLibrary.simpleMessage("New Title"),
    "common_new_title_input": MessageLookupByLibrary.simpleMessage(
      "Please input title",
    ),
    "common_no_comment": MessageLookupByLibrary.simpleMessage("No Comments"),
    "common_no_data": MessageLookupByLibrary.simpleMessage("No Data"),
    "common_no_lyrics": MessageLookupByLibrary.simpleMessage("No Lyrics"),
    "common_no_title": MessageLookupByLibrary.simpleMessage("No Title"),
    "common_no_uploaded": MessageLookupByLibrary.simpleMessage("No Uploads"),
    "common_none": MessageLookupByLibrary.simpleMessage("None"),
    "common_open_in_bilibili": MessageLookupByLibrary.simpleMessage(
      "Open in Bilibili",
    ),
    "common_parts": MessageLookupByLibrary.simpleMessage("Parts"),
    "common_play": MessageLookupByLibrary.simpleMessage("Play"),
    "common_play_all": MessageLookupByLibrary.simpleMessage("Play All"),
    "common_please_input": MessageLookupByLibrary.simpleMessage("Please Input"),
    "common_private": MessageLookupByLibrary.simpleMessage("Private"),
    "common_public": MessageLookupByLibrary.simpleMessage("Public"),
    "common_recommend": MessageLookupByLibrary.simpleMessage("Recommend"),
    "common_refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "common_replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "common_replace_playlist": MessageLookupByLibrary.simpleMessage(
      "Replace Playlist",
    ),
    "common_reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "common_retract": MessageLookupByLibrary.simpleMessage("Collapse"),
    "common_retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "common_save_in_bilibili_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Save to Bilibili Favorites"),
    "common_search": MessageLookupByLibrary.simpleMessage("Search"),
    "common_select_all": MessageLookupByLibrary.simpleMessage("Select All"),
    "common_subscribe": MessageLookupByLibrary.simpleMessage("Follow"),
    "common_succeed": MessageLookupByLibrary.simpleMessage("Success"),
    "common_tap_to_login": MessageLookupByLibrary.simpleMessage(
      "Tap to sign in",
    ),
    "common_time": MessageLookupByLibrary.simpleMessage("Time"),
    "common_tips": MessageLookupByLibrary.simpleMessage("Tips"),
    "common_title": MessageLookupByLibrary.simpleMessage("Utopia Music"),
    "common_under_development": MessageLookupByLibrary.simpleMessage(
      "Under Development",
    ),
    "common_unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "common_unsubscribe": MessageLookupByLibrary.simpleMessage("Unfollow"),
    "common_uploaded": MessageLookupByLibrary.simpleMessage("Uploaded"),
    "connection_error_code": MessageLookupByLibrary.simpleMessage("Error Code"),
    "connection_error_detail": MessageLookupByLibrary.simpleMessage("Detail"),
    "connection_error_login_invalid": MessageLookupByLibrary.simpleMessage(
      "Login Status Failed",
    ),
    "connection_error_login_invalid_description":
        MessageLookupByLibrary.simpleMessage(
          "Your login status may have expired or been restricted. We recommend logging in again.",
        ),
    "connection_error_message": MessageLookupByLibrary.simpleMessage("Info"),
    "connection_error_update_no_github_connection":
        MessageLookupByLibrary.simpleMessage(
          "Cannot access github, please check your network.",
        ),
    "connection_error_update_no_release": MessageLookupByLibrary.simpleMessage(
      "No release",
    ),
    "danmaku_add_keyword_hint": MessageLookupByLibrary.simpleMessage(
      "Add blocked keyword",
    ),
    "danmaku_block_bottom": MessageLookupByLibrary.simpleMessage(
      "Block Bottom",
    ),
    "danmaku_block_color": MessageLookupByLibrary.simpleMessage(
      "Block Colored",
    ),
    "danmaku_block_scroll": MessageLookupByLibrary.simpleMessage(
      "Block Scroll",
    ),
    "danmaku_block_sender": MessageLookupByLibrary.simpleMessage(
      "Block sender",
    ),
    "danmaku_block_text": MessageLookupByLibrary.simpleMessage(
      "Block this text",
    ),
    "danmaku_block_top": MessageLookupByLibrary.simpleMessage("Block Top"),
    "danmaku_blocked_senders_count": m0,
    "danmaku_filter_settings": MessageLookupByLibrary.simpleMessage(
      "Filter Settings",
    ),
    "danmaku_filter_title": MessageLookupByLibrary.simpleMessage(
      "Danmaku Filter & Cloud Sync",
    ),
    "danmaku_list_title": MessageLookupByLibrary.simpleMessage("Danmaku List"),
    "danmaku_local_keywords": MessageLookupByLibrary.simpleMessage(
      "Local Blocked Keywords",
    ),
    "danmaku_merge_duplicates": MessageLookupByLibrary.simpleMessage(
      "Merge duplicates",
    ),
    "danmaku_merge_on_screen": MessageLookupByLibrary.simpleMessage(
      "Merge Duplicate On-Screen Danmaku",
    ),
    "danmaku_merge_on_screen_desc": MessageLookupByLibrary.simpleMessage(
      "Combine identical on-screen danmaku",
    ),
    "danmaku_no_match": MessageLookupByLibrary.simpleMessage(
      "No matching danmaku",
    ),
    "danmaku_none": MessageLookupByLibrary.simpleMessage("No danmaku"),
    "danmaku_search_hint": MessageLookupByLibrary.simpleMessage(
      "Search danmaku...",
    ),
    "danmaku_sync_cloud": MessageLookupByLibrary.simpleMessage(
      "Sync Bilibili Cloud Blocklist",
    ),
    "danmaku_sync_cloud_count": m1,
    "danmaku_sync_cloud_desc": MessageLookupByLibrary.simpleMessage(
      "Sync account blocklist rules",
    ),
    "danmaku_sync_cloud_done": MessageLookupByLibrary.simpleMessage(
      "Cloud rules synced",
    ),
    "danmaku_sync_cloud_login_required": MessageLookupByLibrary.simpleMessage(
      "Sync failed, please log in first",
    ),
    "danmaku_sync_cloud_now": MessageLookupByLibrary.simpleMessage(
      "Sync Cloud Rules Now",
    ),
    "desktop_always_on_top": MessageLookupByLibrary.simpleMessage(
      "Always on Top",
    ),
    "desktop_always_on_top_desc": MessageLookupByLibrary.simpleMessage(
      "Keep window above others",
    ),
    "desktop_close_action": MessageLookupByLibrary.simpleMessage(
      "Window Close Action",
    ),
    "desktop_close_action_ask": MessageLookupByLibrary.simpleMessage("Ask"),
    "desktop_close_action_desc": MessageLookupByLibrary.simpleMessage(
      "Choose what happens when closing the window",
    ),
    "desktop_close_action_exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "desktop_close_action_tray": MessageLookupByLibrary.simpleMessage("Tray"),
    "desktop_context_add_queue": MessageLookupByLibrary.simpleMessage(
      "Add to Queue",
    ),
    "desktop_context_copied": MessageLookupByLibrary.simpleMessage(
      "Link copied to clipboard",
    ),
    "desktop_context_copy_link": MessageLookupByLibrary.simpleMessage(
      "Copy Bilibili Link",
    ),
    "desktop_context_play_next": MessageLookupByLibrary.simpleMessage(
      "Play Next",
    ),
    "desktop_context_play_now": MessageLookupByLibrary.simpleMessage(
      "Play Now",
    ),
    "desktop_context_remove_from_queue": MessageLookupByLibrary.simpleMessage(
      "Remove from Queue",
    ),
    "desktop_context_view_detail": MessageLookupByLibrary.simpleMessage(
      "View Video Detail",
    ),
    "desktop_lyrics_color": MessageLookupByLibrary.simpleMessage(
      "Desktop Lyrics Color",
    ),
    "desktop_lyrics_enable": MessageLookupByLibrary.simpleMessage(
      "Enable Desktop Lyrics",
    ),
    "desktop_lyrics_enable_desc": MessageLookupByLibrary.simpleMessage(
      "Show floating transparent lyrics overlay",
    ),
    "desktop_lyrics_font_size": MessageLookupByLibrary.simpleMessage(
      "Desktop Lyrics Font Size",
    ),
    "desktop_lyrics_lock": MessageLookupByLibrary.simpleMessage(
      "Lock Desktop Lyrics (Click-through)",
    ),
    "desktop_lyrics_lock_desc": MessageLookupByLibrary.simpleMessage(
      "Pass clicks through; unlock from bar or tray",
    ),
    "desktop_lyrics_opacity": MessageLookupByLibrary.simpleMessage(
      "Desktop Lyrics Opacity",
    ),
    "desktop_lyrics_section": MessageLookupByLibrary.simpleMessage(
      "Desktop Lyrics",
    ),
    "desktop_minimize_to_tray": MessageLookupByLibrary.simpleMessage(
      "Minimize to System Tray on Close",
    ),
    "desktop_minimize_to_tray_desc": MessageLookupByLibrary.simpleMessage(
      "Minimize to tray on close and keep playing",
    ),
    "desktop_nav_position": MessageLookupByLibrary.simpleMessage(
      "Navigation Position",
    ),
    "desktop_nav_position_desc": MessageLookupByLibrary.simpleMessage(
      "Switch between top and side navigation",
    ),
    "desktop_nav_position_side": MessageLookupByLibrary.simpleMessage("Side"),
    "desktop_nav_position_top": MessageLookupByLibrary.simpleMessage("Top"),
    "desktop_player_lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "desktop_player_speed": MessageLookupByLibrary.simpleMessage("Speed"),
    "desktop_sidebar_channels_section": MessageLookupByLibrary.simpleMessage(
      "Channels",
    ),
    "desktop_sidebar_downloads": MessageLookupByLibrary.simpleMessage(
      "Downloads",
    ),
    "desktop_sidebar_music_section": MessageLookupByLibrary.simpleMessage(
      "Music",
    ),
    "desktop_sidebar_my_music": MessageLookupByLibrary.simpleMessage(
      "My Music",
    ),
    "desktop_sidebar_playlists": MessageLookupByLibrary.simpleMessage(
      "Playlists",
    ),
    "desktop_top_back": MessageLookupByLibrary.simpleMessage("Back"),
    "desktop_tray_quit": MessageLookupByLibrary.simpleMessage(
      "Quit Utopia Music",
    ),
    "desktop_tray_show_hide": MessageLookupByLibrary.simpleMessage(
      "Show / Hide Window",
    ),
    "desktop_ui_scale": MessageLookupByLibrary.simpleMessage("Interface Scale"),
    "desktop_ui_scale_desc": MessageLookupByLibrary.simpleMessage(
      "Scale UI and text (80%–150%)",
    ),
    "desktop_ui_scale_reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "desktop_volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "dialog_source_invalid": MessageLookupByLibrary.simpleMessage(
      "Source Invalid",
    ),
    "dialog_source_invalid_description": MessageLookupByLibrary.simpleMessage(
      "This resource is unplayable. Auto-skip and clean up invalid tracks?",
    ),
    "discover_badge_music_pick": MessageLookupByLibrary.simpleMessage("Pick"),
    "discover_featured": MessageLookupByLibrary.simpleMessage("Featured"),
    "discover_featured_podcasts": MessageLookupByLibrary.simpleMessage(
      "Featured Podcasts",
    ),
    "discover_new_tab_debut": MessageLookupByLibrary.simpleMessage(
      "New Debuts",
    ),
    "discover_new_tab_kichiku_zone": MessageLookupByLibrary.simpleMessage(
      "Kichiku Zone",
    ),
    "discover_new_tab_music_zone": MessageLookupByLibrary.simpleMessage(
      "Music Zone",
    ),
    "discover_play_all_count": m2,
    "discover_podcast_acg": MessageLookupByLibrary.simpleMessage("ACG Talk"),
    "discover_podcast_audiobooks": MessageLookupByLibrary.simpleMessage(
      "Audiobooks",
    ),
    "discover_podcast_radio": MessageLookupByLibrary.simpleMessage("Radio"),
    "discover_podcast_storytelling": MessageLookupByLibrary.simpleMessage(
      "Storytelling",
    ),
    "discover_podcast_tech_culture": MessageLookupByLibrary.simpleMessage(
      "Tech & Culture",
    ),
    "discover_refresh_last_read": MessageLookupByLibrary.simpleMessage(
      "Last read here, tap to refresh",
    ),
    "discover_section_bili_feed_subtitle": MessageLookupByLibrary.simpleMessage(
      "Personalized feed",
    ),
    "discover_section_bili_feed_title": MessageLookupByLibrary.simpleMessage(
      "Bili Feed",
    ),
    "discover_section_hot_subtitle": MessageLookupByLibrary.simpleMessage(
      "Top Bilibili music",
    ),
    "discover_section_hot_title": MessageLookupByLibrary.simpleMessage(
      "Hot Hits",
    ),
    "discover_section_new_zone": MessageLookupByLibrary.simpleMessage(
      "New Releases & Music Zone",
    ),
    "discover_section_podcasts_subtitle": MessageLookupByLibrary.simpleMessage(
      "Talks & radio",
    ),
    "discover_section_roam_subtitle": MessageLookupByLibrary.simpleMessage(
      "Fresh & region picks",
    ),
    "discover_section_roam_title": MessageLookupByLibrary.simpleMessage(
      "Music Roam",
    ),
    "discover_tab_channels": MessageLookupByLibrary.simpleMessage("Channels"),
    "discover_tab_for_you": MessageLookupByLibrary.simpleMessage("For You"),
    "discover_tab_hot": MessageLookupByLibrary.simpleMessage("Hot"),
    "discover_tab_new": MessageLookupByLibrary.simpleMessage("New"),
    "discover_tab_podcasts": MessageLookupByLibrary.simpleMessage("Podcasts"),
    "discover_views_count": m3,
    "discover_views_ten_thousand": m4,
    "item_options_add_to_play_list": MessageLookupByLibrary.simpleMessage(
      "Add to Playlist",
    ),
    "live_badge_followed": MessageLookupByLibrary.simpleMessage("Followed"),
    "live_badge_live": MessageLookupByLibrary.simpleMessage("LIVE"),
    "live_enter_room": MessageLookupByLibrary.simpleMessage("Enter Live Room"),
    "live_followed_empty": MessageLookupByLibrary.simpleMessage(
      "No followed streamers are live",
    ),
    "live_followed_section": MessageLookupByLibrary.simpleMessage(
      "Followed Live Rooms",
    ),
    "live_recommend_section": MessageLookupByLibrary.simpleMessage(
      "Recommended Live Rooms",
    ),
    "live_search_hint": MessageLookupByLibrary.simpleMessage(
      "Search live rooms",
    ),
    "live_stop_listening": MessageLookupByLibrary.simpleMessage("Stop Live"),
    "live_stream_load_failed": MessageLookupByLibrary.simpleMessage(
      "Failed to load live audio stream",
    ),
    "number_hundred_million": MessageLookupByLibrary.simpleMessage("100M"),
    "number_million": MessageLookupByLibrary.simpleMessage("M"),
    "number_ten_million": MessageLookupByLibrary.simpleMessage("10M"),
    "number_ten_thousand": MessageLookupByLibrary.simpleMessage("10K"),
    "number_thousand": MessageLookupByLibrary.simpleMessage("K"),
    "pages_discover_category_feed": MessageLookupByLibrary.simpleMessage(
      "Feed",
    ),
    "pages_discover_category_history": MessageLookupByLibrary.simpleMessage(
      "History",
    ),
    "pages_discover_category_kichiku_rank":
        MessageLookupByLibrary.simpleMessage("Kichiku Ranking"),
    "pages_discover_category_live": MessageLookupByLibrary.simpleMessage(
      "Live",
    ),
    "pages_discover_category_music_rank": MessageLookupByLibrary.simpleMessage(
      "Music Ranking",
    ),
    "pages_discover_category_rank": MessageLookupByLibrary.simpleMessage(
      "Ranking",
    ),
    "pages_discover_category_recommend": MessageLookupByLibrary.simpleMessage(
      "Recommend",
    ),
    "pages_discover_category_subscribe": MessageLookupByLibrary.simpleMessage(
      "Following",
    ),
    "pages_discover_error_network": MessageLookupByLibrary.simpleMessage(
      "Network error or API restricted. Please retry.",
    ),
    "pages_discover_error_rank_risk": MessageLookupByLibrary.simpleMessage(
      "Network error or API restricted. Please retry.\nRankings have strict restrictions. Try logging in if not already.",
    ),
    "pages_discover_feed_not_logged_in": MessageLookupByLibrary.simpleMessage(
      "Not logged in. Cannot view feed.",
    ),
    "pages_discover_history_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Not logged in. Cannot view history.",
        ),
    "pages_discover_live_developing": MessageLookupByLibrary.simpleMessage(
      "Live feature under development",
    ),
    "pages_discover_refresh_toast": MessageLookupByLibrary.simpleMessage(
      "Tap again to refresh",
    ),
    "pages_discover_refresh_too_frequent": MessageLookupByLibrary.simpleMessage(
      "Tap again to refresh",
    ),
    "pages_discover_subscribe_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Not logged in. Cannot view following list.",
        ),
    "pages_discover_tag_feed": MessageLookupByLibrary.simpleMessage("Feed"),
    "pages_discover_tag_live": MessageLookupByLibrary.simpleMessage("Live"),
    "pages_discover_tag_ranking": MessageLookupByLibrary.simpleMessage(
      "Ranking",
    ),
    "pages_discover_tag_ranking_category_kichiku":
        MessageLookupByLibrary.simpleMessage("Kichiku Ranking"),
    "pages_discover_tag_ranking_category_music":
        MessageLookupByLibrary.simpleMessage("Music Ranking"),
    "pages_libiray_create_local_song_list":
        MessageLookupByLibrary.simpleMessage("Create Local Playlist"),
    "pages_libiray_create_online_bilibili_folder":
        MessageLookupByLibrary.simpleMessage("Create Bilibili Favorites"),
    "pages_library_category_collections": MessageLookupByLibrary.simpleMessage(
      "Collections",
    ),
    "pages_library_category_create_local": MessageLookupByLibrary.simpleMessage(
      "New Playlist",
    ),
    "pages_library_category_empty_local": MessageLookupByLibrary.simpleMessage(
      "No local playlists",
    ),
    "pages_library_category_empty_online": m5,
    "pages_library_category_empty_parts": MessageLookupByLibrary.simpleMessage(
      "No local multi-part collections yet. You can save multi-part videos to your local parts list from the player.",
    ),
    "pages_library_category_favorites": MessageLookupByLibrary.simpleMessage(
      "Favorites",
    ),
    "pages_library_category_go_bilibili": MessageLookupByLibrary.simpleMessage(
      "Go to Bilibili",
    ),
    "pages_library_category_local": MessageLookupByLibrary.simpleMessage(
      "Local Playlists",
    ),
    "pages_library_category_login": MessageLookupByLibrary.simpleMessage(
      "Login",
    ),
    "pages_library_category_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Not logged in. Please login to view.",
        ),
    "pages_library_download_action_add_to_playlist":
        MessageLookupByLibrary.simpleMessage("Add to Playlist"),
    "pages_library_download_action_add_to_sheet":
        MessageLookupByLibrary.simpleMessage("Add to Playlist Sheet"),
    "pages_library_download_action_cancel":
        MessageLookupByLibrary.simpleMessage("Cancel Download"),
    "pages_library_download_action_delete":
        MessageLookupByLibrary.simpleMessage("Delete"),
    "pages_library_download_action_detail":
        MessageLookupByLibrary.simpleMessage("View Details"),
    "pages_library_download_delete_all": MessageLookupByLibrary.simpleMessage(
      "Delete All",
    ),
    "pages_library_download_delete_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Are you sure to delete all download tasks and files?",
        ),
    "pages_library_download_empty": MessageLookupByLibrary.simpleMessage(
      "No downloads",
    ),
    "pages_library_download_manager": MessageLookupByLibrary.simpleMessage(
      "Download Manager",
    ),
    "pages_library_download_pause_all": MessageLookupByLibrary.simpleMessage(
      "Pause All",
    ),
    "pages_library_download_pause_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Are you sure to pause all active downloads?",
        ),
    "pages_library_download_resume_all": MessageLookupByLibrary.simpleMessage(
      "Resume All",
    ),
    "pages_library_download_resume_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Are you sure to resume all downloads?",
        ),
    "pages_library_download_status_completed":
        MessageLookupByLibrary.simpleMessage("Downloaded"),
    "pages_library_download_status_downloading":
        MessageLookupByLibrary.simpleMessage("Downloading"),
    "pages_library_download_status_failed":
        MessageLookupByLibrary.simpleMessage("Failed"),
    "pages_library_download_status_queued":
        MessageLookupByLibrary.simpleMessage("Queued"),
    "pages_library_online_clone": MessageLookupByLibrary.simpleMessage(
      "Clone Playlist",
    ),
    "pages_library_online_clone_confirm": m6,
    "pages_library_online_clone_failed": m7,
    "pages_library_online_clone_success": MessageLookupByLibrary.simpleMessage(
      "Cloned to local playlist",
    ),
    "pages_library_online_delete_failed": MessageLookupByLibrary.simpleMessage(
      "Delete failed",
    ),
    "pages_library_online_delete_fav": MessageLookupByLibrary.simpleMessage(
      "Delete Favorites",
    ),
    "pages_library_online_delete_fav_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Delete this favorite folder? This cannot be undone.",
        ),
    "pages_library_online_delete_success": MessageLookupByLibrary.simpleMessage(
      "Deleted successfully",
    ),
    "pages_library_online_edit_failed": MessageLookupByLibrary.simpleMessage(
      "Edit failed",
    ),
    "pages_library_online_edit_fav": MessageLookupByLibrary.simpleMessage(
      "Edit Favorites",
    ),
    "pages_library_online_edit_intro": MessageLookupByLibrary.simpleMessage(
      "Intro",
    ),
    "pages_library_online_edit_public": MessageLookupByLibrary.simpleMessage(
      "Public Favorites",
    ),
    "pages_library_online_edit_save": MessageLookupByLibrary.simpleMessage(
      "Save",
    ),
    "pages_library_online_edit_success": MessageLookupByLibrary.simpleMessage(
      "Edited successfully",
    ),
    "pages_library_online_edit_title": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "pages_library_online_remove_failed": MessageLookupByLibrary.simpleMessage(
      "Remove failed",
    ),
    "pages_library_online_remove_success": MessageLookupByLibrary.simpleMessage(
      "Removed",
    ),
    "pages_library_online_remove_video": MessageLookupByLibrary.simpleMessage(
      "Remove Video",
    ),
    "pages_library_online_remove_video_confirm": m8,
    "pages_library_playlist_create": MessageLookupByLibrary.simpleMessage(
      "Create Playlist",
    ),
    "pages_library_playlist_delete_confirm": m9,
    "pages_library_playlist_desc": MessageLookupByLibrary.simpleMessage(
      "Description (Optional)",
    ),
    "pages_library_playlist_download_confirm":
        MessageLookupByLibrary.simpleMessage("Download this playlist?"),
    "pages_library_playlist_download_started":
        MessageLookupByLibrary.simpleMessage("All added to download queue"),
    "pages_library_playlist_edit": MessageLookupByLibrary.simpleMessage(
      "Edit Playlist",
    ),
    "pages_library_playlist_empty": MessageLookupByLibrary.simpleMessage(
      "No songs",
    ),
    "pages_library_playlist_menu_remove": MessageLookupByLibrary.simpleMessage(
      "Remove from Playlist",
    ),
    "pages_library_playlist_menu_rename": MessageLookupByLibrary.simpleMessage(
      "Rename",
    ),
    "pages_library_playlist_menu_reset_title":
        MessageLookupByLibrary.simpleMessage("Reset to Original Title"),
    "pages_library_playlist_name": MessageLookupByLibrary.simpleMessage(
      "Playlist Name",
    ),
    "pages_library_playlist_play_replace_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Current playlist is not empty. Replace it?",
        ),
    "pages_library_playlist_rename_dialog_label":
        MessageLookupByLibrary.simpleMessage("Title"),
    "pages_library_playlist_rename_dialog_title":
        MessageLookupByLibrary.simpleMessage("Rename"),
    "pages_lock_screen_locked": MessageLookupByLibrary.simpleMessage(
      "App Locked",
    ),
    "pages_lock_screen_unlock": MessageLookupByLibrary.simpleMessage("Unlock"),
    "pages_search_hint_search_input": MessageLookupByLibrary.simpleMessage(
      "Search...",
    ),
    "pages_search_no_result": MessageLookupByLibrary.simpleMessage(
      "No result, possibly due to network issues or API restrictions. Please retry.\nIf not logged in, try logging in and retrying.",
    ),
    "pages_search_tag_collection": MessageLookupByLibrary.simpleMessage(
      "Collection",
    ),
    "pages_search_tag_live": MessageLookupByLibrary.simpleMessage("Live"),
    "pages_search_tag_user": MessageLookupByLibrary.simpleMessage("User"),
    "pages_search_tag_video": MessageLookupByLibrary.simpleMessage("Video"),
    "pages_search_tag_video_hint": MessageLookupByLibrary.simpleMessage(
      "Input keywords to search",
    ),
    "pages_settings_about_agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "pages_settings_about_check_update": MessageLookupByLibrary.simpleMessage(
      "Check Update",
    ),
    "pages_settings_about_developer": MessageLookupByLibrary.simpleMessage(
      "Developer",
    ),
    "pages_settings_about_disagree_and_exit":
        MessageLookupByLibrary.simpleMessage("Disagree and Exit"),
    "pages_settings_about_eurl": MessageLookupByLibrary.simpleMessage("EULA"),
    "pages_settings_about_github": MessageLookupByLibrary.simpleMessage(
      "GitHub",
    ),
    "pages_settings_about_open_source_license":
        MessageLookupByLibrary.simpleMessage("Open Source License"),
    "pages_settings_about_qa": MessageLookupByLibrary.simpleMessage("Q&A"),
    "pages_settings_appearance_always_turn_on":
        MessageLookupByLibrary.simpleMessage("Keep Screen On"),
    "pages_settings_appearance_always_turn_on_description":
        MessageLookupByLibrary.simpleMessage(
          "If playing, the screen will not turn off.",
        ),
    "pages_settings_appearance_dark_mode": MessageLookupByLibrary.simpleMessage(
      "Dark Mode",
    ),
    "pages_settings_appearance_dark_mode_dark":
        MessageLookupByLibrary.simpleMessage("Always Dark"),
    "pages_settings_appearance_dark_mode_light":
        MessageLookupByLibrary.simpleMessage("Always Light"),
    "pages_settings_appearance_dark_mode_system":
        MessageLookupByLibrary.simpleMessage("Follow System"),
    "pages_settings_appearance_experimental":
        MessageLookupByLibrary.simpleMessage("Experimental"),
    "pages_settings_appearance_global": MessageLookupByLibrary.simpleMessage(
      "Global",
    ),
    "pages_settings_appearance_legacy_ui": MessageLookupByLibrary.simpleMessage(
      "Legacy UI",
    ),
    "pages_settings_appearance_legacy_ui_desc":
        MessageLookupByLibrary.simpleMessage(
          "Use the legacy UI from v1.0.0 and earlier",
        ),
    "pages_settings_appearance_liquid_glass":
        MessageLookupByLibrary.simpleMessage("Liquid Glass"),
    "pages_settings_appearance_liquid_glass_desc":
        MessageLookupByLibrary.simpleMessage(
          "Redesign UI with iOS 26 Liquid Glass",
        ),
    "pages_settings_appearance_liquid_glass_low_power":
        MessageLookupByLibrary.simpleMessage("Low Power Mode"),
    "pages_settings_appearance_liquid_glass_low_power_desc":
        MessageLookupByLibrary.simpleMessage(
          "Reduce glass effects to ease rendering load",
        ),
    "pages_settings_appearance_liquid_glass_quality":
        MessageLookupByLibrary.simpleMessage("Liquid Glass Quality"),
    "pages_settings_appearance_liquid_glass_quality_balanced":
        MessageLookupByLibrary.simpleMessage("Balanced (Default)"),
    "pages_settings_appearance_liquid_glass_quality_desc":
        MessageLookupByLibrary.simpleMessage(
          "Balance frosted readability, optical effects, and battery life",
        ),
    "pages_settings_appearance_liquid_glass_quality_high":
        MessageLookupByLibrary.simpleMessage("High Quality"),
    "pages_settings_appearance_liquid_glass_quality_low":
        MessageLookupByLibrary.simpleMessage("Power Saving"),
    "pages_settings_appearance_monet_active":
        MessageLookupByLibrary.simpleMessage("Using system wallpaper palette"),
    "pages_settings_appearance_monet_color":
        MessageLookupByLibrary.simpleMessage("Dynamic Color"),
    "pages_settings_appearance_monet_color_desc":
        MessageLookupByLibrary.simpleMessage(
          "Adapt theme palette to system wallpaper",
        ),
    "pages_settings_appearance_monet_disabled_by_glass":
        MessageLookupByLibrary.simpleMessage(
          "Disabled while Liquid Glass is active",
        ),
    "pages_settings_appearance_music_player_mode":
        MessageLookupByLibrary.simpleMessage("Music Player Style"),
    "pages_settings_appearance_music_player_mode_desc":
        MessageLookupByLibrary.simpleMessage(
          "Switch Discover to a music & podcast player layout while keeping Bilibili channels",
        ),
    "pages_settings_appearance_pages": MessageLookupByLibrary.simpleMessage(
      "Pages",
    ),
    "pages_settings_appearance_pickup_color":
        MessageLookupByLibrary.simpleMessage("Pick Color"),
    "pages_settings_appearance_player": MessageLookupByLibrary.simpleMessage(
      "Player",
    ),
    "pages_settings_appearance_player_background":
        MessageLookupByLibrary.simpleMessage("Player Background"),
    "pages_settings_appearance_player_background_blur":
        MessageLookupByLibrary.simpleMessage("Blur"),
    "pages_settings_appearance_player_background_description":
        MessageLookupByLibrary.simpleMessage("Choose player background style"),
    "pages_settings_appearance_player_background_gaussian_blur":
        MessageLookupByLibrary.simpleMessage("Gaussian Blur"),
    "pages_settings_appearance_player_background_gradient":
        MessageLookupByLibrary.simpleMessage("Gradient"),
    "pages_settings_appearance_player_background_none":
        MessageLookupByLibrary.simpleMessage("None"),
    "pages_settings_appearance_startup_page":
        MessageLookupByLibrary.simpleMessage("Startup Page"),
    "pages_settings_appearance_startup_page_discover":
        MessageLookupByLibrary.simpleMessage("Discover"),
    "pages_settings_appearance_startup_page_discover_order":
        MessageLookupByLibrary.simpleMessage("Discover Page Order"),
    "pages_settings_appearance_startup_page_discover_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("Hide this widget in Discover?"),
    "pages_settings_appearance_startup_page_discover_order_show_ask":
        MessageLookupByLibrary.simpleMessage("Show this widget in Discover?"),
    "pages_settings_appearance_startup_page_library":
        MessageLookupByLibrary.simpleMessage("Library"),
    "pages_settings_appearance_startup_page_library_order":
        MessageLookupByLibrary.simpleMessage("Library Page Order"),
    "pages_settings_appearance_startup_page_library_order_collection":
        MessageLookupByLibrary.simpleMessage("Collections"),
    "pages_settings_appearance_startup_page_library_order_folder":
        MessageLookupByLibrary.simpleMessage("Favorites"),
    "pages_settings_appearance_startup_page_library_order_hide":
        MessageLookupByLibrary.simpleMessage("Hide Widget"),
    "pages_settings_appearance_startup_page_library_order_hide_ask":
        MessageLookupByLibrary.simpleMessage("Hide this widget in Library?"),
    "pages_settings_appearance_startup_page_library_order_show":
        MessageLookupByLibrary.simpleMessage("Show Widget"),
    "pages_settings_appearance_startup_page_library_order_show_ask":
        MessageLookupByLibrary.simpleMessage("Show this widget in Library?"),
    "pages_settings_appearance_startup_page_library_order_songlist":
        MessageLookupByLibrary.simpleMessage("Local Playlist"),
    "pages_settings_appearance_theme_color":
        MessageLookupByLibrary.simpleMessage("Theme Color"),
    "pages_settings_appearance_track_list_style":
        MessageLookupByLibrary.simpleMessage("Track List Style"),
    "pages_settings_appearance_track_list_style_card":
        MessageLookupByLibrary.simpleMessage("Card List"),
    "pages_settings_appearance_track_list_style_grid":
        MessageLookupByLibrary.simpleMessage("Card Grid"),
    "pages_settings_appearance_track_list_style_seamless":
        MessageLookupByLibrary.simpleMessage("Seamless List"),
    "pages_settings_tag_about": MessageLookupByLibrary.simpleMessage("About"),
    "pages_settings_tag_appearance": MessageLookupByLibrary.simpleMessage(
      "Appearance",
    ),
    "pages_settings_tag_download": MessageLookupByLibrary.simpleMessage(
      "Download",
    ),
    "pages_settings_tag_download_cache_clear_cache":
        MessageLookupByLibrary.simpleMessage("Clear Music Cache"),
    "pages_settings_tag_download_cache_clear_cache_cleared":
        MessageLookupByLibrary.simpleMessage("Cache Cleared"),
    "pages_settings_tag_download_cache_clear_cache_description":
        MessageLookupByLibrary.simpleMessage(
          "Delete all cached tracks and reset stats?",
        ),
    "pages_settings_tag_download_cache_used":
        MessageLookupByLibrary.simpleMessage("Used"),
    "pages_settings_tag_download_clear": MessageLookupByLibrary.simpleMessage(
      "Clear All Downloads",
    ),
    "pages_settings_tag_download_default_quality":
        MessageLookupByLibrary.simpleMessage("Default Download Quality"),
    "pages_settings_tag_download_download_clear_downloaded":
        MessageLookupByLibrary.simpleMessage("Clear All Downloads"),
    "pages_settings_tag_download_download_clear_downloaded_cleared":
        MessageLookupByLibrary.simpleMessage("Downloads Cleared"),
    "pages_settings_tag_download_download_clear_downloaded_description":
        MessageLookupByLibrary.simpleMessage(
          "Delete all downloaded tracks? This cannot be undone.",
        ),
    "pages_settings_tag_download_other_cache_cannot_less_than_10":
        MessageLookupByLibrary.simpleMessage("Cache cannot be less than 10MB"),
    "pages_settings_tag_download_other_cache_clean_cleaned":
        MessageLookupByLibrary.simpleMessage("Cleaned"),
    "pages_settings_tag_download_other_cache_clean_description_dialog":
        MessageLookupByLibrary.simpleMessage("Clear image and page caches?"),
    "pages_settings_tag_download_other_cache_clean_dialog":
        MessageLookupByLibrary.simpleMessage("Clear Others Cache"),
    "pages_settings_tag_download_other_limitation_description":
        MessageLookupByLibrary.simpleMessage(
          "Images, Status And Database Cache",
        ),
    "pages_settings_tag_download_other_limitation_title":
        MessageLookupByLibrary.simpleMessage("Limitation of Others Cache"),
    "pages_settings_tag_download_other_set_limitation_dialog_title":
        MessageLookupByLibrary.simpleMessage("Set limitation for others cache"),
    "pages_settings_tag_download_other_set_limitation_min":
        MessageLookupByLibrary.simpleMessage("Minimum"),
    "pages_settings_tag_download_other_title":
        MessageLookupByLibrary.simpleMessage("Others Cache"),
    "pages_settings_tag_download_performance":
        MessageLookupByLibrary.simpleMessage("Performance & Download"),
    "pages_settings_tag_download_performance_cache":
        MessageLookupByLibrary.simpleMessage("Cache"),
    "pages_settings_tag_download_performance_cache_limit":
        MessageLookupByLibrary.simpleMessage("Cache Limit"),
    "pages_settings_tag_download_performance_cache_limit_description":
        MessageLookupByLibrary.simpleMessage("Cache reduces data usage"),
    "pages_settings_tag_general": MessageLookupByLibrary.simpleMessage(
      "General",
    ),
    "pages_settings_tag_general_development":
        MessageLookupByLibrary.simpleMessage("Developer Options"),
    "pages_settings_tag_general_development_debug":
        MessageLookupByLibrary.simpleMessage("Debug Mode"),
    "pages_settings_tag_general_development_enable_alert":
        MessageLookupByLibrary.simpleMessage(
          "Enabling debug mode will output logs to the console, which may contain sensitive information. Please only enable this for testing or when exporting logs for bug reporting.",
        ),
    "pages_settings_tag_general_development_enabled_toast":
        MessageLookupByLibrary.simpleMessage(
          "Debug mode enabled. Restart recommended for console output to take effect.",
        ),
    "pages_settings_tag_general_development_log_export":
        MessageLookupByLibrary.simpleMessage("Export Logs"),
    "pages_settings_tag_general_development_log_level":
        MessageLookupByLibrary.simpleMessage("Log Level"),
    "pages_settings_tag_general_development_log_level_debug":
        MessageLookupByLibrary.simpleMessage("Debug"),
    "pages_settings_tag_general_development_log_level_error":
        MessageLookupByLibrary.simpleMessage("Error"),
    "pages_settings_tag_general_development_log_level_info":
        MessageLookupByLibrary.simpleMessage("Info"),
    "pages_settings_tag_general_development_log_level_verbose":
        MessageLookupByLibrary.simpleMessage("Verbose"),
    "pages_settings_tag_general_development_log_level_warning":
        MessageLookupByLibrary.simpleMessage("Warning"),
    "pages_settings_tag_general_global": MessageLookupByLibrary.simpleMessage(
      "Global",
    ),
    "pages_settings_tag_general_global_language":
        MessageLookupByLibrary.simpleMessage("Language"),
    "pages_settings_tag_general_global_language_system":
        MessageLookupByLibrary.simpleMessage("Follow System"),
    "pages_settings_tag_general_initial": MessageLookupByLibrary.simpleMessage(
      "Initialize",
    ),
    "pages_settings_tag_general_initial_reset_app":
        MessageLookupByLibrary.simpleMessage("Reset App"),
    "pages_settings_tag_general_initial_reset_app_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "Erase all data and settings, then restart?",
        ),
    "pages_settings_tag_general_initial_reset_settings":
        MessageLookupByLibrary.simpleMessage("Reset Settings"),
    "pages_settings_tag_general_initial_reset_settings_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "Reset settings to default?\n(Login status and local playlists will not be cleared)",
        ),
    "pages_settings_tag_general_update": MessageLookupByLibrary.simpleMessage(
      "Update",
    ),
    "pages_settings_tag_general_update_auto_check":
        MessageLookupByLibrary.simpleMessage("Auto Check Update"),
    "pages_settings_tag_general_update_check_beta":
        MessageLookupByLibrary.simpleMessage("Check Beta Update"),
    "pages_settings_tag_network": MessageLookupByLibrary.simpleMessage(
      "Network",
    ),
    "pages_settings_tag_network_interface_request":
        MessageLookupByLibrary.simpleMessage("API Request"),
    "pages_settings_tag_network_interface_request_retry":
        MessageLookupByLibrary.simpleMessage("Retry Count"),
    "pages_settings_tag_network_interface_request_retry_description":
        MessageLookupByLibrary.simpleMessage(
          "Retries on network error or parsing failure",
        ),
    "pages_settings_tag_network_play_history":
        MessageLookupByLibrary.simpleMessage("History"),
    "pages_settings_tag_network_play_history_location":
        MessageLookupByLibrary.simpleMessage("Locate Online Play History"),
    "pages_settings_tag_network_play_history_location_description":
        MessageLookupByLibrary.simpleMessage("Resume from cloud history"),
    "pages_settings_tag_network_play_history_report":
        MessageLookupByLibrary.simpleMessage("Report Play History"),
    "pages_settings_tag_network_play_history_report_delay":
        MessageLookupByLibrary.simpleMessage("Report Delay"),
    "pages_settings_tag_network_play_history_report_delay_description":
        MessageLookupByLibrary.simpleMessage("Delay before reporting progress"),
    "pages_settings_tag_network_play_history_report_description":
        MessageLookupByLibrary.simpleMessage("Sync play history to Bilibili"),
    "pages_settings_tag_network_request_delay":
        MessageLookupByLibrary.simpleMessage("Request Delay"),
    "pages_settings_tag_network_request_delay_description":
        MessageLookupByLibrary.simpleMessage("Reduce risk of being blocked"),
    "pages_settings_tag_player": MessageLookupByLibrary.simpleMessage("Player"),
    "pages_settings_tag_player_auto_next": MessageLookupByLibrary.simpleMessage(
      "Auto Next",
    ),
    "pages_settings_tag_player_auto_next_suggest":
        MessageLookupByLibrary.simpleMessage("Recommend Next"),
    "pages_settings_tag_player_auto_next_suggest_description":
        MessageLookupByLibrary.simpleMessage(
          "Auto-load next video recommendations",
        ),
    "pages_settings_tag_player_auto_next_suggest_dialog_msg":
        MessageLookupByLibrary.simpleMessage(
          "If enabled, switching to the next video will automatically fetch recommendations and replace the current playlist.\n\nThis conflicts with loop mode. Enabling this will disable loop mode and take over the playlist.",
        ),
    "pages_settings_tag_player_codec": MessageLookupByLibrary.simpleMessage(
      "Codec",
    ),
    "pages_settings_tag_player_codec_clear_unavailable":
        MessageLookupByLibrary.simpleMessage("Skip Unavailable"),
    "pages_settings_tag_player_codec_clear_unavailable_description":
        MessageLookupByLibrary.simpleMessage(
          "Auto-skip and remove unavailable tracks",
        ),
    "pages_settings_tag_player_codec_online_default_quality":
        MessageLookupByLibrary.simpleMessage("Default Online Quality"),
    "pages_settings_tag_player_comment": MessageLookupByLibrary.simpleMessage(
      "Comment",
    ),
    "pages_settings_tag_player_comment_description":
        MessageLookupByLibrary.simpleMessage(
          "Show comments page in video detail",
        ),
    "pages_settings_tag_player_comment_title":
        MessageLookupByLibrary.simpleMessage("Show Comments"),
    "pages_settings_tag_player_control": MessageLookupByLibrary.simpleMessage(
      "Control",
    ),
    "pages_settings_tag_player_control_auto_play":
        MessageLookupByLibrary.simpleMessage("Auto Play"),
    "pages_settings_tag_player_control_auto_play_description":
        MessageLookupByLibrary.simpleMessage(
          "Resume playback if playing on exit",
        ),
    "pages_settings_tag_player_control_quick_play":
        MessageLookupByLibrary.simpleMessage("Quick Play"),
    "pages_settings_tag_player_control_quick_play_description":
        MessageLookupByLibrary.simpleMessage("Play directly on track tap"),
    "pages_settings_tag_player_control_quick_playlist_replace":
        MessageLookupByLibrary.simpleMessage("Quick Playlist Replace"),
    "pages_settings_tag_player_control_quick_playlist_replace_description":
        MessageLookupByLibrary.simpleMessage("Skip queue replace prompt"),
    "pages_settings_tag_player_control_save_progress":
        MessageLookupByLibrary.simpleMessage("Save Progress"),
    "pages_settings_tag_player_control_save_progress_description":
        MessageLookupByLibrary.simpleMessage(
          "Restore playback position on launch",
        ),
    "pages_settings_tag_search": MessageLookupByLibrary.simpleMessage("Search"),
    "pages_settings_tag_search_local_history":
        MessageLookupByLibrary.simpleMessage("Local Search History"),
    "pages_settings_tag_search_local_history_limit":
        MessageLookupByLibrary.simpleMessage("History Limit"),
    "pages_settings_tag_search_local_history_limit_now":
        MessageLookupByLibrary.simpleMessage("Current Limit"),
    "pages_settings_tag_search_suggest": MessageLookupByLibrary.simpleMessage(
      "Search Suggest",
    ),
    "pages_settings_tag_search_suggest_hint":
        MessageLookupByLibrary.simpleMessage("Show suggestions when typing"),
    "pages_settings_tag_search_suggest_title":
        MessageLookupByLibrary.simpleMessage("Show Search Suggest"),
    "pages_settings_tag_security": MessageLookupByLibrary.simpleMessage(
      "Security",
    ),
    "pages_settings_tag_security_biometrics":
        MessageLookupByLibrary.simpleMessage("Biometrics"),
    "pages_settings_tag_security_biometrics_windows_inapplicable":
        MessageLookupByLibrary.simpleMessage("Not applicable on Windows"),
    "pages_settings_tag_security_hide_in_task":
        MessageLookupByLibrary.simpleMessage("Blur in Multitasking"),
    "pages_settings_tag_security_lock": MessageLookupByLibrary.simpleMessage(
      "Lock",
    ),
    "pages_settings_tag_security_lock_delay":
        MessageLookupByLibrary.simpleMessage("Lock Delay"),
    "pages_settings_tag_security_lock_delay_custom_input":
        MessageLookupByLibrary.simpleMessage("Input Minutes"),
    "pages_settings_tag_security_lock_delay_everytime":
        MessageLookupByLibrary.simpleMessage("Every Switch"),
    "pages_tag_discover": MessageLookupByLibrary.simpleMessage("Discover"),
    "pages_tag_library": MessageLookupByLibrary.simpleMessage("Library"),
    "pages_tag_settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "play_control_mode_loop": MessageLookupByLibrary.simpleMessage("Loop List"),
    "play_control_mode_random_continue": MessageLookupByLibrary.simpleMessage(
      "Recommend Next",
    ),
    "play_control_mode_sequence": MessageLookupByLibrary.simpleMessage(
      "Sequence",
    ),
    "play_control_mode_shuffle": MessageLookupByLibrary.simpleMessage(
      "Shuffle",
    ),
    "play_control_mode_single": MessageLookupByLibrary.simpleMessage(
      "Loop Single",
    ),
    "play_control_mode_timer_stop": MessageLookupByLibrary.simpleMessage(
      "Timer Stop",
    ),
    "play_control_next": MessageLookupByLibrary.simpleMessage("Next"),
    "play_control_pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "play_control_previous": MessageLookupByLibrary.simpleMessage("Previous"),
    "play_control_resume": MessageLookupByLibrary.simpleMessage("Resume"),
    "play_control_stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "player_confirm_cancel_timer": MessageLookupByLibrary.simpleMessage(
      "Cancel the sleep timer?",
    ),
    "sb_about": MessageLookupByLibrary.simpleMessage("About SponsorBlock"),
    "sb_advanced_section": MessageLookupByLibrary.simpleMessage("Advanced"),
    "sb_categories_section": MessageLookupByLibrary.simpleMessage(
      "Categories & Actions",
    ),
    "sb_category_update_failed": MessageLookupByLibrary.simpleMessage(
      "Failed to update category",
    ),
    "sb_category_updated": MessageLookupByLibrary.simpleMessage(
      "Category updated",
    ),
    "sb_change_category": MessageLookupByLibrary.simpleMessage(
      "Change Category",
    ),
    "sb_choose_action": MessageLookupByLibrary.simpleMessage("Choose Action"),
    "sb_downvote": MessageLookupByLibrary.simpleMessage("Downvote"),
    "sb_enable": MessageLookupByLibrary.simpleMessage("Enable SponsorBlock"),
    "sb_enable_desc": MessageLookupByLibrary.simpleMessage(
      "Auto-skip sponsors, intros, and outros",
    ),
    "sb_input_seconds": MessageLookupByLibrary.simpleMessage("Seconds"),
    "sb_jump_to_segment": MessageLookupByLibrary.simpleMessage(
      "Jump to segment",
    ),
    "sb_min_duration": MessageLookupByLibrary.simpleMessage(
      "Minimum Segment Duration",
    ),
    "sb_min_duration_desc": MessageLookupByLibrary.simpleMessage(
      "Ignore segments shorter than this",
    ),
    "sb_no_segments": MessageLookupByLibrary.simpleMessage(
      "No SponsorBlock segments for this track",
    ),
    "sb_not_generated": MessageLookupByLibrary.simpleMessage("Not generated"),
    "sb_random": MessageLookupByLibrary.simpleMessage("Random"),
    "sb_reset_categories": MessageLookupByLibrary.simpleMessage(
      "Reset Category Defaults",
    ),
    "sb_reset_categories_done": MessageLookupByLibrary.simpleMessage(
      "Category defaults restored",
    ),
    "sb_segment_info": MessageLookupByLibrary.simpleMessage("Segment Info"),
    "sb_select_new_category": MessageLookupByLibrary.simpleMessage(
      "Select New Category",
    ),
    "sb_server_status": MessageLookupByLibrary.simpleMessage("Server Status"),
    "sb_server_status_desc": MessageLookupByLibrary.simpleMessage(
      "Tap to test server connection",
    ),
    "sb_server_url": MessageLookupByLibrary.simpleMessage("Server URL"),
    "sb_set_color_title": m10,
    "sb_settings": MessageLookupByLibrary.simpleMessage(
      "SponsorBlock Settings",
    ),
    "sb_settings_desc": MessageLookupByLibrary.simpleMessage(
      "Configure skip rules, categories, and colors",
    ),
    "sb_show_skip_toast": MessageLookupByLibrary.simpleMessage(
      "Show Skip Toast",
    ),
    "sb_show_skip_toast_desc": MessageLookupByLibrary.simpleMessage(
      "Show toast when auto-skipping",
    ),
    "sb_skip_prompt": m11,
    "sb_skip_segment": MessageLookupByLibrary.simpleMessage("Skip segment"),
    "sb_status_checking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "sb_status_error": MessageLookupByLibrary.simpleMessage("Error"),
    "sb_status_ok": MessageLookupByLibrary.simpleMessage("Online"),
    "sb_title": MessageLookupByLibrary.simpleMessage("Bilibili SponsorBlock"),
    "sb_track_skip_count": MessageLookupByLibrary.simpleMessage(
      "Track Skip Stats",
    ),
    "sb_track_skip_count_desc": MessageLookupByLibrary.simpleMessage(
      "Send skip counts to server",
    ),
    "sb_upvote": MessageLookupByLibrary.simpleMessage("Upvote"),
    "sb_user_id": MessageLookupByLibrary.simpleMessage("User ID"),
    "sb_user_id_hint": MessageLookupByLibrary.simpleMessage(
      "At least 30 characters",
    ),
    "sb_user_id_min_error": MessageLookupByLibrary.simpleMessage(
      "User ID must be at least 30 characters",
    ),
    "sb_user_stats": MessageLookupByLibrary.simpleMessage(
      "Contributions & Stats",
    ),
    "sb_user_stats_loading": MessageLookupByLibrary.simpleMessage(
      "Loading stats...",
    ),
    "sb_user_stats_tap": MessageLookupByLibrary.simpleMessage(
      "Tap to load stats",
    ),
    "sb_vote_failed": MessageLookupByLibrary.simpleMessage("Vote failed"),
    "sb_vote_success": MessageLookupByLibrary.simpleMessage("Vote submitted"),
    "sb_vote_title": m12,
    "sheet_option_append_to_end": MessageLookupByLibrary.simpleMessage(
      "Append to end",
    ),
    "sheet_option_insert_after": MessageLookupByLibrary.simpleMessage(
      "Insert after current song",
    ),
    "sheet_option_insert_after_and_play": MessageLookupByLibrary.simpleMessage(
      "Insert after current song and play",
    ),
    "sheet_option_replace_by_single_song": MessageLookupByLibrary.simpleMessage(
      "Replace playlist with this song",
    ),
    "sheet_option_replace_play_list_by_song_list":
        MessageLookupByLibrary.simpleMessage(
          "Replace playlist with current list and play",
        ),
    "subtitle_none_available": MessageLookupByLibrary.simpleMessage(
      "No subtitles available",
    ),
    "subtitle_switch_title": MessageLookupByLibrary.simpleMessage(
      "Switch Subtitle",
    ),
    "subtitle_type_ai": MessageLookupByLibrary.simpleMessage("AI"),
    "subtitle_type_ai_summary": MessageLookupByLibrary.simpleMessage(
      "AI Summary",
    ),
    "subtitle_type_manual": MessageLookupByLibrary.simpleMessage("Manual"),
    "time_day": MessageLookupByLibrary.simpleMessage("day"),
    "time_hour": MessageLookupByLibrary.simpleMessage("hr"),
    "time_minute": MessageLookupByLibrary.simpleMessage("min"),
    "time_second": MessageLookupByLibrary.simpleMessage("sec"),
    "util_audio_quality_dolby": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos",
    ),
    "util_audio_quality_dolby_detail": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos (Premium)",
    ),
    "util_audio_quality_high": MessageLookupByLibrary.simpleMessage("High"),
    "util_audio_quality_high_detail": MessageLookupByLibrary.simpleMessage(
      "High (192k)",
    ),
    "util_audio_quality_hires": MessageLookupByLibrary.simpleMessage("Hi-Res"),
    "util_audio_quality_hires_detail": MessageLookupByLibrary.simpleMessage(
      "Hi-Res (Premium)",
    ),
    "util_audio_quality_low": MessageLookupByLibrary.simpleMessage("Low"),
    "util_audio_quality_low_detail": MessageLookupByLibrary.simpleMessage(
      "Low (64k)",
    ),
    "util_audio_quality_middle": MessageLookupByLibrary.simpleMessage(
      "Standard",
    ),
    "util_audio_quality_middle_detail": MessageLookupByLibrary.simpleMessage(
      "Standard (132K)",
    ),
    "util_scheme_launch_fail": MessageLookupByLibrary.simpleMessage(
      "Cannot open link",
    ),
    "util_update_already_newest": MessageLookupByLibrary.simpleMessage(
      "Already latest version",
    ),
    "util_update_checking": MessageLookupByLibrary.simpleMessage(
      "Checking for updates...",
    ),
    "video_detail_added_to_queue_count": m13,
    "video_detail_download_all_confirm": m14,
    "video_detail_download_all_parts": MessageLookupByLibrary.simpleMessage(
      "Download All Parts",
    ),
    "video_detail_download_all_tracks": MessageLookupByLibrary.simpleMessage(
      "Download All Tracks",
    ),
    "video_detail_download_parts_title": m15,
    "video_detail_download_selected_count": m16,
    "video_detail_select_parts_hint": MessageLookupByLibrary.simpleMessage(
      "Select parts",
    ),
    "weight_login_cookie": MessageLookupByLibrary.simpleMessage("Cookie Login"),
    "weight_login_cookie_hint": MessageLookupByLibrary.simpleMessage(
      "Copy full Cookie string from browser and paste below.",
    ),
    "weight_login_cookie_tips": MessageLookupByLibrary.simpleMessage(
      "Manual Cookie",
    ),
    "weight_login_logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "weight_login_manual_confirm": MessageLookupByLibrary.simpleMessage(
      "Confirm Login",
    ),
    "weight_login_over": MessageLookupByLibrary.simpleMessage(
      "Logged in, enjoy!",
    ),
    "weight_login_qr_expired": MessageLookupByLibrary.simpleMessage(
      "QR Code Expired",
    ),
    "weight_login_refresh_qr": MessageLookupByLibrary.simpleMessage(
      "Refresh QR",
    ),
    "weight_login_scan_confirm": MessageLookupByLibrary.simpleMessage(
      "Scanned, please confirm on phone",
    ),
    "weight_login_scan_qr": MessageLookupByLibrary.simpleMessage("Scan QR"),
    "weight_login_screenshoot_to_qr_hint": MessageLookupByLibrary.simpleMessage(
      "Screenshot and scan with Bilibili App",
    ),
    "weight_login_web_httponly_warning": MessageLookupByLibrary.simpleMessage(
      "Login verified, but cannot get full cookies. Please use Cookie Login or QR Login.",
    ),
    "weight_login_web_login": MessageLookupByLibrary.simpleMessage("Web Login"),
    "weight_login_web_login_button": MessageLookupByLibrary.simpleMessage(
      "Click to Login",
    ),
    "weight_login_web_login_hint": MessageLookupByLibrary.simpleMessage(
      "Click the button to open web page for login",
    ),
    "weight_login_web_no_cookie": MessageLookupByLibrary.simpleMessage(
      "No cookies found, please ensure you have logged in",
    ),
    "weight_login_web_no_login_info": MessageLookupByLibrary.simpleMessage(
      "No login info found, please ensure you have logged in",
    ),
    "weight_login_web_not_supported": MessageLookupByLibrary.simpleMessage(
      "Web login is not supported on this platform",
    ),
    "weight_login_welcome_back": MessageLookupByLibrary.simpleMessage(
      "Welcome Back",
    ),
    "weight_play_control_label_switch_paly_mode":
        MessageLookupByLibrary.simpleMessage("Switch Play Mode"),
    "weight_play_list_label_confirm_clean_message":
        MessageLookupByLibrary.simpleMessage("Clear current playlist?"),
    "weight_play_list_label_confirm_clean_playlist_title":
        MessageLookupByLibrary.simpleMessage("Clear Playlist"),
    "weight_play_list_label_name": MessageLookupByLibrary.simpleMessage(
      "Playlist",
    ),
    "weight_player_audio_quilty_default": MessageLookupByLibrary.simpleMessage(
      "Default Quality",
    ),
    "weight_player_audio_quilty_for_this": MessageLookupByLibrary.simpleMessage(
      "Available",
    ),
    "weight_player_audio_quilty_for_this_message":
        MessageLookupByLibrary.simpleMessage(
          "Available quality depends on account and source; downloads keep saved quality.",
        ),
    "weight_player_audio_quilty_for_this_using":
        MessageLookupByLibrary.simpleMessage("Current"),
    "weight_player_audio_quilty_no_available":
        MessageLookupByLibrary.simpleMessage("No quality info available"),
    "weight_player_loading_danmuku": MessageLookupByLibrary.simpleMessage(
      "Loading Danmuku...",
    ),
    "weight_player_no_danmuku": MessageLookupByLibrary.simpleMessage(
      "No Danmuku",
    ),
    "weight_player_no_user_fetched": MessageLookupByLibrary.simpleMessage(
      "Cannot fetch user info",
    ),
    "weight_player_no_video_fetched": MessageLookupByLibrary.simpleMessage(
      "Cannot fetch video info",
    ),
    "weight_player_saved_as_local": MessageLookupByLibrary.simpleMessage(
      "Saved as Local Playlist",
    ),
    "weight_player_saved_as_local_playlist":
        MessageLookupByLibrary.simpleMessage("Save as Local Playlist"),
    "weight_player_select_speed": MessageLookupByLibrary.simpleMessage(
      "Select Speed",
    ),
    "weight_player_stop_timer": MessageLookupByLibrary.simpleMessage(
      "Stop Timer",
    ),
    "weight_player_timer_custom": MessageLookupByLibrary.simpleMessage(
      "Custom Timer",
    ),
    "weight_player_timer_discount_stop": MessageLookupByLibrary.simpleMessage(
      "Countdown",
    ),
    "weight_player_timer_over_at": MessageLookupByLibrary.simpleMessage(
      "(After finish)",
    ),
    "weight_player_timer_over_discount": MessageLookupByLibrary.simpleMessage(
      "Stop in",
    ),
    "weight_player_timer_select_time": MessageLookupByLibrary.simpleMessage(
      "Select Time",
    ),
    "weight_player_timer_stop_at": MessageLookupByLibrary.simpleMessage(
      "Stop at",
    ),
    "weight_player_timer_stop_at_end": MessageLookupByLibrary.simpleMessage(
      "Stop after current song",
    ),
    "weight_player_timer_stop_at_end_message":
        MessageLookupByLibrary.simpleMessage(
          "Stop after current song finishes",
        ),
    "weight_player_timer_timestamp_stop": MessageLookupByLibrary.simpleMessage(
      "Specific Time",
    ),
    "weight_search_label_confirm_clean_history_message":
        MessageLookupByLibrary.simpleMessage("Clear history?"),
    "weight_search_label_serach_history": MessageLookupByLibrary.simpleMessage(
      "Search History",
    ),
    "weight_song_list_add_to_list": MessageLookupByLibrary.simpleMessage(
      "Add to Playlist",
    ),
    "weight_song_list_add_to_local": MessageLookupByLibrary.simpleMessage(
      "Add to Local Playlist",
    ),
    "weight_song_list_added_to_list": MessageLookupByLibrary.simpleMessage(
      "Added to Playlist",
    ),
    "weight_song_list_new_list": MessageLookupByLibrary.simpleMessage(
      "New Playlist",
    ),
    "weight_song_list_rename_add": MessageLookupByLibrary.simpleMessage(
      "Rename Locally",
    ),
    "weight_update_from": MessageLookupByLibrary.simpleMessage("From"),
    "weight_update_ignore_this_version": MessageLookupByLibrary.simpleMessage(
      "Ignore Version",
    ),
    "weight_update_ignore_this_version_message":
        MessageLookupByLibrary.simpleMessage("Ignore this version update?"),
    "weight_update_new_version_found": MessageLookupByLibrary.simpleMessage(
      "New Version Found",
    ),
    "weight_update_release_version": MessageLookupByLibrary.simpleMessage(
      "Release",
    ),
    "weight_update_test_version": MessageLookupByLibrary.simpleMessage("Beta"),
    "weight_user_space_annual_vip": MessageLookupByLibrary.simpleMessage(
      "Annual Premium",
    ),
    "weight_user_space_created_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Created Favorites"),
    "weight_user_space_logout_conntent": MessageLookupByLibrary.simpleMessage(
      "Are you sure to logout?",
    ),
    "weight_user_space_logout_title": MessageLookupByLibrary.simpleMessage(
      "Logout",
    ),
    "weight_user_space_most_play": MessageLookupByLibrary.simpleMessage(
      "Most Played",
    ),
    "weight_user_space_newest": MessageLookupByLibrary.simpleMessage("Newest"),
    "weight_user_space_no_favourite_folder":
        MessageLookupByLibrary.simpleMessage("No Favorites"),
    "weight_user_space_no_public_connection":
        MessageLookupByLibrary.simpleMessage("No public collections?"),
    "weight_user_space_normal": MessageLookupByLibrary.simpleMessage("User"),
    "weight_user_space_subscribe_favourite_folder":
        MessageLookupByLibrary.simpleMessage(
          "Subscribed Favorites And Collections",
        ),
    "weight_user_space_vip": MessageLookupByLibrary.simpleMessage("Premium"),
    "weight_video_detail_added_to_download_queue":
        MessageLookupByLibrary.simpleMessage("Added to download queue"),
    "weight_video_detail_cannot_load_detail":
        MessageLookupByLibrary.simpleMessage("Cannot load video detail"),
    "weight_video_detail_contants": MessageLookupByLibrary.simpleMessage(
      "items",
    ),
    "weight_video_detail_download_confirm_message":
        MessageLookupByLibrary.simpleMessage("Download this song?"),
    "weight_video_detail_download_downloaded":
        MessageLookupByLibrary.simpleMessage("Downloaded"),
    "weight_video_detail_enable_auto_continue_message":
        MessageLookupByLibrary.simpleMessage(
          "Auto-fetch recommendations and replace queue on track change (disables loop mode).",
        ),
    "weight_video_detail_enable_auto_continue_title":
        MessageLookupByLibrary.simpleMessage("Enable Recommend Next"),
    "weight_video_detail_more_comments": MessageLookupByLibrary.simpleMessage(
      "More replies >",
    ),
    "weight_video_detail_please_login_first":
        MessageLookupByLibrary.simpleMessage("Please login first"),
    "weight_video_detail_replace_by_this_collection_recommend_alert":
        MessageLookupByLibrary.simpleMessage(
          "\n\nNote: Recommend Next is enabled. Collection playback will be interrupted. Disable Recommend Next to play collection fully.",
        ),
    "weight_video_detail_replace_by_this_collection_title":
        MessageLookupByLibrary.simpleMessage(
          "Replace playlist with this collection?",
        ),
  };
}
