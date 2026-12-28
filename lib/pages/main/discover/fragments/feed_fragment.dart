import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/video/discover.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/song_list/song_list.dart';
import 'package:utopia_music/widgets/login/login_dialog.dart';
import 'package:utopia_music/generated/l10n.dart';

class FeedFragment extends StatefulWidget {
  final ScrollController scrollController;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final Widget? headerWidget;

  const FeedFragment({
    super.key,
    required this.scrollController,
    required this.refreshIndicatorKey,
    this.headerWidget,
  });

  @override
  State<FeedFragment> createState() => _FeedFragmentState();
}

class _FeedFragmentState extends State<FeedFragment>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  final List<Song> _songs = [];
  bool _isLoading = false;
  String _offset = '';
  bool _hasMore = true;

  int _emptyFetchCount = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients) return;
    final position = widget.scrollController.position;
    if (position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _loadData();
    }
  }

  Future<void> _loadData({bool refresh = false}) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      if (refresh) {
        setState(() {
          _songs.clear();
          _offset = '';
          _hasMore = true;
          _isLoading = false;
        });
      }
      return;
    }

    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      if (refresh) {
        _songs.clear();
        _offset = '';
        _hasMore = true;
      }
    });

    _emptyFetchCount = 0;
    await _fetchFeedRecursively();

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchFeedRecursively({int depth = 0}) async {
    if (!mounted) return;
    final result = await _videoApi.getFeed(context, _offset);
    if (!mounted) return;

    if (result['code'] == -101) {
      setState(() {
        _hasMore = false;
      });
      return;
    }

    if (result['code'] == 0) {
      final newSongs = result['songs'] as List<Song>;
      final newOffset = result['offset'];
      final hasMoreData = result['has_more'];

      if (newOffset == _offset && newSongs.isEmpty) {
        setState(() {
          _hasMore = false;
        });
        return;
      }

      _offset = newOffset;
      _hasMore = hasMoreData;

      setState(() {
        _songs.addAll(newSongs);
      });

      if (newSongs.isEmpty) {
        _emptyFetchCount++;
      } else {
        _emptyFetchCount = 0;
      }

      // Cap recursive fill to avoid excessive burst requests on sparse feeds
      if (newSongs.length < 10 &&
          _hasMore &&
          depth < 2 &&
          _emptyFetchCount < 2) {
        await _fetchFeedRecursively(depth: depth + 1);
      } else if (newSongs.isEmpty && !_hasMore) {
        setState(() {
          _hasMore = false;
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    await _loadData(refresh: true);
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoginDialog(),
    ).then((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isLoggedIn) {
        _handleRefresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isLoggedIn) {
          final double floatingTop = FloatingHeaderInset.of(context);
          final prompt = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.no_accounts, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(S.of(context).pages_discover_feed_not_logged_in),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: _showLoginDialog,
                  child: Text(S.of(context).pages_library_category_login),
                ),
              ],
            ),
          );
          if (widget.headerWidget == null) return prompt;
          return Column(
            children: [
              SizedBox(height: floatingTop),
              widget.headerWidget!,
              Expanded(child: prompt),
            ],
          );
        }

        final double floatingTop = FloatingHeaderInset.of(context);
        return RefreshIndicator(
          key: widget.refreshIndicatorKey,
          edgeOffset: floatingTop,
          onRefresh: _handleRefresh,
          child: SongList(
            songs: _songs,
            scrollController: widget.scrollController,
            isLoading: _isLoading && _songs.isEmpty,
            isLoadingMore: _isLoading && _songs.isNotEmpty,
            hasMore: _hasMore,
            followGlobalStyle: true,
            useCardStyle: true,
            headerWidget: widget.headerWidget,
          ),
        );
      },
    );
  }
}
