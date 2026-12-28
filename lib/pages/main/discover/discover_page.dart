import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/pages/main/discover/fragments/feed_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/history_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/kichiku_rank_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/live_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/music_rank_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/rank_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/recommend_fragment.dart';
import 'package:utopia_music/pages/main/discover/fragments/subscribe_fragment.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/pages/search/search_overlay.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/generated/l10n.dart';

const String _tag = "DISCOVER_PAGE";

class DiscoverPage extends StatefulWidget {
  final Function(Song) onSongSelected;
  final bool showHeader;
  final ValueChanged<DiscoverCategoryType>? onCategoryChanged;
  final MusicDiscoverSection? activeMusicSection;
  final ValueChanged<MusicDiscoverSection>? onMusicSectionChanged;

  const DiscoverPage({
    super.key,
    required this.onSongSelected,
    this.showHeader = true,
    this.onCategoryChanged,
    this.activeMusicSection,
    this.onMusicSectionChanged,
  });

  @override
  State<DiscoverPage> createState() => DiscoverPageState();
}

class DiscoverPageState extends State<DiscoverPage>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  TabController? _tabController;
  int _currentTabIndex = 0;

  final List<ScrollController> _scrollControllers = [];
  final List<GlobalKey<RefreshIndicatorState>> _refreshKeys = [];
  final GlobalKey<MusicPlayerDiscoverPageState> _musicDiscoverKey = GlobalKey();
  final GlobalKey _searchButtonKey = GlobalKey();

  final ScrollCollapseTracker _collapseTracker = ScrollCollapseTracker(
    collapseDistance: 240.0,
    expandThreshold: 140.0,
    expandDistance: 200.0,
    topResetThreshold: 8.0,
  );
  late final AnimationController _topBarCollapseController;
  double? _snapTarget;

  DateTime? _lastTapTime;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    Log.v(_tag, "initState");
    super.initState();
    _topBarCollapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 0.0,
    );
    for (int i = 0; i < DiscoverCategoryType.values.length; i++) {
      _scrollControllers.add(ScrollController());
      _refreshKeys.add(GlobalKey<RefreshIndicatorState>());
    }
  }

  @override
  void dispose() {
    Log.v(_tag, "dispose");
    _topBarCollapseController.dispose();
    _tabController?.dispose();
    for (var controller in _scrollControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _animateTopBarTo(double target) {
    if (_snapTarget == target && _topBarCollapseController.isAnimating) return;
    if ((_topBarCollapseController.value - target).abs() < 0.001) {
      _collapseTracker.setProgress(target);
      _snapTarget = target;
      return;
    }
    _snapTarget = target;
    _collapseTracker.setProgress(target);
    _topBarCollapseController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (!widget.showHeader) return false;
    final action = _collapseTracker.handleNotification(notification);
    switch (action) {
      case ScrollCollapseAction.update:
        _snapTarget = null;
        _topBarCollapseController.value = _collapseTracker.progress;
        break;
      case ScrollCollapseAction.snapToCollapsed:
        _animateTopBarTo(1.0);
        break;
      case ScrollCollapseAction.snapToExpanded:
        _animateTopBarTo(0.0);
        break;
      case ScrollCollapseAction.none:
        break;
    }
    return false;
  }

  IconData _getCategoryIcon(DiscoverCategoryType type) {
    switch (type) {
      case DiscoverCategoryType.recommend:
        return Icons.explore_rounded;
      case DiscoverCategoryType.feed:
        return Icons.dynamic_feed_rounded;
      case DiscoverCategoryType.history:
        return Icons.history_rounded;
      case DiscoverCategoryType.subscribe:
        return Icons.people_alt_rounded;
      case DiscoverCategoryType.live:
        return Icons.live_tv_rounded;
      case DiscoverCategoryType.rank:
        return Icons.leaderboard_rounded;
      case DiscoverCategoryType.musicRank:
        return Icons.music_note_rounded;
      case DiscoverCategoryType.kichikuRank:
        return Icons.graphic_eq_rounded;
    }
  }

  void _initTabController(int length, int initialIndex) {
    Log.v(
      _tag,
      "_initTabController, length: $length, initialIndex: $initialIndex",
    );
    _tabController?.dispose();
    _tabController = TabController(
      length: length,
      vsync: this,
      initialIndex: initialIndex < length ? initialIndex : 0,
    );
    _tabController!.addListener(() {
      if (!_tabController!.indexIsChanging) {
        if (_currentTabIndex != _tabController!.index) {
          setState(() {
            _currentTabIndex = _tabController!.index;
          });
          final visible = Provider.of<DiscoverProvider>(
            context,
            listen: false,
          ).visibleCategories;
          if (_currentTabIndex < visible.length) {
            widget.onCategoryChanged?.call(visible[_currentTabIndex]);
          }
        }
      }
    });
    _currentTabIndex = _tabController!.index;
  }

  DiscoverCategoryType? get currentCategory {
    final visible = Provider.of<DiscoverProvider>(
      context,
      listen: false,
    ).visibleCategories;
    if (_currentTabIndex >= 0 && _currentTabIndex < visible.length) {
      return visible[_currentTabIndex];
    }
    return null;
  }

  void selectMusicSection(MusicDiscoverSection section) {
    _musicDiscoverKey.currentState?.selectSection(section);
  }

  Future<void> refreshCurrent() async {
    if (Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).enableMusicPlayerMode) {
      await _musicDiscoverKey.currentState?.refreshCurrent();
      return;
    }
    if (_currentTabIndex >= 0 && _currentTabIndex < _refreshKeys.length) {
      await _refreshKeys[_currentTabIndex].currentState?.show();
    }
  }

  void selectCategory(DiscoverCategoryType category) {
    if (Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).enableMusicPlayerMode) {
      final mapped = switch (category) {
        DiscoverCategoryType.recommend => MusicDiscoverSection.biliRecommend,
        DiscoverCategoryType.feed => MusicDiscoverSection.biliFeed,
        DiscoverCategoryType.history => MusicDiscoverSection.biliHistory,
        DiscoverCategoryType.subscribe => MusicDiscoverSection.biliSubscribe,
        DiscoverCategoryType.live => MusicDiscoverSection.biliLive,
        DiscoverCategoryType.musicRank => MusicDiscoverSection.hot,
        DiscoverCategoryType.kichikuRank => MusicDiscoverSection.newMusic,
        DiscoverCategoryType.rank => MusicDiscoverSection.curated,
      };
      selectMusicSection(mapped);
      return;
    }
    final visible = Provider.of<DiscoverProvider>(
      context,
      listen: false,
    ).visibleCategories;
    final index = visible.indexOf(category);
    if (index == -1 || _tabController == null) return;
    if (_tabController!.index == index) {
      handleTabTap(index);
      return;
    }
    _tabController!.animateTo(index);
    setState(() {
      _currentTabIndex = index;
    });
    widget.onCategoryChanged?.call(category);
  }

  void handleTabTap(int index) {
    Log.v(_tag, "handleTabTap, index: $index");
    if (_currentTabIndex != index) {
      setState(() {
        _currentTabIndex = index;
      });
      _lastTapTime = null;
      return;
    }
    final controller = _scrollControllers[index];

    if (controller.hasClients && controller.offset > 0) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuart,
      );
      _lastTapTime = null;
    } else {
      final now = DateTime.now();
      if (_lastTapTime != null &&
          now.difference(_lastTapTime!) < const Duration(seconds: 1)) {
        _refreshKeys[index].currentState?.show();
        _lastTapTime = null;
      } else {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).pages_discover_refresh_toast),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _lastTapTime = now;
      }
    }
  }

  void handleBottomTabReselect() {
    Log.v(_tag, "handleBottomTabReselect");
    if (Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).enableMusicPlayerMode) {
      _musicDiscoverKey.currentState?.handleBottomTabReselect();
      return;
    }
    handleTabTap(_currentTabIndex);
  }

  void _openSearchPage() {
    Log.v(_tag, "_openSearchPage");
    showSearchOverlay(
      context,
      onSongSelected: widget.onSongSelected,
      originContext: _searchButtonKey.currentContext,
    );
  }

  void _handleSongSelected(Song song) {
    Log.v(_tag, "_handleSongSelected");
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.currentSong == null) {
      playerProvider.playSong(song);
      playerProvider.expandPlayer();
    } else {
      playerProvider.playSong(song);
    }
  }

  String _getCategoryTitle(BuildContext context, DiscoverCategoryType type) {
    Log.v(_tag, "_getCategoryTitle");
    switch (type) {
      case DiscoverCategoryType.recommend:
        return S.of(context).pages_discover_category_recommend;
      case DiscoverCategoryType.feed:
        return S.of(context).pages_discover_category_feed;
      case DiscoverCategoryType.history:
        return S.of(context).pages_discover_category_history;
      case DiscoverCategoryType.subscribe:
        return S.of(context).pages_discover_category_subscribe;
      case DiscoverCategoryType.live:
        return S.of(context).pages_discover_category_live;
      case DiscoverCategoryType.rank:
        return S.of(context).pages_discover_category_rank;
      case DiscoverCategoryType.musicRank:
        return S.of(context).pages_discover_category_music_rank;
      case DiscoverCategoryType.kichikuRank:
        return S.of(context).pages_discover_category_kichiku_rank;
    }
  }

  Widget _buildFragment(DiscoverCategoryType type, int index) {
    Log.v(_tag, "_buildFragment");
    switch (type) {
      case DiscoverCategoryType.recommend:
        return RecommendFragment(
          onSongSelected: _handleSongSelected,
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.feed:
        return FeedFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.history:
        return HistoryFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
          onSongSelected: _handleSongSelected,
        );
      case DiscoverCategoryType.subscribe:
        return SubscribeFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.live:
        return LiveFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.rank:
        return RankFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.musicRank:
        return MusicRankFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
      case DiscoverCategoryType.kichikuRank:
        return KichikuRankFragment(
          scrollController: _scrollControllers[index],
          refreshIndicatorKey: _refreshKeys[index],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Log.v(_tag, "build");
    super.build(context);

    final enableMusicPlayerMode = context
        .watch<SettingsProvider>()
        .enableMusicPlayerMode;
    if (enableMusicPlayerMode) {
      return MusicPlayerDiscoverPage(
        key: _musicDiscoverKey,
        onSongSelected: widget.onSongSelected,
        showHeader: widget.showHeader,
        externalSection: widget.activeMusicSection,
        onSectionChanged: widget.onMusicSectionChanged,
      );
    }

    return Consumer<DiscoverProvider>(
      builder: (context, discoverProvider, child) {
        final visibleCategories = discoverProvider.visibleCategories;

        if (_tabController == null ||
            _tabController!.length != visibleCategories.length) {
          int newIndex = 0;
          if (_tabController != null) {
            newIndex = _currentTabIndex < visibleCategories.length
                ? _currentTabIndex
                : 0;
          } else {
            final recommendIndex = visibleCategories.indexOf(
              DiscoverCategoryType.recommend,
            );
            if (recommendIndex != -1) {
              newIndex = recommendIndex;
            }
          }
          _initTabController(visibleCategories.length, newIndex);
        }

        final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
        final colorScheme = Theme.of(context).colorScheme;
        final double safeTop = MediaQuery.paddingOf(context).top;
        final double screenWidth = MediaQuery.sizeOf(context).width;
        const double sidePad = 14.0;
        const double orbSize = 40.0;
        const double gap = 8.0;
        const double rowTop = 8.0;
        final double contentTopInset =
            widget.showHeader ? safeTop + rowTop + orbSize + 8.0 : 0.0;

        final Widget searchOrb = KeyedSubtree(
          key: _searchButtonKey,
          child: isLiquidGlass
              ? LiquidGlassIconButton(
                  size: orbSize,
                  onPressed: _openSearchPage,
                  icon: const Icon(Icons.search_rounded, size: 20),
                  tooltip: S.of(context).pages_search_hint_search_input,
                )
              : Material(
                  color: colorScheme.surfaceContainerHigh.withValues(
                    alpha: 0.75,
                  ),
                  elevation: 0.0,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: orbSize,
                      height: orbSize,
                    ),
                    onPressed: _openSearchPage,
                    icon: const Icon(Icons.search_rounded, size: 21),
                    tooltip: S.of(context).pages_search_hint_search_input,
                  ),
                ),
        );

        final Widget pagesContent = FloatingHeaderInset(
          topInset: contentTopInset,
          child: NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: TabBarView(
              controller: _tabController,
              children: List.generate(visibleCategories.length, (index) {
                return _buildFragment(visibleCategories[index], index);
              }),
            ),
          ),
        );

        if (!widget.showHeader) {
          return SafeArea(bottom: false, child: pagesContent);
        }

        return Stack(
          children: [
            Positioned.fill(child: pagesContent),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _topBarCollapseController,
                  _tabController!.animation ?? _tabController!,
                ]),
                builder: (context, _) {
                  final double t = _topBarCollapseController.value;
                  final int activeIdx =
                      (_tabController!.animation?.value ??
                              _tabController!.index.toDouble())
                          .round()
                          .clamp(0, visibleCategories.length - 1);
                  final activeCat = visibleCategories[activeIdx];
                  final double expandedTabsWidth = math.max(
                    orbSize,
                    screenWidth - sidePad * 2 - orbSize - gap,
                  );
                  final double morphWidth = ui.lerpDouble(
                    expandedTabsWidth,
                    orbSize,
                    t,
                  )!;
                  final double tabOpacity = (1.0 - t * 1.45).clamp(0.0, 1.0);
                  final double iconOpacity =
                      ((t - 0.28) / 0.72).clamp(0.0, 1.0);

                  final Widget expandedTabs = isLiquidGlass
                      ? SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: List.generate(
                              visibleCategories.length,
                              (i) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: i < visibleCategories.length - 1
                                        ? 8
                                        : 0,
                                  ),
                                  child: LiquidGlassPill(
                                    height: 38,
                                    selected: activeIdx == i,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 8,
                                    ),
                                    onTap: () {
                                      _tabController?.animateTo(i);
                                      handleTabTap(i);
                                    },
                                    child: Text(
                                      _getCategoryTitle(
                                        context,
                                        visibleCategories[i],
                                      ),
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
                      : TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          onTap: handleTabTap,
                          dividerColor: Colors.transparent,
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: colorScheme.primary,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          labelColor: colorScheme.onPrimary,
                          unselectedLabelColor: colorScheme.onSurfaceVariant,
                          splashFactory: NoSplash.splashFactory,
                          overlayColor: WidgetStateProperty.all(
                            Colors.transparent,
                          ),
                          tabs: visibleCategories
                              .map(
                                (type) => Tab(
                                  text: _getCategoryTitle(context, type),
                                ),
                              )
                              .toList(),
                        );

                  final Widget morphingPrimary = GestureDetector(
                    behavior: t > 0.4
                        ? HitTestBehavior.opaque
                        : HitTestBehavior.deferToChild,
                    onTap: t > 0.4 ? () => _animateTopBarTo(0.0) : null,
                    child: isLiquidGlass
                        ? Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              if (tabOpacity > 0.01)
                                Positioned.fill(
                                  child: Opacity(
                                    opacity: tabOpacity,
                                    child: IgnorePointer(
                                      ignoring: t > 0.5,
                                      child: expandedTabs,
                                    ),
                                  ),
                                ),
                              if (iconOpacity > 0.01)
                                Center(
                                  child: Opacity(
                                    opacity: iconOpacity,
                                    child: Transform.scale(
                                      scale: ui.lerpDouble(
                                        0.7,
                                        1.0,
                                        iconOpacity,
                                      )!,
                                      child: LiquidGlassContainer(
                                        width: orbSize,
                                        height: orbSize,
                                        borderRadius: BorderRadius.circular(
                                          orbSize / 2,
                                        ),
                                        highContrastScrim: true,
                                        elevated: true,
                                        blurSigma: 6.0,
                                        refractionStrength: 16.0,
                                        bezelWidth: 12.0,
                                        child: Center(
                                          child: Icon(
                                            _getCategoryIcon(activeCat),
                                            color: colorScheme.primary,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : Material(
                            color: colorScheme.surfaceContainerHigh.withValues(
                              alpha: 0.75,
                            ),
                            borderRadius: BorderRadius.circular(orbSize / 2),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (tabOpacity > 0.01)
                                  Opacity(
                                    opacity: tabOpacity,
                                    child: IgnorePointer(
                                      ignoring: t > 0.5,
                                      child: OverflowBox(
                                        minWidth: expandedTabsWidth,
                                        maxWidth: expandedTabsWidth,
                                        minHeight: orbSize,
                                        maxHeight: orbSize,
                                        alignment: Alignment.centerLeft,
                                        child: expandedTabs,
                                      ),
                                    ),
                                  ),
                                if (iconOpacity > 0.01)
                                  Opacity(
                                    opacity: iconOpacity,
                                    child: Center(
                                      child: Transform.scale(
                                        scale: ui.lerpDouble(
                                          0.7,
                                          1.0,
                                          iconOpacity,
                                        )!,
                                        child: Icon(
                                          _getCategoryIcon(activeCat),
                                          color: colorScheme.primary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                  );

                  final Color solidBarColor =
                      Theme.of(context).navigationBarTheme.backgroundColor ??
                      colorScheme.surfaceContainer;

                  final Widget floating = Stack(
                    children: [
                      if (!isLiquidGlass && tabOpacity > 0.01)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: safeTop + rowTop + orbSize + 8.0,
                          child: Opacity(
                            opacity: tabOpacity,
                            child: IgnorePointer(
                              child: ColoredBox(color: solidBarColor),
                            ),
                          ),
                        ),
                      Positioned(
                        left: sidePad,
                        top: safeTop + rowTop,
                        width: morphWidth,
                        height: orbSize,
                        child: morphingPrimary,
                      ),
                      Positioned(
                        right: sidePad,
                        top: safeTop + rowTop,
                        width: orbSize,
                        height: orbSize,
                        child: searchOrb,
                      ),
                    ],
                  );

                  return isLiquidGlass
                      ? lge.LiquidGlassBatch(child: floating)
                      : floating;
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
