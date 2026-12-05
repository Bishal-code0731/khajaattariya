import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_profile_repository.dart';
import '../domain/repositories/profile_repository.dart';

part 'profile_provider.g.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => SupabaseProfileRepository());

/// Saves the signed-in user's own name, phone and avatar.
@Riverpod(keepAlive: true)
class ProfileUpdate extends _$ProfileUpdate {
  static const _tag = 'profile';

  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            userId: userId,
            fullName: fullName,
            phone: phone,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      AppLogger.warning(_tag, 'updateProfile failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<String?> pickAndUploadAvatar(String userId) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(profileRepositoryProvider);
      final url = await repository.pickAndUploadAvatar(userId);
      if (url == null) {
        state = const AsyncValue.data(null);
        return null;
      }
      final versioned = '$url?v=${DateTime.now().millisecondsSinceEpoch}';
      await repository.setAvatarUrl(userId, versioned);
      state = const AsyncValue.data(null);
      return versioned;
    } catch (e, st) {
      AppLogger.warning(_tag, 'avatar upload failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
