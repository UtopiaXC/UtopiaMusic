import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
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
    final bool isLowPowerGlass = AppTheme.isLiquidGlassLowPower(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final double bottomSafe = MediaQuery.of(context).padding.bottom;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    const double floatingBarHeight = 62.0;
    const double floatingBarBottomMargin = 10.0;
    final double miniPlayerBottom = isLiquidGlass
        ? bottomSafe + floatingBarBottomMargin + floatingBarHeight + 6.0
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
          Positioned.fill(
            child: lge.LiquidGlassTabBar(
              width: math.min(screenWidth - 32.0, 360.0),
              height: floatingBarHeight,
              margin: const EdgeInsets.only(bottom: floatingBarBottomMargin),
              selectedIndex: selectedIndex,
              onChanged: onItemTapped,
              itemStyle: lge.LiquidGlassTabItemStyle(
                selectedColor: colorScheme.primary,
                unselectedColor: colorScheme.onSurfaceVariant,
                iconSize: 22,
                underGlassIconSize: 25,
                labelFontSize: 10.5,
                underGlassLabelFontSize: 10.5,
                selectedFontWeight: FontWeight.w600,
                unselectedFontWeight: FontWeight.w500,
              ),
              pillStyle: lge.LiquidGlassTabPillStyle(
                mode: lge.LiquidGlassPillMode.impellerOnly,
                animated: true,
                color: colorScheme.primary.withValues(
                  alpha: isDark ? 0.24 : 0.14,
                ),
              ),
              style: (isDark
                      ? lge.LiquidGlassTabBar.defaultDarkStyle
                      : lge.LiquidGlassTabBar.defaultStyle)
                  .copyWith(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.white.withValues(alpha: isLowPowerGlass ? 0.34 : 0.24),
                    blur: isLowPowerGlass ? 0.0 : 2.2,
                    refractionIndex: isLowPowerGlass ? 1.14 : 1.20,
                    refractionWidth: isLowPowerGlass ? 10.0 : 16.0,
                    dispersion: isLowPowerGlass ? 0.0 : 2.2,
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
            body: bodyStack,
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
