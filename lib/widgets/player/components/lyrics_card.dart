import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/live/live_danmaku_service.dart';
import 'package:utopia_music/connection/subtitles/subtitle_api.dart';
import 'package:utopia_music/connection/video/video_detail.dart';
import 'package:utopia_music/models/danmaku.dart' as model;
import 'package:utopia_music/models/subtitle.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/danmaku/danmaku_service.dart';
import 'package:utopia_music/services/desktop/desktop_lyrics_service.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/player/components/player_controls.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/widgets/player/components/player_background.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:utopia_music/utils/log.dart';

const String _tag = "LYRICS_CARD";

class _MergedDanmaku {
  String content;
  double time;
  int count;
  String userHash;

  _MergedDanmaku({
    required this.content,
    required this.time,
    required this.count,
    this.userHash = '',
  });
}

class _LyricsCache {
  static const int _maxCacheSize = 3;
  static final Map<String, SubtitleResult> _subtitleResults = {};
  static final Map<String, List<model.DanmakuItem>> _danmakus = {};

  static void setSubtitleResult(String key, SubtitleResult data) {
    if (_subtitleResults.containsKey(key)) {
      _subtitleResults.remove(key);
    } else if (_subtitleResults.length >= _maxCacheSize) {
      _subtitleResults.remove(_subtitleResults.keys.first);
    }
    _subtitleResults[key] = data;
  }

  static SubtitleResult? getSubtitleResult(String key) {
    final data = _subtitleResults.remove(key);
    if (data != null) {
      _subtitleResults[key] = data;
    }
    return data;
  }

  static void setDanmakus(String key, List<model.DanmakuItem> data) {
    if (_danmakus.containsKey(key)) {
      _danmakus.remove(key);
    } else if (_danmakus.length >= _maxCacheSize) {
      _danmakus.remove(_danmakus.keys.first);
    }
    _danmakus[key] = data;
  }

  static List<model.DanmakuItem>? getDanmakus(String key) {
    final data = _danmakus.remove(key);
    if (data != null) {
      _danmakus[key] = data;
    }
    return data;
  }

  static void clear() {
    _subtitleResults.clear();
    _danmakus.clear();
  }
}

class LyricsPage extends StatefulWidget {
  final Song? song;
  final VoidCallback onBack;
  final VoidCallback onPlaylist;
  final bool showControls;
  final bool showBackButton;

  const LyricsPage({
    super.key,
    this.song,
    required this.onBack,
    required this.onPlaylist,
    this.showControls = true,
    this.showBackButton = true,
  });

  @override
  State<LyricsPage> createState() => _LyricsPageState();
}

