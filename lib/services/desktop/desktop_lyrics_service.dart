import 'dart:async';
import 'package:flutter/services.dart';
import 'package:utopia_music/connection/subtitles/subtitle_api.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/models/subtitle.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';

const String _tag = 'DESKTOP_LYRICS_SERVICE';

/// Pure matching helper for computing the active and next subtitle lines
/// for a given playback position.
class DesktopLyricsMatcher {
  const DesktopLyricsMatcher._();

  static ({String primary, String secondary}) matchLines({
    required List<SubtitleItem> items,
    required Duration position,
    required Song? song,
    bool isLiveMode = false,
  }) {
    if (song == null) {
      return (primary: 'Utopia Music', secondary: '');
    }
    if (isLiveMode) {
      return (primary: song.title, secondary: song.artist);
    }
    if (items.isEmpty) {
      return (primary: song.title, secondary: song.artist);
    }

    final double seconds = position.inMilliseconds / 1000.0;
    int activeIndex = -1;
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (seconds >= item.from && seconds <= item.to) {
        activeIndex = i;
        break;
      }
    }

    if (activeIndex != -1) {
      final current = items[activeIndex].content.trim();
      final next = activeIndex + 1 < items.length
          ? items[activeIndex + 1].content.trim()
          : '';
      return (
        primary: current.isNotEmpty ? current : song.title,
        secondary: next,
      );
    }

    // Between subtitle lines: show the upcoming cue if within 2 seconds, else song metadata.
    for (int i = 0; i < items.length; i++) {
      if (items[i].from > seconds) {
        if (items[i].from - seconds <= 2.5) {
          return (primary: '♪ ${items[i].content.trim()}', secondary: '');
        }
        break;
      }
    }

    return (primary: song.title, secondary: song.artist);
  }
}

