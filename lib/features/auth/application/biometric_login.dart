import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/security/biometric_auth.dart';
import '../../../core/security/device_key.dart';
import '../domain/auth_exceptions.dart';
import '../domain/models/user_model.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_provider.dart';

/// Which account this phone's device key logs in to. Holds no password.
class SavedDevice {
  const SavedDevice({
    required this.userId,
    required this.email,
    required this.deviceId,
  });

  final String userId;
  final String email;
  final String deviceId;

  String encode() =>
      jsonEncode({'user_id': userId, 'email': email, 'device_id': deviceId});

  static SavedDevice? decode(String? raw) {
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SavedDevice(
        userId: map['user_id'] as String,
        email: map['email'] as String,
        deviceId: map['device_id'] as String,
      );
    } catch (_) {
      return null;
    }
  }
}

abstract class LoginVault {
  Future<SavedDevice?> read();
  Future<void> write(SavedDevice device);
  Future<void> clear();
  Future<bool> offerDeclined(String userId);
  Future<void> declineOffer(String userId);
}

class SecureLoginVault implements LoginVault {
  static const _deviceKey = 'biometric_device';
  static const _oldPasswordKey = 'biometric_login';
  static String _declinedKey(String userId) =>
      'biometric_offer_declined:$userId';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    iOptions:
        IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device),
  );

  @override
  Future<SavedDevice?> read() async {
    await _storage.delete(key: _oldPasswordKey);
    return SavedDevice.decode(await _storage.read(key: _deviceKey));
  }

  @override
  Future<void> write(SavedDevice device) =>
      _storage.write(key: _deviceKey, value: device.encode());

  @override
  Future<void> clear() => _storage.delete(key: _deviceKey);

  @override
  Future<bool> offerDeclined(String userId) =>
      _storage.containsKey(key: _declinedKey(userId));

  @override
  Future<void> declineOffer(String userId) =>
      _storage.write(key: _declinedKey(userId), value: '1');
}

final loginVaultProvider = Provider<LoginVault>((ref) => SecureLoginVault());

class BiometricPrompt {
  const BiometricPrompt({
    required this.reason,
    required this.title,
    required this.cancelLabel,
  });

  final String reason;
  final String title;
  final String cancelLabel;
}

class BiometricLoginState {
  const BiometricLoginState({this.kind, this.userId, this.email});

  final BiometricKind? kind;
  final String? userId;
  final String? email;

  bool get supported => kind != null;
  bool get canLogIn => kind != null && userId != null;
  bool enabledFor(String? id) => canLogIn && id != null && userId == id;
}

/// Proof made by the device key, sent to the server to log in.
class DeviceProof {
  const DeviceProof({required this.challengeId, required this.signature});

  final String challengeId;
  final String signature;
}

String get _deviceName => switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'iPhone',
      TargetPlatform.android => 'Android',
      _ => defaultTargetPlatform.name,
    };

class BiometricLoginNotifier extends AsyncNotifier<BiometricLoginState> {
  BiometricAuth get _auth => ref.read(biometricAuthProvider);
  DeviceKey get _key => ref.read(deviceKeyProvider);
  LoginVault get _vault => ref.read(loginVaultProvider);

  @override
  Future<BiometricLoginState> build() async {
    final kind = await ref.watch(biometricAuthProvider).availableKind();
    if (kind == null) return const BiometricLoginState();
    final saved = await ref.watch(loginVaultProvider).read();
    return BiometricLoginState(
        kind: kind, userId: saved?.userId, email: saved?.email);
  }

  Future<void> _publish(SavedDevice? saved) async {
    final kind = state.valueOrNull?.kind ?? await _auth.availableKind();
    state = AsyncData(BiometricLoginState(
        kind: kind, userId: saved?.userId, email: saved?.email));
  }

