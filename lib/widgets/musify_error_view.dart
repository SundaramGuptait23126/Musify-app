import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';

class MusifyErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  const MusifyErrorView({
    super.key,
    required this.error,
    this.onRetry,
  });

  bool get _isOffline {
    final errorString = error.toString().toLowerCase();
    return error is SocketException || 
           error is HttpException ||
           errorString.contains('socketexception') ||
           errorString.contains('failed host lookup') ||
           errorString.contains('network') ||
           errorString.contains('connection');
  }

  @override
  Widget build(BuildContext context) {
    final title = _isOffline ? 'Your device is offline' : 'Something went wrong';
    final subtitle = _isOffline 
        ? 'Check your internet connection and try again.' 
        : 'An unexpected error occurred. Please try again later.';
    final icon = _isOffline ? LucideIcons.wifiOff : LucideIcons.alertCircle;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: _isOffline ? Colors.orangeAccent : Colors.redAccent,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(LucideIcons.refreshCw, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.neonGreen,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}
