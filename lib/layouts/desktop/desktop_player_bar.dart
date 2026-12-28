import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';
import 'package:utopia_music/connection/video/video_detail.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/play_mode.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/fluent/fluent_context_menu.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/player/components/segment_slider_track_shape.dart';
import 'package:utopia_music/widgets/player/dialogs/sb_detail_dialog.dart';
import 'package:utopia_music/widgets/song_list/add_to_playlist_sheet.dart';
import 'package:utopia_music/widgets/user/space_sheet.dart';
import 'package:utopia_music/widgets/video/video_detail.dart';

/// Persistent Fluent Design bottom playback & status bar for desktop platforms.
class DesktopPlayerBar extends StatefulWidget {
  final Song song;
  final bool isQueueOpen;
  final VoidCallback onToggleQueue;
  final VoidCallback onExpandPlayer;

  const DesktopPlayerBar({
    super.key,
    required this.song,
    required this.isQueueOpen,
    required this.onToggleQueue,
    required this.onExpandPlayer,
  });

  @override
  State<DesktopPlayerBar> createState() => _DesktopPlayerBarState();
}

class _DesktopPlayerBarState extends State<DesktopPlayerBar> {
  final VideoDetailApi _videoDetailApi = VideoDetailApi();
  bool _isDragging = false;
  double _dragValue = 0.0;
  double _volumeBeforeMute = 1.0;

