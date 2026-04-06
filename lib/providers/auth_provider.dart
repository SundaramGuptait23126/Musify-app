import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';

final authServiceProvider = Provider((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  
  return authService.authStateChanges.asyncMap((user) async {
    if (user != null) {
      // Sync profile in background
      authService.syncProfile(user).catchError((e) {
        debugPrint("Error syncing profile in provider: $e");
      });
    }
    return user;
  });
});

final userProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  final supabaseService = ref.watch(supabaseServiceProvider);

  if (authState.value != null) {
    final uid = authState.value!.id;
    return supabaseService.userStream(uid).handleError((error, stack) async* {
      debugPrint("Realtime stream failed, falling back to one-time fetch: $error");
      // Fallback: Fetch once and yield the result
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
      
      if (response != null) {
        yield UserModel.fromJson(response);
      } else {
        yield null;
      }
    });
  }
  return Stream.value(null);
});

final supabaseServiceProvider = Provider((ref) => SupabaseService());
