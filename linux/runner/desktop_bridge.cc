#include "desktop_bridge.h"

#include <cairo/cairo.h>
#include <gio/gio.h>
#include <math.h>
#include <pango/pangocairo.h>
#include <string>

namespace {

constexpr char kWindowChannelName[] =
    "com.utopiaxc.utopia.music/desktop_window";
constexpr char kTrayChannelName[] = "com.utopiaxc.utopia.music/desktop_tray";
constexpr char kMediaChannelName[] = "com.utopiaxc.utopia.music/desktop_media";
constexpr char kLyricsChannelName[] =
    "com.utopiaxc.utopia.music/desktop_lyrics";
constexpr char kFileExportChannelName[] =
    "com.utopiaxc.utopia.music/file_export";

constexpr int kLyricsWidth = 820;
constexpr int kLyricsHeight = 116;

constexpr char kMprisIntrospectionXml[] =
    "<node>"
    "  <interface name='org.mpris.MediaPlayer2'>"
    "    <method name='Raise'/>"
    "    <method name='Quit'/>"
    "    <property name='CanQuit' type='b' access='read'/>"
    "    <property name='CanRaise' type='b' access='read'/>"
    "    <property name='HasTrackList' type='b' access='read'/>"
    "    <property name='Identity' type='s' access='read'/>"
    "    <property name='DesktopEntry' type='s' access='read'/>"
    "  </interface>"
    "  <interface name='org.mpris.MediaPlayer2.Player'>"
    "    <method name='Next'/>"
    "    <method name='Previous'/>"
    "    <method name='Pause'/>"
    "    <method name='PlayPause'/>"
    "    <method name='Stop'/>"
    "    <method name='Play'/>"
    "    <method name='Seek'><arg type='x' name='Offset' direction='in'/></method>"
    "    <method name='SetPosition'>"
    "      <arg type='o' name='TrackId' direction='in'/>"
    "      <arg type='x' name='Position' direction='in'/>"
    "    </method>"
    "    <property name='PlaybackStatus' type='s' access='read'/>"
    "    <property name='Rate' type='d' access='read'/>"
    "    <property name='Metadata' type='a{sv}' access='read'/>"
    "    <property name='Volume' type='d' access='read'/>"
    "    <property name='Position' type='x' access='read'/>"
    "    <property name='CanGoNext' type='b' access='read'/>"
    "    <property name='CanGoPrevious' type='b' access='read'/>"
    "    <property name='CanPlay' type='b' access='read'/>"
    "    <property name='CanPause' type='b' access='read'/>"
    "    <property name='CanSeek' type='b' access='read'/>"
    "    <property name='CanControl' type='b' access='read'/>"
    "  </interface>"
    "</node>";

constexpr char kSniIntrospectionXml[] =
    "<node>"
    "  <interface name='org.kde.StatusNotifierItem'>"
    "    <method name='Activate'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <method name='SecondaryActivate'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <method name='ContextMenu'>"
    "      <arg type='i' name='x' direction='in'/>"
    "      <arg type='i' name='y' direction='in'/>"
    "    </method>"
    "    <property name='Category' type='s' access='read'/>"
    "    <property name='Id' type='s' access='read'/>"
    "    <property name='Title' type='s' access='read'/>"
    "    <property name='Status' type='s' access='read'/>"
    "    <property name='IconName' type='s' access='read'/>"
    "  </interface>"
    "</node>";

std::string LookupString(FlValue* args, const char* key) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return "";
  FlValue* val = fl_value_lookup_string(args, key);
  if (val && fl_value_get_type(val) == FL_VALUE_TYPE_STRING) {
    const char* s = fl_value_get_string(val);
    return s ? std::string(s) : "";
  }
  return "";
}

bool LookupBool(FlValue* args, const char* key, bool fallback) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return fallback;
  FlValue* val = fl_value_lookup_string(args, key);
  if (val && fl_value_get_type(val) == FL_VALUE_TYPE_BOOL) {
    return fl_value_get_bool(val) != FALSE;
  }
  return fallback;
}

double LookupDouble(FlValue* args, const char* key, double fallback) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return fallback;
  FlValue* val = fl_value_lookup_string(args, key);
  if (!val) return fallback;
  if (fl_value_get_type(val) == FL_VALUE_TYPE_FLOAT) {
    return fl_value_get_float(val);
  }
  if (fl_value_get_type(val) == FL_VALUE_TYPE_INT) {
    return static_cast<double>(fl_value_get_int(val));
  }
  return fallback;
}

int64_t LookupInt(FlValue* args, const char* key, int64_t fallback) {
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return fallback;
  FlValue* val = fl_value_lookup_string(args, key);
  if (val && fl_value_get_type(val) == FL_VALUE_TYPE_INT) {
    return fl_value_get_int(val);
  }
  return fallback;
}

void DrawRoundedRect(cairo_t* cr,
                     double x,
                     double y,
                     double w,
                     double h,
                     double r) {
  const double deg = M_PI / 180.0;
  cairo_new_sub_path(cr);
  cairo_arc(cr, x + w - r, y + r, r, -90 * deg, 0 * deg);
  cairo_arc(cr, x + w - r, y + h - r, r, 0 * deg, 90 * deg);
  cairo_arc(cr, x + r, y + h - r, r, 90 * deg, 180 * deg);
  cairo_arc(cr, x + r, y + r, r, 180 * deg, 270 * deg);
  cairo_close_path(cr);
}

}  // namespace

struct _DesktopBridge {
  GtkWindow* window = nullptr;
  FlView* view = nullptr;

  FlMethodChannel* window_channel = nullptr;
  FlMethodChannel* tray_channel = nullptr;
  FlMethodChannel* media_channel = nullptr;
  FlMethodChannel* lyrics_channel = nullptr;
  FlMethodChannel* file_export_channel = nullptr;

  bool window_initialized = false;
  bool force_quit = false;

  // Tray & SNI
  GDBusConnection* dbus_conn = nullptr;
  GDBusNodeInfo* sni_node_info = nullptr;
  guint sni_reg_id = 0;
  std::string tray_song_title;
  std::string tray_artist;
  bool tray_is_playing = false;
  bool tray_lyrics_visible = false;
  bool tray_lyrics_locked = false;
  bool tray_is_zh = true;

