import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../utils/app_logger.dart';

enum BiometricKind { fingerprint, face }

enum BiometricResult { passed, cancelled, unavailable, lockedOut, invalidated }

abstract class BiometricAuth {
  /// Null when the device has no enrolled fingerprint or face, or on web.
  Future<BiometricKind?> availableKind();

  Future<BiometricResult> verify({
    required String reason,
    required String title,
    required String cancelLabel,
  });
}

class LocalBiometricAuth implements BiometricAuth {
  LocalBiometricAuth([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<BiometricKind?> availableKind() async {
    if (kIsWeb) return null;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return null;
    }
    try {
      if (!await _auth.isDeviceSupported()) return null;
      final types = await _auth.getAvailableBiometrics();
      if (types.isEmpty) return null;
      final faceOnly = types.contains(BiometricType.face) &&
          !types.contains(BiometricType.fingerprint);
      return faceOnly ? BiometricKind.face : BiometricKind.fingerprint;
    } catch (e) {
      AppLogger.warning('biometric', 'availability check failed: $e');
      return null;
    }
  }

  @override
  Future<BiometricResult> verify({
    required String reason,
    required String title,
    required String cancelLabel,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        authMessages: [
          AndroidAuthMessages(signInTitle: title, cancelButton: cancelLabel),
          IOSAuthMessages(cancelButton: cancelLabel),
        ],
      );
      return ok ? BiometricResult.passed : BiometricResult.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          BiometricResult.lockedOut,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
          BiometricResult.unavailable,
        _ => BiometricResult.cancelled,
      };
    }
  }
}

final biometricAuthProvider =
    Provider<BiometricAuth>((ref) => LocalBiometricAuth());
