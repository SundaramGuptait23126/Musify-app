import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'services/audio_handler.dart';
import 'theme/app_theme.dart';
import 'screens/root_screen.dart';
import 'screens/login_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';

final audioHandlerProvider = Provider<MusifyAudioHandler>((ref) => throw UnimplementedError());

late MusifyAudioHandler _audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://mfzsgbnlibkwgboyvxwz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1menNnYm5saWJrd2dib3l2eHd6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ1NDE3OTIsImV4cCI6MjA5MDExNzc5Mn0.OfoqJTWf2gS_sIB2UlfKYV1bljLh5dctU1FgBc-X4wU', 
  );

  // Initialize Audio Service
  final player = AudioPlayer();
  debugPrint('DEBUG: Starting AudioService initialization...');
  try {
    _audioHandler = await AudioService.init(
      builder: () => MusifyAudioHandler(player),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.example.musify_app.channel.audio',
        androidNotificationChannelName: 'Musify Playback',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
    debugPrint('DEBUG: AudioService initialized successfully');
  } catch (e) {
    debugPrint('CRITICAL: AudioService failed to initialize: $e');
    // Minimal fallback if initialization completely fails
    _audioHandler = MusifyAudioHandler(player);
  }

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(_audioHandler),
      ],
      child: const MusifyApp(),
    ),
  );
}

class MusifyApp extends ConsumerWidget {
  const MusifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Musify',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user != null) {
          return const RootScreen();
        }
        return const LoginScreen();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
      ),
      error: (e, st) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}
