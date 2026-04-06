import 'song_model.dart';

class Playlist {
  final String id;
  final String userId;
  final String name;
  final DateTime createdAt;
  final String coverUrl;
  final List<Song> songs;

  Playlist({
    required this.id,
    required this.userId,
    required this.name,
    required this.createdAt,
    this.coverUrl = '',
    this.songs = const [],
  });

  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map['id'],
      userId: map['user_id'],
      name: map['name'],
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : DateTime.now(),
      coverUrl: map['cover_url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
    };
  }
}

class PlaylistSong {
  final String id;
  final String playlistId;
  final String songId;
  final DateTime addedAt;

  PlaylistSong({
    required this.id,
    required this.playlistId,
    required this.songId,
    required this.addedAt,
  });

  factory PlaylistSong.fromMap(Map<String, dynamic> map) {
    return PlaylistSong(
      id: map['id'],
      playlistId: map['playlist_id'],
      songId: map['song_id'],
      addedAt: map['added_at'] != null 
          ? DateTime.parse(map['added_at']) 
          : DateTime.now(),
    );
  }
}
