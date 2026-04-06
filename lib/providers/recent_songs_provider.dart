import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/song_model.dart';
import 'auth_provider.dart';

final recentSongsProvider = AsyncNotifierProvider<RecentSongsNotifier, List<Song>>(() {
  return RecentSongsNotifier();
});

class RecentSongsNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return [];
    
    final supabaseService = ref.read(supabaseServiceProvider);
    try {
      return await supabaseService.fetchRecentlyPlayed(user.id);
    } catch (e) {
      debugPrint('Error fetching recently played: $e');
      return [];
    }
  }

  Future<void> recordPlay(Song song) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    
    final supabaseService = ref.read(supabaseServiceProvider);
    
    // Update local state immediately (Optimistic)
    final currentRecents = state.value ?? [];
    
    // Remove if already in list to avoid duplicates in the UI
    final filtered = currentRecents.where((s) => s.id != song.id).toList();
    
    // Add to top
    state = AsyncValue.data([song, ...filtered].take(20).toList());
    
    try {
      await supabaseService.addToRecentlyPlayed(user.id, song);
    } catch (e) {
      debugPrint('Error recording play: $e');
      // We don't necessarily want to revert recent history on error as it's not critical
    }
  }
}
