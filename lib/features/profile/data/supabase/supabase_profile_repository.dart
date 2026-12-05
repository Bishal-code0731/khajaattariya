import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../../core/backend/supabase/image_upload.dart';
import '../../domain/repositories/profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  @override
  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
  }) async {
    final updated = await supabase
        .from('profiles')
        .update({
          'full_name': fullName,
          'phone': phone,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId)
        .select('id');
    if (updated.isEmpty) {
      throw StateError('profile row not updated');
    }
  }

  @override
  Future<String?> pickAndUploadAvatar(String userId) =>
      ImageUpload.pickCompressAndUpload(
        supabase: supabase,
        bucket: 'avatars',
        path: '$userId/avatar.jpg',
        maxDimension: 512,
      );

  @override
  Future<void> setAvatarUrl(String userId, String url) async {
    final updated = await supabase
        .from('profiles')
        .update({'avatar_url': url})
        .eq('id', userId)
        .select('id');
    if (updated.isEmpty) {
      throw StateError('avatar_url not updated');
    }
  }
}
