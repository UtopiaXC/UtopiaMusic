import 'package:flutter/material.dart';
import 'package:utopia_music/connection/user/user.dart';
import 'package:utopia_music/connection/video/video_detail.dart';
import 'package:utopia_music/generated/l10n.dart';

class FavoriteSheet extends StatefulWidget {
  final int aid;
  final int mid;
  final ScrollController? scrollController;

  const FavoriteSheet({
    super.key,
    required this.aid,
    required this.mid,
    this.scrollController,
  });

  @override
  State<FavoriteSheet> createState() => _FavoriteSheetState();
}

class _FavoriteSheetState extends State<FavoriteSheet> {
  final UserApi _userApi = UserApi();
  final VideoDetailApi _videoDetailApi = VideoDetailApi();

  List<Map<String, dynamic>> _folders = [];
  final Set<int> _selectedFolderIds = {};
  final Set<int> _initialSelectedFolderIds = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    setState(() => _isLoading = true);
    try {
      final list = await _userApi.getUserCreatedFavFoldersAll(
        widget.mid,
        widget.aid,
      );

      if (mounted) {
        setState(() {
          _folders = list;
          for (var folder in list) {
            if (folder['fav_state'] == 1) {
              _selectedFolderIds.add(folder['id']);
              _initialSelectedFolderIds.add(folder['id']);
            }
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).common_network_error)),
        );
      }
    }
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);

    final addIds = _selectedFolderIds
        .difference(_initialSelectedFolderIds)
        .toList();
    final delIds = _initialSelectedFolderIds
        .difference(_selectedFolderIds)
        .toList();

    if (addIds.isEmpty && delIds.isEmpty) {
      Navigator.pop(context, _selectedFolderIds.isNotEmpty);
      return;
    }

    try {
      final success = await _videoDetailApi.actionFavList(
        widget.aid,
        addMediaIds: addIds,
        delMediaIds: delIds,
      );

      if (mounted) {
        setState(() => _isSaving = false);
        if (success) {
          Navigator.pop(context, _selectedFolderIds.isNotEmpty);
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(S.of(context).common_failed)));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).common_network_error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasScrollController = widget.scrollController != null;

    final listContent = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            controller: widget.scrollController,
            shrinkWrap: !hasScrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _folders.length,
            itemBuilder: (context, index) {
              final folder = _folders[index];
              final int id = folder['id'];
              final String title = folder['title'];
              final int count = folder['media_count'];
              final bool isSelected = _selectedFolderIds.contains(id);

              return CheckboxListTile(
                value: isSelected,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedFolderIds.add(id);
                    } else {
                      _selectedFolderIds.remove(id);
                    }
                  });
                },
                title: Text(title),
                subtitle: Text(
                  '$count${S.of(context).common_count_of_songs}',
                ),
                secondary: const Icon(Icons.folder_outlined),
              );
            },
          );

    return Column(
      mainAxisSize: hasScrollController ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.of(context).common_favourite,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(S.of(context).common_done),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        if (hasScrollController)
          Expanded(child: listContent)
        else
          Flexible(child: listContent),
      ],
    );
  }
}
