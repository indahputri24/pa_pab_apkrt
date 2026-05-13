import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/biometric_service.dart' as bio;
import '../../../core/services/session_service.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/penduduk_repository.dart';

class SecurityController extends GetxController {
  final PendudukRepository pendudukRepo;
  SecurityController({required this.pendudukRepo});

  final _biometric = bio.BiometricService();
  final _session = SessionService();

  final isBiometricAvailable = false.obs;
  final isBiometricEnabled = false.obs;
  final biometricLabel = 'Biometrik'.obs;
  final biometricSubtitle = 'Memuat...'.obs;
  final biometricTypes = <bio.AppBiometricType>[].obs;

  final isFingerprintEnabled = false.obs;
  final isFaceEnabled = false.obs;
  final hasFingerprint = false.obs;
  final hasFace = false.obs;

  final rememberLogin = true.obs;

  final oldPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  final isSubmitting = false.obs;
  final showOld = false.obs;
  final showNew = false.obs;
  final showConfirm = false.obs;

  Future<PendudukModel?> getPenduduk() async {
    try {
      final session = _session.loggedUser;
      if (session == null) return null;
      final idPenduduk = session['id_penduduk'];
      if (idPenduduk == null) return null;
      return await pendudukRepo.getPendudukById(idPenduduk);
    } catch (_) {
      return null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    rememberLogin.value = _session.rememberLogin;
    isBiometricEnabled.value = _session.biometricEnabled;
    isFingerprintEnabled.value = _session.fingerprintEnabled;
    isFaceEnabled.value = _session.faceEnabled;

    final available = await _biometric.isAvailable();
    isBiometricAvailable.value = available;

    if (available) {
      final types = await _biometric.getAvailableTypes();
      biometricTypes.value = types;
      hasFingerprint.value = types.contains(bio.AppBiometricType.fingerprint);
      hasFace.value = types.contains(bio.AppBiometricType.face);

      final primary = await _biometric.getPrimaryType();
      biometricLabel.value = _biometric.getTypeLabel(primary);

      biometricSubtitle.value = isBiometricEnabled.value
          ? 'Aktif — login cepat tanpa password'
          : 'Login cepat tanpa password';
    } else {
      biometricSubtitle.value = 'Tidak didukung perangkat ini';
    }
  }

  Future<void> toggleBiometric(bool value) async {
    if (!isBiometricAvailable.value) return;

    if (value) {
      final result = await _biometric.authenticate(
        reason: 'Aktifkan login dengan ${biometricLabel.value}',
      );
      if (!result.success) {
        Get.snackbar(
          'Gagal',
          result.errorMessage ?? 'Verifikasi gagal',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      await _session.setBiometricEnabled(true);
      isBiometricEnabled.value = true;
      biometricSubtitle.value = 'Aktif — login cepat tanpa password';
      _success('${biometricLabel.value} berhasil diaktifkan');
    } else {
      await _session.setBiometricEnabled(false);
      isBiometricEnabled.value = false;
      biometricSubtitle.value = 'Login cepat tanpa password';
      Get.snackbar(
        'Info',
        '${biometricLabel.value} dinonaktifkan',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> toggleFingerprint(bool value) async {
    final result = await _biometric.authenticate(
      reason: 'Verifikasi untuk ${value ? "mengaktifkan" : "menonaktifkan"} Fingerprint',
    );
    if (!result.success) {
      Get.snackbar('Gagal', result.errorMessage ?? 'Verifikasi gagal',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isFingerprintEnabled.value = value;
    await _session.setFingerprintEnabled(value);
    final anyEnabled = value || isFaceEnabled.value;
    await _session.setBiometricEnabled(anyEnabled);
    isBiometricEnabled.value = anyEnabled;
    _success('Fingerprint ${value ? "diaktifkan" : "dinonaktifkan"}');
  }

  Future<void> toggleFace(bool value) async {
    final result = await _biometric.authenticate(
      reason: 'Verifikasi untuk ${value ? "mengaktifkan" : "menonaktifkan"} Face ID',
    );
    if (!result.success) {
      Get.snackbar('Gagal', result.errorMessage ?? 'Verifikasi gagal',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isFaceEnabled.value = value;
    await _session.setFaceEnabled(value);
    final anyEnabled = value || isFingerprintEnabled.value;
    await _session.setBiometricEnabled(anyEnabled);
    isBiometricEnabled.value = anyEnabled;
    _success('Face ID ${value ? "diaktifkan" : "dinonaktifkan"}');
  }

  Future<void> toggleRememberLogin(bool value) async {
    rememberLogin.value = value;
    await _session.setRememberLogin(value);
  }

  Future<void> changePassword({required bool requireOldPassword}) async {
    final p = await getPenduduk();
    if (p == null) {
      _error('Data pengguna tidak ditemukan');
      return;
    }

    final oldPwd = oldPasswordCtrl.text.trim();
    final newPwd = newPasswordCtrl.text.trim();
    final confirm = confirmPasswordCtrl.text.trim();

    if ((requireOldPassword && oldPwd.isEmpty) ||
        newPwd.isEmpty ||
        confirm.isEmpty) {
      _error('Semua field wajib diisi');
      return;
    }
    if (requireOldPassword && p.password != null && p.password != oldPwd) {
      _error('Password lama tidak cocok');
      return;
    }
    if (newPwd.length < 6) {
      _error('Password minimal 6 karakter');
      return;
    }
    if (newPwd != confirm) {
      _error('Konfirmasi password tidak sama');
      return;
    }

    try {
      isSubmitting.value = true;
      final result = await pendudukRepo.updatePendudukPassword(
        p.idPenduduk!,
        newPwd,
      );

      if (result['success'] == true) {
        final updated = result['penduduk'] as PendudukModel;
        if (Get.isRegistered<PendudukModel>()) {
          Get.delete<PendudukModel>(force: true);
        }
        Get.put(updated, permanent: true);
        _resetForm();
        Get.back();
        _success('Password berhasil diperbarui');
      } else {
        _error(result['message'] ?? 'Terjadi kesalahan');
      }
    } catch (e) {
      _error(e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  void _resetForm() {
    oldPasswordCtrl.clear();
    newPasswordCtrl.clear();
    confirmPasswordCtrl.clear();
    showOld.value = false;
    showNew.value = false;
    showConfirm.value = false;
  }

  void _success(String msg) => Get.snackbar(
        'Berhasil', msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF43A047),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );

  void _error(String msg) => Get.snackbar(
        'Gagal', msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );

  @override
  void onClose() {
    oldPasswordCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}