import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/live/live_api.dart';
import 'package:utopia_music/main.dart';
import 'package:utopia_music/models/live_room.dart';
import 'package:utopia_music/models/play_mode.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/services/audio/audio_player_service.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/services/download_manager.dart';
import 'package:utopia_music/services/live/live_audio_service.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/services/audio/playback_validator_service.dart';
import 'package:utopia_music/services/danmaku/danmaku_service.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/providers/player/managers/history_manager.dart';
import 'package:utopia_music/providers/player/managers/recommendation_manager.dart';
import 'package:utopia_music/providers/player/managers/sleep_timer_manager.dart';

const String _tag = "PLAYER_PROVIDER";

class PlayerProvider extends ChangeNotifier {
  final AudioPlayerService _audioPlayerService = AudioPlayerService();
  final DatabaseService _databaseService = DatabaseService();
  final LiveApi _liveApi;
  final LiveAudioServiceProtocol _liveAudioService;
  late final HistoryManager _historyManager;
  late final RecommendationManager _recommendationManager;
  late final SleepTimerManager _sleepTimerManager;
  List<Song> _playlist = [];
  Song? _currentSong;
  LiveRoom? _currentLiveRoom;
  bool _isPlaying = false;
  bool _isBuffering = false;
  bool _isLiveLoading = false;
  bool _hasLiveError = false;
  int _currentPlayingQuality = 30280;
  bool _isPlayerExpanded = false;
  bool _showFullPlayer = false;
  bool _showFullPlayerLyrics = false;
  Timer? _expandTimer;
  StreamSubscription<PlayerState>? _liveStateSubscription;
  int _playbackSessionToken = 0;
  int _validationGeneration = 0;
  PlayMode _playMode = PlayMode.sequence;
  bool _saveProgress = true;
  bool _autoPlay = false;
  bool _autoSkipInvalid = true;
  bool _skipChargingInvalid = true;
  bool _skipRegionLockedInvalid = true;
  bool _skipDeletedInvalid = true;
  bool _isTogglingPlayMode = false;
  int? _expectedIndexAfterToggle;

  VoidCallback? _onPlaybackStartCallback;
  Song? get currentSong => _currentSong;

  LiveRoom? get currentLiveRoom => _currentLiveRoom;

  bool _disposed = false;

  bool get isLiveMode => _currentLiveRoom != null;

  bool get isLiveLoading => _isLiveLoading;

  bool get hasLiveError => _hasLiveError;

  List<Song> get playlist => _playlist;

  bool get isPlaying => _isPlaying;

  bool get isBuffering => _isBuffering || _isLiveLoading;

  bool get isPlayerExpanded => _isPlayerExpanded;

  bool get showFullPlayer => _showFullPlayer;

  bool get showFullPlayerLyrics => _showFullPlayerLyrics;

  PlayMode get playMode => _playMode;

  bool get saveProgress => _saveProgress;

  bool get autoPlay => _autoPlay;

  bool get autoSkipInvalid => _autoSkipInvalid;

  bool get skipChargingInvalid => _skipChargingInvalid;

  bool get skipRegionLockedInvalid => _skipRegionLockedInvalid;

  bool get skipDeletedInvalid => _skipDeletedInvalid;

  bool shouldSkipInvalidCategory(PlaybackInvalidCategory? category) {
    if (!_autoSkipInvalid) return false;
    switch (category) {
      case PlaybackInvalidCategory.charging:
        return _skipChargingInvalid;
      case PlaybackInvalidCategory.regionLocked:
        return _skipRegionLockedInvalid;
      case PlaybackInvalidCategory.deleted:
        return _skipDeletedInvalid;
      case PlaybackInvalidCategory.unknown:
      case null:
        return true;
    }
  }

  int get currentPlayingQuality => _currentPlayingQuality;

  AudioPlayer get player => _audioPlayerService.player;

  Stream<Duration> get coarsePositionStream =>
      _audioPlayerService.coarsePositionStream;

  bool get recommendationAutoPlay => _recommendationManager.isEnabled;

  bool get isRecommendationLoading => _recommendationManager.isLoading;

  bool get isTimerActive => _sleepTimerManager.isActive;

  DateTime? get stopTime => _sleepTimerManager.stopTime;

  bool get stopAfterCurrent => _sleepTimerManager.stopAfterCurrent;

  static const String _playModeKey = 'play_mode';
  static const String _saveProgressKey = 'save_progress';
  static const String _autoPlayKey = 'auto_play';
  static const String _autoSkipInvalidKey = 'auto_skip_invalid';
  static const String _skipChargingInvalidKey = 'skip_charging_invalid';
  static const String _skipRegionLockedInvalidKey =
      'skip_region_locked_invalid';
  static const String _skipDeletedInvalidKey = 'skip_deleted_invalid';
  static const String _lastPlayedIndexKey = 'last_played_index';
  static const String _lastPlayedBvidKey = 'last_played_bvid';
  static const String _lastPlayedCidKey = 'last_played_cid';
  static const String _lastPlayedPositionKey = 'last_played_position';
  static const String _defaultAudioQualityKey = 'default_audio_quality';

