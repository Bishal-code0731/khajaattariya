abstract class RestaurantMediaRepository {
  Future<String?> pickAndUpload(String path);

  Future<void> remove(List<String> paths);
}
