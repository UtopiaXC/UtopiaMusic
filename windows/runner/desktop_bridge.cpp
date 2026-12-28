#include "desktop_bridge.h"

#include <dwmapi.h>
#include <roapi.h>
#include <shellapi.h>
#include <shobjidl.h>
#include <systemmediatransportcontrolsinterop.h>
#include <windows.media.h>
#include <windowsx.h>
#include <winstring.h>
#include <wrl/client.h>
#include <wrl/event.h>
#include <wrl/wrappers/corewrappers.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <vector>

using std::max;
using std::min;
#include <gdiplus.h>

#include "resource.h"

namespace {

constexpr UINT kWmTrayCallback = WM_APP + 101;
constexpr UINT kWmSmtcButton = WM_APP + 102;
constexpr UINT kTrayIconId = 1001;

constexpr UINT kTrayCmdShowHide = 2001;
constexpr UINT kTrayCmdPlayPause = 2002;
constexpr UINT kTrayCmdPrev = 2003;
constexpr UINT kTrayCmdNext = 2004;
constexpr UINT kTrayCmdLyrics = 2005;
constexpr UINT kTrayCmdLyricsLock = 2006;
constexpr UINT kTrayCmdQuit = 2007;

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

#ifndef DWMWA_WINDOW_CORNER_PREFERENCE
#define DWMWA_WINDOW_CORNER_PREFERENCE 33
#endif

constexpr const wchar_t kLyricsWndClass[] = L"UTOPIA_DESKTOP_LYRICS_WND";

std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) return L"";
  int len = MultiByteToWideChar(CP_UTF8, 0, utf8.data(),
                                static_cast<int>(utf8.size()), nullptr, 0);
  if (len <= 0) return L"";
  std::wstring out(static_cast<size_t>(len), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()),
                      out.data(), len);
  return out;
}

std::string GetStringArg(const flutter::EncodableMap& map, const char* key) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (auto* s = std::get_if<std::string>(&it->second)) {
      return *s;
    }
  }
  return "";
}

bool GetBoolArg(const flutter::EncodableMap& map,
                const char* key,
                bool fallback = false) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (auto* b = std::get_if<bool>(&it->second)) {
      return *b;
    }
  }
  return fallback;
}

double GetDoubleArg(const flutter::EncodableMap& map,
                    const char* key,
                    double fallback = 0.0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (auto* d = std::get_if<double>(&it->second)) {
      return *d;
    }
    if (auto* i = std::get_if<int32_t>(&it->second)) {
      return static_cast<double>(*i);
    }
    if (auto* i64 = std::get_if<int64_t>(&it->second)) {
      return static_cast<double>(*i64);
    }
  }
  return fallback;
}

int64_t GetIntArg(const flutter::EncodableMap& map,
                  const char* key,
                  int64_t fallback = 0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (auto* i = std::get_if<int32_t>(&it->second)) {
      return *i;
    }
    if (auto* i64 = std::get_if<int64_t>(&it->second)) {
      return *i64;
    }
  }
  return fallback;
}

}  // namespace

using Microsoft::WRL::Callback;
using Microsoft::WRL::ComPtr;
using Microsoft::WRL::Wrappers::HString;
namespace ABI_Media = ABI::Windows::Media;

class DesktopBridge::Impl {
 public:
  Impl(HWND hwnd, flutter::FlutterViewController* controller)
      : hwnd_(hwnd), controller_(controller) {
    Gdiplus::GdiplusStartupInput gdi_input;
    if (Gdiplus::GdiplusStartup(&gdiplus_token_, &gdi_input, nullptr) ==
        Gdiplus::Ok) {
      gdiplus_started_ = true;
    }
    RegisterChannels();
  }

  ~Impl() {
    DestroyLyricsWindow();
    RemoveTrayIcon();
    if (smtc_ && smtc_token_.value != 0) {
      smtc_->remove_ButtonPressed(smtc_token_);
    }
    if (gdiplus_started_) {
      Gdiplus::GdiplusShutdown(gdiplus_token_);
    }
  }

  std::optional<LRESULT> HandleWindowMessage(HWND hwnd,
                                             UINT message,
                                             WPARAM wparam,
                                             LPARAM lparam) {
    switch (message) {
      case WM_NCCALCSIZE: {
        if (frameless_initialized_ && wparam == TRUE) {
          auto* params = reinterpret_cast<NCCALCSIZE_PARAMS*>(lparam);
          if (IsZoomed(hwnd)) {
            HMONITOR mon = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
            MONITORINFO mi{};
            mi.cbSize = sizeof(mi);
            if (GetMonitorInfoW(mon, &mi)) {
              params->rgrc[0] = mi.rcWork;
            }
          }
          return 0;
        }
        break;
      }

      case WM_NCHITTEST: {
        if (frameless_initialized_ && !IsZoomed(hwnd)) {
          RECT rc{};
          GetWindowRect(hwnd, &rc);
          const int x = GET_X_LPARAM(lparam);
          const int y = GET_Y_LPARAM(lparam);
          const int border = 6;
          const bool left = x >= rc.left && x < rc.left + border;
          const bool right = x <= rc.right && x > rc.right - border;
          const bool top = y >= rc.top && y < rc.top + border;
          const bool bottom = y <= rc.bottom && y > rc.bottom - border;
          if (top && left) return HTTOPLEFT;
          if (top && right) return HTTOPRIGHT;
          if (bottom && left) return HTBOTTOMLEFT;
          if (bottom && right) return HTBOTTOMRIGHT;
          if (left) return HTLEFT;
          if (right) return HTRIGHT;
          if (top) return HTTOP;
          if (bottom) return HTBOTTOM;
        }
        break;
      }

      case WM_SIZE: {
        if (window_channel_ &&
            (wparam == SIZE_MAXIMIZED || wparam == SIZE_RESTORED)) {
          window_channel_->InvokeMethod(
              "onMaximizedChanged",
              std::make_unique<flutter::EncodableValue>(wparam ==
                                                        SIZE_MAXIMIZED));
        }
        break;
      }

      case WM_CLOSE: {
        if (frameless_initialized_ && !force_quit_ && window_channel_) {
          window_channel_->InvokeMethod("onCloseRequested", nullptr);
          return 0;
        }
        break;
      }

      case kWmTrayCallback: {
        const UINT event = LOWORD(lparam);
        if (event == WM_LBUTTONUP || event == WM_LBUTTONDBLCLK) {
          ShowMainWindow();
        } else if (event == WM_RBUTTONUP || event == WM_CONTEXTMENU) {
          ShowTrayContextMenu();
        }
        return 0;
      }

      case kWmSmtcButton: {
        HandleSmtcButtonOnMainThread(static_cast<int>(wparam));
        return 0;
      }
    }
    return std::nullopt;
  }

