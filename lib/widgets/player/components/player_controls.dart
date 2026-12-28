import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/play_mode.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/player/components/segment_slider_track_shape.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "PLAYER_CONTROLS";

class PlayerControls extends StatelessWidget {
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onShuffle;
  final VoidCallback? onPlaylist;
  final VoidCallback? onLyrics;
  final VoidCallback? onTimer;
  final VoidCallback? onComment;
  final VoidCallback? onInfo;
  final VoidCallback? onMore;
  final VoidCallback? onCollectionOrParts;
  final bool hasCollectionOrParts;
  final bool isPlaying;
  final bool isLoading;
  final bool isLiveMode;
  final Duration duration;
  final Duration position;
  final ValueChanged<double>? onSeek;
  final ValueChanged<double>? onSeekStart;
  final ValueChanged<double>? onSeekUpdate;
  final PlayMode loopMode;
  final bool hideExtraControls;
  final bool showLyricsButtonOnly;

  const PlayerControls({
    super.key,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
    this.onShuffle,
    this.onPlaylist,
    this.onLyrics,
    this.onTimer,
    this.onComment,
    this.onInfo,
    this.onMore,
    this.onCollectionOrParts,
    this.hasCollectionOrParts = false,
    this.isPlaying = false,
    this.isLoading = false,
    this.isLiveMode = false,
    this.duration = Duration.zero,
    this.position = Duration.zero,
    this.onSeek,
    this.onSeekStart,
    this.onSeekUpdate,
    this.loopMode = PlayMode.sequence,
    this.hideExtraControls = false,
    this.showLyricsButtonOnly = false,
  });

