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
/// and normalized line progress for a given playback position.
class DesktopLyricsMatcher {
  const DesktopLyricsMatcher._();

  static ({String primary, String secondary, double progress}) matchLines({
    required List<SubtitleItem> items,
    required Duration position,
    required Song? song,
    bool isLiveMode = false,
  }) {
    if (song == null) {
      return (primary: 'Utopia Music', secondary: '', progress: 0.0);
    }
    if (isLiveMode || items.isEmpty) {
      return (primary: song.title, secondary: song.artist, progress: 0.0);
    }

    final double seconds = position.inMilliseconds / 1000.0;

    if (seconds < items.first.from) {
      if (items.first.from - seconds <= 3.0) {
        final first = SubtitleItem.cleanLyricText(items.first.content);
        final second = items.length > 1
            ? SubtitleItem.cleanLyricText(items[1].content)
            : '';
        return (
          primary: first.isNotEmpty ? first : song.title,
          secondary: second,
          progress: 0.0,
        );
      }
      return (primary: song.title, secondary: song.artist, progress: 0.0);
    }

    int lastStartedIndex = -1;
    for (int i = 0; i < items.length; i++) {
      if (items[i].from <= seconds) {
        lastStartedIndex = i;
      } else {
        break;
      }
    }

    if (lastStartedIndex != -1) {
      final cur = items[lastStartedIndex];
      final curText = SubtitleItem.cleanLyricText(cur.content);
      final nextItem = lastStartedIndex + 1 < items.length
          ? items[lastStartedIndex + 1]
          : null;
      final nextText = nextItem != null
          ? SubtitleItem.cleanLyricText(nextItem.content)
          : '';

      if (seconds <= cur.to) {
        final double span = cur.to - cur.from;
        final double progress = span > 0.05
            ? ((seconds - cur.from) / span).clamp(0.0, 1.0)
            : 0.0;
        return (
          primary: curText.isNotEmpty ? curText : song.title,
          secondary: nextText,
          progress: progress,
        );
      }

      if (nextItem != null) {
        final double gapToNext = nextItem.from - seconds;
        final double sinceEnd = seconds - cur.to;
        if (gapToNext <= 2.5) {
          final afterNextText = lastStartedIndex + 2 < items.length
              ? SubtitleItem.cleanLyricText(items[lastStartedIndex + 2].content)
              : '';
          return (
            primary: nextText.isNotEmpty ? nextText : song.title,
            secondary: afterNextText,
            progress: 0.0,
          );
        }
        if (sinceEnd <= 6.0) {
          return (
            primary: curText.isNotEmpty ? curText : song.title,
            secondary: nextText,
            progress: 1.0,
          );
        }
      } else if (seconds - cur.to <= 4.0) {
        return (
          primary: curText.isNotEmpty ? curText : song.title,
          secondary: '',
          progress: 1.0,
        );
      }
    }

    return (primary: song.title, secondary: song.artist, progress: 0.0);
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
  Timer? _retryTimer;

  int _loadGeneration = 0;
  String? _loadedSongKey;
  List<SubtitleItem> _currentItems = const [];
  String _lastPrimary = '';
  String _lastSecondary = '';
  double _lastProgress = 0.0;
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
      _cancelPositionSub();
      _playerProvider = playerProvider;
      _playerProvider!.addListener(_onStateChanged);
    }

    if (!identical(_settingsProvider, settingsProvider)) {
      _settingsProvider?.removeListener(_onSettingsChanged);
      _settingsProvider = settingsProvider;
      _settingsProvider!.addListener(_onSettingsChanged);
    }

