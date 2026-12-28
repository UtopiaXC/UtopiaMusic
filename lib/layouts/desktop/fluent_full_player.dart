import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/video/video_detail.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/play_mode.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/player/components/lyrics_card.dart';
import 'package:utopia_music/widgets/player/dialogs/collection_parts_sheet.dart';
import 'package:utopia_music/widgets/player/dialogs/quality_dialog.dart';
import 'package:utopia_music/widgets/player/dialogs/sb_detail_dialog.dart';
import 'package:utopia_music/widgets/player/dialogs/timer_dialog.dart';
import 'package:utopia_music/widgets/song_list/add_to_playlist_sheet.dart';
import 'package:utopia_music/widgets/user/space_sheet.dart';
import 'package:utopia_music/widgets/video/video_detail.dart';

/// Two-column Fluent Design full-screen player workspace for desktop.
///
/// Left column presents album cover, metadata, transport controls, progress
/// bar, and quick player actions. Right column embeds the live-synced
/// [LyricsPage] (subtitles & danmaku).
class FluentFullPlayer extends StatefulWidget {
  final Song song;
  final VoidCallback onCollapse;
  final VoidCallback onToggleQueue;

  const FluentFullPlayer({
    super.key,
    required this.song,
    required this.onCollapse,
    required this.onToggleQueue,
  });

  @override
  State<FluentFullPlayer> createState() => _FluentFullPlayerState();
}

class _FluentFullPlayerState extends State<FluentFullPlayer> {
  final VideoDetailApi _videoDetailApi = VideoDetailApi();
  bool _isDragging = false;
  double _dragValue = 0.0;
  bool _artistHovered = false;
  String? _loadedBvid;
  List<Song> _partsList = [];
  List<Song> _collectionList = [];
  String? _collectionTitle;
  String? _videoTitle;
  int? _ownerMid;

