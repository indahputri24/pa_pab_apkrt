
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/routes/app_routes.dart';
import '../../core/services/session_service.dart';
import '../../data/models/models.dart';
import '../../data/providers/storage_provider.dart';
import '../../data/repositories/penduduk_repository.dart';

class ProfileController extends GetxController {
  final PendudukRepository pendudukRepo;
  ProfileController({required this.pendudukRepo});

  final _session = SessionService();
  final _storage = StorageProvider();
  final _picker = ImagePicker();

  final pendudukRx = Rxn<PendudukModel>();
  final photoFileRx = Rxn<File>();
  final isLoading = false.obs;
  final biometricEnabled = false.obs;

  PendudukModel? get penduduk => pendudukRx.value;
  bool get isAdmin => _session.isAdmin;
  String get displayName =>
      penduduk?.nama ?? _session.loggedUser?['nama']?.toString() ?? 'User';
  String get displayNik => penduduk?.nik ?? '-';
  String get roleLabel => isAdmin ? 'Administrator' : 'Warga';

  @override
  void onInit() {
    super.onInit();
    _loadFromGet();
    _loadCachedPhoto();
    biometricEnabled.value =
    _session.biometricEnabled;
  }

  void _loadFromGet() {
    if (Get.isRegistered<PendudukModel>()) {
      pendudukRx.value = Get.find<PendudukModel>();
    }
  }

  Future<void> _loadCachedPhoto() async {
    if (kIsWeb) return;
    final id = penduduk?.idPenduduk;
    if (id == null) return;
    final path = _storage.read<String>('profile_photo_$id');
    if (path == null) return;
    try {
      final f = File(path);
      if (f.existsSync()) photoFileRx.value = f;
    } catch (_) {}
  }

  Future<void> refresh() async {
    final id = penduduk?.idPenduduk;
    if (id == null) return;
    isLoading.value = true;
    try {
      final fresh = await pendudukRepo.getPendudukById(id);
      if (fresh != null) {
        if (Get.isRegistered<PendudukModel>()) {
          Get.delete<PendudukModel>(force: true);
        }
        Get.put(fresh, permanent: true);
        pendudukRx.value = fresh;
      }
    } catch (_) {} finally {
      isLoading.value = false;
    }
  }

  // ── Foto ──
  Future<void> pickFromCamera() => _pickPhoto(ImageSource.camera);
  Future<void> pickFromGallery() => _pickPhoto(ImageSource.gallery);

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 800,
      );
      if (picked == null) return;

      if (!kIsWeb) {
        photoFileRx.value = File(picked.path);
        final id = penduduk?.idPenduduk;
        if (id != null) {
          await _storage.write('profile_photo_$id', picked.path);
        }
      }
      Get.snackbar('Berhasil', 'Foto profil diperbarui',
          snackPosition: SnackPosition.BOTTOM);
    } catch (_) {
      Get.snackbar('Gagal', 'Tidak bisa memuat foto',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> toggleBiometric() async {
    biometricEnabled.toggle();

    await _session.setBiometricEnabled(
      biometricEnabled.value,
    );

    Get.snackbar(
      'Biometrik',
      biometricEnabled.value
          ? 'Login biometrik diaktifkan'
          : 'Login biometrik dinonaktifkan',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
  
  // ── Navigation ──
  void goToEditProfile() => Get.toNamed(AppRoutes.editProfile);
  void goToSecurity() => Get.toNamed(AppRoutes.security);
  void goToNotificationSettings() => Get.toNamed(
        isAdmin ? AppRoutes.adminNotification : AppRoutes.wargaNotification,
      );
  void goToManageResidents() => Get.toNamed(AppRoutes.adminResidents);
  void goToManageAnnouncement() => Get.toNamed(AppRoutes.adminAnnouncement);

  Future<void> logout() async {
    await _session.logout();
    if (Get.isRegistered<PendudukModel>()) {
      Get.delete<PendudukModel>(force: true);
    }
    Get.offAllNamed(AppRoutes.login);
  }
}
