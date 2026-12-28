import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:utopia_music/pages/main/library/downloaded_sheet.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_category_widget.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_form_sheet.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/login/login_dialog.dart';
import 'package:utopia_music/connection/user/user.dart';
import 'package:utopia_music/generated/l10n.dart';

class MusicPage extends StatefulWidget {
  const MusicPage({super.key});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage>
    with SingleTickerProviderStateMixin {
  late VoidCallback _authListener;
  final UserApi _userApi = UserApi();
  AuthProvider? _authProvider;
  final ScrollCollapseTracker _collapseTracker = ScrollCollapseTracker(
    collapseDistance: 220.0,
    expandThreshold: 140.0,
    expandDistance: 180.0,
    topResetThreshold: 8.0,
  );
  late final AnimationController _headerCollapseController;
  double? _snapTarget;

  @override
  void initState() {
    super.initState();
    _headerCollapseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 0.0,
    );
    _authListener = () {
      if (!mounted) return;
      final authProvider = _authProvider;
      if (authProvider != null && authProvider.isLoggedIn) {
        Provider.of<LibraryProvider>(context, listen: false).refreshLibrary();
      }
    };

    _authProvider = Provider.of<AuthProvider>(context, listen: false);
    _authProvider?.addListener(_authListener);
  }

  @override
  void dispose() {
    _headerCollapseController.dispose();
    _authProvider?.removeListener(_authListener);
    super.dispose();
  }

