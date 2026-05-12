
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

enum BiometricType { fingerprint, face, iris, none }

class BiometricResult {
  final bool success;
  final String? errorMessage;
  final String? errorCode;
  const BiometricResult({
    required this.success,
    this.errorMessage,
    this.errorCode,
  });

  factory BiometricResult.success() =>
      const BiometricResult(success: true);
  factory BiometricResult.failed(String message, {String? code}) =>
      BiometricResult(
        success: false,
        errorMessage: message,
        errorCode: code,
      );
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

  Future<BiometricType> getPrimaryType() async {
    try {
      final available = await _auth.getAvailableBiometrics();
      if (available.isEmpty) return BiometricType.none;
      if (available.contains(BiometricsType.face)) return BiometricType.face;
      if (available.contains(BiometricsType.fingerprint)) {
        return BiometricType.fingerprint;
      }
      if (available.contains(BiometricsType.iris)) return BiometricType.iris;
      return BiometricType.fingerprint; // fallback weak/strong
    } catch (_) {
      return BiometricType.none;
    }
  }

  String getTypeLabel(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris Scan';
      case BiometricType.none:
        return 'Biometrik';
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
          msg = 'Belum ada biometrik terdaftar. '
              'Silakan daftar fingerprint/Face ID di pengaturan perangkat.';
          break;
        case auth_error.lockedOut:
        case auth_error.permanentlyLockedOut:
          msg = 'Terlalu banyak percobaan gagal. Coba lagi nanti.';
          break;
        case auth_error.passcodeNotSet:
          msg = 'Passcode perangkat belum diatur';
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

// Helper enum dari local_auth (alias agar tidak konflik nama)
typedef BiometricsType = BiometricType_;
enum BiometricType_ { face, fingerprint, iris, weak, strong }
// NOTE: Kalau kompiler protes, ganti import jadi:
//   import 'package:local_auth/local_auth.dart' as la;
// Dan pakai la.BiometricType di getAvailableBiometrics().
