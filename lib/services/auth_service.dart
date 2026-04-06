import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> login(String email, String password) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user != null) {
      await syncProfile(response.user!);
    }
  }

  Future<void> signup(String email, String password) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    if (response.user != null) {
      await syncProfile(response.user!);
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<void> signInWithGoogle() async {
    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.flutter://login-callback',
    );
  }

  // Stream that maps AuthState changes to User? objects for easier state management
  Stream<User?> get authStateChanges => _supabase.auth.onAuthStateChange.map((event) {
        debugPrint('Auth State Change: ${event.event} | User: ${event.session?.user.email}');
        return event.session?.user;
      });

  /// Synchronizes user profile information from Supabase/OAuth metadata to the profiles table.
  /// Handles both initial creation and updates from external providers like Google.
  Future<void> syncProfile(User user) async {
    try {
      // Get existing profile to avoid overwriting manually updated details unnecessarily
      final res = await _supabase.from('profiles').select().eq('id', user.id).maybeSingle();
      
      // Extract metadata with default values
      final metadata = user.userMetadata ?? {};
      final fullName = metadata['full_name'] ?? metadata['name'] ?? '';
      final names = fullName.toString().split(' ');
      
      // Derived names logic
      String firstName = metadata['first_name'] ?? (names.isNotEmpty ? names[0] : '');
      String lastName = metadata['last_name'] ?? (names.length > 1 ? names.sublist(1).join(' ') : '');
      
      // Avatar preference: storage > metadata
      final avatarUrl = metadata['avatar_url'] ?? metadata['picture'] ?? '';
 
      debugPrint('Syncing profile for: ${user.email} (First: $firstName, Last: $lastName)');

      // Use upsert to handle both new and existing users
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'first_name': res?['first_name'] ?? firstName,
        'last_name': res?['last_name'] ?? lastName,
        'email': user.email,
        'avatar_url': res?['avatar_url'] ?? avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
      
      debugPrint('Profile sync successful for UID: ${user.id}');
    } catch (e) {
      debugPrint('CRITICAL: Error syncing profile: $e');
    }
  }

  User? get currentUser => _supabase.auth.currentUser;
}
