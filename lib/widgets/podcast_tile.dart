import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../models/podcast_model.dart';
import '../screens/podcast_detail_screen.dart';
import '../providers/audio_provider.dart';
import '../theme/app_theme.dart';

class PodcastTile extends ConsumerWidget {
  final Podcast podcast;
  const PodcastTile({super.key, required this.podcast});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSongId = ref.watch(currentSongProvider.select((s) => s?.id));
    final isPlaying = currentSongId == podcast.id;

    return _AnimatedScaleButton(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PodcastDetailScreen(podcast: podcast),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: podcast.thumbnailUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: podcast.thumbnailUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _TileShimmerPlaceholder(),
                      errorWidget: (context, url, error) => Container(
                        width: 60,
                        height: 60,
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.podcasts, color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(61)),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.podcasts, color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(61)),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    podcast.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isPlaying ? AppTheme.neonGreen : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isPlaying ? "Now Playing" : "Podcast Host • ${podcast.duration}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isPlaying ? AppTheme.neonGreen.withAlpha(179) : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_arrow_rounded,
                color: isPlaying ? AppTheme.neonGreen : Theme.of(context).colorScheme.onSurface,
                size: 32,
              ),
              onPressed: () {
                if (isPlaying) {
                  ref.read(audioControllerProvider).pause();
                } else {
                  ref.read(audioControllerProvider).playSong(podcast.toSong());
                }
              },
            )
          ],
        ),
      ),
    );
  }
}

class _AnimatedScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _AnimatedScaleButton({required this.child, required this.onTap});

  @override
  State<_AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<_AnimatedScaleButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

class _TileShimmerPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: Container(
        width: 60,
        height: 60,
        color: Theme.of(context).colorScheme.surface,
      ),
    );
  }
}