  void _animateHeaderTo(double target) {
    if (_snapTarget == target && _headerCollapseController.isAnimating) return;
    if ((_headerCollapseController.value - target).abs() < 0.001) {
      _collapseTracker.setProgress(target);
      _snapTarget = target;
      return;
    }
    _snapTarget = target;
    _collapseTracker.setProgress(target);
    _headerCollapseController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    final action = _collapseTracker.handleNotification(notification);
    switch (action) {
      case ScrollCollapseAction.update:
        _snapTarget = null;
        _headerCollapseController.value = _collapseTracker.progress;
        break;
      case ScrollCollapseAction.snapToCollapsed:
        _animateHeaderTo(1.0);
        break;
      case ScrollCollapseAction.snapToExpanded:
        _animateHeaderTo(0.0);
        break;
      case ScrollCollapseAction.none:
        break;
    }
    return false;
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

  void _handleCreateBilibiliFolder() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      _showLoginDialog();
      return;
    }

    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).pages_library_playlist_create,
      maxWidth: 460,
      maxHeight: 400,
      mobileMinChildSize: 0.55,
      builder: (context) => _BilibiliPlaylistCreateSheet(
        onSubmit: (title, description, isPublic) async {
          final success = await _userApi.createFavFolder(
            title,
            description,
            isPublic,
          );
          if (mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).common_succeed)),
              );
              Provider.of<LibraryProvider>(
                context,
                listen: false,
              ).refreshLibrary();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).common_failed)),
              );
            }
          }
        },
      ),
      mobileScrollableBuilder: (context, sc) => _BilibiliPlaylistCreateSheet(
        scrollController: sc,
        onSubmit: (title, description, isPublic) async {
          final success = await _userApi.createFavFolder(
            title,
            description,
            isPublic,
          );
          if (mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).common_succeed)),
              );
              Provider.of<LibraryProvider>(
                context,
                listen: false,
              ).refreshLibrary();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).common_failed)),
              );
            }
          }
        },
      ),
    );
  }

  void _showDownloads() {
    showAdaptiveSheetOrDialog(
      context: context,
      desktopTitle: S.of(context).pages_library_download_manager,
      maxWidth: 680,
      maxHeight: 680,
      mobileMinChildSize: 0.7,
      builder: (context) => const DownloadedSheet(),
      mobileScrollableBuilder: (context, scrollController) =>
          DownloadedSheet(scrollController: scrollController),
    );
  }

  Future<void> _handleRefresh() async {
    Provider.of<LibraryProvider>(context, listen: false).refreshLibrary();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoginDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        FluentTheme.isFluent(context) && MediaQuery.sizeOf(context).width > 600;

    final double safeTop = MediaQuery.paddingOf(context).top;
    const double headerBarHeight = 52.0;
    final double mobileTopInset = isDesktop ? 0.0 : safeTop + headerBarHeight + 4.0;

    final listContent = Consumer<LibraryProvider>(
      builder: (context, libraryProvider, child) {
        final visibleCategories = libraryProvider.visibleCategories;
        final fullList = libraryProvider.categoryOrder;

        return ReorderableListView.builder(
          padding: EdgeInsets.only(top: 8 + mobileTopInset, bottom: 120),
          itemCount: visibleCategories.length,
          buildDefaultDragHandles: false,
          onReorder: (oldIndex, newIndex) {
            final oldType = visibleCategories[oldIndex];
            final fullOldIndex = fullList.indexOf(oldType);

            int fullNewIndex;

            if (oldIndex < newIndex) {
              final targetType = visibleCategories[newIndex - 1];
              final fullTargetIndex = fullList.indexOf(targetType);
              fullNewIndex = fullTargetIndex + 1;
            } else {
              final targetType = visibleCategories[newIndex];
              fullNewIndex = fullList.indexOf(targetType);
            }

            libraryProvider.updateOrder(fullOldIndex, fullNewIndex);
          },
          itemBuilder: (context, index) {
            final type = visibleCategories[index];
            String title = '';
            switch (type) {
              case PlaylistCategoryType.favorites:
                title = S.of(context).common_favourite_folder;
                break;
              case PlaylistCategoryType.collections:
                title = S.of(context).common_collection;
                break;
              case PlaylistCategoryType.parts:
                title = S.of(context).common_parts;
                break;
              case PlaylistCategoryType.local:
                title = S.of(context).common_local_song_list;
                break;
            }

            return ReorderableDelayedDragStartListener(
              key: ValueKey(type),
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PlaylistCategoryWidget(
                  type: type,
                  title: title,
                  refreshSignal: libraryProvider.refreshSignal,
                  onLoginTap: _showLoginDialog,
                  showDragHandle: isDesktop,
                  dragIndex: index,
                ),
              ),
            );
          },
        );
      },
    );

    if (isDesktop) {
      final fluent = FluentTheme.of(context);
      return Scaffold(
        backgroundColor: fluent.micaBackground,
        body: Column(
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: fluent.layerSurface,
                border: Border(
                  bottom: BorderSide(color: fluent.borderSubtle, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    S.of(context).pages_tag_library,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: fluent.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  FluentButton(
                    onPressed: _handleCreateLocalPlaylist,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_circle_outline, size: 15),
                        const SizedBox(width: 6),
                        Text(S.of(context).pages_libiray_create_local_song_list),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FluentButton(
                    onPressed: _handleCreateBilibiliFolder,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.folder_special_outlined, size: 15),
                        const SizedBox(width: 6),
                        Text(
                          S
                              .of(context)
                              .common_save_in_bilibili_favourite_folder,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: listContent),
          ],
        ),
      );
    }

    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
    final colorScheme = Theme.of(context).colorScheme;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    const double orbSize = 40.0;
    const double sidePad = 14.0;
    const double orbGap = 8.0;
    final double collapsedRightClusterWidth = orbSize * 2 + orbGap;

    Widget buildActionOrb({required Widget child}) {
      if (isLiquidGlass) {
        return SizedBox(width: orbSize, height: orbSize, child: child);
      }
      return Material(
        color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.75),
        elevation: 0.0,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: orbSize, height: orbSize, child: child),
      );
    }

    final Widget downloadButton = buildActionOrb(
      child: LiquidGlassIconButton(
        size: orbSize,
        icon: const Icon(Icons.download_rounded, size: 21),
        onPressed: _showDownloads,
      ),
    );

    final Widget moreButton = buildActionOrb(
      child: LiquidGlassPopupMenuButton<String>(
        icon: const Icon(Icons.more_vert_rounded, size: 21),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: orbSize,
          height: orbSize,
        ),
        onSelected: (value) {
          if (value == 'create_local') {
            _handleCreateLocalPlaylist();
          } else if (value == 'create_bilibili') {
            _handleCreateBilibiliFolder();
          }
        },
        itemBuilder: (BuildContext context) {
          return [
            PopupMenuItem<String>(
              value: 'create_bilibili',
              child: Row(
                children: [
                  const Icon(Icons.folder_special_outlined, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    S.of(context).common_save_in_bilibili_favourite_folder,
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'create_local',
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, size: 20),
                  const SizedBox(width: 12),
                  Text(S.of(context).pages_libiray_create_local_song_list),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return Scaffold(
      backgroundColor: isLiquidGlass ? Colors.transparent : null,
      body: Stack(
        children: [
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: LiquidGlassScrollWrapper(
                child: RefreshIndicator(
                  edgeOffset: mobileTopInset,
                  onRefresh: _handleRefresh,
                  child: listContent,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: safeTop + headerBarHeight,
            child: AnimatedBuilder(
              animation: _headerCollapseController,
              builder: (context, _) {
                final double t = _headerCollapseController.value;
                final double titleOpacity = (1.0 - t * 1.45).clamp(0.0, 1.0);
                final double barWidth = ui.lerpDouble(
                  screenWidth,
                  collapsedRightClusterWidth + sidePad * 2,
                  t,
                )!;

                final Widget headerRow = Stack(
                  children: [
                    // Solid opaque bar surface matching bottom NavigationBar when expanded;
                    // shrinks/fades to transparent leaving just the two floating orbs when collapsed.
                    if (!isLiquidGlass && titleOpacity > 0.01)
                      Positioned(
                        right: 0,
                        top: 0,
                        width: barWidth,
                        height: safeTop + headerBarHeight,
                        child: Opacity(
                          opacity: titleOpacity,
                          child: IgnorePointer(
                            child: ColoredBox(
                              color:
                                  Theme.of(
                                    context,
                                  ).navigationBarTheme.backgroundColor ??
                                  colorScheme.surfaceContainer,
                            ),
                          ),
                        ),
                      ),
                    if (titleOpacity > 0.01)
                      Positioned(
                        left: ui.lerpDouble(0.0, 56.0, t)!,
                        right: ui.lerpDouble(0.0, 56.0, t)!,
                        top: safeTop + 6,
                        height: orbSize,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: titleOpacity,
                            child: Center(
                              child: Text(
                                S.of(context).pages_tag_library,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: sidePad,
                      top: safeTop + 6,
                      height: orbSize,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          downloadButton,
                          const SizedBox(width: orbGap),
                          moreButton,
                        ],
                      ),
                    ),
                  ],
                );

                return isLiquidGlass
                    ? lge.LiquidGlassBatch(child: headerRow)
                    : headerRow;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BilibiliPlaylistCreateSheet extends StatefulWidget {
  final Function(String title, String description, bool isPublic) onSubmit;
  final ScrollController? scrollController;

  const _BilibiliPlaylistCreateSheet({
    required this.onSubmit,
    this.scrollController,
  });

  @override
  State<_BilibiliPlaylistCreateSheet> createState() =>
      _BilibiliPlaylistCreateSheetState();
}

class _BilibiliPlaylistCreateSheetState
    extends State<_BilibiliPlaylistCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  bool _isPublic = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await widget.onSubmit(
      _titleController.text,
      _descController.text,
      _isPublic,
    );
    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).pages_libiray_create_online_bilibili_folder,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: S.of(context).common_new_title,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return S.of(context).common_new_title_input;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    decoration: InputDecoration(
                      labelText: S.of(context).common_intro,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  LiquidGlassSwitchListTile(
                    title: Text(S.of(context).common_public),
                    value: _isPublic,
                    onChanged: (value) {
                      setState(() {
                        _isPublic = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: LiquidGlassActionButton.primary(
                      onPressed: _handleSubmit,
                      label: Text(S.of(context).common_create),
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
