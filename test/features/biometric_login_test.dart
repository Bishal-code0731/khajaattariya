import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/errors/user_message.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/router/navigation_extensions.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/security/biometric_auth.dart';
import 'package:khaja_attariya/core/security/device_key.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/application/biometric_login.dart';
import 'package:khaja_attariya/features/auth/domain/auth_exceptions.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/auth/domain/repositories/auth_repository.dart';
import 'package:khaja_attariya/features/auth/presentation/login_screen.dart';
import 'package:khaja_attariya/features/notifications/application/notification_provider.dart';
import 'package:khaja_attariya/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBiometrics implements BiometricAuth {
  BiometricKind? kind = BiometricKind.fingerprint;
  final results = <BiometricResult>[];
  int asks = 0;

  @override
  Future<BiometricKind?> availableKind() async => kind;

  @override
  Future<BiometricResult> verify({
    required String reason,
    required String title,
    required String cancelLabel,
  }) async {
    asks++;
    return results.isEmpty ? BiometricResult.passed : results.removeAt(0);
  }
}

/// Stands in for the secure hardware: "signs" by tagging the payload.
class _FakeDeviceKey implements DeviceKey {
  final results = <BiometricResult>[];
  bool exists = false;
  int prompts = 0;

  BiometricResult _next() =>
      results.isEmpty ? BiometricResult.passed : results.removeAt(0);

  @override
  Future<(BiometricResult, String?)> create(
      {required String reason, required String cancelLabel}) async {
    prompts++;
    final result = _next();
    if (result != BiometricResult.passed) return (result, null);
    exists = true;
    return (result, 'PUBLIC-KEY');
  }

  @override
  Future<(BiometricResult, String?)> sign(String payload,
      {required String reason, required String cancelLabel}) async {
    prompts++;
    final result = _next();
    if (result != BiometricResult.passed) return (result, null);
    return (result, 'signed:$payload');
  }

  @override
  Future<void> delete() async => exists = false;
}

class _MemoryVault implements LoginVault {
  SavedDevice? saved;
  final declined = <String>{};

  @override
  Future<SavedDevice?> read() async => saved;

  @override
  Future<void> write(SavedDevice device) async => saved = device;

  @override
  Future<void> clear() async => saved = null;

  @override
  Future<bool> offerDeclined(String userId) async => declined.contains(userId);

  @override
  Future<void> declineOffer(String userId) async => declined.add(userId);
}

/// Server side: trusts device ids it registered, checks the signature.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.user});

  final UserModel? user;
  final password = 'secret1';
  final trusted = <String, String>{};
  final forgotten = <String>[];
  final deviceLogins = <String>[];
  int deletes = 0;
  int _challenges = 0;

  @override
  Future<String> registerDevice({
    required String password,
    required String publicKey,
    required String deviceName,
  }) async {
    if (password != this.password) {
      throw const AppError(AppErrorKind.invalidLogin);
    }
    final id = 'device-${trusted.length + 1}';
    trusted[id] = publicKey;
    return id;
  }

  @override
  Future<DeviceChallenge> startDeviceLogin(String deviceId) async {
    if (!trusted.containsKey(deviceId)) throw const DeviceNotTrustedException();
    _challenges++;
    return DeviceChallenge(
        id: 'c$_challenges', payload: 'khaja-login:c$_challenges:nonce');
  }

  @override
  Future<UserModel> finishDeviceLogin(
      {required String challengeId, required String signature}) async {
    if (signature != 'signed:khaja-login:$challengeId:nonce') {
      throw const DeviceNotTrustedException();
    }
    deviceLogins.add(challengeId);
    return user!;
  }

  @override
  Future<void> forgetDevice(String deviceId) async {
    trusted.remove(deviceId);
    forgotten.add(deviceId);
  }

  @override
  Future<UserModel> signIn(
      {required String email, required String password}) async {
    if (password != this.password) {
      throw const AppError(AppErrorKind.invalidLogin);
    }
    return user!;
  }

  @override
  Future<void> deleteAccount() async => deletes++;

  @override
  Future<void> signOut() async {}

  @override
  Stream<UserModel?> get authStateChanges => Stream.value(user);

  @override
  Stream<void> get passwordRecoveryEvents => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

UserModel _user(String id, {String email = 'sita@test.com'}) => UserModel(
      id: id,
      fullName: 'Sita Joshi',
      email: email,
      role: 'customer',
      isActive: true,
      createdAt: DateTime(2026),
    );

const _prompt =
    BiometricPrompt(reason: 'r', title: 'Khaja Attariya', cancelLabel: 'c');

const _savedDevice =
    SavedDevice(userId: 'u1', email: 'sita@test.com', deviceId: 'device-1');

