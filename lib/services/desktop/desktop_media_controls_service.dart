import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';

const String _tag = 'DESKTOP_MEDIA_CONTROLS';

/// Bridges playback metadata and transport controls to OS-level media hubs:
/// Windows SMTC, macOS MPNowPlayingInfoCenter/MPRemoteCommandCenter, and Linux MPRIS2.
class DesktopMediaControlsService {
  static final DesktopMediaControlsService _instance =
      DesktopMediaControlsService._internal();
  factory DesktopMediaControlsService() => _instance;
  DesktopMediaControlsService._internal();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia.music/desktop_media',
  );

  bool _isInitialized = false;
  Song? _currentSong;
  Duration _position = Duration.zero;
  double _playbackRate = 1.0;
  bool _isPlaying = false;
  DateTime _lastPositionPush = DateTime.fromMillisecondsSinceEpoch(0);

  Function()? onPlay;
  Function()? onPause;
  Function()? onPlayPause;
  Function()? onNext;
  Function()? onPrevious;
  Function(Duration)? onSeek;

  Future<void> init() async {
    if (!PlatformUtils.isDesktop || _isInitialized) return;
    _channel.setMethodCallHandler(_handleMethodCall);
    _isInitialized = true;
    try {
      await _channel.invokeMethod('initialize');
      Log.i(_tag, 'Desktop media controls initialized');
    } catch (e) {
      Log.d(_tag, 'Desktop media controls unavailable: $e');
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onPlay':
        onPlay?.call();
        break;
      case 'onPause':
        onPause?.call();
        break;
      case 'onPlayPause':
        onPlayPause?.call();
        break;
      case 'onNext':
        onNext?.call();
        break;
      case 'onPrevious':
        onPrevious?.call();
        break;
      case 'onSeek':
        final arg = call.arguments;
        if (arg is num) {
          onSeek?.call(Duration(milliseconds: (arg * 1000).round()));
        }
        break;
    }
    return null;
  }

  void bindToPlayer(
    AudioPlayer player, {
    required Function() onPlayCallback,
    required Function() onPauseCallback,
    required Function() onNextCallback,
    required Function() onPreviousCallback,
    required Function(Duration) onSeekCallback,
  }) {
    onPlay = onPlayCallback;
    onPause = onPauseCallback;
    onPlayPause = () {
      if (_isPlaying) {
        onPauseCallback();
      } else {
        onPlayCallback();
      }
    };
    onNext = onNextCallback;
    onPrevious = onPreviousCallback;
    onSeek = onSeekCallback;
  }

  Future<void> updateNowPlaying({
    required Song song,
    required Duration duration,
    required Duration position,
    required bool isPlaying,
    double playbackRate = 1.0,
  }) async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    _currentSong = song;
    _position = position;
    _isPlaying = isPlaying;
    _playbackRate = playbackRate;
    try {
      await _channel.invokeMethod('updateNowPlaying', {
        'title': song.title,
        'artist': song.artist,
        'albumArt': song.coverUrl,
        'duration': duration.inMilliseconds / 1000.0,
        'position': position.inMilliseconds / 1000.0,
        'playbackRate': isPlaying ? playbackRate : 0.0,
        'isPlaying': isPlaying,
      });
    } catch (_) {}
  }

  Future<void> updatePosition(Duration position) async {
    if (!PlatformUtils.isDesktop || !_isInitialized || _currentSong == null) {
      return;
    }
    _position = position;
    final now = DateTime.now();
    if (now.difference(_lastPositionPush).inMilliseconds < 800) {
      return;
    }
    _lastPositionPush = now;
    try {
      await _channel.invokeMethod('updatePosition', {
        'position': position.inMilliseconds / 1000.0,
        'playbackRate': _isPlaying ? _playbackRate : 0.0,
      });
    } catch (_) {}
  }

  Future<void> updatePlaybackState(bool isPlaying) async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    _isPlaying = isPlaying;
    try {
      await _channel.invokeMethod('updatePlaybackState', {
        'isPlaying': isPlaying,
        'playbackRate': isPlaying ? _playbackRate : 0.0,
        'position': _position.inMilliseconds / 1000.0,
      });
    } catch (_) {}
  }

  Future<void> updateCommandState({
    required bool hasNext,
    required bool hasPrevious,
  }) async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    try {
      await _channel.invokeMethod('updateCommandState', {
        'hasNext': hasNext,
        'hasPrevious': hasPrevious,
      });
    } catch (_) {}
  }

  Future<void> clearNowPlaying() async {
    if (!PlatformUtils.isDesktop || !_isInitialized) return;
    _currentSong = null;
    _position = Duration.zero;
    _isPlaying = false;
    try {
      await _channel.invokeMethod('clearNowPlaying');
    } catch (_) {}
  }

  void dispose() {
    onPlay = null;
    onPause = null;
    onPlayPause = null;
    onNext = null;
    onPrevious = null;
    onSeek = null;
  }
}