  // MPRIS2
  GDBusNodeInfo* mpris_node_info = nullptr;
  guint mpris_owner_id = 0;
  guint mpris_root_reg_id = 0;
  guint mpris_player_reg_id = 0;
  std::string media_title;
  std::string media_artist;
  std::string media_art_url;
  double media_duration_sec = 0.0;
  double media_position_sec = 0.0;
  bool media_is_playing = false;
  bool media_has_next = true;
  bool media_has_previous = true;

  // Desktop Lyrics Overlay
  GtkWidget* lyrics_window = nullptr;
  bool lyrics_locked = false;
  bool lyrics_hovered = false;
  bool lyrics_is_playing = false;
  std::string lyrics_primary = "Utopia Music";
  std::string lyrics_secondary;
  double lyrics_progress = 0.0;
  double lyrics_font_size = 26.0;
  uint32_t lyrics_color_argb = 0xFFFFFFFF;
  double lyrics_opacity = 0.95;
};

// Forward declarations
static void ShowTrayPopupMenu(DesktopBridge* bridge);
static void EmitMprisPropertiesChanged(DesktopBridge* bridge);

// ---- Window Callbacks ----
static gboolean OnWindowDeleteEvent(GtkWidget* widget,
                                    GdkEvent* event,
                                    gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->window_initialized && !bridge->force_quit &&
      bridge->window_channel) {
    fl_method_channel_invoke_method(bridge->window_channel, "onCloseRequested",
                                    nullptr, nullptr, nullptr, nullptr);
    return TRUE;
  }
  return FALSE;
}

static gboolean OnWindowStateEvent(GtkWidget* widget,
                                   GdkEventWindowState* event,
                                   gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if ((event->changed_mask & GDK_WINDOW_STATE_MAXIMIZED) &&
      bridge->window_channel) {
    const gboolean maximized =
        (event->new_window_state & GDK_WINDOW_STATE_MAXIMIZED) != 0;
    g_autoptr(FlValue) arg = fl_value_new_bool(maximized);
    fl_method_channel_invoke_method(bridge->window_channel,
                                    "onMaximizedChanged", arg, nullptr, nullptr,
                                    nullptr);
  }
  return FALSE;
}

static void HandleWindowMethodCall(FlMethodChannel* channel,
                                   FlMethodCall* call,
                                   gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);

  if (g_strcmp0(method, "initialize") == 0) {
    bridge->window_initialized = true;
    gtk_window_set_decorated(bridge->window, FALSE);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "startDragging") == 0) {
    GdkDisplay* display = gdk_display_get_default();
    GdkSeat* seat = display ? gdk_display_get_default_seat(display) : nullptr;
    GdkDevice* pointer = seat ? gdk_seat_get_pointer(seat) : nullptr;
    if (pointer) {
      gint root_x = 0;
      gint root_y = 0;
      gdk_device_get_position(pointer, nullptr, &root_x, &root_y);
      gtk_window_begin_move_drag(bridge->window, 1, root_x, root_y,
                                 GDK_CURRENT_TIME);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "minimize") == 0) {
    gtk_window_iconify(bridge->window);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "toggleMaximize") == 0) {
    const gboolean was_max = gtk_window_is_maximized(bridge->window);
    if (was_max) {
      gtk_window_unmaximize(bridge->window);
    } else {
      gtk_window_maximize(bridge->window);
    }
    g_autoptr(FlValue) res = fl_value_new_bool(!was_max);
    fl_method_call_respond_success(call, res, nullptr);
  } else if (g_strcmp0(method, "isMaximized") == 0) {
    g_autoptr(FlValue) res =
        fl_value_new_bool(gtk_window_is_maximized(bridge->window));
    fl_method_call_respond_success(call, res, nullptr);
  } else if (g_strcmp0(method, "close") == 0) {
    if (bridge->window_initialized && !bridge->force_quit &&
        bridge->window_channel) {
      fl_method_channel_invoke_method(bridge->window_channel,
                                      "onCloseRequested", nullptr, nullptr,
                                      nullptr, nullptr);
    } else {
      gtk_window_close(bridge->window);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "hideToTray") == 0) {
    gtk_widget_hide(GTK_WIDGET(bridge->window));
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "showFromTray") == 0) {
    gtk_widget_show(GTK_WIDGET(bridge->window));
    gtk_window_present(bridge->window);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "forceQuit") == 0) {
    bridge->force_quit = true;
    if (bridge->lyrics_window) {
      gtk_widget_destroy(bridge->lyrics_window);
      bridge->lyrics_window = nullptr;
    }
    gtk_widget_destroy(GTK_WIDGET(bridge->window));
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "setAlwaysOnTop") == 0) {
    const bool on_top = LookupBool(args, "value", false);
    gtk_window_set_keep_above(bridge->window, on_top ? TRUE : FALSE);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "setDarkMode") == 0) {
    const bool is_dark = LookupBool(args, "isDark", true);
    GtkSettings* settings = gtk_settings_get_default();
    if (settings) {
      g_object_set(settings, "gtk-application-prefer-dark-theme",
                   is_dark ? TRUE : FALSE, nullptr);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

// ---- Tray (StatusNotifierItem + GTK Context Menu) ----
static void OnTrayMenuShowHide(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onShowHide", nullptr,
                                    nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuPlayPause(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onPlayPause",
                                    nullptr, nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuPrev(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onPrevious", nullptr,
                                    nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuNext(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onNext", nullptr,
                                    nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuLyrics(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onToggleLyrics",
                                    nullptr, nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuLyricsLock(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onToggleLyricsLock",
                                    nullptr, nullptr, nullptr, nullptr);
  }
}
static void OnTrayMenuQuit(GtkMenuItem*, gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (bridge->tray_channel) {
    fl_method_channel_invoke_method(bridge->tray_channel, "onQuit", nullptr,
                                    nullptr, nullptr, nullptr);
  }
}

static void ShowTrayPopupMenu(DesktopBridge* bridge) {
  GtkWidget* menu = gtk_menu_new();
  const bool zh = bridge->tray_is_zh;

  GtkWidget* show_item = gtk_menu_item_new_with_label(
      zh ? "显示 / 隐藏主窗口" : "Show / Hide Window");
  g_signal_connect(show_item, "activate", G_CALLBACK(OnTrayMenuShowHide),
                   bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), show_item);

  if (!bridge->tray_song_title.empty()) {
    std::string label = bridge->tray_song_title;
    if (!bridge->tray_artist.empty()) {
      label += " - " + bridge->tray_artist;
    }
    GtkWidget* track_item = gtk_menu_item_new_with_label(label.c_str());
    gtk_widget_set_sensitive(track_item, FALSE);
    gtk_menu_shell_append(GTK_MENU_SHELL(menu), track_item);
  }

  gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());

  GtkWidget* play_item = gtk_menu_item_new_with_label(
      bridge->tray_is_playing ? (zh ? "暂停" : "Pause")
                              : (zh ? "播放" : "Play"));
  g_signal_connect(play_item, "activate", G_CALLBACK(OnTrayMenuPlayPause),
                   bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), play_item);

  GtkWidget* prev_item = gtk_menu_item_new_with_label(zh ? "上一首" : "Previous");
  g_signal_connect(prev_item, "activate", G_CALLBACK(OnTrayMenuPrev), bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), prev_item);

  GtkWidget* next_item = gtk_menu_item_new_with_label(zh ? "下一首" : "Next");
  g_signal_connect(next_item, "activate", G_CALLBACK(OnTrayMenuNext), bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), next_item);

  gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());

  GtkWidget* lyrics_item = gtk_check_menu_item_new_with_label(
      zh ? "桌面字幕" : "Desktop Lyrics");
  gtk_check_menu_item_set_active(GTK_CHECK_MENU_ITEM(lyrics_item),
                                 bridge->tray_lyrics_visible ? TRUE : FALSE);
  g_signal_connect(lyrics_item, "activate", G_CALLBACK(OnTrayMenuLyrics),
                   bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), lyrics_item);

  if (bridge->tray_lyrics_visible) {
    GtkWidget* lock_item = gtk_check_menu_item_new_with_label(
        zh ? "锁定桌面字幕" : "Lock Desktop Lyrics");
    gtk_check_menu_item_set_active(GTK_CHECK_MENU_ITEM(lock_item),
                                   bridge->tray_lyrics_locked ? TRUE : FALSE);
    g_signal_connect(lock_item, "activate", G_CALLBACK(OnTrayMenuLyricsLock),
                     bridge);
    gtk_menu_shell_append(GTK_MENU_SHELL(menu), lock_item);
  }

  gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());

  GtkWidget* quit_item = gtk_menu_item_new_with_label(
      zh ? "退出 Utopia Music" : "Quit Utopia Music");
  g_signal_connect(quit_item, "activate", G_CALLBACK(OnTrayMenuQuit), bridge);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), quit_item);

  gtk_widget_show_all(menu);
  gtk_menu_popup_at_pointer(GTK_MENU(menu), nullptr);
}

