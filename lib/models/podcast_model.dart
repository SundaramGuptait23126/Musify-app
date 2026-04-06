import 'song_model.dart';

class Podcast {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String audioUrl;
  final String creator;
  final String duration;
  final DateTime createdAt;

  Podcast({
    required this.id,
    required this.title,
    this.description = 'No description available for this episode.',
    required this.thumbnailUrl,
    required this.audioUrl,
    this.creator = 'Podcast Host',
    this.duration = '0:00',
    required this.createdAt,
  });

  factory Podcast.fromMap(Map<String, dynamic> map) {
    return Podcast(
      id: map['id']?.toString() ?? '',
      title: map['title'] ?? 'Untitled Podcast',
      description: map['description'] ?? 'No description available for this episode.',
      thumbnailUrl: map['thumbnail_url'] ?? '',
      audioUrl: map['audio_url'] ?? '',
      creator: map['creator'] ?? 'Podcast Host',
      duration: map['duration'] ?? '0:00',
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : DateTime.now(),
    );
  }

  /// Bridge to the existing Song player
  Song toSong() {
    return Song(
      id: id,
      title: title,
      artist: creator,
      url: audioUrl,
      imageUrl: thumbnailUrl,
    );
  }
}
