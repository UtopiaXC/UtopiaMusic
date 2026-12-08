import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_detail_sheet.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_form_sheet.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/fluent/fluent_context_menu.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';

/// Argus-inspired Fluent navigation sidebar / sub-category rail.
///
/// In [DesktopNavPosition.side], acts as the full left NavigationView rail.
/// In [DesktopNavPosition.top], renders contextual sub-navigation for Discover
/// and Library playlists while keeping Settings' own two-pane rail intact.
class DesktopSidebar extends StatefulWidget {
  final int selectedIndex;
  final DesktopNavPosition navPosition;
  final DiscoverCategoryType? activeDiscoverCategory;
  final ValueChanged<DiscoverCategoryType> onSelectDiscoverCategory;
  final MusicDiscoverSection? activeMusicSection;
  final ValueChanged<MusicDiscoverSection>? onSelectMusicSection;
  final ValueChanged<int> onSelectMainTab;

  const DesktopSidebar({
    super.key,
    required this.selectedIndex,
    this.navPosition = DesktopNavPosition.top,
    required this.activeDiscoverCategory,
    required this.onSelectDiscoverCategory,
    this.activeMusicSection,
    this.onSelectMusicSection,
    required this.onSelectMainTab,
  });

  @override
  State<DesktopSidebar> createState() => _DesktopSidebarState();
}

