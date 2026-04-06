import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../providers/playlist_provider.dart';
import '../providers/podcast_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/song_card.dart';
import '../widgets/podcast_card.dart';
import '../providers/audio_provider.dart';
import '../providers/connectivity_provider.dart';
import '../widgets/musify_error_view.dart';
import 'root_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTab = 0; // 0 for Music, 1 for Podcasts

  @override
  Widget build(BuildContext context) {
    final isConnected = ref.watch(isConnectedProvider);

    ref.listen<String?>(playbackErrorProvider, (previous, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // ignore: unused_result
            await ref.refresh(songsProvider.future);
            // ignore: unused_result
            await ref.refresh(podcastsProvider.future);
          },
          color: AppTheme.neonGreen,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Header
                      RepaintBoundary(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Musify',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                if (!isConnected)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent.withAlpha(26),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.redAccent.withAlpha(128)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(LucideIcons.wifiOff, size: 12, color: Colors.redAccent),
                                        SizedBox(width: 4),
                                        Text(
                                          'Offline',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const _HomeHeaderActions(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Music/Podcasts Tabs
                      RepaintBoundary(
                        child: _HomeTabs(
                          selectedTab: _selectedTab,
                          onTabChanged: (index) {
                            setState(() {
                              _selectedTab = index;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // Dynamic Heading
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    _selectedTab == 0 ? 'Your Music' : 'Explore Podcasts',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),

              // Content Grid (Music or Podcasts)
              if (_selectedTab == 0)
                const _HomeMusicGrid()
              else
                const _HomePodcastGrid(),

              const SliverToBoxAdapter(child: SizedBox(height: 100)), // Space for MiniPlayer
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeaderActions extends ConsumerWidget {
  const _HomeHeaderActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        IconButton(
          icon: Icon(LucideIcons.settings, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () {},
        ),
        GestureDetector(
          onTap: () {
            ref.read(currentTabProvider.notifier).setTab(4);
          },
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: const Icon(LucideIcons.user, size: 20, color: AppTheme.neonGreen),
          ),
        ),
      ],
    );
  }
}

class _HomeTabs extends StatelessWidget {
  final int selectedTab;
  final Function(int) onTabChanged;

  const _HomeTabs({required this.selectedTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildPillTab(context, 'Music', 0),
        const SizedBox(width: 12),
        _buildPillTab(context, 'Podcasts', 1),
      ],
    );
  }

  Widget _buildPillTab(BuildContext context, String title, int index) {
    bool isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => onTabChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.neonGreen : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.neonGreen.withAlpha(77),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected 
                ? Theme.of(context).colorScheme.onPrimary 
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _HomeMusicGrid extends ConsumerWidget {
  const _HomeMusicGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(songsProvider);

    return songsAsync.when(
      loading: () => const _SliverShimmerGrid(itemCount: 6),
      error: (err, stack) => SliverToBoxAdapter(
        child: MusifyErrorView(
          error: err,
          onRetry: () => ref.refresh(songsProvider),
        ),
      ),
      data: (songs) {
        if (songs.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Text(
                'No songs found',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: AnimationLimiter(
            child: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    duration: const Duration(milliseconds: 500),
                    columnCount: 2,
                    child: ScaleAnimation(
                      scale: 0.9,
                      child: FadeInAnimation(
                        child: SongCard(
                          song: songs[index],
                          onTap: () {
                            ref.read(audioControllerProvider).playWithQueue(songs[index], songs);
                          },
                        ),
                      ),
                    ),
                  );
                },
                childCount: songs.length,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomePodcastGrid extends ConsumerWidget {
  const _HomePodcastGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podcastsAsync = ref.watch(podcastsProvider);

    return podcastsAsync.when(
      loading: () => const _SliverShimmerGrid(itemCount: 4),
      error: (err, stack) => SliverToBoxAdapter(
        child: MusifyErrorView(
          error: err,
          onRetry: () => ref.refresh(podcastsProvider),
        ),
      ),
      data: (podcasts) {
        if (podcasts.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Text(
                'No podcasts found',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: AnimationLimiter(
            child: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    duration: const Duration(milliseconds: 500),
                    columnCount: 2,
                    child: ScaleAnimation(
                      scale: 0.9,
                      child: FadeInAnimation(
                        child: PodcastCard(podcast: podcasts[index]),
                      ),
                    ),
                  );
                },
                childCount: podcasts.length,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SliverShimmerGrid extends StatelessWidget {
  final int itemCount;
  const _SliverShimmerGrid({required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.surface.withAlpha(50),
            highlightColor: Theme.of(context).colorScheme.surface.withAlpha(100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(height: 16, width: 120, color: Theme.of(context).colorScheme.surface),
                const SizedBox(height: 4),
                Container(height: 14, width: 80, color: Theme.of(context).colorScheme.surface),
              ],
            ),
          ),
          childCount: itemCount,
        ),
      ),
    );
  }
}