/// Manages the native lightweight transparent Desktop Lyrics floating overlay
/// window and continuously syncs subtitles from [PlayerProvider] even when the
/// main window is minimized to the system tray.
class DesktopLyricsService {
  static final DesktopLyricsService _instance =
      DesktopLyricsService._internal();
  factory DesktopLyricsService() => _instance;
  DesktopLyricsService._internal();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia.music/desktop_lyrics',
  );

  final SubtitleApi _subtitleApi = SubtitleApi();
  final Map<String, List<SubtitleItem>> _subtitleCache = {};
  static const int _maxCacheEntries = 10;

  bool _isInitialized = false;
  PlayerProvider? _playerProvider;
  SettingsProvider? _settingsProvider;
  StreamSubscription<Duration>? _positionSub;

  String? _loadedSongKey;
  List<SubtitleItem> _currentItems = const [];
  String _lastPrimary = '';
  String _lastSecondary = '';
  bool _lastIsPlaying = false;
  DateTime _lastPushTime = DateTime.fromMillisecondsSinceEpoch(0);

  void attach({
    required PlayerProvider playerProvider,
    required SettingsProvider settingsProvider,
  }) {
    if (!PlatformUtils.isDesktop) return;
    if (!_isInitialized) {
      _channel.setMethodCallHandler(_handleMethodCall);
      _isInitialized = true;
    }

    if (!identical(_playerProvider, playerProvider)) {
      _playerProvider?.removeListener(_onStateChanged);
      _positionSub?.cancel();
      _playerProvider = playerProvider;
      _playerProvider!.addListener(_onStateChanged);
      _positionSub = _playerProvider!.player.positionStream.listen((pos) {
        _syncLyricForPosition(pos);
      });
    }

    if (!identical(_settingsProvider, settingsProvider)) {
      _settingsProvider?.removeListener(_onSettingsChanged);
      _settingsProvider = settingsProvider;
      _settingsProvider!.addListener(_onSettingsChanged);
    }

    _applySettings();
    _onStateChanged();
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    final player = _playerProvider;
    final settings = _settingsProvider;
    switch (call.method) {
      case 'onPlayPause':
        player?.togglePlayPause();
        break;
      case 'onNext':
        player?.playNext();
        break;
      case 'onPrevious':
        player?.playPrevious();
        break;
      case 'onToggleLock':
        if (settings != null) {
          settings.setDesktopLyricsLocked(!settings.desktopLyricsLocked);
        }
        break;
      case 'onClose':
        if (settings != null) {
          settings.setDesktopLyricsEnabled(false);
        }
        break;
      case 'onFontSizeDelta':
        if (settings != null && call.arguments is num) {
          final delta = (call.arguments as num).toDouble();
          settings.setDesktopLyricsFontSize(
            settings.desktopLyricsFontSize + delta,
          );
        }
        break;
    }
    return null;
  }

  void _onSettingsChanged() {
    _applySettings();
    _onStateChanged();
  }

  Future<void> _applySettings() async {
    final settings = _settingsProvider;
    if (settings == null || !PlatformUtils.isDesktop) return;
    try {
      if (settings.desktopLyricsEnabled) {
        await _channel.invokeMethod('show');
      } else {
        await _channel.invokeMethod('hide');
      }
      await _channel.invokeMethod('setLocked', {
        'locked': settings.desktopLyricsLocked,
      });
      await _channel.invokeMethod('updateStyle', {
        'fontSize': settings.desktopLyricsFontSize,
        'color': settings.desktopLyricsColorValue,
        'opacity': settings.desktopLyricsOpacity,
      });
    } catch (e) {
      Log.d(_tag, 'Desktop lyrics channel call skipped: $e');
    }
  }

  void _onStateChanged() {
    final player = _playerProvider;
    final settings = _settingsProvider;
    if (player == null || settings == null) return;
    if (!settings.desktopLyricsEnabled) return;

    final song = player.currentSong;
    if (song == null) {
      _loadedSongKey = null;
      _currentItems = const [];
      _pushLyric('Utopia Music', '', player.isPlaying);
      return;
    }

    final key = '${song.bvid}_${song.cid}';
    if (_loadedSongKey != key) {
      _loadedSongKey = key;
      _currentItems = const [];
      _pushLyric(song.title, song.artist, player.isPlaying);
      if (!player.isLiveMode) {
        _loadSubtitles(song, key);
      }
    } else {
      _syncLyricForPosition(player.player.position, force: true);
    }
  }

  Future<void> _loadSubtitles(Song song, String key) async {
    final cached = _subtitleCache[key];
    if (cached != null) {
      if (_loadedSongKey == key) {
        _currentItems = cached;
        _syncLyricForPosition(
          _playerProvider?.player.position ?? Duration.zero,
          force: true,
        );
      }
      return;
    }

    try {
      final result = await _subtitleApi.getSubtitleResult(song.bvid, song.cid);
      final items = result.currentItems ?? const <SubtitleItem>[];
      if (_subtitleCache.length >= _maxCacheEntries) {
        _subtitleCache.remove(_subtitleCache.keys.first);
      }
      _subtitleCache[key] = items;
      if (_loadedSongKey == key) {
        _currentItems = items;
        _syncLyricForPosition(
          _playerProvider?.player.position ?? Duration.zero,
          force: true,
        );
      }
    } catch (e) {
      Log.w(_tag, 'Failed to fetch subtitles for desktop lyrics: $e');
    }
  }

  void _syncLyricForPosition(Duration position, {bool force = false}) {
    final settings = _settingsProvider;
    final player = _playerProvider;
    if (settings == null || player == null || !settings.desktopLyricsEnabled) {
      return;
    }

    final now = DateTime.now();
    if (!force && now.difference(_lastPushTime).inMilliseconds < 90) {
      return;
    }

    final matched = DesktopLyricsMatcher.matchLines(
      items: _currentItems,
      position: position,
      song: player.currentSong,
      isLiveMode: player.isLiveMode,
    );

    if (force ||
        matched.primary != _lastPrimary ||
        matched.secondary != _lastSecondary ||
        player.isPlaying != _lastIsPlaying) {
      _lastPushTime = now;
      _pushLyric(matched.primary, matched.secondary, player.isPlaying);
    }
  }

  Future<void> _pushLyric(
    String primary,
    String secondary,
    bool isPlaying,
  ) async {
    _lastPrimary = primary;
    _lastSecondary = secondary;
    _lastIsPlaying = isPlaying;
    try {
      await _channel.invokeMethod('updateLyric', {
        'primary': primary,
        'secondary': secondary,
        'isPlaying': isPlaying,
      });
    } catch (_) {}
  }

  void dispose() {
    _positionSub?.cancel();
    _playerProvider?.removeListener(_onStateChanged);
    _settingsProvider?.removeListener(_onSettingsChanged);
  }
}
