import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/pages/main/library/downloaded_sheet.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_category_widget.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_form_sheet.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';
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

class _MusicPageState extends State<MusicPage> {
  late VoidCallback _authListener;
  final UserApi _userApi = UserApi();
  AuthProvider? _authProvider;

  @override
  void initState() {
    super.initState();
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
    _authProvider?.removeListener(_authListener);
    super.dispose();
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
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);

    final listContent = Consumer<LibraryProvider>(
      builder: (context, libraryProvider, child) {
        final visibleCategories = libraryProvider.visibleCategories;
        final fullList = libraryProvider.categoryOrder;

        return ReorderableListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 120),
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

    return Scaffold(
      backgroundColor: AppTheme.isLiquidGlass(context)
          ? Colors.transparent
          : null,
      appBar: AppBar(
        centerTitle: true,
        title: Text(S.of(context).pages_tag_library),
        actions: [
          LiquidGlassIconButton(
            icon: const Icon(Icons.download),
            onPressed: _showDownloads,
          ),
          const SizedBox(width: 6),
          LiquidGlassPopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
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
          const SizedBox(width: 8),
        ],
      ),
      body: LiquidGlassScrollWrapper(
        child: RefreshIndicator(onRefresh: _handleRefresh, child: listContent),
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
