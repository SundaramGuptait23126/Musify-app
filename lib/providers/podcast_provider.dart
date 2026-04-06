import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/podcast_model.dart';
import '../services/supabase_service.dart';

final podcastServiceProvider = Provider((ref) => SupabaseService());

final podcastsProvider = FutureProvider<List<Podcast>>((ref) async {
  final service = ref.watch(podcastServiceProvider);
  // Using direct Storage listing for automatic updates from the 'podcast' bucket
  return await service.fetchPodcastsFromStorage();
});

/// Popular Podcasts Filter (for demo, just using top 5 or randomized)
final popularPodcastsProvider = Provider<AsyncValue<List<Podcast>>>((ref) {
  final podcastsAsync = ref.watch(podcastsProvider);
  return podcastsAsync.whenData((list) {
    // In a real app, this might be based on play counts or a 'is_popular' flag
    final sorted = List<Podcast>.from(list);
    return sorted.take(5).toList();
  });
});

/// Continue Listening (for demo, just picking a subset)
final continueListeningPodcastsProvider = Provider<AsyncValue<List<Podcast>>>((ref) {
  final podcastsAsync = ref.watch(podcastsProvider);
  return podcastsAsync.whenData((list) {
    if (list.length < 3) return [];
    return list.skip(3).take(3).toList();
  });
});
