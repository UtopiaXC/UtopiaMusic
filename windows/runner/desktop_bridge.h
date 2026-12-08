#ifndef RUNNER_DESKTOP_BRIDGE_H_
#define RUNNER_DESKTOP_BRIDGE_H_

#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <memory>
#include <optional>
#include <string>

/// Native Windows integration providing:
/// - Frameless Fluent window chrome + DWM styling + close-to-tray interception
/// - Win32 System Tray icon & dynamic context menu
/// - Windows System Media Transport Controls (SMTC)
/// - GDI+ layered transparent Desktop Lyrics overlay with click-through lock
class DesktopBridge {
 public:
  DesktopBridge(HWND hwnd, flutter::FlutterViewController* controller);
  ~DesktopBridge();

  std::optional<LRESULT> HandleWindowMessage(HWND hwnd,
                                             UINT message,
                                             WPARAM wparam,
                                             LPARAM lparam);

 private:
  class Impl;
  std::unique_ptr<Impl> impl_;
};

#endif  // RUNNER_DESKTOP_BRIDGE_H_
