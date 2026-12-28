import 'dart:async';
import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/widgets/player/full_player_card.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';
import 'package:utopia_music/pages/search/widgets/search_history.dart';
import 'package:utopia_music/pages/search/widgets/search_suggest.dart';
import 'package:utopia_music/pages/search/fragment/search_live_fragment.dart';
import 'package:utopia_music/pages/search/fragment/search_user_fragment.dart';
import 'package:utopia_music/pages/search/fragment/search_video_fragment.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/layouts/desktop/desktop_player_bar.dart';
import 'package:utopia_music/layouts/desktop/fluent_full_player.dart';
import 'package:utopia_music/layouts/desktop/fluent_title_bar.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';

const String _tag = "SEARCH_PAGE";

class SearchPage extends StatefulWidget {
  final Function(Song) onSongSelected;
  final bool embedded;
  final VoidCallback? onClose;

  const SearchPage({
    super.key,
    required this.onSongSelected,
    this.embedded = false,
    this.onClose,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late TabController _tabController;
  String _currentKeyword = '';
  int _searchTimestamp = 0;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _historyOverlay;
  OverlayEntry? _suggestOverlay;
  List<String> _history = [];
  List<String> _suggestions = [];
  static const String _historyKey = 'search_history';
  final SearchApi _searchApi = SearchApi();
  Timer? _debounce;
  Timer? _focusLostTimer;
  int _selectedTabIndex = 1;
  bool _hasInputText = false;

  bool get _isDesktopUi =>
      widget.embedded || PlatformUtils.isDesktop || FluentTheme.isFluent(context);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    _tabController.addListener(_onTabChanged);
    _searchController.addListener(_onSearchChanged);
    _loadHistory().then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _searchFocusNode.requestFocus();
        if (_searchController.text.isEmpty) {
          _showHistoryOverlay();
        }
      });
    });

    _searchFocusNode.addListener(_onFocusChanged);
  }

  void _onTabChanged() {
    if (mounted && _tabController.index != _selectedTabIndex) {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    }
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {});
    if (_searchFocusNode.hasFocus) {
      _focusLostTimer?.cancel();
      if (_searchController.text.isEmpty) {
        _showHistoryOverlay();
      } else {
        _showSuggestOverlay();
      }
    } else {
      _focusLostTimer?.cancel();
      _focusLostTimer = Timer(const Duration(milliseconds: 200), () {
        if (mounted && !_searchFocusNode.hasFocus) {
          _removeHistoryOverlay();
          _removeSuggestOverlay();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _removeHistoryOverlay();
    _removeSuggestOverlay();
    _debounce?.cancel();
    _focusLostTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _history = prefs.getStringList(_historyKey) ?? [];
      });
    }
  }

  Future<void> _addHistory(String keyword) async {
    if (keyword.isEmpty) return;

    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    if (!settingsProvider.saveSearchHistory) return;

    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];
    history.remove(keyword);
    history.insert(0, keyword);

    final limit = settingsProvider.searchHistoryLimit;
    if (history.length > limit) {
      history = history.sublist(0, limit);
    }

    await prefs.setStringList(_historyKey, history);
    if (mounted) {
      setState(() {
        _history = history;
      });
    }
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    if (mounted) {
      setState(() {
        _history = [];
      });
      _removeHistoryOverlay();
      _showHistoryOverlay();
    }
  }

  Future<void> _removeHistoryItem(String keyword) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];
    history.remove(keyword);
    await prefs.setStringList(_historyKey, history);
    if (mounted) {
      setState(() {
        _history = history;
      });
      _removeHistoryOverlay();
      _showHistoryOverlay();
    }
  }

  void _onSearchChanged() {
    final hasText = _searchController.text.isNotEmpty;
    if (hasText != _hasInputText && mounted) {
      setState(() => _hasInputText = hasText);
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      final text = _searchController.text;
      if (text.isEmpty) {
        _removeSuggestOverlay();
        if (_searchFocusNode.hasFocus) {
          _showHistoryOverlay();
        }
      } else {
        _removeHistoryOverlay();
        _fetchSuggestions(text);
      }
    });
  }

  Future<void> _fetchSuggestions(String keyword) async {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    if (!settingsProvider.showSearchSuggest) return;

    try {
      final suggestions = await _searchApi.getSearchSuggestions(keyword);
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
        });

        if (_suggestions.isNotEmpty && _searchFocusNode.hasFocus) {
          _showSuggestOverlay();
        } else {
          _removeSuggestOverlay();
        }
      }
    } catch (e) {
      Log.w(_tag, '搜索建议获取失败: $e');
      if (mounted) _removeSuggestOverlay();
    }
  }

  void _showHistoryOverlay() {
    _removeSuggestOverlay();
    if (_historyOverlay != null) return;

    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    if (!settingsProvider.saveSearchHistory) return;

    if (_history.isEmpty) return;

    final bool isDesktop = _isDesktopUi;
    final fluent = FluentTheme.of(context);
    final double width = isDesktop
        ? (_layerLink.leaderSize?.width ?? 480)
        : (MediaQuery.of(context).size.width - 112);
    final double offsetY = isDesktop
        ? ((_layerLink.leaderSize?.height ?? 34) + 6)
        : 50;

    _historyOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                _removeHistoryOverlay();
                _searchFocusNode.unfocus();
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, offsetY),
              child: isDesktop
                  ? Material(
                      elevation: 10,
                      color: fluent.elevatedSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(fluent.radiusLarge),
                        side: BorderSide(color: fluent.borderStrong, width: 1),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SearchHistory(
                        history: _history,
                        onSearch: _doSearch,
                        onDelete: _removeHistoryItem,
                        onClear: _clearHistory,
                      ),
                    )
                  : AppTheme.isLiquidGlass(context)
                  ? LiquidGlassContainer(
                      borderRadius: BorderRadius.circular(20),
                      highContrastScrim: true,
                      blurSigma: 12.0,
                      refractionStrength: 16.0,
                      child: SearchHistory(
                        history: _history,
                        onSearch: _doSearch,
                        onDelete: _removeHistoryItem,
                        onClear: _clearHistory,
                      ),
                    )
                  : Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(8),
                      color: Theme.of(context).colorScheme.surface,
                      child: SearchHistory(
                        history: _history,
                        onSearch: _doSearch,
                        onDelete: _removeHistoryItem,
                        onClear: _clearHistory,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_historyOverlay!);
  }

  void _showSuggestOverlay() {
    _removeHistoryOverlay();
    if (_suggestOverlay != null) {
      _suggestOverlay!.remove();
      _suggestOverlay = null;
    }

    if (_suggestions.isEmpty) return;
    final bool isDesktop = _isDesktopUi;
    final fluent = FluentTheme.of(context);
    final Size? leaderSize = _layerLink.leaderSize;
    final double width =
        leaderSize?.width ??
        (isDesktop ? 480 : MediaQuery.of(context).size.width - 80);

    _suggestOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                _removeSuggestOverlay();
                _searchFocusNode.unfocus();
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(
                0,
                (leaderSize?.height ?? (isDesktop ? 34 : 50)) + 6,
              ),
              child: isDesktop
                  ? Material(
                      elevation: 10,
                      color: fluent.elevatedSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(fluent.radiusLarge),
                        side: BorderSide(color: fluent.borderStrong, width: 1),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 300),
                        child: SearchSuggest(
                          suggestions: _suggestions,
                          onSelected: _doSearch,
                        ),
                      ),
                    )
                  : AppTheme.isLiquidGlass(context)
                  ? LiquidGlassContainer(
                      borderRadius: BorderRadius.circular(20),
                      highContrastScrim: true,
                      blurSigma: 12.0,
                      refractionStrength: 16.0,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 300),
                        child: SearchSuggest(
                          suggestions: _suggestions,
                          onSelected: _doSearch,
                        ),
                      ),
                    )
                  : Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(8),
                      color: Theme.of(context).colorScheme.surface,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 300),
                        child: SearchSuggest(
                          suggestions: _suggestions,
                          onSelected: _doSearch,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_suggestOverlay!);
  }

  void _removeHistoryOverlay() {
    _historyOverlay?.remove();
    _historyOverlay = null;
  }

  void _removeSuggestOverlay() {
    _suggestOverlay?.remove();
    _suggestOverlay = null;
  }

  void _doSearch(String keyword) {
    if (keyword.isEmpty) return;
    _searchController.text = keyword;
    _addHistory(keyword);
    setState(() {
      _currentKeyword = keyword;
      _searchTimestamp = DateTime.now().millisecondsSinceEpoch;
    });
    _removeHistoryOverlay();
    _removeSuggestOverlay();
    _searchFocusNode.unfocus();
  }

  void _handleSongSelected(Song song) {
    _searchFocusNode.unfocus();
    widget.onSongSelected(song);
  }

  void _handleClosePressed() {
    _searchFocusNode.unfocus();
    _removeHistoryOverlay();
    _removeSuggestOverlay();
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Widget _buildDesktopWorkspace(BuildContext context) {
    final fluent = FluentTheme.of(context);

    final searchBar = Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: fluent.layerSurface,
        border: Border(bottom: BorderSide(color: fluent.borderSubtle, width: 1)),
      ),
      child: Row(
        children: [
          FluentIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: S.of(context).common_retract,
            onPressed: _handleClosePressed,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CompositedTransformTarget(
              link: _layerLink,
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: fluent.controlFill,
                  borderRadius: BorderRadius.circular(fluent.radiusMedium),
                  border: Border.all(
                    color: _searchFocusNode.hasFocus
                        ? fluent.accent
                        : fluent.borderSubtle,
                    width: _searchFocusNode.hasFocus ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: fluent.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        style: TextStyle(
                          fontSize: 13,
                          color: fluent.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: S.of(context).pages_search_hint_search_input,
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: fluent.textSecondary,
                          ),
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: _doSearch,
                        autofocus: true,
                        onTap: () {
                          if (_searchController.text.isEmpty) {
                            _showHistoryOverlay();
                          } else {
                            _showSuggestOverlay();
                          }
                        },
                      ),
                    ),
                    if (_hasInputText)
                      FluentIconButton(
                        icon: Icons.close,
                        size: 24,
                        iconSize: 14,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _hasInputText = false);
                          _searchFocusNode.requestFocus();
                          _showHistoryOverlay();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FluentButton(
            primary: true,
            onPressed: () => _doSearch(_searchController.text),
            child: Text(S.of(context).common_search),
          ),
          const SizedBox(width: 14),
          FluentSegmentedControl<int>(
            value: _selectedTabIndex,
            onChanged: (idx) {
              setState(() => _selectedTabIndex = idx);
              _tabController.animateTo(idx);
            },
            items: [
              FluentSegmentItem(
                value: 1,
                label: S.of(context).pages_search_tag_video,
              ),
              FluentSegmentItem(
                value: 2,
                label: S.of(context).pages_search_tag_user,
              ),
              FluentSegmentItem(
                value: 0,
                label: S.of(context).pages_search_tag_live,
              ),
            ],
          ),
        ],
      ),
    );

    final content = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _searchFocusNode.unfocus();
        _removeHistoryOverlay();
        _removeSuggestOverlay();
      },
      child: Container(
        color: fluent.micaBackground,
        child: TabBarView(
          controller: _tabController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            SearchLiveFragment(
              keyword: _currentKeyword,
              searchTimestamp: _searchTimestamp,
            ),
            SearchVideoFragment(
              onSongSelected: _handleSongSelected,
              keyword: _currentKeyword,
              searchTimestamp: _searchTimestamp,
            ),
            SearchUserFragment(
              onSongSelected: _handleSongSelected,
              keyword: _currentKeyword,
            ),
          ],
        ),
      ),
    );

    return Column(
      children: [
        searchBar,
        Expanded(child: content),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktopUi;
    if (isDesktop) {
      if (widget.embedded) {
        return _buildDesktopWorkspace(context);
      }

      final fluent = FluentTheme.of(context);
      return Consumer<PlayerProvider>(
        builder: (context, playerProvider, _) {
          final currentSong = playerProvider.currentSong;
          final isPlayerExpanded = playerProvider.isPlayerExpanded;
          final showFullPlayer = playerProvider.showFullPlayer;

          if (isPlayerExpanded && _searchFocusNode.hasFocus) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _searchFocusNode.unfocus();
            });
          }

          return Scaffold(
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
                      Column(
                        children: [
                          Expanded(child: _buildDesktopWorkspace(context)),
                          if (currentSong != null)
                            DesktopPlayerBar(
                              song: currentSong,
                              isQueueOpen: false,
                              onToggleQueue:
                                  playerProvider.togglePlayerExpansion,
                              onExpandPlayer:
                                  playerProvider.togglePlayerExpansion,
                            ),
                        ],
                      ),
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
                                  onToggleQueue: playerProvider.collapsePlayer,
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
          );
        },
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final playerProvider = Provider.of<PlayerProvider>(
          context,
          listen: false,
        );
        if (playerProvider.isPlayerExpanded) {
          playerProvider.collapsePlayer();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Consumer<PlayerProvider>(
        builder: (context, playerProvider, child) {
          final currentSong = playerProvider.currentSong;
          final isPlayerExpanded = playerProvider.isPlayerExpanded;
          final showFullPlayer = playerProvider.showFullPlayer;
          final isPlaying = playerProvider.isPlaying;
          if (isPlayerExpanded && _searchFocusNode.hasFocus) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _searchFocusNode.unfocus();
            });
          }

          final bool isLiquidGlass = AppTheme.isLiquidGlass(context);

          final searchTextField = TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            decoration: InputDecoration(
              hintText: S.of(context).pages_search_hint_search_input,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            style: TextStyle(color: colorScheme.onSurface),
            textInputAction: TextInputAction.search,
            onSubmitted: _doSearch,
            autofocus: true,
            onTap: () {
              if (_searchController.text.isEmpty) {
                _showHistoryOverlay();
              } else {
                _showSuggestOverlay();
              }
            },
          );

          final Widget scaffold = Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: AppBar(
              titleSpacing: isLiquidGlass ? 4 : null,
              title: CompositedTransformTarget(
                link: _layerLink,
                child: isLiquidGlass
                    ? LiquidGlassInput(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: searchTextField),
                          ],
                        ),
                      )
                    : searchTextField,
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: LiquidGlassIconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => _doSearch(_searchController.text),
                  ),
                ),
              ],
              bottom: isLiquidGlass
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(50),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: lge.LiquidGlassBatch(
                          child: AnimatedBuilder(
                            animation:
                                _tabController.animation ?? _tabController,
                            builder: (context, _) {
                              final labels = [
                                S.of(context).pages_search_tag_live,
                                S.of(context).pages_search_tag_video,
                                S.of(context).pages_search_tag_user,
                              ];
                              final int activeIdx =
                                  (_tabController.animation?.value ??
                                          _tabController.index.toDouble())
                                      .round()
                                      .clamp(0, labels.length - 1);
                              return Row(
                                children: List.generate(labels.length, (i) {
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: i < labels.length - 1 ? 8 : 0,
                                      ),
                                      child: LiquidGlassPill(
                                        height: 36,
                                        selected: activeIdx == i,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        onTap: () =>
                                            _tabController.animateTo(i),
                                        child: Center(
                                          child: Text(
                                            labels[i],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                      ),
                    )
                  : TabBar(
                      controller: _tabController,
                      tabs: [
                        Tab(text: S.of(context).pages_search_tag_live),
                        Tab(text: S.of(context).pages_search_tag_video),
                        Tab(text: S.of(context).pages_search_tag_user),
                      ],
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorWeight: 3,
                      labelColor: colorScheme.primary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                    ),
            ),
            body: GestureDetector(
              onTap: () {
                _searchFocusNode.unfocus();
                _removeHistoryOverlay();
                _removeSuggestOverlay();
              },
              child: Column(
                children: [
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        SearchLiveFragment(
                          keyword: _currentKeyword,
                          searchTimestamp: _searchTimestamp,
                        ),
                        SearchVideoFragment(
                          onSongSelected: _handleSongSelected,
                          keyword: _currentKeyword,
                          searchTimestamp: _searchTimestamp,
                        ),
                        SearchUserFragment(
                          onSongSelected: _handleSongSelected,
                          keyword: _currentKeyword,
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: (currentSong != null && !isPlayerExpanded)
                        ? 80 +
                              MediaQuery.of(context).viewInsets.bottom +
                              MediaQuery.of(context).padding.bottom
                        : MediaQuery.of(context).viewInsets.bottom,
                  ),
                ],
              ),
            ),
          );

          return Stack(
            children: [
              scaffold,
              if (showFullPlayer && currentSong != null)
                Positioned.fill(
                  child: AnimatedSlide(
                    offset: isPlayerExpanded ? Offset.zero : const Offset(0, 1),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: FullPlayerPage(
                        song: currentSong,
                        onCollapse: playerProvider.collapsePlayer,
                        onSongSelected: playerProvider.playSong,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.of(context).viewInsets.bottom,
                child: AnimatedSlide(
                  offset: (currentSong != null && !isPlayerExpanded)
                      ? Offset.zero
                      : const Offset(0, 1),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    height: (currentSong != null && !isPlayerExpanded)
                        ? 80 + MediaQuery.of(context).padding.bottom
                        : 0,
                    child: currentSong != null
                        ? SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MiniPlayer(
                                  song: currentSong,
                                  isPlaying: isPlaying,
                                  onTap: () {
                                    _searchFocusNode.unfocus();
                                    playerProvider.togglePlayerExpansion();
                                  },
                                  onPlayPause: playerProvider.togglePlayPause,
                                  onNext: () {},
                                  onPrevious: () {},
                                  onClose: playerProvider.closePlayer,
                                ),
                                SizedBox(
                                  height: MediaQuery.of(context).padding.bottom,
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
