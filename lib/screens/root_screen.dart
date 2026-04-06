import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'home_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';

import 'profile_screen.dart';
import 'podcast_screen.dart';
import '../widgets/mini_player.dart';

// Provide the current tab index directly using a Notifier
class CurrentTabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void setTab(int index) => state = index;
}

final currentTabProvider = NotifierProvider<CurrentTabNotifier, int>(CurrentTabNotifier.new);

class RootScreen extends ConsumerWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabProvider);

    final screens = [
      const HomeScreen(),
      const SearchScreen(),
      const PodcastScreen(),
      // const CreateScreen(), // Removed
      const LibraryScreen(),
      const ProfileScreen(),
    ];

    final safeIndex = currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(safeIndex),
                child: screens[safeIndex],
              ),
            ),
          ),
          const MiniPlayer(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) {
          ref.read(currentTabProvider.notifier).setTab(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.mic), label: 'Podcast'),
          // BottomNavigationBarItem(icon: Icon(LucideIcons.plusCircle), label: 'Create'), // Removed feature
          BottomNavigationBarItem(icon: Icon(LucideIcons.library), label: 'Library'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
        ],
      ),
    );
  }
}
