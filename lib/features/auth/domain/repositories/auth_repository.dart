import '../models/user_model.dart';

class DeviceChallenge {
  const DeviceChallenge({required this.id, required this.payload});

  final String id;
  final String payload;
}

abstract class AuthRepository {
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    String? termsVersion,
  });

  Future<UserModel> signIn({required String email, required String password});

  Future<void> signOut();

  /// Trusts this phone's device key for the signed-in user after the server
  /// re-checks [password]. Returns the device id.
  Future<String> registerDevice({
    required String password,
    required String publicKey,
    required String deviceName,
  });

  /// One-time text for the device key to sign.
  Future<DeviceChallenge> startDeviceLogin(String deviceId);

  Future<UserModel> finishDeviceLogin(
      {required String challengeId, required String signature});

  /// Removes the device from the signed-in user's trusted devices.
  Future<void> forgetDevice(String deviceId);

  /// [redirectTo] is the link the reset email opens (deep link / web URL).
  Future<void> sendPasswordResetEmail(String email, {String? redirectTo});

  /// Sets a new password for the signed-in (or password-recovery) session.
  Future<void> updatePassword(String newPassword);

  /// Checks the 6-digit code emailed at signup and signs the user in.
  Future<UserModel> verifyEmailOtp(
      {required String email, required String code});

  /// Sends a new signup code (the backend allows one every 60 seconds).
  Future<void> resendEmailOtp(String email);

  Future<void> verifyRecoveryOtp({required String email, required String code});

  Future<void> deleteAccount();

  /// Makes the next [authStateChanges] load the profile again, after an edit.
  void forgetLoadedProfile();

  Future<UserModel?> getCurrentUser();

  /// Emits null when signed out or when the account is disabled.
  Stream<UserModel?> get authStateChanges;

  Stream<void> get passwordRecoveryEvents;
}
