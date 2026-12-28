import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/main.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/services/audio/bili_audio_source.dart';
import 'package:utopia_music/services/audio/ios_now_playing_service.dart';
import 'package:utopia_music/services/desktop/desktop_media_controls_service.dart';
import 'package:utopia_music/services/download_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/generated/l10n.dart';

const String _tag = "AUDIO_PLAYER_SERVICE";

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  static const String _defaultAudioQualityKey = 'default_audio_quality';
  final StreamController<int> _actualQualityController =
      StreamController<int>.broadcast();

  Stream<int> get actualQualityStream => _actualQualityController.stream;

  int _preferredQuality = 30280;

  factory AudioPlayerService() => _instance;
  final DownloadManager _downloadManager = DownloadManager();
  final AudioPlayer _player = AudioPlayer(
    useProxyForRequestHeaders: kIsWeb,
  );

  final IosNowPlayingService _iosNowPlayingService = IosNowPlayingService();
  final DesktopMediaControlsService _desktopMediaControlsService =
      DesktopMediaControlsService();
  StreamSubscription? _positionSubscription;

  List<Song> _globalQueue = [];
  int _currentIndex = 0;
  bool _autoSkipInvalid = true;
  bool _isHandlingError = false;
  bool _isUpdatingQueue = false;
  bool _shouldLoopQueue = false;
  bool _isLiveMode = false;
  bool _isIosQueueDirty = false;
  int? _iosDirtyPlayerIndex;
  int _queueSessionToken = 0;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool get _isIOS => !kIsWeb && Platform.isIOS;

  final StreamController<int> _indexController =
      StreamController<int>.broadcast();

  Stream<int> get currentIndexStream => _indexController.stream;

  final StreamController<Map<String, dynamic>> _playbackErrorController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get playbackErrorStream =>
      _playbackErrorController.stream;

  List<Song> get queue => List.unmodifiable(_globalQueue);

  AudioPlayerService._internal() {
    _init();

    _player.currentIndexStream.listen((index) {
      if (_isLiveMode) return;
      if (!_isDesktop && index != null && !_isUpdatingQueue) {
        if (_isIOS && _isIosQueueDirty) {
          if (_iosDirtyPlayerIndex != null && index != _iosDirtyPlayerIndex) {
            _syncIosDirtyQueueOnTrackChange(forward: true);
          }
          return;
        }
        final bool indexChanged = _currentIndex != index;
        _currentIndex = index;
        _indexController.add(index);

        if (_isIOS && indexChanged && index >= 0 && index < _globalQueue.length) {
          _updateIosNowPlaying(_globalQueue[index], currentIndex: index);
        }
      }
    });

    _player.playerStateStream.listen((state) {
      if (!_isLiveMode &&
          _isDesktop &&
          state.processingState == ProcessingState.completed) {
        _handleDesktopAutoNext();
      } else if (!_isLiveMode &&
          _isIOS &&
          _isIosQueueDirty &&
          state.processingState == ProcessingState.completed) {
        _syncIosDirtyQueueOnTrackChange(forward: true);
      }

      if (_isIOS) {
        _iosNowPlayingService.updatePlaybackState(state.playing);
      } else if (_isDesktop) {
        _desktopMediaControlsService.updatePlaybackState(state.playing);
      }
    });

    _player.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stackTrace) {
        if (_isLiveMode) return;
        Log.e(_tag, "Player codec error", e);
        _handleInvalidResourceAndPlayNext();
      },
    );

    if (_isIOS) {
      _positionSubscription = _player.positionStream.listen((position) {
        _iosNowPlayingService.updatePosition(position);
      });
    } else if (_isDesktop) {
      _positionSubscription = _player.positionStream.listen((position) {
        _desktopMediaControlsService.updatePosition(position);
      });
    }
  }

  void _handleDesktopAutoNext() {
    if (_player.loopMode == LoopMode.one) {
      _player.seek(Duration.zero);
      _player.play();
    } else {
      if (_currentIndex < _globalQueue.length - 1) {
        playNext();
      } else if (_shouldLoopQueue) {
        playWithQueue(_globalQueue, 0);
      }
    }
  }

  void setAutoSkipInvalid(bool enable) {
    _autoSkipInvalid = enable;
  }

  void setShouldLoopQueue(bool shouldLoop) {
    _shouldLoopQueue = shouldLoop;
  }

  /// Marks whether the shared [AudioPlayer] is actively driven by live streaming
  /// so VOD auto-next and invalid-resource skipping stay isolated from live mode.
  void setLiveMode(bool active) {
    if (active) {
      _queueSessionToken++;
    }
    _isLiveMode = active;
  }

  void notifyPlaybackError(String bvid, int cid) {
    if (_isLiveMode) return;
    Log.w(_tag, "notifyPlaybackError, bvid: $bvid, cid: $cid");
    _playbackErrorController.add({'bvid': bvid, 'cid': cid});
    Future.microtask(() => _handleInvalidResourceAndPlayNext());
  }

  Future<void> _handleInvalidResourceAndPlayNext() async {
    Log.v(_tag, "handleInvalidResourceAndPlayNext");
    if (_isLiveMode || _isHandlingError) return;

    final prefs = await SharedPreferences.getInstance();
    _autoSkipInvalid = prefs.getBool(PlayerProvider.autoSkipInvalidKey) ?? true;

    if (!_autoSkipInvalid) {
      await stop();
      final context = navigatorKey.currentContext;
      if (context != null) {
        Future.delayed(Duration.zero, () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(S.of(context).dialog_source_invalid),
              content: Text(S.of(context).dialog_source_invalid_description),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(S.of(context).common_cancel),
                ),
                TextButton(
                  onPressed: () async {
                    await prefs.setBool(
                      PlayerProvider.autoSkipInvalidKey,
                      true,
                    );
                    _autoSkipInvalid = true;
                    try {
                      Provider.of<PlayerProvider>(
                        context,
                        listen: false,
                      ).setAutoSkipInvalid(true);
                    } catch (e) {
                      Log.e(_tag, "Failed to sync provider state", e);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(S.of(context).common_confirm),
                ),
              ],
            ),
          );
        });
      }
      return;
    }

    _isHandlingError = true;
    try {
      Log.i(_tag, "Waiting for PlayerProvider solve unavailable source");
    } catch (e) {
      Log.e(_tag, "Error during auto-skip", e);
    } finally {
      await Future.delayed(const Duration(milliseconds: 1000));
      _isHandlingError = false;
      playNext();
    }
  }

  Future<void> _init() async {
    await _loadSettings();
    await _downloadManager.init();

    if (_isIOS) {
      await _iosNowPlayingService.init();
      _iosNowPlayingService.bindToPlayer(
        _player,
        onPlayCallback: () => resume(),
        onPauseCallback: () => pause(),
        onNextCallback: () => playNext(),
        onPreviousCallback: () => playPrevious(),
        onSeekCallback: (position) => _player.seek(position),
      );
    } else if (_isDesktop) {
      await _desktopMediaControlsService.init();
      _desktopMediaControlsService.bindToPlayer(
        _player,
        onPlayCallback: () => resume(),
        onPauseCallback: () => pause(),
        onNextCallback: () => playNext(),
        onPreviousCallback: () => playPrevious(),
        onSeekCallback: (position) => _player.seek(position),
      );
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _preferredQuality = prefs.getInt(_defaultAudioQualityKey) ?? 30280;
  }

  Future<int> getMaxCacheSize() async =>
      await _downloadManager.getMaxCacheSize();

  Future<void> setMaxCacheSize(int sizeMb) async =>
      await _downloadManager.setMaxCacheSize(sizeMb);

  void setPreferredQuality(int quality) => _preferredQuality = quality;

  AudioPlayer get player => _player;

  /// Position stream coalesced to whole-second changes to avoid rebuilding
  /// progress sliders and surrounding UI at 10Hz.
  Stream<Duration> get coarsePositionStream =>
      _player.positionStream.distinct((prev, next) => prev.inSeconds == next.inSeconds);

  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _globalQueue.length)
      ? _globalQueue[_currentIndex]
      : null;

  AudioSource _createAudioSource(Song song) {
    return BiliAudioSource(
      bvid: song.bvid,
      initCid: song.cid,
      title: song.title,
      artist: song.artist,
      coverUrl: song.coverUrl,
      quality: _preferredQuality,
      onFatalError: (bvid, cid, msg) {
        Future.microtask(() => notifyPlaybackError(bvid, cid));
      },
    );
  }

  Future<void> playSong(Song song) async {
    await playWithQueue([song], 0);
  }

  Future<void> _syncIosDirtyQueueOnTrackChange({required bool forward}) async {
    if (!_isIOS || !_isIosQueueDirty) return;
    _isIosQueueDirty = false;
    _iosDirtyPlayerIndex = null;
    if (_globalQueue.isEmpty) return;

    int targetIndex;
    if (forward) {
      if (_currentIndex < _globalQueue.length - 1) {
        targetIndex = _currentIndex + 1;
      } else if (_shouldLoopQueue || _player.loopMode == LoopMode.all) {
        targetIndex = 0;
      } else {
        await _player.pause();
        return;
      }
    } else {
      if (_currentIndex > 0) {
        targetIndex = _currentIndex - 1;
      } else if (_shouldLoopQueue || _player.loopMode == LoopMode.all) {
        targetIndex = _globalQueue.length - 1;
      } else {
        targetIndex = 0;
      }
    }
    await playWithQueue(_globalQueue, targetIndex, autoPlay: true);
  }

  Future<void> playWithQueue(
    List<Song> queue,
    int index, {
    bool autoPlay = true,
    Duration? initialPosition,
  }) async {
    final sessionToken = ++_queueSessionToken;
    _isLiveMode = false;
    _isIosQueueDirty = false;
    _iosDirtyPlayerIndex = null;
    try {
      _globalQueue = queue;
      _currentIndex = index;
      _indexController.add(index);

      if (_isDesktop) {
        await _playSingleDesktop(
          index,
          autoPlay: autoPlay,
          initialPosition: initialPosition,
          sessionToken: sessionToken,
        );
      } else {
        await _playListMobile(
          queue,
          index,
          autoPlay: autoPlay,
          initialPosition: initialPosition,
          sessionToken: sessionToken,
        );
      }

      if (_isIOS && index < queue.length) {
        _updateIosNowPlaying(queue[index]);
      }
    } catch (e) {
      Log.e(_tag, "Error setting audio source", e);
    }
  }

  Future<void> _updateIosNowPlaying(Song song, {int? currentIndex}) async {
    if (!_isIOS) return;

    await Future.delayed(const Duration(milliseconds: 100));

    final duration = _player.duration ?? Duration.zero;
    final position = _player.position;
    final isPlaying = _player.playing;

    await _iosNowPlayingService.updateNowPlaying(
      song: song,
      duration: duration,
      position: position,
      isPlaying: isPlaying,
    );

    final index = currentIndex ?? _currentIndex;
    await _iosNowPlayingService.updateCommandState(
      hasNext:
          index < _globalQueue.length - 1 || _player.loopMode == LoopMode.all,
      hasPrevious: index > 0 || _player.loopMode == LoopMode.all,
    );
  }

  Future<void> _playListMobile(
    List<Song> queue,
    int index, {
    bool autoPlay = true,
    Duration? initialPosition,
    int? sessionToken,
  }) async {
    Log.v(_tag, "playListMobile");
    final token = sessionToken ?? _queueSessionToken;
    final List<AudioSource> sources = queue
        .map((s) => _createAudioSource(s))
        .toList();

    try {
      await _player.setAudioSources(
        sources,
        initialIndex: index,
        initialPosition: initialPosition,
      );
      if (token != _queueSessionToken || _isLiveMode) return;
      if (autoPlay) {
        await _player.play();
      }
    } catch (e) {
      if (e is PlayerInterruptedException ||
          token != _queueSessionToken ||
          _isLiveMode) {
        return;
      }
      Log.e(_tag, "Set Audio Source Error on mobile", e);
      if (e.toString().contains("403") || e.toString().contains("404")) {
        _playbackErrorController.add({
          'bvid': queue[index].bvid,
          'cid': queue[index].cid,
          'error': 'resource_error',
        });
      }
      await _handleInvalidResourceAndPlayNext();
    }
  }

  Future<void> _playSingleDesktop(
    int index, {
    bool autoPlay = true,
    Duration? initialPosition,
    int? sessionToken,
  }) async {
    if (index < 0 || index >= _globalQueue.length) return;
    final token = sessionToken ?? _queueSessionToken;
    final song = _globalQueue[index];
    final source = _createAudioSource(song);
    try {
      await _player.setAudioSource(source, initialPosition: initialPosition);
      if (token != _queueSessionToken || _isLiveMode) return;
      if (autoPlay) await _player.play();
      _updateDesktopMediaControls(song, currentIndex: index);
    } catch (e) {
      if (e is PlayerInterruptedException ||
          token != _queueSessionToken ||
          _isLiveMode) {
        return;
      }
      Log.e(_tag, "Set Audio Source Error on desktop", e);
      await _handleInvalidResourceAndPlayNext();
    }
  }

  Future<void> updateQueueKeepPlaying(List<Song> newQueue, int newIndex) async {
    if (newQueue.isEmpty) {
      _globalQueue = [];
      await stop();
      return;
    }

    if (_isDesktop) {
      _globalQueue = newQueue;
      _currentIndex = newIndex;
      _indexController.add(newIndex);
      await _desktopMediaControlsService.updateCommandState(
        hasNext:
            newIndex < _globalQueue.length - 1 ||
            _shouldLoopQueue ||
            _player.loopMode == LoopMode.all,
        hasPrevious:
            newIndex > 0 ||
            _shouldLoopQueue ||
            _player.loopMode == LoopMode.all,
      );
      return;
    }

    if (_isIOS) {
      final currentSongSnapshot = currentSong;
      final targetSong = newQueue[newIndex];
      final bool isSameSong =
          currentSongSnapshot != null &&
          targetSong.bvid == currentSongSnapshot.bvid &&
          (targetSong.cid == currentSongSnapshot.cid ||
              targetSong.cid == 0 ||
              currentSongSnapshot.cid == 0);
      final bool isPlayerActive =
          _player.currentIndex != null &&
          _player.processingState != ProcessingState.idle &&
          _player.processingState != ProcessingState.completed;

      if (isSameSong && isPlayerActive) {
        // Defer native queue rebuild on iOS so toggling shuffle/order does not
        // tear down and restart the active audio stream.
        _globalQueue = List<Song>.from(newQueue);
        _currentIndex = newIndex;
        _isIosQueueDirty = true;
        _iosDirtyPlayerIndex = _player.currentIndex;
        _indexController.add(newIndex);
        await _iosNowPlayingService.updateCommandState(
          hasNext:
              newIndex < _globalQueue.length - 1 ||
              _shouldLoopQueue ||
              _player.loopMode == LoopMode.all,
          hasPrevious:
              newIndex > 0 ||
              _shouldLoopQueue ||
              _player.loopMode == LoopMode.all,
        );
        return;
      }

      await playWithQueue(
        newQueue,
        newIndex,
        autoPlay: _player.playing,
        initialPosition: _player.position,
      );
      return;
    }

    // For Android (non-iOS mobile), use in-place modification for seamless transition
    try {
      final currentSongSnapshot = currentSong;
      if (currentSongSnapshot == null || _player.currentIndex == null) {
        await playWithQueue(
          newQueue,
          newIndex,
          autoPlay: _player.playing,
          initialPosition: _player.position,
        );
        return;
      }

      final targetSong = newQueue[newIndex];
      bool isSameSong = targetSong.bvid == currentSongSnapshot.bvid;
      if (isSameSong) {
        if (targetSong.cid != 0 && currentSongSnapshot.cid != 0) {
          isSameSong = targetSong.cid == currentSongSnapshot.cid;
        }
      }

      if (!isSameSong) {
        await playWithQueue(
          newQueue,
          newIndex,
          autoPlay: _player.playing,
          initialPosition: _player.position,
        );
        return;
      }

      final sourcesPreceding = newQueue
          .sublist(0, newIndex)
          .map((song) => _createAudioSource(song))
          .toList();
      final sourcesFollowing = newQueue
          .sublist(newIndex + 1)
          .map((song) => _createAudioSource(song))
          .toList();

      final int currentPlayerIndex = _player.currentIndex!;
      final int currentQueueLength = _player.audioSources.length;

      if (currentPlayerIndex < currentQueueLength - 1) {
        await _player.removeAudioSourceRange(
          currentPlayerIndex + 1,
          currentQueueLength,
        );
      }

      if (currentPlayerIndex > 0) {
        await _player.removeAudioSourceRange(0, currentPlayerIndex);
      }

      if (sourcesFollowing.isNotEmpty) {
        await _player.insertAudioSources(1, sourcesFollowing);
      }

      if (sourcesPreceding.isNotEmpty) {
        await _player.insertAudioSources(0, sourcesPreceding);
      }

      _globalQueue = newQueue;
      _currentIndex = newIndex;
      _indexController.add(newIndex);
    } catch (e) {
      await playWithQueue(
        newQueue,
        newIndex,
        autoPlay: _player.playing,
        initialPosition: _player.position,
      );
    }
  }

  Future<void> pause() async {
    Log.d(_tag, "pause");
    await _player.pause();
  }

  Future<void> resume() async {
    Log.d(_tag, "resume");
    await _player.play();
  }

  Future<void> stop() async {
    Log.d(_tag, "stop");
    await _player.stop();

    if (_isIOS) {
      await _iosNowPlayingService.clearNowPlaying();
    } else if (_isDesktop) {
      await _desktopMediaControlsService.clearNowPlaying();
    }
  }

  Future<void> playNext() async {
    Log.d(_tag, "playNext");
    if (_isDesktop) {
      if (_currentIndex < _globalQueue.length - 1) {
        _currentIndex++;
        _indexController.add(_currentIndex);
        await _playSingleDesktop(_currentIndex);
      } else {
        if (_player.loopMode == LoopMode.all) {
          _currentIndex = 0;
          _indexController.add(0);
          await _playSingleDesktop(0);
        }
      }
    } else if (_isIOS && _isIosQueueDirty) {
      await _syncIosDirtyQueueOnTrackChange(forward: true);
    } else {
      if (_player.hasNext) {
        await _player.seekToNext();

        if (_isIOS && _currentIndex + 1 < _globalQueue.length) {
          _updateIosNowPlaying(_globalQueue[_currentIndex + 1]);
        }
      }
    }
  }

  Future<void> playPrevious() async {
    Log.v(_tag, "playPrevious");
    if (_isDesktop) {
      if (_currentIndex > 0) {
        _currentIndex--;
        _indexController.add(_currentIndex);
        await _playSingleDesktop(_currentIndex);
      }
    } else if (_isIOS && _isIosQueueDirty) {
      await _syncIosDirtyQueueOnTrackChange(forward: false);
    } else {
      if (_player.hasPrevious) {
        await _player.seekToPrevious();

        if (_isIOS && _currentIndex - 1 >= 0) {
          _updateIosNowPlaying(_globalQueue[_currentIndex - 1]);
        }
      }
    }
  }

  Future<void> togglePlayPause() async {
    Log.v(_tag, "togglePlayPause");
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<int> getUsedCacheSize() async =>
      await _downloadManager.getUsedCacheSize();

  Future<void> clearCache() async {
    Log.v(_tag, "clearCache");
    await stop();
    await _downloadManager.clearAllCache();
  }

  void notifyActualQuality(int quality) =>
      _actualQualityController.add(quality);

  Future<void> switchQuality(int newQuality) async {
    Log.v(_tag, "switchQuality, newQuality: $newQuality");
    if (_preferredQuality == newQuality) return;
    _preferredQuality = newQuality;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultAudioQualityKey, newQuality);

    if (_globalQueue.isEmpty) return;
    final currentPos = _player.position;
    final wasPlaying = _player.playing;
    final currentIndex = _currentIndex;

    try {
      if (_isDesktop) {
        await _player.stop();
        final song = _globalQueue[currentIndex];
        await _player.setAudioSource(
          _createAudioSource(song),
          initialPosition: currentPos,
        );
        if (wasPlaying) await _player.play();
      } else {
        await _playListMobile(
          _globalQueue,
          currentIndex,
          autoPlay: wasPlaying,
          initialPosition: currentPos,
        );
      }
    } catch (e) {
      Log.e(_tag, "Switch quality failed", e);
    }
  }

  Future<void> resetState() async {
    Log.v(_tag, "resetState");
    await stop();
    _globalQueue = [];
    _currentIndex = 0;
    _isIosQueueDirty = false;
    _iosDirtyPlayerIndex = null;
    try {
      await _player.clearAudioSources();
    } catch (_) {}
    _isHandlingError = false;
    _indexController.add(0);
  }

  // Reload audio source to avoid stuck due to connection reset when resume
  Future<void> reloadAudioSource() async {
    if (_globalQueue.isEmpty || currentSong == null) return;
    if (_player.playing) return;

    Log.i(_tag, "Reloading AudioSource for iOS resume...");
    final currentPos = _player.position;
    final wasPlaying = _player.playing;

    try {
      await playWithQueue(
        _globalQueue,
        _currentIndex,
        autoPlay: wasPlaying,
        initialPosition: currentPos,
      );
    } catch (e) {
      Log.e(_tag, "Failed to reload audio source", e);
    }
  }

  Future<void> _updateDesktopMediaControls(
    Song song, {
    int? currentIndex,
  }) async {
    if (!_isDesktop) return;
    final duration = _player.duration ??
        (song.durationSeconds != null && song.durationSeconds! > 0
            ? Duration(seconds: song.durationSeconds!)
            : Duration.zero);
    final position = _player.position;
    final isPlaying = _player.playing;
    await _desktopMediaControlsService.updateNowPlaying(
      song: song,
      duration: duration,
      position: position,
      isPlaying: isPlaying,
      playbackRate: _player.speed,
    );
    final index = currentIndex ?? _currentIndex;
    await _desktopMediaControlsService.updateCommandState(
      hasNext:
          index < _globalQueue.length - 1 ||
          _shouldLoopQueue ||
          _player.loopMode == LoopMode.all,
      hasPrevious:
          index > 0 || _shouldLoopQueue || _player.loopMode == LoopMode.all,
    );
  }

  void dispose() {
    Log.v(_tag, "dispose");
    _positionSubscription?.cancel();
    _iosNowPlayingService.dispose();
    _desktopMediaControlsService.dispose();
    _player.dispose();
    _indexController.close();
    _playbackErrorController.close();
    _actualQualityController.close();
  }
}
