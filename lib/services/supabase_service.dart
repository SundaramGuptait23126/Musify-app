import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/song_model.dart';
import '../models/playlist_model.dart';
import '../models/podcast_model.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Fetches a list of files from the 'songs' bucket in Supabase storage and maps them to Song models.
  /// Improved to handle more files and provide cleaner titles/metadata inferences.
  Future<List<Song>> fetchSongs() async {
    try {
      final List<FileObject> files = await _client.storage
          .from('songs')
          .list(searchOptions: const SearchOptions(
            limit: 100,
            sortBy: SortBy(column: 'name', order: 'asc'),
          ));
      
      debugPrint('Storage: Found ${files.length} items in songs bucket');

      // Filter for mp3 files and map to Song objects
      return files
          .where((file) => file.name.toLowerCase().endsWith('.mp3'))
          .map((file) {
        final url = _client.storage
            .from('songs')
            .getPublicUrl(file.name);
            
        // Extract title from filename: "Artist - Title.mp3" or "Title.mp3"
        String nameWithoutExt = file.name.replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '');
        String title = nameWithoutExt;
        String artist = 'Musify Artist';

        if (nameWithoutExt.contains(' - ')) {
          final parts = nameWithoutExt.split(' - ');
          artist = parts[0].replaceAll(RegExp(r'(_|-)'), ' ').trim();
          title = parts[1].replaceAll(RegExp(r'(_|-)'), ' ').trim();
        } else {
          title = nameWithoutExt.replaceAll(RegExp(r'(_|-)'), ' ').trim();
        }
        
        return Song(
          id: file.id ?? file.name,
          title: title,
          artist: artist,
          imageUrl: 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?q=80&w=2670&auto=format&fit=crop', // Default Neon placeholder
          url: url,
        );
      }).toList();
    } catch (e) {
      debugPrint("CRITICAL: Error fetching songs: $e");
      return []; // Return empty list instead of rethrowing for smoother UI
    }
  }

  Stream<UserModel?> userStream(String uid) {
    // Return a stream that handles errors and timeouts gracefully
    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', uid)
        .map((data) {
          if (data.isEmpty) return null;
          return UserModel.fromJson(data.first);
        })
        .handleError((error) {
          debugPrint("Supabase Stream Error: $error");
          // You could return a value here or let the provider handle it
          throw error;
        });
  }

  Future<void> updateProfile(UserModel user) async {
    await _client.from('profiles').upsert(user.toJson());
  }

  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage.from('avatars').upload(path, imageFile, fileOptions: const FileOptions(upsert: true));
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  // Playlist Methods
  Future<void> createPlaylist(String userId, String name) async {
    await _client.from('playlists').insert({
      'user_id': userId,
      'name': name,
    });
  }

  Future<List<Playlist>> fetchUserPlaylists(String userId) async {
    final response = await _client
        .from('playlists')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return (response as List).map((map) => Playlist.fromMap(map)).toList();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    await _client.from('playlist_songs').insert({
      'playlist_id': playlistId,
      'song_id': songId,
    });
  }

  Future<List<Song>> fetchPlaylistSongs(String playlistId) async {
    try {
      final response = await _client
          .from('playlist_songs')
          .select('*, songs(*)')
          .eq('playlist_id', playlistId);
      
      return (response as List).map((item) {
        final songData = item['songs'];
        if (songData != null) {
          return Song.fromMap(songData);
        }
        // Fallback for cases where join fails or data is missing
        return Song(
          id: item['song_id'] ?? '',
          title: 'Unknown Title',
          artist: 'Unknown Artist',
          imageUrl: '',
          url: '',
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching playlist songs: $e");
      return [];
    }
  }

  // Favorites Methods
  Future<void> toggleFavoriteSong(String userId, Song song) async {
    final isFav = await isFavorite(userId, song.id);
    if (isFav) {
      await _client.from('favorites').delete().eq('user_id', userId).eq('media_id', song.id);
    } else {
      await _client.from('favorites').insert({
        'user_id': userId,
        'media_id': song.id,
        'title': song.title,
        'artist': song.artist,
        'image_url': song.imageUrl,
        'audio_url': song.url,
      });
    }
  }

  Future<bool> isFavorite(String userId, String mediaId) async {
    final response = await _client
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .eq('media_id', mediaId)
        .maybeSingle();
    return response != null;
  }

  Future<List<Song>> fetchFavorites(String userId) async {
    final response = await _client
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return (response as List).map((map) {
      return Song(
        id: map['media_id'],
        title: map['title'],
        artist: map['artist'],
        imageUrl: map['image_url'],
        url: map['audio_url'],
      );
    }).toList();
  }

  // Recently Played Methods
  Future<void> addToRecentlyPlayed(String userId, Song song) async {
    try {
      // Delete if exists to ensure 'played_at' is updated/record moves to top
      await _client.from('recently_played').delete().eq('user_id', userId).eq('media_id', song.id);
      
      await _client.from('recently_played').insert({
        'user_id': userId,
        'media_id': song.id,
        'title': song.title,
        'artist': song.artist,
        'image_url': song.imageUrl,
        'audio_url': song.url,
      });
    } catch (e) {
      debugPrint('Error recording recently played: $e');
    }
  }

  Future<List<Song>> fetchRecentlyPlayed(String userId, {int limit = 20}) async {
    try {
      final response = await _client
          .from('recently_played')
          .select()
          .eq('user_id', userId)
          .order('played_at', ascending: false)
          .limit(limit);
      
      return (response as List).map((map) {
        return Song(
          id: map['media_id'],
          title: map['title'],
          artist: map['artist'],
          imageUrl: map['image_url'],
          url: map['audio_url'],
        );
      }).toList();
    } catch (e) {
      debugPrint('Error fetching recently played: $e');
      return [];
    }
  }

  /// Fetches podcasts directly from Supabase Storage bucket 'podcast'.
  /// Robustly handles both folder-based (audio/ and thumbnails/) and root-based structures.
  Future<List<Podcast>> fetchPodcastsFromStorage() async {
    try {
      debugPrint('Storage: Attempting to fetch podcasts from "podcast" bucket...');
      
      // 1. Try listing from folders (preferred structure)
      List<FileObject> audioFiles;
      List<FileObject> thumbnailFiles;
      
      try {
        audioFiles = await _client.storage.from('podcast').list(path: 'audio/');
        thumbnailFiles = await _client.storage.from('podcast').list(path: 'thumbnails/');
      } catch (e) {
        debugPrint('Storage Info: audio/ or thumbnails/ folder not accessible: $e');
        audioFiles = [];
        thumbnailFiles = [];
      }
      
      bool usingFolders = audioFiles.isNotEmpty && audioFiles.any((f) => f.name.toLowerCase().endsWith('.mp3'));
      
      // 2. Fallback to root directory if folders are empty or non-existent
      if (!usingFolders) {
        debugPrint('Storage Info: "audio/" folder empty or not found. Falling back to root bucket listing...');
        final List<FileObject> rootFiles = await _client.storage.from('podcast').list();
        audioFiles = rootFiles;
        thumbnailFiles = rootFiles;
      }

      final List<Podcast> podcasts = [];
      final String folderPrefix = usingFolders ? 'audio/' : '';
      final String thumbPrefix = usingFolders ? 'thumbnails/' : '';

      for (var audioFile in audioFiles) {
        // Skip placeholders and non-audio files
        if (audioFile.name == '.emptyFolderPlaceholder') continue;
        if (!audioFile.name.toLowerCase().endsWith('.mp3')) continue;

        // Extract base filename without extension
        final String audioBaseName = audioFile.name.replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '');
        
        // Construct full path for public URL
        final String audioUrl = _client.storage
            .from('podcast')
            .getPublicUrl('$folderPrefix${audioFile.name}');

        // Find matching thumbnail (same name, ignore extension) in the corresponding location
        String? matchedThumbName;
        for (var thumbFile in thumbnailFiles) {
          if (thumbFile.name == '.emptyFolderPlaceholder' || thumbFile.name == audioFile.name) continue;
          
          final String thumbBase = thumbFile.name.contains('.') 
              ? thumbFile.name.substring(0, thumbFile.name.lastIndexOf('.'))
              : thumbFile.name;
              
          if (thumbBase.toLowerCase() == audioBaseName.toLowerCase()) {
            matchedThumbName = thumbFile.name;
            break;
          }
        }

        // Get public URL for thumbnail or use a modern default
        final String thumbnailUrl = matchedThumbName != null
            ? _client.storage.from('podcast').getPublicUrl('$thumbPrefix$matchedThumbName')
            : 'https://images.unsplash.com/photo-1478737270239-2fccd2c78622?q=80&w=2670&auto=format&fit=crop';

        podcasts.add(Podcast(
          id: audioFile.id ?? audioFile.name,
          title: audioBaseName.replaceAll(RegExp(r'(_|-)'), ' ').trim(),
          audioUrl: audioUrl,
          thumbnailUrl: thumbnailUrl,
          // Use createdAt if available, else now
          createdAt: audioFile.createdAt != null 
              ? DateTime.parse(audioFile.createdAt!) 
              : DateTime.now(),
        ));
      }
      
      debugPrint('Storage: Successfully found ${podcasts.length} podcasts (Using folders: $usingFolders)');
      return podcasts;
    } catch (e) {
      debugPrint('CRITICAL Error fetching podcasts: $e');
      return [];
    }
  }
}
