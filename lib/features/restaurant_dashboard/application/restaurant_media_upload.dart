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

  static String? menuItemFromUrl(String? url) {
    if (url == null) return null;
    const marker = '/restaurant-media/';
    final at = url.indexOf(marker);
    if (at < 0) return null;
    final path =
        Uri.decodeComponent(url.substring(at + marker.length).split('?').first);
    return path.startsWith('menu-items/') ? path : null;
  }
}

/// Picks, compresses and uploads a photo to `restaurant-media/[path]`.
Future<String?> uploadRestaurantMedia(String path) {
  return const SupabaseRestaurantMediaRepository().pickAndUpload(path);
}