    _syncPositionSubscription();
    unawaited(_applySettings().then((_) => _onStateChanged()));
  }

  void _syncPositionSubscription() {
    final player = _playerProvider;
    final enabled = _settingsProvider?.desktopLyricsEnabled ?? false;
    if (!enabled || player == null) {
      _cancelPositionSub();
      return;
    }
    _positionSub ??= player.player.positionStream.listen((pos) {
      _syncLyricForPosition(pos);
    });
  }

  void _cancelPositionSub() {
    _positionSub?.cancel();
    _positionSub = null;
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

  Future<void> _onSettingsChanged() async {
    _syncPositionSubscription();
    await _applySettings();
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

  /// Accepts externally loaded or user-switched subtitle items from `LyricsPage`
  /// so the floating desktop overlay immediately mirrors the active track.
  void syncExternalSubtitles(
    String bvid,
    int cid,
    List<SubtitleItem> items,
  ) {
    if (!PlatformUtils.isDesktop) return;
    final sanitized = items
        .map((item) {
          final cleaned = SubtitleItem.cleanLyricText(item.content);
          if (cleaned.isEmpty) return null;
          return SubtitleItem(
            from: item.from,
            to: item.to,
            content: cleaned,
          );
        })
        .whereType<SubtitleItem>()
        .toList();

    final key = '${bvid}_$cid';
    final zeroKey = '${bvid}_0';
    if (sanitized.isNotEmpty) {
      if (_subtitleCache.length >= _maxCacheEntries) {
        _subtitleCache.remove(_subtitleCache.keys.first);
      }
      _subtitleCache[key] = sanitized;
    }

    final activeSong = _playerProvider?.currentSong;
    if (activeSong != null &&
        activeSong.bvid == bvid &&
        (activeSong.cid == cid || activeSong.cid == 0 || cid == 0)) {
      _retryTimer?.cancel();
      _loadedSongKey = '${activeSong.bvid}_${activeSong.cid}';
      _currentItems = sanitized;
      if (sanitized.isNotEmpty && _loadedSongKey == zeroKey) {
        _subtitleCache[zeroKey] = sanitized;
      }
      if (_settingsProvider?.desktopLyricsEnabled ?? false) {
        _syncLyricForPosition(
          _playerProvider?.player.position ?? Duration.zero,
          force: true,
        );
      }
    }
  }

  void _onStateChanged() {
    final player = _playerProvider;
    final settings = _settingsProvider;
    if (player == null || settings == null) return;
    if (!settings.desktopLyricsEnabled) return;

    final song = player.currentSong;
    if (song == null) {
      _loadGeneration++;
      _retryTimer?.cancel();
      _loadedSongKey = null;
      _currentItems = const [];
      _pushLyric('Utopia Music', '', 0.0, player.isPlaying);
      return;
    }

    final key = '${song.bvid}_${song.cid}';
    if (_loadedSongKey != key) {
      _loadedSongKey = key;
      _retryTimer?.cancel();
      _currentItems = const [];
      _pushLyric(song.title, song.artist, 0.0, player.isPlaying);
      if (!player.isLiveMode) {
        _loadSubtitles(song, key);
      }
    } else {
      _syncLyricForPosition(player.player.position, force: true);
    }
  }

  Future<void> _loadSubtitles(
    Song song,
    String key, {
    int attempt = 0,
  }) async {
    final int gen = ++_loadGeneration;
    final cached = _subtitleCache[key];
    if (cached != null && cached.isNotEmpty) {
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
      if (gen != _loadGeneration || _loadedSongKey != key) return;

      final items = result.currentItems ?? const <SubtitleItem>[];
      if (items.isNotEmpty) {
        if (_subtitleCache.length >= _maxCacheEntries) {
          _subtitleCache.remove(_subtitleCache.keys.first);
        }
        _subtitleCache[key] = items;
        _currentItems = items;
        _syncLyricForPosition(
          _playerProvider?.player.position ?? Duration.zero,
          force: true,
        );
      } else if (!result.requiresLogin &&
          attempt == 0 &&
          (_settingsProvider?.desktopLyricsEnabled ?? false)) {
        // Retry once to recover from startup WBI/cookie warmup races.
        _retryTimer?.cancel();
        _retryTimer = Timer(const Duration(milliseconds: 2500), () {
          if (gen == _loadGeneration &&
              _loadedSongKey == key &&
              (_settingsProvider?.desktopLyricsEnabled ?? false)) {
            unawaited(_loadSubtitles(song, key, attempt: 1));
          }
        });
      }
    } catch (e) {
      Log.w(_tag, 'Failed to fetch subtitles for desktop lyrics: $e');
      if (attempt == 0 &&
          gen == _loadGeneration &&
          _loadedSongKey == key &&
          (_settingsProvider?.desktopLyricsEnabled ?? false)) {
        _retryTimer?.cancel();
        _retryTimer = Timer(const Duration(milliseconds: 2500), () {
          if (gen == _loadGeneration &&
              _loadedSongKey == key &&
              (_settingsProvider?.desktopLyricsEnabled ?? false)) {
            unawaited(_loadSubtitles(song, key, attempt: 1));
          }
        });
      }
    }
  }

  void _syncLyricForPosition(Duration position, {bool force = false}) {
    final settings = _settingsProvider;
    final player = _playerProvider;
    if (settings == null || player == null || !settings.desktopLyricsEnabled) {
      return;
    }

    final song = player.currentSong;
    final expectedKey = song == null ? null : '${song.bvid}_${song.cid}';
    if (expectedKey != _loadedSongKey) {
      _onStateChanged();
      return;
    }

    final now = DateTime.now();
    if (!force && now.difference(_lastPushTime).inMilliseconds < 90) {
      return;
    }

    final matched = DesktopLyricsMatcher.matchLines(
      items: _currentItems,
      position: position,
      song: song,
      isLiveMode: player.isLiveMode,
    );

    final bool textChanged =
        matched.primary != _lastPrimary ||
        matched.secondary != _lastSecondary ||
        player.isPlaying != _lastIsPlaying;
    final bool progressChanged =
        matched.primary.runes.length > 20 &&
        (matched.progress - _lastProgress).abs() >= 0.025;

    if (force || textChanged || progressChanged) {
      _lastPushTime = now;
      _pushLyric(
        matched.primary,
        matched.secondary,
        matched.progress,
        player.isPlaying,
      );
    }
  }

  Future<void> _pushLyric(
    String primary,
    String secondary,
    double progress,
    bool isPlaying,
  ) async {
    _lastPrimary = primary;
    _lastSecondary = secondary;
    _lastProgress = progress;
    _lastIsPlaying = isPlaying;
    try {
      await _channel.invokeMethod('updateLyric', {
        'primary': primary,
        'secondary': secondary,
        'progress': progress,
        'isPlaying': isPlaying,
      });
    } catch (_) {}
  }

  void dispose() {
    _retryTimer?.cancel();
    _cancelPositionSub();
    _playerProvider?.removeListener(_onStateChanged);
    _settingsProvider?.removeListener(_onSettingsChanged);
  }
}
