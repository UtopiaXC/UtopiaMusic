import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/video/discover.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/pages/main/discover/fragments/feed_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/history_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/live_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/recommend_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/subscribe_fragment.dart';
import 'package:utopia_music/pages/search/search_page.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/cached_cover_image.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/fluent/fluent_horizontal_scroller.dart';
import 'package:utopia_music/widgets/song_list/song_list.dart';
import 'package:utopia_music/widgets/video/video_detail.dart';

enum MusicDiscoverSection {
  curated,
  hot,
  newMusic,
  podcasts,
  biliRecommend,
  biliFeed,
  biliHistory,
  biliSubscribe,
  biliLive,
}

class MusicPlayerDiscoverPage extends StatefulWidget {
  final Function(Song) onSongSelected;
  final bool showHeader;
  final MusicDiscoverSection? externalSection;
  final ValueChanged<MusicDiscoverSection>? onSectionChanged;

  const MusicPlayerDiscoverPage({
    super.key,
    required this.onSongSelected,
    this.showHeader = true,
    this.externalSection,
    this.onSectionChanged,
  });

  @override
  State<MusicPlayerDiscoverPage> createState() =>
      MusicPlayerDiscoverPageState();
}

class MusicPlayerDiscoverPageState extends State<MusicPlayerDiscoverPage>
    with TickerProviderStateMixin {
  late final TabController _topTabController;
  late final TabController _biliChannelTabController;

  final List<ScrollController> _biliScrollControllers = List.generate(
    5,
    (_) => ScrollController(),
  );
  final List<GlobalKey<RefreshIndicatorState>> _biliRefreshKeys = List.generate(
    5,
    (_) => GlobalKey<RefreshIndicatorState>(),
  );
  final List<GlobalKey<RefreshIndicatorState>> _musicRefreshKeys =
      List.generate(4, (_) => GlobalKey<RefreshIndicatorState>());

  final ScrollController _homeScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final initial = widget.externalSection ?? MusicDiscoverSection.curated;
    final (topIdx, biliIdx) = _indicesForSection(initial);
    _topTabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: topIdx,
    );
    _biliChannelTabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: biliIdx,
    );
    _topTabController.addListener(_notifySectionChanged);
    _biliChannelTabController.addListener(_notifySectionChanged);
  }

  (int, int) _indicesForSection(MusicDiscoverSection section) {
    switch (section) {
      case MusicDiscoverSection.curated:
        return (0, 0);
      case MusicDiscoverSection.hot:
        return (1, 0);
      case MusicDiscoverSection.newMusic:
        return (2, 0);
      case MusicDiscoverSection.podcasts:
        return (3, 0);
      case MusicDiscoverSection.biliRecommend:
        return (4, 0);
      case MusicDiscoverSection.biliFeed:
        return (4, 1);
      case MusicDiscoverSection.biliHistory:
        return (4, 2);
      case MusicDiscoverSection.biliSubscribe:
        return (4, 3);
      case MusicDiscoverSection.biliLive:
        return (4, 4);
    }
  }

  MusicDiscoverSection get currentSection {
    switch (_topTabController.index) {
      case 0:
        return MusicDiscoverSection.curated;
      case 1:
        return MusicDiscoverSection.hot;
      case 2:
        return MusicDiscoverSection.newMusic;
      case 3:
        return MusicDiscoverSection.podcasts;
      case 4:
        switch (_biliChannelTabController.index) {
          case 0:
            return MusicDiscoverSection.biliRecommend;
          case 1:
            return MusicDiscoverSection.biliFeed;
          case 2:
            return MusicDiscoverSection.biliHistory;
          case 3:
            return MusicDiscoverSection.biliSubscribe;
          case 4:
            return MusicDiscoverSection.biliLive;
        }
    }
    return MusicDiscoverSection.curated;
  }

  void _notifySectionChanged() {
    if (!_topTabController.indexIsChanging &&
        !_biliChannelTabController.indexIsChanging) {
      widget.onSectionChanged?.call(currentSection);
    }
  }

  void selectSection(MusicDiscoverSection section) {
    final (topIdx, biliIdx) = _indicesForSection(section);
    if (_topTabController.index != topIdx) {
      _topTabController.animateTo(topIdx);
    }
    if (topIdx == 4 && _biliChannelTabController.index != biliIdx) {
      _biliChannelTabController.animateTo(biliIdx);
    }
    widget.onSectionChanged?.call(section);
  }

  @override
  void didUpdateWidget(covariant MusicPlayerDiscoverPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalSection != null &&
        widget.externalSection != oldWidget.externalSection &&
        widget.externalSection != currentSection) {
      final (topIdx, biliIdx) = _indicesForSection(widget.externalSection!);
      _topTabController.animateTo(topIdx);
      if (topIdx == 4) {
        _biliChannelTabController.animateTo(biliIdx);
      }
    }
  }

  @override
  void dispose() {
    _topTabController.removeListener(_notifySectionChanged);
    _biliChannelTabController.removeListener(_notifySectionChanged);
    _topTabController.dispose();
    _biliChannelTabController.dispose();
    _homeScrollController.dispose();
    for (final c in _biliScrollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> refreshCurrent() async {
    final topIdx = _topTabController.index;
    if (topIdx >= 0 && topIdx < _musicRefreshKeys.length) {
      await _musicRefreshKeys[topIdx].currentState?.show();
    } else if (topIdx == 4) {
      final subIdx = _biliChannelTabController.index;
      if (subIdx >= 0 && subIdx < _biliRefreshKeys.length) {
        await _biliRefreshKeys[subIdx].currentState?.show();
      }
    }
  }

  void handleBottomTabReselect() {
    if (_topTabController.index == 0 && _homeScrollController.hasClients) {
      _homeScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else if (_topTabController.index == 4) {
      final subIdx = _biliChannelTabController.index;
      final ctrl = _biliScrollControllers[subIdx];
      if (ctrl.hasClients && ctrl.offset > 0) {
        ctrl.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      } else {
        _biliRefreshKeys[subIdx].currentState?.show();
      }
    }
  }

  void _jumpToTopTab(int index) {
    _topTabController.animateTo(index);
    widget.onSectionChanged?.call(currentSection);
  }

  void _openBiliSubChannel(int subIndex) {
    _topTabController.animateTo(4);
    _biliChannelTabController.animateTo(subIndex);
    widget.onSectionChanged?.call(currentSection);
  }

  void _openSearchPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SearchPage(onSongSelected: widget.onSongSelected),
      ),
    );
  }

  void _playQueue(List<Song> list, Song initial) {
    if (list.isEmpty) return;
    final playerProvider = context.read<PlayerProvider>();
    final shouldExpand = playerProvider.currentSong == null;
    playerProvider.setPlaylistAndPlay(list, initial);
    if (shouldExpand) {
      playerProvider.expandPlayer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = S.of(context);
    final isLiquidGlass = AppTheme.isLiquidGlass(context);

    final topTabLabels = [
      l10n.discover_tab_for_you,
      l10n.discover_tab_hot,
      l10n.discover_tab_new,
      l10n.discover_tab_podcasts,
      l10n.discover_tab_channels,
    ];

    final topBar = isLiquidGlass
        ? Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: lge.LiquidGlassBatch(
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedBuilder(
                      animation:
                          _topTabController.animation ?? _topTabController,
                      builder: (context, _) {
                        final int activeIdx =
                            (_topTabController.animation?.value ??
                                    _topTabController.index.toDouble())
                                .round()
                                .clamp(0, topTabLabels.length - 1);
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: List.generate(topTabLabels.length, (i) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: i < topTabLabels.length - 1 ? 8 : 0,
                                ),
                                child: LiquidGlassPill(
                                  height: 38,
                                  selected: activeIdx == i,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 8,
                                  ),
                                  onTap: () => _jumpToTopTab(i),
                                  child: Text(
                                    topTabLabels[i],
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  LiquidGlassIconButton(
                    size: 40,
                    onPressed: _openSearchPage,
                    icon: const Icon(Icons.search_rounded, size: 20),
                    tooltip: S.of(context).pages_search_hint_search_input,
                  ),
                ],
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: TabBar(
                    controller: _topTabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    dividerColor: Colors.transparent,
                    labelColor: colorScheme.onSurface,
                    unselectedLabelColor: colorScheme.onSurfaceVariant,
                    labelStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    indicator: UnderlineTabIndicator(
                      borderSide: BorderSide(
                        width: 3,
                        color: colorScheme.primary,
                      ),
                      borderRadius: BorderRadius.circular(2),
                      insets: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 12),
                    splashFactory: NoSplash.splashFactory,
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                    tabs: topTabLabels.map((label) => Tab(text: label)).toList(),
                  ),
                ),
                if (widget.showHeader)
                  LiquidGlassIconButton(
                    onPressed: _openSearchPage,
                    icon: const Icon(Icons.search_rounded),
                    tooltip: S.of(context).pages_search_hint_search_input,
                  ),
              ],
            ),
          );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          if (widget.showHeader) topBar,
          Expanded(
            child: TabBarView(
              controller: _topTabController,
              physics: widget.showHeader
                  ? null
                  : const NeverScrollableScrollPhysics(),
              children: [
                _CuratedHomeTab(
                  refreshIndicatorKey: _musicRefreshKeys[0],
                  scrollController: _homeScrollController,
                  onJumpToTab: _jumpToTopTab,
                  onOpenBiliChannel: _openBiliSubChannel,
                  onPlayQueue: _playQueue,
                ),
                _HotMusicTab(
                  refreshIndicatorKey: _musicRefreshKeys[1],
                  onPlayQueue: _playQueue,
                ),
                _NewMusicTab(
                  refreshIndicatorKey: _musicRefreshKeys[2],
                  onPlayQueue: _playQueue,
                ),
                _PodcastTab(
                  refreshIndicatorKey: _musicRefreshKeys[3],
                  onPlayQueue: _playQueue,
                ),
                _BiliChannelsTab(
                  tabController: _biliChannelTabController,
                  scrollControllers: _biliScrollControllers,
                  refreshKeys: _biliRefreshKeys,
                  onSongSelected: widget.onSongSelected,
                  showSubTabs: widget.showHeader,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab 1: NetEase Cloud Music mobile-style curated overview.
class _CuratedHomeTab extends StatefulWidget {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final ScrollController scrollController;
  final ValueChanged<int> onJumpToTab;
  final ValueChanged<int> onOpenBiliChannel;
  final void Function(List<Song>, Song) onPlayQueue;

  const _CuratedHomeTab({
    required this.refreshIndicatorKey,
    required this.scrollController,
    required this.onJumpToTab,
    required this.onOpenBiliChannel,
    required this.onPlayQueue,
  });

  @override
  State<_CuratedHomeTab> createState() => _CuratedHomeTabState();
}

class _CuratedHomeTabState extends State<_CuratedHomeTab>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  final SearchApi _searchApi = SearchApi();
  final ScrollController _heroScrollController = ScrollController();
  final ScrollController _channelsScrollController = ScrollController();
  final ScrollController _podcastsScrollController = ScrollController();

  List<Song> _hotSongs = [];
  List<Song> _newSongs = [];
  List<Song> _musicRegionSongs = [];
  List<Song> _podcastSongs = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _heroScrollController.dispose();
    _channelsScrollController.dispose();
    _podcastsScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    if (mounted && _hotSongs.isEmpty) {
      setState(() => _isLoading = true);
    }
    try {
      final results = await Future.wait([
        _videoApi.getHotMusicRank(context, pn: 1, ps: 18),
        _videoApi.getNewMusic(context),
        _videoApi.getRegionFeedRcmd(context, fromRegion: 1003, requestCnt: 15),
        _searchApi.searchVideos(
          context,
          '播客 音频',
          page: 1,
          order: 'totalrank',
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _hotSongs = results[0];
        _newSongs = results[1];
        _musicRegionSongs = results[2];
        _podcastSongs = results[3];
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Song> get _combinedNewAndMusic {
    final seen = <String>{};
    final combined = <Song>[];
    for (final s in [..._newSongs, ..._musicRegionSongs]) {
      if (seen.add(s.bvid)) combined.add(s);
    }
    return combined;
  }

  String _formatViews(BuildContext context, int? views) {
    final l10n = S.of(context);
    if (views == null || views <= 0) return l10n.discover_featured;
    if (views >= 10000) {
      return l10n.discover_views_ten_thousand((views / 10000).toStringAsFixed(1));
    }
    return l10n.discover_views_count(views);
  }

  void _openSongDetail(
    BuildContext context,
    Song song, {
    List<Song>? contextList,
  }) {
    if (song.bvid.isEmpty) return;
    showVideoDetailSheet(
      context,
      bvid: song.bvid,
      title: song.title,
      contextList: contextList,
      mobileSimplified: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = S.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading &&
        _hotSongs.isEmpty &&
        _newSongs.isEmpty &&
        _musicRegionSongs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final newAndMusic = _combinedNewAndMusic;

    return RefreshIndicator(
      key: widget.refreshIndicatorKey,
      onRefresh: _loadAll,
      child: ListView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 10, bottom: 130),
        children: [
          // 1. Hero vertical cards carousel (NetEase top style)
          SizedBox(
            height: 184,
            child: DesktopHorizontalScroller(
              controller: _heroScrollController,
              child: ListView(
                controller: _heroScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                _HeroCard(
                  title: l10n.discover_section_hot_title,
                  subtitle: l10n.discover_section_hot_subtitle,
                  coverUrl: _hotSongs.isNotEmpty ? _hotSongs.first.coverUrl : '',
                  gradientColors: const [Color(0xFF9E1F28), Color(0xFF3E0D12)],
                  onTap: () {
                    if (_hotSongs.isNotEmpty) {
                      widget.onPlayQueue(_hotSongs, _hotSongs.first);
                    } else {
                      widget.onJumpToTab(1);
                    }
                  },
                ),
                const SizedBox(width: 12),
                _HeroCard(
                  title: l10n.discover_section_roam_title,
                  subtitle: l10n.discover_section_roam_subtitle,
                  coverUrl: newAndMusic.isNotEmpty
                      ? newAndMusic.first.coverUrl
                      : '',
                  gradientColors: const [Color(0xFF1A56B0), Color(0xFF0A214A)],
                  onTap: () {
                    if (newAndMusic.isNotEmpty) {
                      widget.onPlayQueue(newAndMusic, newAndMusic.first);
                    } else {
                      widget.onJumpToTab(2);
                    }
                  },
                ),
                const SizedBox(width: 12),
                _HeroCard(
                  title: l10n.discover_featured_podcasts,
                  subtitle: l10n.discover_section_podcasts_subtitle,
                  coverUrl: _podcastSongs.isNotEmpty
                      ? _podcastSongs.first.coverUrl
                      : '',
                  gradientColors: const [Color(0xFF4D2E91), Color(0xFF1F113F)],
                  onTap: () => widget.onJumpToTab(3),
                ),
                const SizedBox(width: 12),
                _HeroCard(
                  title: l10n.discover_section_bili_feed_title,
                  subtitle: l10n.discover_section_bili_feed_subtitle,
                  coverUrl: _musicRegionSongs.length > 1
                      ? _musicRegionSongs[1].coverUrl
                      : '',
                  gradientColors: const [Color(0xFF1B6E59), Color(0xFF0C2E25)],
                  onTap: () => widget.onOpenBiliChannel(0),
                ),
              ],
            ),
            ),
          ),

          // 2. Hot Music 3-row horizontal paged carousel
          if (_hotSongs.isNotEmpty) ...[
            _SectionHeader(
              title: l10n.discover_section_hot_title,
              onTap: () => widget.onJumpToTab(1),
            ),
            _ThreeRowTrackCarousel(
              songs: _hotSongs.take(12).toList(),
              badgeBuilder: (s) => _formatViews(context, s.viewCount),
              onPlaySong: (song) => widget.onPlayQueue(_hotSongs, song),
              onOpenDetail: (song) =>
                  _openSongDetail(context, song, contextList: _hotSongs),
            ),
          ],

          // 3. New Music & Music Zone 3-row horizontal paged carousel
          if (newAndMusic.isNotEmpty) ...[
            _SectionHeader(
              title: l10n.discover_section_new_zone,
              onTap: () => widget.onJumpToTab(2),
            ),
            _ThreeRowTrackCarousel(
              songs: newAndMusic.take(12).toList(),
              badgeBuilder: (_) => l10n.discover_badge_music_pick,
              badgeColor: colorScheme.primary,
              onPlaySong: (song) => widget.onPlayQueue(newAndMusic, song),
              onOpenDetail: (song) =>
                  _openSongDetail(context, song, contextList: newAndMusic),
            ),
          ],

          // 4. Integrated Bilibili Channels (harmonious "最近常听"-style quick row)
          _SectionHeader(
            title: l10n.discover_tab_channels,
            onTap: () => widget.onJumpToTab(4),
          ),
          SizedBox(
            height: 112,
            child: DesktopHorizontalScroller(
              controller: _channelsScrollController,
              child: ListView(
                controller: _channelsScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                _BiliChannelCard(
                  title: S.of(context).pages_discover_category_recommend,
                  icon: Icons.explore_rounded,
                  colors: const [Color(0xFF7B61FF), Color(0xFF5338D4)],
                  onTap: () => widget.onOpenBiliChannel(0),
                ),
                const SizedBox(width: 10),
                _BiliChannelCard(
                  title: S.of(context).pages_discover_category_feed,
                  icon: Icons.dynamic_feed_rounded,
                  colors: const [Color(0xFF009688), Color(0xFF00695C)],
                  onTap: () => widget.onOpenBiliChannel(1),
                ),
                const SizedBox(width: 10),
                _BiliChannelCard(
                  title: S.of(context).pages_discover_category_history,
                  icon: Icons.history_rounded,
                  colors: const [Color(0xFF3F51B5), Color(0xFF283593)],
                  onTap: () => widget.onOpenBiliChannel(2),
                ),
                const SizedBox(width: 10),
                _BiliChannelCard(
                  title: S.of(context).pages_discover_category_subscribe,
                  icon: Icons.people_alt_rounded,
                  colors: const [Color(0xFFE65100), Color(0xFFBF360C)],
                  onTap: () => widget.onOpenBiliChannel(3),
                ),
                const SizedBox(width: 10),
                _BiliChannelCard(
                  title: S.of(context).pages_discover_category_live,
                  icon: Icons.podcasts_rounded,
                  colors: const [Color(0xFFD81B60), Color(0xFF880E4F)],
                  onTap: () => widget.onOpenBiliChannel(4),
                ),
              ],
            ),
            ),
          ),

          // 5. Podcasts horizontal cover cards (NetEase "推荐歌单" style)
          if (_podcastSongs.isNotEmpty) ...[
            _SectionHeader(
              title: l10n.discover_featured_podcasts,
              onTap: () => widget.onJumpToTab(3),
            ),
            SizedBox(
              height: 172,
              child: DesktopHorizontalScroller(
                controller: _podcastsScrollController,
                child: ListView.separated(
                  controller: _podcastsScrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _podcastSongs.take(10).length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final song = _podcastSongs[index];
                    return GestureDetector(
                      onTap: () => _openSongDetail(
                        context,
                        song,
                        contextList: _podcastSongs,
                      ),
                      child: SizedBox(
                        width: 116,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                CachedCoverImage.medium(
                                  imageUrl: song.coverUrl,
                                  size: 116,
                                  borderRadius: BorderRadius.circular(12),
                                  placeholderColor:
                                      colorScheme.surfaceContainerHighest,
                                ),
                                Positioned(
                                  right: 6,
                                  bottom: 6,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () =>
                                        widget.onPlayQueue(_podcastSongs, song),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.45,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              song.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String coverUrl;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.coverUrl,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 138,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (coverUrl.isNotEmpty)
              CachedCoverImage.medium(
                imageUrl: coverUrl,
                size: 184,
                borderRadius: BorderRadius.zero,
                placeholderColor: gradientColors.first,
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.08),
                    gradientColors.last.withValues(alpha: 0.88),
                  ],
                  stops: const [0.35, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SectionHeader({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreeRowTrackCarousel extends StatefulWidget {
  final List<Song> songs;
  final String Function(Song) badgeBuilder;
  final Color? badgeColor;
  final ValueChanged<Song> onPlaySong;
  final ValueChanged<Song> onOpenDetail;

  const _ThreeRowTrackCarousel({
    required this.songs,
    required this.badgeBuilder,
    this.badgeColor,
    required this.onPlaySong,
    required this.onOpenDetail,
  });

  @override
  State<_ThreeRowTrackCarousel> createState() => _ThreeRowTrackCarouselState();
}

class _ThreeRowTrackCarouselState extends State<_ThreeRowTrackCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.88);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = (widget.songs.length / 3).ceil();
    final colorScheme = Theme.of(context).colorScheme;
    final tagColor = widget.badgeColor ?? const Color(0xFFE53935);

    return SizedBox(
      height: 198,
      child: DesktopHorizontalScroller(
        controller: _pageController,
        child: PageView.builder(
          controller: _pageController,
          padEnds: false,
          itemCount: pageCount,
          itemBuilder: (context, pageIndex) {
            final start = pageIndex * 3;
            final chunk = widget.songs.skip(start).take(3).toList();
            return Padding(
              padding: EdgeInsets.only(
                left: pageIndex == 0 ? 16 : 8,
                right: 8,
              ),
              child: Column(
                children: chunk.map((song) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => widget.onOpenDetail(song),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          CachedCoverImage.small(
                            imageUrl: song.coverUrl,
                            size: 52,
                            borderRadius: BorderRadius.circular(8),
                            placeholderColor:
                                colorScheme.surfaceContainerHighest,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 20,
                                  child: Text(
                                    song.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tagColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        widget.badgeBuilder(song),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: tagColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        song.artist,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => widget.onPlaySong(song),
                            icon: Icon(
                              Icons.play_arrow_rounded,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BiliChannelCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _BiliChannelCard({
    required this.title,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab 2: Hot Music Rank (`wood3n/biu` comprehensive rank).
class _HotMusicTab extends StatefulWidget {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final void Function(List<Song>, Song) onPlayQueue;

  const _HotMusicTab({
    required this.refreshIndicatorKey,
    required this.onPlayQueue,
  });

  @override
  State<_HotMusicTab> createState() => _HotMusicTabState();
}

class _HotMusicTabState extends State<_HotMusicTab>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  final ScrollController _scrollController = ScrollController();
  final List<Song> _songs = [];
  int _page = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 &&
        pos.pixels >= pos.maxScrollExtent - 200 &&
        !_isLoading &&
        !_isLoadingMore &&
        _hasMore) {
      _load(refresh: false);
    }
  }

  Future<void> _load({required bool refresh}) async {
    if (refresh) {
      setState(() {
        _isLoading = true;
        _page = 1;
        _hasMore = true;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    final result = await _videoApi.getHotMusicRank(context, pn: _page, ps: 20);
    if (!mounted) return;
    setState(() {
      if (refresh) {
        _songs
          ..clear()
          ..addAll(result);
      } else {
        final existing = _songs.map((s) => s.bvid).toSet();
        _songs.addAll(result.where((s) => !existing.contains(s.bvid)));
      }
      _hasMore = result.length >= 20;
      if (_hasMore) _page++;
      _isLoading = false;
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      children: [
        if (_songs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                LiquidGlassActionButton.tonal(
                  onPressed: () => widget.onPlayQueue(_songs, _songs.first),
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text(
                    S.of(context).discover_play_all_count(_songs.length),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            key: widget.refreshIndicatorKey,
            onRefresh: () => _load(refresh: true),
            child: SongList(
              songs: _songs,
              scrollController: _scrollController,
              isLoading: _isLoading && _songs.isEmpty,
              isLoadingMore: _isLoadingMore,
              hasMore: _hasMore,
              followGlobalStyle: true,
              useCardStyle: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tab 3: New Music & Music/Kichiku Region Feed (`wood3n/biu`).
class _NewMusicTab extends StatefulWidget {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final void Function(List<Song>, Song) onPlayQueue;

  const _NewMusicTab({
    required this.refreshIndicatorKey,
    required this.onPlayQueue,
  });

  @override
  State<_NewMusicTab> createState() => _NewMusicTabState();
}

class _NewMusicTabState extends State<_NewMusicTab>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  final ScrollController _scrollController = ScrollController();

  int _selectedSub = 0; // 0: New Music, 1: Music Zone (1003), 2: Kichiku (1007)
  final List<Song> _songs = [];
  int _displayId = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_selectedSub == 0 || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 &&
        pos.pixels >= pos.maxScrollExtent - 200 &&
        !_isLoading &&
        !_isLoadingMore &&
        _hasMore) {
      _load(refresh: false);
    }
  }

  Future<void> _load({required bool refresh}) async {
    if (refresh) {
      setState(() {
        _isLoading = true;
        _displayId = 1;
        _hasMore = _selectedSub != 0;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    List<Song> fetched;
    if (_selectedSub == 0) {
      fetched = await _videoApi.getNewMusic(context);
    } else {
      final region = _selectedSub == 1 ? 1003 : 1007;
      fetched = await _videoApi.getRegionFeedRcmd(
        context,
        fromRegion: region,
        displayId: _displayId,
      );
    }

    if (!mounted) return;
    setState(() {
      if (refresh) {
        _songs
          ..clear()
          ..addAll(fetched);
      } else {
        final existing = _songs.map((s) => s.bvid).toSet();
        _songs.addAll(fetched.where((s) => !existing.contains(s.bvid)));
      }
      if (_selectedSub == 0) {
        _hasMore = false;
      } else {
        _hasMore = fetched.length >= 10;
        if (_hasMore) _displayId++;
      }
      _isLoading = false;
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = S.of(context);
    final labels = [
      l10n.discover_new_tab_debut,
      l10n.discover_new_tab_music_zone,
      l10n.discover_new_tab_kichiku_zone,
    ];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: List.generate(labels.length, (i) {
              if (AppTheme.isLiquidGlass(context)) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: LiquidGlassPill(
                    selected: _selectedSub == i,
                    onTap: () {
                      if (_selectedSub != i) {
                        setState(() {
                          _selectedSub = i;
                          _songs.clear();
                        });
                        _load(refresh: true);
                      }
                    },
                    child: Text(
                      labels[i],
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(labels[i]),
                  selected: _selectedSub == i,
                  onSelected: (selected) {
                    if (selected && _selectedSub != i) {
                      setState(() {
                        _selectedSub = i;
                        _songs.clear();
                      });
                      _load(refresh: true);
                    }
                  },
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            key: widget.refreshIndicatorKey,
            onRefresh: () => _load(refresh: true),
            child: SongList(
              songs: _songs,
              scrollController: _scrollController,
              isLoading: _isLoading && _songs.isEmpty,
              isLoadingMore: _isLoadingMore,
              hasMore: _hasMore,
              followGlobalStyle: true,
              useCardStyle: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tab 4: Podcasts (via curated Bilibili search tags & duration filtering).
class _PodcastTab extends StatefulWidget {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final void Function(List<Song>, Song) onPlayQueue;

  const _PodcastTab({
    required this.refreshIndicatorKey,
    required this.onPlayQueue,
  });

  @override
  State<_PodcastTab> createState() => _PodcastTabState();
}

class _PodcastTabState extends State<_PodcastTab>
    with AutomaticKeepAliveClientMixin {
  final SearchApi _searchApi = SearchApi();
  final ScrollController _scrollController = ScrollController();

  static const List<({String keyword, int? duration})> _topics = [
    (keyword: '播客 音频', duration: 3),
    (keyword: '电台 故事 助眠', duration: null),
    (keyword: '播客 科技 历史 人文', duration: null),
    (keyword: '播客 动漫 游戏 杂谈', duration: null),
    (keyword: '相声 评书 完整版', duration: null),
    (keyword: '有声书 长音频', duration: 3),
  ];

  String _topicLabel(BuildContext context, int index) {
    final l10n = S.of(context);
    switch (index) {
      case 0:
        return l10n.discover_featured_podcasts;
      case 1:
        return l10n.discover_podcast_radio;
      case 2:
        return l10n.discover_podcast_tech_culture;
      case 3:
        return l10n.discover_podcast_acg;
      case 4:
        return l10n.discover_podcast_storytelling;
      case 5:
        return l10n.discover_podcast_audiobooks;
      default:
        return l10n.discover_featured_podcasts;
    }
  }

  int _selectedTopic = 0;
  final List<Song> _songs = [];
  int _page = 1;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent > 0 &&
        pos.pixels >= pos.maxScrollExtent - 200 &&
        !_isLoading &&
        !_isLoadingMore &&
        _hasMore) {
      _load(refresh: false);
    }
  }

  Future<void> _load({required bool refresh}) async {
    if (refresh) {
      setState(() {
        _isLoading = true;
        _page = 1;
        _hasMore = true;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    final topic = _topics[_selectedTopic];
    var fetched = await _searchApi.searchVideos(
      context,
      topic.keyword,
      page: _page,
      order: 'totalrank',
      duration: topic.duration,
    );
    if (fetched.isEmpty && topic.duration != null && mounted) {
      fetched = await _searchApi.searchVideos(
        context,
        topic.keyword,
        page: _page,
        order: 'totalrank',
      );
    }

    if (!mounted) return;
    setState(() {
      if (refresh) {
        _songs
          ..clear()
          ..addAll(fetched);
      } else {
        final existing = _songs.map((s) => s.bvid).toSet();
        _songs.addAll(fetched.where((s) => !existing.contains(s.bvid)));
      }
      _hasMore = fetched.length >= 15;
      if (_hasMore) _page++;
      _isLoading = false;
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: List.generate(_topics.length, (i) {
              if (AppTheme.isLiquidGlass(context)) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: LiquidGlassPill(
                    selected: _selectedTopic == i,
                    onTap: () {
                      if (_selectedTopic != i) {
                        setState(() {
                          _selectedTopic = i;
                          _songs.clear();
                        });
                        _load(refresh: true);
                      }
                    },
                    child: Text(
                      _topicLabel(context, i),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_topicLabel(context, i)),
                  selected: _selectedTopic == i,
                  onSelected: (selected) {
                    if (selected && _selectedTopic != i) {
                      setState(() {
                        _selectedTopic = i;
                        _songs.clear();
                      });
                      _load(refresh: true);
                    }
                  },
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            key: widget.refreshIndicatorKey,
            onRefresh: () => _load(refresh: true),
            child: SongList(
              songs: _songs,
              scrollController: _scrollController,
              isLoading: _isLoading && _songs.isEmpty,
              isLoadingMore: _isLoadingMore,
              hasMore: _hasMore,
              followGlobalStyle: true,
              useCardStyle: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tab 5: Integrated original Bilibili channels (Recommend, Feed, History, Subscribe, Live).
class _BiliChannelsTab extends StatelessWidget {
  final TabController tabController;
  final List<ScrollController> scrollControllers;
  final List<GlobalKey<RefreshIndicatorState>> refreshKeys;
  final Function(Song) onSongSelected;
  final bool showSubTabs;

  const _BiliChannelsTab({
    required this.tabController,
    required this.scrollControllers,
    required this.refreshKeys,
    required this.onSongSelected,
    this.showSubTabs = true,
  });

  @override
  Widget build(BuildContext context) {
    final labels = [
      S.of(context).pages_discover_category_recommend,
      S.of(context).pages_discover_category_feed,
      S.of(context).pages_discover_category_history,
      S.of(context).pages_discover_category_subscribe,
      S.of(context).pages_discover_category_live,
    ];
    return Column(
      children: [
        if (showSubTabs)
          AnimatedBuilder(
            animation: tabController,
            builder: (context, _) {
              final currentIndex = tabController.index;
              final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: List.generate(labels.length, (i) {
                    if (isLiquidGlass) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: LiquidGlassPill(
                          selected: currentIndex == i,
                          onTap: () {
                            if (currentIndex != i) {
                              tabController.animateTo(i);
                            }
                          },
                          child: Text(
                            labels[i],
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(labels[i]),
                        selected: currentIndex == i,
                        onSelected: (selected) {
                          if (selected && currentIndex != i) {
                            tabController.animateTo(i);
                          }
                        },
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              RecommendFragment(
                onSongSelected: onSongSelected,
                scrollController: scrollControllers[0],
                refreshIndicatorKey: refreshKeys[0],
              ),
              FeedFragment(
                scrollController: scrollControllers[1],
                refreshIndicatorKey: refreshKeys[1],
              ),
              HistoryFragment(
                scrollController: scrollControllers[2],
                refreshIndicatorKey: refreshKeys[2],
                onSongSelected: onSongSelected,
              ),
              SubscribeFragment(
                scrollController: scrollControllers[3],
                refreshIndicatorKey: refreshKeys[3],
              ),
              LiveFragment(
                scrollController: scrollControllers[4],
                refreshIndicatorKey: refreshKeys[4],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