void main() {
  late _FakeBiometrics bio;
  late _FakeDeviceKey key;
  late _MemoryVault vault;
  late _FakeAuthRepository repo;
  late ProviderContainer container;

  BiometricLoginNotifier notifier() =>
      container.read(biometricLoginProvider.notifier);

  void trustThisPhone() {
    vault.saved = _savedDevice;
    repo.trusted['device-1'] = 'PUBLIC-KEY';
    key.exists = true;
  }

  setUp(() {
    bio = _FakeBiometrics();
    key = _FakeDeviceKey();
    vault = _MemoryVault();
    repo = _FakeAuthRepository(user: _user('u1'));
    container = ProviderContainer(overrides: [
      biometricAuthProvider.overrideWithValue(bio),
      deviceKeyProvider.overrideWithValue(key),
      loginVaultProvider.overrideWithValue(vault),
      authRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
  });

  group('turning it on', () {
    test('registers the device key and keeps no password', () async {
      await container.read(biometricLoginProvider.future);
      final result = await notifier().enable(
          userId: 'u1',
          email: 'sita@test.com',
          password: 'secret1',
          prompt: _prompt);
      expect(result, BiometricResult.passed);
      expect(repo.trusted, {'device-1': 'PUBLIC-KEY'});
      expect(vault.saved?.deviceId, 'device-1');
      expect(vault.saved?.encode(), isNot(contains('secret1')));
      final state = container.read(biometricLoginProvider).value!;
      expect(state.enabledFor('u1'), isTrue);
      expect(state.enabledFor('u2'), isFalse);
    });

    test('a wrong password trusts nothing and removes the new key', () async {
      await expectLater(
        notifier().enable(
            userId: 'u1',
            email: 'sita@test.com',
            password: 'wrong',
            prompt: _prompt),
        throwsA(isA<AppError>()),
      );
      expect(repo.trusted, isEmpty);
      expect(vault.saved, isNull);
      expect(key.exists, isFalse);
    });

    test('cancelling the fingerprint registers nothing', () async {
      key.results.add(BiometricResult.cancelled);
      final result = await notifier().enable(
          userId: 'u1',
          email: 'sita@test.com',
          password: 'secret1',
          prompt: _prompt);
      expect(result, BiometricResult.cancelled);
      expect(repo.trusted, isEmpty);
      expect(vault.saved, isNull);
    });

    test('phones without a fingerprint or face are never offered it', () async {
      bio.kind = null;
      final state = await container.read(biometricLoginProvider.future);
      expect(state.supported, isFalse);
      expect(await notifier().shouldOffer('u1'), isFalse);
    });

    test('"Not now" stops the offer for that account only', () async {
      expect(await notifier().shouldOffer('u1'), isTrue);
      await notifier().declineOffer('u1');
      expect(await notifier().shouldOffer('u1'), isFalse);
      expect(await notifier().shouldOffer('u2'), isTrue);
    });
  });

  group('logging in', () {
    setUp(trustThisPhone);

    test('signs the server challenge only after a match', () async {
      final (ok, proof) = await notifier().unlock(_prompt);
      expect(ok, BiometricResult.passed);
      expect(proof?.signature, 'signed:khaja-login:c1:nonce');

      key.results.add(BiometricResult.cancelled);
      final (cancelled, none) = await notifier().unlock(_prompt);
      expect(cancelled, BiometricResult.cancelled);
      expect(none, isNull);
    });

    test('a device the server no longer trusts is turned off here', () async {
      repo.trusted.clear();
      await expectLater(notifier().unlock(_prompt),
          throwsA(isA<DeviceNotTrustedException>()));
      expect(vault.saved, isNull);
      expect(key.exists, isFalse);
    });

    test('new fingerprints on the phone void the key', () async {
      key.results.add(BiometricResult.invalidated);
      await expectLater(notifier().unlock(_prompt),
          throwsA(isA<DeviceNotTrustedException>()));
      expect(vault.saved, isNull);
    });

    test('another account logging in removes the device key', () async {
      await notifier().keepOnlyUser('u1');
      expect(vault.saved, isNotNull);
      await notifier().keepOnlyUser('u2');
      expect(vault.saved, isNull);
      expect(key.exists, isFalse);
    });
  });

  group('turning it off', () {
    test('signed in: the server forgets the device too', () async {
      trustThisPhone();
      await container.read(authStateProvider.future);
      await notifier().disable();
      expect(repo.forgotten, ['device-1']);
      expect(vault.saved, isNull);
      expect(key.exists, isFalse);
    });
  });

  group('confirming payments and account actions', () {
    test('does not ask when biometric login is off', () async {
      expect(await notifier().confirm('u1', _prompt), BiometricResult.passed);
      expect(bio.asks, 0);
    });

    test('asks the signed-in owner of the device key', () async {
      vault.saved = _savedDevice;
      expect(await notifier().confirm('u1', _prompt), BiometricResult.passed);
      bio.results.add(BiometricResult.cancelled);
      expect(
          await notifier().confirm('u1', _prompt), BiometricResult.cancelled);
      bio.results.add(BiometricResult.lockedOut);
      expect(
          await notifier().confirm('u1', _prompt), BiometricResult.lockedOut);
      bio.results.add(BiometricResult.unavailable);
      expect(await notifier().confirm('u1', _prompt), BiometricResult.lockedOut,
          reason: 'a busy sensor must not skip the check');
      bio.kind = null;
      bio.results.add(BiometricResult.unavailable);
      expect(await notifier().confirm('u1', _prompt), BiometricResult.passed,
          reason: 'no fingerprint left on this phone');
      expect(bio.asks, 5);
    });

    test('deleting the account removes the device key', () async {
      trustThisPhone();
      await container.read(authNotifierProvider.notifier).deleteAccount();
      expect(repo.deletes, 1);
      expect(vault.saved, isNull);
      expect(key.exists, isFalse);
    });
  });

  group('screens', () {
    Future<void> pump(WidgetTester tester, Widget screen,
        {required String location}) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: location,
        routes: [
          GoRoute(path: location, builder: (_, __) => screen),
          GoRoute(
              path: RouteNames.home, builder: (_, __) => const Text('home')),
          GoRoute(
              path: RouteNames.cart, builder: (_, __) => const Text('cart')),
          if (location != RouteNames.login)
            GoRoute(
                path: RouteNames.login,
                builder: (_, __) => const LoginScreen()),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          biometricAuthProvider.overrideWithValue(bio),
          deviceKeyProvider.overrideWithValue(key),
          loginVaultProvider.overrideWithValue(vault),
          authRepositoryProvider.overrideWithValue(repo),
          unreadCountProvider
              .overrideWith((ref, id) => const AsyncValue.data(0)),
        ],
        child: MaterialApp.router(
            theme: AppTheme.lightTheme, routerConfig: router),
      ));
      await tester.pumpAndSettle();
    }

    final loginButton = S.en.auth.loginWith(S.en.auth.bioFingerprint);

    testWidgets('login has no fingerprint button until it is turned on',
        (tester) async {
      repo = _FakeAuthRepository();
      await pump(tester, const LoginScreen(), location: RouteNames.login);
      expect(find.text(loginButton), findsNothing);
    });

    testWidgets('the fingerprint button logs in with the device key',
        (tester) async {
      trustThisPhone();
      await pump(tester, const LoginScreen(), location: RouteNames.login);
      expect(find.text(S.en.auth.bioSavedFor('sita@test.com')), findsOneWidget);
      await tester.tap(find.text(loginButton));
      await tester.pumpAndSettle();
      expect(repo.deviceLogins, ['c1']);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('after the login the customer goes on to the cart',
        (tester) async {
      trustThisPhone();
      await pump(tester, const Text('menu'), location: '/menu');
      final router = GoRouter.of(tester.element(find.text('menu')))
        ..push(loginLocation(next: RouteNames.cart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loginButton));
      await tester.pumpAndSettle();
      expect(find.text('cart'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('menu'), findsOneWidget);
    });

    testWidgets('a login opened by hand leads back to the page below',
        (tester) async {
      trustThisPhone();
      await pump(tester, const Text('menu'), location: '/menu');
      GoRouter.of(tester.element(find.text('menu'))).push(RouteNames.login);
      await tester.pumpAndSettle();
      await tester.tap(find.text(loginButton));
      await tester.pumpAndSettle();
      expect(find.text('menu'), findsOneWidget);
    });

    testWidgets('a device the server dropped turns it off and says why',
        (tester) async {
      vault.saved = _savedDevice;
      await pump(tester, const LoginScreen(), location: RouteNames.login);
      await tester.tap(find.text(loginButton));
      await tester.pumpAndSettle();
      expect(vault.saved, isNull);
      expect(find.text(S.en.auth.bioStale(S.en.auth.bioFingerprint)),
          findsOneWidget);
      expect(find.text(loginButton), findsNothing);
    });

    testWidgets('Account sheet switch turns it on with the password and off',
        (tester) async {
      await pump(tester, const ProfileScreen(), location: RouteNames.profile);
      final tile = find.text(S.en.auth.bioTile(S.en.auth.bioFingerprint));
      expect(tile, findsOneWidget);
      expect(find.text(S.en.auth.bioOff), findsOneWidget);

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(S.en.auth.bioSheetBody(S.en.auth.bioFingerprint)),
          findsOneWidget);
      final toggle = find.byType(Switch);
      expect(tester.widget<Switch>(toggle).value, isFalse);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'secret1');
      await tester.tap(find.text(S.en.auth.bioTurnOn));
      await tester.pumpAndSettle();
      expect(repo.trusted.keys, ['device-1']);
      expect(tester.widget<Switch>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text(S.en.auth.bioTurnOffBody), findsOneWidget);
      await tester.tap(find.text(S.en.auth.bioTurnOff));
      await tester.pumpAndSettle();
      expect(vault.saved, isNull);
      expect(repo.forgotten, ['device-1']);
      expect(tester.widget<Switch>(toggle).value, isFalse);
    });
  });
}
