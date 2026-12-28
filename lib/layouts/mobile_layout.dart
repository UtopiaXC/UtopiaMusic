import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/player/full_player_card.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';

class MobileLayout extends StatefulWidget {
  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onItemTapped;

  const MobileLayout({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onItemTapped,
  });

  @override
  State<MobileLayout> createState() => _MobileLayoutState();
}

class _MobileLayoutState extends State<MobileLayout>
    with SingleTickerProviderStateMixin {
  static const double _sideInset = 14.0;
  static const double _barHeight = 58.0;
  static const double _collapsedOrbSize = 58.0;
  static const double _bottomGap = 10.0;
  static const double _orbToMiniGap = 10.0;
  static const double _miniExpandedHeight = 62.0;
  static const double _miniMd3ExpandedHeight = 64.0;
  static const double _miniToBarGap = 8.0;

  final GlobalKey _md3BarKey = GlobalKey();
  double? _measuredMd3BarHeight;
  bool _isBottomBarCollapsed = false;
  double _scrollDeltaAccumulator = 0.0;
  late final AnimationController _collapseController;
  late final Animation<double> _collapseAnim;

  @override
  void initState() {
    super.initState();
    _collapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _collapseAnim = CurvedAnimation(
      parent: _collapseController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant MobileLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex &&
        _isBottomBarCollapsed) {
      _setCollapsed(false);
    }
  }

  @override
  void dispose() {
    _collapseController.dispose();
    super.dispose();
  }

  void _setCollapsed(bool collapsed) {
    if (_isBottomBarCollapsed == collapsed) return;
    _scrollDeltaAccumulator = 0.0;
    setState(() {
      _isBottomBarCollapsed = collapsed;
    });
    if (collapsed) {
      _collapseController.forward();
    } else {
      _collapseController.reverse();
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    final metrics = notification.metrics;
    if (metrics.pixels <= 8.0) {
      if (_isBottomBarCollapsed) _setCollapsed(false);
      _scrollDeltaAccumulator = 0.0;
      return false;
    }

    if (metrics.pixels < 0 || metrics.pixels > metrics.maxScrollExtent) {
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta;
      if (delta == null || delta == 0) return false;

      if ((_scrollDeltaAccumulator > 0 && delta < 0) ||
          (_scrollDeltaAccumulator < 0 && delta > 0)) {
        _scrollDeltaAccumulator = 0.0;
      }
      _scrollDeltaAccumulator += delta;

      if (_scrollDeltaAccumulator > 22.0 &&
          metrics.pixels > 24.0 &&
          !_isBottomBarCollapsed) {
        _setCollapsed(true);
      } else if (_scrollDeltaAccumulator < -18.0 && _isBottomBarCollapsed) {
        _setCollapsed(false);
      }
    }
    return false;
  }

  IconData _activeTabIcon(int index) {
    switch (index) {
      case 1:
        return Icons.music_note;
      case 2:
        return Icons.settings;
      case 0:
      default:
        return Icons.explore;
    }
  }

  String _activeTabLabel(BuildContext context, int index) {
    switch (index) {
      case 1:
        return S.of(context).pages_tag_library;
      case 2:
        return S.of(context).pages_tag_settings;
      case 0:
      default:
        return S.of(context).pages_tag_discover;
    }
  }

  Widget _buildLiquidGlassTabBar({
    required BuildContext context,
    required double width,
    required bool useImpellerMorphPill,
    required EdgeInsets margin,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final LiquidGlassQuality quality = AppTheme.liquidGlassQualityOf(context);
    final bool isLowPower = quality == LiquidGlassQuality.lowPower;
    final bool isHigh = quality == LiquidGlassQuality.high;

    return lge.LiquidGlassTabBar(
      width: width,
      height: _barHeight,
      margin: margin,
      selectedIndex: widget.selectedIndex,
      onChanged: widget.onItemTapped,
      itemStyle: lge.LiquidGlassTabItemStyle(
        selectedColor: colorScheme.primary,
        unselectedColor: colorScheme.onSurfaceVariant,
        iconSize: 22,
        underGlassIconSize: 24,
        labelFontSize: 10.5,
        underGlassLabelFontSize: 10.5,
        selectedFontWeight: FontWeight.w600,
        unselectedFontWeight: FontWeight.w500,
      ),
      pillStyle: lge.LiquidGlassTabPillStyle(
        mode: useImpellerMorphPill
            ? lge.LiquidGlassPillMode.impellerOnly
            : lge.LiquidGlassPillMode.none,
        animated: true,
        color: colorScheme.primary.withValues(alpha: isDark ? 0.24 : 0.14),
      ),
      style: (isDark
              ? lge.LiquidGlassTabBar.defaultDarkStyle
              : lge.LiquidGlassTabBar.defaultStyle)
          .copyWith(
            color: AppTheme.frostedGlassBase(context),
            blur: isLowPower ? 1.5 : (isHigh ? 10.0 : 5.5),
            refractionIndex: isLowPower ? 1.05 : (isHigh ? 1.18 : 1.08),
            refractionWidth: isLowPower ? 8.0 : (isHigh ? 16.0 : 11.0),
            dispersion: isHigh ? 2.2 : 0.0,
            saturation: isHigh ? 1.28 : 1.14,
            liteGlass: isLowPower,
          ),
      items: [
        lge.LiquidGlassTabBarItem(
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore,
          label: S.of(context).pages_tag_discover,
        ),
        lge.LiquidGlassTabBarItem(
          icon: Icons.music_note_outlined,
          selectedIcon: Icons.music_note,
          label: S.of(context).pages_tag_library,
        ),
        lge.LiquidGlassTabBarItem(
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings,
          label: S.of(context).pages_tag_settings,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final currentSong = playerProvider.currentSong;
    final isPlayerExpanded = playerProvider.isPlayerExpanded;
    final showFullPlayer = playerProvider.showFullPlayer;
    final isPlaying = playerProvider.isPlaying;
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);

    final colorScheme = Theme.of(context).colorScheme;
    final double bottomSafe = MediaQuery.of(context).padding.bottom;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double expandedBarWidth = math.min(
      screenWidth - _sideInset * 2,
      360.0,
    );
    final double expandedBarLeft = (screenWidth - expandedBarWidth) / 2.0;
    final bool hasMini = currentSong != null && !isPlayerExpanded;
    final bool useImpellerMorphPill =
        AppTheme.liquidGlassQualityOf(context) == LiquidGlassQuality.high;

    final Widget pagesStack = NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: IndexedStack(index: widget.selectedIndex, children: widget.pages),
    );

    final Widget md3NavigationBar = MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: NavigationBar(
        key: _md3BarKey,
        selectedIndex: widget.selectedIndex,
        onDestinationSelected: widget.onItemTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: S.of(context).pages_tag_discover,
          ),
          NavigationDestination(
            icon: const Icon(Icons.music_note_outlined),
            selectedIcon: const Icon(Icons.music_note),
            label: S.of(context).pages_tag_library,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: S.of(context).pages_tag_settings,
          ),
        ],
      ),
    );

    if (!isLiquidGlass && !_isBottomBarCollapsed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _md3BarKey.currentContext;
        if (ctx == null) return;
        final renderObject = ctx.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          final measured = renderObject.size.height;
          if (measured > 0 &&
              (_measuredMd3BarHeight == null ||
                  (measured - _measuredMd3BarHeight!).abs() > 0.5)) {
            setState(() => _measuredMd3BarHeight = measured);
          }
        }
      });
    }

    final double expandedMd3BarHeight =
        _measuredMd3BarHeight ?? (80.0 + bottomSafe);
    final double expandedMiniHeight =
        isLiquidGlass ? _miniExpandedHeight : _miniMd3ExpandedHeight;

    final double contentBottomInset =
        (isLiquidGlass
            ? bottomSafe + _bottomGap + _barHeight
            : expandedMd3BarHeight) +
        (hasMini ? expandedMiniHeight + _miniToBarGap : 0.0);
    final MediaQueryData baseMq = MediaQuery.of(context);
    final Widget paddedPagesStack = MediaQuery(
      data: baseMq.copyWith(
        padding: baseMq.padding.copyWith(
          bottom: math.max(baseMq.padding.bottom, contentBottomInset),
        ),
      ),
      child: pagesStack,
    );

    final Widget bodyStack = AnimatedBuilder(
      animation: _collapseAnim,
      child: paddedPagesStack,
      builder: (context, child) {
        final double t = _collapseAnim.value;
        final double miniLeft = ui.lerpDouble(
          _sideInset,
          _sideInset + _collapsedOrbSize + _orbToMiniGap,
          t,
        )!;
        final double miniBottom = isLiquidGlass
            ? ui.lerpDouble(
                bottomSafe + _bottomGap + _barHeight + _miniToBarGap,
                bottomSafe + _bottomGap,
                t,
              )!
            : ui.lerpDouble(
                expandedMd3BarHeight + _miniToBarGap,
                bottomSafe + _bottomGap,
                t,
              )!;
        final double miniHeight = ui.lerpDouble(
          expandedMiniHeight,
          _barHeight,
          t,
        )!;

        final double barLeft = isLiquidGlass
            ? ui.lerpDouble(expandedBarLeft, _sideInset, t)!
            : ui.lerpDouble(0.0, _sideInset, t)!;
        final double barWidth = isLiquidGlass
            ? ui.lerpDouble(expandedBarWidth, _collapsedOrbSize, t)!
            : ui.lerpDouble(screenWidth, _collapsedOrbSize, t)!;
        final double barBottom = isLiquidGlass
            ? bottomSafe + _bottomGap
            : ui.lerpDouble(0.0, bottomSafe + _bottomGap, t)!;
        final double barHeight = isLiquidGlass
            ? _barHeight
            : ui.lerpDouble(expandedMd3BarHeight, _collapsedOrbSize, t)!;

        final Widget miniPlayerWidget = currentSong != null
            ? MiniPlayer(
                song: currentSong,
                isPlaying: isPlaying,
                compact: t > 0.45,
                externalMargin: true,
                onTap: playerProvider.togglePlayerExpansion,
                onPlayPause: playerProvider.togglePlayPause,
                onNext: playerProvider.hasNext ? playerProvider.playNext : null,
                onPrevious: playerProvider.hasPrevious
                    ? playerProvider.playPrevious
                    : null,
                onClose: playerProvider.closePlayer,
              )
            : const SizedBox.shrink();

        return Stack(
          children: [
            child!,
            if (!isLiquidGlass && t == 0.0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (currentSong != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: _sideInset,
                          right: _sideInset,
                          bottom: _miniToBarGap,
                        ),
                        child: AnimatedSlide(
                          offset: hasMini ? Offset.zero : const Offset(0, 1.5),
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: IgnorePointer(
                            ignoring: !hasMini,
                            child: miniPlayerWidget,
                          ),
                        ),
                      ),
                    md3NavigationBar,
                  ],
                ),
              )
            else ...[
              Positioned(
                left: miniLeft,
                right: _sideInset,
                bottom: miniBottom,
                height: miniHeight,
                child: AnimatedSlide(
                  offset: hasMini ? Offset.zero : const Offset(0, 1.5),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: IgnorePointer(
                    ignoring: !hasMini,
                    child: miniPlayerWidget,
                  ),
                ),
              ),
              if (isLiquidGlass)
                if (t == 0.0)
                  useImpellerMorphPill
                      ? Positioned.fill(
                          child: _buildLiquidGlassTabBar(
                            context: context,
                            width: expandedBarWidth,
                            useImpellerMorphPill: true,
                            margin: const EdgeInsets.only(bottom: _bottomGap),
                          ),
                        )
                      : Positioned(
                          left: expandedBarLeft,
                          bottom: bottomSafe + _bottomGap,
                          width: expandedBarWidth,
                          height: _barHeight,
                          child: _buildLiquidGlassTabBar(
                            context: context,
                            width: expandedBarWidth,
                            useImpellerMorphPill: false,
                            margin: EdgeInsets.zero,
                          ),
                        )
                else
                  Positioned(
                    left: barLeft,
                    bottom: barBottom,
                    width: barWidth,
                    height: _barHeight,
                    child: Semantics(
                      button: true,
                      label: _activeTabLabel(context, widget.selectedIndex),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _setCollapsed(false),
                        child: LiquidGlassContainer(
                          width: barWidth,
                          height: _barHeight,
                          borderRadius: BorderRadius.circular(_barHeight / 2),
                          highContrastScrim: true,
                          elevated: true,
                          blurSigma: 6.0,
                          refractionStrength: 16.0,
                          bezelWidth: 12.0,
                          child: Center(
                            child: Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: Icon(
                                _activeTabIcon(widget.selectedIndex),
                                color: colorScheme.primary,
                                size: 25,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
              else
                Positioned(
                  left: barLeft,
                  bottom: barBottom,
                  width: barWidth,
                  height: barHeight,
                  child: Semantics(
                    button: true,
                    label: _activeTabLabel(context, widget.selectedIndex),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _setCollapsed(false),
                      child: Material(
                        color: colorScheme.surfaceContainerHigh,
                        elevation: 3.0,
                        shadowColor: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(
                          ui.lerpDouble(0.0, _collapsedOrbSize / 2, t)!,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (t < 0.7)
                              Opacity(
                                opacity: (1.0 - t / 0.7).clamp(0.0, 1.0),
                                child: OverflowBox(
                                  minWidth: screenWidth,
                                  maxWidth: screenWidth,
                                  minHeight: expandedMd3BarHeight,
                                  maxHeight: expandedMd3BarHeight,
                                  alignment: Alignment.bottomLeft,
                                  child: md3NavigationBar,
                                ),
                              ),
                            Opacity(
                              opacity: ((t - 0.25) / 0.75).clamp(0.0, 1.0),
                              child: Center(
                                child: Icon(
                                  _activeTabIcon(widget.selectedIndex),
                                  color: colorScheme.primary,
                                  size: 25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (playerProvider.isPlayerExpanded) {
          playerProvider.collapsePlayer();
        }
      },
      child: Stack(
        children: [
          TickerMode(
            enabled: !isPlayerExpanded,
            child: Scaffold(
              extendBody: true,
              body: bodyStack,
            ),
          ),
          if (showFullPlayer && currentSong != null)
            Positioned.fill(
              child: AnimatedSlide(
                offset: isPlayerExpanded ? Offset.zero : const Offset(0, 1),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: TickerMode(
                  enabled: isPlayerExpanded,
                  child: IgnorePointer(
                    ignoring: !isPlayerExpanded,
                    child: RepaintBoundary(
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
                ),
              ),
            ),
        ],
      ),
    );
  }
}
