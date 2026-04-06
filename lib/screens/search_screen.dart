import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../models/song_model.dart';
import '../services/supabase_service.dart';
import '../providers/audio_provider.dart';
import '../widgets/musify_error_view.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isLoading = false;
  List<Song> _results = [];
  Object? _error;

  final List<String> recentSearches = [
    'Arijit Singh',
    'Synthwave Driver',
    'Top 50 Global',
    'Chill Vibes',
  ];

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _isSearching = true;
      _error = null;
    });

    try {
      final allSongs = await SupabaseService().fetchSongs();
      setState(() {
        _results = allSongs
            .where((s) =>
                s.title.toLowerCase().contains(query.toLowerCase()) ||
                s.artist.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Search error: $e');
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextFormField(
                controller: _searchController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                textInputAction: TextInputAction.search,
                onFieldSubmitted: _performSearch,
                decoration: InputDecoration(
                  hintText: 'Songs, Artists...',
                  hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  prefixIcon: Icon(LucideIcons.search, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: Icon(LucideIcons.x, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _isSearching = false;
                              _results = [];
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppTheme.neonGreen, width: 1.5),
                  ),
                ),
              ),
            ),
            if (!_isSearching) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  'Recent Searches',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20, 
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                child: AnimationLimiter(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: recentSearches.length,
                    itemBuilder: (context, index) {
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 500),
                        child: SlideAnimation(
                          horizontalOffset: 30,
                          child: FadeInAnimation(
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(LucideIcons.history, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 20),
                              ),
                              title: Text(
                                recentSearches[index],
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
                              ),
                              onTap: () {
                                _searchController.text = recentSearches[index];
                                _performSearch(recentSearches[index]);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ] else if (_error != null) ...[
              Expanded(
                child: MusifyErrorView(
                  error: _error!,
                  onRetry: () => _performSearch(_searchController.text),
                ),
              ),
            ] else if (_isLoading) ...[
              Expanded(
                child: _SearchShimmer(),
              ),
            ] else ...[
              Expanded(
                child: _results.isEmpty
                    ? Center(child: Text('No results found', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 16)))
                    : AnimationLimiter(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 600),
                              child: SlideAnimation(
                                verticalOffset: 20,
                                child: FadeInAnimation(
                                  child: SongTile(
                                    song: _results[index],
                                    onTap: () {
                                      ref.read(audioControllerProvider).playWithQueue(_results[index], _results);
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class _SearchShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: ListView.builder(
        itemCount: 8,
        padding: const EdgeInsets.all(20),
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 150, height: 12, color: Theme.of(context).colorScheme.surface),
                  const SizedBox(height: 8),
                  Container(width: 100, height: 10, color: Theme.of(context).colorScheme.surface),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
