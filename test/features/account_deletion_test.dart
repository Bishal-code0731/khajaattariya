import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/security/biometric_auth.dart';
import 'package:khaja_attariya/core/security/device_key.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/application/biometric_login.dart';
import 'package:khaja_attariya/features/auth/data/supabase/auth_repository_impl.dart';
import 'package:khaja_attariya/features/auth/domain/auth_exceptions.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/auth/domain/repositories/auth_repository.dart';
import 'package:khaja_attariya/features/notifications/application/notification_provider.dart';
import 'package:khaja_attariya/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.user, {this.block});

  final UserModel user;
  final AccountDeletionBlock? block;
  int deletes = 0;
  int signOuts = 0;

  @override
  Future<void> deleteAccount() async {
    deletes++;
    if (block != null) throw AccountDeletionBlockedException(block!);
  }

  @override
  Future<void> signOut() async => signOuts++;

  @override
  Stream<UserModel?> get authStateChanges => Stream.value(user);

  @override
  Stream<void> get passwordRecoveryEvents => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _NoBiometrics implements BiometricAuth {
  @override
  Future<BiometricKind?> availableKind() async => null;

  @override
  Future<BiometricResult> verify(
          {required String reason,
          required String title,
          required String cancelLabel}) async =>
      BiometricResult.unavailable;
}

class _NoDeviceKey implements DeviceKey {
  @override
  Future<(BiometricResult, String?)> create(
          {required String reason, required String cancelLabel}) async =>
      (BiometricResult.unavailable, null);

  @override
  Future<(BiometricResult, String?)> sign(String payload,
          {required String reason, required String cancelLabel}) async =>
      (BiometricResult.unavailable, null);

  @override
  Future<void> delete() async {}
}

class _EmptyVault implements LoginVault {
  @override
  Future<SavedDevice?> read() async => null;

  @override
  Future<void> write(SavedDevice device) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<bool> offerDeclined(String userId) async => false;

  @override
  Future<void> declineOffer(String userId) async {}
}

UserModel _user(String role) => UserModel(
      id: 'u1',
      fullName: 'Sita Joshi',
      email: 'sita@test.com',
      role: role,
      isActive: true,
      createdAt: DateTime(2026),
    );

Future<_FakeAuthRepository> _open(WidgetTester tester, String role,
    {AccountDeletionBlock? block}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = _FakeAuthRepository(_user(role), block: block);
  final router = GoRouter(
    initialLocation: RouteNames.profile,
    routes: [
      GoRoute(
          path: RouteNames.profile, builder: (_, __) => const ProfileScreen()),
      GoRoute(path: RouteNames.home, builder: (_, __) => const Text('home')),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      biometricAuthProvider.overrideWithValue(_NoBiometrics()),
      loginVaultProvider.overrideWithValue(_EmptyVault()),
      deviceKeyProvider.overrideWithValue(_NoDeviceKey()),
      unreadCountProvider.overrideWith((ref, id) => const AsyncValue.data(0)),
    ],
    child: MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text(S.en.account.edit));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _confirmDelete(WidgetTester tester) async {
  await tester.tap(find.text(S.en.account.deleteAccount));
  await tester.pumpAndSettle();
  await tester.tap(find.text(S.en.account.deleteAccountConfirm));
  await tester.pumpAndSettle();
}

void main() {
  group('server error codes', () {
    FunctionException edge(String code) =>
        FunctionException(status: 409, details: {'error': code});

    test('map to the reason the account cannot be deleted', () {
      expect(accountDeletionBlockFor(edge('active_orders')),
          AccountDeletionBlock.activeOrders);
      expect(accountDeletionBlockFor(edge('cash_in_hand')),
          AccountDeletionBlock.cashInHand);
      expect(accountDeletionBlockFor(edge('admin_account')),
          AccountDeletionBlock.adminAccount);
    });

    test('anything else is not a block', () {
      expect(accountDeletionBlockFor(edge('delete_failed')), isNull);
      expect(accountDeletionBlockFor(Exception('offline')), isNull);
    });
  });

  testWidgets('a customer can delete after confirming, then is signed out',
      (tester) async {
    final repo = await _open(tester, 'customer');
    await _confirmDelete(tester);
    expect(repo.deletes, 1);
    expect(repo.signOuts, 1);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('cancelling the dialog deletes nothing', (tester) async {
    final repo = await _open(tester, 'rider');
    await tester.tap(find.text(S.en.account.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.en.common.cancel));
    await tester.pumpAndSettle();
    expect(repo.deletes, 0);
  });

  testWidgets('an open order keeps the account and explains why',
      (tester) async {
    final repo = await _open(tester, 'customer',
        block: AccountDeletionBlock.activeOrders);
    await _confirmDelete(tester);
    expect(repo.signOuts, 0);
    final reason = find.text(S.en.account.deleteBlockedActiveOrders);
    expect(reason.hitTestable(), findsOneWidget,
        reason: 'the message must not lie behind the sheet');
    await tester.pump(const Duration(seconds: 6));
    expect(reason, findsNothing);
  });

  testWidgets('admins do not see the delete action', (tester) async {
    await _open(tester, 'admin');
    expect(find.text(S.en.common.saveChanges), findsOneWidget);
    expect(find.text(S.en.account.deleteAccount), findsNothing);
  });
}
