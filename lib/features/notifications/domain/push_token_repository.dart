abstract class PushTokenRepository {
  Future<void> saveToken(String userId, String token);

  Future<void> clearToken(String userId, String token);
}
