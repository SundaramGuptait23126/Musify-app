import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                'Create New',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                'Share your music or organize your library',
                style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 48),
              _buildCreateCard(
                context,
                LucideIcons.music,
                'Upload Track',
                'Supported formats: MP3, WAV, FLAC',
                () {},
              ),
              const SizedBox(height: 20),
              _buildCreateCard(
                context,
                LucideIcons.listMusic,
                'Create Playlist',
                'Organize your favorite tracks',
                () {},
              ),
              const SizedBox(height: 20),
              _buildCreateCard(
                context,
                LucideIcons.mic,
                'Start Podcast',
                'Share your voice with the world',
                () {},
              ),
              const Spacer(),
              const Center(
                child: Text(
                  'Need help? Visit our Creator Studio',
                  style: TextStyle(color: AppTheme.neonGreen, decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 120), // Space for MiniPlayer
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.neonGreen.withAlpha(26)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.neonGreen.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.neonGreen, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.arrowRight, color: AppTheme.neonGreen),
          ],
        ),
      ),
    );
  }
}
