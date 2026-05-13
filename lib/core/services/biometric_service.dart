import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

enum AppBiometricType { fingerprint, face, iris, none }

class BiometricResult {
  final bool success;
  final String? errorMessage;
  final String? errorCode;

  const BiometricResult({
    required this.success,
    this.errorMessage,
    this.errorCode,
  });

  factory BiometricResult.success() => const BiometricResult(success: true);
  factory BiometricResult.failed(String message, {String? code}) =>
      BiometricResult(success: false, errorMessage: message, errorCode: code);
}

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck && isSupported;
    } catch (_) {
      return false;
    }
  }

  Future<List<AppBiometricType>> getAvailableTypes() async {
    try {
      final available = await _auth.getAvailableBiometrics();
      final result = <AppBiometricType>[];

      if (available.contains(BiometricType.face)) {
        result.add(AppBiometricType.face);
      }
      if (available.contains(BiometricType.fingerprint) ||
          available.contains(BiometricType.strong) ||
          available.contains(BiometricType.weak)) {
        result.add(AppBiometricType.fingerprint);
      }
      if (available.contains(BiometricType.iris)) {
        result.add(AppBiometricType.iris);
      }

      return result.isEmpty ? [AppBiometricType.none] : result;
    } catch (_) {
      return [AppBiometricType.none];
    }
  }

  Future<AppBiometricType> getPrimaryType() async {
    final types = await getAvailableTypes();
    if (types.contains(AppBiometricType.face)) return AppBiometricType.face;
    if (types.contains(AppBiometricType.fingerprint)) return AppBiometricType.fingerprint;
    if (types.contains(AppBiometricType.iris)) return AppBiometricType.iris;
    return AppBiometricType.none;
  }

  String getTypeLabel(AppBiometricType type) {
    switch (type) {
      case AppBiometricType.face:
        return 'Face ID';
      case AppBiometricType.fingerprint:
        return 'Fingerprint';
      case AppBiometricType.iris:
        return 'Iris Scan';
      case AppBiometricType.none:
        return 'Biometrik';
    }
  }

  String getTypeIcon(AppBiometricType type) {
    switch (type) {
      case AppBiometricType.face:
        return '🪪';
      case AppBiometricType.fingerprint:
        return '👆';
      case AppBiometricType.iris:
        return '👁️';
      case AppBiometricType.none:
        return '🔒';
    }
  }

  Future<BiometricResult> authenticate({
    String reason = 'Verifikasi identitas Anda',
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      return ok
          ? BiometricResult.success()
          : BiometricResult.failed('Verifikasi dibatalkan');
    } on PlatformException catch (e) {
      String msg;
      switch (e.code) {
        case auth_error.notAvailable:
          msg = 'Biometrik tidak tersedia di perangkat ini';
          break;
        case auth_error.notEnrolled:
          msg = 'Belum ada biometrik terdaftar.\n'
              'Daftar fingerprint atau wajah di Pengaturan perangkat.';
          break;
        case auth_error.lockedOut:
        case auth_error.permanentlyLockedOut:
          msg = 'Terlalu banyak percobaan gagal. Coba lagi nanti.';
          break;
        case auth_error.passcodeNotSet:
          msg = 'Kunci layar perangkat belum diatur';
          break;
        default:
          msg = 'Verifikasi gagal: ${e.message ?? e.code}';
      }
      return BiometricResult.failed(msg, code: e.code);
    } catch (e) {
      return BiometricResult.failed(e.toString());
    }
  }
}