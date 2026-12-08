import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/layouts/desktop/desktop_player_bar.dart';
import 'package:utopia_music/layouts/desktop/desktop_playlist_drawer.dart';
import 'package:utopia_music/layouts/desktop/desktop_sidebar.dart';
import 'package:utopia_music/layouts/desktop/desktop_top_bar.dart';
import 'package:utopia_music/layouts/desktop/fluent_full_player.dart';
import 'package:utopia_music/layouts/desktop/fluent_title_bar.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/pages/main/library/downloaded_sheet.dart';
import 'package:utopia_music/pages/search/search_page.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/desktop/desktop_lifecycle_coordinator.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// Fluent Design desktop application shell modeled after Argus Task Manager.
///
/// Features a custom frameless title bar, switchable top/side navigation,
/// explicit Refresh button + shortcuts, right-click context menus, inline
/// Downloads tab, bottom playback/status bar, queue drawer, and two-column
/// full-screen player.
class DesktopLayout extends StatefulWidget {
  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onItemTapped;
  final DiscoverCategoryType? activeDiscoverCategory;
  final ValueChanged<DiscoverCategoryType> onSelectDiscoverCategory;
  final MusicDiscoverSection? activeMusicSection;
  final ValueChanged<MusicDiscoverSection>? onSelectMusicSection;
  final Future<void> Function()? onRefresh;

  const DesktopLayout({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onItemTapped,
    required this.activeDiscoverCategory,
    required this.onSelectDiscoverCategory,
    this.activeMusicSection,
    this.onSelectMusicSection,
    this.onRefresh,
  });

  @override
  State<DesktopLayout> createState() => _DesktopLayoutState();
}

class _DesktopLayoutState extends State<DesktopLayout> {
  bool _isQueueDrawerOpen = false;
  bool _downloadsSelected = false;
  bool _isSearchOpen = false;
  bool _isRefreshing = false;
  final GlobalKey<DownloadedSheetState> _downloadedKey = GlobalKey();

  /// Desktop tab index: 0 = Discover, 1 = Library, 2 = Downloads, 3 = Settings.
  int get _effectiveDesktopTab {
    if (_downloadsSelected) return 2;
    if (widget.selectedIndex == 2) return 3;
    return widget.selectedIndex.clamp(0, 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    DesktopLifecycleCoordinator().attach(
      playerProvider: playerProvider,
      settingsProvider: settingsProvider,
    );
  }

  void _selectDesktopTab(int desktopTabIndex) {
    if (desktopTabIndex == 2) {
      setState(() {
        _downloadsSelected = true;
        _isSearchOpen = false;
      });
      final playerProvider = Provider.of<PlayerProvider>(
        context,
        listen: false,
      );
      if (playerProvider.isPlayerExpanded) {
        playerProvider.collapsePlayer();
      }
      return;
    }

    setState(() {
      _downloadsSelected = false;
      _isSearchOpen = false;
    });
    final mappedMainIndex = desktopTabIndex == 3 ? 2 : desktopTabIndex;
    widget.onItemTapped(mappedMainIndex);
  }

  String _resolveTopBarTitle(BuildContext context, int desktopTab) {
    if (_isSearchOpen) {
      final isZh = Localizations.localeOf(context).languageCode == 'zh';
      return isZh ? '搜索' : 'Search';
    }
    if (desktopTab == 0) {
      final isMusicMode = Provider.of<SettingsProvider>(
        context,
        listen: false,
      ).enableMusicPlayerMode;
      if (isMusicMode) {
        return _titleForMusicSection(context, widget.activeMusicSection);
      }
      return _titleForCategory(context, widget.activeDiscoverCategory);
    }
    if (desktopTab == 1) {
      return S.of(context).pages_tag_library;
    }
    if (desktopTab == 2) {
      return S.of(context).desktop_sidebar_downloads;
    }
    return S.of(context).pages_tag_settings;
  }

  String _titleForMusicSection(
    BuildContext context,
    MusicDiscoverSection? section,
  ) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    switch (section ?? MusicDiscoverSection.curated) {
      case MusicDiscoverSection.curated:
        return isZh ? '精选音乐' : 'For You';
      case MusicDiscoverSection.hot:
        return isZh ? '热歌精选' : 'Hot Hits';
      case MusicDiscoverSection.newMusic:
        return isZh ? '新歌分区' : 'New Releases';
      case MusicDiscoverSection.podcasts:
        return isZh ? '播客电台' : 'Podcasts';
      case MusicDiscoverSection.biliRecommend:
        return S.of(context).pages_discover_category_recommend;
      case MusicDiscoverSection.biliFeed:
        return S.of(context).pages_discover_category_feed;
      case MusicDiscoverSection.biliHistory:
        return S.of(context).pages_discover_category_history;
      case MusicDiscoverSection.biliSubscribe:
        return S.of(context).pages_discover_category_subscribe;
      case MusicDiscoverSection.biliLive:
        return S.of(context).pages_discover_category_live;
    }
  }

