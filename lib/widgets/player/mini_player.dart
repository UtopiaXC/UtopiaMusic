import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/player/components/swipeable_player_card.dart';
import 'package:utopia_music/generated/l10n.dart';

class MiniPlayer extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback onClose;
  final bool isPlaying;
  final bool compact;
  final bool externalMargin;

  const MiniPlayer({
    super.key,
    required this.song,
    required this.onTap,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
    this.isPlaying = false,
    this.compact = false,
    this.externalMargin = false,
  });

  @override
  Widget build(BuildContext context) {
    // Log.v(_tag, "build");
    final colorScheme = Theme.of(context).colorScheme;
    final playerProvider = Provider.of<PlayerProvider>(context);
    final bool isLiveMode = playerProvider.isLiveMode;

    Song? previousSong;
    Song? nextSong;
    final playlist = playerProvider.playlist;
    final currentIndex = isLiveMode
        ? -1
        : playlist.indexWhere(
            (s) => s.bvid == song.bvid && s.cid == song.cid,
          );

    if (currentIndex != -1 && playlist.isNotEmpty) {
      if (playerProvider.hasPrevious) {
        int prevIndex = currentIndex - 1;
        if (prevIndex < 0) prevIndex = playlist.length - 1;
        previousSong = playlist[prevIndex];
      }
      if (playerProvider.hasNext) {
        int nextIndex = currentIndex + 1;
        if (nextIndex >= playlist.length) nextIndex = 0;
        nextSong = playlist[nextIndex];
      }
    }

    Widget buildContent(Song displaySong) {
      final String optimizedCover = displaySong.coverUrl.isNotEmpty
          ? '${displaySong.coverUrl}@100w_100h.webp'
          : '';
      final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
      final bool isDark = Theme.of(context).brightness == Brightness.dark;
      final bool useCompact = compact;
      final double coverSize = useCompact ? 40 : 48;
      final double playSize = useCompact ? 36 : 40;
      final double barHeight = useCompact ? 58 : (isLiquidGlass ? 62 : 64);

      final rowContent = Row(
        children: [
          IconButton(
            onPressed: onClose,
            padding: useCompact ? EdgeInsets.zero : null,
            constraints: useCompact
                ? const BoxConstraints.tightFor(width: 34, height: 34)
                : null,
            icon: Icon(
              isLiquidGlass ? Icons.close_rounded : Icons.close,
              size: useCompact ? 18 : 20,
            ),
            tooltip: S.of(context).common_close,
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                children: [
                  Container(
                    width: coverSize,
                    height: coverSize,
                    margin: const EdgeInsets.only(left: 0),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        isLiquidGlass ? coverSize / 2 : 8,
                      ),
                      image: displaySong.coverUrl.isNotEmpty
                          ? DecorationImage(
                              image: CachedNetworkImageProvider(optimizedCover),
                              fit: BoxFit.cover,
                              onError: (exception, stackTrace) {},
                            )
                          : null,
                    ),
                    child: displaySong.coverUrl.isEmpty
                        ? Center(
                            child: Icon(
                              Icons.music_note,
                              color: colorScheme.onPrimaryContainer,
                              size: useCompact ? 20 : 24,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(width: useCompact ? 8 : 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: useCompact ? 20 : 24,
                          child: AutoScrollText(
                            text: displaySong.title,
                            style: useCompact
                                ? Theme.of(context).textTheme.titleSmall
                                : Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          isLiveMode
                              ? '${S.of(context).live_badge_live} · ${displaySong.artist}'
                              : displaySong.artist,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: useCompact ? 4 : 8),
          isLiquidGlass
              ? Container(
                  width: playSize,
                  height: playSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.frostedGlassBase(
                      context,
                      highContrast: true,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.20 : 0.80,
                      ),
                      width: 0.9,
                    ),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onPlayPause,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: useCompact ? 22 : 26,
                    ),
                    color: colorScheme.onSurface,
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primaryContainer,
                  ),
                  child: IconButton(
                    onPressed: onPlayPause,
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
          IconButton(
            onPressed: playerProvider.hasNext
                ? () => playerProvider.playNext()
                : null,
            padding: useCompact ? EdgeInsets.zero : null,
            constraints: useCompact
                ? const BoxConstraints.tightFor(width: 34, height: 34)
                : null,
            icon: Icon(
              isLiquidGlass ? Icons.skip_next_rounded : Icons.skip_next,
              size: useCompact ? 20 : 24,
            ),
            color: playerProvider.hasNext
                ? null
                : Theme.of(context).disabledColor,
          ),
          SizedBox(width: useCompact ? 4 : 8),
        ],
      );

      if (isLiquidGlass) {
        return LiquidGlassContainer(
          height: barHeight,
          margin: externalMargin
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          borderRadius: BorderRadius.circular(barHeight / 2),
          tintColor: AppTheme.frostedGlassBase(context),
          highContrastScrim: true,
          elevated: true,
          refractionStrength: 16.0,
          bezelWidth: 12.0,
          blurSigma: 6.0,
          chromaticAberration: 1.4,
          highlightStrength: 0.85,
          child: rowContent,
        );
      }

      return Container(
        height: barHeight,
        margin: externalMargin
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(useCompact ? barHeight / 2 : 12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: rowContent,
      );
    }

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! < -10) {
          onTap();
        }
      },
      child: SwipeablePlayerCard(
        onNext: (!isLiveMode && playerProvider.hasNext)
            ? () => playerProvider.playNext()
            : null,
        onPrevious: (!isLiveMode && playerProvider.hasPrevious)
            ? () => playerProvider.playPrevious()
            : null,
        previousChild: (!isLiveMode && previousSong != null)
            ? buildContent(previousSong)
            : null,
        nextChild: (!isLiveMode && nextSong != null)
            ? buildContent(nextSong)
            : null,
        child: buildContent(song),
      ),
    );
  }
}