  static String get autoSkipInvalidKey => _autoSkipInvalidKey;

  PlayerProvider({
    LiveApi? liveApi,
    LiveAudioServiceProtocol? liveAudioService,
  }) : _liveApi = liveApi ?? LiveApi(),
       _liveAudioService = liveAudioService ?? LiveAudioService() {
    _initManagers();
    _init();
    _bindPlayerEvents();
  }

  void _initManagers() {
    Log.v(_tag, "_initManagers");
    _historyManager = HistoryManager(
      getCurrentPositionSeconds: () =>
          _audioPlayerService.player.position.inSeconds,
      getCurrentPositionMilliseconds: () =>
          _audioPlayerService.player.position.inMilliseconds,
    );
    _recommendationManager = RecommendationManager(
      onPlaylistUpdate: (newPlaylist) async {
        Log.i(
          _tag,
          "onPlaylistUpdate: newPlaylist length = ${newPlaylist.length}",
        );
        await _databaseService.replacePlaylist(newPlaylist);
        await _reloadPlaylistFromDb();
        if (_currentSong != null) {
          int currentIndex = _playlist.indexWhere(
            (s) =>
                s.bvid == _currentSong!.bvid &&
                (s.cid == _currentSong!.cid ||
                    s.cid == 0 ||
                    _currentSong!.cid == 0),
          );
          if (currentIndex == -1) currentIndex = 0;
          await _audioPlayerService.updateQueueKeepPlaying(
            _playlist,
            currentIndex,
          );
        }
      },
    );

    _sleepTimerManager = SleepTimerManager(
      audioPlayerService: _audioPlayerService,
      notifyListeners: notifyListeners,
    );
  }

  void _bindPlayerEvents() {
    Log.v(_tag, "_bindPlayerEvents");
    player.playerStateStream.listen((state) {
      if (_currentLiveRoom != null) return;
      final playing = state.playing;
      final processingState = state.processingState;

      bool newIsPlaying =
          playing && processingState != ProcessingState.completed;
      bool newIsBuffering =
          processingState == ProcessingState.buffering ||
          processingState == ProcessingState.loading;

      if (_isPlaying != newIsPlaying || _isBuffering != newIsBuffering) {
        _isPlaying = newIsPlaying;
        _isBuffering = newIsBuffering;
        notifyListeners();
        _historyManager.updateState(
          isPlaying: _isPlaying,
          currentSong: _currentSong,
          saveProgress: _saveProgress,
        );
      }
      if (processingState == ProcessingState.completed) {
        _sleepTimerManager.onPlaybackCompleted();
      }
    });
    _liveStateSubscription = _liveAudioService.playerStateStream.listen((state) {
      if (_currentLiveRoom == null) return;
      final playing = state.playing;
      final processingState = state.processingState;
      final bool newIsPlaying =
          playing && processingState != ProcessingState.completed;
      final bool newIsBuffering =
          processingState == ProcessingState.buffering ||
          processingState == ProcessingState.loading;
      bool changed = false;
      if (_isPlaying != newIsPlaying) {
        _isPlaying = newIsPlaying;
        changed = true;
      }
      if (_isBuffering != newIsBuffering) {
        _isBuffering = newIsBuffering;
        changed = true;
      }
      if (!newIsBuffering && newIsPlaying && _isLiveLoading) {
        _isLiveLoading = false;
        changed = true;
      }
      if (changed) {
        notifyListeners();
      }
    });
    _audioPlayerService.currentIndexStream.listen((index) {
      if (_currentLiveRoom != null) return;
      Log.i(_tag, "_bindPlayerEvents, index: $index, isTogglingPlayMode: $_isTogglingPlayMode, expectedIndex: $_expectedIndexAfterToggle");
      
      // During play mode toggle, only accept the expected correct index
      // This prevents iOS just_audio_media_kit from incorrectly changing to wrong songs
      if (_isTogglingPlayMode) {
        if (_expectedIndexAfterToggle != null && index == _expectedIndexAfterToggle) {
          // Got the expected index, end protection
          Log.i(_tag, "Received expected index $index, ending toggle protection");
          _isTogglingPlayMode = false;
          _expectedIndexAfterToggle = null;
          // Process this correct index normally
        } else {
          Log.i(_tag, "Ignoring index change during play mode toggle (waiting for index $_expectedIndexAfterToggle)");
          return;
        }
      }
      
      if (index >= 0 && index < _playlist.length) {
        final newSong = _playlist[index];
        if (_currentSong?.bvid != newSong.bvid ||
            _currentSong?.cid != newSong.cid) {
          _onSongChanged(newSong);
        }
      }
    });
    _audioPlayerService.playbackErrorStream.listen((error) {
      if (_currentLiveRoom != null) return;
      Log.e(_tag, "Playback Error", error);
      _handlePlaybackError(error);
    });
    _audioPlayerService.actualQualityStream.listen((quality) {
      // Log.d(_tag, "actualQualityStream, quality: $quality");
      if (_currentPlayingQuality != quality) {
        _currentPlayingQuality = quality;
        notifyListeners();
        Log.i(_tag, "Updated actual playing quality to: $quality");
      }
    });
  }

