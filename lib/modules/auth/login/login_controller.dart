
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/auth_repository.dart';

class LoginController extends GetxController {
  final AuthRepository authRepo;
  LoginController({required this.authRepo});

  final nikCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final tglLahirCtrl = TextEditingController();

  final _biometric = BiometricService();
  final _session = SessionService();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final biometricEnabled = false.obs;
  final biometricLabel = 'Biometrik'.obs;

  void togglePw() => isPasswordVisible.toggle();

  @override
  void onInit() {
    super.onInit();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    biometricEnabled.value = _session.biometricEnabled;
    if (biometricEnabled.value) {
      final type = await _biometric.getPrimaryType();
      biometricLabel.value = _biometric.getTypeLabel(type);
    }
  }

  // ════════════════════════════════════════════════════
  // LOGIN PASSWORD
  // ════════════════════════════════════════════════════
  Future<void> login() async {
    final nik = nikCtrl.text.trim();
    final password = passwordCtrl.text;
    final tglText = tglLahirCtrl.text.trim();

    if (nik.isEmpty || password.isEmpty || tglText.isEmpty) {
      _showError('Semua field wajib diisi');
      return;
    }

    DateTime? tanggalLahir;
    try {
      tanggalLahir = DateFormat('dd/MM/yyyy').parseStrict(tglText);
    } catch (_) {
      _showError('Format tanggal harus DD/MM/YYYY');
      return;
    }

    isLoading.value = true;
    try {
      final result = await authRepo.login(nik, password, tanggalLahir);

      if (result['success'] == true) {
        final penduduk = result['penduduk'] as PendudukModel;
        final isAdmin = result['isAdmin'] as bool;

        // Inject ke GetX permanent
        if (Get.isRegistered<PendudukModel>()) {
          Get.delete<PendudukModel>(force: true);
        }
        Get.put(penduduk, permanent: true);

        // Save session
        await _session.saveLoggedUser(
          nik: penduduk.nik ?? '',
          nama: penduduk.nama ?? '',
          isAdmin: isAdmin,
          idPenduduk: penduduk.idPenduduk,
          fotoUrl: penduduk.fotoUrl,
        );

        Get.offAllNamed(
          isAdmin ? AppRoutes.adminDashboard : AppRoutes.wargaDashboard,
        );
      } else {
        _showError(result['message'] ?? 'Terjadi kesalahan');
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ════════════════════════════════════════════════════
  // LOGIN BIOMETRIC
  // ════════════════════════════════════════════════════
  Future<void> loginWithBiometric() async {
    if (!_session.biometricEnabled) {
      _showError('Login biometrik belum diaktifkan');
      return;
    }

    final available = await _biometric.isAvailable();
    if (!available) {
      _showError('Perangkat tidak mendukung biometrik');
      return;
    }

    final result = await _biometric.authenticate(
      reason: 'Login dengan ${biometricLabel.value}',
    );

    if (!result.success) {
      _showError(result.errorMessage ?? 'Verifikasi gagal');
      return;
    }

    final session = _session.loggedUser;
    if (session == null) {
      _showError('Sesi login tidak ditemukan. Silakan login manual dulu.');
      return;
    }

    try {
      final nik = session['nik'];

      // AMBIL DATA USER LAGI
      final penduduk = await authRepo.getPendudukByNik(nik);

      if (penduduk == null) {
        _showError('Data penduduk tidak ditemukan');
        return;
      }

      // Inject ulang ke GetX
      if (Get.isRegistered<PendudukModel>()) {
        Get.delete<PendudukModel>(force: true);
      }

      Get.put<PendudukModel>(
        penduduk,
        permanent: true,
      );

      final isAdmin = session['is_admin'] == true;

      Get.offAllNamed(
        isAdmin
            ? AppRoutes.adminDashboard
            : AppRoutes.wargaDashboard,
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String msg) {
    Get.snackbar(
      'Login',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    nikCtrl.dispose();
    passwordCtrl.dispose();
    tglLahirCtrl.dispose();
    super.onClose();
  }
}