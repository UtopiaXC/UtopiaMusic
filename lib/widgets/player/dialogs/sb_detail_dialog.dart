import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/sponsor_block/segment_model.dart';
import 'package:utopia_music/models/sponsor_block/segment_type.dart';
import 'package:utopia_music/models/sponsor_block/skip_type.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';

class SBDetailDialog extends StatelessWidget {
  final Function(Duration) onSeek;

  const SBDetailDialog({
    super.key,
    required this.onSeek,
  });

  String _formatMs(int ms) {
    final dur = Duration(milliseconds: ms);
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = dur.inHours;
    final minutes = twoDigits(dur.inMinutes.remainder(60));
    final seconds = twoDigits(dur.inSeconds.remainder(60));
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  void _showVoteDialog(BuildContext context, SponsorBlockProvider provider, SegmentModel segment) {
    final s = S.of(context);
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(s.sb_vote_title(segment.segmentType.shortTitle)),
        children: [
          SimpleDialogOption(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await provider.voteOnSegment(segment, 1);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? s.sb_vote_success : s.sb_vote_failed)),
                );
              }
            },
            child: Row(
              children: [
                const Icon(Icons.thumb_up_outlined, size: 20),
                const SizedBox(width: 12),
                Text(s.sb_upvote),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await provider.voteOnSegment(segment, 0);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? s.sb_vote_success : s.sb_vote_failed)),
                );
              }
            },
            child: Row(
              children: [
                const Icon(Icons.thumb_down_outlined, size: 20),
                const SizedBox(width: 12),
                Text(s.sb_downvote),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showCategoryDialog(context, provider, segment);
            },
            child: Row(
              children: [
                const Icon(Icons.category_outlined, size: 20),
                const SizedBox(width: 12),
                Text(s.sb_change_category),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCategoryDialog(
    BuildContext context,
    SponsorBlockProvider provider,
    SegmentModel segment,
  ) {
    final s = S.of(context);
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(s.sb_select_new_category),
        children: SegmentType.values.map((cat) {
          final color = provider.getColor(cat);
          return SimpleDialogOption(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await provider.changeCategory(segment, cat);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? s.sb_category_updated : s.sb_category_update_failed,
                    ),
                  ),
                );
              }
            },
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Text(cat.title),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SponsorBlockProvider>(context);
    final segments = provider.currentSegments;
    final theme = Theme.of(context);
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);

    final s = S.of(context);
    final listContent = segments.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Center(child: Text(s.sb_no_segments)),
          )
        : ListView.separated(
            shrinkWrap: !isDesktop,
            itemCount: segments.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (ctx, index) {
              final seg = segments[index];
              final color = provider.getColor(seg.segmentType);
              final isShowOnly = seg.skipType == SkipType.showOnly;

              return ListTile(
                contentPadding: isDesktop
                    ? const EdgeInsets.symmetric(horizontal: 16, vertical: 4)
                    : EdgeInsets.zero,
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                title: Text(
                  seg.segmentType.title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  '${_formatMs(seg.segment.$1)} - ${_formatMs(seg.segment.$2)} · ${seg.skipType.label}',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.outline,
                  ),
                ),
                trailing: IconButton(
                  tooltip: isShowOnly ? s.sb_jump_to_segment : s.sb_skip_segment,
                  icon: Icon(
                    isShowOnly ? Icons.my_location : Icons.skip_next,
                    size: 20,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    final targetMs = isShowOnly
                        ? seg.segment.$1
                        : seg.segment.$2;
                    onSeek(Duration(milliseconds: targetMs));
                  },
                ),
                onTap: () => _showVoteDialog(context, provider, seg),
              );
            },
          );

    if (isDesktop) {
      return Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: 380,
          child: listContent,
        ),
      );
    }

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.shield_outlined),
          const SizedBox(width: 8),
          Text(s.sb_segment_info),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: listContent,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.common_close),
        ),
      ],
    );
  }
}