  bool get _hasCollectionOrParts =>
      _partsList.isNotEmpty || _collectionList.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadVideoMetadata();
  }

  @override
  void didUpdateWidget(covariant FluentFullPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song.bvid != widget.song.bvid) {
      _loadVideoMetadata();
    }
  }

  Future<void> _loadVideoMetadata() async {
    final bvid = widget.song.bvid;
    if (bvid.isEmpty || bvid == _loadedBvid) return;
    _loadedBvid = bvid;
    final detail = await _videoDetailApi.getVideoDetail(bvid);
    if (!mounted || widget.song.bvid != bvid) return;
    if (detail == null) {
      setState(() {
        _partsList = [];
        _collectionList = [];
        _collectionTitle = null;
        _videoTitle = null;
        _ownerMid = null;
      });
      return;
    }
    final parts = _videoDetailApi.extractPartsFromDetail(
      detail,
      bvidOverride: bvid,
    );
    final collection = _videoDetailApi.extractCollectionFromDetail(detail);
    final seasonTitle = detail['ugc_season']?['title']?.toString();
    final vTitle = detail['title']?.toString();
    final mid = detail['owner']?['mid'];
    setState(() {
      _partsList = parts;
      _collectionList = collection;
      _collectionTitle = seasonTitle;
      _videoTitle = vTitle;
      _ownerMid = mid is int ? mid : null;
    });
  }

  Future<void> _openArtistSpace() async {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    int? mid = playerProvider.isLiveMode
        ? playerProvider.currentLiveRoom?.uid
        : _ownerMid;
    if ((mid == null || mid <= 0) &&
        !playerProvider.isLiveMode &&
        widget.song.bvid.isNotEmpty) {
      final detail = await _videoDetailApi.getVideoDetail(widget.song.bvid);
      if (!mounted) return;
      final fetched = detail?['owner']?['mid'];
      if (fetched is int && fetched > 0) {
        mid = fetched;
        _ownerMid = fetched;
      }
    }
    if (!mounted || mid == null || mid <= 0) return;
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: widget.song.artist,
      maxWidth: 680,
      maxHeight: 680,
      builder: (_) => SpaceSheet(mid: mid!),
    );
  }

  void _openCollectionPartsSheet() {
    if (!_hasCollectionOrParts) return;
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).common_collection_and_parts,
      maxWidth: 620,
      maxHeight: 660,
      builder: (_) => CollectionPartsSheet(
        currentSong: widget.song,
        collectionTitle: _collectionTitle,
        partsTitle: _videoTitle,
        parts: _partsList,
        collection: _collectionList,
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (hours > 0) return '$hours:$minutes:$seconds';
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
    final fluent = FluentTheme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final playerProvider = Provider.of<PlayerProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final sbProvider = Provider.of<SponsorBlockProvider>(context);
    final song = widget.song;
    final bool isLiveMode = playerProvider.isLiveMode;
    final bool isLoading =
        !playerProvider.hasLiveError &&
        (playerProvider.isLiveLoading ||
            playerProvider.player.processingState == ProcessingState.buffering ||
            playerProvider.player.processingState == ProcessingState.loading);

    return Container(
      color: fluent.micaBackground,
      child: Column(
        children: [
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: fluent.layerSurface,
              border: Border(
                bottom: BorderSide(color: fluent.borderSubtle, width: 1),
              ),
            ),
            child: Row(
              children: [
                FluentIconButton(
                  icon: Icons.keyboard_arrow_down_rounded,
                  tooltip: '${S.of(context).common_retract} (Esc)',
                  onPressed: widget.onCollapse,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 22,
                    child: AutoScrollText(
                      text: '${song.title}  —  ${song.artist}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: fluent.textSecondary,
                      ),
                    ),
                  ),
                ),
                FluentButton(
                  onPressed: () => settingsProvider.setDesktopLyricsEnabled(
                    !settingsProvider.desktopLyricsEnabled,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.subtitles_outlined,
                        size: 15,
                        color: settingsProvider.desktopLyricsEnabled
                            ? fluent.accent
                            : fluent.textPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(S.of(context).desktop_lyrics_section),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 420,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: fluent.layerSurface,
                      border: Border(
                        right: BorderSide(color: fluent.borderSubtle, width: 1),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FluentCard(
                          padding: EdgeInsets.zero,
                          borderRadius: BorderRadius.circular(
                            fluent.radiusLarge,
                          ),
                          child: SizedBox(
                            width: 260,
                            height: 260,
                            child: song.coverUrl.isNotEmpty
                                ? Image.network(
                                    song.coverUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.music_note,
                                      size: 72,
                                      color: fluent.accent,
                                    ),
                                  )
                                : Icon(
                                    Icons.music_note,
                                    size: 72,
                                    color: fluent.accent,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 26,
                          width: double.infinity,
                          child: AutoScrollText(
                            text: song.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: fluent.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          onEnter: (_) =>
                              setState(() => _artistHovered = true),
                          onExit: (_) =>
                              setState(() => _artistHovered = false),
                          child: GestureDetector(
                            onTap: _openArtistSpace,
                            child: Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: _artistHovered
                                    ? fluent.accent
                                    : fluent.textSecondary,
                                decoration: _artistHovered
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        StreamBuilder<Duration?>(
                          stream: playerProvider.player.durationStream,
                          builder: (context, durSnap) {
                            final duration = durSnap.data ?? Duration.zero;
                            return StreamBuilder<Duration>(
                              stream: playerProvider.coarsePositionStream,
                              initialData: playerProvider.player.position,
                              builder: (context, posSnap) {
                                final position = posSnap.data ?? Duration.zero;
                                final maxSec = duration.inSeconds.toDouble();
                                final curSec = _isDragging
                                    ? _dragValue
                                    : position.inSeconds.toDouble();
                                final val = maxSec > 0
                                    ? curSec.clamp(0.0, maxSec)
                                    : 0.0;
                                return Column(
                                  children: [
                                    Slider(
                                      value: isLiveMode ? 0.0 : val,
                                      min: 0,
                                      max: (!isLiveMode && maxSec > 0)
                                          ? maxSec
                                          : 1.0,
                                      onChangeStart: isLiveMode
                                          ? null
                                          : (v) => setState(() {
                                              _isDragging = true;
                                              _dragValue = v;
                                            }),
                                      onChanged: isLiveMode
                                          ? null
                                          : (v) =>
                                                setState(() => _dragValue = v),
                                      onChangeEnd: isLiveMode
                                          ? null
                                          : (v) {
                                              setState(
                                                () => _isDragging = false,
                                              );
                                              playerProvider.seek(
                                                Duration(seconds: v.toInt()),
                                              );
                                            },
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            isLiveMode
                                                ? S.of(context).live_badge_live
                                                : _formatDuration(
                                                    Duration(
                                                      seconds: val.toInt(),
                                                    ),
                                                  ),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: fluent.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            isLiveMode
                                                ? '--:--'
                                                : _formatDuration(duration),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: fluent.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FluentIconButton(
                              icon: _playModeIcon(playerProvider.playMode),
                              onPressed:
                                  (isLiveMode ||
                                      playerProvider.recommendationAutoPlay)
                                  ? null
                                  : playerProvider.togglePlayMode,
                            ),
                            const SizedBox(width: 10),
                            FluentIconButton(
                              icon: Icons.skip_previous_rounded,
                              size: 38,
                              iconSize: 24,
                              onPressed: playerProvider.hasPrevious
                                  ? playerProvider.playPrevious
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: playerProvider.togglePlayPause,
                              child: Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: fluent.accent,
                                  borderRadius: BorderRadius.circular(
                                    fluent.radiusLarge,
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.onPrimary,
                                        ),
                                      )
                                    : Icon(
                                        playerProvider.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 26,
                                        color: colorScheme.onPrimary,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            FluentIconButton(
                              icon: Icons.skip_next_rounded,
                              size: 38,
                              iconSize: 24,
                              onPressed: playerProvider.hasNext
                                  ? playerProvider.playNext
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            FluentIconButton(
                              icon: Icons.queue_music_rounded,
                              onPressed: isLiveMode
                                  ? null
                                  : widget.onToggleQueue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            if (!isLiveMode) ...[
                              if (_hasCollectionOrParts)
                                FluentIconButton(
                                  icon: _partsList.isNotEmpty
                                      ? Icons.video_library_outlined
                                      : Icons.auto_awesome_motion_outlined,
                                  tooltip: S.of(context).common_parts,
                                  onPressed: _openCollectionPartsSheet,
                                ),
                              FluentIconButton(
                                icon: Icons.high_quality_outlined,
                                tooltip: S.of(context).common_audio_quality,
                                onPressed: () => showAdaptiveSheetOrDialog(
                                  context: context,
                                  desktopTitle: S
                                      .of(context)
                                      .common_audio_quality,
                                  maxWidth: 460,
                                  maxHeight: 540,
                                  builder: (_) => QualityDialog(song: song),
                                ),
                              ),
                              FluentIconButton(
                                icon: Icons.timer_outlined,
                                tooltip: S.of(context).common_time,
                                active: playerProvider.isTimerActive,
                                onPressed: () => showAdaptiveSheetOrDialog(
                                  context: context,
                                  desktopTitle: S.of(context).common_time,
                                  maxWidth: 440,
                                  maxHeight: 520,
                                  builder: (_) => const TimerDialog(),
                                ),
                              ),
                              FluentIconButton(
                                icon: Icons.playlist_add_outlined,
                                tooltip: S
                                    .of(context)
                                    .weight_song_list_add_to_local,
                                onPressed: () => showAdaptiveSheetOrDialog(
                                  context: context,
                                  desktopTitle: S
                                      .of(context)
                                      .weight_song_list_add_to_local,
                                  maxWidth: 460,
                                  maxHeight: 520,
                                  builder: (_) =>
                                      AddToPlaylistSheet(song: song),
                                ),
                              ),
                              FluentIconButton(
                                icon: Icons.info_outline_rounded,
                                tooltip: S.of(context).common_detail,
                                onPressed: () => showAdaptiveSheetOrDialog(
                                  context: context,
                                  desktopTitle: song.title,
                                  maxWidth: 760,
                                  maxHeight: 680,
                                  builder: (_) => VideoDetailPage(
                                    bvid: song.bvid,
                                    simplified: false,
                                    contextList: playerProvider.playlist,
                                  ),
                                ),
                              ),
                              if (sbProvider.enableSponsorBlock &&
                                  sbProvider.currentSegments.isNotEmpty)
                                FluentIconButton(
                                  icon: Icons.shield_outlined,
                                  tooltip: S.of(context).sb_segment_info,
                                  onPressed: () => showAdaptiveSheetOrDialog(
                                    context: context,
                                    desktopTitle: S.of(context).sb_segment_info,
                                    maxWidth: 520,
                                    maxHeight: 540,
                                    builder: (_) => SBDetailDialog(
                                      onSeek: (pos) =>
                                          playerProvider.player.seek(pos),
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    color: fluent.micaBackground,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          scaffoldBackgroundColor: fluent.micaBackground,
                        ),
                        child: LyricsPage(
                          song: song,
                          onBack: widget.onCollapse,
                          onPlaylist: widget.onToggleQueue,
                          showControls: false,
                          showBackButton: false,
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
  }
}
