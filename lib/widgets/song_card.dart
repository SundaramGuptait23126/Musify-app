import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';

class SongCard extends ConsumerWidget {
  final Song song;
  final VoidCallback? onTap;

  const SongCard({
    super.key,
    required this.song,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = currentSong?.id == song.id;
    final playState = ref.watch(isPlayingProvider);
    final processingState = ref.watch(processingStateProvider).value ?? ja.ProcessingState.idle;
    final isBuffering = isPlaying && (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering);
    final isFavorite = ref.watch(favoritesProvider).value?.any((s) => s.id == song.id) ?? false;

    return _AnimatedScaleButton(
      onTap: onTap ?? () {},
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Hero(
                tag: 'song_image_${song.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: song.imageUrl.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: song.imageUrl,
                                fit: BoxFit.cover,
                                memCacheWidth: 320,
                              )
                            : Image.asset(
                                song.imageUrl,
                                fit: BoxFit.cover,
                              ),
                      ),
                      if (isPlaying)
                        Container(
                          color: Colors.black.withAlpha(102),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.neonGreen.withAlpha(51),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.neonGreen.withAlpha(128),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: isBuffering
                                  ? const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.neonGreen),
                                    )
                                  : Icon(
                                      playState ? LucideIcons.pause : LucideIcons.play,
                                      color: AppTheme.neonGreen,
                                      size: 32,
                                    ),
                            ),
                          ),
                        ),
                      // Favorite Toggle
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () {
                            ref.read(favoritesProvider.notifier).toggleFavorite(song);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface.withAlpha(153),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: isFavorite ? Colors.redAccent : Theme.of(context).colorScheme.onSurface,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // More Options Toggle
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => _showPlaylistMenu(context, ref),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface.withAlpha(150),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(LucideIcons.moreVertical, size: 16, color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              song.displayTitle,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              song.artist,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showPlaylistMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(LucideIcons.listMusic),
            title: const Text('Add to Playlist'),
            onTap: () {
              Navigator.pop(context);
              // Implementation for adding to playlist
            },
          ),
          ListTile(
            leading: const Icon(LucideIcons.share2),
            title: const Text('Share Song'),
            onTap: () {
              Navigator.pop(context);
              // Implementation for sharing
            },
          ),
          const SizedBox(height: 20),
        ],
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
