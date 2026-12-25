import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/supabase/auth_repository_impl.dart';
import '../domain/models/user_model.dart';
import '../domain/repositories/auth_repository.dart';
import '../../cart/application/cart_storage.dart';
import '../../notifications/application/push_controller.dart';
import 'biometric_login.dart';
import 'session_reset.dart';

part 'auth_provider.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl();
}

@riverpod
Stream<UserModel?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AsyncValue<UserModel?> build() {
    ref.listen(authStateProvider, (_, next) {
      next.whenData((user) => state = AsyncValue.data(user));
    });
    return const AsyncValue.loading();
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signIn(
            email: email,
            password: password,
          ),
    );
  }

  Future<void> signInWithDevice(DeviceProof proof) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).finishDeviceLogin(
            challengeId: proof.challengeId,
            signature: proof.signature,
          ),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    String? termsVersion,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signUp(
            email: email,
            password: password,
            fullName: fullName,
            phone: phone,
            role: role,
            termsVersion: termsVersion,
          ),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await ref.read(pushControllerProvider.notifier).unregister();
      await ref.read(authRepositoryProvider).signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      await ref.read(cartStorageProvider)?.clear().catchError((_) {});
      resetSessionState(ref.invalidate);
    }
  }

  Future<void> sendPasswordReset(String email, {String? redirectTo}) async {
    await ref
        .read(authRepositoryProvider)
        .sendPasswordResetEmail(email, redirectTo: redirectTo);
  }

  Future<UserModel?> updatePassword(String newPassword) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.updatePassword(newPassword);
    try {
      return await repo.getCurrentUser();
    } catch (_) {
      return null;
    }
  }

  Future<UserModel> verifyEmailOtp(
      {required String email, required String code}) async {
    final user = await ref
        .read(authRepositoryProvider)
        .verifyEmailOtp(email: email, code: code);
    state = AsyncValue.data(user);
    return user;
  }

  Future<void> resendEmailOtp(String email) =>
      ref.read(authRepositoryProvider).resendEmailOtp(email);

  Future<void> deleteAccount() async {
    await ref.read(authRepositoryProvider).deleteAccount();
    await ref
        .read(biometricLoginProvider.notifier)
        .disable()
        .catchError((_) {});
  }

  Future<void> verifyRecoveryOtp(
          {required String email, required String code}) =>
      ref
          .read(authRepositoryProvider)
          .verifyRecoveryOtp(email: email, code: code);
}
