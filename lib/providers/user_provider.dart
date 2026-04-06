import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

import 'auth_provider.dart';

class UserNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> updateProfile({
    required UserModel user,
    File? imageFile,
  }) async {
    state = const AsyncValue.loading();
    try {
      final supabaseService = ref.read(supabaseServiceProvider);
      String? profileImageUrl = user.profileImage;

      if (imageFile != null) {
        profileImageUrl = await supabaseService.uploadProfileImage(user.id, imageFile);
      }

      final updatedUser = user.copyWith(profileImage: profileImageUrl);
      await supabaseService.updateProfile(updatedUser);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
  }
}

final userNotifierProvider = AsyncNotifierProvider<UserNotifier, void>(UserNotifier.new);
