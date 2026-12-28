import 'dart:math' as math;
import 'dart:ui' as ui;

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
import 'package:utopia_music/pages/search/search_overlay.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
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
  late final TabController _newMusicTabController;
  late final TabController _podcastTabController;
  late final TabController _biliChannelTabController;

  final ScrollCollapseTracker _collapseTracker = ScrollCollapseTracker(
    collapseDistance: 240.0,
    expandThreshold: 140.0,
    expandDistance: 200.0,
    topResetThreshold: 8.0,
  );
  late final AnimationController _topBarCollapseController;
  bool _isTopBarCollapsedFlag = false;
  double? _snapTarget;

  final GlobalKey _searchButtonKey = GlobalKey();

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
    _newMusicTabController = TabController(length: 3, vsync: this);
    _podcastTabController = TabController(length: 6, vsync: this);
    _biliChannelTabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: biliIdx,
    );
    _topBarCollapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 0.0,
    );
    _topBarCollapseController.addListener(_onCollapseTick);
    _topTabController.addListener(_onTopTabChanged);
    _newMusicTabController.addListener(_onSubTabChanged);
    _podcastTabController.addListener(_onSubTabChanged);
    _biliChannelTabController.addListener(_notifySectionChanged);
  }

  void _onSubTabChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onCollapseTick() {
    final bool nowCollapsed = _topBarCollapseController.value >= 0.85;
    if (nowCollapsed != _isTopBarCollapsedFlag && mounted) {
      setState(() {
        _isTopBarCollapsedFlag = nowCollapsed;
      });
    }
  }

  void _onTopTabChanged() {
    _notifySectionChanged();
    if (!_topTabController.indexIsChanging && mounted) {
      setState(() {});
    }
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

  bool _handleContentScrollNotification(ScrollNotification notification) {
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
      if (!widget.showHeader) {
        _topTabController.index = topIdx;
      } else {
        _topTabController.animateTo(topIdx);
      }
    }
    if (topIdx == 4 && _biliChannelTabController.index != biliIdx) {
      if (!widget.showHeader) {
        _biliChannelTabController.index = biliIdx;
      } else {
        _biliChannelTabController.animateTo(biliIdx);
      }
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
      if (!widget.showHeader) {
        _topTabController.index = topIdx;
        if (topIdx == 4) {
          _biliChannelTabController.index = biliIdx;
        }
      } else {
        _topTabController.animateTo(topIdx);
        if (topIdx == 4) {
          _biliChannelTabController.animateTo(biliIdx);
        }
      }
    }
  }

  @override
  void dispose() {
    _topTabController.removeListener(_onTopTabChanged);
    _newMusicTabController.removeListener(_onSubTabChanged);
    _podcastTabController.removeListener(_onSubTabChanged);
    _biliChannelTabController.removeListener(_notifySectionChanged);
    _topTabController.dispose();
    _newMusicTabController.dispose();
    _podcastTabController.dispose();
    _biliChannelTabController.dispose();
    _topBarCollapseController.removeListener(_onCollapseTick);
    _topBarCollapseController.dispose();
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
    if (!widget.showHeader) {
      _topTabController.index = index;
    } else {
      _topTabController.animateTo(index);
    }
    widget.onSectionChanged?.call(currentSection);
  }

  void _openBiliSubChannel(int subIndex) {
    if (!widget.showHeader) {
      _topTabController.index = 4;
      _biliChannelTabController.index = subIndex;
    } else {
      _topTabController.animateTo(4);
      _biliChannelTabController.animateTo(subIndex);
    }
    widget.onSectionChanged?.call(currentSection);
  }

  void _openSearchPage() {
    showSearchOverlay(
      context,
      onSongSelected: widget.onSongSelected,
      originContext: _searchButtonKey.currentContext,
    );
  }

  IconData _iconForTopTab(int index) {
    switch (index) {
      case 0:
        return Icons.auto_awesome_rounded;
      case 1:
        return Icons.local_fire_department_rounded;
      case 2:
        return Icons.album_rounded;
      case 3:
        return Icons.podcasts_rounded;
      case 4:
      default:
        return Icons.explore_rounded;
    }
  }

  TabController? _subControllerForTopTab(int topIdx) {
    switch (topIdx) {
      case 2:
        return _newMusicTabController;
      case 3:
        return _podcastTabController;
      case 4:
        return _biliChannelTabController;
      default:
        return null;
    }
  }

  List<String> _subLabelsForTopTab(BuildContext context, int topIdx) {
    final l10n = S.of(context);
    switch (topIdx) {
      case 2:
        return [
          l10n.discover_new_tab_debut,
          l10n.discover_new_tab_music_zone,
          l10n.discover_new_tab_kichiku_zone,
        ];
      case 3:
        return [
          l10n.discover_featured_podcasts,
          l10n.discover_podcast_radio,
          l10n.discover_podcast_tech_culture,
          l10n.discover_podcast_acg,
          l10n.discover_podcast_storytelling,
          l10n.discover_podcast_audiobooks,
        ];
      case 4:
        return [
          l10n.pages_discover_category_recommend,
          l10n.pages_discover_category_feed,
          l10n.pages_discover_category_history,
          l10n.pages_discover_category_subscribe,
          l10n.pages_discover_category_live,
        ];
      default:
        return const [];
    }
  }

  Widget _buildSubTabPills({
    required BuildContext context,
    required TabController controller,
    required List<String> labels,
    required bool isLiquidGlass,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(16, 0, 16, 0),
    double height = 34,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: controller.animation ?? controller,
      builder: (context, _) {
        final int activeIdx =
            (controller.animation?.value ?? controller.index.toDouble())
                .round()
                .clamp(0, labels.length - 1);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: padding,
          child: Row(
            children: List.generate(labels.length, (i) {
              if (isLiquidGlass) {
                return Padding(
                  padding: EdgeInsets.only(right: i < labels.length - 1 ? 8 : 0),
                  child: LiquidGlassPill(
                    height: height,
                    selected: activeIdx == i,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    onTap: () {
                      if (controller.index != i) {
                        controller.animateTo(i);
                      }
                    },
                    child: Text(
                      labels[i],
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                );
              }
              final bool selected = activeIdx == i;
              // 75% opaque translucent floating capsule pills over scrolling content.
              return Padding(
                padding: EdgeInsets.only(right: i < labels.length - 1 ? 8 : 0),
                child: Material(
                  color: selected
                      ? colorScheme.primaryContainer.withValues(alpha: 0.78)
                      : colorScheme.surfaceContainerHigh.withValues(
                          alpha: 0.75,
                        ),
                  elevation: 0.0,
                  borderRadius: BorderRadius.circular(height / 2),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      if (controller.index != i) {
                        controller.animateTo(i);
                      }
                    },
                    child: SizedBox(
                      height: height,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Center(
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: selected
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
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

    // Simple swipe rule:
    // - Outer bar expanded -> swipe outer tabs ONLY.
    // - Outer bar collapsed -> swipe inner sub-tabs ONLY.
    final bool allowSubTabSwipe = widget.showHeader && _isTopBarCollapsedFlag;
    final bool allowOuterTabSwipe = widget.showHeader && !_isTopBarCollapsedFlag;

    final double safeTop = MediaQuery.paddingOf(context).top;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    const double sidePad = 14.0;
    const double rowHeight = 40.0;
    const double orbSize = 40.0;
    const double gap = 8.0;
    const double rowTop = 8.0; // relative to safeTop

    // Single-row floating top chrome for ALL tabs: sub-tabs live cleanly at
    // the top of each section's scrollable list so they scroll naturally away
    // without awkward cross-row animations.
    final double contentTopInset =
        widget.showHeader ? safeTop + rowTop + rowHeight + 8.0 : 0.0;

    final Widget newMusicSubHeader = widget.showHeader
        ? _buildSubTabPills(
            context: context,
            controller: _newMusicTabController,
            labels: _subLabelsForTopTab(context, 2),
            isLiquidGlass: isLiquidGlass,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          )
        : const SizedBox.shrink();

    final Widget podcastSubHeader = widget.showHeader
        ? _buildSubTabPills(
            context: context,
            controller: _podcastTabController,
            labels: _subLabelsForTopTab(context, 3),
            isLiquidGlass: isLiquidGlass,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          )
        : const SizedBox.shrink();

    final Widget biliSubHeader = widget.showHeader
        ? _buildSubTabPills(
            context: context,
            controller: _biliChannelTabController,
            labels: _subLabelsForTopTab(context, 4),
            isLiquidGlass: isLiquidGlass,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          )
        : const SizedBox.shrink();

    final List<Widget> sectionChildren = [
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
        tabController: _newMusicTabController,
        refreshIndicatorKey: _musicRefreshKeys[2],
        onPlayQueue: _playQueue,
        allowSubTabSwipe: allowSubTabSwipe,
        showInlineDesktopTabs: !widget.showHeader,
        desktopTabLabels: [
          l10n.discover_new_tab_debut,
          l10n.discover_new_tab_music_zone,
          l10n.discover_new_tab_kichiku_zone,
        ],
        mobileHeaderWidget: widget.showHeader ? newMusicSubHeader : null,
      ),
      _PodcastTab(
        tabController: _podcastTabController,
        refreshIndicatorKey: _musicRefreshKeys[3],
        onPlayQueue: _playQueue,
        allowSubTabSwipe: allowSubTabSwipe,
        showInlineDesktopTabs: !widget.showHeader,
        desktopTabLabels: [
          l10n.discover_featured_podcasts,
          l10n.discover_podcast_radio,
          l10n.discover_podcast_tech_culture,
          l10n.discover_podcast_acg,
          l10n.discover_podcast_storytelling,
          l10n.discover_podcast_audiobooks,
        ],
        mobileHeaderWidget: widget.showHeader ? podcastSubHeader : null,
      ),
      _BiliChannelsTab(
        tabController: _biliChannelTabController,
        scrollControllers: _biliScrollControllers,
        refreshKeys: _biliRefreshKeys,
        onSongSelected: widget.onSongSelected,
        allowSubTabSwipe: allowSubTabSwipe,
        instantDesktopSwitch: !widget.showHeader,
        mobileHeaderWidget: widget.showHeader ? biliSubHeader : null,
      ),
    ];

    // On desktop (!showHeader), switch sections instantaneously without
    // horizontal sliding animation, mounting each section lazily on first visit.
    if (!widget.showHeader) {
      return SafeArea(
        bottom: false,
        child: FloatingHeaderInset(
          topInset: 0.0,
          child: AnimatedBuilder(
            animation: _topTabController,
            builder: (context, _) {
              return _LazyIndexedStack(
                index: _topTabController.index.clamp(
                  0,
                  sectionChildren.length - 1,
                ),
                children: sectionChildren,
              );
            },
          ),
        ),
      );
    }

    final Widget searchButton = KeyedSubtree(
      key: _searchButtonKey,
      child: isLiquidGlass
          ? LiquidGlassIconButton(
              size: orbSize,
              onPressed: _openSearchPage,
              icon: const Icon(Icons.search_rounded, size: 20),
              tooltip: l10n.pages_search_hint_search_input,
            )
          : Material(
              color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.75),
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
                tooltip: l10n.pages_search_hint_search_input,
              ),
            ),
    );

    final Widget pagesContent = FloatingHeaderInset(
      topInset: contentTopInset,
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleContentScrollNotification,
        child: TabBarView(
          controller: _topTabController,
          physics: allowOuterTabSwipe
              ? null
              : const NeverScrollableScrollPhysics(),
          children: sectionChildren,
        ),
      ),
    );

    final Color solidBarColor =
        Theme.of(context).navigationBarTheme.backgroundColor ??
        colorScheme.surfaceContainer;

    return Stack(
      children: [
        Positioned.fill(child: pagesContent),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _topBarCollapseController,
              _topTabController.animation ?? _topTabController,
            ]),
            builder: (context, _) {
              final double t = _topBarCollapseController.value;
              final int activeTopIdx =
                  (_topTabController.animation?.value ??
                          _topTabController.index.toDouble())
                      .round()
                      .clamp(0, topTabLabels.length - 1);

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
              final double iconOpacity = ((t - 0.28) / 0.72).clamp(0.0, 1.0);

              final TabController? activeSubCtrl =
                  _subControllerForTopTab(activeTopIdx);
              final List<String> activeSubLabels = activeSubCtrl != null
                  ? _subLabelsForTopTab(context, activeTopIdx)
                  : const [];
              final double subReveal = ((t - 0.14) / 0.86).clamp(0.0, 1.0);
              final double subEased = Curves.easeOutCubic.transform(subReveal);
              final double midLeft = sidePad + orbSize + gap;
              final double midWidth = math.max(
                0.0,
                screenWidth - sidePad * 2 - orbSize * 2 - gap * 2,
              );
              final double orbProgress = ((t - 0.24) / 0.76).clamp(0.0, 1.0);
              final double orbScale = ui.lerpDouble(
                0.60,
                1.0,
                Curves.easeOutCubic.transform(orbProgress),
              )!;

              final Widget expandedPrimaryTabs = isLiquidGlass
                  ? SingleChildScrollView(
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
                              selected: activeTopIdx == i,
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
                    )
                  : TabBar(
                      controller: _topTabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      dividerColor: Colors.transparent,
                      labelColor: colorScheme.onSurface,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      labelStyle: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 14.5,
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
                      labelPadding: const EdgeInsets.symmetric(horizontal: 11),
                      splashFactory: NoSplash.splashFactory,
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      tabs: topTabLabels
                          .map((label) => Tab(text: label))
                          .toList(),
                    );

              // Liquid Glass keeps every pill completely separate throughout
              // collapse: each capsule slides leftward and scales down cleanly
              // without merging into a single large container or losing blur.
              final Widget liquidGlassPrimaryLayer = ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    if (t < 0.88)
                      IgnorePointer(
                        ignoring: t > 0.35,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: t < 0.05
                              ? const BouncingScrollPhysics()
                              : const NeverScrollableScrollPhysics(),
                          child: Row(
                            children: List.generate(topTabLabels.length, (i) {
                              final double delay = i * 0.055;
                              final double localT = ((t - delay) / 0.56).clamp(
                                0.0,
                                1.0,
                              );
                              final double eased = Curves.easeInCubic.transform(
                                localT,
                              );
                              final double pillScale = ui.lerpDouble(
                                1.0,
                                0.0,
                                eased,
                              )!;
                              final double slideLeft = -(i * 22.0 + 18.0) * eased;
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: i < topTabLabels.length - 1 ? 8 : 0,
                                ),
                                child: pillScale <= 0.03
                                    ? const SizedBox.shrink()
                                    : Transform.translate(
                                        offset: Offset(slideLeft, 0),
                                        child: Transform.scale(
                                          scale: pillScale,
                                          alignment: Alignment.centerLeft,
                                          child: LiquidGlassPill(
                                            height: 38,
                                            selected: activeTopIdx == i,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 15,
                                              vertical: 8,
                                            ),
                                            onTap: () => _jumpToTopTab(i),
                                            child: Text(
                                              topTabLabels[i],
                                              style: const TextStyle(
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                              );
                            }),
                          ),
                        ),
                      ),
                    if (orbProgress > 0.02)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: t > 0.4 ? () => _animateTopBarTo(0.0) : null,
                        child: Transform.scale(
                          scale: orbScale,
                          alignment: Alignment.centerLeft,
                          child: LiquidGlassContainer(
                            width: orbSize,
                            height: orbSize,
                            borderRadius: BorderRadius.circular(orbSize / 2),
                            highContrastScrim: true,
                            elevated: true,
                            blurSigma: 6.0,
                            refractionStrength: 10.0,
                            bezelWidth: 8.0,
                            child: Center(
                              child: Icon(
                                _iconForTopTab(activeTopIdx),
                                color: colorScheme.primary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );

              final Widget morphingPrimary = isLiquidGlass
                  ? liquidGlassPrimaryLayer
                  : GestureDetector(
                      behavior: t > 0.4
                          ? HitTestBehavior.opaque
                          : HitTestBehavior.deferToChild,
                      onTap: t > 0.4 ? () => _animateTopBarTo(0.0) : null,
                      child: Material(
                        color: colorScheme.surfaceContainerHigh.withValues(
                          alpha: 0.75 * t,
                        ),
                        borderRadius: BorderRadius.circular(
                          ui.lerpDouble(12.0, orbSize / 2, t)!,
                        ),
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
                                    minHeight: rowHeight,
                                    maxHeight: rowHeight,
                                    alignment: Alignment.centerLeft,
                                    child: expandedPrimaryTabs,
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
                                      _iconForTopTab(activeTopIdx),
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

              // Separate collapsed middle sub-tab pills that slide in smoothly
              // from the right gap once the outer primary row collapses.
              final Widget? collapsedSubTabs =
                  (activeSubCtrl != null &&
                      activeSubLabels.isNotEmpty &&
                      subReveal > 0.01 &&
                      midWidth > 40)
                  ? ClipRect(
                      child: IgnorePointer(
                        ignoring: t <= 0.45,
                        child: Transform.translate(
                          offset: Offset((midWidth + 24.0) * (1.0 - subEased), 0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: isLiquidGlass
                                ? _buildSubTabPills(
                                    context: context,
                                    controller: activeSubCtrl,
                                    labels: activeSubLabels,
                                    isLiquidGlass: true,
                                    padding: EdgeInsets.zero,
                                    height: 36,
                                  )
                                : Opacity(
                                    opacity: subEased,
                                    child: _buildSubTabPills(
                                      context: context,
                                      controller: activeSubCtrl,
                                      labels: activeSubLabels,
                                      isLiquidGlass: false,
                                      padding: EdgeInsets.zero,
                                      height: 34,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    )
                  : null;

              final Widget floatingControls = Stack(
                children: [
                  // Opaque top bar backing matching bottom NavigationBar when expanded;
                  // fades out completely on collapse so middle area is 100% transparent.
                  if (!isLiquidGlass && tabOpacity > 0.01)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: contentTopInset,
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
                    width: isLiquidGlass ? expandedTabsWidth : morphWidth,
                    height: rowHeight,
                    child: morphingPrimary,
                  ),
                  if (collapsedSubTabs != null)
                    Positioned(
                      left: midLeft,
                      top: safeTop + rowTop,
                      width: midWidth,
                      height: rowHeight,
                      child: collapsedSubTabs,
                    ),
                  Positioned(
                    right: sidePad,
                    top: safeTop + rowTop,
                    width: orbSize,
                    height: orbSize,
                    child: searchButton,
                  ),
                ],
              );

              return isLiquidGlass
                  ? lge.LiquidGlassBatch(child: floatingControls)
                  : floatingControls;
            },
          ),
        ),
      ],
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

    final double floatingTop = FloatingHeaderInset.of(context);

    return RefreshIndicator(
      key: widget.refreshIndicatorKey,
      edgeOffset: floatingTop,
      onRefresh: _loadAll,
      child: ListView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 10 + floatingTop, bottom: 130),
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
    final double floatingTop = FloatingHeaderInset.of(context);

    return RefreshIndicator(
      key: widget.refreshIndicatorKey,
      edgeOffset: floatingTop,
      onRefresh: () => _load(refresh: true),
      child: SongList(
        songs: _songs,
        scrollController: _scrollController,
        isLoading: _isLoading && _songs.isEmpty,
        isLoadingMore: _isLoadingMore,
        hasMore: _hasMore,
        followGlobalStyle: true,
        useCardStyle: true,
        headerWidget: _songs.isNotEmpty
            ? Padding(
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
              )
            : null,
      ),
    );
  }
}

/// Lazy [IndexedStack] for desktop tab switching: switches instantaneously
/// with zero sliding animation, mounts each tab only on first visit (avoiding
/// burst startup API calls), and keeps visited tabs alive in memory.
class _LazyIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const _LazyIndexedStack({required this.index, required this.children});

  @override
  State<_LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<_LazyIndexedStack> {
  final Set<int> _activated = {};

  @override
  void initState() {
    super.initState();
    _activated.add(widget.index);
  }

  @override
  void didUpdateWidget(covariant _LazyIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _activated.add(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      children: List.generate(widget.children.length, (i) {
        if (_activated.contains(i)) {
          return widget.children[i];
        }
        return const SizedBox.shrink();
      }),
    );
  }
}

/// Clean inline Fluent sub-tab strip displayed on desktop inside Discover
/// sections that have sub-categories (`New Music`, `Podcasts`).
class _DesktopSubTabBar extends StatelessWidget {
  final TabController controller;
  final List<String> labels;

  const _DesktopSubTabBar({required this.controller, required this.labels});

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final activeIdx = controller.index.clamp(0, labels.length - 1);
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          decoration: BoxDecoration(
            color: fluent.micaBackground,
            border: Border(
              bottom: BorderSide(
                color: fluent.borderSubtle.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(labels.length, (i) {
                final bool selected = activeIdx == i;
                return Padding(
                  padding: EdgeInsets.only(right: i < labels.length - 1 ? 8 : 0),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        if (controller.index != i) {
                          controller.index = i;
                        }
                      },
                      child: Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: selected
                              ? fluent.accent.withValues(alpha: 0.16)
                              : fluent.controlFill,
                          borderRadius: BorderRadius.circular(
                            fluent.radiusMedium,
                          ),
                          border: Border.all(
                            color: selected
                                ? fluent.accent
                                : fluent.borderSubtle,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: selected
                                  ? fluent.accent
                                  : fluent.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

/// Tab 3: New Music & Music/Kichiku Region Feed (`wood3n/biu`).
class _NewMusicTab extends StatefulWidget {
  final TabController tabController;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final void Function(List<Song>, Song) onPlayQueue;
  final bool allowSubTabSwipe;
  final bool showInlineDesktopTabs;
  final List<String> desktopTabLabels;
  final Widget? mobileHeaderWidget;

  const _NewMusicTab({
    required this.tabController,
    required this.refreshIndicatorKey,
    required this.onPlayQueue,
    required this.allowSubTabSwipe,
    this.showInlineDesktopTabs = false,
    this.desktopTabLabels = const [],
    this.mobileHeaderWidget,
  });

  @override
  State<_NewMusicTab> createState() => _NewMusicTabState();
}

class _NewMusicTabState extends State<_NewMusicTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final panes = [
      _NewMusicSubPane(
        subIndex: 0,
        refreshIndicatorKey: widget.refreshIndicatorKey,
        headerWidget: widget.mobileHeaderWidget,
      ),
      _NewMusicSubPane(subIndex: 1, headerWidget: widget.mobileHeaderWidget),
      _NewMusicSubPane(subIndex: 2, headerWidget: widget.mobileHeaderWidget),
    ];

    if (widget.showInlineDesktopTabs) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DesktopSubTabBar(
            controller: widget.tabController,
            labels: widget.desktopTabLabels,
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.tabController,
              builder: (context, _) => _LazyIndexedStack(
                index: widget.tabController.index.clamp(0, panes.length - 1),
                children: panes,
              ),
            ),
          ),
        ],
      );
    }

    return TabBarView(
      controller: widget.tabController,
      physics: widget.allowSubTabSwipe
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      children: panes,
    );
  }
}

class _NewMusicSubPane extends StatefulWidget {
  final int subIndex; // 0: New Music, 1: Music Zone (1003), 2: Kichiku (1007)
  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;
  final Widget? headerWidget;

  const _NewMusicSubPane({
    required this.subIndex,
    this.refreshIndicatorKey,
    this.headerWidget,
  });

  @override
  State<_NewMusicSubPane> createState() => _NewMusicSubPaneState();
}

class _NewMusicSubPaneState extends State<_NewMusicSubPane>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  final ScrollController _scrollController = ScrollController();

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
    if (widget.subIndex == 0 || !_scrollController.hasClients) return;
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
        _hasMore = widget.subIndex != 0;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    List<Song> fetched;
    if (widget.subIndex == 0) {
      fetched = await _videoApi.getNewMusic(context);
    } else {
      final region = widget.subIndex == 1 ? 1003 : 1007;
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
      if (widget.subIndex == 0) {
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
    final double floatingTop = FloatingHeaderInset.of(context);
    return RefreshIndicator(
      key: widget.refreshIndicatorKey,
      edgeOffset: floatingTop,
      onRefresh: () => _load(refresh: true),
      child: SongList(
        songs: _songs,
        scrollController: _scrollController,
        isLoading: _isLoading && _songs.isEmpty,
        isLoadingMore: _isLoadingMore,
        hasMore: _hasMore,
        followGlobalStyle: true,
        useCardStyle: true,
        headerWidget: widget.headerWidget,
      ),
    );
  }
}

/// Tab 4: Podcasts (via curated Bilibili search tags & duration filtering).
class _PodcastTab extends StatefulWidget {
  final TabController tabController;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final void Function(List<Song>, Song) onPlayQueue;
  final bool allowSubTabSwipe;
  final bool showInlineDesktopTabs;
  final List<String> desktopTabLabels;
  final Widget? mobileHeaderWidget;

  const _PodcastTab({
    required this.tabController,
    required this.refreshIndicatorKey,
    required this.onPlayQueue,
    required this.allowSubTabSwipe,
    this.showInlineDesktopTabs = false,
    this.desktopTabLabels = const [],
    this.mobileHeaderWidget,
  });

  @override
  State<_PodcastTab> createState() => _PodcastTabState();
}

class _PodcastTabState extends State<_PodcastTab>
    with AutomaticKeepAliveClientMixin {
  static const List<({String keyword, int? duration})> _topics = [
    (keyword: '播客 音频', duration: 3),
    (keyword: '电台 故事 助眠', duration: null),
    (keyword: '播客 科技 历史 人文', duration: null),
    (keyword: '播客 动漫 游戏 杂谈', duration: null),
    (keyword: '相声 评书 完整版', duration: null),
    (keyword: '有声书 长音频', duration: 3),
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final panes = List.generate(_topics.length, (i) {
      final topic = _topics[i];
      return _PodcastSubPane(
        keyword: topic.keyword,
        duration: topic.duration,
        refreshIndicatorKey: i == 0 ? widget.refreshIndicatorKey : null,
        headerWidget: widget.mobileHeaderWidget,
      );
    });

    if (widget.showInlineDesktopTabs) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DesktopSubTabBar(
            controller: widget.tabController,
            labels: widget.desktopTabLabels,
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.tabController,
              builder: (context, _) => _LazyIndexedStack(
                index: widget.tabController.index.clamp(0, panes.length - 1),
                children: panes,
              ),
            ),
          ),
        ],
      );
    }

    return TabBarView(
      controller: widget.tabController,
      physics: widget.allowSubTabSwipe
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      children: panes,
    );
  }
}

class _PodcastSubPane extends StatefulWidget {
  final String keyword;
  final int? duration;
  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;
  final Widget? headerWidget;

  const _PodcastSubPane({
    required this.keyword,
    this.duration,
    this.refreshIndicatorKey,
    this.headerWidget,
  });

  @override
  State<_PodcastSubPane> createState() => _PodcastSubPaneState();
}

class _PodcastSubPaneState extends State<_PodcastSubPane>
    with AutomaticKeepAliveClientMixin {
  final SearchApi _searchApi = SearchApi();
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

    var fetched = await _searchApi.searchVideos(
      context,
      widget.keyword,
      page: _page,
      order: 'totalrank',
      duration: widget.duration,
    );
    if (fetched.isEmpty && widget.duration != null && mounted) {
      fetched = await _searchApi.searchVideos(
        context,
        widget.keyword,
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
    final double floatingTop = FloatingHeaderInset.of(context);
    return RefreshIndicator(
      key: widget.refreshIndicatorKey,
      edgeOffset: floatingTop,
      onRefresh: () => _load(refresh: true),
      child: SongList(
        songs: _songs,
        scrollController: _scrollController,
        isLoading: _isLoading && _songs.isEmpty,
        isLoadingMore: _isLoadingMore,
        hasMore: _hasMore,
        followGlobalStyle: true,
        useCardStyle: true,
        headerWidget: widget.headerWidget,
      ),
    );
  }
}

/// Tab 5: Integrated original Bilibili channels (Recommend, Feed, History, Subscribe, Live).
class _BiliChannelsTab extends StatelessWidget {
  final TabController tabController;
  final List<ScrollController> scrollControllers;
  final List<GlobalKey<RefreshIndicatorState>> refreshKeys;
  final Function(Song) onSongSelected;
  final bool allowSubTabSwipe;
  final bool instantDesktopSwitch;
  final Widget? mobileHeaderWidget;

  const _BiliChannelsTab({
    required this.tabController,
    required this.scrollControllers,
    required this.refreshKeys,
    required this.onSongSelected,
    required this.allowSubTabSwipe,
    this.instantDesktopSwitch = false,
    this.mobileHeaderWidget,
  });

  @override
  Widget build(BuildContext context) {
    final panes = [
      RecommendFragment(
        onSongSelected: onSongSelected,
        scrollController: scrollControllers[0],
        refreshIndicatorKey: refreshKeys[0],
        headerWidget: mobileHeaderWidget,
      ),
      FeedFragment(
        scrollController: scrollControllers[1],
        refreshIndicatorKey: refreshKeys[1],
        headerWidget: mobileHeaderWidget,
      ),
      HistoryFragment(
        scrollController: scrollControllers[2],
        refreshIndicatorKey: refreshKeys[2],
        onSongSelected: onSongSelected,
        headerWidget: mobileHeaderWidget,
      ),
      SubscribeFragment(
        scrollController: scrollControllers[3],
        refreshIndicatorKey: refreshKeys[3],
        headerWidget: mobileHeaderWidget,
      ),
      LiveFragment(
        scrollController: scrollControllers[4],
        refreshIndicatorKey: refreshKeys[4],
        headerWidget: mobileHeaderWidget,
      ),
    ];

    if (instantDesktopSwitch) {
      return AnimatedBuilder(
        animation: tabController,
        builder: (context, _) => _LazyIndexedStack(
          index: tabController.index.clamp(0, panes.length - 1),
          children: panes,
        ),
      );
    }

    return TabBarView(
      controller: tabController,
      physics: allowSubTabSwipe
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      children: panes,
    );
  }
}
