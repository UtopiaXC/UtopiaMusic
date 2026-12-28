import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/pages/main/library/widgets/online_playlist_detail_sheet.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_detail_sheet.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_form_sheet.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/connection/video/library.dart';
import 'package:utopia_music/utils/scheme_launch.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/widgets/common/cached_cover_image.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';

const String _tag = "PLAYLIST_CATEGORY_WIDGET";

enum PlaylistCategoryType { favorites, collections, local, parts }

class PlaylistInfo {
  final String id;
  final String title;
  final String coverUrl;
  final int count;
  final bool isLocal;
  final dynamic originalData;

  PlaylistInfo({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.count,
    this.isLocal = false,
    this.originalData,
  });
}

class PlaylistCategoryWidget extends StatefulWidget {
  final PlaylistCategoryType type;
  final String title;
  final int refreshSignal;
  final VoidCallback? onLoginTap;
  final bool showDragHandle;
  final int? dragIndex;

  const PlaylistCategoryWidget({
    super.key,
    required this.type,
    required this.title,
    this.refreshSignal = 0,
    this.onLoginTap,
    this.showDragHandle = false,
    this.dragIndex,
  });

  @override
  State<PlaylistCategoryWidget> createState() => _PlaylistCategoryWidgetState();
}

class _PlaylistCategoryWidgetState extends State<PlaylistCategoryWidget>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isLoading = false;
  bool _hasLoaded = false;

  String? _errorMessage;
  List<PlaylistInfo> _playlists = [];
  final LibraryApi _libraryApi = LibraryApi();

  late AnimationController _expandController;
  late Animation<double> _animation;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.fastOutSlowIn,
    );
    _loadData(forceRefresh: false);
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PlaylistCategoryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshSignal != oldWidget.refreshSignal) {
      _loadData(forceRefresh: true);
    }
  }

  String get _cacheKey => 'library_${widget.type.name}';

  Future<void> _loadData({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoaded) {
      return;
    }

    final libraryProvider = Provider.of<LibraryProvider>(
      context,
      listen: false,
    );
    bool isLocalRefreshOnly = libraryProvider.isLocalRefreshOnly;
    if (!forceRefresh &&
        widget.type != PlaylistCategoryType.local &&
        widget.type != PlaylistCategoryType.parts &&
        isLocalRefreshOnly &&
        _playlists.isNotEmpty) {
      return;
    }

    if (!forceRefresh &&
        widget.type != PlaylistCategoryType.local &&
        widget.type != PlaylistCategoryType.parts) {
      final cached = await _loadFromCache();
      if (cached != null && cached.isNotEmpty) {
        if (mounted) {
          setState(() {
            _playlists = cached;
            _hasLoaded = true;
            _isLoading = false;
          });
        }
        _refreshInBackground();
        return;
      }
    }

    if (widget.type == PlaylistCategoryType.local) {
      await _loadLocalPlaylists();
    } else if (widget.type == PlaylistCategoryType.parts) {
      await _loadPartsPlaylists();
    } else {
      await _loadOnlinePlaylists();
    }
  }

  Future<List<PlaylistInfo>?> _loadFromCache() async {
    try {
      final jsonStr = await DatabaseService().getListCache(_cacheKey);
      if (jsonStr == null) return null;

      final List<dynamic> jsonList = json.decode(jsonStr);
      return jsonList
          .map(
            (item) => PlaylistInfo(
              id: item['id'] ?? '',
              title: item['title'] ?? '',
              coverUrl: item['coverUrl'] ?? '',
              count: item['count'] ?? 0,
              isLocal: item['isLocal'] ?? false,
              originalData: item['originalData'],
            ),
          )
          .toList();
    } catch (e) {
      Log.w(_tag, 'Failed to load from cache: $e');
      return null;
    }
  }

  Future<void> _saveToCache(List<PlaylistInfo> playlists) async {
    try {
      final jsonList = playlists
          .map(
            (p) => {
              'id': p.id,
              'title': p.title,
              'coverUrl': p.coverUrl,
              'count': p.count,
              'isLocal': p.isLocal,
              'originalData': p.originalData,
            },
          )
          .toList();
      final jsonStr = json.encode(jsonList);
      await DatabaseService().saveListCache(_cacheKey, jsonStr);
    } catch (e) {
      Log.w(_tag, 'Failed to save to cache: $e');
    }
  }

  Future<List<dynamic>> _fetchRawOnlinePlaylists(int mid) async {
    if (widget.type == PlaylistCategoryType.favorites) {
      return await _libraryApi.getFavoriteFolders(mid);
    }
    if (widget.type == PlaylistCategoryType.collections) {
      return await _libraryApi.getCollections(mid);
    }
    return [];
  }

  Future<void> _loadPartsPlaylists() async {
    if (!_hasLoaded) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final localParts = await DatabaseService().getLocalPartCollections();
      if (!mounted) return;
      setState(() {
        _playlists = localParts
            .map(
              (p) => PlaylistInfo(
                id: p.id.toString(),
                title: p.title,
                coverUrl: p.coverUrl ?? '',
                count: p.songCount,
                isLocal: true,
                originalData: p,
              ),
            )
            .toList();
        _errorMessage = null;
        _isLoading = false;
        _hasLoaded = true;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = '${S.of(context).common_failed}: $e';
        });
      }
    }
  }

  Future<void> _refreshInBackground() async {
    if (widget.type == PlaylistCategoryType.local ||
        widget.type == PlaylistCategoryType.parts) {
      return;
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (!authProvider.isLoggedIn) return;

      int mid = authProvider.userInfo?.mid ?? 0;
      final List<dynamic> rawList = await _fetchRawOnlinePlaylists(mid);

      if (!mounted || rawList.isEmpty) return;

      List<PlaylistInfo> processedList = [];
      for (var item in rawList) {
        String id = item['id']?.toString() ?? '';
        String title = item['title'] ?? '';
        String cover = item['cover'] ?? '';
        int count = item['media_count'] ?? 0;

        if (widget.type == PlaylistCategoryType.favorites &&
            (cover.isEmpty || cover.contains('bfs/archive/'))) {
          try {
            final info = await _libraryApi.getFavoriteFolderInfo(id);
            if (info != null) {
              cover = info['cover'] ?? cover;
            }
          } catch (e) {
            Log.w(_tag, 'Failed to fetch info for folder $id: $e');
          }
        }

        processedList.add(
          PlaylistInfo(
            id: id,
            title: title,
            coverUrl: cover,
            count: count,
            isLocal: false,
            originalData: item,
          ),
        );
      }

      await _saveToCache(processedList);
      if (mounted && !_listsEqual(_playlists, processedList)) {
        setState(() {
          _playlists = processedList;
        });
      }
    } catch (e) {
      Log.w(_tag, 'Background refresh failed: $e');
    }
  }

  bool _listsEqual(List<PlaylistInfo> a, List<PlaylistInfo> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].count != b[i].count) return false;
    }
    return true;
  }

  Future<void> _loadLocalPlaylists() async {
    if (!_hasLoaded) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final localPlaylists = await DatabaseService().getLocalPlaylists();
      if (mounted) {
        setState(() {
          _playlists = localPlaylists
              .map(
                (p) => PlaylistInfo(
                  id: p.id.toString(),
                  title: p.title,
                  coverUrl: p.coverUrl ?? '',
                  count: p.songCount,
                  isLocal: true,
                  originalData: p,
                ),
              )
              .toList();
          _isLoading = false;
          _hasLoaded = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = '${S.of(context).common_failed}: $e';
        });
      }
    }
  }

  Future<void> _loadOnlinePlaylists() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      if (mounted) {
        setState(() {
          _errorMessage = 'not_logged_in';
          _playlists = [];
          _hasLoaded = true;
        });
      }
      return;
    }

    if (_playlists.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      int mid = authProvider.userInfo?.mid ?? 0;

      final List<dynamic> rawList = await _fetchRawOnlinePlaylists(mid);

      if (mounted) {
        if (rawList.isEmpty) {
          setState(() {
            _playlists = [];
            _isLoading = false;
            _hasLoaded = true;
          });
        } else {
          List<PlaylistInfo> processedList = [];

          for (var item in rawList) {
            String id = item['id']?.toString() ?? '';
            String title = item['title'] ?? '';
            String cover = item['cover'] ?? '';
            int count = item['media_count'] ?? 0;

            if (widget.type == PlaylistCategoryType.favorites &&
                (cover.isEmpty || cover.contains('bfs/archive/'))) {
              try {
                final info = await _libraryApi.getFavoriteFolderInfo(id);
                if (info != null) {
                  cover = info['cover'] ?? cover;
                }
              } catch (e) {
                Log.w(_tag, 'Failed to fetch info for folder $id: $e');
              }
            }

            processedList.add(
              PlaylistInfo(
                id: id,
                title: title,
                coverUrl: cover,
                count: count,
                isLocal: false,
                originalData: item,
              ),
            );
          }

          await _saveToCache(processedList);
          setState(() {
            _playlists = processedList;
            _isLoading = false;
            _hasLoaded = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = S.of(context).pages_discover_error_network;
        });
      }
    }
  }

  void _handleCreateLocalPlaylist() {
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).pages_library_playlist_create,
      maxWidth: 460,
      maxHeight: 360,
      builder: (context) => PlaylistFormSheet(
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

  void _handlePlaylistTap(PlaylistInfo playlist) {
    if (playlist.isLocal) {
      final isPart = widget.type == PlaylistCategoryType.parts;
      showAdaptiveSheetOrDialog(
        context: context,
        desktopTitle: playlist.title,
        maxWidth: 640,
        maxHeight: 680,
        mobileMinChildSize: 0.72,
        builder: (context) => PlaylistDetailSheet(
          playlist: playlist.originalData as LocalPlaylist,
          isPartCollection: isPart,
          onUpdate: () {
            Provider.of<LibraryProvider>(
              context,
              listen: false,
            ).refreshLibrary(localOnly: true);
          },
        ),
        mobileScrollableBuilder: (context, sc) => PlaylistDetailSheet(
          playlist: playlist.originalData as LocalPlaylist,
          isPartCollection: isPart,
          scrollController: sc,
          onUpdate: () {
            Provider.of<LibraryProvider>(
              context,
              listen: false,
            ).refreshLibrary(localOnly: true);
          },
        ),
      );
    } else {
      showAdaptiveSheetOrDialog(
        context: context,
        desktopTitle: playlist.title,
        maxWidth: 680,
        maxHeight: 700,
        mobileMinChildSize: 0.72,
        builder: (context) => OnlinePlaylistDetailSheet(
          playlistInfo: playlist,
          isCollection: widget.type == PlaylistCategoryType.collections,
        ),
        mobileScrollableBuilder: (context, sc) => OnlinePlaylistDetailSheet(
          playlistInfo: playlist,
          isCollection: widget.type == PlaylistCategoryType.collections,
          scrollController: sc,
        ),
      );
    }
  }

  Future<void> _launchBilibili() async {
    await SchemeLauncher.launchBilibili(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = Theme.of(context).colorScheme;
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(colorScheme),
        _buildCoverFlow(),
        SizeTransition(
          sizeFactor: _animation,
          axisAlignment: -1.0,
          child: _buildExpandedList(),
        ),
      ],
    );

    if (isLiquidGlass) {
      return LiquidGlassSurface(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        borderRadius: BorderRadius.circular(18),
        useRealLens: false,
        child: body,
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }

  Widget _buildHeader(ColorScheme colorScheme) {
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
    final headerContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Text(
            widget.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          if (widget.showDragHandle && widget.dragIndex != null)
            ReorderableDragStartListener(
              index: widget.dragIndex!,
              child: const Icon(Icons.drag_handle),
            ),
          const SizedBox(width: 8),
          Icon(
            _isExpanded ? Icons.expand_less : Icons.expand_more,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );

    if (isLiquidGlass) {
      final bool isDark = Theme.of(context).brightness == Brightness.dark;
      return Padding(
        padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 4.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.035),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : Colors.black.withValues(alpha: 0.05),
              width: 0.5,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                  if (_isExpanded) {
                    _expandController.forward();
                  } else {
                    _expandController.reverse();
                  }
                });
              },
              child: headerContent,
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
          if (_isExpanded) {
            _expandController.forward();
          } else {
            _expandController.reverse();
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: headerContent,
      ),
    );
  }

  Widget _buildCoverFlow() {
    if (_errorMessage == 'not_logged_in') {
      return _buildErrorState(
        S.of(context).pages_library_category_not_logged_in,
        S.of(context).pages_library_category_login,
        () {
          if (widget.onLoginTap != null) {
            widget.onLoginTap!();
          } else {
            Provider.of<AuthProvider>(context, listen: false).login();
          }
        },
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState(
        _errorMessage!,
        S.of(context).common_refresh,
        () => _loadData(forceRefresh: true),
      );
    }

    if (_isLoading) {
      return const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_playlists.isEmpty) {
      if (widget.type == PlaylistCategoryType.local) {
        return _buildEmptyState(
          S.of(context).pages_library_category_empty_local,
          S.of(context).common_create,
          _handleCreateLocalPlaylist,
        );
      } else if (widget.type == PlaylistCategoryType.parts) {
        return _buildEmptyState(
          S.of(context).pages_library_category_empty_parts,
          S.of(context).common_refresh,
          () => _loadData(forceRefresh: true),
        );
      } else {
        return _buildEmptyState(
          S.of(context).pages_library_category_empty_online(widget.title),
          S.of(context).pages_library_category_go_bilibili,
          _launchBilibili,
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: SizedBox(
        height: 160,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: _playlists.length,
          itemBuilder: (context, index) {
            final playlist = _playlists[index];
            return GestureDetector(
              onTap: () => _handlePlaylistTap(playlist),
              child: Container(
                width: 110,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        CachedCoverImage.medium(
                          imageUrl: playlist.coverUrl,
                          size: 110,
                          borderRadius: BorderRadius.circular(12),
                          placeholderColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                        ),
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              playlist.originalData is Map &&
                                      playlist.originalData['isMultiPart'] == true
                                  ? '${playlist.count}P'
                                  : '${playlist.count}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (playlist.originalData is Map &&
                            playlist.originalData['isMultiPart'] == true)
                          Positioned(
                            left: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                S.of(context).common_parts,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      playlist.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(
    String message,
    String buttonText,
    VoidCallback onPressed,
  ) {
    return Container(
      height: 140,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          LiquidGlassActionButton.tonal(
            onPressed: onPressed,
            label: Text(buttonText),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    String message,
    String buttonText,
    VoidCallback onPressed,
  ) {
    return Container(
      height: 140,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          LiquidGlassActionButton.tonal(
            onPressed: onPressed,
            label: Text(buttonText),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedList() {
    if (_playlists.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(child: Text(S.of(context).common_no_data)),
      );
    }

    if (widget.type == PlaylistCategoryType.local) {
      return Column(
        children: [
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: Text(S.of(context).pages_library_category_create_local),
            onTap: _handleCreateLocalPlaylist,
          ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _playlists.length,
            buildDefaultDragHandles: false,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (oldIndex < newIndex) {
                  newIndex -= 1;
                }
                final item = _playlists.removeAt(oldIndex);
                _playlists.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final playlist = _playlists[index];
              return ReorderableDelayedDragStartListener(
                key: ValueKey(playlist.id),
                index: index,
                child: ListTile(
                  leading: CachedCoverImage.small(
                    imageUrl: playlist.coverUrl,
                    size: 48,
                    borderRadius: BorderRadius.circular(8),
                    placeholderColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                  title: Text(playlist.title),
                  subtitle: Text(
                    '${playlist.count}${S.of(context).common_count_of_songs}',
                  ),
                  trailing: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                  onTap: () => _handlePlaylistTap(playlist),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      );
    } else {
      return Column(
        children: [
          const Divider(height: 1),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _playlists.length,
            itemBuilder: (context, index) {
              final playlist = _playlists[index];
              final isMultiPart =
                  playlist.originalData is Map &&
                  playlist.originalData['isMultiPart'] == true;
              return ListTile(
                leading: CachedCoverImage.small(
                  imageUrl: playlist.coverUrl,
                  size: 48,
                  borderRadius: BorderRadius.circular(8),
                  placeholderColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                ),
                title: Text(
                  playlist.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  isMultiPart
                      ? '${S.of(context).common_parts} · ${playlist.count}P'
                      : '${playlist.count}${S.of(context).common_count_of_songs}',
                ),
                onTap: () => _handlePlaylistTap(playlist),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      );
    }
  }
}
