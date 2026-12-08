import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';
import 'package:utopia_music/widgets/fluent/fluent_context_menu.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/song_list/add_to_playlist_sheet.dart';
import 'package:utopia_music/widgets/video/video_detail.dart';

/// Fluent Design right-hand playback queue panel with right-click context menus.
class DesktopPlaylistDrawer extends StatefulWidget {
  final VoidCallback onClose;

  const DesktopPlaylistDrawer({super.key, required this.onClose});

  @override
  State<DesktopPlaylistDrawer> createState() => _DesktopPlaylistDrawerState();
}

class _DesktopPlaylistDrawerState extends State<DesktopPlaylistDrawer> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrent(List<Song> playlist, Song? currentSong) {
    if (currentSong == null || !_scrollController.hasClients) return;
    final index = playlist.indexWhere(
      (s) => s.bvid == currentSong.bvid && s.cid == currentSong.cid,
    );
    if (index == -1) return;
    final targetOffset = (index * 54.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _showItemContextMenu(
    BuildContext context,
    Offset globalPosition,
    Song song,
    int index,
  ) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    showFluentContextMenu(
      context: context,
      globalPosition: globalPosition,
      items: [
        FluentContextMenuItem(
          icon: Icons.play_arrow_rounded,
          label: S.of(context).desktop_context_play_now,
          onTap: () => playerProvider.playSong(song),
        ),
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
        const FluentContextMenuDivider(),
        FluentContextMenuItem(
          icon: Icons.delete_outline,
          label: S.of(context).desktop_context_remove_from_queue,
          isDestructive: true,
          onTap: () => playerProvider.removeSong(index),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final playlist = playerProvider.playlist;
    final currentSong = playerProvider.currentSong;
    final fluent = FluentTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 330,
      decoration: BoxDecoration(
        color: fluent.elevatedSurface,
        border: Border(left: BorderSide(color: fluent.borderStrong, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.14),
            blurRadius: 18,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 46,
            padding: const EdgeInsets.fromLTRB(14, 0, 8, 0),
            decoration: BoxDecoration(
              color: fluent.layerSurface,
              border: Border(
                bottom: BorderSide(color: fluent.borderSubtle, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${S.of(context).weight_play_list_label_name} (${playlist.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: fluent.textPrimary,
                    ),
                  ),
                ),
                FluentIconButton(
                  icon: Icons.my_location,
                  size: 28,
                  iconSize: 16,
                  onPressed: () => _scrollToCurrent(playlist, currentSong),
                ),
                FluentIconButton(
                  icon: Icons.delete_outline,
                  size: 28,
                  iconSize: 16,
                  tooltip: S.of(context).common_clean,
                  onPressed: playlist.isEmpty
                      ? null
                      : playerProvider.clearPlaylist,
                ),
                FluentIconButton(
                  icon: Icons.close,
                  size: 28,
                  iconSize: 16,
                  tooltip: S.of(context).common_close,
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),
          Expanded(
            child: playlist.isEmpty
                ? Center(
                    child: Text(
                      S.of(context).pages_library_playlist_empty,
                      style: TextStyle(
                        fontSize: 13,
                        color: fluent.textSecondary,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemExtent: 54,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    itemCount: playlist.length,
                    itemBuilder: (context, index) {
                      final song = playlist[index];
                      final bool isCurrent =
                          currentSong != null &&
                          song.bvid == currentSong.bvid &&
                          song.cid == currentSong.cid;

                      return _QueueRow(
                        song: song,
                        isCurrent: isCurrent,
                        onTap: () => playerProvider.playSong(song),
                        onRemove: () => playerProvider.removeSong(index),
                        onSecondaryTapDown: (d) => _showItemContextMenu(
                          context,
                          d.globalPosition,
                          song,
                          index,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends StatefulWidget {
  final Song song;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final GestureTapDownCallback onSecondaryTapDown;

  const _QueueRow({
    required this.song,
    required this.isCurrent,
    required this.onTap,
    required this.onRemove,
    required this.onSecondaryTapDown,
  });

  @override
  State<_QueueRow> createState() => _QueueRowState();
}

class _QueueRowState extends State<_QueueRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final Color bg = widget.isCurrent
        ? fluent.controlFill
        : (_hovered
              ? fluent.controlFill.withValues(alpha: 0.55)
              : Colors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
            border: widget.isCurrent
                ? Border.all(color: fluent.borderSubtle, width: 1)
                : null,
          ),
          child: Row(
            children: [
              if (widget.isCurrent)
                Container(
                  width: 3,
                  height: 20,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: fluent.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(fluent.radiusSmall),
                child: widget.song.coverUrl.isNotEmpty
                    ? Image.network(
                        '${widget.song.coverUrl}@100w_100h.webp',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _ThumbFallback(fluent),
                      )
                    : _ThumbFallback(fluent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoScrollText(
                      text: widget.song.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: widget.isCurrent
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: widget.isCurrent
                            ? fluent.accent
                            : fluent.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      widget.song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: fluent.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (_hovered || widget.isCurrent)
                FluentIconButton(
                  icon: Icons.close,
                  size: 26,
                  iconSize: 14,
                  onPressed: widget.onRemove,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThumbFallback extends StatelessWidget {
  final FluentThemeExtension fluent;

  const _ThumbFallback(this.fluent);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      color: fluent.controlFill,
      child: Icon(Icons.music_note, size: 16, color: fluent.accent),
    );
  }
}
