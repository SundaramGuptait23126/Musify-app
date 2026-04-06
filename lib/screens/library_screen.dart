import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../theme/app_theme.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/recent_songs_provider.dart';
import 'playlist_detail_screen.dart';
import '../widgets/musify_error_view.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);
    final favoritesAsync = ref.watch(favoritesProvider);
    final recentSongsAsync = ref.watch(recentSongsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          title: Text(
            'Your Library',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
          ),
          actions: [
            IconButton(
              icon: Icon(LucideIcons.plus, color: Theme.of(context).colorScheme.onSurface),
              onPressed: () {},
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppTheme.neonGreen,
            indicatorWeight: 3,
            labelColor: AppTheme.neonGreen,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            tabs: const [
              Tab(text: 'Playlists'),
              Tab(text: 'Favorites'),
              Tab(text: 'Recent'),
            ],
          ),
        ),
        body: TabBarView(
          physics: const BouncingScrollPhysics(),
          children: [
            // Playlists
            playlistsAsync.when(
              data: (data) => data.isEmpty
                  ? _EmptyState(icon: LucideIcons.listMusic, message: 'No playlists created')
                  : AnimationLimiter(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 500),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: _LibraryListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.neonGreen.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(LucideIcons.listMusic, color: AppTheme.neonGreen),
                                  ),
                                  title: item.name,
                                  subtitle: '${item.songs.length} songs',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => PlaylistDetailScreen(playlist: item),
                                        transitionDuration: const Duration(milliseconds: 300),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              loading: () => _LibraryShimmer(),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(playlistsProvider),
              ),
            ),

            // Favorites
            favoritesAsync.when(
              data: (favorites) => favorites.isEmpty
                  ? _EmptyState(icon: LucideIcons.heart, message: 'No favorites yet')
                  : AnimationLimiter(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          final item = favorites[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 500),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: _LibraryListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: item.imageUrl,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(color: Theme.of(context).colorScheme.surface),
                                      errorWidget: (context, url, error) => Container(
                                        color: Theme.of(context).colorScheme.surface,
                                        child: Icon(LucideIcons.music, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      ),
                                    ),
                                  ),
                                  title: item.displayTitle,
                                  subtitle: item.artist,
                                  onTap: () {
                                    ref.read(audioControllerProvider).playWithQueue(item, favorites);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              loading: () => _LibraryShimmer(),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(favoritesProvider),
              ),
            ),

            // Recent
            recentSongsAsync.when(
              data: (songs) => songs.isEmpty
                  ? _EmptyState(icon: LucideIcons.history, message: 'No history yet')
                  : AnimationLimiter(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: songs.length,
                        itemBuilder: (context, index) {
                          final item = songs[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 500),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: _LibraryListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: item.imageUrl,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(color: Theme.of(context).colorScheme.surface),
                                      errorWidget: (context, url, error) => Container(
                                        color: Theme.of(context).colorScheme.surface,
                                        child: Icon(LucideIcons.music, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      ),
                                    ),
                                  ),
                                  title: item.displayTitle,
                                  subtitle: item.artist,
                                  trailing: const Icon(LucideIcons.playCircle, color: AppTheme.neonGreen, size: 28),
                                  onTap: () {
                                    ref.read(audioControllerProvider).playWithQueue(item, songs);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              loading: () => _LibraryShimmer(),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(recentSongsProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryListTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _LibraryListTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(50)),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 16)),
        ],
      ),
    );
  }
}

class _LibraryShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 20),
        itemCount: 8,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(width: 56, height: 56, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 150, height: 16, color: Theme.of(context).colorScheme.surface),
                    const SizedBox(height: 8),
                    Container(width: 100, height: 14, color: Theme.of(context).colorScheme.surface),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