 private:
  void RegisterChannels() {
    auto* messenger = controller_->engine()->messenger();
    const auto& codec = flutter::StandardMethodCodec::GetInstance();

    window_channel_ =
        std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            messenger, "com.utopiaxc.utopia.music/desktop_window", &codec);
    window_channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          HandleWindowMethod(call, std::move(result));
        });

    tray_channel_ =
        std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            messenger, "com.utopiaxc.utopia.music/desktop_tray", &codec);
    tray_channel_->SetMethodCallHandler([this](const auto& call, auto result) {
      HandleTrayMethod(call, std::move(result));
    });

    media_channel_ =
        std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            messenger, "com.utopiaxc.utopia.music/desktop_media", &codec);
    media_channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          HandleMediaMethod(call, std::move(result));
        });

    lyrics_channel_ =
        std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            messenger, "com.utopiaxc.utopia.music/desktop_lyrics", &codec);
    lyrics_channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          HandleLyricsMethod(call, std::move(result));
        });

    file_export_channel_ =
        std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
            messenger, "com.utopiaxc.utopia.music/file_export", &codec);
    file_export_channel_->SetMethodCallHandler(
        [this](const auto& call, auto result) {
          HandleFileExportMethod(call, std::move(result));
        });
  }

  // ---- Native File Export (IFileSaveDialog) ----
  void HandleFileExportMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    if (call.method_name() != "saveFile") {
      result->NotImplemented();
      return;
    }
    const auto* map = std::get_if<flutter::EncodableMap>(call.arguments());
    if (!map) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Invalid arguments")},
      }));
      return;
    }
    const std::string file_name = GetStringArg(*map, "fileName");
    auto bytes_it = map->find(flutter::EncodableValue("bytes"));
    if (bytes_it == map->end()) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Missing bytes")},
      }));
      return;
    }
    const auto* bytes = std::get_if<std::vector<uint8_t>>(&bytes_it->second);
    if (!bytes) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Invalid bytes payload")},
      }));
      return;
    }

    ComPtr<IFileSaveDialog> dialog;
    HRESULT hr = CoCreateInstance(CLSID_FileSaveDialog, nullptr,
                                  CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dialog));
    if (FAILED(hr) || !dialog) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Failed to open Save dialog")},
      }));
      return;
    }

    DWORD options = 0;
    if (SUCCEEDED(dialog->GetOptions(&options))) {
      dialog->SetOptions(options | FOS_FORCEFILESYSTEM | FOS_OVERWRITEPROMPT);
    }
    COMDLG_FILTERSPEC filters[] = {
        {L"Log Files (*.log)", L"*.log"},
        {L"Text Files (*.txt)", L"*.txt"},
        {L"All Files (*.*)", L"*.*"},
    };
    dialog->SetFileTypes(ARRAYSIZE(filters), filters);
    dialog->SetDefaultExtension(L"log");
    const std::wstring default_name =
        file_name.empty() ? L"UtopiaMusic.log" : Utf8ToWide(file_name);
    dialog->SetFileName(default_name.c_str());

    hr = dialog->Show(hwnd_);
    if (hr == HRESULT_FROM_WIN32(ERROR_CANCELLED)) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"),
           flutter::EncodableValue("cancelled")},
      }));
      return;
    }
    if (FAILED(hr)) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Save dialog failed")},
      }));
      return;
    }

    ComPtr<IShellItem> item;
    if (FAILED(dialog->GetResult(&item)) || !item) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Failed to resolve selected path")},
      }));
      return;
    }

    PWSTR raw_path = nullptr;
    if (FAILED(item->GetDisplayName(SIGDN_FILESYSPATH, &raw_path)) ||
        !raw_path) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Failed to get file path")},
      }));
      return;
    }
    std::wstring wide_path(raw_path);
    CoTaskMemFree(raw_path);

    HANDLE file = CreateFileW(wide_path.c_str(), GENERIC_WRITE, 0, nullptr,
                              CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file == INVALID_HANDLE_VALUE) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Failed to open destination file")},
      }));
      return;
    }

    bool write_ok = true;
    size_t written_total = 0;
    while (written_total < bytes->size()) {
      DWORD chunk = static_cast<DWORD>(
          min<size_t>(bytes->size() - written_total, 64 * 1024));
      DWORD written = 0;
      if (!WriteFile(file, bytes->data() + written_total, chunk, &written,
                     nullptr) ||
          written == 0) {
        write_ok = false;
        break;
      }
      written_total += written;
    }
    CloseHandle(file);

    if (!write_ok) {
      result->Success(flutter::EncodableValue(flutter::EncodableMap{
          {flutter::EncodableValue("status"), flutter::EncodableValue("error")},
          {flutter::EncodableValue("message"),
           flutter::EncodableValue("Failed to write file")},
      }));
      return;
    }

    int utf8_len = WideCharToMultiByte(
        CP_UTF8, 0, wide_path.data(), static_cast<int>(wide_path.size()),
        nullptr, 0, nullptr, nullptr);
    std::string utf8_path(utf8_len > 0 ? static_cast<size_t>(utf8_len) : 0,
                          '\0');
    if (utf8_len > 0) {
      WideCharToMultiByte(CP_UTF8, 0, wide_path.data(),
                          static_cast<int>(wide_path.size()), utf8_path.data(),
                          utf8_len, nullptr, nullptr);
    }

    result->Success(flutter::EncodableValue(flutter::EncodableMap{
        {flutter::EncodableValue("status"), flutter::EncodableValue("saved")},
        {flutter::EncodableValue("path"), flutter::EncodableValue(utf8_path)},
    }));
  }

  // ---- Window methods ----
  void HandleWindowMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const auto& method = call.method_name();
    if (method == "initialize") {
      InitializeFramelessWindow();
      result->Success();
    } else if (method == "startDragging") {
      ReleaseCapture();
      SendMessageW(hwnd_, WM_NCLBUTTONDOWN, HTCAPTION, 0);
      result->Success();
    } else if (method == "minimize") {
      ShowWindow(hwnd_, SW_MINIMIZE);
      result->Success();
    } else if (method == "toggleMaximize") {
      if (IsZoomed(hwnd_)) {
        ShowWindow(hwnd_, SW_RESTORE);
        result->Success(flutter::EncodableValue(false));
      } else {
        ShowWindow(hwnd_, SW_MAXIMIZE);
        result->Success(flutter::EncodableValue(true));
      }
    } else if (method == "isMaximized") {
      result->Success(flutter::EncodableValue(IsZoomed(hwnd_) != FALSE));
    } else if (method == "close") {
      PostMessageW(hwnd_, WM_CLOSE, 0, 0);
      result->Success();
    } else if (method == "hideToTray") {
      ShowWindow(hwnd_, SW_HIDE);
      result->Success();
    } else if (method == "showFromTray") {
      ShowMainWindow();
      result->Success();
    } else if (method == "forceQuit") {
      force_quit_ = true;
      DestroyLyricsWindow();
      RemoveTrayIcon();
      result->Success();
      PostMessageW(hwnd_, WM_CLOSE, 0, 0);
    } else if (method == "setAlwaysOnTop") {
      bool on_top = false;
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        on_top = GetBoolArg(*map, "value", false);
      }
      SetWindowPos(hwnd_, on_top ? HWND_TOPMOST : HWND_NOTOPMOST, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
      result->Success();
    } else if (method == "setDarkMode") {
      bool is_dark = true;
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        is_dark = GetBoolArg(*map, "isDark", true);
      }
      BOOL dark_val = is_dark ? TRUE : FALSE;
      DwmSetWindowAttribute(hwnd_, DWMWA_USE_IMMERSIVE_DARK_MODE, &dark_val,
                            sizeof(dark_val));
      result->Success();
    } else {
      result->NotImplemented();
    }
  }

  void InitializeFramelessWindow() {
    if (frameless_initialized_) return;
    frameless_initialized_ = true;
    LONG_PTR style = GetWindowLongPtrW(hwnd_, GWL_STYLE);
    style |= WS_THICKFRAME | WS_CAPTION | WS_MAXIMIZEBOX | WS_MINIMIZEBOX |
             WS_SYSMENU;
    SetWindowLongPtrW(hwnd_, GWL_STYLE, style);
    DWORD corner = 2;  // DWMWCP_ROUND
    DwmSetWindowAttribute(hwnd_, DWMWA_WINDOW_CORNER_PREFERENCE, &corner,
                          sizeof(corner));
    SetWindowPos(hwnd_, nullptr, 0, 0, 0, 0,
                 SWP_FRAMECHANGED | SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER |
                     SWP_NOACTIVATE);
  }

  void ShowMainWindow() {
    if (IsIconic(hwnd_)) {
      ShowWindow(hwnd_, SW_RESTORE);
    } else {
      ShowWindow(hwnd_, SW_SHOW);
    }
    SetForegroundWindow(hwnd_);
  }

  // ---- Tray methods ----
  void HandleTrayMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const auto& method = call.method_name();
    if (method == "initialize") {
      AddTrayIcon();
      result->Success();
    } else if (method == "updateState") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        tray_song_title_ = GetStringArg(*map, "songTitle");
        tray_artist_ = GetStringArg(*map, "artist");
        tray_is_playing_ = GetBoolArg(*map, "isPlaying", false);
        tray_lyrics_visible_ = GetBoolArg(*map, "lyricsVisible", false);
        tray_lyrics_locked_ = GetBoolArg(*map, "lyricsLocked", false);
        tray_is_zh_ = GetBoolArg(*map, "isZh", true);
        UpdateTrayTooltip();
      }
      result->Success();
    } else if (method == "dispose") {
      RemoveTrayIcon();
      result->Success();
    } else {
      result->NotImplemented();
    }
  }

  void AddTrayIcon() {
    if (tray_added_) return;
    NOTIFYICONDATAW nid{};
    nid.cbSize = sizeof(nid);
    nid.hWnd = hwnd_;
    nid.uID = kTrayIconId;
    nid.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
    nid.uCallbackMessage = kWmTrayCallback;
    nid.hIcon = LoadIconW(GetModuleHandleW(nullptr),
                          MAKEINTRESOURCEW(IDI_APP_ICON));
    wcscpy_s(nid.szTip, L"Utopia Music");
    if (Shell_NotifyIconW(NIM_ADD, &nid)) {
      tray_added_ = true;
    }
  }

  void UpdateTrayTooltip() {
    if (!tray_added_) return;
    NOTIFYICONDATAW nid{};
    nid.cbSize = sizeof(nid);
    nid.hWnd = hwnd_;
    nid.uID = kTrayIconId;
    nid.uFlags = NIF_TIP;
    std::wstring tip = L"Utopia Music";
    if (!tray_song_title_.empty()) {
      tip = Utf8ToWide(tray_song_title_);
      if (!tray_artist_.empty()) {
        tip += L" - " + Utf8ToWide(tray_artist_);
      }
    }
    if (tip.size() >= 127) {
      tip = tip.substr(0, 124) + L"...";
    }
    wcscpy_s(nid.szTip, tip.c_str());
    Shell_NotifyIconW(NIM_MODIFY, &nid);
  }

  void RemoveTrayIcon() {
    if (!tray_added_) return;
    NOTIFYICONDATAW nid{};
    nid.cbSize = sizeof(nid);
    nid.hWnd = hwnd_;
    nid.uID = kTrayIconId;
    Shell_NotifyIconW(NIM_DELETE, &nid);
    tray_added_ = false;
  }

  void ShowTrayContextMenu() {
    HMENU menu = CreatePopupMenu();
    if (!menu) return;

    const bool zh = tray_is_zh_;
    AppendMenuW(menu, MF_STRING, kTrayCmdShowHide,
                zh ? L"显示 / 隐藏主窗口" : L"Show / Hide Window");
    if (!tray_song_title_.empty()) {
      std::wstring label = Utf8ToWide(tray_song_title_);
      if (!tray_artist_.empty()) {
        label += L" - " + Utf8ToWide(tray_artist_);
      }
      AppendMenuW(menu, MF_STRING | MF_DISABLED | MF_GRAYED, 0, label.c_str());
    }
    AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    AppendMenuW(menu, MF_STRING, kTrayCmdPlayPause,
                tray_is_playing_ ? (zh ? L"暂停" : L"Pause")
                                 : (zh ? L"播放" : L"Play"));
    AppendMenuW(menu, MF_STRING, kTrayCmdPrev,
                zh ? L"上一首" : L"Previous");
    AppendMenuW(menu, MF_STRING, kTrayCmdNext, zh ? L"下一首" : L"Next");
    AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    AppendMenuW(menu,
                MF_STRING | (tray_lyrics_visible_ ? MF_CHECKED : MF_UNCHECKED),
                kTrayCmdLyrics, zh ? L"桌面字幕" : L"Desktop Lyrics");
    if (tray_lyrics_visible_) {
      AppendMenuW(
          menu, MF_STRING | (tray_lyrics_locked_ ? MF_CHECKED : MF_UNCHECKED),
          kTrayCmdLyricsLock, zh ? L"锁定桌面字幕" : L"Lock Desktop Lyrics");
    }
    AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    AppendMenuW(menu, MF_STRING, kTrayCmdQuit,
                zh ? L"退出 Utopia Music" : L"Quit Utopia Music");

    POINT pt{};
    GetCursorPos(&pt);
    SetForegroundWindow(hwnd_);
    UINT cmd = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON,
                              pt.x, pt.y, 0, hwnd_, nullptr);
    DestroyMenu(menu);

    if (!tray_channel_) return;
    switch (cmd) {
      case kTrayCmdShowHide:
        tray_channel_->InvokeMethod("onShowHide", nullptr);
        break;
      case kTrayCmdPlayPause:
        tray_channel_->InvokeMethod("onPlayPause", nullptr);
        break;
      case kTrayCmdPrev:
        tray_channel_->InvokeMethod("onPrevious", nullptr);
        break;
      case kTrayCmdNext:
        tray_channel_->InvokeMethod("onNext", nullptr);
        break;
      case kTrayCmdLyrics:
        tray_channel_->InvokeMethod("onToggleLyrics", nullptr);
        break;
      case kTrayCmdLyricsLock:
        tray_channel_->InvokeMethod("onToggleLyricsLock", nullptr);
        break;
      case kTrayCmdQuit:
        tray_channel_->InvokeMethod("onQuit", nullptr);
        break;
      default:
        break;
    }
  }

  // ---- Media Controls (Windows SMTC) ----
  void HandleMediaMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const auto& method = call.method_name();
    if (method == "initialize") {
      InitializeSmtc();
      result->Success();
    } else if (method == "updateNowPlaying") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        UpdateSmtcMetadata(GetStringArg(*map, "title"),
                           GetStringArg(*map, "artist"),
                           GetBoolArg(*map, "isPlaying", false));
      }
      result->Success();
    } else if (method == "updatePlaybackState") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        UpdateSmtcPlaybackState(GetBoolArg(*map, "isPlaying", false));
      }
      result->Success();
    } else if (method == "updateCommandState") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        if (smtc_) {
          smtc_->put_IsNextEnabled(GetBoolArg(*map, "hasNext", true));
          smtc_->put_IsPreviousEnabled(GetBoolArg(*map, "hasPrevious", true));
        }
      }
      result->Success();
    } else if (method == "updatePosition") {
      result->Success();
    } else if (method == "clearNowPlaying") {
      if (smtc_) {
        ComPtr<ABI_Media::ISystemMediaTransportControlsDisplayUpdater> updater;
        if (SUCCEEDED(smtc_->get_DisplayUpdater(&updater)) && updater) {
          updater->ClearAll();
          updater->Update();
        }
        smtc_->put_PlaybackStatus(ABI_Media::MediaPlaybackStatus_Stopped);
      }
      result->Success();
    } else {
      result->NotImplemented();
    }
  }

  void InitializeSmtc() {
    if (smtc_) return;
    HString class_name;
    if (FAILED(class_name.Set(
            RuntimeClass_Windows_Media_SystemMediaTransportControls))) {
      return;
    }
    ComPtr<ISystemMediaTransportControlsInterop> interop;
    if (FAILED(RoGetActivationFactory(class_name.Get(),
                                      IID_PPV_ARGS(&interop))) ||
        !interop) {
      return;
    }
    if (FAILED(interop->GetForWindow(hwnd_, IID_PPV_ARGS(&smtc_))) || !smtc_) {
      return;
    }
    smtc_->put_IsEnabled(TRUE);
    smtc_->put_IsPlayEnabled(TRUE);
    smtc_->put_IsPauseEnabled(TRUE);
    smtc_->put_IsNextEnabled(TRUE);
    smtc_->put_IsPreviousEnabled(TRUE);

    HWND target_hwnd = hwnd_;
    auto handler = Callback<
        ABI::Windows::Foundation::ITypedEventHandler<
            ABI_Media::SystemMediaTransportControls*,
            ABI_Media::SystemMediaTransportControlsButtonPressedEventArgs*>>(
        [target_hwnd](
            ABI_Media::ISystemMediaTransportControls*,
            ABI_Media::ISystemMediaTransportControlsButtonPressedEventArgs*
                args) -> HRESULT {
          if (!args) return S_OK;
          ABI_Media::SystemMediaTransportControlsButton btn{};
          if (SUCCEEDED(args->get_Button(&btn))) {
            PostMessageW(target_hwnd, kWmSmtcButton, static_cast<WPARAM>(btn),
                         0);
          }
          return S_OK;
        });
    smtc_->add_ButtonPressed(handler.Get(), &smtc_token_);
  }

  void HandleSmtcButtonOnMainThread(int button_val) {
    if (!media_channel_) return;
    const auto btn =
        static_cast<ABI_Media::SystemMediaTransportControlsButton>(button_val);
    switch (btn) {
      case ABI_Media::SystemMediaTransportControlsButton_Play:
        media_channel_->InvokeMethod("onPlay", nullptr);
        break;
      case ABI_Media::SystemMediaTransportControlsButton_Pause:
        media_channel_->InvokeMethod("onPause", nullptr);
        break;
      case ABI_Media::SystemMediaTransportControlsButton_Next:
        media_channel_->InvokeMethod("onNext", nullptr);
        break;
      case ABI_Media::SystemMediaTransportControlsButton_Previous:
        media_channel_->InvokeMethod("onPrevious", nullptr);
        break;
      default:
        break;
    }
  }

  void UpdateSmtcMetadata(const std::string& title,
                          const std::string& artist,
                          bool is_playing) {
    if (!smtc_) return;
    ComPtr<ABI_Media::ISystemMediaTransportControlsDisplayUpdater> updater;
    if (SUCCEEDED(smtc_->get_DisplayUpdater(&updater)) && updater) {
      updater->put_Type(ABI_Media::MediaPlaybackType_Music);
      ComPtr<ABI_Media::IMusicDisplayProperties> music;
      if (SUCCEEDED(updater->get_MusicProperties(&music)) && music) {
        HString h_title;
        HString h_artist;
        h_title.Set(Utf8ToWide(title).c_str());
        h_artist.Set(Utf8ToWide(artist).c_str());
        music->put_Title(h_title.Get());
        music->put_Artist(h_artist.Get());
      }
      updater->Update();
    }
    UpdateSmtcPlaybackState(is_playing);
  }

  void UpdateSmtcPlaybackState(bool is_playing) {
    if (!smtc_) return;
    smtc_->put_PlaybackStatus(is_playing
                                  ? ABI_Media::MediaPlaybackStatus_Playing
                                  : ABI_Media::MediaPlaybackStatus_Paused);
  }

  // ---- Desktop Lyrics Floating Overlay ----
  void HandleLyricsMethod(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const auto& method = call.method_name();
    if (method == "show") {
      EnsureLyricsWindow();
      ShowWindow(lyrics_hwnd_, SW_SHOWNOACTIVATE);
      RenderLyricsOverlay();
      result->Success();
    } else if (method == "hide") {
      if (lyrics_hwnd_) {
        ShowWindow(lyrics_hwnd_, SW_HIDE);
      }
      result->Success();
    } else if (method == "setLocked") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        lyrics_locked_ = GetBoolArg(*map, "locked", false);
        ApplyLyricsLockStyle();
        RenderLyricsOverlay();
      }
      result->Success();
    } else if (method == "updateLyric") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        lyrics_primary_ = Utf8ToWide(GetStringArg(*map, "primary"));
        lyrics_secondary_ = Utf8ToWide(GetStringArg(*map, "secondary"));
        lyrics_progress_ = static_cast<float>(
            std::clamp(GetDoubleArg(*map, "progress", 0.0), 0.0, 1.0));
        lyrics_is_playing_ = GetBoolArg(*map, "isPlaying", false);
        RenderLyricsOverlay();
      }
      result->Success();
    } else if (method == "updateStyle") {
      if (auto* map = std::get_if<flutter::EncodableMap>(call.arguments())) {
        lyrics_font_size_ =
            static_cast<float>(GetDoubleArg(*map, "fontSize", 26.0));
        lyrics_color_argb_ =
            static_cast<uint32_t>(GetIntArg(*map, "color", 0xFFFFFFFF));
        lyrics_opacity_ =
            static_cast<float>(GetDoubleArg(*map, "opacity", 0.95));
        RenderLyricsOverlay();
      }
      result->Success();
    } else {
      result->NotImplemented();
    }
  }

  void EnsureLyricsWindow() {
    if (lyrics_hwnd_) return;

    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.lpfnWndProc = LyricsWndProc;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.lpszClassName = kLyricsWndClass;
    wc.hCursor = LoadCursorW(nullptr, IDC_SIZEALL);
    RegisterClassExW(&wc);

    const float s = GetDpiScaleForWindow(hwnd_);
    const int init_w = static_cast<int>(std::lround(kBaseLyricsWidth * s));
    const int init_h = static_cast<int>(std::lround(kBaseLyricsHeight * s));
    RECT work{};
    SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
    const int x = work.left + ((work.right - work.left) - init_w) / 2;
    const int y = work.bottom - init_h - static_cast<int>(std::lround(42 * s));

    lyrics_hwnd_ = CreateWindowExW(
        WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE,
        kLyricsWndClass, L"Utopia Lyrics", WS_POPUP, x, y, init_w,
        init_h, nullptr, nullptr, GetModuleHandleW(nullptr), this);
    ApplyLyricsLockStyle();
  }

  void DestroyLyricsWindow() {
    if (lyrics_hwnd_) {
      DestroyWindow(lyrics_hwnd_);
      lyrics_hwnd_ = nullptr;
    }
  }

  void ApplyLyricsLockStyle() {
    if (!lyrics_hwnd_) return;
    LONG_PTR ex = GetWindowLongPtrW(lyrics_hwnd_, GWL_EXSTYLE);
    if (lyrics_locked_) {
      ex |= WS_EX_TRANSPARENT;
      lyrics_hovered_ = false;
    } else {
      ex &= ~WS_EX_TRANSPARENT;
    }
    SetWindowLongPtrW(lyrics_hwnd_, GWL_EXSTYLE, ex);
  }

  static LRESULT CALLBACK LyricsWndProc(HWND hwnd,
                                        UINT msg,
                                        WPARAM wparam,
                                        LPARAM lparam) {
    Impl* self = nullptr;
    if (msg == WM_NCCREATE) {
      auto* cs = reinterpret_cast<CREATESTRUCTW*>(lparam);
      self = static_cast<Impl*>(cs->lpCreateParams);
      SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
    } else {
      self = reinterpret_cast<Impl*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
    }
    if (self) {
      return self->HandleLyricsMessage(hwnd, msg, wparam, lparam);
    }
    return DefWindowProcW(hwnd, msg, wparam, lparam);
  }

  static constexpr int kBaseLyricsWidth = 820;
  static constexpr int kBaseLyricsHeight = 124;

  static float GetDpiScaleForWindow(HWND target_hwnd) {
    if (target_hwnd) {
      const UINT dpi = GetDpiForWindow(target_hwnd);
      if (dpi >= 96) {
        return static_cast<float>(dpi) / 96.0f;
      }
    }
    HDC hdc = GetDC(nullptr);
    int log_px = hdc ? GetDeviceCaps(hdc, LOGPIXELSX) : 96;
    if (hdc) ReleaseDC(nullptr, hdc);
    return max(1.0f, static_cast<float>(log_px) / 96.0f);
  }

  float GetLyricsDpiScale() const {
    return GetDpiScaleForWindow(lyrics_hwnd_ ? lyrics_hwnd_ : hwnd_);
  }

  int LyricsWidthPx() const {
    return static_cast<int>(std::lround(kBaseLyricsWidth * GetLyricsDpiScale()));
  }

  int LyricsHeightPx() const {
    return static_cast<int>(
        std::lround(kBaseLyricsHeight * GetLyricsDpiScale()));
  }

  int HitTestLyricsButton(int x, int y) const {
    if (!lyrics_hovered_ || lyrics_locked_) return -1;
    const float s = GetLyricsDpiScale();
    const float top = 6.0f * s;
    const float btn_w = 32.0f * s;
    const float btn_h = 26.0f * s;
    const float gap = 8.0f * s;
    if (y < top || y > top + btn_h) return -1;
    const float total_w = 5.0f * btn_w + 4.0f * gap;
    const float start_x = (static_cast<float>(LyricsWidthPx()) - total_w) / 2.0f;
    for (int i = 0; i < 5; ++i) {
      const float bx = start_x + i * (btn_w + gap);
      if (x >= bx && x <= bx + btn_w) return i;
    }
    return -1;
  }

  LRESULT HandleLyricsMessage(HWND hwnd,
                              UINT msg,
                              WPARAM wparam,
                              LPARAM lparam) {
    switch (msg) {
      case WM_MOUSEMOVE: {
        if (!lyrics_locked_) {
          if (!lyrics_hovered_) {
            lyrics_hovered_ = true;
            TRACKMOUSEEVENT tme{};
            tme.cbSize = sizeof(tme);
            tme.dwFlags = TME_LEAVE;
            tme.hwndTrack = hwnd;
            TrackMouseEvent(&tme);
            RenderLyricsOverlay();
          }
        }
        return 0;
      }

      case WM_MOUSELEAVE: {
        if (lyrics_hovered_) {
          lyrics_hovered_ = false;
          RenderLyricsOverlay();
        }
        return 0;
      }

      case WM_LBUTTONDOWN: {
        if (lyrics_locked_) return 0;
        const int x = GET_X_LPARAM(lparam);
        const int y = GET_Y_LPARAM(lparam);
        const int btn = HitTestLyricsButton(x, y);
        if (btn != -1 && lyrics_channel_) {
          switch (btn) {
            case 0:
              lyrics_channel_->InvokeMethod("onPrevious", nullptr);
              break;
            case 1:
              lyrics_channel_->InvokeMethod("onPlayPause", nullptr);
              break;
            case 2:
              lyrics_channel_->InvokeMethod("onNext", nullptr);
              break;
            case 3:
              lyrics_channel_->InvokeMethod("onToggleLock", nullptr);
              break;
            case 4:
              lyrics_channel_->InvokeMethod("onClose", nullptr);
              break;
          }
          return 0;
        }
        ReleaseCapture();
        SendMessageW(hwnd, WM_NCLBUTTONDOWN, HTCAPTION, 0);
        return 0;
      }

      case WM_RBUTTONUP: {
        if (!lyrics_locked_ && lyrics_channel_) {
          lyrics_channel_->InvokeMethod("onToggleLock", nullptr);
        }
        return 0;
      }

      case WM_DPICHANGED: {
        auto* suggested = reinterpret_cast<const RECT*>(lparam);
        if (suggested) {
          const int new_w = LyricsWidthPx();
          const int new_h = LyricsHeightPx();
          SetWindowPos(hwnd, nullptr, suggested->left, suggested->top, new_w,
                       new_h, SWP_NOZORDER | SWP_NOACTIVATE);
          RenderLyricsOverlay();
        }
        return 0;
      }
    }
    return DefWindowProcW(hwnd, msg, wparam, lparam);
  }

  void RenderLyricsOverlay() {
    if (!lyrics_hwnd_ || !gdiplus_started_ || !IsWindowVisible(lyrics_hwnd_)) {
      return;
    }

    const float s = GetLyricsDpiScale();
    const int w_px = LyricsWidthPx();
    const int h_px = LyricsHeightPx();

    BITMAPINFO bmi{};
    bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    bmi.bmiHeader.biWidth = w_px;
    bmi.bmiHeader.biHeight = -h_px;  // top-down
    bmi.bmiHeader.biPlanes = 1;
    bmi.bmiHeader.biBitCount = 32;
    bmi.bmiHeader.biCompression = BI_RGB;

    HDC screen_dc = GetDC(nullptr);
    HDC mem_dc = CreateCompatibleDC(screen_dc);
    void* bits = nullptr;
    HBITMAP dib = CreateDIBSection(screen_dc, &bmi, DIB_RGB_COLORS, &bits,
                                   nullptr, 0);
    if (!dib) {
      DeleteDC(mem_dc);
      ReleaseDC(nullptr, screen_dc);
      return;
    }

    HGDIOBJ old_bmp = SelectObject(mem_dc, dib);
    {
      Gdiplus::Graphics g(mem_dc);
      g.SetSmoothingMode(Gdiplus::SmoothingModeAntiAlias);
      g.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAliasGridFit);
      g.Clear(Gdiplus::Color(0, 0, 0, 0));

      if (lyrics_hovered_ && !lyrics_locked_) {
        Gdiplus::GraphicsPath bg_path;
        const float margin = 2.0f * s;
        const float r = 10.0f * s;
        const float w_f = static_cast<float>(w_px);
        const float h_f = static_cast<float>(h_px);
        bg_path.AddArc(margin, margin, r * 2, r * 2, 180, 90);
        bg_path.AddArc(w_f - margin - r * 2, margin, r * 2, r * 2, 270, 90);
        bg_path.AddArc(w_f - margin - r * 2, h_f - margin - r * 2, r * 2, r * 2,
                       0, 90);
        bg_path.AddArc(margin, h_f - margin - r * 2, r * 2, r * 2, 90, 90);
        bg_path.CloseFigure();

        Gdiplus::SolidBrush bg_brush(Gdiplus::Color(175, 28, 28, 28));
        Gdiplus::Pen border_pen(Gdiplus::Color(90, 255, 255, 255),
                                max(1.0f, 1.0f * s));
        g.FillPath(&bg_brush, &bg_path);
        g.DrawPath(&border_pen, &bg_path);

        // Mini hover toolbar: Prev, Play/Pause, Next, Lock, Close
        const wchar_t* labels[5] = {
            L"⏮", lyrics_is_playing_ ? L"⏸" : L"▶", L"⏭", L"🔒", L"✕"};
        const float btn_w = 32.0f * s;
        const float btn_h = 26.0f * s;
        const float gap = 8.0f * s;
        const float top = 6.0f * s;
        const float total_w = 5.0f * btn_w + 4.0f * gap;
        const float start_x = (w_f - total_w) / 2.0f;
        Gdiplus::FontFamily btn_ff(L"Segoe UI Symbol");
        Gdiplus::Font btn_font(&btn_ff, 12.5f * s, Gdiplus::FontStyleRegular,
                               Gdiplus::UnitPixel);
        Gdiplus::StringFormat btn_fmt;
        btn_fmt.SetAlignment(Gdiplus::StringAlignmentCenter);
        btn_fmt.SetLineAlignment(Gdiplus::StringAlignmentCenter);
        Gdiplus::SolidBrush btn_bg(Gdiplus::Color(85, 255, 255, 255));
        Gdiplus::SolidBrush btn_fg(Gdiplus::Color(245, 255, 255, 255));

        for (int i = 0; i < 5; ++i) {
          Gdiplus::RectF rect(start_x + i * (btn_w + gap), top, btn_w, btn_h);
          g.FillRectangle(&btn_bg, rect);
          g.DrawString(labels[i], -1, &btn_font, rect, &btn_fmt, &btn_fg);
        }
      }

      const uint8_t alpha = static_cast<uint8_t>(
          std::clamp(lyrics_opacity_ * 255.0f, 30.0f, 255.0f));
      const uint8_t r = static_cast<uint8_t>((lyrics_color_argb_ >> 16) & 0xFF);
      const uint8_t gr = static_cast<uint8_t>((lyrics_color_argb_ >> 8) & 0xFF);
      const uint8_t b = static_cast<uint8_t>(lyrics_color_argb_ & 0xFF);

      const std::wstring primary =
          lyrics_primary_.empty() ? L"Utopia Music" : lyrics_primary_;

      Gdiplus::FontFamily ff(L"Microsoft YaHei UI");
      Gdiplus::StringFormat fmt;
      fmt.SetAlignment(Gdiplus::StringAlignmentCenter);
      fmt.SetLineAlignment(Gdiplus::StringAlignmentCenter);
      fmt.SetTrimming(Gdiplus::StringTrimmingEllipsisCharacter);
      fmt.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap);

      Gdiplus::GraphicsPath text_path;
      const float pad_x = 18.0f * s;
      const float avail_w = static_cast<float>(w_px) - pad_x * 2.0f;
      const float primary_top =
          (lyrics_secondary_.empty() ? 38.0f : 34.0f) * s;
      const float primary_size = lyrics_font_size_ * s;

      // Measure natural unbounded width to scroll long lines horizontally.
      Gdiplus::StringFormat measure_fmt;
      measure_fmt.SetAlignment(Gdiplus::StringAlignmentNear);
      measure_fmt.SetLineAlignment(Gdiplus::StringAlignmentCenter);
      measure_fmt.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap |
                                 Gdiplus::StringFormatFlagsMeasureTrailingSpaces);
      Gdiplus::Font measure_font(&ff, primary_size, Gdiplus::FontStyleBold,
                                 Gdiplus::UnitPixel);
      Gdiplus::RectF measured_box;
      g.MeasureString(primary.c_str(), -1, &measure_font,
                      Gdiplus::PointF(0.0f, 0.0f), &measure_fmt, &measured_box);
      const float measured_w = measured_box.Width;

      if (measured_w > avail_w + 2.0f) {
        const float scroll_t =
            std::clamp((lyrics_progress_ - 0.12f) / 0.76f, 0.0f, 1.0f);
        const float draw_x = pad_x - (measured_w - avail_w) * scroll_t;
        Gdiplus::RectF scroll_rect(draw_x, primary_top,
                                   measured_w + 24.0f * s, 48.0f * s);
        Gdiplus::StringFormat scroll_fmt;
        scroll_fmt.SetAlignment(Gdiplus::StringAlignmentNear);
        scroll_fmt.SetLineAlignment(Gdiplus::StringAlignmentCenter);
        scroll_fmt.SetFormatFlags(Gdiplus::StringFormatFlagsNoWrap);
        text_path.AddString(primary.c_str(), -1, &ff, Gdiplus::FontStyleBold,
                            primary_size, scroll_rect, &scroll_fmt);

        g.SetClip(Gdiplus::RectF(pad_x, primary_top - 4.0f * s, avail_w,
                                 56.0f * s));
        Gdiplus::Pen outline_pen(Gdiplus::Color(alpha, 12, 12, 16), 3.6f * s);
        outline_pen.SetLineJoin(Gdiplus::LineJoinRound);
        g.DrawPath(&outline_pen, &text_path);

        Gdiplus::SolidBrush fill_brush(Gdiplus::Color(alpha, r, gr, b));
        g.FillPath(&fill_brush, &text_path);
        g.ResetClip();
      } else {
        Gdiplus::RectF primary_rect(pad_x, primary_top, avail_w, 48.0f * s);
        text_path.AddString(primary.c_str(), -1, &ff, Gdiplus::FontStyleBold,
                            primary_size, primary_rect, &fmt);

        Gdiplus::Pen outline_pen(Gdiplus::Color(alpha, 12, 12, 16), 3.6f * s);
        outline_pen.SetLineJoin(Gdiplus::LineJoinRound);
        g.DrawPath(&outline_pen, &text_path);

        Gdiplus::SolidBrush fill_brush(Gdiplus::Color(alpha, r, gr, b));
        g.FillPath(&fill_brush, &text_path);
      }

      if (!lyrics_secondary_.empty()) {
        const float sub_size = max(13.0f, lyrics_font_size_ * 0.58f) * s;
        Gdiplus::GraphicsPath sub_path;
        Gdiplus::RectF sub_rect(pad_x, 84.0f * s,
                                static_cast<float>(w_px) - pad_x * 2.0f,
                                30.0f * s);
        sub_path.AddString(lyrics_secondary_.c_str(), -1, &ff,
                           Gdiplus::FontStyleRegular, sub_size, sub_rect, &fmt);
        Gdiplus::Pen sub_outline(
            Gdiplus::Color(static_cast<uint8_t>(alpha * 0.85f), 12, 12, 16),
            2.4f * s);
        sub_outline.SetLineJoin(Gdiplus::LineJoinRound);
        g.DrawPath(&sub_outline, &sub_path);
        Gdiplus::SolidBrush sub_fill(
            Gdiplus::Color(static_cast<uint8_t>(alpha * 0.85f), r, gr, b));
        g.FillPath(&sub_fill, &sub_path);
      }
    }

    POINT pt_dst{};
    RECT wnd_rc{};
    GetWindowRect(lyrics_hwnd_, &wnd_rc);
    pt_dst.x = wnd_rc.left;
    pt_dst.y = wnd_rc.top;
    SIZE sz{w_px, h_px};
    POINT pt_src{0, 0};
    BLENDFUNCTION bf{AC_SRC_OVER, 0, 255, AC_SRC_ALPHA};
    UpdateLayeredWindow(lyrics_hwnd_, screen_dc, &pt_dst, &sz, mem_dc, &pt_src,
                        0, &bf, ULW_ALPHA);

    SelectObject(mem_dc, old_bmp);
    DeleteObject(dib);
    DeleteDC(mem_dc);
    ReleaseDC(nullptr, screen_dc);
  }

  HWND hwnd_;
  flutter::FlutterViewController* controller_;
  ULONG_PTR gdiplus_token_ = 0;
  bool gdiplus_started_ = false;
  bool frameless_initialized_ = false;
  bool force_quit_ = false;

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> tray_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      media_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      lyrics_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      file_export_channel_;

  bool tray_added_ = false;
  std::string tray_song_title_;
  std::string tray_artist_;
  bool tray_is_playing_ = false;
  bool tray_lyrics_visible_ = false;
  bool tray_lyrics_locked_ = false;
  bool tray_is_zh_ = true;

  ComPtr<ABI_Media::ISystemMediaTransportControls> smtc_;
  EventRegistrationToken smtc_token_{};

  HWND lyrics_hwnd_ = nullptr;
  bool lyrics_locked_ = false;
  bool lyrics_hovered_ = false;
  bool lyrics_is_playing_ = false;
  std::wstring lyrics_primary_;
  std::wstring lyrics_secondary_;
  float lyrics_progress_ = 0.0f;
  float lyrics_font_size_ = 26.0f;
  uint32_t lyrics_color_argb_ = 0xFFFFFFFF;
  float lyrics_opacity_ = 0.95f;
};

DesktopBridge::DesktopBridge(HWND hwnd,
                             flutter::FlutterViewController* controller)
    : impl_(std::make_unique<Impl>(hwnd, controller)) {}

DesktopBridge::~DesktopBridge() = default;

std::optional<LRESULT> DesktopBridge::HandleWindowMessage(HWND hwnd,
                                                            UINT message,
                                                            WPARAM wparam,
                                                            LPARAM lparam) {
  return impl_->HandleWindowMessage(hwnd, message, wparam, lparam);
}
