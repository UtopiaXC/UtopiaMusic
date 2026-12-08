import 'dart:async';
import 'package:flutter/services.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';

const String _tag = 'DESKTOP_WINDOW_SERVICE';

/// Controls the native frameless desktop window across Windows, macOS, and Linux.
class DesktopWindowService {
  static final DesktopWindowService _instance =
      DesktopWindowService._internal();
  factory DesktopWindowService() => _instance;
  DesktopWindowService._internal();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia.music/desktop_window',
  );

  bool _isInitialized = false;
  bool _isMaximized = false;
  Future<void> Function()? _onCloseRequested;
  void Function(bool isMaximized)? _onMaximizedChanged;

  bool get isMaximized => _isMaximized;

  Future<void> init({
    required Future<void> Function() onCloseRequested,
    void Function(bool isMaximized)? onMaximizedChanged,
  }) async {
    if (!PlatformUtils.isDesktop) return;
    _onCloseRequested = onCloseRequested;
    _onMaximizedChanged = onMaximizedChanged;
    if (_isInitialized) return;

    _channel.setMethodCallHandler(_handleMethodCall);
    _isInitialized = true;
    try {
      await _channel.invokeMethod('initialize');
      _isMaximized = await queryMaximized();
    } catch (e) {
      Log.d(_tag, 'Window channel unavailable: $e');
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onCloseRequested':
        if (_onCloseRequested != null) {
          await _onCloseRequested!();
        }
        break;
      case 'onMaximizedChanged':
        final maximized = call.arguments == true;
        _isMaximized = maximized;
        _onMaximizedChanged?.call(maximized);
        break;
    }
    return null;
  }

  Future<void> startDragging() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('startDragging');
    } catch (_) {}
  }

  Future<void> minimize() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('minimize');
    } catch (_) {}
  }

  Future<void> toggleMaximize() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      final res = await _channel.invokeMethod('toggleMaximize');
      if (res is bool) {
        _isMaximized = res;
        _onMaximizedChanged?.call(res);
      }
    } catch (_) {}
  }

  Future<bool> queryMaximized() async {
    if (!PlatformUtils.isDesktop) return false;
    try {
      final res = await _channel.invokeMethod('isMaximized');
      if (res is bool) {
        _isMaximized = res;
        return res;
      }
    } catch (_) {}
    return _isMaximized;
  }

  Future<void> close() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('close');
    } catch (_) {}
  }

  Future<void> hideToTray() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('hideToTray');
    } catch (_) {}
  }

  Future<void> showFromTray() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('showFromTray');
    } catch (_) {}
  }

  Future<void> forceQuit() async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('forceQuit');
    } catch (_) {}
  }

  Future<void> setAlwaysOnTop(bool value) async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('setAlwaysOnTop', {'value': value});
    } catch (_) {}
  }

  Future<void> setDarkMode(bool isDark) async {
    if (!PlatformUtils.isDesktop) return;
    try {
      await _channel.invokeMethod('setDarkMode', {'isDark': isDark});
    } catch (_) {}
  }
}
