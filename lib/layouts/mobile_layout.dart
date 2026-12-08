import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/player/full_player_card.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';

class MobileLayout extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final currentSong = playerProvider.currentSong;
    final isPlayerExpanded = playerProvider.isPlayerExpanded;
    final isPlaying = playerProvider.isPlaying;
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
    final double bottomSafe = MediaQuery.of(context).padding.bottom;
    final double floatingBarHeight = 64.0;
    final double floatingBarBottom = bottomSafe + 10.0;
    final double miniPlayerBottom = isLiquidGlass
        ? floatingBarBottom + floatingBarHeight + 4.0
        : 0.0;

    final bodyStack = Stack(
      children: [
        IndexedStack(index: selectedIndex, children: pages),
        Positioned(
          left: 0,
          right: 0,
          bottom: miniPlayerBottom,
          child: AnimatedSlide(
            offset: (currentSong != null && !isPlayerExpanded)
                ? Offset.zero
                : const Offset(0, 1),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              height: (currentSong != null && !isPlayerExpanded) ? 80 : 0,
              child: currentSong != null
                  ? SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: MiniPlayer(
                        song: currentSong,
                        isPlaying: isPlaying,
                        onTap: playerProvider.togglePlayerExpansion,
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
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        if (isLiquidGlass)
          Positioned(
            left: 16,
            right: 16,
            bottom: floatingBarBottom,
            child: _FloatingLiquidGlassTabBar(
              selectedIndex: selectedIndex,
              onItemTapped: onItemTapped,
              height: floatingBarHeight,
            ),
          ),
      ],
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
          Scaffold(
            extendBody: isLiquidGlass,
            backgroundColor: isLiquidGlass ? Colors.transparent : null,
            body: isLiquidGlass
                ? LiquidGlassBackdrop(child: bodyStack)
                : bodyStack,
            bottomNavigationBar: isLiquidGlass
                ? null
                : NavigationBar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onItemTapped,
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
          ),
          if (currentSong != null)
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
    );
  }
}

class _FloatingLiquidGlassTabBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final double height;

  const _FloatingLiquidGlassTabBar({
    required this.selectedIndex,
    required this.onItemTapped,
    required this.height,
  });

  @override
  State<_FloatingLiquidGlassTabBar> createState() =>
      _FloatingLiquidGlassTabBarState();
}

