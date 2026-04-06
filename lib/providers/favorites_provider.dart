import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/song_model.dart';
import 'auth_provider.dart';

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, List<Song>>(() {
  return FavoritesNotifier();
});

class FavoritesNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return [];
    
    final supabaseService = ref.read(supabaseServiceProvider);
    try {
      return await supabaseService.fetchFavorites(user.id);
    } catch (e) {
      // If table is missing or query fails, return empty list to keep app functional
      debugPrint('Error fetching favorites: $e');
      return [];
    }
  }

  Future<void> toggleFavorite(Song song) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    
    final supabaseService = ref.read(supabaseServiceProvider);
    
    // Optimistic update
    final currentFavorites = state.value ?? [];
    final isFav = currentFavorites.any((s) => s.id == song.id);
    
    if (isFav) {
      state = AsyncValue.data(currentFavorites.where((s) => s.id != song.id).toList());
    } else {
      state = AsyncValue.data([song, ...currentFavorites]);
    }
    
    try {
      debugPrint('Toggling favorite for user: ${user.id}, song: ${song.id}');
      await supabaseService.toggleFavoriteSong(user.id, song);
      debugPrint('Toggle success for song: ${song.id}');
    } catch (e, st) {
      // Revert on error
      state = AsyncValue.data(currentFavorites);
      debugPrint('Error toggling favorite: $e');
      debugPrint('Stack trace: $st');
    }
  }

  bool isFavorite(String songId) {
    return state.value?.any((s) => s.id == songId) ?? false;
  }
}