static void HandleSniMethodCall(GDBusConnection*,
                                const gchar*,
                                const gchar*,
                                const gchar*,
                                const gchar* method_name,
                                GVariant*,
                                GDBusMethodInvocation* invocation,
                                gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (g_strcmp0(method_name, "Activate") == 0 ||
      g_strcmp0(method_name, "SecondaryActivate") == 0) {
    if (bridge->tray_channel) {
      fl_method_channel_invoke_method(bridge->tray_channel, "onShowHide",
                                      nullptr, nullptr, nullptr, nullptr);
    }
  } else if (g_strcmp0(method_name, "ContextMenu") == 0) {
    ShowTrayPopupMenu(bridge);
  }
  g_dbus_method_invocation_return_value(invocation, nullptr);
}

static GVariant* HandleSniGetProperty(GDBusConnection*,
                                      const gchar*,
                                      const gchar*,
                                      const gchar*,
                                      const gchar* property_name,
                                      GError**,
                                      gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (g_strcmp0(property_name, "Category") == 0) {
    return g_variant_new_string("ApplicationStatus");
  }
  if (g_strcmp0(property_name, "Id") == 0) {
    return g_variant_new_string("UtopiaMusic");
  }
  if (g_strcmp0(property_name, "Title") == 0) {
    return g_variant_new_string(
        bridge->tray_song_title.empty() ? "Utopia Music"
                                        : bridge->tray_song_title.c_str());
  }
  if (g_strcmp0(property_name, "Status") == 0) {
    return g_variant_new_string("Active");
  }
  if (g_strcmp0(property_name, "IconName") == 0) {
    return g_variant_new_string("audio-x-generic");
  }
  return nullptr;
}

static const GDBusInterfaceVTable kSniVTable = {
    HandleSniMethodCall,
    HandleSniGetProperty,
    nullptr,
};

static void RegisterStatusNotifierItem(DesktopBridge* bridge) {
  if (!bridge->dbus_conn || bridge->sni_reg_id != 0) return;
  bridge->sni_node_info =
      g_dbus_node_info_new_for_xml(kSniIntrospectionXml, nullptr);
  if (!bridge->sni_node_info) return;
  bridge->sni_reg_id = g_dbus_connection_register_object(
      bridge->dbus_conn, "/StatusNotifierItem",
      bridge->sni_node_info->interfaces[0], &kSniVTable, bridge, nullptr,
      nullptr);

  const gchar* unique_name = g_dbus_connection_get_unique_name(bridge->dbus_conn);
  if (unique_name) {
    g_dbus_connection_call(
        bridge->dbus_conn, "org.kde.StatusNotifierWatcher",
        "/StatusNotifierWatcher", "org.kde.StatusNotifierWatcher",
        "RegisterStatusNotifierItem", g_variant_new("(s)", unique_name),
        nullptr, G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr, nullptr);
  }
}

