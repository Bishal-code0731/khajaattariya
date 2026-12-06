import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../../core/backend/supabase/image_upload.dart';
import '../../domain/repositories/restaurant_media_repository.dart';

class SupabaseRestaurantMediaRepository implements RestaurantMediaRepository {
  const SupabaseRestaurantMediaRepository();

  static const _bucket = 'restaurant-media';

  @override
  Future<String?> pickAndUpload(String path) {
    return ImageUpload.pickCompressAndUpload(
      supabase: supabase,
      bucket: _bucket,
      path: path,
      maxDimension: 800,
    );
  }

  @override
  Future<void> remove(List<String> paths) async {
    if (paths.isEmpty) return;
    await supabase.storage.from(_bucket).remove(paths);
  }
}
