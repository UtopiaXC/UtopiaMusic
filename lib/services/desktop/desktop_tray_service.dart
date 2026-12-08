import 'package:flutter/services.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';

const String _tag = 'DESKTOP_TRAY_SERVICE';

/// Manages the native OS system tray icon and context menu on Windows, macOS, and Linux.
class DesktopTrayService {
  static final DesktopTrayService _instance = DesktopTrayService._internal();
  factory DesktopTrayService() => _instance;
  DesktopTrayService._internal();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia.music/desktop_tray',
  );

  bool _isInitialized = false;
  VoidCallback? _onShowHide;
  VoidCallback? _onPlayPause;
  VoidCallback? _onNext;
  VoidCallback? _onPrevious;
  VoidCallback? _onToggleLyrics;
  VoidCallback? _onToggleLyricsLock;
  VoidCallback? _onQuit;

  Future<void> init({
    required VoidCallback onShowHide,
    required VoidCallback onPlayPause,
    required VoidCallback onNext,
    required VoidCallback onPrevious,
    required VoidCallback onToggleLyrics,
    required VoidCallback onToggleLyricsLock,
    required VoidCallback onQuit,
  }) async {
    if (!PlatformUtils.isDesktop) return;
    _onShowHide = onShowHide;
    _onPlayPause = onPlayPause;
    _onNext = onNext;
    _onPrevious = onPrevious;
    _onToggleLyrics = onToggleLyrics;
    _onToggleLyricsLock = onToggleLyricsLock;
    _onQuit = onQuit;
    if (_isInitialized) return;

    _channel.setMethodCallHandler(_handleMethodCall);
    _isInitialized = true;
    try {
      await _channel.invokeMethod('initialize');
    } catch (e) {
      Log.d(_tag, 'Tray channel unavailable: $e');
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onShowHide':
        _onShowHide?.call();
        break;
      case 'onPlayPause':
        _onPlayPause?.call();
        break;
      case 'onNext':
        _onNext?.call();
        break;
      case 'onPrevious':
        _onPrevious?.call();
        break;
      case 'onToggleLyrics':
        _onToggleLyrics?.call();
        break;
      case 'onToggleLyricsLock':
        _onToggleLyricsLock?.call();
        break;
      case 'onQuit':
        _onQuit?.call();
        break;
    }
    return null;
  }

  Future<void> updateState({
    String? songTitle,
    String? artist,
    required bool isPlaying,
    required bool lyricsVisible,
    required bool lyricsLocked,
    bool isZh = true,
  }) async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    try {
      await _channel.invokeMethod('updateState', {
        'songTitle': songTitle ?? '',
        'artist': artist ?? '',
        'isPlaying': isPlaying,
        'lyricsVisible': lyricsVisible,
        'lyricsLocked': lyricsLocked,
        'isZh': isZh,
      });
    } catch (_) {}
  }

  Future<void> dispose() async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    try {
      await _channel.invokeMethod('dispose');
    } catch (_) {}
  }
}
