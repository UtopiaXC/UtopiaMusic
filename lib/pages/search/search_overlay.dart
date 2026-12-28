import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/pages/search/fragment/search_live_fragment.dart';
import 'package:utopia_music/pages/search/fragment/search_user_fragment.dart';
import 'package:utopia_music/pages/search/fragment/search_video_fragment.dart';
import 'package:utopia_music/pages/search/widgets/search_history.dart';
import 'package:utopia_music/pages/search/widgets/search_suggest.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/player/full_player_card.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';

const String _tag = 'SEARCH_OVERLAY';

/// Resolves the global screen [Rect] of the widget owning [context], falling
/// back to the top-right corner when unavailable.
Rect? resolveSearchOriginRect(BuildContext? context) {
  if (context == null) return null;
  try {
    final renderObj = context.findRenderObject();
    if (renderObj is RenderBox && renderObj.hasSize && renderObj.attached) {
      final topLeft = renderObj.localToGlobal(Offset.zero);
      return topLeft & renderObj.size;
    }
  } catch (_) {}
  return null;
}

/// Opens the unified full-screen 85% frosted-glass search overlay expanding
/// radially from [originRect] (typically the tapped search button), styled
/// after iOS home-screen Spotlight search.
Future<void> showSearchOverlay(
  BuildContext context, {
  required Function(Song) onSongSelected,
  Rect? originRect,
  BuildContext? originContext,
}) {
  final Rect? resolvedOrigin =
      originRect ?? resolveSearchOriginRect(originContext);

  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (routeContext, animation, secondaryAnimation) {
        return _SearchOverlayScreen(onSongSelected: onSongSelected);
      },
      transitionsBuilder:
          (routeContext, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final size = MediaQuery.sizeOf(routeContext);
            final Offset center =
                resolvedOrigin?.center ?? Offset(size.width - 36, 48);
            final double startRadius =
                resolvedOrigin != null
                    ? resolvedOrigin.shortestSide * 0.5
                    : 20.0;
            final double endRadius = _maxDistanceToCorner(center, size);

            return AnimatedBuilder(
              animation: curved,
              child: child,
              builder: (context, overlayChild) {
                final double t = curved.value;
                final double radius = ui.lerpDouble(
                  startRadius,
                  endRadius,
                  t,
                )!;
                return ClipPath(
                  clipper: _RadialRevealClipper(center: center, radius: radius),
                  child: Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: overlayChild,
                  ),
                );
              },
            );
          },
    ),
  );
}

double _maxDistanceToCorner(Offset origin, Size size) {
  final corners = [
    Offset.zero,
    Offset(size.width, 0),
    Offset(0, size.height),
    Offset(size.width, size.height),
  ];
  double maxDist = 0.0;
  for (final c in corners) {
    final d = (c - origin).distance;
    if (d > maxDist) maxDist = d;
  }
  return maxDist;
}

class _RadialRevealClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;

  const _RadialRevealClipper({required this.center, required this.radius});

  @override
  Path getClip(Size size) {
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: math.max(0.0, radius)));
  }

  @override
  bool shouldReclip(covariant _RadialRevealClipper oldClipper) {
    return oldClipper.center != center || oldClipper.radius != radius;
  }
}

class _SearchOverlayScreen extends StatefulWidget {
  final Function(Song) onSongSelected;

  const _SearchOverlayScreen({required this.onSongSelected});

  @override
  State<_SearchOverlayScreen> createState() => _SearchOverlayScreenState();
}

