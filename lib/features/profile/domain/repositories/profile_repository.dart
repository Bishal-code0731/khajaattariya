abstract interface class ProfileRepository {
  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
  });

  Future<String?> pickAndUploadAvatar(String userId);

  Future<void> setAvatarUrl(String userId, String url);
}
