import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

class PlaylistNotifier extends StateNotifier<AsyncValue<List<Playlist>>> {
  final SupabaseService _supabaseService;
  final String? _userId;

  PlaylistNotifier(this._supabaseService, this._userId) : super(const AsyncValue.loading()) {
    if (_userId != null) {
      fetchPlaylists();
    }
  }

  Future<void> fetchPlaylists() async {
    if (_userId == null) return;
    state = const AsyncValue.loading();
    try {
      final playlists = await _supabaseService.fetchUserPlaylists(_userId);
      state = AsyncValue.data(playlists);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createPlaylist(String name) async {
    if (_userId == null) return;
    try {
      await _supabaseService.createPlaylist(_userId, name);
      await fetchPlaylists();
    } catch (e) {
      debugPrint('Error creating playlist: $e');
    }
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    try {
      await _supabaseService.addSongToPlaylist(playlistId, songId);
    } catch (e) {
      debugPrint('Error adding song to playlist: $e');
    }
  }
}

final playlistsProvider = StateNotifierProvider<PlaylistNotifier, AsyncValue<List<Playlist>>>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  final authState = ref.watch(authStateProvider);
  return PlaylistNotifier(supabaseService, authState.value?.id);
});

final playlistSongsProvider = FutureProvider.family<List<Song>, String>((ref, playlistId) async {
  final supabaseService = ref.watch(supabaseServiceProvider);
  return supabaseService.fetchPlaylistSongs(playlistId);
});
final songsProvider = FutureProvider<List<Song>>((ref) async {
  final supabaseService = ref.watch(supabaseServiceProvider);
  return supabaseService.fetchSongs();
});
