import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/video/discover.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/song_list/song_list.dart';
import 'package:utopia_music/generated/l10n.dart';

const String _tag = "RECOMMEND_FRAGMENT";

class RecommendFragment extends StatefulWidget {
  final Function(Song) onSongSelected;
  final ScrollController scrollController;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final Widget? headerWidget;

  const RecommendFragment({
    super.key,
    required this.onSongSelected,
    required this.scrollController,
    required this.refreshIndicatorKey,
    this.headerWidget,
  });

  @override
  State<RecommendFragment> createState() => _RecommendFragmentState();
}

class _RecommendFragmentState extends State<RecommendFragment>
    with AutomaticKeepAliveClientMixin {
  final VideoApi _videoApi = VideoApi();
  List<Song> _songs = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  int? _lastRefreshAt;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initWithCache();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _saveScrollPosition();
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  Future<void> _initWithCache() async {
    final discoverProvider = Provider.of<DiscoverProvider>(
      context,
      listen: false,
    );
    final cached = await discoverProvider.loadFirstTabCache();
    if (cached.isNotEmpty && mounted) {
      final scrollPos = await discoverProvider.loadScrollPosition();
      setState(() {
        _songs = cached;
        _isLoading = false;
      });
      if (scrollPos > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (widget.scrollController.hasClients && mounted) {
            widget.scrollController.jumpTo(scrollPos);
          }
        });
      }
      // Do not auto-refresh on launch so cached recommendations stay intact.
      return;
    }
    await _loadData();
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients) return;
    final position = widget.scrollController.position;
    if (position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        !_isLoading &&
        !_hasError) {
      _loadMoreData();
    }
  }

  Future<void> _saveScrollPosition() async {
    if (!mounted || !widget.scrollController.hasClients) return;
    final discoverProvider = Provider.of<DiscoverProvider>(
      context,
      listen: false,
    );
    await discoverProvider.saveScrollPosition(widget.scrollController.offset);
  }

  Future<void> _saveToCache() async {
    if (!mounted) return;
    final discoverProvider = Provider.of<DiscoverProvider>(
      context,
      listen: false,
    );
    await discoverProvider.saveFirstTabCache(_songs);
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final songs = await _videoApi.getRecommentVideos(context);
      if (mounted) {
        setState(() {
          _songs = songs;
          _lastRefreshAt = null;
          _isLoading = false;
          if (_songs.isEmpty) {
            _hasError = true;
          }
        });
        if (_songs.isNotEmpty) {
          await _saveToCache();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _loadMoreData() async {
    setState(() {
      _isLoadingMore = true;
    });
    try {
      final newSongs = await _videoApi.getRecommentVideos(context);
      if (mounted) {
        final existingBvids = _songs.map((s) => s.bvid).toSet();
        final uniqueNew = newSongs
            .where((s) => !existingBvids.contains(s.bvid))
            .toList();
        setState(() {
          _songs.addAll(uniqueNew);
          _isLoadingMore = false;
        });
        await _saveToCache();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    try {
      final newSongs = await _videoApi.getRecommentVideos(context);
      if (!mounted) return;
      if (newSongs.isEmpty) {
        if (_songs.isEmpty) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
        return;
      }

      if (_songs.isEmpty) {
        setState(() {
          _songs = newSongs;
          _lastRefreshAt = null;
          _isLoading = false;
          _hasError = false;
        });
      } else {
        final newBvids = newSongs.map((s) => s.bvid).toSet();
        final remainingOld = _songs
            .where((s) => !newBvids.contains(s.bvid))
            .toList();
        final retainedOld = (newSongs.length + remainingOld.length > 200)
            ? remainingOld.take(60).toList()
            : remainingOld;
        setState(() {
          _songs = [...newSongs, ...retainedOld];
          _lastRefreshAt = retainedOld.isNotEmpty ? newSongs.length : null;
          _isLoading = false;
          _hasError = false;
        });
      }
      await _saveToCache();
    } catch (e) {
      Log.w(_tag, "Fail to refresh recommend videos, $e");
      if (mounted && _songs.isEmpty) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _scrollToTopAndRefresh() async {
    if (widget.scrollController.hasClients) {
      await widget.scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
    if (widget.refreshIndicatorKey.currentState != null) {
      await widget.refreshIndicatorKey.currentState!.show();
    } else {
      await _onRefresh();
    }
  }

  Widget _buildLastRefreshDivider(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        elevation: 0,
        color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _scrollToTopAndRefresh,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  S.of(context).discover_refresh_last_read,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_hasError && _songs.isEmpty) {
      final double floatingTop = FloatingHeaderInset.of(context);
      return RefreshIndicator(
        key: widget.refreshIndicatorKey,
        edgeOffset: floatingTop,
        onRefresh: _onRefresh,
        child: ListView(
          controller: widget.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: floatingTop),
          children: [
            if (widget.headerWidget != null) widget.headerWidget!,
            SizedBox(height: MediaQuery.of(context).size.height * 0.24),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.of(context).pages_discover_error_rank_risk),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loadData,
                    child: Text(S.of(context).common_retry),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        _saveScrollPosition();
        return false;
      },
      child: RefreshIndicator(
        key: widget.refreshIndicatorKey,
        onRefresh: _onRefresh,
        child: SongList(
          songs: _songs,
          scrollController: widget.scrollController,
          isLoading: _isLoading,
          isLoadingMore: _isLoadingMore,
          followGlobalStyle: true,
          useCardStyle: true,
          dividerIndex: _lastRefreshAt,
          dividerWidget: _buildLastRefreshDivider(context),
          headerWidget: widget.headerWidget,
          emptyWidget: ListView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 200),
              Center(child: Text(S.of(context).common_no_data)),
            ],
          ),
        ),
      ),
    );
  }
}