  Future<void> _showArtistSpace(BuildContext context, Song song) async {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.isLiveMode) {
      final uid = playerProvider.currentLiveRoom?.uid ?? 0;
      if (uid > 0 && context.mounted) {
        showAdaptiveSheetOrDialog(
          context: context,
          desktopTitle: song.artist,
          builder: (_) => SpaceSheet(mid: uid),
        );
      }
      return;
    }
    if (song.bvid.isEmpty) return;
    final detail = await _videoDetailApi.getVideoDetail(song.bvid);
    if (!context.mounted) return;
    final mid = detail?['owner']?['mid'];
    if (mid is int && mid > 0) {
      showAdaptiveSheetOrDialog(
        context: context,
        desktopTitle: song.artist,
        builder: (_) => SpaceSheet(mid: mid),
      );
    }
  }

  void _showTrackContextMenu(BuildContext context, Offset globalPosition) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final song = widget.song;
    final isLiveMode = playerProvider.isLiveMode;

    showFluentContextMenu(
      context: context,
      globalPosition: globalPosition,
      items: [
        FluentContextMenuItem(
          icon: playerProvider.isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          label: playerProvider.isPlaying ? 'Pause' : S.of(context).common_play,
          shortcut: 'Space',
          onTap: playerProvider.togglePlayPause,
        ),
        if (!isLiveMode) ...[
          FluentContextMenuItem(
            icon: Icons.skip_previous_rounded,
            label: 'Previous',
            shortcut: 'Ctrl+←',
            enabled: playerProvider.hasPrevious,
            onTap: playerProvider.playPrevious,
          ),
          FluentContextMenuItem(
            icon: Icons.skip_next_rounded,
            label: 'Next',
            shortcut: 'Ctrl+→',
            enabled: playerProvider.hasNext,
            onTap: playerProvider.playNext,
          ),
        ],
        const FluentContextMenuDivider(),
        FluentContextMenuItem(
          icon: Icons.subtitles_outlined,
          label: S.of(context).desktop_lyrics_enable,
          shortcut: 'Ctrl+L',
          onTap: () => settingsProvider.setDesktopLyricsEnabled(
            !settingsProvider.desktopLyricsEnabled,
          ),
        ),
        if (settingsProvider.desktopLyricsEnabled)
          FluentContextMenuItem(
            icon: settingsProvider.desktopLyricsLocked
                ? Icons.lock_open_rounded
                : Icons.lock_outline_rounded,
            label: S.of(context).desktop_lyrics_lock,
            onTap: () => settingsProvider.setDesktopLyricsLocked(
              !settingsProvider.desktopLyricsLocked,
            ),
          ),
        if (!isLiveMode) ...[
          const FluentContextMenuDivider(),
          FluentContextMenuItem(
            icon: Icons.playlist_add_outlined,
            label: S.of(context).weight_song_list_add_to_local,
            onTap: () {
              showAdaptiveSheetOrDialog(
                context: context,
                desktopTitle: S.of(context).weight_song_list_add_to_local,
                maxWidth: 460,
                maxHeight: 520,
                builder: (_) => AddToPlaylistSheet(song: song),
              );
            },
          ),
          FluentContextMenuItem(
            icon: Icons.info_outline_rounded,
            label: S.of(context).desktop_context_view_detail,
            onTap: () {
              showAdaptiveSheetOrDialog(
                context: context,
                desktopTitle: song.title,
                maxWidth: 760,
                maxHeight: 680,
                builder: (_) => VideoDetailPage(
                  bvid: song.bvid,
                  simplified: false,
                  contextList: playerProvider.playlist,
                ),
              );
            },
          ),
          FluentContextMenuItem(
            icon: Icons.link_rounded,
            label: S.of(context).desktop_context_copy_link,
            onTap: () {
              Clipboard.setData(
                ClipboardData(
                  text: 'https://www.bilibili.com/video/${song.bvid}',
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).desktop_context_copied),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  IconData _playModeIcon(PlayMode mode) {
    switch (mode) {
      case PlayMode.sequence:
        return Icons.playlist_play_rounded;
      case PlayMode.loop:
        return Icons.repeat_rounded;
      case PlayMode.single:
        return Icons.repeat_one_rounded;
      case PlayMode.shuffle:
        return Icons.shuffle_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final sbProvider = Provider.of<SponsorBlockProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final fluent = FluentTheme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final bool isLiveMode = playerProvider.isLiveMode;
    final song = widget.song;

    final bool isLoading =
        !playerProvider.hasLiveError &&
        (playerProvider.isLiveLoading ||
            playerProvider.player.processingState == ProcessingState.buffering ||
            playerProvider.player.processingState == ProcessingState.loading);

    return GestureDetector(
      onSecondaryTapDown: (d) =>
          _showTrackContextMenu(context, d.globalPosition),
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: fluent.statusBarBg,
          border: Border(
            top: BorderSide(color: fluent.borderSubtle, width: 1),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 260,
              child: Row(
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: widget.onExpandPlayer,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            fluent.radiusMedium,
                          ),
                          border: Border.all(
                            color: fluent.borderSubtle,
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: song.coverUrl.isNotEmpty
                            ? Image.network(
                                '${song.coverUrl}@120w_120h.webp',
                                width: 46,
                                height: 46,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => _FallbackCover(
                                  fluent: fluent,
                                  colorScheme: colorScheme,
                                ),
                              )
                            : _FallbackCover(
                                fluent: fluent,
                                colorScheme: colorScheme,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: widget.onExpandPlayer,
                            child: SizedBox(
                              height: 20,
                              child: AutoScrollText(
                                text: song.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: fluent.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 1),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => _showArtistSpace(context, song),
                            child: Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: fluent.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLiveMode &&
                      sbProvider.enableSponsorBlock &&
                      sbProvider.currentSegments.isNotEmpty)
                    FluentIconButton(
                      icon: Icons.shield_outlined,
                      tooltip: S.of(context).sb_segment_info,
                      size: 28,
                      iconSize: 16,
                      onPressed: () {
                        showAdaptiveSheetOrDialog(
                          context: context,
                          desktopTitle: S.of(context).sb_segment_info,
                          maxWidth: 520,
                          maxHeight: 540,
                          builder: (ctx) => SBDetailDialog(
                            onSeek: (target) =>
                                playerProvider.player.seek(target),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FluentIconButton(
                            icon: _playModeIcon(playerProvider.playMode),
                            size: 28,
                            iconSize: 16,
                            tooltip: S
                                .of(context)
                                .weight_play_control_label_switch_paly_mode,
                            onPressed:
                                (isLiveMode ||
                                    playerProvider.recommendationAutoPlay)
                                ? null
                                : playerProvider.togglePlayMode,
                          ),
                          const SizedBox(width: 6),
                          FluentIconButton(
                            icon: Icons.skip_previous_rounded,
                            size: 30,
                            iconSize: 20,
                            onPressed: playerProvider.hasPrevious
                                ? () => playerProvider.playPrevious()
                                : null,
                          ),
                          const SizedBox(width: 8),
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: playerProvider.togglePlayPause,
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: fluent.accent,
                                  borderRadius: BorderRadius.circular(
                                    fluent.radiusMedium,
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.onPrimary,
                                        ),
                                      )
                                    : Icon(
                                        playerProvider.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 20,
                                        color: colorScheme.onPrimary,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FluentIconButton(
                            icon: Icons.skip_next_rounded,
                            size: 30,
                            iconSize: 20,
                            onPressed: playerProvider.hasNext
                                ? () => playerProvider.playNext()
                                : null,
                          ),
                          const SizedBox(width: 6),
                          if (sbProvider.manualPromptSegment != null)
                            ActionChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                S.of(context).sb_skip_prompt(
                                  sbProvider.manualPromptSegment!.segmentType.shortTitle,
                                ),
                                style: const TextStyle(fontSize: 11),
                              ),
                              onPressed: () {
                                final prompt = sbProvider.manualPromptSegment;
                                if (prompt == null) return;
                                sbProvider.skipManualSegment(
                                  prompt,
                                  seekTo: (pos) =>
                                      playerProvider.player.seek(pos),
                                  showToast: (msg) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(msg),
                                        duration: const Duration(seconds: 2),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          else
                            const SizedBox(width: 28),
                        ],
                      ),
                      const SizedBox(height: 2),
                      RepaintBoundary(
                        child: StreamBuilder<Duration?>(
                          stream: playerProvider.player.durationStream,
                          builder: (context, durationSnap) {
                            final duration = durationSnap.data ?? Duration.zero;
                            return StreamBuilder<Duration>(
                              stream: playerProvider.coarsePositionStream,
                              initialData: playerProvider.player.position,
                              builder: (context, posSnap) {
                                final position = posSnap.data ?? Duration.zero;
                                final maxSeconds = duration.inSeconds
                                    .toDouble();
                                final currentSeconds = _isDragging
                                    ? _dragValue
                                    : position.inSeconds.toDouble();
                                final sliderVal = maxSeconds > 0
                                    ? currentSeconds.clamp(0.0, maxSeconds)
                                    : 0.0;

                                final slider = Slider(
                                  value: isLiveMode ? 0.0 : sliderVal,
                                  min: 0,
                                  max: (!isLiveMode && maxSeconds > 0)
                                      ? maxSeconds
                                      : 1.0,
                                  onChangeStart: isLiveMode
                                      ? null
                                      : (v) {
                                          setState(() {
                                            _isDragging = true;
                                            _dragValue = v;
                                          });
                                        },
                                  onChanged: isLiveMode
                                      ? null
                                      : (v) {
                                          setState(() {
                                            _dragValue = v;
                                          });
                                        },
                                  onChangeEnd: isLiveMode
                                      ? null
                                      : (v) {
                                          setState(() {
                                            _isDragging = false;
                                          });
                                          playerProvider.seek(
                                            Duration(seconds: v.toInt()),
                                          );
                                        },
                                );

                                final themedSlider =
                                    (!isLiveMode &&
                                        sbProvider.enableSponsorBlock &&
                                        sbProvider.currentSegments.isNotEmpty &&
                                        sbProvider.currentSongBvid ==
                                            song.bvid &&
                                        duration > Duration.zero)
                                    ? SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                                enabledThumbRadius: 5,
                                              ),
                                          overlayShape:
                                              const RoundSliderOverlayShape(
                                                overlayRadius: 9,
                                              ),
                                          trackShape: SegmentSliderTrackShape(
                                            segments:
                                                sbProvider.currentSegments,
                                            duration: duration,
                                            blockColor: sbProvider.blockColor,
                                          ),
                                        ),
                                        child: slider,
                                      )
                                    : SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                                enabledThumbRadius: 5,
                                              ),
                                          overlayShape:
                                              const RoundSliderOverlayShape(
                                                overlayRadius: 9,
                                              ),
                                        ),
                                        child: slider,
                                      );

                                return SizedBox(
                                  height: 22,
                                  child: Row(
                                    children: [
                                      Text(
                                        isLiveMode
                                            ? S.of(context).live_badge_live
                                            : _formatDuration(
                                                Duration(
                                                  seconds: sliderVal.toInt(),
                                                ),
                                              ),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isLiveMode
                                              ? fluent.accent
                                              : fluent.textSecondary,
                                          fontWeight: isLiveMode
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      Expanded(child: themedSlider),
                                      Text(
                                        isLiveMode
                                            ? '--:--'
                                            : _formatDuration(duration),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: fluent.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<double>(
                  stream: playerProvider.player.volumeStream,
                  initialData: playerProvider.player.volume,
                  builder: (context, snapshot) {
                    final volume = (snapshot.data ?? 1.0).clamp(0.0, 1.0);
                    final IconData volIcon = volume <= 0.01
                        ? Icons.volume_off_rounded
                        : (volume < 0.5
                              ? Icons.volume_down_rounded
                              : Icons.volume_up_rounded);
                    return Listener(
                      onPointerSignal: (signal) {
                        if (signal is PointerScrollEvent) {
                          final delta = signal.scrollDelta.dy > 0 ? -0.05 : 0.05;
                          final next = (volume + delta).clamp(0.0, 1.0);
                          playerProvider.player.setVolume(next);
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FluentIconButton(
                            icon: volIcon,
                            size: 28,
                            iconSize: 16,
                            tooltip: S.of(context).desktop_volume,
                            onPressed: () {
                              if (volume > 0.01) {
                                _volumeBeforeMute = volume;
                                playerProvider.player.setVolume(0.0);
                              } else {
                                playerProvider.player.setVolume(
                                  _volumeBeforeMute > 0.05
                                      ? _volumeBeforeMute
                                      : 1.0,
                                );
                              }
                            },
                          ),
                          SizedBox(
                            width: 72,
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 2.5,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 4.5,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 9,
                                ),
                              ),
                              child: Slider(
                                value: volume,
                                min: 0.0,
                                max: 1.0,
                                onChanged: (v) =>
                                    playerProvider.player.setVolume(v),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                PopupMenuButton<double>(
                  enabled: !isLiveMode,
                  tooltip: S.of(context).desktop_player_speed,
                  onSelected: playerProvider.player.setSpeed,
                  itemBuilder: (context) => [0.75, 1.0, 1.25, 1.5, 2.0]
                      .map(
                        (speed) => PopupMenuItem<double>(
                          value: speed,
                          child: Text('${speed}x'),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: fluent.controlFill,
                      borderRadius: BorderRadius.circular(fluent.radiusSmall),
                      border: Border.all(color: fluent.borderSubtle, width: 1),
                    ),
                    child: Text(
                      isLiveMode ? '1.0x' : '${playerProvider.player.speed}x',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: isLiveMode
                            ? fluent.textSecondary.withValues(alpha: 0.45)
                            : fluent.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                FluentIconButton(
                  icon: settingsProvider.desktopLyricsLocked
                      ? Icons.lock_outline_rounded
                      : Icons.subtitles_outlined,
                  size: 30,
                  iconSize: 16,
                  active: settingsProvider.desktopLyricsEnabled,
                  tooltip: settingsProvider.desktopLyricsEnabled
                      ? '${S.of(context).desktop_lyrics_section} (${S.of(context).desktop_lyrics_lock})'
                      : '${S.of(context).desktop_lyrics_section} (Ctrl+L)',
                  onPressed: () {
                    settingsProvider.setDesktopLyricsEnabled(
                      !settingsProvider.desktopLyricsEnabled,
                    );
                  },
                  onSecondaryTap: settingsProvider.desktopLyricsEnabled
                      ? () {
                          settingsProvider.setDesktopLyricsLocked(
                            !settingsProvider.desktopLyricsLocked,
                          );
                        }
                      : null,
                ),
                FluentIconButton(
                  icon: Icons.lyrics_outlined,
                  size: 30,
                  iconSize: 16,
                  tooltip: S.of(context).desktop_player_lyrics,
                  onPressed: playerProvider.expandToLyrics,
                ),
                FluentIconButton(
                  icon: Icons.playlist_add_outlined,
                  size: 30,
                  iconSize: 16,
                  onPressed: isLiveMode
                      ? null
                      : () {
                          showAdaptiveSheetOrDialog(
                            context: context,
                            desktopTitle: S
                                .of(context)
                                .weight_song_list_add_to_local,
                            maxWidth: 460,
                            maxHeight: 520,
                            builder: (_) => AddToPlaylistSheet(song: song),
                          );
                        },
                ),
                FluentIconButton(
                  icon: Icons.queue_music_rounded,
                  size: 30,
                  iconSize: 17,
                  active: !isLiveMode && widget.isQueueOpen,
                  tooltip: S.of(context).weight_play_list_label_name,
                  onPressed: isLiveMode ? null : widget.onToggleQueue,
                ),
                FluentIconButton(
                  icon: Icons.close_rounded,
                  size: 30,
                  iconSize: 16,
                  tooltip: S.of(context).common_close,
                  onPressed: playerProvider.closePlayer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final FluentThemeExtension fluent;
  final ColorScheme colorScheme;

  const _FallbackCover({required this.fluent, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      color: fluent.controlFill,
      child: Icon(Icons.music_note, color: fluent.accent, size: 20),
    );
  }
}