  String _formatDuration(Duration duration) {
    // Log.v(_tag, "_formatDuration, duration: $duration");
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  Widget _getLoopModeIcon(BuildContext context) {
    if (onShuffle == null) {
      return Icon(
        Icons.repeat,
        color: Theme.of(context).disabledColor,
      );
    }
    switch (loopMode) {
      case PlayMode.sequence:
        return Icon(Icons.repeat, color: Theme.of(context).disabledColor);
      case PlayMode.loop:
        return const Icon(Icons.repeat);
      case PlayMode.single:
        return const Icon(Icons.repeat_one);
      case PlayMode.shuffle:
        return const Icon(Icons.shuffle);
    }
  }

  Color? _getLoopModeColor(BuildContext context) {
    if (onShuffle == null || loopMode == PlayMode.sequence) {
      return Theme.of(context).disabledColor;
    }
    return Theme.of(context).colorScheme.primary;
  }

  Widget _getSpeedIcon(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final speed = isLiveMode ? 1.0 : playerProvider.player.speed;

    String text;
    if (speed == 1.0) {
      text = "1.0x";
    } else if (speed == 0.5) {
      text = "0.5x";
    } else if (speed == 0.75) {
      text = "0.7x";
    } else if (speed == 1.25) {
      text = "1.2x";
    } else if (speed == 1.5) {
      text = "1.5x";
    } else if (speed == 2.0) {
      text = "2.0x";
    } else {
      text = "${speed}x";
    }

    return SizedBox(
      width: 24,
      height: 24,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: onInfo == null
                ? Theme.of(context).disabledColor
                : Theme.of(context).iconTheme.color,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Log.v(_tag, "build");
    final maxDuration = duration.inSeconds.toDouble();
    final currentPosition = position.inSeconds.toDouble();
    final sliderValue = currentPosition > maxDuration
        ? maxDuration
        : currentPosition;

    final isCompleted =
        !isPlaying && duration > Duration.zero && position >= duration;
    final showPlayIcon = !isPlaying || isCompleted;

    final playerProvider = Provider.of<PlayerProvider>(context);
    final isTimerActive = playerProvider.isTimerActive;
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);

    final Widget extraControlsRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _wrapGlassControl(
          isLiquidGlass: isLiquidGlass,
          size: 40,
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: onLyrics,
            icon: const Icon(Icons.lyrics_outlined, size: 20),
            tooltip: S.of(context).common_lyrics,
          ),
        ),
        if (!showLyricsButtonOnly) ...[
          _wrapGlassControl(
            isLiquidGlass: isLiquidGlass,
            size: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onTimer,
              icon: Icon(
                Icons.timer_outlined,
                size: 20,
                color: isTimerActive
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              tooltip: S.of(context).play_control_mode_timer_stop,
            ),
          ),
          _wrapGlassControl(
            isLiquidGlass: isLiquidGlass,
            size: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onComment,
              icon: const Icon(Icons.high_quality, size: 20),
              tooltip: S.of(context).common_audio_quality,
            ),
          ),
          _wrapGlassControl(
            isLiquidGlass: isLiquidGlass,
            size: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onInfo,
              icon: _getSpeedIcon(context),
              tooltip: S.of(context).common_audio_speed,
            ),
          ),
          _wrapGlassControl(
            isLiquidGlass: isLiquidGlass,
            size: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onMore,
              icon: const Icon(Icons.info_outline, size: 20),
              tooltip: S.of(context).common_detail,
            ),
          ),
          if (hasCollectionOrParts)
            _wrapGlassControl(
              isLiquidGlass: isLiquidGlass,
              size: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: onCollectionOrParts,
                icon: Icon(
                  Icons.auto_awesome_motion_outlined,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                tooltip: S.of(context).common_collection_and_parts,
              ),
            ),
        ] else ...[
          const IconButton(
            onPressed: null,
            icon: Icon(Icons.timer_outlined, color: Colors.transparent),
          ),
          const IconButton(
            onPressed: null,
            icon: Icon(Icons.high_quality, color: Colors.transparent),
          ),
          const IconButton(
            onPressed: null,
            icon: Icon(Icons.speed, color: Colors.transparent),
          ),
          const IconButton(
            onPressed: null,
            icon: Icon(Icons.info_outline, color: Colors.transparent),
          ),
        ],
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!hideExtraControls)
          isLiquidGlass
              ? lge.LiquidGlassBatch(child: extraControlsRow)
              : extraControlsRow,
        const SizedBox(height: 16),
        RepaintBoundary(
          child: Consumer<SponsorBlockProvider>(
            builder: (context, sbProvider, child) {
              final bool seekEnabled = !isLiveMode && onSeek != null;
              final bool hasSponsorSegments = !isLiveMode &&
                  sbProvider.enableSponsorBlock &&
                  sbProvider.currentSegments.isNotEmpty &&
                  sbProvider.currentSongBvid ==
                      playerProvider.currentSong?.bvid &&
                  duration > Duration.zero;
              final double clampedMax =
                  (!isLiveMode && maxDuration > 0) ? maxDuration : 1.0;

              if (hasSponsorSegments) {
                return SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackShape: SegmentSliderTrackShape(
                      segments: sbProvider.currentSegments,
                      duration: duration,
                      blockColor: sbProvider.blockColor,
                    ),
                  ),
                  child: Slider(
                    value: sliderValue,
                    min: 0,
                    max: clampedMax,
                    onChanged: seekEnabled ? (onSeekUpdate ?? onSeek) : null,
                    onChangeStart: seekEnabled ? onSeekStart : null,
                    onChangeEnd: seekEnabled ? onSeek : null,
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isLiquidGlass ? 20.0 : 0.0,
                ),
                child: LiquidGlassSliderControl(
                  value: isLiveMode ? 0.0 : sliderValue,
                  min: 0,
                  max: clampedMax,
                  onChanged: seekEnabled ? (onSeekUpdate ?? onSeek) : null,
                  onChangeStart: seekEnabled ? onSeekStart : null,
                  onChangeEnd: seekEnabled ? onSeek : null,
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isLiveMode
                    ? S.of(context).live_badge_live
                    : _formatDuration(position),
                style: isLiveMode
                    ? Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      )
                    : Theme.of(context).textTheme.bodySmall,
              ),
              if (isTimerActive && playerProvider.stopTime != null)
                Consumer<PlayerProvider>(
                  builder: (context, provider, child) {
                    final remaining = provider.stopTime!.difference(
                      DateTime.now(),
                    );
                    if (remaining.isNegative) return const SizedBox.shrink();

                    String text;
                    if (provider.stopAfterCurrent && remaining.inSeconds <= 0) {
                      text = S.of(context).weight_player_timer_stop_at_end;
                    } else {
                      final hours = remaining.inHours;
                      final minutes = remaining.inMinutes % 60;
                      final seconds = remaining.inSeconds % 60;
                      text =
                          '${S.of(context).weight_player_timer_over_discount}${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
                      if (provider.stopAfterCurrent) {
                        text += ' ${S.of(context).weight_player_timer_over_at}';
                      }
                    }
                    return Text(
                      text,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              Text(
                isLiveMode ? '--:--' : _formatDuration(duration),
                style: isLiveMode
                    ? Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).disabledColor,
                      )
                    : Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) {
            final Widget transportRow = Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _wrapGlassControl(
                  isLiquidGlass: isLiquidGlass,
                  size: 42,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onShuffle,
                    icon: _getLoopModeIcon(context),
                    color: _getLoopModeColor(context),
                    tooltip: S
                        .of(context)
                        .weight_play_control_label_switch_paly_mode,
                  ),
                ),
                _wrapGlassControl(
                  isLiquidGlass: isLiquidGlass,
                  size: 48,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onPrevious,
                    icon: const Icon(Icons.skip_previous_rounded, size: 34),
                    tooltip: S.of(context).play_control_previous,
                  ),
                ),
                isLiquidGlass
                    ? LiquidGlassContainer(
                        width: 68,
                        height: 68,
                        borderRadius: BorderRadius.circular(34),
                        refractionStrength: 20.0,
                        blurSigma: 5.5,
                        highlightStrength: 0.9,
                        touch: const lge.LiquidGlassTouch.flexing(
                          lge.LiquidGlassFlex(
                            holdScale: 0.06,
                            tapScale: 0.08,
                            stretch: 10,
                          ),
                        ),
                        child: IconButton(
                          onPressed: isLoading ? null : onPlayPause,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(
                                  showPlayIcon
                                      ? Icons.play_arrow_rounded
                                      : Icons.pause_rounded,
                                  size: 36,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                        ),
                      )
                    : Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primaryContainer,
                        ),
                        child: IconButton(
                          onPressed: isLoading ? null : onPlayPause,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(
                                  showPlayIcon
                                      ? Icons.play_arrow
                                      : Icons.pause,
                                  size: 32,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                        ),
                      ),
                _wrapGlassControl(
                  isLiquidGlass: isLiquidGlass,
                  size: 48,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onNext,
                    icon: const Icon(Icons.skip_next_rounded, size: 34),
                    tooltip: S.of(context).play_control_next,
                  ),
                ),
                _wrapGlassControl(
                  isLiquidGlass: isLiquidGlass,
                  size: 42,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onPlaylist,
                    icon: const Icon(Icons.playlist_play),
                    tooltip: S.of(context).weight_play_list_label_name,
                  ),
                ),
              ],
            );
            return isLiquidGlass
                ? lge.LiquidGlassBatch(child: transportRow)
                : transportRow;
          },
        ),
      ],
    );
  }

  Widget _wrapGlassControl({
    required bool isLiquidGlass,
    required double size,
    required Widget child,
  }) {
    if (!isLiquidGlass) return child;
    return LiquidGlassContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      blurSigma: 5.0,
      refractionStrength: 16.0,
      bezelWidth: 12.0,
      touch: const lge.LiquidGlassTouch.flexing(
        lge.LiquidGlassFlex(holdScale: 0.06, tapScale: 0.08, stretch: 8),
      ),
      child: child,
    );
  }
}