class _SearchOverlayScreenState extends State<_SearchOverlayScreen>
    with SingleTickerProviderStateMixin {
  static const String _historyKey = 'search_history';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final TabController _tabController;
  final SearchApi _searchApi = SearchApi();

  String _currentKeyword = '';
  int _searchTimestamp = 0;
  bool _hasSubmitted = false;
  bool _hasInputText = false;
  List<String> _history = [];
  List<String> _suggestions = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    _searchController.addListener(_onSearchChanged);
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _history = prefs.getStringList(_historyKey) ?? [];
    });
  }

  Future<void> _addHistory(String keyword) async {
    if (keyword.isEmpty) return;
    final settingsProvider = context.read<SettingsProvider>();
    if (!settingsProvider.saveSearchHistory) return;

    final prefs = await SharedPreferences.getInstance();
    final history = List<String>.from(prefs.getStringList(_historyKey) ?? []);
    history.remove(keyword);
    history.insert(0, keyword);
    final limit = settingsProvider.searchHistoryLimit;
    final trimmed =
        history.length > limit ? history.sublist(0, limit) : history;
    await prefs.setStringList(_historyKey, trimmed);
    if (mounted) {
      setState(() => _history = trimmed);
    }
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    if (mounted) {
      setState(() => _history = []);
    }
  }

  Future<void> _removeHistoryItem(String keyword) async {
    final prefs = await SharedPreferences.getInstance();
    final history = List<String>.from(prefs.getStringList(_historyKey) ?? []);
    history.remove(keyword);
    await prefs.setStringList(_historyKey, history);
    if (mounted) {
      setState(() => _history = history);
    }
  }

  void _onSearchChanged() {
    final text = _searchController.text;
    final hasText = text.isNotEmpty;
    if (hasText != _hasInputText && mounted) {
      setState(() => _hasInputText = hasText);
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      final q = _searchController.text.trim();
      if (q.isEmpty) {
        setState(() {
          _suggestions = [];
          _hasSubmitted = false;
        });
      } else {
        _fetchSuggestions(q);
      }
    });
  }

  Future<void> _fetchSuggestions(String keyword) async {
    final settingsProvider = context.read<SettingsProvider>();
    if (!settingsProvider.showSearchSuggest) return;
    try {
      final result = await _searchApi.getSearchSuggestions(keyword);
      if (mounted && _searchController.text.trim() == keyword) {
        setState(() => _suggestions = result);
      }
    } catch (e) {
      Log.w(_tag, 'Failed to fetch search suggestions: $e');
      if (mounted) setState(() => _suggestions = []);
    }
  }

  void _doSearch(String rawKeyword) {
    final keyword = rawKeyword.trim();
    if (keyword.isEmpty) return;
    _searchController.text = keyword;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: keyword.length),
    );
    _addHistory(keyword);
    setState(() {
      _currentKeyword = keyword;
      _searchTimestamp = DateTime.now().millisecondsSinceEpoch;
      _hasSubmitted = true;
      _suggestions = [];
    });
    _searchFocusNode.unfocus();
  }

  void _handleSongSelected(Song song) {
    _searchFocusNode.unfocus();
    widget.onSongSelected(song);
  }

  void _close() {
    _searchFocusNode.unfocus();
    Navigator.of(context).maybePop();
  }

  Widget _buildSearchInput({
    required BuildContext context,
    required bool isLiquidGlass,
    required bool isDesktop,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = S.of(context);

    final textField = TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      style: TextStyle(
        color: colorScheme.onSurface,
        fontSize: isDesktop ? 14.5 : 15.5,
      ),
      decoration: InputDecoration(
        hintText: l10n.pages_search_hint_search_input,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
      onSubmitted: _doSearch,
      onTap: () {
        if (_hasSubmitted && _searchController.text.trim().isNotEmpty) {
          _fetchSuggestions(_searchController.text.trim());
        }
      },
    );

    final inputRow = Row(
      children: [
        Icon(
          Icons.search_rounded,
          size: 20,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(child: textField),
        if (_hasInputText)
          GestureDetector(
            onTap: () {
              _searchController.clear();
              setState(() {
                _hasInputText = false;
                _suggestions = [];
                _hasSubmitted = false;
              });
              _searchFocusNode.requestFocus();
            },
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.cancel_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
            ),
          ),
      ],
    );

    if (isLiquidGlass) {
      return LiquidGlassInput(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: inputRow,
      );
    }

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: inputRow,
    );
  }

  Widget _buildTabSelector({
    required BuildContext context,
    required bool isLiquidGlass,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = S.of(context);
    final labels = [
      l10n.pages_search_tag_live,
      l10n.pages_search_tag_video,
      l10n.pages_search_tag_user,
    ];

    if (isLiquidGlass) {
      return lge.LiquidGlassBatch(
        child: AnimatedBuilder(
          animation: _tabController.animation ?? _tabController,
          builder: (context, _) {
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
                      onTap: () => _tabController.animateTo(i),
                      child: Center(
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      );
    }

    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(19),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(3),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        labelColor: colorScheme.onPrimary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        tabs: labels.map((l) => Tab(text: l)).toList(),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required bool isLiquidGlass,
    required bool showHistory,
    required bool showSuggest,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = S.of(context);

    if (showSuggest && _suggestions.isNotEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.28),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: SearchSuggest(
              suggestions: _suggestions,
              onSelected: _doSearch,
            ),
          ),
        ],
      );
    }

    if (!_hasSubmitted) {
      if (showHistory && _history.isNotEmpty) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.28),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SearchHistory(
                history: _history,
                onSearch: _doSearch,
                onDelete: _removeHistoryItem,
                onClear: _clearHistory,
              ),
            ),
          ],
        );
      }

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_rounded,
              size: 48,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.pages_search_hint_search_input,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return TabBarView(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isDesktop && AppTheme.isLiquidGlass(context);
    final settingsProvider = context.watch<SettingsProvider>();
    final playerProvider = context.watch<PlayerProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentSong = playerProvider.currentSong;
    final isPlayerExpanded = playerProvider.isPlayerExpanded;
    final showFullPlayer = playerProvider.showFullPlayer;

    final double blurSigma = isLiquidGlass
        ? (settingsProvider.liquidGlassQuality == LiquidGlassQuality.high
              ? 32.0
              : (settingsProvider.liquidGlassQuality ==
                        LiquidGlassQuality.lowPower
                    ? 14.0
                    : 24.0))
        : 24.0;

    // 85% frosted translucent backdrop surface for iOS Spotlight visual unity.
    final Color backdropColor = (isDark
            ? const Color(0xFF141418)
            : colorScheme.surface)
        .withValues(alpha: 0.85);

    final bool showSuggest =
        settingsProvider.showSearchSuggest &&
        _searchFocusNode.hasFocus &&
        _searchController.text.trim().isNotEmpty &&
        _suggestions.isNotEmpty;
    final bool showHistory = settingsProvider.saveSearchHistory;

    final double maxContentWidth = isDesktop ? 980.0 : double.infinity;

    final Widget searchContent = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        if (!_hasSubmitted && _searchController.text.trim().isEmpty) {
          _searchFocusNode.unfocus();
        } else {
          _searchFocusNode.unfocus();
        }
      },
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(color: backdropColor),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSearchInput(
                              context: context,
                              isLiquidGlass: isLiquidGlass,
                              isDesktop: isDesktop,
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (isLiquidGlass)
                            LiquidGlassIconButton(
                              size: 42,
                              icon: const Icon(Icons.close_rounded, size: 20),
                              tooltip: S.of(context).common_close,
                              onPressed: _close,
                            )
                          else
                            TextButton(
                              onPressed: _close,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(52, 42),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              child: Text(S.of(context).common_cancel),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _buildTabSelector(
                        context: context,
                        isLiquidGlass: isLiquidGlass,
                      ),
                    ),
                    Expanded(
                      child: _buildBody(
                        context: context,
                        isLiquidGlass: isLiquidGlass,
                        showHistory: showHistory,
                        showSuggest: showSuggest,
                      ),
                    ),
                    if (!isDesktop && currentSong != null && !isPlayerExpanded)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          14,
                          4,
                          14,
                          10 + MediaQuery.of(context).viewInsets.bottom,
                        ),
                        child: MiniPlayer(
                          song: currentSong,
                          isPlaying: playerProvider.isPlaying,
                          externalMargin: true,
                          onTap: () {
                            _searchFocusNode.unfocus();
                            playerProvider.togglePlayerExpansion();
                          },
                          onPlayPause: playerProvider.togglePlayPause,
                          onNext: playerProvider.hasNext
                              ? playerProvider.playNext
                              : null,
                          onPrevious: playerProvider.hasPrevious
                              ? playerProvider.playPrevious
                              : null,
                          onClose: playerProvider.closePlayer,
                        ),
                      )
                    else
                      SizedBox(
                        height: MediaQuery.of(context).viewInsets.bottom,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (playerProvider.isPlayerExpanded) {
            playerProvider.collapsePlayer();
          } else {
            _close();
          }
        },
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (playerProvider.isPlayerExpanded) {
            playerProvider.collapsePlayer();
          } else {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(child: searchContent),
              if (!isDesktop && showFullPlayer && currentSong != null)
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
            ],
          ),
        ),
      ),
    );
  }
}
