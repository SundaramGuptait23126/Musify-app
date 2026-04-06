class Song {
  final String id;
  final String title;
  final String artist;
  final String url;
  final String imageUrl;

  String get displayTitle => title.replaceAll('.mp3', '').replaceAll(RegExp(r'(_|-)'), ' ');

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    required this.imageUrl,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Unknown Title',
      artist: map['artist'] ?? 'Unknown Artist',
      imageUrl: map['album_art_url'] ?? '',
      url: map['audio_url'] ?? '',
    );
  }
}