class _FloatingLiquidGlassTabBarState extends State<_FloatingLiquidGlassTabBar>
    with TickerProviderStateMixin {
  static const int _itemCount = 3;
  late final AnimationController _posController;
  late final AnimationController _lensController;
  late int _targetIndex;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _targetIndex = widget.selectedIndex;
    _posController = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
    _lensController = AnimationController(
      vsync: this,
      value: 0.0,
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _posController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_isDragging && mounted) {
        _lensController.reverse();
      }
    });
  }

  @override
  void didUpdateWidget(covariant _FloatingLiquidGlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != _targetIndex && !_isDragging) {
      _targetIndex = widget.selectedIndex;
      if ((_posController.value - _targetIndex).abs() < 0.001) {
        _posController.value = _targetIndex.toDouble();
        _lensController.reverse();
      } else {
        _posController.animateTo(
          _targetIndex.toDouble(),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _posController.dispose();
    _lensController.dispose();
    super.dispose();
  }

  void _handleItemTap(int index) {
    if (index == widget.selectedIndex) {
      _targetIndex = index;
      if (!_isDragging && !_posController.isAnimating) {
        _lensController.reverse();
      }
      widget.onItemTapped(index);
      return;
    }
    _targetIndex = index;
    _lensController.forward();
    if ((_posController.value - index).abs() < 0.001) {
      _posController.value = index.toDouble();
      _lensController.reverse();
    } else {
      _posController.animateTo(
        index.toDouble(),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
    widget.onItemTapped(index);
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    _lensController.forward();
  }

  void _handleDragUpdate(DragUpdateDetails details, double barWidth) {
    if (!_isDragging || barWidth <= 0) return;
    const double innerPad = 5.0;
    final double itemWidth = (barWidth - innerPad * 2) / _itemCount;
    if (itemWidth <= 0) return;
    final double target =
        ((details.localPosition.dx - innerPad - itemWidth / 2) / itemWidth)
            .clamp(0.0, (_itemCount - 1).toDouble());
    _posController.value = target;
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    final int targetIndex = _posController.value.round().clamp(
      0,
      _itemCount - 1,
    );
    _targetIndex = targetIndex;
    if ((_posController.value - targetIndex).abs() < 0.001) {
      _posController.value = targetIndex.toDouble();
      _lensController.reverse();
    } else {
      _posController.animateTo(
        targetIndex.toDouble(),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (targetIndex != widget.selectedIndex) {
      widget.onItemTapped(targetIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool supportsShader = ui.ImageFilter.isShaderFilterSupported;
    final items = [
      (Icons.explore_outlined, Icons.explore, S.of(context).pages_tag_discover),
      (
        Icons.music_note_outlined,
        Icons.music_note,
        S.of(context).pages_tag_library,
      ),
      (
        Icons.settings_outlined,
        Icons.settings,
        S.of(context).pages_tag_settings,
      ),
    ];

    const double innerPad = 5.0;
    final double pillHeight = widget.height - innerPad * 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double barWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        final double itemWidth = (barWidth - innerPad * 2) / items.length;

        return AnimatedBuilder(
          animation: Listenable.merge([_posController, _lensController]),
          builder: (context, _) {
            final double pos = _posController.value.clamp(
              0.0,
              (items.length - 1).toDouble(),
            );
            final double lensT = Curves.easeOutCubic.transform(
              _lensController.value,
            );
            final double restingOpacity = (1.0 - lensT * 0.75).clamp(0.25, 1.0);
            final double pillLeft = innerPad + pos * itemWidth;

            final double lensScaleW = ui.lerpDouble(1.0, 1.08, lensT)!;
            final double lensHeight = ui.lerpDouble(
              pillHeight,
              widget.height * 1.16,
              lensT,
            )!;
            final double lensWidth = itemWidth * lensScaleW;
            final double lensLeft = pillLeft - (lensWidth - itemWidth) / 2.0;
            final double lensTop = (widget.height - lensHeight) / 2.0;

            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: _handleDragStart,
              onHorizontalDragUpdate: (d) => _handleDragUpdate(d, barWidth),
              onHorizontalDragEnd: _handleDragEnd,
              onHorizontalDragCancel: () {
                _isDragging = false;
                _targetIndex = widget.selectedIndex;
                if ((_posController.value - _targetIndex).abs() < 0.001) {
                  _posController.value = _targetIndex.toDouble();
                  _lensController.reverse();
                } else {
                  _posController.animateTo(
                    _targetIndex.toDouble(),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  LiquidGlassContainer(
                    height: widget.height,
                    borderRadius: BorderRadius.circular(widget.height / 2),
                    refractionStrength: 22.0,
                    bezelWidth: 18.0,
                    blurSigma: 3.5,
                    chromaticAberration: 1.8,
                    highlightStrength: 0.90,
                    tintColor: isDark
                        ? const Color(0xFF121620).withValues(alpha: 0.42)
                        : Colors.white.withValues(alpha: 0.34),
                    child: Stack(
                      children: [
                        Positioned(
                          left: pillLeft,
                          top: innerPad,
                          width: itemWidth,
                          height: pillHeight,
                          child: Opacity(
                            opacity: restingOpacity,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  pillHeight / 2,
                                ),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.14)
                                    : Colors.white.withValues(alpha: 0.52),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: isDark ? 0.22 : 0.78,
                                  ),
                                  width: 0.85,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.22 : 0.06,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: innerPad,
                            vertical: innerPad,
                          ),
                          child: Row(
                            children: List.generate(items.length, (index) {
                              final item = items[index];
                              final bool selected =
                                  widget.selectedIndex == index;
                              return Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _handleItemTap(index),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        selected ? item.$2 : item.$1,
                                        size: 22,
                                        color: selected
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.$3,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: selected
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (lensT > 0.02)
                    Positioned(
                      left: lensLeft,
                      top: lensTop,
                      width: lensWidth,
                      height: lensHeight,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: lensT.clamp(0.0, 1.0),
                          child: LiquidGlass.withOwnLayer(
                            fake: !supportsShader,
                            glassContainsChild: false,
                            shape: LiquidRoundedSuperellipse(
                              borderRadius: widget.height * 0.58,
                            ),
                            settings: LiquidGlassSettings(
                              blur: 0.6,
                              thickness: 28.0,
                              refractiveIndex: 1.48,
                              chromaticAberration: 0.35,
                              lightAngle: 0.25 * math.pi,
                              lightIntensity: 0.95,
                              ambientStrength: 0.30,
                              saturation: 1.35,
                              glassColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white.withValues(alpha: 0.12),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  lensHeight / 2,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: isDark ? 0.38 : 0.85,
                                  ),
                                  width: 1.0,
                                ),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
