import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';
import 'package:utopia_music/widgets/common/cached_cover_image.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';

class CollectionPartsSheet extends StatefulWidget {
  final Song currentSong;
  final String? collectionTitle;
  final String? partsTitle;
  final List<Song> parts;
  final List<Song> collection;

  const CollectionPartsSheet({
    super.key,
    required this.currentSong,
    this.collectionTitle,
    this.partsTitle,
    required this.parts,
    required this.collection,
  });

  @override
  State<CollectionPartsSheet> createState() => _CollectionPartsSheetState();
}

class _CollectionPartsSheetState extends State<CollectionPartsSheet> {
  late bool _showingParts;
  bool _isSavedLocally = false;

  bool get _hasBoth => widget.parts.isNotEmpty && widget.collection.isNotEmpty;

  List<Song> get _activeItems =>
      _showingParts ? widget.parts : widget.collection;

  @override
  void initState() {
    super.initState();
    _showingParts = widget.parts.isNotEmpty;
    if (widget.parts.isNotEmpty) {
      DatabaseService().isLocalPartSaved(widget.currentSong.bvid).then((saved) {
        if (mounted) {
          setState(() => _isSavedLocally = saved);
        }
      });
    }
  }

  Future<void> _saveToLocalParts() async {
    if (widget.parts.isEmpty) return;
    final bvid = widget.currentSong.bvid;
    final rawTitle = widget.partsTitle?.trim().isNotEmpty == true
        ? widget.partsTitle!.trim()
        : (widget.currentSong.originTitle.trim().isNotEmpty
            ? widget.currentSong.originTitle.trim()
            : widget.currentSong.title);
    await DatabaseService().saveLocalPartCollection(
      bvid: bvid,
      title: rawTitle,
      description: bvid,
      coverUrl: widget.currentSong.coverUrl,
      songs: widget.parts,
    );
    if (!mounted) return;
    setState(() => _isSavedLocally = true);
    Provider.of<LibraryProvider>(
      context,
      listen: false,
    ).refreshLibrary(localOnly: true);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isZh ? '已保存分P合集到本地曲库' : 'Saved multi-part collection locally',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _isCurrentItem(Song item) {
    if (item.bvid != widget.currentSong.bvid) return false;
    if (_showingParts && item.cid != 0 && widget.currentSong.cid != 0) {
      return item.cid == widget.currentSong.cid;
    }
    return true;
  }

  Future<void> _replaceOrderedPlaylist() async {
    final items = _activeItems;
    if (items.isEmpty) return;

    final playerProvider = context.read<PlayerProvider>();
    await playerProvider.replacePlaylistWithOrderedCollection(
      items,
      widget.currentSong,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isZh
              ? '已顺序替换为当前${_showingParts ? '分P' : '合集'}列表并开启列表循环'
              : 'Replaced queue in order with loop mode enabled',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);
    final items = _activeItems;
    final headerTitle = _showingParts
        ? S.of(context).common_parts
        : (widget.collectionTitle?.isNotEmpty == true
              ? widget.collectionTitle!
              : S.of(context).common_collection);

    final content = Column(
      children: [
        if (!isDesktop) const SizedBox(height: 10),
        if (!isDesktop)
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, isDesktop ? 14 : 14, 16, 10),
          child: Row(
            children: [
              Icon(
                _showingParts
                    ? Icons.video_library_outlined
                    : Icons.auto_awesome_motion_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$headerTitle (${items.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!isDesktop)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
        if (_hasBoth)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(
                      '${S.of(context).common_parts} (${widget.parts.length})',
                    ),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(
                      '${S.of(context).common_collection} (${widget.collection.length})',
                    ),
                  ),
                ],
                selected: {_showingParts},
                onSelectionChanged: (selection) {
                  setState(() {
                    _showingParts = selection.first;
                  });
                },
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _replaceOrderedPlaylist,
                  icon: const Icon(Icons.playlist_play_rounded),
                  label: Text(
                    isZh ? '顺序替换当前播放列表' : 'Replace Queue in Order',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isDesktop ? 8 : 14),
                    ),
                  ),
                ),
              ),
              if (_showingParts && widget.parts.isNotEmpty) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _saveToLocalParts,
                  icon: Icon(
                    _isSavedLocally
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _isSavedLocally
                        ? (isZh ? '更新本地分P' : 'Update Local')
                        : (isZh ? '保存到本地分P' : 'Save Locally'),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isDesktop ? 8 : 14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isCurrent = _isCurrentItem(item);
              return ListTile(
                selected: isCurrent,
                selectedTileColor: colorScheme.primaryContainer.withValues(
                  alpha: 0.35,
                ),
                leading: Stack(
                  alignment: Alignment.center,
                  children: [
                    CachedCoverImage.small(
                      imageUrl: item.coverUrl,
                      size: 46,
                      borderRadius: BorderRadius.circular(8),
                      placeholderColor: colorScheme.surfaceContainerHighest,
                    ),
                    if (isCurrent)
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.graphic_eq_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                  ],
                ),
                title: AutoScrollText(
                  text: item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrent
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isCurrent ? colorScheme.primary : null,
                  ),
                ),
                subtitle: item.artist.isNotEmpty
                    ? Text(
                        item.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    : null,
                trailing: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isCurrent
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                onTap: () async {
                  final playerProvider = context.read<PlayerProvider>();
                  await playerProvider.replacePlaylistWithOrderedCollection(
                    items,
                    item,
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              );
            },
          ),
        ),
      ],
    );

    if (isDesktop) {
      return Material(type: MaterialType.transparency, child: content);
    }

    return LiquidGlassSheetSurface(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: content,
      ),
    );
  }
}
