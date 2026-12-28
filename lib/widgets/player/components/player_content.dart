import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:utopia_music/models/song.dart';
import 'dart:math';
import 'package:utopia_music/theme/app_theme.dart';

class PlayerContent extends StatelessWidget {
  final Song song;

  const PlayerContent({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    // Log.v(_tag, "build");
    return LayoutBuilder(
      builder: (context, constraints) {
        double imageSize = min(300.0, constraints.maxHeight - 60);

        if (imageSize < 0) imageSize = 0;

        final String optimizedCover = song.coverUrl.isNotEmpty
            ? '${song.coverUrl}@600w_600h.webp'
            : '';

        final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
        final bool isDark = Theme.of(context).brightness == Brightness.dark;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: imageSize,
              height: imageSize,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(isLiquidGlass ? 26 : 20),
                border: isLiquidGlass
                    ? Border.all(
                        color: Colors.white.withValues(
                          alpha: isDark ? 0.24 : 0.65,
                        ),
                        width: 1.2,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isLiquidGlass ? 0.28 : 0.2,
                    ),
                    blurRadius: isLiquidGlass ? 28 : 20,
                    offset: const Offset(0, 12),
                  ),
                ],
                image: song.coverUrl.isNotEmpty
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(optimizedCover),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {},
                      )
                    : null,
              ),
              child: song.coverUrl.isEmpty
                  ? Center(
                      child: Icon(
                        Icons.music_note,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        size: imageSize * 0.5,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}
