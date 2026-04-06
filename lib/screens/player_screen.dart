import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../providers/audio_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../providers/favorites_provider.dart';
import '../widgets/glass_container.dart';
import '../models/song_model.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    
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

    if (currentSong == null) {
      return const Scaffold(body: Center(child: Text("No song playing")));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronDown, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('NOW PLAYING', style: TextStyle(letterSpacing: 2, fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        centerTitle: true,
        actions: [
          const _PlayerFavoriteButton(),
          IconButton(icon: const Icon(LucideIcons.moreVertical), onPressed: () {}),
        ],
      ),
      body: Stack(
        children: [
          // Background ambient blur layer - Isolated with RepaintBoundary
          RepaintBoundary(
            child: _PlayerBackgroundBlur(song: currentSong),
          ),
          Positioned(
            top: 200,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.neonGreen.withAlpha(128),
                    AppTheme.neonGreen.withAlpha(0),
                  ],
                  stops: const [0.2, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Album Art Glass Card
                  Hero(
                    tag: 'song_image_${currentSong.id}',
                    child: RepaintBoundary(
                      child: GlassContainer(
                        padding: const EdgeInsets.all(12),
                        width: 300,
                        height: 300,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: currentSong.imageUrl.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: currentSong.imageUrl,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 600,
                                )
                              : Image.asset(
                                  currentSong.imageUrl,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  // Song Info
                  Text(
                    currentSong.displayTitle,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSong.artist,
                    style: const TextStyle(fontSize: 18, color: AppTheme.neonGreen),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 40),
                  // Progress Bar - Isolated
                  const _PlayerProgressBar(),
                  const SizedBox(height: 40),
                  // Controls - Isolated
                  const _PlayerPlaybackControls(),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerBackgroundBlur extends StatelessWidget {
  final Song song;
  const _PlayerBackgroundBlur({required this.song});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: song.imageUrl.startsWith('http')
              ? CachedNetworkImageProvider(song.imageUrl) as ImageProvider
              : AssetImage(song.imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withAlpha(128),
          ),
        ),
      ),
    );
  }
}

class _PlayerFavoriteButton extends ConsumerWidget {
  const _PlayerFavoriteButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSongId = ref.watch(currentSongProvider.select((s) => s?.id));
    final isFavorite = ref.watch(favoritesProvider.select(
      (favs) => favs.value?.any((s) => s.id == currentSongId) ?? false,
    ));
    final user = ref.watch(authStateProvider).value;

    if (user == null || currentSongId == null) return const SizedBox.shrink();

    return IconButton(
      icon: Icon(isFavorite? Icons.favorite : Icons.favorite_border),
      onPressed: () {
        final currentSong = ref.read(currentSongProvider);
        if (currentSong != null) {
          ref.read(favoritesProvider.notifier).toggleFavorite(currentSong);
        }
      },
      color: isFavorite ? Colors.redAccent : Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}

class _PlayerProgressBar extends ConsumerWidget {
  const _PlayerProgressBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioController = ref.watch(audioControllerProvider);
    final player = audioController.player;

    return RepaintBoundary(
      child: StreamBuilder<Duration>(
        stream: player.positionStream,
        builder: (context, snapshot) {
          final position = snapshot.data ?? Duration.zero;
          final total = player.duration ?? Duration.zero;
          return ProgressBar(
            progress: position,
            total: total,
            buffered: player.bufferedPosition,
            progressBarColor: AppTheme.neonGreen,
            baseBarColor: Theme.of(context).colorScheme.onSurface.withAlpha(60),
            thumbColor: Theme.of(context).colorScheme.onSurface,
            timeLabelTextStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            onSeek: (duration) {
              audioController.seek(duration);
            },
          );
        },
      ),
    );
  }
}

class _PlayerPlaybackControls extends ConsumerWidget {
  const _PlayerPlaybackControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(isPlayingProvider);
    final shuffleMode = ref.watch(shuffleModeProvider);
    final loopMode = ref.watch(loopModeProvider);
    final processingState = ref.watch(processingStateProvider).value ?? ja.ProcessingState.idle;
    final audioController = ref.watch(audioControllerProvider);

    return RepaintBoundary(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(
              LucideIcons.shuffle,
              size: 24,
              color: shuffleMode ? AppTheme.neonGreen : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onPressed: audioController.toggleShuffle,
          ),
          IconButton(
            icon: const Icon(LucideIcons.skipBack, size: 36),
            onPressed: audioController.seekToPrevious,
          ),
          if (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering)
            const SizedBox(
              width: 76,
              height: 76,
              child: CircularProgressIndicator(strokeWidth: 4, color: AppTheme.neonGreen),
            )
          else
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.neonGreen,
                boxShadow: [
                  BoxShadow(color: AppTheme.neonGreen.withAlpha(128), blurRadius: 20, spreadRadius: 5),
                ],
              ),
              child: IconButton(
                padding: const EdgeInsets.all(20),
                onPressed: () {
                  if (isPlaying) {
                    audioController.pause();
                  } else {
                    audioController.play();
                  }
                },
                icon: Icon(
                  isPlaying ? LucideIcons.pause : LucideIcons.play,
                  size: 36,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(LucideIcons.skipForward, size: 36),
            onPressed: audioController.seekToNext,
          ),
          IconButton(
            icon: Icon(
              loopMode == ja.LoopMode.one ? LucideIcons.repeat1 : LucideIcons.repeat,
              size: 24,
              color: loopMode != ja.LoopMode.off ? AppTheme.neonGreen : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onPressed: audioController.toggleLoopMode,
          ),
        ],
      ),
    );
  }
}
