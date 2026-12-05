import '../../../../core/backend/supabase/supabase_client.dart';
import '../../../../core/backend/supabase/image_upload.dart';
import '../../domain/repositories/restaurant_media_repository.dart';

class SupabaseRestaurantMediaRepository implements RestaurantMediaRepository {
  const SupabaseRestaurantMediaRepository();

  @override
  Future<String?> pickAndUpload(String path) {
    return ImageUpload.pickCompressAndUpload(
      supabase: supabase,
      bucket: 'restaurant-media',
      path: path,
      maxDimension: 800,
    );
  }
}
