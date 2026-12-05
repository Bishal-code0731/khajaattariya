import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/supabase/supabase_restaurant_media_repository.dart';
import '../domain/repositories/restaurant_media_repository.dart';

final restaurantMediaRepositoryProvider = Provider<RestaurantMediaRepository>(
  (ref) => const SupabaseRestaurantMediaRepository(),
);

/// Storage paths in the `restaurant-media` bucket (JPG/PNG/WebP, 1 MB).
class RestaurantMediaPaths {
  RestaurantMediaPaths._();

  static String logo(String ownerId) => 'logos/$ownerId/logo.jpg';

  static String menuItem(String restaurantId) =>
      'menu-items/$restaurantId/${DateTime.now().microsecondsSinceEpoch}.jpg';
}

/// Picks, compresses and uploads a photo to `restaurant-media/[path]`.
Future<String?> uploadRestaurantMedia(String path) {
  return const SupabaseRestaurantMediaRepository().pickAndUpload(path);
}
