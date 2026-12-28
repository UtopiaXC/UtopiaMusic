import 'package:flutter/material.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/song_list/song_list_item.dart';
import 'package:utopia_music/generated/l10n.dart';

class SongList extends StatelessWidget {
  final List<Song> songs;
  final ScrollController? scrollController;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final Widget? emptyWidget;
  final List<PopupMenuEntry<String>>? itemMenuItems;
  final void Function(String, Song)? onItemMenuSelected;
  final VoidCallback? onPlayAction;
  final bool useCardStyle;
  final bool followGlobalStyle;
  final SongListStyle? styleOverride;
  final bool showFooter;
  final ScrollPhysics? physics;
  final VoidCallback? onLoadMore;
  final int? dividerIndex;
  final Widget? dividerWidget;
  final Widget? headerWidget;

  const SongList({
    super.key,
    required this.songs,
    this.scrollController,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.emptyWidget,
    this.itemMenuItems,
    this.onItemMenuSelected,
    this.onPlayAction,
    this.useCardStyle = false,
    this.followGlobalStyle = false,
    this.styleOverride,
    this.showFooter = true,
    this.physics,
    this.onLoadMore,
    this.dividerIndex,
    this.dividerWidget,
    this.headerWidget,
  });

  Widget _buildFooter(BuildContext context) {
    if (!showFooter) {
      return const SizedBox(height: 24);
    }
    if (isLoadingMore) {
      return Container(
        height: 60,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }
    if (hasMore && onLoadMore != null) {
      return Container(
        height: 60,
        alignment: Alignment.center,
        child: TextButton(
          onPressed: onLoadMore,
          child: Text(S.of(context).common_load_more),
        ),
      );
    }
    if (!hasMore) {
      return Container(
        height: 60,
        alignment: Alignment.center,
        child: Text(
          S.of(context).common_at_bottom,
          style: TextStyle(
            color: Theme.of(context).disabledColor,
            fontSize: 12,
          ),
        ),
      );
    }
    return const SizedBox(height: 60);
  }

  Widget _buildItem(Song song, SongListStyle effectiveStyle) {
    return SongListItem(
      song: song,
      contextList: songs,
      menuItems: itemMenuItems,
      onMenuSelected: onItemMenuSelected != null
          ? (value) => onItemMenuSelected!(value, song)
          : null,
      onPlayAction: onPlayAction,
      followGlobalStyle: false,
      styleOverride: effectiveStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double floatingTop = FloatingHeaderInset.of(context);

    if (isLoading && songs.isEmpty) {
      if (headerWidget != null) {
        return Column(
          children: [
            SizedBox(height: floatingTop),
            headerWidget!,
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    if (songs.isEmpty) {
      final empty = emptyWidget ?? Center(child: Text(S.of(context).common_no_data));
      if (headerWidget != null) {
        return Column(
          children: [
            SizedBox(height: floatingTop),
            headerWidget!,
            Expanded(child: empty),
          ],
        );
      }
      return empty;
    }

    final effectiveStyle = SongListItem.resolveStyle(
      context,
      followGlobalStyle: followGlobalStyle,
      styleOverride: styleOverride,
      useCardStyle: useCardStyle,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final footer = _buildFooter(context);

        final bool hasDivider =
            dividerIndex != null &&
            dividerWidget != null &&
            dividerIndex! > 0 &&
            dividerIndex! < songs.length;

        Widget scrollChild;
        if (effectiveStyle == SongListStyle.cardGrid) {
          final int columns = width < 600
              ? 2
              : (width / 230).floor().clamp(2, 6);
          const double horizontalPadding = 12;
          const double crossSpacing = 10;
          final double itemWidth =
              (width - horizontalPadding * 2 - crossSpacing * (columns - 1)) /
              columns;
          final double mainAxisExtent = (itemWidth / (16 / 9)) + 92;
          final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: crossSpacing,
            mainAxisSpacing: 10,
            mainAxisExtent: mainAxisExtent,
          );

          scrollChild = CustomScrollView(
            controller: scrollController,
            physics: physics ?? const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (headerWidget != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: floatingTop),
                    child: headerWidget!,
                  ),
                ),
              if (hasDivider) ...[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    10 + (headerWidget == null ? floatingTop : 0),
                    12,
                    6,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(songs[index], effectiveStyle);
                    }, childCount: dividerIndex!),
                  ),
                ),
                SliverToBoxAdapter(child: dividerWidget!),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(
                        songs[dividerIndex! + index],
                        effectiveStyle,
                      );
                    }, childCount: songs.length - dividerIndex!),
                  ),
                ),
              ] else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    10 + (headerWidget == null ? floatingTop : 0),
                    12,
                    10,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(songs[index], effectiveStyle);
                    }, childCount: songs.length),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 96),
                  child: footer,
                ),
              ),
            ],
          );
        } else if (effectiveStyle == SongListStyle.cardList && width >= 700) {
          const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 420,
            mainAxisExtent: 92,
            crossAxisSpacing: 12,
            mainAxisSpacing: 10,
          );

          scrollChild = CustomScrollView(
            controller: scrollController,
            physics: physics ?? const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (headerWidget != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: floatingTop),
                    child: headerWidget!,
                  ),
                ),
              if (hasDivider) ...[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12 + (headerWidget == null ? floatingTop : 0),
                    20,
                    6,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(songs[index], effectiveStyle);
                    }, childCount: dividerIndex!),
                  ),
                ),
                SliverToBoxAdapter(child: dividerWidget!),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(
                        songs[dividerIndex! + index],
                        effectiveStyle,
                      );
                    }, childCount: songs.length - dividerIndex!),
                  ),
                ),
              ] else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12 + (headerWidget == null ? floatingTop : 0),
                    20,
                    12,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: gridDelegate,
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildItem(songs[index], effectiveStyle);
                    }, childCount: songs.length),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 96),
                  child: footer,
                ),
              ),
            ],
          );
        } else {
          final isCard = effectiveStyle == SongListStyle.cardList;
          final bool hasHeader = headerWidget != null;
          scrollChild = ListView.separated(
            controller: scrollController,
            physics: physics ?? const AlwaysScrollableScrollPhysics(),
            itemCount: songs.length + 1 + (hasDivider ? 1 : 0) + (hasHeader ? 1 : 0),
            padding: EdgeInsets.only(
              bottom: 120,
              top: (isCard ? 4 : 8) + floatingTop,
            ),
            separatorBuilder: (context, index) {
              if (hasHeader && index == 0) return const SizedBox.shrink();
              final adj = hasHeader ? index - 1 : index;
              if (isCard) return const SizedBox.shrink();
              if (hasDivider &&
                  (adj == dividerIndex! || adj == dividerIndex! - 1)) {
                return const SizedBox.shrink();
              }
              return const Divider(height: 1, indent: 72);
            },
            itemBuilder: (context, index) {
              if (hasHeader) {
                if (index == 0) return headerWidget!;
                index -= 1;
              }
              if (hasDivider && index == dividerIndex!) {
                return dividerWidget!;
              }
              final songIndex = (hasDivider && index > dividerIndex!)
                  ? index - 1
                  : index;
              if (songIndex == songs.length) {
                return footer;
              }
              return _buildItem(songs[songIndex], effectiveStyle);
            },
          );
        }

        return Scrollbar(
          controller: scrollController,
          thumbVisibility: false,
          interactive: true,
          thickness: 6,
          radius: const Radius.circular(3),
          child: scrollChild,
        );
      },
    );
  }
}