  Future<void> _init() async {
    Log.v(_tag, "_init");
    await DownloadManager().init();
    await _loadSettings();
    await _reloadPlaylistFromDb();
    await _restoreLastPlaybackState();
  }

  Future<void> _loadSettings() async {
    Log.v(_tag, "_loadSettings");
    final prefs = await SharedPreferences.getInstance();
    int modeIndex = prefs.getInt(_playModeKey) ?? 0;
    if (modeIndex >= 0 && modeIndex < PlayMode.values.length) {
      _playMode = PlayMode.values[modeIndex];
    }
    _saveProgress = prefs.getBool(_saveProgressKey) ?? true;
    _autoPlay = prefs.getBool(_autoPlayKey) ?? false;
    _autoSkipInvalid = prefs.getBool(_autoSkipInvalidKey) ?? true;
    _skipChargingInvalid = prefs.getBool(_skipChargingInvalidKey) ?? true;
    _skipRegionLockedInvalid =
        prefs.getBool(_skipRegionLockedInvalidKey) ?? true;
    _skipDeletedInvalid = prefs.getBool(_skipDeletedInvalidKey) ?? true;
    await _recommendationManager.loadSettings();
    _audioPlayerService.setAutoSkipInvalid(_autoSkipInvalid);
    int quality = prefs.getInt(_defaultAudioQualityKey) ?? 30280;
    _audioPlayerService.setPreferredQuality(quality);
    notifyListeners();
  }