class _DesktopSidebarState extends State<DesktopSidebar> {
  List<LocalPlaylist> _localPlaylists = const [];
  int _lastLibrarySignal = -1;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _loadLocalPlaylists();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final signal = Provider.of<LibraryProvider>(context).refreshSignal;
    if (signal != _lastLibrarySignal) {
      _lastLibrarySignal = signal;
      _loadLocalPlaylists();
    }
  }

  Future<void> _loadLocalPlaylists() async {
    try {
      final playlists = await DatabaseService().getLocalPlaylists();
      if (mounted) {
        setState(() {
          _localPlaylists = playlists;
        });
      }
    } catch (_) {
      // Ignore DB startup race in tests or early initialization.
    }
  }

  void _createLocalPlaylist() {
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).pages_library_category_create_local,
      maxWidth: 460,
      maxHeight: 360,
      builder: (sheetContext) => PlaylistFormSheet(
        onSubmit: (title, description) async {
          await DatabaseService().createLocalPlaylist(title, description);
          if (mounted) {
            Provider.of<LibraryProvider>(
              context,
              listen: false,
            ).refreshLibrary(localOnly: true);
          }
        },
      ),
    );
  }

  void _openPlaylist(LocalPlaylist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PlaylistDetailSheet(
          playlist: playlist,
          onUpdate: () {
            Provider.of<LibraryProvider>(
              context,
              listen: false,
            ).refreshLibrary(localOnly: true);
          },
        ),
      ),
    );
  }

  Future<void> _playAllPlaylist(LocalPlaylist playlist) async {
    final songs = await DatabaseService().getLocalPlaylistSongs(playlist.id);
    if (!mounted || songs.isEmpty) return;
    Provider.of<PlayerProvider>(
      context,
      listen: false,
    ).setPlaylistAndPlay(songs, songs.first);
  }

  Future<void> _deletePlaylist(LocalPlaylist playlist) async {
    await DatabaseService().deleteLocalPlaylist(playlist.id);
    if (mounted) {
      Provider.of<LibraryProvider>(
        context,
        listen: false,
      ).refreshLibrary(localOnly: true);
    }
  }

  void _showPlaylistContextMenu(
    BuildContext context,
    Offset globalPosition,
    LocalPlaylist playlist,
  ) {
    showFluentContextMenu(
      context: context,
      globalPosition: globalPosition,
      items: [
        FluentContextMenuItem(
          icon: Icons.play_arrow_rounded,
          label: S.of(context).common_play_all,
          onTap: () => _playAllPlaylist(playlist),
        ),
        FluentContextMenuItem(
          icon: Icons.open_in_new_rounded,
          label: S.of(context).common_detail,
          onTap: () => _openPlaylist(playlist),
        ),
        const FluentContextMenuDivider(),
        FluentContextMenuItem(
          icon: Icons.delete_outline,
          label: S.of(context).common_clean,
          isDestructive: true,
          onTap: () => _deletePlaylist(playlist),
        ),
      ],
    );
  }

  IconData _iconForDiscover(DiscoverCategoryType type) {
    switch (type) {
      case DiscoverCategoryType.recommend:
        return Icons.explore_outlined;
      case DiscoverCategoryType.feed:
        return Icons.apps_outlined;
      case DiscoverCategoryType.history:
        return Icons.history;
      case DiscoverCategoryType.subscribe:
        return Icons.people_outline;
      case DiscoverCategoryType.live:
        return Icons.live_tv_outlined;
      case DiscoverCategoryType.rank:
        return Icons.leaderboard_outlined;
      case DiscoverCategoryType.musicRank:
        return Icons.music_note_outlined;
      case DiscoverCategoryType.kichikuRank:
        return Icons.graphic_eq;
    }
  }

  String _titleForDiscover(BuildContext context, DiscoverCategoryType type) {
    switch (type) {
      case DiscoverCategoryType.recommend:
        return S.of(context).pages_discover_category_recommend;
      case DiscoverCategoryType.feed:
        return S.of(context).pages_discover_category_feed;
      case DiscoverCategoryType.history:
        return S.of(context).pages_discover_category_history;
      case DiscoverCategoryType.subscribe:
        return S.of(context).pages_discover_category_subscribe;
      case DiscoverCategoryType.live:
        return S.of(context).pages_discover_category_live;
      case DiscoverCategoryType.rank:
        return S.of(context).pages_discover_category_rank;
      case DiscoverCategoryType.musicRank:
        return S.of(context).pages_discover_category_music_rank;
      case DiscoverCategoryType.kichikuRank:
        return S.of(context).pages_discover_category_kichiku_rank;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final discoverProvider = Provider.of<DiscoverProvider>(context);
    final bool isMusicMode = Provider.of<SettingsProvider>(
      context,
    ).enableMusicPlayerMode;
    final bool isZh = Localizations.localeOf(context).languageCode == 'zh';
    final categories = discoverProvider.visibleCategories;
    final activeSection =
        widget.activeMusicSection ?? MusicDiscoverSection.curated;

    final bool isSideMode = widget.navPosition == DesktopNavPosition.side;
    final double width = isSideMode && _collapsed ? 56 : 210;

    final musicNavItems = <(MusicDiscoverSection, IconData, String)>[
      (
        MusicDiscoverSection.curated,
        Icons.auto_awesome_outlined,
        isZh ? '精选音乐' : 'For You',
      ),
      (
        MusicDiscoverSection.hot,
        Icons.local_fire_department_outlined,
        isZh ? '热歌精选' : 'Hot Hits',
      ),
      (
        MusicDiscoverSection.newMusic,
        Icons.album_outlined,
        isZh ? '新歌分区' : 'New Music',
      ),
      (
        MusicDiscoverSection.podcasts,
        Icons.podcasts_outlined,
        isZh ? '播客电台' : 'Podcasts',
      ),
    ];

    final biliChannelItems = <(MusicDiscoverSection, IconData, String)>[
      (
        MusicDiscoverSection.biliRecommend,
        Icons.explore_outlined,
        S.of(context).pages_discover_category_recommend,
      ),
      (
        MusicDiscoverSection.biliFeed,
        Icons.dynamic_feed_outlined,
        S.of(context).pages_discover_category_feed,
      ),
      (
        MusicDiscoverSection.biliHistory,
        Icons.history,
        S.of(context).pages_discover_category_history,
      ),
      (
        MusicDiscoverSection.biliSubscribe,
        Icons.people_outline,
        S.of(context).pages_discover_category_subscribe,
      ),
      (
        MusicDiscoverSection.biliLive,
        Icons.live_tv_outlined,
        S.of(context).pages_discover_category_live,
      ),
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: width,
      decoration: BoxDecoration(
        color: fluent.micaBackground,
        border: Border(right: BorderSide(color: fluent.borderSubtle, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isSideMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: Row(
                children: [
                  FluentIconButton(
                    icon: Icons.menu,
                    size: 32,
                    iconSize: 17,
                    onPressed: () => setState(() => _collapsed = !_collapsed),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              children: [
                if (isSideMode) ...[
                  if (!_collapsed)
                    _SectionLabel(label: S.of(context).pages_tag_discover),
                  _FluentNavItem(
                    icon: Icons.explore_outlined,
                    label: S.of(context).pages_tag_discover,
                    selected: widget.selectedIndex == 0,
                    collapsed: _collapsed,
                    onTap: () => widget.onSelectMainTab(0),
                  ),
                  _FluentNavItem(
                    icon: Icons.library_music_outlined,
                    label: S.of(context).pages_tag_library,
                    selected: widget.selectedIndex == 1,
                    collapsed: _collapsed,
                    onTap: () => widget.onSelectMainTab(1),
                  ),
                  _FluentNavItem(
                    icon: Icons.download_outlined,
                    label: S.of(context).desktop_sidebar_downloads,
                    selected: widget.selectedIndex == 2,
                    collapsed: _collapsed,
                    onTap: () => widget.onSelectMainTab(2),
                  ),
                  if (!_collapsed) const SizedBox(height: 10),
                ],
                if (widget.selectedIndex == 0 && (!_collapsed || !isSideMode)) ...[
                  if (isMusicMode) ...[
                    _SectionLabel(label: isZh ? '发现音乐' : 'Music'),
                    for (final item in musicNavItems)
                      _FluentNavItem(
                        icon: item.$2,
                        label: item.$3,
                        selected: activeSection == item.$1,
                        onTap: () => widget.onSelectMusicSection?.call(item.$1),
                      ),
                    const SizedBox(height: 10),
                    _SectionLabel(label: isZh ? 'B站频道' : 'Channels'),
                    for (final item in biliChannelItems)
                      _FluentNavItem(
                        icon: item.$2,
                        label: item.$3,
                        selected: activeSection == item.$1,
                        onTap: () => widget.onSelectMusicSection?.call(item.$1),
                      ),
                  ] else ...[
                    _SectionLabel(label: S.of(context).pages_tag_discover),
                    for (final category in categories)
                      _FluentNavItem(
                        icon: _iconForDiscover(category),
                        label: _titleForDiscover(context, category),
                        selected: widget.activeDiscoverCategory == category,
                        onTap: () => widget.onSelectDiscoverCategory(category),
                      ),
                  ],
                  const SizedBox(height: 12),
                ],
                if (!_collapsed || !isSideMode) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            S.of(context).desktop_sidebar_playlists,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: fluent.textSecondary,
                            ),
                          ),
                        ),
                        FluentIconButton(
                          icon: Icons.add,
                          size: 26,
                          iconSize: 16,
                          tooltip: S
                              .of(context)
                              .pages_library_category_create_local,
                          onPressed: _createLocalPlaylist,
                        ),
                      ],
                    ),
                  ),
                  if (_localPlaylists.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        S.of(context).pages_library_category_empty_local,
                        style: TextStyle(
                          fontSize: 12,
                          color: fluent.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    )
                  else
                    for (final playlist in _localPlaylists)
                      _FluentNavItem(
                        icon: Icons.queue_music_rounded,
                        label: playlist.title,
                        selected: false,
                        onTap: () => _openPlaylist(playlist),
                        onSecondaryTapDown: (details) =>
                            _showPlaylistContextMenu(
                              context,
                              details.globalPosition,
                              playlist,
                            ),
                      ),
                ],
              ],
            ),
          ),
          if (isSideMode) ...[
            Divider(height: 1, color: fluent.borderSubtle),
            Padding(
              padding: const EdgeInsets.all(8),
              child: _FluentNavItem(
                icon: Icons.settings_outlined,
                label: S.of(context).pages_tag_settings,
                selected: widget.selectedIndex == 3,
                collapsed: _collapsed,
                onTap: () => widget.onSelectMainTab(3),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fluent.textSecondary,
        ),
      ),
    );
  }
}

class _FluentNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;
  final GestureTapDownCallback? onSecondaryTapDown;

  const _FluentNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.collapsed = false,
    this.onSecondaryTapDown,
  });

  @override
  State<_FluentNavItem> createState() => _FluentNavItemState();
}

class _FluentNavItemState extends State<_FluentNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final Color bg = widget.selected
        ? fluent.controlFill
        : (_hovered
              ? fluent.controlFill.withValues(alpha: 0.6)
              : Colors.transparent);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onSecondaryTapDown: widget.onSecondaryTapDown,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(fluent.radiusMedium),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (widget.selected)
                  Positioned(
                    left: 0,
                    top: 9,
                    bottom: 9,
                    child: Container(
                      width: 3,
                      decoration: BoxDecoration(
                        color: fluent.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.collapsed ? 0 : 12,
                  ),
                  child: Row(
                    mainAxisAlignment: widget.collapsed
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      Icon(
                        widget.icon,
                        size: 16,
                        color: widget.selected
                            ? fluent.accent
                            : fluent.textSecondary,
                      ),
                      if (!widget.collapsed) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: widget.selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: widget.selected
                                  ? fluent.textPrimary
                                  : fluent.textPrimary.withValues(alpha: 0.88),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