  String _titleForCategory(
    BuildContext context,
    DiscoverCategoryType? category,
  ) {
    switch (category ?? DiscoverCategoryType.recommend) {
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

  void _openSearch() {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.isPlayerExpanded) {
      playerProvider.collapsePlayer();
    }
    setState(() {
      _isSearchOpen = true;
    });
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      if (_downloadsSelected) {
        await _downloadedKey.currentState?.refresh();
      } else {
        await widget.onRefresh?.call();
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  bool get _isEditingText {
    final focus = FocusManager.instance.primaryFocus;
    return focus?.context?.widget is EditableText;
  }

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final playerProvider = Provider.of<PlayerProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final currentSong = playerProvider.currentSong;
    final isPlayerExpanded = playerProvider.isPlayerExpanded;
    final showFullPlayer = playerProvider.showFullPlayer;
    final desktopTab = _effectiveDesktopTab;
    final navPos = settingsProvider.desktopNavPosition;

    final bool showSidebar =
        navPos == DesktopNavPosition.side ||
        desktopTab == 0 ||
        desktopTab == 1;

    final Widget activeContent = _isSearchOpen
        ? SearchPage(
            embedded: true,
            onClose: () => setState(() => _isSearchOpen = false),
            onSongSelected: playerProvider.playSong,
          )
        : _downloadsSelected
        ? DownloadedSheet(key: _downloadedKey, asPage: true, showAppBar: false)
        : IndexedStack(index: widget.selectedIndex, children: widget.pages);

    final shell = Column(
      children: [
        DesktopTopBar(
          title: _resolveTopBarTitle(context, desktopTab),
          selectedIndex: desktopTab,
          navPosition: navPos,
          onSelectTab: _selectDesktopTab,
          onOpenSearch: _openSearch,
          onRefresh: _handleRefresh,
          isRefreshing: _isRefreshing,
          desktopLyricsEnabled: settingsProvider.desktopLyricsEnabled,
          onToggleDesktopLyrics: () => settingsProvider.setDesktopLyricsEnabled(
            !settingsProvider.desktopLyricsEnabled,
          ),
        ),
        Expanded(
          child: Row(
            children: [
              if (showSidebar)
                DesktopSidebar(
                  selectedIndex: desktopTab,
                  navPosition: navPos,
                  activeDiscoverCategory: widget.activeDiscoverCategory,
                  onSelectDiscoverCategory: (cat) {
                    setState(() {
                      _downloadsSelected = false;
                      _isSearchOpen = false;
                    });
                    widget.onSelectDiscoverCategory(cat);
                  },
                  activeMusicSection: widget.activeMusicSection,
                  onSelectMusicSection: (sec) {
                    setState(() {
                      _downloadsSelected = false;
                      _isSearchOpen = false;
                    });
                    widget.onSelectMusicSection?.call(sec);
                  },
                  onSelectMainTab: _selectDesktopTab,
                ),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      color: fluent.micaBackground,
                      child: activeContent,
                    ),
                    if (_isQueueDrawerOpen &&
                        currentSong != null &&
                        !playerProvider.isLiveMode)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 0,
                        child: DesktopPlaylistDrawer(
                          onClose: () {
                            setState(() {
                              _isQueueDrawerOpen = false;
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (currentSong != null)
          DesktopPlayerBar(
            song: currentSong,
            isQueueOpen: _isQueueDrawerOpen && !playerProvider.isLiveMode,
            onToggleQueue: () {
              setState(() {
                _isQueueDrawerOpen = !_isQueueDrawerOpen;
              });
            },
            onExpandPlayer: playerProvider.togglePlayerExpansion,
          ),
      ],
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): _handleRefresh,
        const SingleActivator(LogicalKeyboardKey.keyR, control: true):
            _handleRefresh,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _openSearch,
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _selectDesktopTab(0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _selectDesktopTab(1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _selectDesktopTab(2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            _selectDesktopTab(3),
        const SingleActivator(LogicalKeyboardKey.keyL, control: true): () {
          settingsProvider.setDesktopLyricsEnabled(
            !settingsProvider.desktopLyricsEnabled,
          );
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft, control: true): () {
          if (playerProvider.hasPrevious) playerProvider.playPrevious();
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight, control: true):
            () {
              if (playerProvider.hasNext) playerProvider.playNext();
            },
        const SingleActivator(LogicalKeyboardKey.space): () {
          if (!_isEditingText && playerProvider.currentSong != null) {
            playerProvider.togglePlayPause();
          }
        },
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (playerProvider.isPlayerExpanded) {
            playerProvider.collapsePlayer();
          } else if (_isQueueDrawerOpen) {
            setState(() => _isQueueDrawerOpen = false);
          } else if (_isSearchOpen) {
            setState(() => _isSearchOpen = false);
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (playerProvider.isPlayerExpanded) {
              playerProvider.collapsePlayer();
            } else if (_isQueueDrawerOpen) {
              setState(() {
                _isQueueDrawerOpen = false;
              });
            } else if (_isSearchOpen) {
              setState(() {
                _isSearchOpen = false;
              });
            }
          },
          child: Scaffold(
            backgroundColor: fluent.micaBackground,
            body: Column(
              children: [
                FluentTitleBar(
                  subtitle: currentSong != null
                      ? '${currentSong.title} - ${currentSong.artist}'
                      : null,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      shell,
                      if (showFullPlayer && currentSong != null)
                        Positioned.fill(
                          child: AnimatedSlide(
                            offset: isPlayerExpanded
                                ? Offset.zero
                                : const Offset(0, 1),
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            child: TickerMode(
                              enabled: isPlayerExpanded,
                              child: IgnorePointer(
                                ignoring: !isPlayerExpanded,
                                child: FluentFullPlayer(
                                  song: currentSong,
                                  onCollapse: playerProvider.collapsePlayer,
                                  onToggleQueue: () {
                                    playerProvider.collapsePlayer();
                                    setState(() => _isQueueDrawerOpen = true);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
