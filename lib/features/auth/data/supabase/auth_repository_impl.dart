import '../../../../core/errors/user_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthException, AuthResponse, OtpType, UserAttributes;

import '../../../../core/backend/supabase/supabase_error_mapper.dart';
import '../../../../core/cache/local_store.dart';
import '../../../../core/network/connectivity_provider.dart';
import '../../../../core/network/retry_queue.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/auth_exceptions.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  static String _profileDiskKey(String userId) => 'profile:$userId';
  UserModel? _lastProfile;
  DateTime? _lastProfileAt;
  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    String? termsVersion,
  }) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
        'role': role,
        if (termsVersion != null) 'terms_version': termsVersion,
      },
    );

    if (response.user == null) {
      throw const AppError(AppErrorKind.generic);
    }

    if (response.session == null) {
      throw EmailConfirmationRequiredException(email);
    }

    return _fetchProfileWithRetry(response.user!.id, email);
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response;
    try {
      response = await supabase.auth
          .signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      final unverified = e.code == 'email_not_confirmed' ||
          e.message.toLowerCase().contains('email not confirmed');
      if (!unverified) rethrow;
      try {
        await resendEmailOtp(email);
      } on AuthException catch (resendError) {
        AppLogger.warning('auth',
            'resend after unverified login skipped: ${resendError.code}');
      }
      throw EmailNotVerifiedException(email);
    }

    if (response.user == null) {
      throw const AppError(AppErrorKind.invalidLogin);
    }

    final user = await _fetchProfile(response.user!.id, email);
    if (!user.isActive) {
      await signOut();
      throw const AccountDisabledException();
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    final userId = supabase.auth.currentUser?.id;
    _lastProfile = null;
    await supabase.auth.signOut();
    await RetryQueue.instance.clear();
    if (userId != null) {
      await LocalStore.instance.clear(_profileDiskKey(userId));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email,
      {String? redirectTo}) async {
    await supabase.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    await supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<UserModel> verifyEmailOtp(
      {required String email, required String code}) async {
    final response = await supabase.auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.email,
    );
    final authUser = response.user;
    if (authUser == null) throw const AppError(AppErrorKind.codeInvalid);
    final user = await _fetchProfileWithRetry(authUser.id, email);
    if (!user.isActive) {
      await signOut();
      throw const AccountDisabledException();
    }
    return user;
  }

  @override
  Future<void> verifyRecoveryOtp(
      {required String email, required String code}) async {
    final response = await supabase.auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.recovery,
    );
    if (response.session == null) {
      throw const AppError(AppErrorKind.codeInvalid);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await supabase.functions.invoke('delete-account');
    } catch (e) {
      final reason = accountDeletionBlockFor(e);
      if (reason == null) rethrow;
      throw AccountDeletionBlockedException(reason);
    }
  }

  @override
  Future<void> resendEmailOtp(String email) async {
    await supabase.auth.resend(type: OtpType.signup, email: email);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id, user.email ?? '');
  }

  @override
  Stream<void> get passwordRecoveryEvents => supabase.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.passwordRecovery)
      .map((_) {});

  @override
  Stream<UserModel?> get authStateChanges {
    return supabase.auth.onAuthStateChange.asyncMap((event) async {
      final user = event.session?.user;
      if (user == null) {
        _lastProfile = null;
        return null;
      }
      final reuse =
          reusableProfile(_lastProfile, _lastProfileAt, user.id, event.event);
      if (reuse != null) return reuse;
      final profile = await _fetchProfile(user.id, user.email ?? '');
      if (!profile.isActive) {
        AppLogger.warning('auth', 'disabled account ${user.id} — signing out');
        await signOut();
        return null;
      }
      return profile;
    });
  }

  Future<UserModel> _fetchProfile(String userId, String email) async {
    if (!await checkIsOnline()) {
      final cached = await LocalStore.instance.loadMap(_profileDiskKey(userId));
      if (cached != null) {
        AppLogger.info('auth', 'offline — serving cached profile for $userId');
        return UserModel.fromMap(cached, cached['email'] as String? ?? email);
      }
    }

    try {
      final data =
          await supabase.from('profiles').select().eq('id', userId).single();

      final user = UserModel.fromMap(data, email);
      _lastProfile = user;
      _lastProfileAt = DateTime.now();
      await LocalStore.instance.saveMap(_profileDiskKey(userId), {
        ...data,
        'email': email,
      });
      return user;
    } catch (e) {
      final cached = await LocalStore.instance.loadMap(_profileDiskKey(userId));
      if (cached != null) {
        AppLogger.warning(
            'auth', 'profile fetch failed, serving cached profile: $e');
        return UserModel.fromMap(cached, cached['email'] as String? ?? email);
      }
      rethrow;
    }
  }

  Future<UserModel> _fetchProfileWithRetry(String userId, String email) async {
    const attempts = 5;
    for (var i = 0; i < attempts; i++) {
      try {
        return await _fetchProfile(userId, email);
      } catch (_) {
        if (i == attempts - 1) rethrow;
        await Future.delayed(Duration(milliseconds: 300 * (i + 1)));
      }
    }
    throw const AppError(AppErrorKind.profileMissing);
  }
}

AccountDeletionBlock? accountDeletionBlockFor(Object error) =>
    switch (edgeFunctionErrorCode(error)) {
      'active_orders' => AccountDeletionBlock.activeOrders,
      'cash_in_hand' => AccountDeletionBlock.cashInHand,
      'admin_account' => AccountDeletionBlock.adminAccount,
      _ => null,
    };

UserModel? reusableProfile(
    UserModel? last, DateTime? fetchedAt, String userId, AuthChangeEvent event,
    {DateTime? now}) {
  if (last == null || fetchedAt == null || last.id != userId) return null;
  if (event == AuthChangeEvent.tokenRefreshed) return last;
  final age = (now ?? DateTime.now()).difference(fetchedAt);
  if (event == AuthChangeEvent.signedIn && age < const Duration(seconds: 30)) {
    return last;
  }
  return null;
}
