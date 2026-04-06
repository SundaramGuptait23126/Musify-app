import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../models/song_model.dart';
import '../main.dart'; // To access audioHandlerProvider
import 'recent_songs_provider.dart';

final audioPlayerProvider = Provider<ja.AudioPlayer>((ref) {
  return ref.watch(audioHandlerProvider).player;
});

class CurrentQueueNotifier extends Notifier<List<Song>> {
  @override
  List<Song> build() => [];
  void setQueue(List<Song> queue) => state = queue;
}
final currentQueueProvider = NotifierProvider<CurrentQueueNotifier, List<Song>>(CurrentQueueNotifier.new);

class CurrentSongNotifier extends Notifier<Song?> {
  @override
  Song? build() => null;
  void setSong(Song? song) => state = song;
}

final currentSongProvider = NotifierProvider<CurrentSongNotifier, Song?>(CurrentSongNotifier.new);

class IsPlayingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final player = ref.watch(audioPlayerProvider);
    final subscription = player.playingStream.listen((isPlaying) {
      state = isPlaying;
    });

    ref.onDispose(() => subscription.cancel());
    return player.playing;
  }

  void setPlaying(bool isPlaying) => state = isPlaying;
}

final isPlayingProvider = NotifierProvider<IsPlayingNotifier, bool>(IsPlayingNotifier.new);

final processingStateProvider = StreamProvider<ja.ProcessingState>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return player.processingStateStream;
});

final playbackErrorProvider = StateProvider<String?>((ref) => null);

class ShuffleModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void setEnabled(bool enabled) => state = enabled;
}

final shuffleModeProvider = NotifierProvider<ShuffleModeNotifier, bool>(ShuffleModeNotifier.new);

class LoopModeNotifier extends Notifier<ja.LoopMode> {
  @override
  ja.LoopMode build() => ja.LoopMode.off;
  void setMode(ja.LoopMode mode) => state = mode;
}

final loopModeProvider = NotifierProvider<LoopModeNotifier, ja.LoopMode>(LoopModeNotifier.new);

class AudioController {
  final Ref ref;
  AudioController(this.ref);

  ja.AudioPlayer get player => ref.read(audioPlayerProvider);

  Future<void> initPlaylist(List<Song> songs) async {
    ref.read(currentQueueProvider.notifier).setQueue(songs);
    if (songs.isNotEmpty) {
      final song = songs.first;
      ref.read(currentSongProvider.notifier).setSong(song);
      await playSong(song);
    }
  }

  Future<void> playWithQueue(Song song, List<Song> queue) async {
    ref.read(currentQueueProvider.notifier).setQueue(queue);
    await playSong(song);
  }

  Future<void> playSong(Song song) async {
    try {
      ref.read(playbackErrorProvider.notifier).state = null;
      ref.read(currentSongProvider.notifier).setSong(song);
      ref.read(recentSongsProvider.notifier).recordPlay(song);
      
      final handler = ref.read(audioHandlerProvider);
      handler.onSkipNext = () => seekToNext();
      handler.onSkipPrevious = () => seekToPrevious();

      if (song.url.startsWith('assets/')) {
        await player.setAsset(song.url);
      } else {
        await player.setUrl(song.url);
      }

      // Update lock screen metadata
      handler.updateAudioMetadata(
        id: song.id,
        title: song.title,
        artist: song.artist,
        thumbUrl: song.imageUrl,
        duration: player.duration,
      );

      await player.play();
    } on ja.PlayerException catch (e) {
      ref.read(playbackErrorProvider.notifier).state = "Error: ${e.message}";
    } on ja.PlayerInterruptedException catch (e) {
      ref.read(playbackErrorProvider.notifier).state = "Connection interrupted: ${e.message}";
    } catch (e) {
      ref.read(playbackErrorProvider.notifier).state = "An unexpected error occurred: $e";
    }
  }

  Future<void> play() async => await player.play();
  Future<void> pause() async => await player.pause();
  Future<void> stop() async => await player.stop();
  Future<void> seek(Duration position) async => await player.seek(position);
  
  Future<void> seekToNext() async {
    final queue = ref.read(currentQueueProvider);
    final current = ref.read(currentSongProvider);
    if (current == null || queue.isEmpty) return;
    
    final index = queue.indexOf(current);
    if (index != -1 && index < queue.length - 1) {
      await playSong(queue[index + 1]);
    } else if (ref.read(loopModeProvider) == ja.LoopMode.all) {
      await playSong(queue.first);
    }
  }

  Future<void> seekToPrevious() async {
    final queue = ref.read(currentQueueProvider);
    final current = ref.read(currentSongProvider);
    if (current == null || queue.isEmpty) return;

    final index = queue.indexOf(current);
    if (index > 0) {
      await playSong(queue[index - 1]);
    }
  }

  void toggleShuffle() {
    final isEnabled = ref.read(shuffleModeProvider);
    ref.read(shuffleModeProvider.notifier).setEnabled(!isEnabled);
  }

  void toggleLoopMode() {
    final currentMode = ref.read(loopModeProvider);
    ja.LoopMode nextMode;
    if (currentMode == ja.LoopMode.off) {
      nextMode = ja.LoopMode.one;
      player.setLoopMode(ja.LoopMode.one);
    } else if (currentMode == ja.LoopMode.one) {
      nextMode = ja.LoopMode.all;
      player.setLoopMode(ja.LoopMode.all);
    } else {
      nextMode = ja.LoopMode.off;
      player.setLoopMode(ja.LoopMode.off);
    }
    ref.read(loopModeProvider.notifier).setMode(nextMode);
  }

  Future<void> seekToIndex(int index) async {
    final queue = ref.read(currentQueueProvider);
    if (index >= 0 && index < queue.length) {
      await playSong(queue[index]);
    }
  }
}

final audioControllerProvider = Provider((ref) => AudioController(ref));