  Future<void> _onSongChanged(Song newSong) async {
    Log.v(_tag, "_onSongChanged: ${newSong.title}");
    _currentSong = newSong;
    notifyListeners();
    _databaseService.recordCacheAccess(newSong.bvid, newSong.cid, 30280);
    final prefs = await SharedPreferences.getInstance();
    int index = _playlist.indexOf(newSong);
    if (index != -1) {
      await prefs.setInt(_lastPlayedIndexKey, index);
    }
    await prefs.setString(_lastPlayedBvidKey, newSong.bvid);
    await prefs.setInt(_lastPlayedCidKey, newSong.cid);
    _historyManager.updateState(
      isPlaying: _isPlaying,
      currentSong: newSong,
      saveProgress: _saveProgress,
    );

    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        context.read<SponsorBlockProvider>().loadSegmentsForSong(newSong);
      } catch (_) {}
    }

    if (!isLiveMode) {
      unawaited(DanmakuService().preloadForSong(newSong));
      unawaited(_validateUpcomingTracks());
    }

    _recommendationManager.checkAndLoad(
      currentSong: newSong,
      currentPlaylist: _playlist,
      notifyLoading: notifyListeners,
      notifyLoaded: notifyListeners,
    );
  }

  /// Validates at most the next two upcoming queued tracks through a throttled
  /// single-flight probe so genuinely dead/paid/locked charging videos are
  /// cleaned up without triggering API storms or false positives.
  Future<void> _validateUpcomingTracks() async {
    if (!_autoSkipInvalid || isLiveMode || _playlist.length <= 1) return;
    final current = _currentSong;
    if (current == null) return;
    final currentIndex = _playlist.indexWhere(
      (s) => s.bvid == current.bvid && s.cid == current.cid,
    );
    if (currentIndex == -1) return;

    final int generation = ++_validationGeneration;
    final List<Song> candidates = [];
    for (int offset = 1; offset <= 2; offset++) {
      final int idx = currentIndex + offset;
      if (idx < _playlist.length) {
        candidates.add(_playlist[idx]);
      } else if (_playMode == PlayMode.loop && _playlist.length > offset) {
        final int wrapped = idx % _playlist.length;
        if (wrapped != currentIndex) {
          candidates.add(_playlist[wrapped]);
        }
      }
    }

    for (final candidate in candidates) {
      if (_disposed || generation != _validationGeneration) return;
      final res = await PlaybackValidatorService().validateSong(candidate);
      if (_disposed || generation != _validationGeneration) return;
      if (res.isInvalid && shouldSkipInvalidCategory(res.category)) {
        if (!res.shouldRemoveFromQueue) {
          Log.i(
            _tag,
            'Lookahead validator detected non-deleted unplayable track '
            '(${res.category}, ${res.reason}): ${candidate.title} (kept in queue)',
          );
          continue;
        }
        final removeIdx = _playlist.indexWhere(
          (s) =>
              s.bvid == candidate.bvid &&
              s.cid == candidate.cid &&
              (_currentSong == null ||
                  s.bvid != _currentSong!.bvid ||
                  s.cid != _currentSong!.cid),
        );
        if (removeIdx != -1) {
          Log.i(
            _tag,
            'Lookahead validator removed deleted upcoming track: '
            '${candidate.title} (${res.reason})',
          );
          await removeSong(removeIdx);
        }
      }
    }
  }

  Future<void> _reloadPlaylistFromDb() async {
    Log.v(_tag, "_reloadPlaylistFromDb");
    bool shuffle = _playMode == PlayMode.shuffle;
    _playlist = await _databaseService.getPlaylist(isShuffleMode: shuffle);
    Log.i(_tag, "_reloadPlaylistFromDb: loaded ${_playlist.length} songs");
    notifyListeners();
  }

  void _exitLiveModeSession() {
    _playbackSessionToken++;
    _currentLiveRoom = null;
    _isLiveLoading = false;
    _hasLiveError = false;
    _audioPlayerService.setLiveMode(false);
  }

  /// Starts a live room inside the unified player UI while delegating stream
  /// fetching and playback to the dedicated live pipeline and aborting stale loads.
  Future<void> playLiveRoom(LiveRoom room) async {
    Log.v(_tag, "playLiveRoom, roomId: ${room.roomId}");
    final token = ++_playbackSessionToken;
    _audioPlayerService.setLiveMode(true);
    _historyManager.updateState(
      isPlaying: false,
      currentSong: null,
      saveProgress: false,
    );
    _currentLiveRoom = room;
    _currentSong = room.toDisplaySong();
    _isLiveLoading = true;
    _hasLiveError = false;
    _isPlaying = false;
    _showFullPlayer = true;
    notifyListeners();

    await _liveAudioService.stop();
    if (token != _playbackSessionToken) return;
    _audioPlayerService.setLiveMode(true);

    final freshRoom = await _liveApi.getRoomInfo(room.roomId, fallback: room);
    if (token != _playbackSessionToken) return;
    if (freshRoom != null) {
      _currentLiveRoom = freshRoom;
      _currentSong = freshRoom.toDisplaySong();
      notifyListeners();
    }

    final urls = await _liveApi.getLiveStreamUrls(room.roomId);
    if (token != _playbackSessionToken) return;
    if (urls.isEmpty) {
      _isLiveLoading = false;
      _hasLiveError = true;
      notifyListeners();
      return;
    }

    final started = await _liveAudioService.playStreamUrls(
      urls,
      room: _currentLiveRoom ?? room,
      isCancelled: () => token != _playbackSessionToken,
    );
    if (token != _playbackSessionToken) return;

    _isLiveLoading = false;
    _hasLiveError = !started;
    _isPlaying = started;
    notifyListeners();
  }

  Future<void> retryLiveRoom() async {
    final room = _currentLiveRoom;
    if (room == null) return;
    await playLiveRoom(room);
  }

  Future<void> playSong(Song song) async {
    Log.v(_tag, "playSong, song: ${song.title}");
    final wasLive = _currentLiveRoom != null;
    _exitLiveModeSession();
    int index = _playlist.indexWhere(
      (s) => s.bvid == song.bvid && s.cid == song.cid,
    );
    if (index != -1) {
      if (!wasLive &&
          _currentSong?.bvid == song.bvid &&
          _currentSong?.cid == song.cid &&
          _isPlaying) {
        return;
      }
      await _startPlay(index);
    } else {
      await setPlaylistAndPlay([song], song);
    }
  }

  Future<void> setPlaylistAndPlay(List<Song> songs, Song initialSong) async {
    Log.v(
      _tag,
      "setPlaylistAndPlay, songs: ${songs.length}, initialSong: ${initialSong.title}",
    );
    _exitLiveModeSession();
    final token = _playbackSessionToken;

    try {
      // Save the recommendation state at the start for consistency
      final shouldTriggerRecommendation = recommendationAutoPlay;

      List<Song> newSongs;
      if (shouldTriggerRecommendation) {
        newSongs = [initialSong];
      } else {
        newSongs = List.from(songs);
        int existingIndex = newSongs.indexWhere(
          (s) => s.bvid == initialSong.bvid && s.cid == initialSong.cid,
        );

        if (existingIndex == -1) {
          existingIndex = newSongs.indexWhere(
            (s) =>
                s.bvid == initialSong.bvid &&
                (s.cid == 0 || initialSong.cid == 0),
          );
        }

        if (existingIndex != -1) {
          newSongs[existingIndex] = initialSong;
        } else {
          newSongs.insert(0, initialSong);
        }
      }

      await _databaseService.replacePlaylist(newSongs);
      if (token != _playbackSessionToken) return;
      await _reloadPlaylistFromDb();
      if (token != _playbackSessionToken) return;

      int index = _playlist.indexWhere(
        (s) =>
            s.bvid == initialSong.bvid &&
            (s.cid == 0 || initialSong.cid == 0 || s.cid == initialSong.cid),
      );
      if (index == -1) index = 0;

      // Start playback immediately
      await _startPlay(index);
      if (token != _playbackSessionToken) return;

      // Trigger recommendation load immediately (non-blocking)
      // Use the saved state to ensure consistency
      if (shouldTriggerRecommendation) {
        Log.i(
          _tag,
          "Triggering immediate recommendation check after setPlaylistAndPlay",
        );
        // Don't await - let it run in parallel
        _recommendationManager.checkAndLoad(
          currentSong: initialSong,
          currentPlaylist: _playlist,
          notifyLoading: notifyListeners,
          notifyLoaded: notifyListeners,
        );
      }
    } catch (e) {
      Log.e(_tag, "setPlaylistAndPlay error", e);
    }
  }

  Future<void> insertNext(Song song) async {
    Log.v(_tag, "insertNext, song: ${song.title}");
    if (_playlist.isEmpty) {
      await setPlaylistAndPlay([song], song);
      return;
    }
    await _databaseService.insertSong(song, afterSong: _currentSong);
    await _reloadPlaylistFromDb();
    await _syncPlayerQueue();
  }

  Future<void> insertNextAndPlay(Song song) async {
    Log.v(_tag, "insertNextAndPlay, song: ${song.title}");
    await insertNext(song);
    if (hasNext) await playNext();
  }

  Future<void> addToEnd(Song song) async {
    Log.v(_tag, "addToEnd, song: ${song.title}");
    if (_playlist.isEmpty) {
      await setPlaylistAndPlay([song], song);
      return;
    }
    await _databaseService.insertSong(song, afterSong: null);
    await _reloadPlaylistFromDb();
    await _syncPlayerQueue();
  }

  Future<void> replacePlaylistWithSong(Song song) async {
    Log.v(_tag, "replacePlaylistWithSong, song: ${song.title}");
    await setPlaylistAndPlay([song], song);
  }

  /// Replaces the active playlist with an ordered collection or multi-P list,
  /// switches play mode to sequential loop ([PlayMode.loop]), and positions
  /// playback at the item matching [currentSong].
  Future<void> replacePlaylistWithOrderedCollection(
    List<Song> items,
    Song currentSong,
  ) async {
    Log.v(
      _tag,
      "replacePlaylistWithOrderedCollection, items: ${items.length}, current: ${currentSong.title}",
    );
    if (items.isEmpty) return;
    _exitLiveModeSession();
    final token = _playbackSessionToken;

    if (recommendationAutoPlay) {
      await _recommendationManager.setEnabled(false);
    }

    _playMode = PlayMode.loop;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_playModeKey, _playMode.index);

    await _databaseService.replacePlaylist(items);
    if (token != _playbackSessionToken) return;
    await _reloadPlaylistFromDb();
    if (token != _playbackSessionToken) return;

    int targetIndex = _playlist.indexWhere(
      (s) =>
          s.bvid == currentSong.bvid &&
          (s.cid == currentSong.cid || s.cid == 0 || currentSong.cid == 0),
    );
    if (targetIndex == -1) {
      targetIndex = _playlist.indexWhere((s) => s.bvid == currentSong.bvid);
    }
    if (targetIndex == -1) {
      targetIndex = 0;
    }

    final targetSong = _playlist[targetIndex];
    final bool isAlreadyPlayingTarget =
        _currentSong != null &&
        _currentSong!.bvid == targetSong.bvid &&
        (_currentSong!.cid == targetSong.cid ||
            _currentSong!.cid == 0 ||
            targetSong.cid == 0);

    if (isAlreadyPlayingTarget) {
      _expectedIndexAfterToggle = targetIndex;
      _isTogglingPlayMode = true;
      await _audioPlayerService.updateQueueKeepPlaying(_playlist, targetIndex);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_isTogglingPlayMode) {
          _isTogglingPlayMode = false;
          _expectedIndexAfterToggle = null;
        }
      });
    } else {
      await _startPlay(targetIndex);
    }
    await _setPlayerLoopMode();
    notifyListeners();
  }

  Future<void> removeSong(int index) async {
    Log.v(_tag, "removeSong, index: $index");
    if (index < 0 || index >= _playlist.length) return;
    Song songToRemove = _playlist[index];

    await _databaseService.removeSong(songToRemove.bvid, songToRemove.cid);
    await _reloadPlaylistFromDb();

    bool isCurrent =
        _currentSong != null &&
        _currentSong!.bvid == songToRemove.bvid &&
        (_currentSong!.cid == 0 ||
            songToRemove.cid == 0 ||
            _currentSong!.cid == songToRemove.cid);

    if (isCurrent) {
      if (_playlist.isEmpty) {
        await closePlayer();
      } else {
        int nextIndex = index >= _playlist.length ? 0 : index;
        await _audioPlayerService.playWithQueue(
          _playlist,
          nextIndex,
          autoPlay: true,
        );
      }
    } else {
      await _syncPlayerQueue();
    }
  }

  Future<void> reorderPlaylist(int oldIndex, int newIndex) async {
    Log.v(_tag, "reorderPlaylist, oldIndex: $oldIndex, newIndex: $newIndex");
    if (oldIndex < newIndex) newIndex -= 1;
    bool shuffle = _playMode == PlayMode.shuffle;
    await _databaseService.reorderPlaylist(oldIndex, newIndex, shuffle);
    await _reloadPlaylistFromDb();
    if (_currentSong != null) {
      int newCurrentIndex = _playlist.indexWhere(
        (s) => s.bvid == _currentSong!.bvid && s.cid == _currentSong!.cid,
      );
      if (newCurrentIndex != -1) {
        await _audioPlayerService.updateQueueKeepPlaying(
          _playlist,
          newCurrentIndex,
        );
      }
    }
  }

  Future<void> clearPlaylist() async {
    Log.v(_tag, "clearPlaylist");
    await _databaseService.clearPlaylist();
    await closePlayer();
  }

  void setOnPlaybackStartCallback(VoidCallback? callback) {
    _onPlaybackStartCallback = callback;
  }

  Future<void> _startPlay(int index) async {
    Log.v(_tag, "_startPlay, index: $index");
    _exitLiveModeSession();
    final token = _playbackSessionToken;
    _onPlaybackStartCallback?.call();
    final nextSong = _playlist[index];
    final bool isNewSong =
        _currentSong?.bvid != nextSong.bvid ||
        _currentSong?.cid != nextSong.cid;
    _currentSong = nextSong;
    if (isNewSong) {
      unawaited(_onSongChanged(nextSong));
    } else {
      notifyListeners();
    }
    _historyManager.updateState(
      isPlaying: true,
      currentSong: _currentSong,
      saveProgress: _saveProgress,
    );
    await _audioPlayerService.playWithQueue(_playlist, index, autoPlay: true);
    if (token != _playbackSessionToken) return;
    await _setPlayerLoopMode();
  }

  Future<void> _syncPlayerQueue() async {
    Log.v(_tag, "_syncPlayerQueue");
    if (_currentSong == null) return;
    int currentIndex = _playlist.indexWhere(
      (s) => s.bvid == _currentSong!.bvid && s.cid == _currentSong!.cid,
    );
    if (currentIndex != -1) {
      await _audioPlayerService.updateQueueKeepPlaying(_playlist, currentIndex);
    } else if (_playlist.isNotEmpty) {
      await _audioPlayerService.playWithQueue(_playlist, 0);
    }
  }

  Future<void> _handlePlaybackError(Map<String, dynamic> error) async {
    Log.e(_tag, "Playback Error", error);
    if (!_autoSkipInvalid) return;
    await Future.delayed(const Duration(milliseconds: 300));
    final String bvid = error['bvid'] ?? '';
    final int cid = error['cid'] ?? 0;

    final int index = _playlist.indexWhere(
      (s) => s.bvid == bvid && (cid == 0 || s.cid == 0 || s.cid == cid),
    );
    if (index == -1) return;

    final Song targetSong = _playlist[index];
    final validation = await PlaybackValidatorService().validateSong(
      targetSong,
    );
    final bool shouldSkip = shouldSkipInvalidCategory(validation.category);
    final bool removeFromQueue =
        shouldSkip && validation.shouldRemoveFromQueue;

    final context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      try {
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger?.removeCurrentSnackBar();
        final String message = shouldSkip
            ? validation.describeForUser(targetSong.title)
            : '「${targetSong.title}」当前无法播放（已按你的设置保留）';
        messenger?.showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        Log.w(_tag, "Could not show playback error snackbar: $e");
      }
    }

    if (!shouldSkip) return;
    if (removeFromQueue) {
      await removeSong(index);
    } else if (hasNext) {
      await playNext();
    }
  }

  Future<void> togglePlayMode() async {
    Log.v(_tag, "togglePlayMode");
    if (isLiveMode || recommendationAutoPlay) {
      return;
    }

    int nextIndex = (_playMode.index + 1) % PlayMode.values.length;
    PlayMode newMode = PlayMode.values[nextIndex];
    bool isOrderChanged =
        (_playMode == PlayMode.shuffle) || (newMode == PlayMode.shuffle);
    _playMode = newMode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_playModeKey, _playMode.index);

    if (isOrderChanged) {
      _isTogglingPlayMode = true;
      Log.i(_tag, "togglePlayMode protection started");
      try {
        if (newMode == PlayMode.shuffle) {
          await _databaseService.reshufflePlaylist();
          Log.i(_tag, "togglePlayMode: reshuffled playlist for new shuffle order");
        }

        await _reloadPlaylistFromDb();
        if (_currentSong != null) {
          int newIndex = _playlist.indexWhere(
            (s) =>
                s.bvid == _currentSong!.bvid &&
                (s.cid == _currentSong!.cid ||
                    s.cid == 0 ||
                    _currentSong!.cid == 0),
          );

          if (newIndex != -1) {
            _expectedIndexAfterToggle = newIndex;
            Log.i(_tag, "togglePlayMode: expecting index $newIndex");
            await _audioPlayerService.updateQueueKeepPlaying(_playlist, newIndex);
          } else if (_playlist.isNotEmpty) {
            _expectedIndexAfterToggle = 0;
            await _startPlay(0);
          }
        }
        await _setPlayerLoopMode();
      } finally {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (_isTogglingPlayMode) {
            Log.w(_tag, "togglePlayMode protection timeout, forcing clear");
            _isTogglingPlayMode = false;
            _expectedIndexAfterToggle = null;
          }
        });
      }
    } else {
      notifyListeners();
      await _setPlayerLoopMode();
    }
  }

  Future<void> _setPlayerLoopMode() async {
    Log.v(_tag, "_setPlayerLoopMode");
    await player.setShuffleModeEnabled(false);

    final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

    switch (_playMode) {
      case PlayMode.single:
        await player.setLoopMode(LoopMode.one);
        _audioPlayerService.setShouldLoopQueue(false);
        break;
      case PlayMode.sequence:
        await player.setLoopMode(LoopMode.off);
        _audioPlayerService.setShouldLoopQueue(false);
        break;
      case PlayMode.loop:
      case PlayMode.shuffle:
        if (isDesktop) {
          await player.setLoopMode(LoopMode.off);
        } else {
          await player.setLoopMode(LoopMode.all);
        }
        _audioPlayerService.setShouldLoopQueue(true);
        break;
    }
  }

  Future<void> _restoreLastPlaybackState() async {
    Log.v(_tag, "_restoreLastPlaybackState");
    if (_playlist.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final lastBvid = prefs.getString(_lastPlayedBvidKey);
    final lastCid = prefs.getInt(_lastPlayedCidKey);
    final lastPosition = prefs.getInt(_lastPlayedPositionKey) ?? 0;

    int initialIndex = 0;
    if (lastBvid != null) {
      initialIndex = _playlist.indexWhere(
        (s) => s.bvid == lastBvid && s.cid == lastCid,
      );
    }
    if (initialIndex == -1) {
      initialIndex = prefs.getInt(_lastPlayedIndexKey) ?? 0;
      if (initialIndex < 0 || initialIndex >= _playlist.length) {
        initialIndex = 0;
      }
    }

    _currentSong = _playlist[initialIndex];
    _showFullPlayer = true;

    try {
      await _audioPlayerService.playWithQueue(
        _playlist,
        initialIndex,
        autoPlay: _autoPlay,
      );
      if (_saveProgress && lastPosition > 0) {
        await player.seek(Duration(milliseconds: lastPosition));
      }
      await _setPlayerLoopMode();
    } catch (e) {
      Log.e(_tag, "Restore playback error", e);
    }
  }

  Future<void> setSaveProgress(bool value) async {
    Log.v(_tag, "setSaveProgress, value: $value");
    _saveProgress = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_saveProgressKey, value);
    notifyListeners();
    _historyManager.updateState(
      isPlaying: isLiveMode ? false : _isPlaying,
      currentSong: isLiveMode ? null : _currentSong,
      saveProgress: isLiveMode ? false : _saveProgress,
    );
  }

  Future<void> setRecommendationAutoPlay(bool value) async {
    Log.v(_tag, "setRecommendationAutoPlay, value: $value");

    if (value && _playMode == PlayMode.shuffle) {
      Log.i(
        _tag,
        "Recommendation mode enabled, switching from Shuffle to Sequence",
      );
      _playMode = PlayMode.sequence;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_playModeKey, _playMode.index);
      notifyListeners();
      await _setPlayerLoopMode();
    }

    await _recommendationManager.setEnabled(value);
    notifyListeners();
    if (value && !isLiveMode && _currentSong != null) {
      _recommendationManager.checkAndLoad(
        currentSong: _currentSong!,
        currentPlaylist: _playlist,
        notifyLoading: notifyListeners,
        notifyLoaded: notifyListeners,
      );
    }
  }

  Future<void> setAutoPlay(bool value) async {
    Log.v(_tag, "setAutoPlay, value: $value");
    _autoPlay = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoPlayKey, value);
    notifyListeners();
  }

  Future<void> setAutoSkipInvalid(bool value) async {
    Log.v(_tag, "setAutoSkipInvalid, value: $value");
    _autoSkipInvalid = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSkipInvalidKey, value);
    _audioPlayerService.setAutoSkipInvalid(value);
    notifyListeners();
  }

  Future<void> setSkipChargingInvalid(bool value) async {
    _skipChargingInvalid = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_skipChargingInvalidKey, value);
    notifyListeners();
  }

  Future<void> setSkipRegionLockedInvalid(bool value) async {
    _skipRegionLockedInvalid = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_skipRegionLockedInvalidKey, value);
    notifyListeners();
  }

  Future<void> setSkipDeletedInvalid(bool value) async {
    _skipDeletedInvalid = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_skipDeletedInvalidKey, value);
    notifyListeners();
  }

  void setStopTimer(Duration duration, {bool stopAfterCurrent = false}) {
    Log.v(
      _tag,
      "setStopTimer, duration: $duration, stopAfterCurrent: $stopAfterCurrent",
    );
    _sleepTimerManager.setTimer(duration, stopAfterCurrent: stopAfterCurrent);
  }

  void setStopTime(DateTime time, {bool stopAfterCurrent = false}) {
    Log.v(
      _tag,
      "setStopTime, time: $time, stopAfterCurrent: $stopAfterCurrent",
    );
    _sleepTimerManager.setStopTime(time, stopAfterCurrent: stopAfterCurrent);
  }

  void cancelTimer() => _sleepTimerManager.cancel();

  void cancelStopTimer() => _sleepTimerManager.cancel();

  Future<void> playNext() async {
    if (isLiveMode) return;
    await _audioPlayerService.playNext();
  }

  Future<void> playPrevious() async {
    if (isLiveMode) return;
    await _audioPlayerService.playPrevious();
  }

  Future<void> togglePlayPause() async {
    if (isLiveMode) {
      if (_isPlaying) {
        await _liveAudioService.pause();
        _isPlaying = false;
        notifyListeners();
      } else if (_hasLiveError || player.processingState == ProcessingState.idle) {
        await retryLiveRoom();
      } else {
        await _liveAudioService.resume();
        _isPlaying = true;
        notifyListeners();
      }
      return;
    }
    if (!_isPlaying) {
      _onPlaybackStartCallback?.call();
    }
    await _audioPlayerService.togglePlayPause();
  }

  Future<void> seek(Duration position) async {
    if (isLiveMode) return;
    await player.seek(position);
  }

  Future<void> closePlayer() async {
    Log.v(_tag, "closePlayer");
    final bool wasLive = isLiveMode;
    _exitLiveModeSession();
    _showFullPlayerLyrics = false;

    if (wasLive) {
      await _liveAudioService.stop();
      _currentSong = null;
      _isPlaying = false;
      _isBuffering = false;
      _showFullPlayer = false;
      _isPlayerExpanded = false;
      _sleepTimerManager.cancel();
      notifyListeners();
      return;
    }

    await _audioPlayerService.resetState();
    _currentSong = null;
    _playlist = [];
    await _databaseService.clearPlaylist();
    _isPlaying = false;
    _showFullPlayer = false;
    _isPlayerExpanded = false;
    _historyManager.updateState(
      isPlaying: false,
      currentSong: null,
      saveProgress: false,
    );
    _sleepTimerManager.cancel();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastPlayedBvidKey);
    await prefs.remove(_lastPlayedPositionKey);

    notifyListeners();
  }

  void expandPlayer({bool showLyrics = false}) {
    Log.v(_tag, "expandPlayer(showLyrics=$showLyrics)");
    _expandTimer?.cancel();
    _showFullPlayer = true;
    _showFullPlayerLyrics = showLyrics;
    notifyListeners();
    _expandTimer = Timer(const Duration(milliseconds: 50), () {
      _isPlayerExpanded = true;
      notifyListeners();
    });
  }

  void expandToLyrics() {
    Log.v(_tag, "expandToLyrics");
    expandPlayer(showLyrics: true);
  }

  void setFullPlayerLyrics(bool show) {
    if (_showFullPlayerLyrics == show) return;
    _showFullPlayerLyrics = show;
    notifyListeners();
  }

  void collapsePlayer() {
    Log.v(_tag, "collapsePlayer");
    _expandTimer?.cancel();
    _isPlayerExpanded = false;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!_isPlayerExpanded) {
        _showFullPlayer = false;
        _showFullPlayerLyrics = false;
        notifyListeners();
      }
    });
  }

  void togglePlayerExpansion() {
    Log.v(_tag, "togglePlayerExpansion");
    if (_isPlayerExpanded) {
      collapsePlayer();
    } else {
      expandPlayer();
    }
  }

  Future<void> clearAllCache() async {
    Log.v(_tag, "clearAllCache");
    await _audioPlayerService.clearCache();
  }

  Future<void> resetToDefaults() async {
    Log.v(_tag, "resetToDefaults");
    _playMode = PlayMode.sequence;
    _saveProgress = true;
    _autoPlay = false;
    _autoSkipInvalid = true;
    _skipChargingInvalid = true;
    _skipRegionLockedInvalid = true;
    _skipDeletedInvalid = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_playModeKey, _playMode.index);
    await prefs.setBool(_saveProgressKey, _saveProgress);
    await prefs.setBool(_autoPlayKey, _autoPlay);
    await prefs.setBool(_autoSkipInvalidKey, _autoSkipInvalid);
    await prefs.setBool(_skipChargingInvalidKey, _skipChargingInvalid);
    await prefs.setBool(_skipRegionLockedInvalidKey, _skipRegionLockedInvalid);
    await prefs.setBool(_skipDeletedInvalidKey, _skipDeletedInvalid);
    await _recommendationManager.resetToDefault();
    _audioPlayerService.setAutoSkipInvalid(_autoSkipInvalid);
    _audioPlayerService.setPreferredQuality(30280);
    notifyListeners();
  }

  bool get hasNext {
    if (isLiveMode) return false;
    if (_playlist.isEmpty || _currentSong == null) return false;
    if (_playMode == PlayMode.loop || _playMode == PlayMode.shuffle) {
      return true;
    }
    int index = _playlist.indexOf(_currentSong!);
    return index < _playlist.length - 1;
  }

  bool get hasPrevious {
    if (isLiveMode) return false;
    if (_playlist.isEmpty || _currentSong == null) return false;
    if (_playMode == PlayMode.loop || _playMode == PlayMode.shuffle) {
      return true;
    }
    int index = _playlist.indexOf(_currentSong!);
    return index > 0;
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    Log.v(_tag, "dispose");
    _disposed = true;
    _liveStateSubscription?.cancel();
    _liveAudioService.dispose();
    _historyManager.dispose();
    _sleepTimerManager.dispose();
    _expandTimer?.cancel();
    _audioPlayerService.dispose();
    super.dispose();
  }
}
