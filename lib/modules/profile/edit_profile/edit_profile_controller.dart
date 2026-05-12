
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/services/session_service.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/penduduk_repository.dart';

class EditProfileController extends GetxController {
  final PendudukRepository pendudukRepo;
  EditProfileController({required this.pendudukRepo});

  final _session = SessionService();
  bool get isAdmin => _session.isAdmin;

  // ── Field controllers (semua field) ──
  final namaCtrl = TextEditingController();
  final nikCtrl = TextEditingController();
  final tempatLahirCtrl = TextEditingController();
  final tanggalLahirCtrl = TextEditingController();
  final pekerjaanCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final teleponCtrl = TextEditingController();

  // ── Reactive dropdown values ──
  final jenisKelaminRx = RxnString();
  final agamaRx = RxnString();
  final statusPerkawinanRx = RxnString();
  final golonganDarahRx = RxnString();

  // ── Tanggal lahir picker ──
  final tanggalLahirRx = Rxn<DateTime>();

  final isSubmitting = false.obs;

  // ── Dropdown options ──
  static const jenisKelaminOptions = ['Laki-laki', 'Perempuan'];
  static const agamaOptions = [
    'Islam',
    'Kristen',
    'Katolik',
    'Hindu',
    'Buddha',
    'Konghucu',
  ];
  static const statusPerkawinanOptions = [
    'Belum Kawin',
    'Kawin',
    'Cerai Hidup',
    'Cerai Mati',
  ];
  static const golonganDarahOptions = ['A', 'B', 'AB', 'O', '-'];

  PendudukModel? _penduduk;
  PendudukModel? get penduduk => _penduduk;

  @override
  void onInit() {
    super.onInit();

    if (Get.isRegistered<PendudukModel>()) {
      _penduduk = Get.find<PendudukModel>();
    }

    _populateForm();
  }

  void _populateForm() {
    final p = penduduk;
    if (p == null) return;

    namaCtrl.text = p.nama ?? '';
    nikCtrl.text = p.nik ?? '';
    tempatLahirCtrl.text = p.tempatLahir ?? '';
    pekerjaanCtrl.text = p.pekerjaan ?? '';
    alamatCtrl.text = p.alamat ?? '';
    teleponCtrl.text = p.nomorTelepon ?? '';

    if (p.tanggalLahir != null) {
      tanggalLahirRx.value = p.tanggalLahir;
      tanggalLahirCtrl.text =
          DateFormat('dd/MM/yyyy').format(p.tanggalLahir!);
    }

    if (jenisKelaminOptions.contains(p.jenisKelamin)) {
      jenisKelaminRx.value = p.jenisKelamin;
    }
    if (agamaOptions.contains(p.agama)) {
      agamaRx.value = p.agama;
    }
    if (statusPerkawinanOptions.contains(p.statusPerkawinan)) {
      statusPerkawinanRx.value = p.statusPerkawinan;
    }
    if (golonganDarahOptions.contains(p.golonganDarah)) {
      golonganDarahRx.value = p.golonganDarah;
    }
  }

  // ════════════════════════════════════════════════════
  // PERMISSION HELPERS
  // ════════════════════════════════════════════════════
  /// Field yang HANYA bisa diedit admin
  bool get canEditNik => isAdmin;
  bool get canEditNama => isAdmin;
  bool get canEditTempatLahir => isAdmin;
  bool get canEditTanggalLahir => isAdmin;
  bool get canEditJenisKelamin => isAdmin;
  bool get canEditGolonganDarah => isAdmin;

  /// Field yang BISA diedit semua user (admin + warga)
  bool get canEditAlamat => true;
  bool get canEditPekerjaan => true;
  bool get canEditAgama => true;
  bool get canEditTelepon => true;
  bool get canEditStatusPerkawinan => true;

  // ════════════════════════════════════════════════════
  // ACTIONS
  // ════════════════════════════════════════════════════
  Future<void> pickTanggalLahir(BuildContext context) async {
    if (!canEditTanggalLahir) return;

    final initial = tanggalLahirRx.value ?? DateTime(1990);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      tanggalLahirRx.value = picked;
      tanggalLahirCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Future<void> simpan() async {
    final p = penduduk;
    if (p == null) return;

    // Validasi
    if (namaCtrl.text.trim().isEmpty) {
      _error('Nama tidak boleh kosong');
      return;
    }

    if (canEditNik && nikCtrl.text.trim().length != 16) {
      _error('NIK harus 16 digit');
      return;
    }

    try {
      isSubmitting.value = true;

      // Build update — hanya field yang boleh diedit yang ikut
      final updated = p.copyWith(
        // Field umum (selalu boleh)
        alamat: _trimOrNull(alamatCtrl.text),
        pekerjaan: _trimOrNull(pekerjaanCtrl.text),
        agama: agamaRx.value,
        nomorTelepon: _trimOrNull(teleponCtrl.text),
        statusPerkawinan: statusPerkawinanRx.value,

        // Field admin-only — kalau warga, tidak ikut diupdate
        nama: canEditNama ? namaCtrl.text.trim() : p.nama,
        nik: canEditNik ? nikCtrl.text.trim() : p.nik,
        tempatLahir:
            canEditTempatLahir ? _trimOrNull(tempatLahirCtrl.text) : p.tempatLahir,
        tanggalLahir:
            canEditTanggalLahir ? tanggalLahirRx.value : p.tanggalLahir,
        jenisKelamin: canEditJenisKelamin ? jenisKelaminRx.value : p.jenisKelamin,
        golonganDarah:
            canEditGolonganDarah ? golonganDarahRx.value : p.golonganDarah,
      );

      final result = await pendudukRepo.updatePenduduk(updated);

      if (result['success'] == true) {
        // Update global instance
        if (Get.isRegistered<PendudukModel>()) {
          Get.delete<PendudukModel>(force: true);
        }
        Get.put(updated, permanent: true);

        Get.back();
        Get.snackbar(
          'Berhasil',
          'Profil berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF43A047),
          colorText: Colors.white,
        );
      } else {
        _error(result['message'] ?? 'Terjadi kesalahan');
      }
    } catch (e) {
      _error(e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _trimOrNull(String text) {
    final t = text.trim();
    return t.isEmpty ? null : t;
  }

  void _error(String msg) {
    Get.snackbar(
      'Gagal',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFE53935),
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    namaCtrl.dispose();
    nikCtrl.dispose();
    tempatLahirCtrl.dispose();
    tanggalLahirCtrl.dispose();
    pekerjaanCtrl.dispose();
    alamatCtrl.dispose();
    teleponCtrl.dispose();
    super.onClose();
  }
}