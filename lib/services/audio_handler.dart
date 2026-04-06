import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class MusifyAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player;
  AudioPlayer get player => _player;
  
  // Callbacks for skip actions
  void Function()? onSkipNext;
  void Function()? onSkipPrevious;

  MusifyAudioHandler(this._player) {
    // Broadcast playback state changes from just_audio to audio_service
    _player.playbackEventStream.map(_transformEvent).listen((state) {
      playbackState.add(state);
    });
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> skipToNext() async {
    if (onSkipNext != null) onSkipNext!();
  }

  @override
  Future<void> skipToPrevious() async {
    if (onSkipPrevious != null) onSkipPrevious!();
  }

  /// Updates the media item shown in the notification and lock screen
  void updateAudioMetadata({
    required String id,
    required String title,
    required String artist,
    String? thumbUrl,
    Duration? duration,
  }) {
    mediaItem.add(MediaItem(
      id: id,
      album: "Musify",
      title: title,
      artist: artist,
      artUri: thumbUrl != null ? Uri.parse(thumbUrl) : null,
      duration: duration,
    ));
  }

  /// Transforms just_audio events to audio_service states
  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState] ??
          AudioProcessingState.idle,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}