  /// Creates a device key (fingerprint / face check) and has the server trust
  /// it after checking [password].
  Future<BiometricResult> enable({
    required String userId,
    required String email,
    required String password,
    required BiometricPrompt prompt,
  }) async {
    final (result, publicKey) = await _key.create(
        reason: prompt.reason, cancelLabel: prompt.cancelLabel);
    if (result != BiometricResult.passed || publicKey == null) {
      return result == BiometricResult.passed
          ? BiometricResult.unavailable
          : result;
    }
    final String deviceId;
    try {
      deviceId = await ref.read(authRepositoryProvider).registerDevice(
          password: password, publicKey: publicKey, deviceName: _deviceName);
    } catch (_) {
      await _key.delete();
      rethrow;
    }
    final saved = SavedDevice(userId: userId, email: email, deviceId: deviceId);
    await _vault.write(saved);
    await _publish(saved);
    return BiometricResult.passed;
  }

  /// Turns it off on this phone and, when signed in as that user, on the server.
  Future<void> disable() async {
    final saved = await _vault.read();
    final signedIn = ref.read(authStateProvider).valueOrNull?.id;
    if (saved != null && saved.userId == signedIn) {
      try {
        await ref.read(authRepositoryProvider).forgetDevice(saved.deviceId);
      } catch (_) {}
    }
    await _key.delete();
    await _vault.clear();
    await _publish(null);
  }

  /// Gets a one-time challenge from the server and signs it with the device
  /// key after the fingerprint / face check.
  Future<(BiometricResult, DeviceProof?)> unlock(BiometricPrompt prompt) async {
    final saved = await _vault.read();
    if (saved == null) {
      await _publish(null);
      return (BiometricResult.unavailable, null);
    }
    final DeviceChallenge challenge;
    try {
      challenge = await ref
          .read(authRepositoryProvider)
          .startDeviceLogin(saved.deviceId);
    } on DeviceNotTrustedException {
      await disable();
      rethrow;
    }
    final (result, signature) = await _key.sign(challenge.payload,
        reason: prompt.reason, cancelLabel: prompt.cancelLabel);
    if (result == BiometricResult.invalidated) {
      await disable();
      throw const DeviceNotTrustedException();
    }
    if (result != BiometricResult.passed || signature == null) {
      return (result, null);
    }
    return (
      result,
      DeviceProof(challengeId: challenge.id, signature: signature),
    );
  }

  /// Asks for a fingerprint / face before a sensitive action. Passes straight
  /// through when biometric login is off for [userId].
  Future<BiometricResult> confirm(
      String? userId, BiometricPrompt prompt) async {
    final current = await future;
    if (!current.enabledFor(userId)) return BiometricResult.passed;
    final result = await _auth.verify(
      reason: prompt.reason,
      title: prompt.title,
      cancelLabel: prompt.cancelLabel,
    );
    if (result != BiometricResult.unavailable) return result;
    // Skip the check only when this phone has no fingerprint or face any more.
    return await _auth.availableKind() == null
        ? BiometricResult.passed
        : BiometricResult.lockedOut;
  }

  /// A different account logged in on this phone: the device key is not theirs.
  Future<void> keepOnlyUser(String userId) async {
    final saved = await _vault.read();
    if (saved != null && saved.userId != userId) await disable();
  }

  Future<bool> shouldOffer(String userId) async {
    final current = await future;
    if (!current.supported || current.enabledFor(userId)) return false;
    return !await _vault.offerDeclined(userId);
  }

  Future<void> declineOffer(String userId) => _vault.declineOffer(userId);
}

final biometricLoginProvider =
    AsyncNotifierProvider<BiometricLoginNotifier, BiometricLoginState>(
        BiometricLoginNotifier.new);

class PendingBiometricOffer {
  const PendingBiometricOffer(this.user, this.password);

  final UserModel user;
  final String password;
}

/// Set by the login screen after a password login; the app shows the offer
/// once the home screen is open.
final pendingBiometricOfferProvider =
    StateProvider<PendingBiometricOffer?>((ref) => null);