class _LyricsPageState extends State<LyricsPage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  bool _isDragging = false;
  double _dragValue = 0.0;
  late TabController _tabController;
  final SubtitleApi _subtitleApi = SubtitleApi();
  final VideoDetailApi _videoDetailApi = VideoDetailApi();
  final LiveDanmakuService _liveDanmakuService = LiveDanmakuService();
  final DanmakuService _danmakuService = DanmakuService();
  static const double _danmakuDurationSeconds = 8.0;

  // Subtitle state
  SubtitleResult? _subtitleResult;
  List<SubtitleItem> _subtitles = [];
  bool _isLoadingSubtitles = false;
  bool _hasSubtitles = false;
  bool _subtitleRequiresLogin = false;

  // Danmaku state
  List<model.DanmakuItem> _rawDanmakus = [];
  List<model.DanmakuItem> _filteredDanmakus = [];
  final List<LiveDanmakuMessage> _liveMessages = [];
  bool _isLoadingDanmaku = false;
  bool _hasDanmaku = false;
  bool _isLiveMode = false;
  bool _wasViewVisible = false;
  int? _connectedLiveRoomId;
  DanmakuController? _danmakuController;
  int _lastProcessedIndex = 0;
  double _lastPositionSeconds = 0.0;
  String? _currentSongId;
  int _currentSubtitleIndex = -1;
  bool _autoScroll = true;
  final ValueNotifier<int> _activeSubtitleIndexNotifier = ValueNotifier<int>(
    -1,
  );
  DateTime _lastLyricSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _resumeAutoScrollTimer;

  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  Timer? _subtitleTimer;
  Timer? _danmakuTimer;
  StreamSubscription? _lyricSyncSubscription;
  StreamSubscription? _danmakuSyncSubscription;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription<LiveDanmakuMessage>? _liveDanmakuSubscription;
  SettingsProvider? _settingsProvider;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    Log.v(_tag, "initState");
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    _settingsProvider = settingsProvider;
    _lyricSyncSubscription = playerProvider.player.positionStream.listen((
      position,
    ) {
      if (!mounted || _isLiveMode || !_hasSubtitles || _isDragging) return;
      final now = DateTime.now();
      if (now.difference(_lastLyricSyncAt).inMilliseconds < 120) return;
      _lastLyricSyncAt = now;
      final changed = _calculateSubtitleIndex(position);
      if (changed) {
        _activeSubtitleIndexNotifier.value = _currentSubtitleIndex;
        if (_autoScroll && _currentSubtitleIndex >= 0) {
          _scrollToCurrentSubtitle(animate: true);
        }
      }
    });

    _danmakuSyncSubscription = playerProvider.player.positionStream.listen((
      position,
    ) {
      if (mounted &&
          !_isLiveMode &&
          widget.song != null &&
          playerProvider.isPlayerExpanded &&
          _tabController.index == 1 &&
          playerProvider.isPlaying &&
          !_isDragging) {
        _syncDanmaku(position);
      }
    });

    _playerStateSubscription = playerProvider.player.playerStateStream.listen((
      state,
    ) {
      if (!mounted) return;
      if (_danmakuController != null) {
        if (state.playing) {
          _danmakuController!.resume();
        } else {
          _danmakuController!.pause();
        }
      }
      _updateWakelock();
    });

    _liveDanmakuSubscription = _liveDanmakuService.danmakuStream.listen((msg) {
      if (!mounted || !_isLiveMode) return;
      setState(() {
        _liveMessages.add(msg);
        if (_liveMessages.length > 200) {
          _liveMessages.removeAt(0);
        }
        _hasDanmaku = true;
        _isLoadingDanmaku = false;
      });
      if (playerProvider.isPlaying && _danmakuController != null) {
        final shouldSkip =
            _danmakuService.mergeSameOnScreen &&
            _hasActiveOnScreenText(_danmakuController!, msg.content.trim());
        if (!shouldSkip) {
          _danmakuController!.addDanmaku(
            DanmakuContentItem(
              msg.content,
              color: Color(msg.color | 0xFF000000),
              type: msg.mode == 4
                  ? DanmakuItemType.bottom
                  : (msg.mode == 5
                        ? DanmakuItemType.top
                        : DanmakuItemType.scroll),
            ),
          );
        }
      }
    });

    settingsProvider.addListener(_updateWakelock);
    _danmakuService.addListener(_onDanmakuFiltersChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) => _updateWakelock());
  }

  void _onDanmakuFiltersChanged() {
    if (!mounted) return;
    _applyDanmakuFilters();
    _danmakuController?.updateOption(_buildDanmakuOption());
    if (_tabController.index == 1 && !_isLiveMode) {
      final posSec =
          Provider.of<PlayerProvider>(
            context,
            listen: false,
          ).player.position.inMilliseconds /
          1000.0;
      _resetDanmakuCursor(posSec, seedActive: true);
    }
  }

  void _applyDanmakuFilters() {
    final filtered = _danmakuService.applyFilters(_rawDanmakus);
    setState(() {
      _filteredDanmakus = filtered;
      _hasDanmaku = filtered.isNotEmpty;
    });
  }

  DanmakuOption _buildDanmakuOption() {
    return DanmakuOption(
      opacity: 0.9,
      fontSize: 18,
      area: 0.9,
      duration: _danmakuDurationSeconds,
      hideScroll: _danmakuService.blockScroll,
      hideTop: _danmakuService.blockTop,
      hideBottom: _danmakuService.blockBottom,
    );
  }

  void _onTabChanged() {
    if (!mounted) return;
    setState(() {});
    if (_tabController.index == 1 && !_isLiveMode) {
      final posSec =
          Provider.of<PlayerProvider>(
            context,
            listen: false,
          ).player.position.inMilliseconds /
          1000.0;
      _resetDanmakuCursor(posSec, seedActive: true);
    } else if (_tabController.index != 1) {
      _danmakuController?.pause();
    }
  }

  @override
  void dispose() {
    Log.v(_tag, "dispose");
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _danmakuService.removeListener(_onDanmakuFiltersChanged);
    _subtitleTimer?.cancel();
    _danmakuTimer?.cancel();
    _resumeAutoScrollTimer?.cancel();
    _lyricSyncSubscription?.cancel();
    _danmakuSyncSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _liveDanmakuSubscription?.cancel();
    _liveDanmakuService.dispose();
    _activeSubtitleIndexNotifier.dispose();
    _settingsProvider?.removeListener(_updateWakelock);
    WakelockPlus.disable();
    super.dispose();
  }

  void _updateWakelock() {
    if (!mounted) return;
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    _settingsProvider = settingsProvider;
    final bool isLyricsVisible =
        widget.song != null && playerProvider.isPlayerExpanded;
    final enable =
        isLyricsVisible &&
        playerProvider.isPlaying &&
        settingsProvider.lyricsAlwaysOn;
    WakelockPlus.toggle(enable: enable);
  }

  void _scrollToCurrentSubtitle({required bool animate, int retries = 1}) {
    if (!_autoScroll ||
        _currentSubtitleIndex < 0 ||
        _currentSubtitleIndex >= _subtitles.length) {
      return;
    }
    final targetIndex = _currentSubtitleIndex + 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_autoScroll) return;
      if (_itemScrollController.isAttached) {
        if (animate) {
          _itemScrollController.scrollTo(
            index: targetIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: 0.4,
          );
        } else {
          _itemScrollController.jumpTo(index: targetIndex, alignment: 0.4);
        }
      } else if (retries > 0) {
        _scrollToCurrentSubtitle(animate: animate, retries: retries - 1);
      }
    });
  }

  void _resetState() {
    Log.v(_tag, "_resetState");
    _subtitleTimer?.cancel();
    _danmakuTimer?.cancel();
    _resumeAutoScrollTimer?.cancel();

    setState(() {
      _subtitleResult = null;
      _subtitles = [];
      _isLoadingSubtitles = !_isLiveMode;
      _hasSubtitles = false;
      _subtitleRequiresLogin = false;

      _rawDanmakus = [];
      _filteredDanmakus = [];
      _liveMessages.clear();
      _isLoadingDanmaku = true;
      _hasDanmaku = false;

      _currentSubtitleIndex = -1;
      _lastProcessedIndex = 0;
      _lastPositionSeconds = 0.0;
    });
    _activeSubtitleIndexNotifier.value = -1;
    _danmakuController?.clear();
  }

  Future<void> _startLiveDanmaku(int roomId) async {
    if (_connectedLiveRoomId == roomId) return;
    _connectedLiveRoomId = roomId;
    if (mounted) {
      setState(() {
        _isLoadingSubtitles = false;
        _hasSubtitles = false;
        _isLoadingDanmaku = true;
        _hasDanmaku = true;
        _liveMessages.clear();
      });
    }

    int uid = 0;
    try {
      uid = Provider.of<AuthProvider>(context, listen: false).userInfo?.mid ?? 0;
    } catch (_) {}

    unawaited(_liveDanmakuService.connect(roomId, uid: uid));
    final history = await _liveDanmakuService.fetchRecentMessages(roomId);
    if (!mounted || !_isLiveMode || _connectedLiveRoomId != roomId) return;
    setState(() {
      _isLoadingDanmaku = false;
      _liveMessages.clear();
      if (history.length > 200) {
        _liveMessages.addAll(history.sublist(history.length - 200));
      } else {
        _liveMessages.addAll(history);
      }
      _hasDanmaku = true;
    });

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.isPlaying && _danmakuController != null) {
      final seenLive = <String>{};
      for (final msg in history.take(12)) {
        final norm = msg.content.trim();
        if (_danmakuService.mergeSameOnScreen && !seenLive.add(norm)) {
          continue;
        }
        _danmakuController!.addDanmaku(
          DanmakuContentItem(
            msg.content,
            color: Color(msg.color | 0xFF000000),
            type: msg.mode == 4
                ? DanmakuItemType.bottom
                : (msg.mode == 5
                      ? DanmakuItemType.top
                      : DanmakuItemType.scroll),
          ),
        );
      }
    }
  }

  void _stopLiveDanmaku() {
    _connectedLiveRoomId = null;
    _liveDanmakuService.disconnect();
  }

  void _showLiveDanmakuList(BuildContext context) {
    if (_liveMessages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).weight_player_no_danmuku)),
      );
      return;
    }

    final snapshot = _liveMessages.reversed.toList(growable: false);
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: '${S.of(context).common_danmuku} (${snapshot.length})',
      maxWidth: 560,
      maxHeight: 620,
      mobileMinChildSize: 0.55,
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: _buildLiveDanmakuList(context, snapshot, isDesktop, null),
      ),
      mobileScrollableBuilder: (context, scrollController) =>
          _buildLiveDanmakuList(context, snapshot, isDesktop, scrollController),
    );
  }

  Widget _buildLiveDanmakuList(
    BuildContext context,
    List<LiveDanmakuMessage> snapshot,
    bool isDesktop,
    ScrollController? scrollController,
  ) {
    return Column(
      children: [
        if (!isDesktop) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.list),
                const SizedBox(width: 12),
                Text(
                  '${S.of(context).common_danmuku} (${snapshot.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            itemCount: snapshot.length,
            itemBuilder: (context, index) {
              final msg = snapshot[index];
              return ListTile(
                dense: true,
                title: Text(msg.content),
                subtitle: msg.sender.isNotEmpty
                    ? Text(
                        msg.sender,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }

  void _loadData() {
    Log.v(_tag, "_loadData");
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final song = playerProvider.currentSong ?? widget.song;
    if (song == null) return;

    final currentId = '${song.bvid}_${song.cid}';
    if (currentId != _currentSongId) return;

    _subtitleTimer?.cancel();
    _danmakuTimer?.cancel();

    final cachedResult = _LyricsCache.getSubtitleResult(currentId);
    final cachedDanmakus =
        _danmakuService.getCached(song.bvid, song.cid) ??
        _LyricsCache.getDanmakus(currentId);

    if (cachedResult != null) {
      Log.v(_tag, "Using cached subtitle result for $currentId");
      final items = cachedResult.currentItems ?? [];
      setState(() {
        _subtitleResult = cachedResult;
        _subtitles = items;
        _hasSubtitles = cachedResult.hasSubtitles;
        _subtitleRequiresLogin = cachedResult.requiresLogin;
        _isLoadingSubtitles = false;
      });
      if (PlatformUtils.isDesktop && items.isNotEmpty) {
        DesktopLyricsService().syncExternalSubtitles(
          song.bvid,
          song.cid,
          items,
        );
      }
      _calculateSubtitleIndex(playerProvider.player.position);
      _activeSubtitleIndexNotifier.value = _currentSubtitleIndex;
      _scrollToCurrentSubtitle(animate: false);
    } else {
      setState(() => _isLoadingSubtitles = true);
    }

    if (cachedDanmakus != null) {
      Log.v(_tag, "Using cached danmakus for $currentId");
      final filtered = _danmakuService.applyFilters(cachedDanmakus);
      setState(() {
        _rawDanmakus = cachedDanmakus;
        _filteredDanmakus = filtered;
        _hasDanmaku = filtered.isNotEmpty;
        _isLoadingDanmaku = false;
      });
      if (mounted) {
        _resetDanmakuCursor(
          playerProvider.player.position.inMilliseconds / 1000.0,
          seedActive: _tabController.index == 1,
        );
      }
    } else {
      setState(() => _isLoadingDanmaku = true);
    }

    if (cachedResult != null && cachedDanmakus != null) {
      return;
    }

    _subtitleTimer = Timer(const Duration(milliseconds: 200), () async {
      if (!mounted) return;
      if (_currentSongId != currentId) return;

      int realCid = song.cid;
      if (realCid == 0) {
        realCid = await _resolveCid(song);
      }

      if (!mounted || _currentSongId != currentId) return;

      if (cachedResult == null) {
        await _loadSubtitles(song, currentId, realCid);
      }

      if (cachedDanmakus == null) {
        unawaited(_loadDanmaku(song, currentId, realCid));
      }
    });
  }

  Future<int> _resolveCid(Song song) async {
    Log.v(_tag, "_resolveCid, bvid: ${song.bvid}, cid: ${song.cid}");
    if (song.cid != 0) return song.cid;
    try {
      final detail = await _videoDetailApi.getVideoDetail(song.bvid);
      if (detail != null && detail['cid'] != null) {
        return detail['cid'] as int;
      }
    } catch (e) {
      Log.w(_tag, 'Failed to fetch CID: $e');
    }
    return 0;
  }

  Future<void> _loadSubtitles(Song song, String originalId, int cid) async {
    Log.v(_tag, "_loadSubtitles, bvid: ${song.bvid}, cid: $cid");
    if (_currentSongId != originalId) return;

    if (cid == 0) {
      if (mounted) setState(() => _isLoadingSubtitles = false);
      return;
    }

    try {
      final result = await _subtitleApi.getSubtitleResult(song.bvid, cid);
      if (mounted && _currentSongId == originalId) {
        final items = result.currentItems ?? [];
        if (result.hasSubtitles) {
          _LyricsCache.setSubtitleResult(originalId, result);
        }
        setState(() {
          _subtitleResult = result;
          _subtitles = items;
          _hasSubtitles = result.hasSubtitles;
          _subtitleRequiresLogin = result.requiresLogin;
          _isLoadingSubtitles = false;
        });
        if (PlatformUtils.isDesktop && items.isNotEmpty) {
          DesktopLyricsService().syncExternalSubtitles(song.bvid, cid, items);
        }
        final playerProvider = Provider.of<PlayerProvider>(
          context,
          listen: false,
        );
        _calculateSubtitleIndex(playerProvider.player.position);
        _activeSubtitleIndexNotifier.value = _currentSubtitleIndex;
        _scrollToCurrentSubtitle(animate: false);
      }
    } catch (e) {
      Log.w(_tag, "Failed to load subtitles: $e");
      if (mounted && _currentSongId == originalId) {
        setState(() => _isLoadingSubtitles = false);
      }
    }
  }

  Future<void> _loadDanmaku(Song song, String originalId, int cid) async {
    Log.v(_tag, "_loadDanmaku, bvid: ${song.bvid}, cid: $cid");
    if (_currentSongId != originalId) return;

    if (cid == 0) {
      if (mounted) setState(() => _isLoadingDanmaku = false);
      return;
    }

    try {
      final danmakus = await _danmakuService.loadDanmakus(
        bvid: song.bvid,
        cid: cid,
      );
      if (mounted && _currentSongId == originalId) {
        _LyricsCache.setDanmakus(originalId, danmakus);
        final filtered = _danmakuService.applyFilters(danmakus);
        setState(() {
          _rawDanmakus = danmakus;
          _filteredDanmakus = filtered;
          _hasDanmaku = filtered.isNotEmpty;
          _isLoadingDanmaku = false;
        });
        if (mounted) {
          _resetDanmakuCursor(
            Provider.of<PlayerProvider>(
                  context,
                  listen: false,
                ).player.position.inMilliseconds /
                1000.0,
            seedActive: _tabController.index == 1,
          );
        }
      }
    } catch (e) {
      Log.w(_tag, "Failed to load danmaku: $e");
      if (mounted && _currentSongId == originalId) {
        setState(() => _isLoadingDanmaku = false);
      }
    }
  }

  /// Switch to a different subtitle track
  Future<void> _switchSubtitleTrack(int index) async {
    if (_subtitleResult == null ||
        index < 0 ||
        index >= _subtitleResult!.tracks.length) {
      return;
    }

    final track = _subtitleResult!.tracks[index];

    // Load content if not cached
    if (track.cachedItems == null) {
      setState(() => _isLoadingSubtitles = true);
      await _subtitleApi.loadTrackContent(track);
    }

    final switchedItems = track.cachedItems ?? [];
    setState(() {
      _subtitleResult!.selectedIndex = index;
      _subtitles = switchedItems;
      _hasSubtitles = switchedItems.isNotEmpty;
      _currentSubtitleIndex = -1;
      _isLoadingSubtitles = false;
    });
    final currentSong =
        Provider.of<PlayerProvider>(context, listen: false).currentSong ??
        widget.song;
    if (PlatformUtils.isDesktop && currentSong != null) {
      DesktopLyricsService().syncExternalSubtitles(
        currentSong.bvid,
        currentSong.cid,
        switchedItems,
      );
    }
    if (switchedItems.isNotEmpty) {
      final pos = Provider.of<PlayerProvider>(
        context,
        listen: false,
      ).player.position;
      _calculateSubtitleIndex(pos);
      _activeSubtitleIndexNotifier.value = _currentSubtitleIndex;
      _scrollToCurrentSubtitle(animate: false);
    } else {
      _activeSubtitleIndexNotifier.value = -1;
    }
  }

  void _showSubtitleSwitcher(BuildContext context) {
    if (_subtitleResult == null || _subtitleResult!.tracks.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).subtitle_none_available)));
      return;
    }

    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).subtitle_switch_title,
      maxWidth: 440,
      maxHeight: 480,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.translate),
                    const SizedBox(width: 12),
                    Text(
                      S.of(context).subtitle_switch_title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...List.generate(_subtitleResult!.tracks.length, (index) {
                final track = _subtitleResult!.tracks[index];
                final isSelected = index == _subtitleResult!.selectedIndex;
                return ListTile(
                  leading: Icon(
                    track.type == SubtitleType.ai
                        ? Icons.smart_toy_outlined
                        : Icons.person_outline,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  title: Text(
                    track.lanDoc,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    track.typeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: track.type == SubtitleType.ai
                          ? Colors.orange
                          : Colors.green,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    _switchSubtitleTrack(index);
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showDanmakuList(BuildContext context) {
    if (_rawDanmakus.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).danmaku_none)));
      return;
    }

    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);

    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle:
          '${S.of(context).danmaku_list_title} (${_filteredDanmakus.length}/${_rawDanmakus.length})',
      maxWidth: 600,
      maxHeight: 640,
      mobileMinChildSize: 0.65,
      builder: (sheetCtx) => _DanmakuListDialogContent(
        rawDanmakus: _rawDanmakus,
        danmakuService: _danmakuService,
        mergeDuplicates: _mergeDuplicateDanmakus,
        formatDuration: _formatDuration,
        isDesktop: isDesktop,
        onSeek: (pos) {
          Navigator.pop(sheetCtx);
          playerProvider.player.seek(pos);
        },
        onOpenFilterSettings: () => _showDanmakuFilterSettings(sheetCtx),
      ),
      mobileScrollableBuilder: (sheetCtx, scrollController) =>
          _DanmakuListDialogContent(
            rawDanmakus: _rawDanmakus,
            danmakuService: _danmakuService,
            mergeDuplicates: _mergeDuplicateDanmakus,
            formatDuration: _formatDuration,
            isDesktop: isDesktop,
            scrollController: scrollController,
            onSeek: (pos) {
              Navigator.pop(sheetCtx);
              playerProvider.player.seek(pos);
            },
            onOpenFilterSettings: () => _showDanmakuFilterSettings(sheetCtx),
          ),
    );
  }

  void _showDanmakuFilterSettings(BuildContext context) {
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).danmaku_filter_title,
      maxWidth: 520,
      maxHeight: 600,
      mobileMinChildSize: 0.55,
      builder: (_) => _DanmakuFilterSettingsDialog(service: _danmakuService),
      mobileScrollableBuilder: (_, sc) => _DanmakuFilterSettingsDialog(
        service: _danmakuService,
        scrollController: sc,
      ),
    );
  }

  /// Merge duplicate danmaku content (same text at similar time)
  List<_MergedDanmaku> _mergeDuplicateDanmakus(
    List<model.DanmakuItem> danmakus,
  ) {
    final Map<String, _MergedDanmaku> merged = {};

    for (var d in danmakus) {
      final key = d.content;

      if (merged.containsKey(key)) {
        merged[key]!.count++;
        if (d.time < merged[key]!.time) {
          merged[key]!.time = d.time;
        }
      } else {
        merged[key] = _MergedDanmaku(
          content: d.content,
          time: d.time,
          count: 1,
          userHash: d.userHash,
        );
      }
    }

    final result = merged.values.toList();
    result.sort((a, b) => a.time.compareTo(b.time));
    return result;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  DanmakuItemType _mapDanmakuType(int mode) {
    if (mode == 4) return DanmakuItemType.bottom;
    if (mode == 5) return DanmakuItemType.top;
    return DanmakuItemType.scroll;
  }

  bool _hasActiveOnScreenText(
    DanmakuController controller,
    String normalizedText,
  ) {
    for (final item in controller.scrollDanmaku) {
      if (!item.expired && item.content.text.trim() == normalizedText) {
        return true;
      }
    }
    for (final item in controller.staticDanmaku) {
      if (!item.expired && item.content.text.trim() == normalizedText) {
        return true;
      }
    }
    return false;
  }

  void _syncDanmaku(Duration position) {
    final controller = _danmakuController;
    if (_filteredDanmakus.isEmpty || controller == null) return;

    final double currentSeconds = position.inMilliseconds / 1000.0;
    if (currentSeconds < _lastPositionSeconds ||
        (currentSeconds - _lastPositionSeconds).abs() > 1.5) {
      _resetDanmakuCursor(currentSeconds, seedActive: true);
      return;
    }

    int i = _lastProcessedIndex;
    final batch = <model.DanmakuItem>[];
    while (i < _filteredDanmakus.length) {
      final item = _filteredDanmakus[i];
      if (item.time > currentSeconds) break;
      if (item.time >= _lastPositionSeconds) {
        batch.add(item);
      }
      i++;
    }
    _lastProcessedIndex = i;
    _lastPositionSeconds = currentSeconds;

    if (batch.isEmpty) return;
    final mergeSame = _danmakuService.mergeSameOnScreen;
    final merged = DanmakuService.mergeBatch(batch, mergeSame: mergeSame);
    for (final entry in merged) {
      final item = entry.item;
      if (mergeSame &&
          _hasActiveOnScreenText(controller, item.content.trim())) {
        continue;
      }
      controller.addDanmaku(
        DanmakuContentItem(
          item.content,
          color: Color(item.color | 0xFF000000),
          type: _mapDanmakuType(item.mode),
          count: entry.count > 1 ? entry.count : null,
        ),
      );
    }
  }

  void _resetDanmakuCursor(
    double targetSeconds, {
    bool seedActive = false,
  }) {
    Log.v(
      _tag,
      "_resetDanmakuCursor, targetSeconds: $targetSeconds, seedActive: $seedActive",
    );
    _danmakuController?.clear();
    _lastPositionSeconds = targetSeconds;
    int newIndex = _filteredDanmakus.length;
    for (int i = 0; i < _filteredDanmakus.length; i++) {
      if (_filteredDanmakus[i].time >= targetSeconds) {
        newIndex = i;
        break;
      }
    }
    _lastProcessedIndex = newIndex;

    if (seedActive && _filteredDanmakus.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _danmakuController == null) return;
        _seedActiveDanmakus(targetSeconds);
      });
    }
  }

  /// Renders danmaku already in flight around [targetSeconds] directly at their
  /// proportional horizontal progress so switching into Danmaku mid-track or
  /// seeking never starts from an empty screen.
  void _seedActiveDanmakus(double targetSeconds) {
    final controller = _danmakuController;
    if (controller == null || _filteredDanmakus.isEmpty) return;
    final viewWidth = controller.getViewWidth();
    if (viewWidth <= 0) return;

    final double windowStart = math.max(
      0.0,
      targetSeconds - _danmakuDurationSeconds,
    );
    final active = <model.DanmakuItem>[];
    for (final d in _filteredDanmakus) {
      if (d.time > targetSeconds) break;
      if (d.time >= windowStart) {
        active.add(d);
      }
    }
    if (active.isEmpty) return;

    final mergedActive = DanmakuService.mergeBatch(
      active,
      mergeSame: _danmakuService.mergeSameOnScreen,
    );
    final capped = mergedActive.length > 45
        ? mergedActive.sublist(mergedActive.length - 45)
        : mergedActive;
    for (final entry in capped) {
      final dm = entry.item;
      final badgeCount = entry.count > 1 ? entry.count : null;
      final elapsed = targetSeconds - dm.time;
      final type = _mapDanmakuType(dm.mode);
      if (type != DanmakuItemType.scroll) {
        if (elapsed <= 4.0) {
          controller.addDanmaku(
            DanmakuContentItem(
              dm.content,
              color: Color(dm.color | 0xFF000000),
              type: type,
              count: badgeCount,
            ),
          );
        }
        continue;
      }

      final beforeCount = controller.scrollDanmaku.length;
      controller.addDanmaku(
        DanmakuContentItem(
          dm.content,
          color: Color(dm.color | 0xFF000000),
          type: DanmakuItemType.scroll,
          count: badgeCount,
        ),
      );
      if (controller.scrollDanmaku.length > beforeCount) {
        final added = controller.scrollDanmaku.last;
        final progress = (elapsed / _danmakuDurationSeconds).clamp(0.02, 0.96);
        final distance = viewWidth + added.width;
        added.xPosition = viewWidth - progress * distance;
      }
    }

    final isPlaying = Provider.of<PlayerProvider>(
      context,
      listen: false,
    ).isPlaying;
    if (isPlaying) {
      controller.resume();
    } else {
      controller.pause();
    }
  }

  bool _calculateSubtitleIndex(Duration position) {
    if (_subtitles.isEmpty) return false;
    final seconds = position.inMilliseconds / 1000.0;
    int index = -1;
    for (int i = 0; i < _subtitles.length; i++) {
      if (seconds >= _subtitles[i].from && seconds < _subtitles[i].to) {
        index = i;
        break;
      }
      if (seconds >= _subtitles[i].from) index = i;
    }

    if (index != _currentSubtitleIndex) {
      _currentSubtitleIndex = index;
      return true;
    }
    return false;
  }

  void _onSeekStart(double value) {
    Log.v(_tag, "_onSeekStart, value: $value");
    setState(() {
      _isDragging = true;
      _dragValue = value;
      _autoScroll = false;
    });
    _danmakuController?.clear();
  }

  void _onSeekUpdate(double value) => setState(() => _dragValue = value);

  void _onSeekEnd(double value) {
    Log.v(_tag, "_onSeekEnd, value: $value");
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final position = Duration(seconds: value.toInt());
    playerProvider.player.seek(position);

    if (!playerProvider.isPlaying ||
        playerProvider.player.processingState == ProcessingState.completed) {
      playerProvider.player.play();
    }

    setState(() {
      _isDragging = false;
      _autoScroll = true;
    });
    _resetDanmakuCursor(value, seedActive: _tabController.index == 1);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final playerProvider = Provider.of<PlayerProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final song = playerProvider.currentSong ?? widget.song;
    if (song == null) {
      if (_connectedLiveRoomId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _stopLiveDanmaku();
        });
      }
      return const SizedBox();
    }

    final bool isLiveMode =
        playerProvider.isLiveMode && playerProvider.currentLiveRoom != null;
    final int? liveRoomId = playerProvider.currentLiveRoom?.roomId;
    final bool isViewVisible = widget.song != null;
    final newSongId = '${song.bvid}_${song.cid}';
    final bool songChanged =
        newSongId != _currentSongId || isLiveMode != _isLiveMode;
    final bool visibilityChanged = isViewVisible != _wasViewVisible;

    if (songChanged || visibilityChanged) {
      _currentSongId = newSongId;
      _isLiveMode = isLiveMode;
      _wasViewVisible = isViewVisible;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (visibilityChanged) {
          _updateWakelock();
          if (!isViewVisible) {
            _danmakuController?.pause();
          }
        }
        if (songChanged) {
          _stopLiveDanmaku();
          _resetState();
        }
        if (isLiveMode && liveRoomId != null) {
          if (songChanged && _tabController.index == 0) {
            _tabController.animateTo(1);
          }
          if (isViewVisible) {
            _startLiveDanmaku(liveRoomId);
          } else {
            _stopLiveDanmaku();
          }
        } else if (songChanged) {
          _loadData();
        }
      });
    }

    final topPadding = MediaQuery.of(context).padding.top;
    final backgroundMode = settingsProvider.playerBackgroundMode;
    final isBlurMode =
        backgroundMode == 'gaussian_blur' || backgroundMode == 'blur';
    final isNoneMode = backgroundMode == 'none';

    final themeData = Theme.of(context);
    final isDarkMode = themeData.brightness == Brightness.dark;
    final bool useLightText = isDarkMode || isBlurMode;

    // Determine which action button to show
    final bool isOnSubtitleTab = _tabController.index == 0;

    return Theme(
      data: themeData,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isBlurMode || !isNoneMode)
            PlayerBackground(coverUrl: song.coverUrl, mode: backgroundMode)
          else
            Container(
              color: themeData.scaffoldBackgroundColor.withValues(alpha: 0.95),
            ),

          Scaffold(
            backgroundColor: Colors.transparent,
            body: GestureDetector(
              onHorizontalDragUpdate: widget.showBackButton
                  ? (details) {
                      if (details.primaryDelta! > 10) widget.onBack();
                    }
                  : null,
              onVerticalDragUpdate: widget.showBackButton
                  ? (details) {
                      if (details.primaryDelta! > 10) widget.onBack();
                    }
                  : null,
              child: Stack(
                children: [
                  Column(
                    children: [
                      SizedBox(height: topPadding + 8),
                      // Header row: back button + centered tab capsule + action button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            // Left: Back button
                            if (widget.showBackButton)
                              IconButton(
                                onPressed: widget.onBack,
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: useLightText
                                      ? Colors.white.withValues(alpha: 0.9)
                                      : themeData.iconTheme.color,
                                  size: 28,
                                ),
                                tooltip: S.of(context).common_retract,
                              )
                            else
                              const SizedBox(width: 40),
                            // Center: Tab capsule (expanded to take remaining space)
                            Expanded(
                              child: Center(
                                child: Container(
                                  width: 200,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: useLightText
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.black.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: TabBar(
                                    controller: _tabController,
                                    indicator: BoxDecoration(
                                      color: themeData.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    labelColor: themeData.colorScheme.onPrimary,
                                    unselectedLabelColor: useLightText
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : Colors.black54,
                                    dividerColor: Colors.transparent,
                                    tabs: [
                                      Tab(
                                        text: S.of(context).common_ai_subtitle,
                                      ),
                                      Tab(text: S.of(context).common_danmuku),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Right: Action button + filter settings on Danmaku tab
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!isOnSubtitleTab && !isLiveMode)
                                  IconButton(
                                    onPressed: () =>
                                        _showDanmakuFilterSettings(context),
                                    icon: Icon(
                                      Icons.filter_alt_outlined,
                                      color: useLightText
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : Colors.black54,
                                    ),
                                    tooltip: S.of(context).danmaku_filter_settings,
                                  ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: IconButton(
                                    key: ValueKey(
                                      '${isOnSubtitleTab}_$isLiveMode',
                                    ),
                                    onPressed: (isLiveMode && isOnSubtitleTab)
                                        ? null
                                        : () {
                                            if (isOnSubtitleTab) {
                                              _showSubtitleSwitcher(context);
                                            } else if (isLiveMode) {
                                              _showLiveDanmakuList(context);
                                            } else {
                                              _showDanmakuList(context);
                                            }
                                          },
                                    icon: Icon(
                                      isOnSubtitleTab
                                          ? Icons.translate
                                          : Icons.list,
                                      color: (isLiveMode && isOnSubtitleTab)
                                          ? themeData.disabledColor
                                          : (useLightText
                                                ? Colors.white.withValues(
                                                    alpha: 0.9,
                                                  )
                                                : Colors.black54),
                                    ),
                                    tooltip: isOnSubtitleTab
                                        ? S.of(context).subtitle_switch_title
                                        : S.of(context).danmaku_list_title,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _KeepAliveWrapper(
                              child: ValueListenableBuilder<int>(
                                valueListenable: _activeSubtitleIndexNotifier,
                                builder: (context, _, _) {
                                  return _buildLyricsView(song, themeData);
                                },
                              ),
                            ),
                            _DanmakuPage(
                              isLoading: _isLoadingDanmaku && !isLiveMode,
                              hasDanmaku: isLiveMode || _hasDanmaku,
                              isLiveMode: isLiveMode,
                              isWaitingLiveMessages:
                                  isLiveMode && _liveMessages.isEmpty,
                              screenKey: ValueKey(
                                isLiveMode
                                    ? 'live_${liveRoomId ?? 0}'
                                    : 'danmaku_${song.bvid}_${song.cid}',
                              ),
                              option: _buildDanmakuOption(),
                              onControllerCreated: (controller) {
                                _danmakuController = controller;
                                if (!isLiveMode && _filteredDanmakus.isNotEmpty) {
                                  WidgetsBinding.instance.addPostFrameCallback(
                                    (_) {
                                      if (!mounted) return;
                                      final posSec =
                                          playerProvider
                                              .player
                                              .position
                                              .inMilliseconds /
                                          1000.0;
                                      _resetDanmakuCursor(
                                        posSec,
                                        seedActive: true,
                                      );
                                    },
                                  );
                                }
                              },
                              textColor: useLightText
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ],
                        ),
                      ),

                      if (widget.showControls)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 48.0, top: 24.0),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: RepaintBoundary(
                              child: StreamBuilder<Duration?>(
                                stream: playerProvider.player.durationStream,
                                builder: (context, durSnapshot) {
                                  final duration =
                                      durSnapshot.data ?? Duration.zero;
                                  return StreamBuilder<Duration>(
                                    stream:
                                        playerProvider.coarsePositionStream,
                                    initialData:
                                        playerProvider.player.position,
                                    builder: (context, posSnapshot) {
                                      final position =
                                          posSnapshot.data ?? Duration.zero;
                                      return PlayerControls(
                                        isPlaying: playerProvider.isPlaying,
                                        isLoading:
                                            !playerProvider.hasLiveError &&
                                            (playerProvider.isLiveLoading ||
                                                playerProvider
                                                        .player
                                                        .processingState ==
                                                    ProcessingState.buffering ||
                                                playerProvider
                                                        .player
                                                        .processingState ==
                                                    ProcessingState.loading),
                                        isLiveMode: isLiveMode,
                                        duration: duration,
                                        position: _isDragging
                                            ? Duration(
                                                seconds: _dragValue.toInt(),
                                              )
                                            : position,
                                        loopMode: playerProvider.playMode,
                                        onSeek: isLiveMode ? null : _onSeekEnd,
                                        onSeekStart:
                                            isLiveMode ? null : _onSeekStart,
                                        onSeekUpdate:
                                            isLiveMode ? null : _onSeekUpdate,
                                        onPlayPause:
                                            playerProvider.togglePlayPause,
                                        onNext:
                                            (!isLiveMode &&
                                                playerProvider.hasNext)
                                            ? () => playerProvider.playNext()
                                            : null,
                                        onPrevious:
                                            (!isLiveMode &&
                                                playerProvider.hasPrevious)
                                            ? () =>
                                                  playerProvider.playPrevious()
                                            : null,
                                        onShuffle: isLiveMode
                                            ? null
                                            : playerProvider.togglePlayMode,
                                        onPlaylist: isLiveMode
                                            ? null
                                            : widget.onPlaylist,
                                        onLyrics: widget.onBack,
                                        hideExtraControls: false,
                                        showLyricsButtonOnly: true,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLyricsView(Song song, ThemeData theme) {
    if (_isLoadingSubtitles) {
      return Center(
        child: CircularProgressIndicator(color: theme.colorScheme.primary),
      );
    }
    final baseTextStyle = theme.textTheme.bodyLarge?.copyWith(
      color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.9),
    );
    final highlightColor = theme.colorScheme.primary;
    final normalColor = theme.textTheme.bodyLarge?.color?.withValues(
      alpha: 0.6,
    );

    if (!_hasSubtitles) {
      if (song.lyrics.isNotEmpty) {
        return Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(32),
            child: Text(
              song.lyrics,
              textAlign: TextAlign.center,
              style: baseTextStyle?.copyWith(height: 1.8, fontSize: 18),
            ),
          ),
        );
      }
      return Center(
        child: Text(
          _subtitleRequiresLogin
              ? '${S.of(context).common_no_lyrics}（${S.of(context).weight_video_detail_please_login_first}）'
              : S.of(context).common_no_lyrics,
          textAlign: TextAlign.center,
          style: baseTextStyle,
        ),
      );
    }

    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (notification.direction != ScrollDirection.idle) {
          _autoScroll = false;
          _resumeAutoScrollTimer?.cancel();
          _resumeAutoScrollTimer = Timer(const Duration(seconds: 4), () {
            if (!mounted) return;
            _autoScroll = true;
            _scrollToCurrentSubtitle(animate: true);
          });
        }
        return false;
      },
      child: ScrollablePositionedList.builder(
        key: ValueKey(_subtitles),
        itemCount: _subtitles.length + 2,
        itemScrollController: _itemScrollController,
        itemPositionsListener: _itemPositionsListener,
        initialScrollIndex:
            (_currentSubtitleIndex > -1 &&
                _currentSubtitleIndex < _subtitles.length)
            ? _currentSubtitleIndex + 1
            : 0,
        physics: const ClampingScrollPhysics(),
        itemBuilder: (context, index) {
          if (index == 0 || index == _subtitles.length + 1) {
            return SizedBox(height: MediaQuery.of(context).size.height * 0.4);
          }
          final subtitleIndex = index - 1;
          final subtitle = _subtitles[subtitleIndex];
          final isActive = subtitleIndex == _currentSubtitleIndex;

          return GestureDetector(
            onTap: () {
              Provider.of<PlayerProvider>(context, listen: false).player.seek(
                Duration(milliseconds: (subtitle.from * 1000).toInt()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
              alignment: Alignment.center,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: isActive ? 24 : 18,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? highlightColor : normalColor,
                  height: 1.5,
                ),
                child: Text(subtitle.content, textAlign: TextAlign.center),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;

  const _KeepAliveWrapper({required this.child});

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _DanmakuPage extends StatefulWidget {
  final bool isLoading;
  final bool hasDanmaku;
  final bool isLiveMode;
  final bool isWaitingLiveMessages;
  final Key screenKey;
  final DanmakuOption option;
  final Function(DanmakuController) onControllerCreated;
  final Color textColor;

  const _DanmakuPage({
    required this.isLoading,
    required this.hasDanmaku,
    required this.isLiveMode,
    required this.isWaitingLiveMessages,
    required this.screenKey,
    required this.option,
    required this.onControllerCreated,
    required this.textColor,
  });

  @override
  State<_DanmakuPage> createState() => _DanmakuPageState();
}

class _DanmakuPageState extends State<_DanmakuPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    Log.v(_tag, "build _DanmakuPage");
    super.build(context);
    if (widget.isLoading) {
      return Center(
        child: Text(
          S.of(context).weight_player_loading_danmuku,
          style: TextStyle(color: widget.textColor),
        ),
      );
    }
    if (!widget.hasDanmaku) {
      return Center(
        child: Text(
          S.of(context).weight_player_no_danmuku,
          style: TextStyle(color: widget.textColor),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 72.0),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.isLiveMode && widget.isWaitingLiveMessages)
            Center(
              child: Text(
                S.of(context).weight_player_no_danmuku,
                style: TextStyle(
                  color: widget.textColor.withValues(alpha: 0.45),
                ),
              ),
            ),
          DanmakuScreen(
            key: widget.screenKey,
            createdController: widget.onControllerCreated,
            option: widget.option,
          ),
        ],
      ),
    );
  }
}

class _DanmakuListDialogContent extends StatefulWidget {
  final List<model.DanmakuItem> rawDanmakus;
  final DanmakuService danmakuService;
  final List<_MergedDanmaku> Function(List<model.DanmakuItem>) mergeDuplicates;
  final String Function(Duration) formatDuration;
  final bool isDesktop;
  final ScrollController? scrollController;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onOpenFilterSettings;

  const _DanmakuListDialogContent({
    required this.rawDanmakus,
    required this.danmakuService,
    required this.mergeDuplicates,
    required this.formatDuration,
    required this.isDesktop,
    this.scrollController,
    required this.onSeek,
    required this.onOpenFilterSettings,
  });

  @override
  State<_DanmakuListDialogContent> createState() =>
      _DanmakuListDialogContentState();
}

class _DanmakuListDialogContentState extends State<_DanmakuListDialogContent> {
  final TextEditingController _searchController = TextEditingController();
  bool _mergeRepeated = true;

  @override
  void initState() {
    super.initState();
    widget.danmakuService.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    widget.danmakuService.removeListener(_onFilterChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final filtered = widget.danmakuService.applyFilters(widget.rawDanmakus);
    final query = _searchController.text.trim().toLowerCase();
    final List<_MergedDanmaku> rows = _mergeRepeated
        ? widget.mergeDuplicates(filtered)
        : filtered
              .map(
                (d) => _MergedDanmaku(
                  content: d.content,
                  time: d.time,
                  count: 1,
                  userHash: d.userHash,
                ),
              )
              .toList();
    final displayRows = query.isEmpty
        ? rows
        : rows.where((r) => r.content.toLowerCase().contains(query)).toList();

    Widget buildBody(ScrollController? scrollController) {
      return Column(
        children: [
          if (!widget.isDesktop) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.list),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${l10n.danmaku_list_title} (${filtered.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.danmaku_search_hint,
                      prefixIcon: const Icon(Icons.search, size: 18),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l10n.danmaku_merge_duplicates,
                  icon: Icon(
                    _mergeRepeated
                        ? Icons.compress_rounded
                        : Icons.view_headline_rounded,
                    color: _mergeRepeated
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _mergeRepeated = !_mergeRepeated),
                ),
                IconButton(
                  tooltip: l10n.danmaku_filter_settings,
                  icon: const Icon(Icons.filter_alt_outlined, size: 20),
                  onPressed: widget.onOpenFilterSettings,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: displayRows.isEmpty
                ? Center(
                    child: Text(
                      l10n.danmaku_no_match,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : Scrollbar(
                    controller: scrollController,
                    thumbVisibility: widget.isDesktop,
                    interactive: true,
                    thickness: 6,
                    radius: const Radius.circular(3),
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: displayRows.length,
                      itemBuilder: (context, index) {
                        final item = displayRows[index];
                        final time = Duration(
                          milliseconds: (item.time * 1000).toInt(),
                        );
                        final timeStr = widget.formatDuration(time);

                        return ListTile(
                          dense: true,
                          leading: Text(
                            timeStr,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (item.count > 1) ...[
                                const SizedBox(width: 8),
                                Text(
                                  'x${item.count}',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          trailing: LiquidGlassPopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz, size: 18),
                            compact: true,
                            onSelected: (val) async {
                              if (val == 'block_text') {
                                await widget.danmakuService.addBlockedKeyword(
                                  item.content,
                                );
                              } else if (val == 'block_user' &&
                                  item.userHash.isNotEmpty) {
                                await widget.danmakuService.addBlockedUser(
                                  item.userHash,
                                );
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'block_text',
                                child: Text(l10n.danmaku_block_text),
                              ),
                              if (item.userHash.isNotEmpty)
                                PopupMenuItem(
                                  value: 'block_user',
                                  child: Text(l10n.danmaku_block_sender),
                                ),
                            ],
                          ),
                          onTap: () => widget.onSeek(time),
                        );
                      },
                    ),
                  ),
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: buildBody(widget.scrollController),
    );
  }
}

class _DanmakuFilterSettingsDialog extends StatefulWidget {
  final DanmakuService service;
  final ScrollController? scrollController;

  const _DanmakuFilterSettingsDialog({
    required this.service,
    this.scrollController,
  });

  @override
  State<_DanmakuFilterSettingsDialog> createState() =>
      _DanmakuFilterSettingsDialogState();
}

class _DanmakuFilterSettingsDialogState
    extends State<_DanmakuFilterSettingsDialog> {
  final TextEditingController _keywordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.service.removeListener(_refresh);
    _keywordController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _addKeyword() async {
    final kw = _keywordController.text.trim();
    if (kw.isEmpty) return;
    _keywordController.clear();
    await widget.service.addBlockedKeyword(kw);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    final l10n = S.of(context);
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);
    final cloudTotal =
        s.cloudKeywords.length + s.cloudRegexes.length + s.cloudUsers.length;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          controller: widget.scrollController,
          padding: EdgeInsets.fromLTRB(
            16,
            isDesktop ? 16 : 4,
            16,
            16 + bottomInset,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isDesktop) ...[
                Row(
                  children: [
                    const Icon(Icons.filter_alt_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      l10n.danmaku_filter_title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
              ],
              LiquidGlassSwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.danmaku_merge_on_screen),
                subtitle: Text(l10n.danmaku_merge_on_screen_desc),
                value: s.mergeSameOnScreen,
                onChanged: s.setMergeSameOnScreen,
              ),
              LiquidGlassSwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.danmaku_sync_cloud),
                subtitle: Text(
                  cloudTotal > 0
                      ? l10n.danmaku_sync_cloud_count(cloudTotal)
                      : l10n.danmaku_sync_cloud_desc,
                ),
                value: s.enableCloudSync,
                onChanged: s.setEnableCloudSync,
              ),
            Align(
              alignment: Alignment.centerRight,
              child: LiquidGlassActionButton.outlined(
                onPressed: s.isSyncingCloud
                    ? null
                    : () async {
                        final ok = await s.syncCloudFilters(force: true);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? l10n.danmaku_sync_cloud_done
                                  : l10n.danmaku_sync_cloud_login_required,
                            ),
                          ),
                        );
                      },
                icon: s.isSyncingCloud
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync, size: 16),
                label: Text(l10n.danmaku_sync_cloud_now),
              ),
            ),
            const Divider(height: 20),
            Builder(
              builder: (context) {
                final bool isGlass = AppTheme.isLiquidGlass(context);
                Widget buildTypeChip(
                  String label,
                  bool selected,
                  ValueChanged<bool> onSelect,
                ) {
                  if (isGlass) {
                    return LiquidGlassPill(
                      selected: selected,
                      onTap: () => onSelect(!selected),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            const Icon(Icons.check_rounded, size: 15),
                            const SizedBox(width: 4),
                          ],
                          Text(label, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    );
                  }
                  return FilterChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: onSelect,
                  );
                }

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    buildTypeChip(
                      l10n.danmaku_block_scroll,
                      s.blockScroll,
                      (v) => s.setTypeFilter(scroll: v),
                    ),
                    buildTypeChip(
                      l10n.danmaku_block_top,
                      s.blockTop,
                      (v) => s.setTypeFilter(top: v),
                    ),
                    buildTypeChip(
                      l10n.danmaku_block_bottom,
                      s.blockBottom,
                      (v) => s.setTypeFilter(bottom: v),
                    ),
                    buildTypeChip(
                      l10n.danmaku_block_color,
                      s.blockColor,
                      (v) => s.setTypeFilter(color: v),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _keywordController,
                    onSubmitted: (_) => _addKeyword(),
                    decoration: InputDecoration(
                      labelText: l10n.danmaku_add_keyword_hint,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                LiquidGlassActionButton.primary(
                  onPressed: _addKeyword,
                  label: Text(l10n.common_add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (s.localKeywords.isNotEmpty) ...[
              Text(
                l10n.danmaku_local_keywords,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 110),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: s.localKeywords
                        .map(
                          (kw) => InputChip(
                            label: Text(kw),
                            onDeleted: () => s.removeBlockedKeyword(kw),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
            if (s.localUsers.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                l10n.danmaku_blocked_senders_count(s.localUsers.length),
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: s.localUsers
                    .map(
                      (u) => InputChip(
                        label: Text(u),
                        onDeleted: () => s.removeBlockedUser(u),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    ),
    );
  }
}
