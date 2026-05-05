import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/penduduk_repository.dart';

class AdminProfileController extends GetxController {
  final PendudukRepository pendudukRepo;
  AdminProfileController({required this.pendudukRepo});

  final oldPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  var isSubmitting = false.obs;

  final pendudukRx = Rxn<PendudukModel>();

  PendudukModel? get penduduk => pendudukRx.value;

  PenggunaModel? get pengguna {
    try {
      return Get.find<PenggunaModel>();
    } catch (_) {
      return null;
    }
  }

  String get namaAdmin => penduduk?.nama ?? pengguna?.username ?? 'Admin';

  @override
  void onInit() {
    super.onInit();
    loadAdminData();
  }

  Future<void> loadAdminData() async {
    try {
      if (Get.isRegistered<PendudukModel>()) {
        pendudukRx.value = Get.find<PendudukModel>();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> changePassword() async {
    final newPassword = newPasswordCtrl.text.trim();
    final confirmPassword = confirmPasswordCtrl.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar(
        'Gagal',
        'Semua field password wajib diisi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (penduduk == null) {
      Get.snackbar(
        'Gagal',
        'Data admin tidak ditemukan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (newPassword.length < 6) {
      Get.snackbar(
        'Gagal',
        'Password baru minimal 6 karakter',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      Get.snackbar(
        'Gagal',
        'Konfirmasi password baru tidak sama',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    try {
      isSubmitting.value = true;

      final updatedPenduduk = penduduk!.copyWith(password: newPassword);

      await pendudukRepo.updatePenduduk(updatedPenduduk);

      pendudukRx.value = updatedPenduduk;

      oldPasswordCtrl.clear();
      newPasswordCtrl.clear();
      confirmPasswordCtrl.clear();

      Get.back();

      Get.snackbar(
        'Berhasil',
        'Password berhasil diganti',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF43A047),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    oldPasswordCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}