static void HandleTrayMethodCall(FlMethodChannel*,
                                 FlMethodCall* call,
                                 gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);

  if (g_strcmp0(method, "initialize") == 0) {
    if (!bridge->dbus_conn) {
      bridge->dbus_conn = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, nullptr);
    }
    RegisterStatusNotifierItem(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updateState") == 0) {
    bridge->tray_song_title = LookupString(args, "songTitle");
    bridge->tray_artist = LookupString(args, "artist");
    bridge->tray_is_playing = LookupBool(args, "isPlaying", false);
    bridge->tray_lyrics_visible = LookupBool(args, "lyricsVisible", false);
    bridge->tray_lyrics_locked = LookupBool(args, "lyricsLocked", false);
    bridge->tray_is_zh = LookupBool(args, "isZh", true);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "dispose") == 0) {
    if (bridge->dbus_conn && bridge->sni_reg_id != 0) {
      g_dbus_connection_unregister_object(bridge->dbus_conn, bridge->sni_reg_id);
      bridge->sni_reg_id = 0;
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

// ---- MPRIS2 ----
static void HandleMprisMethodCall(GDBusConnection*,
                                  const gchar*,
                                  const gchar*,
                                  const gchar* interface_name,
                                  const gchar* method_name,
                                  GVariant* parameters,
                                  GDBusMethodInvocation* invocation,
                                  gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (g_strcmp0(interface_name, "org.mpris.MediaPlayer2") == 0) {
    if (g_strcmp0(method_name, "Raise") == 0) {
      gtk_widget_show(GTK_WIDGET(bridge->window));
      gtk_window_present(bridge->window);
    } else if (g_strcmp0(method_name, "Quit") == 0 && bridge->tray_channel) {
      fl_method_channel_invoke_method(bridge->tray_channel, "onQuit", nullptr,
                                      nullptr, nullptr, nullptr);
    }
  } else if (g_strcmp0(interface_name, "org.mpris.MediaPlayer2.Player") == 0 &&
             bridge->media_channel) {
    if (g_strcmp0(method_name, "Play") == 0) {
      fl_method_channel_invoke_method(bridge->media_channel, "onPlay", nullptr,
                                      nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "Pause") == 0 ||
               g_strcmp0(method_name, "Stop") == 0) {
      fl_method_channel_invoke_method(bridge->media_channel, "onPause", nullptr,
                                      nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "PlayPause") == 0) {
      fl_method_channel_invoke_method(bridge->media_channel, "onPlayPause",
                                      nullptr, nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "Next") == 0) {
      fl_method_channel_invoke_method(bridge->media_channel, "onNext", nullptr,
                                      nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "Previous") == 0) {
      fl_method_channel_invoke_method(bridge->media_channel, "onPrevious",
                                      nullptr, nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "Seek") == 0 && parameters) {
      gint64 offset_us = 0;
      g_variant_get(parameters, "(x)", &offset_us);
      double target_sec =
          bridge->media_position_sec + static_cast<double>(offset_us) / 1e6;
      if (target_sec < 0.0) target_sec = 0.0;
      g_autoptr(FlValue) arg = fl_value_new_float(target_sec);
      fl_method_channel_invoke_method(bridge->media_channel, "onSeek", arg,
                                      nullptr, nullptr, nullptr);
    } else if (g_strcmp0(method_name, "SetPosition") == 0 && parameters) {
      const gchar* track_id = nullptr;
      gint64 pos_us = 0;
      g_variant_get(parameters, "(&ox)", &track_id, &pos_us);
      double target_sec = static_cast<double>(pos_us) / 1e6;
      if (target_sec < 0.0) target_sec = 0.0;
      g_autoptr(FlValue) arg = fl_value_new_float(target_sec);
      fl_method_channel_invoke_method(bridge->media_channel, "onSeek", arg,
                                      nullptr, nullptr, nullptr);
    }
  }
  g_dbus_method_invocation_return_value(invocation, nullptr);
}

static GVariant* BuildMprisMetadataVariant(DesktopBridge* bridge) {
  GVariantBuilder builder;
  g_variant_builder_init(&builder, G_VARIANT_TYPE("a{sv}"));
  g_variant_builder_add(&builder, "{sv}", "mpris:trackid",
                        g_variant_new_object_path("/org/mpris/MediaPlayer2/track/0"));
  g_variant_builder_add(&builder, "{sv}", "xesam:title",
                        g_variant_new_string(bridge->media_title.c_str()));
  if (!bridge->media_artist.empty()) {
    GVariantBuilder artist_builder;
    g_variant_builder_init(&artist_builder, G_VARIANT_TYPE("as"));
    g_variant_builder_add(&artist_builder, "s", bridge->media_artist.c_str());
    g_variant_builder_add(&builder, "{sv}", "xesam:artist",
                          g_variant_builder_end(&artist_builder));
  }
  if (!bridge->media_art_url.empty()) {
    g_variant_builder_add(&builder, "{sv}", "mpris:artUrl",
                          g_variant_new_string(bridge->media_art_url.c_str()));
  }
  g_variant_builder_add(
      &builder, "{sv}", "mpris:length",
      g_variant_new_int64(static_cast<gint64>(bridge->media_duration_sec * 1e6)));
  return g_variant_builder_end(&builder);
}

static GVariant* HandleMprisGetProperty(GDBusConnection*,
                                        const gchar*,
                                        const gchar*,
                                        const gchar* interface_name,
                                        const gchar* property_name,
                                        GError**,
                                        gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  if (g_strcmp0(interface_name, "org.mpris.MediaPlayer2") == 0) {
    if (g_strcmp0(property_name, "CanQuit") == 0 ||
        g_strcmp0(property_name, "CanRaise") == 0) {
      return g_variant_new_boolean(TRUE);
    }
    if (g_strcmp0(property_name, "HasTrackList") == 0) {
      return g_variant_new_boolean(FALSE);
    }
    if (g_strcmp0(property_name, "Identity") == 0) {
      return g_variant_new_string("Utopia Music");
    }
    if (g_strcmp0(property_name, "DesktopEntry") == 0) {
      return g_variant_new_string("com.utopiaxc.utopia.music");
    }
  } else if (g_strcmp0(interface_name, "org.mpris.MediaPlayer2.Player") == 0) {
    if (g_strcmp0(property_name, "PlaybackStatus") == 0) {
      const char* status = bridge->media_title.empty()
                               ? "Stopped"
                               : (bridge->media_is_playing ? "Playing"
                                                           : "Paused");
      return g_variant_new_string(status);
    }
    if (g_strcmp0(property_name, "Rate") == 0 ||
        g_strcmp0(property_name, "Volume") == 0) {
      return g_variant_new_double(1.0);
    }
    if (g_strcmp0(property_name, "Metadata") == 0) {
      return BuildMprisMetadataVariant(bridge);
    }
    if (g_strcmp0(property_name, "Position") == 0) {
      return g_variant_new_int64(
          static_cast<gint64>(bridge->media_position_sec * 1e6));
    }
    if (g_strcmp0(property_name, "CanGoNext") == 0) {
      return g_variant_new_boolean(bridge->media_has_next ? TRUE : FALSE);
    }
    if (g_strcmp0(property_name, "CanGoPrevious") == 0) {
      return g_variant_new_boolean(bridge->media_has_previous ? TRUE : FALSE);
    }
    if (g_strcmp0(property_name, "CanPlay") == 0 ||
        g_strcmp0(property_name, "CanPause") == 0 ||
        g_strcmp0(property_name, "CanSeek") == 0 ||
        g_strcmp0(property_name, "CanControl") == 0) {
      return g_variant_new_boolean(TRUE);
    }
  }
  return nullptr;
}

static const GDBusInterfaceVTable kMprisVTable = {
    HandleMprisMethodCall,
    HandleMprisGetProperty,
    nullptr,
};

static void EmitMprisPropertiesChanged(DesktopBridge* bridge) {
  if (!bridge->dbus_conn || bridge->mpris_player_reg_id == 0) return;
  GVariantBuilder props;
  g_variant_builder_init(&props, G_VARIANT_TYPE("a{sv}"));
  const char* status = bridge->media_title.empty()
                           ? "Stopped"
                           : (bridge->media_is_playing ? "Playing" : "Paused");
  g_variant_builder_add(&props, "{sv}", "PlaybackStatus",
                        g_variant_new_string(status));
  g_variant_builder_add(&props, "{sv}", "Metadata",
                        BuildMprisMetadataVariant(bridge));
  g_variant_builder_add(&props, "{sv}", "CanGoNext",
                        g_variant_new_boolean(bridge->media_has_next ? TRUE : FALSE));
  g_variant_builder_add(
      &props, "{sv}", "CanGoPrevious",
      g_variant_new_boolean(bridge->media_has_previous ? TRUE : FALSE));

  GVariantBuilder invalidated;
  g_variant_builder_init(&invalidated, G_VARIANT_TYPE("as"));

  g_dbus_connection_emit_signal(
      bridge->dbus_conn, nullptr, "/org/mpris/MediaPlayer2",
      "org.freedesktop.DBus.Properties", "PropertiesChanged",
      g_variant_new("(sa{sv}as)", "org.mpris.MediaPlayer2.Player", &props,
                    &invalidated),
      nullptr);
}

static void RegisterMpris(DesktopBridge* bridge) {
  if (bridge->mpris_owner_id != 0) return;
  if (!bridge->dbus_conn) {
    bridge->dbus_conn = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, nullptr);
  }
  if (!bridge->dbus_conn) return;

  bridge->mpris_node_info =
      g_dbus_node_info_new_for_xml(kMprisIntrospectionXml, nullptr);
  if (!bridge->mpris_node_info) return;

  bridge->mpris_root_reg_id = g_dbus_connection_register_object(
      bridge->dbus_conn, "/org/mpris/MediaPlayer2",
      bridge->mpris_node_info->interfaces[0], &kMprisVTable, bridge, nullptr,
      nullptr);
  bridge->mpris_player_reg_id = g_dbus_connection_register_object(
      bridge->dbus_conn, "/org/mpris/MediaPlayer2",
      bridge->mpris_node_info->interfaces[1], &kMprisVTable, bridge, nullptr,
      nullptr);
  bridge->mpris_owner_id = g_bus_own_name_on_connection(
      bridge->dbus_conn, "org.mpris.MediaPlayer2.UtopiaMusic",
      G_BUS_NAME_OWNER_FLAGS_NONE, nullptr, nullptr, nullptr, nullptr);
}

static void HandleMediaMethodCall(FlMethodChannel*,
                                  FlMethodCall* call,
                                  gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);

  if (g_strcmp0(method, "initialize") == 0) {
    RegisterMpris(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updateNowPlaying") == 0) {
    bridge->media_title = LookupString(args, "title");
    bridge->media_artist = LookupString(args, "artist");
    bridge->media_art_url = LookupString(args, "albumArt");
    bridge->media_duration_sec = LookupDouble(args, "duration", 0.0);
    bridge->media_position_sec = LookupDouble(args, "position", 0.0);
    bridge->media_is_playing = LookupBool(args, "isPlaying", false);
    EmitMprisPropertiesChanged(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updatePosition") == 0) {
    bridge->media_position_sec = LookupDouble(args, "position", 0.0);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updatePlaybackState") == 0) {
    bridge->media_is_playing = LookupBool(args, "isPlaying", false);
    bridge->media_position_sec = LookupDouble(args, "position", 0.0);
    EmitMprisPropertiesChanged(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updateCommandState") == 0) {
    bridge->media_has_next = LookupBool(args, "hasNext", true);
    bridge->media_has_previous = LookupBool(args, "hasPrevious", true);
    EmitMprisPropertiesChanged(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "clearNowPlaying") == 0) {
    bridge->media_title.clear();
    bridge->media_artist.clear();
    bridge->media_art_url.clear();
    bridge->media_is_playing = false;
    EmitMprisPropertiesChanged(bridge);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

// ---- Desktop Lyrics Floating Overlay (GTK3 + Cairo + PangoCairo) ----
static int HitTestLyricsButton(DesktopBridge* bridge, double x, double y) {
  if (!bridge->lyrics_hovered || bridge->lyrics_locked) return -1;
  if (y < 6.0 || y > 30.0) return -1;
  const double total_w = 5 * 28 + 4 * 6;
  const double start_x = (kLyricsWidth - total_w) / 2.0;
  for (int i = 0; i < 5; ++i) {
    const double bx = start_x + i * 34.0;
    if (x >= bx && x <= bx + 28.0) return i;
  }
  return -1;
}

static gboolean OnLyricsDraw(GtkWidget* widget, cairo_t* cr, gpointer data) {
  auto* bridge = static_cast<DesktopBridge*>(data);
  cairo_set_operator(cr, CAIRO_OPERATOR_SOURCE);
  cairo_set_source_rgba(cr, 0, 0, 0, 0);
  cairo_paint(cr);
  cairo_set_operator(cr, CAIRO_OPERATOR_OVER);

  if (bridge->lyrics_hovered && !bridge->lyrics_locked) {
    DrawRoundedRect(cr, 2, 2, kLyricsWidth - 4, kLyricsHeight - 4, 10);
    cairo_set_source_rgba(cr, 0.11, 0.11, 0.11, 0.72);
    cairo_fill_preserve(cr);
    cairo_set_source_rgba(cr, 1.0, 1.0, 1.0, 0.28);
    cairo_set_line_width(cr, 1.0);
    cairo_stroke(cr);

    const char* labels[5] = {
        "⏮", bridge->lyrics_is_playing ? "⏸" : "▶", "⏭", "🔒", "✕"};
    const double total_w = 5 * 28 + 4 * 6;
    const double start_x = (kLyricsWidth - total_w) / 2.0;
    for (int i = 0; i < 5; ++i) {
      const double bx = start_x + i * 34.0;
      DrawRoundedRect(cr, bx, 6, 28, 22, 5);
      cairo_set_source_rgba(cr, 1, 1, 1, 0.16);
      cairo_fill(cr);

      PangoLayout* bl = pango_cairo_create_layout(cr);
      PangoFontDescription* desc = pango_font_description_from_string("Sans 11");
      pango_layout_set_font_description(bl, desc);
      pango_layout_set_text(bl, labels[i], -1);
      pango_layout_set_width(bl, 28 * PANGO_SCALE);
      pango_layout_set_alignment(bl, PANGO_ALIGN_CENTER);
      cairo_move_to(cr, bx, 9);
      cairo_set_source_rgba(cr, 1, 1, 1, 0.95);
      pango_cairo_show_layout(cr, bl);
      pango_font_description_free(desc);
      g_object_unref(bl);
    }
  }

  const double r = ((bridge->lyrics_color_argb >> 16) & 0xFF) / 255.0;
  const double g = ((bridge->lyrics_color_argb >> 8) & 0xFF) / 255.0;
  const double b = (bridge->lyrics_color_argb & 0xFF) / 255.0;
  const double a = bridge->lyrics_opacity;

  PangoLayout* layout = pango_cairo_create_layout(cr);
  std::string font_str = "Sans Bold " + std::to_string(static_cast<int>(bridge->lyrics_font_size * 0.75));
  PangoFontDescription* desc = pango_font_description_from_string(font_str.c_str());
  pango_layout_set_font_description(layout, desc);
  const std::string primary =
      bridge->lyrics_primary.empty() ? "Utopia Music" : bridge->lyrics_primary;
  pango_layout_set_text(layout, primary.c_str(), -1);
  pango_layout_set_single_paragraph_mode(layout, TRUE);

  const double avail_w = kLyricsWidth - 36.0;
  int natural_w = 0;
  int natural_h = 0;
  pango_layout_get_pixel_size(layout, &natural_w, &natural_h);

  const double primary_y = bridge->lyrics_secondary.empty() ? 38.0 : 30.0;
  if (natural_w > avail_w + 2.0) {
    double scroll_t = (bridge->lyrics_progress - 0.12) / 0.76;
    if (scroll_t < 0.0) scroll_t = 0.0;
    if (scroll_t > 1.0) scroll_t = 1.0;
    const double draw_x = 18.0 - (natural_w - avail_w) * scroll_t;
    pango_layout_set_alignment(layout, PANGO_ALIGN_LEFT);

    cairo_save(cr);
    cairo_rectangle(cr, 18.0, primary_y - 4.0, avail_w,
                    bridge->lyrics_font_size + 20.0);
    cairo_clip(cr);

    cairo_move_to(cr, draw_x + 1.0, primary_y + 1.5);
    cairo_set_source_rgba(cr, 0.04, 0.04, 0.06, a * 0.85);
    pango_cairo_show_layout(cr, layout);

    cairo_move_to(cr, draw_x, primary_y);
    cairo_set_source_rgba(cr, r, g, b, a);
    pango_cairo_show_layout(cr, layout);

    cairo_restore(cr);
  } else {
    pango_layout_set_width(layout, static_cast<int>(avail_w * PANGO_SCALE));
    pango_layout_set_ellipsize(layout, PANGO_ELLIPSIZE_END);
    pango_layout_set_alignment(layout, PANGO_ALIGN_CENTER);

    cairo_move_to(cr, 18.0 + 1.0, primary_y + 1.5);
    cairo_set_source_rgba(cr, 0.04, 0.04, 0.06, a * 0.85);
    pango_cairo_show_layout(cr, layout);

    cairo_move_to(cr, 18.0, primary_y);
    cairo_set_source_rgba(cr, r, g, b, a);
    pango_cairo_show_layout(cr, layout);
  }

  pango_font_description_free(desc);
  g_object_unref(layout);

  if (!bridge->lyrics_secondary.empty()) {
    PangoLayout* sub = pango_cairo_create_layout(cr);
    const int sub_pt = static_cast<int>(fmax(10.0, bridge->lyrics_font_size * 0.44));
    std::string sub_font = "Sans " + std::to_string(sub_pt);
    PangoFontDescription* sub_desc = pango_font_description_from_string(sub_font.c_str());
    pango_layout_set_font_description(sub, sub_desc);
    pango_layout_set_width(sub, (kLyricsWidth - 36) * PANGO_SCALE);
    pango_layout_set_ellipsize(sub, PANGO_ELLIPSIZE_END);
    pango_layout_set_alignment(sub, PANGO_ALIGN_CENTER);
    pango_layout_set_text(sub, bridge->lyrics_secondary.c_str(), -1);

    cairo_move_to(cr, 19.0, 79.0);
    cairo_set_source_rgba(cr, 0.04, 0.04, 0.06, a * 0.75);
    pango_cairo_show_layout(cr, sub);

    cairo_move_to(cr, 18.0, 78.0);
    cairo_set_source_rgba(cr, r, g, b, a * 0.85);
    pango_cairo_show_layout(cr, sub);

    pango_font_description_free(sub_desc);
    g_object_unref(sub);
  }
  return FALSE;
}

static gboolean OnLyricsEnter(GtkWidget* widget, GdkEventCrossing*, gpointer data) {
  auto* bridge = static_cast<DesktopBridge*>(data);
  if (!bridge->lyrics_locked) {
    bridge->lyrics_hovered = true;
    gtk_widget_queue_draw(widget);
  }
  return FALSE;
}

static gboolean OnLyricsLeave(GtkWidget* widget, GdkEventCrossing*, gpointer data) {
  auto* bridge = static_cast<DesktopBridge*>(data);
  if (bridge->lyrics_hovered) {
    bridge->lyrics_hovered = false;
    gtk_widget_queue_draw(widget);
  }
  return FALSE;
}

static gboolean OnLyricsButtonPress(GtkWidget* widget,
                                    GdkEventButton* event,
                                    gpointer data) {
  auto* bridge = static_cast<DesktopBridge*>(data);
  if (bridge->lyrics_locked) return FALSE;
  if (event->button == 1) {
    const int btn = HitTestLyricsButton(bridge, event->x, event->y);
    if (btn != -1 && bridge->lyrics_channel) {
      const char* methods[5] = {"onPrevious", "onPlayPause", "onNext",
                                "onToggleLock", "onClose"};
      fl_method_channel_invoke_method(bridge->lyrics_channel, methods[btn],
                                      nullptr, nullptr, nullptr, nullptr);
      return TRUE;
    }
    gtk_window_begin_move_drag(GTK_WINDOW(widget), 1,
                               static_cast<gint>(event->x_root),
                               static_cast<gint>(event->y_root), event->time);
    return TRUE;
  }
  if (event->button == 3 && bridge->lyrics_channel) {
    fl_method_channel_invoke_method(bridge->lyrics_channel, "onToggleLock",
                                    nullptr, nullptr, nullptr, nullptr);
    return TRUE;
  }
  return FALSE;
}

static void EnsureLyricsWindow(DesktopBridge* bridge) {
  if (bridge->lyrics_window) return;
  GtkWidget* w = gtk_window_new(GTK_WINDOW_TOPLEVEL);
  gtk_window_set_title(GTK_WINDOW(w), "Utopia Lyrics");
  gtk_window_set_decorated(GTK_WINDOW(w), FALSE);
  gtk_window_set_keep_above(GTK_WINDOW(w), TRUE);
  gtk_window_set_skip_taskbar_hint(GTK_WINDOW(w), TRUE);
  gtk_window_set_skip_pager_hint(GTK_WINDOW(w), TRUE);
  gtk_window_set_accept_focus(GTK_WINDOW(w), FALSE);
  gtk_window_set_default_size(GTK_WINDOW(w), kLyricsWidth, kLyricsHeight);
  gtk_widget_set_app_paintable(w, TRUE);

  GdkScreen* screen = gtk_widget_get_screen(w);
  GdkVisual* visual = screen ? gdk_screen_get_rgba_visual(screen) : nullptr;
  if (visual) {
    gtk_widget_set_visual(w, visual);
  }

  gtk_widget_add_events(w, GDK_BUTTON_PRESS_MASK | GDK_ENTER_NOTIFY_MASK |
                               GDK_LEAVE_NOTIFY_MASK);
  g_signal_connect(w, "draw", G_CALLBACK(OnLyricsDraw), bridge);
  g_signal_connect(w, "enter-notify-event", G_CALLBACK(OnLyricsEnter), bridge);
  g_signal_connect(w, "leave-notify-event", G_CALLBACK(OnLyricsLeave), bridge);
  g_signal_connect(w, "button-press-event", G_CALLBACK(OnLyricsButtonPress),
                   bridge);
  bridge->lyrics_window = w;
}

static void ApplyLyricsLock(DesktopBridge* bridge) {
  if (!bridge->lyrics_window) return;
  if (bridge->lyrics_locked) {
    bridge->lyrics_hovered = false;
    cairo_region_t* empty = cairo_region_create();
    gtk_widget_input_shape_combine_region(bridge->lyrics_window, empty);
    cairo_region_destroy(empty);
  } else {
    gtk_widget_input_shape_combine_region(bridge->lyrics_window, nullptr);
  }
}

static void HandleLyricsMethodCall(FlMethodChannel*,
                                   FlMethodCall* call,
                                   gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);

  if (g_strcmp0(method, "show") == 0) {
    EnsureLyricsWindow(bridge);
    gtk_widget_show_all(bridge->lyrics_window);
    ApplyLyricsLock(bridge);
    gtk_widget_queue_draw(bridge->lyrics_window);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "hide") == 0) {
    if (bridge->lyrics_window) {
      gtk_widget_hide(bridge->lyrics_window);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "setLocked") == 0) {
    bridge->lyrics_locked = LookupBool(args, "locked", false);
    ApplyLyricsLock(bridge);
    if (bridge->lyrics_window) {
      gtk_widget_queue_draw(bridge->lyrics_window);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updateLyric") == 0) {
    bridge->lyrics_primary = LookupString(args, "primary");
    bridge->lyrics_secondary = LookupString(args, "secondary");
    double p = LookupDouble(args, "progress", 0.0);
    if (p < 0.0) p = 0.0;
    if (p > 1.0) p = 1.0;
    bridge->lyrics_progress = p;
    bridge->lyrics_is_playing = LookupBool(args, "isPlaying", false);
    if (bridge->lyrics_window && gtk_widget_get_visible(bridge->lyrics_window)) {
      gtk_widget_queue_draw(bridge->lyrics_window);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "updateStyle") == 0) {
    bridge->lyrics_font_size = LookupDouble(args, "fontSize", 26.0);
    bridge->lyrics_color_argb =
        static_cast<uint32_t>(LookupInt(args, "color", 0xFFFFFFFF));
    bridge->lyrics_opacity = LookupDouble(args, "opacity", 0.95);
    if (bridge->lyrics_window && gtk_widget_get_visible(bridge->lyrics_window)) {
      gtk_widget_queue_draw(bridge->lyrics_window);
    }
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

static void HandleFileExportMethodCall(FlMethodChannel*,
                                       FlMethodCall* call,
                                       gpointer user_data) {
  auto* bridge = static_cast<DesktopBridge*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  if (g_strcmp0(method, "saveFile") != 0) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }

  FlValue* args = fl_method_call_get_args(call);
  if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    g_autoptr(FlValue) res = fl_value_new_map();
    fl_value_set_string_take(res, "status", fl_value_new_string("error"));
    fl_value_set_string_take(res, "message",
                             fl_value_new_string("Invalid arguments"));
    fl_method_call_respond_success(call, res, nullptr);
    return;
  }

  std::string file_name = LookupString(args, "fileName");
  if (file_name.empty()) file_name = "UtopiaMusic.log";
  FlValue* bytes_val = fl_value_lookup_string(args, "bytes");
  if (!bytes_val || fl_value_get_type(bytes_val) != FL_VALUE_TYPE_UINT8_LIST) {
    g_autoptr(FlValue) res = fl_value_new_map();
    fl_value_set_string_take(res, "status", fl_value_new_string("error"));
    fl_value_set_string_take(res, "message",
                             fl_value_new_string("Missing bytes payload"));
    fl_method_call_respond_success(call, res, nullptr);
    return;
  }

  GtkWidget* dialog = gtk_file_chooser_dialog_new(
      "Save Logs", bridge->window, GTK_FILE_CHOOSER_ACTION_SAVE, "_Cancel",
      GTK_RESPONSE_CANCEL, "_Save", GTK_RESPONSE_ACCEPT, nullptr);
  gtk_file_chooser_set_do_overwrite_confirmation(GTK_FILE_CHOOSER(dialog), TRUE);
  gtk_file_chooser_set_current_name(GTK_FILE_CHOOSER(dialog), file_name.c_str());

  gint resp = gtk_dialog_run(GTK_DIALOG(dialog));
  g_autoptr(FlValue) res = fl_value_new_map();
  if (resp == GTK_RESPONSE_ACCEPT) {
    char* path = gtk_file_chooser_get_filename(GTK_FILE_CHOOSER(dialog));
    const uint8_t* data = fl_value_get_uint8_list(bytes_val);
    const size_t len = fl_value_get_length(bytes_val);
    GError* err = nullptr;
    if (path &&
        g_file_set_contents(path, reinterpret_cast<const gchar*>(data),
                            static_cast<gssize>(len), &err)) {
      fl_value_set_string_take(res, "status", fl_value_new_string("saved"));
      fl_value_set_string_take(res, "path", fl_value_new_string(path));
    } else {
      fl_value_set_string_take(res, "status", fl_value_new_string("error"));
      fl_value_set_string_take(
          res, "message",
          fl_value_new_string(err ? err->message : "Failed to write file"));
      if (err) g_error_free(err);
    }
    if (path) g_free(path);
  } else {
    fl_value_set_string_take(res, "status", fl_value_new_string("cancelled"));
  }
  gtk_widget_destroy(dialog);
  fl_method_call_respond_success(call, res, nullptr);
}

DesktopBridge* desktop_bridge_new(GtkWindow* window, FlView* view) {
  auto* bridge = new DesktopBridge();
  bridge->window = window;
  bridge->view = view;

  g_signal_connect(window, "delete-event", G_CALLBACK(OnWindowDeleteEvent),
                   bridge);
  g_signal_connect(window, "window-state-event",
                   G_CALLBACK(OnWindowStateEvent), bridge);

  FlEngine* engine = fl_view_get_engine(view);
  FlBinaryMessenger* messenger = fl_engine_get_binary_messenger(engine);
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();

  bridge->window_channel = fl_method_channel_new(
      messenger, kWindowChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      bridge->window_channel, HandleWindowMethodCall, bridge, nullptr);

  bridge->tray_channel = fl_method_channel_new(
      messenger, kTrayChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      bridge->tray_channel, HandleTrayMethodCall, bridge, nullptr);

  bridge->media_channel = fl_method_channel_new(
      messenger, kMediaChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      bridge->media_channel, HandleMediaMethodCall, bridge, nullptr);

  bridge->lyrics_channel = fl_method_channel_new(
      messenger, kLyricsChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      bridge->lyrics_channel, HandleLyricsMethodCall, bridge, nullptr);

  bridge->file_export_channel = fl_method_channel_new(
      messenger, kFileExportChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      bridge->file_export_channel, HandleFileExportMethodCall, bridge, nullptr);

  return bridge;
}

void desktop_bridge_free(DesktopBridge* bridge) {
  if (!bridge) return;
  if (bridge->lyrics_window) {
    gtk_widget_destroy(bridge->lyrics_window);
    bridge->lyrics_window = nullptr;
  }
  if (bridge->mpris_owner_id != 0) {
    g_bus_unown_name(bridge->mpris_owner_id);
  }
  if (bridge->dbus_conn) {
    if (bridge->sni_reg_id != 0) {
      g_dbus_connection_unregister_object(bridge->dbus_conn,
                                          bridge->sni_reg_id);
    }
    if (bridge->mpris_root_reg_id != 0) {
      g_dbus_connection_unregister_object(bridge->dbus_conn,
                                          bridge->mpris_root_reg_id);
    }
    if (bridge->mpris_player_reg_id != 0) {
      g_dbus_connection_unregister_object(bridge->dbus_conn,
                                          bridge->mpris_player_reg_id);
    }
    g_object_unref(bridge->dbus_conn);
  }
  if (bridge->sni_node_info) {
    g_dbus_node_info_unref(bridge->sni_node_info);
  }
  if (bridge->mpris_node_info) {
    g_dbus_node_info_unref(bridge->mpris_node_info);
  }
  g_clear_object(&bridge->window_channel);
  g_clear_object(&bridge->tray_channel);
  g_clear_object(&bridge->media_channel);
  g_clear_object(&bridge->lyrics_channel);
  g_clear_object(&bridge->file_export_channel);
  delete bridge;
}
