import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/auth/domain/repositories/auth_repository.dart';
import 'package:khaja_attariya/features/auth/presentation/verify_email_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  final recoveryCodes = <String>[];
  final resetEmails = <String>[];
  int signupResends = 0;

  @override
  Future<void> verifyRecoveryOtp(
      {required String email, required String code}) async {
    recoveryCodes.add('$email:$code');
  }

  @override
  Future<void> sendPasswordResetEmail(String email,
      {String? redirectTo}) async {
    resetEmails.add(email);
  }

  @override
  Future<void> resendEmailOtp(String email) async => signupResends++;

  @override
  Stream<UserModel?> get authStateChanges => const Stream.empty();

  @override
  Stream<void> get passwordRecoveryEvents => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const _email = 'sita@test.com';

Future<_FakeAuthRepository> _open(WidgetTester tester) async {
  final repo = _FakeAuthRepository();
  final router = GoRouter(
    initialLocation: RouteNames.verifyEmail,
    routes: [
      GoRoute(
        path: RouteNames.verifyEmail,
        builder: (_, __) => const VerifyEmailScreen(
            email: _email, purpose: EmailCodePurpose.recovery),
      ),
      GoRoute(
          path: RouteNames.resetPassword,
          builder: (_, __) => const Text('reset screen')),
      GoRoute(
          path: RouteNames.forgotPassword,
          builder: (_, __) => const Text('forgot screen')),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
  ));
  await tester.pump();
  return repo;
}

void main() {
  testWidgets('shows the reset-code title', (tester) async {
    await _open(tester);
    expect(find.text(S.en.auth.recoveryTitle), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('a full code verifies the reset and opens the new-password page',
      (tester) async {
    final repo = await _open(tester);
    await tester.enterText(find.byType(EditableText).first, '123456');
    await tester.pumpAndSettle();
    expect(repo.recoveryCodes, ['$_email:123456']);
    expect(find.text('reset screen'), findsOneWidget);
  });

  testWidgets('resend asks for a new reset email, not a signup code',
      (tester) async {
    final repo = await _open(tester);
    await tester.pump(const Duration(seconds: 61));
    await tester.tap(find.text(S.en.auth.resendCode));
    await tester.pumpAndSettle();
    expect(repo.resetEmails, [_email]);
    expect(repo.signupResends, 0);
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('using a different email goes back to forgot password',
      (tester) async {
    await _open(tester);
    await tester.tap(find.text(S.en.auth.useDifferentEmail));
    await tester.pumpAndSettle();
    expect(find.text('forgot screen'), findsOneWidget);
  });
}
