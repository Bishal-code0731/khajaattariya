import 'package:biometric_signature/biometric_signature.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_logger.dart';
import 'biometric_auth.dart';

/// A private key kept in the phone's secure hardware (Android Keystore,
/// iOS Secure Enclave). Every use needs the enrolled fingerprint or face.
abstract class DeviceKey {
  /// Creates a new key and returns its public key (base64 X.509).
  Future<(BiometricResult, String?)> create(
      {required String reason, required String cancelLabel});

  /// Signs [payload] after a fingerprint / face check; returns base64.
  Future<(BiometricResult, String?)> sign(String payload,
      {required String reason, required String cancelLabel});

  Future<void> delete();
}

class HardwareDeviceKey implements DeviceKey {
  HardwareDeviceKey([BiometricSignature? plugin])
      : _plugin = plugin ?? BiometricSignature();

  static const _alias = 'khaja_login';
  final BiometricSignature _plugin;

  @override
  Future<(BiometricResult, String?)> create(
      {required String reason, required String cancelLabel}) async {
    try {
      final result = await _plugin.createKeys(
        keyAlias: _alias,
        promptMessage: reason,
        config: CreateKeysConfig(
          keyTypes: [KeyType.ecdsaP256],
          enforceBiometric: true,
          setInvalidatedByBiometricEnrollment: true,
          useDeviceCredentials: false,
          cancelButtonText: cancelLabel,
        ),
      );
      final status = _status(result.code, result.error);
      return (
        status,
        status == BiometricResult.passed ? result.publicKey : null
      );
    } catch (e) {
      AppLogger.warning('device_key', 'create failed: $e');
      return (BiometricResult.unavailable, null);
    }
  }

  @override
  Future<(BiometricResult, String?)> sign(String payload,
      {required String reason, required String cancelLabel}) async {
    try {
      final result = await _plugin.createSignature(
        payload: payload,
        keyAlias: _alias,
        promptMessage: reason,
        config: CreateSignatureConfig(
          cancelButtonText: cancelLabel,
          allowDeviceCredentials: false,
        ),
      );
      final status = _status(result.code, result.error);
      return (
        status,
        status == BiometricResult.passed ? result.signature : null
      );
    } catch (e) {
      AppLogger.warning('device_key', 'sign failed: $e');
      return (BiometricResult.unavailable, null);
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _plugin.deleteKeys(keyAlias: _alias);
    } catch (e) {
      AppLogger.warning('device_key', 'delete failed: $e');
    }
  }

  BiometricResult _status(BiometricError? code, String? error) {
    switch (code) {
      case BiometricError.success:
        return BiometricResult.passed;
      case BiometricError.userCanceled:
      case BiometricError.systemCanceled:
        return BiometricResult.cancelled;
      case BiometricError.lockedOut:
      case BiometricError.lockedOutPermanent:
        return BiometricResult.lockedOut;
      case BiometricError.keyInvalidated:
      case BiometricError.keyNotFound:
        return BiometricResult.invalidated;
      default:
        AppLogger.warning('device_key', 'failed: $code $error');
        return BiometricResult.unavailable;
    }
  }
}

final deviceKeyProvider = Provider<DeviceKey>((ref) => HardwareDeviceKey());
