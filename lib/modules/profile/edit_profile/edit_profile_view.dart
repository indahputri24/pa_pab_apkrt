
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/gradient_button.dart';
import 'edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  static const _maxWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Edit Profil',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
        backgroundColor: AppColors.surfaceContainerLowest.withOpacity(0.95),
        actions: [
          if (controller.isAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Admin',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!controller.isAdmin) const _WargaInfoBanner(),
                if (!controller.isAdmin) const SizedBox(height: 16),

                // ═══ DATA UTAMA ═══
                _SectionLabel('Data Utama'),
                const SizedBox(height: 12),

                _LabeledField(
                  label: 'Nama Lengkap',
                  child: _modernTextField(
                    controller: controller.namaCtrl,
                    hint: 'Masukkan nama lengkap',
                    icon: Icons.person_rounded,
                    enabled: controller.canEditNama,
                  ),
                  isLocked: !controller.canEditNama,
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'NIK',
                  child: _modernTextField(
                    controller: controller.nikCtrl,
                    hint: '16 digit NIK',
                    icon: Icons.badge_rounded,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    enabled: controller.canEditNik,
                  ),
                  isLocked: !controller.canEditNik,
                ),
                const SizedBox(height: 14),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _LabeledField(
                        label: 'Tempat Lahir',
                        child: _modernTextField(
                          controller: controller.tempatLahirCtrl,
                          hint: 'Kota lahir',
                          icon: Icons.location_on_rounded,
                          enabled: controller.canEditTempatLahir,
                        ),
                        isLocked: !controller.canEditTempatLahir,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LabeledField(
                        label: 'Tanggal Lahir',
                        child: GestureDetector(
                          onTap: controller.canEditTanggalLahir
                              ? () => controller.pickTanggalLahir(context)
                              : null,
                          child: AbsorbPointer(
                            child: _modernTextField(
                              controller: controller.tanggalLahirCtrl,
                              hint: 'DD/MM/YYYY',
                              icon: Icons.calendar_today_rounded,
                              enabled: controller.canEditTanggalLahir,
                              readOnly: true,
                            ),
                          ),
                        ),
                        isLocked: !controller.canEditTanggalLahir,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Jenis Kelamin',
                  child: Obx(() => _modernDropdown<String>(
                        value: controller.jenisKelaminRx.value,
                        items: EditProfileController.jenisKelaminOptions,
                        hint: 'Pilih jenis kelamin',
                        icon: Icons.wc_rounded,
                        enabled: controller.canEditJenisKelamin,
                        onChanged: (v) =>
                            controller.jenisKelaminRx.value = v,
                      )),
                  isLocked: !controller.canEditJenisKelamin,
                ),

                const SizedBox(height: 28),

                // ═══ DATA TAMBAHAN (semua bisa edit) ═══
                _SectionLabel('Data Tambahan'),
                const SizedBox(height: 12),

                _LabeledField(
                  label: 'Agama',
                  child: Obx(() => _modernDropdown<String>(
                        value: controller.agamaRx.value,
                        items: EditProfileController.agamaOptions,
                        hint: 'Pilih agama',
                        icon: Icons.mosque_rounded,
                        enabled: true,
                        onChanged: (v) => controller.agamaRx.value = v,
                      )),
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Status Perkawinan',
                  child: Obx(() => _modernDropdown<String>(
                        value: controller.statusPerkawinanRx.value,
                        items:
                            EditProfileController.statusPerkawinanOptions,
                        hint: 'Pilih status',
                        icon: Icons.favorite_rounded,
                        enabled: true,
                        onChanged: (v) =>
                            controller.statusPerkawinanRx.value = v,
                      )),
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Golongan Darah',
                  child: Obx(() => _modernDropdown<String>(
                        value: controller.golonganDarahRx.value,
                        items: EditProfileController.golonganDarahOptions,
                        hint: 'Pilih golongan darah',
                        icon: Icons.bloodtype_rounded,
                        enabled: controller.canEditGolonganDarah,
                        onChanged: (v) =>
                            controller.golonganDarahRx.value = v,
                      )),
                  isLocked: !controller.canEditGolonganDarah,
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Pekerjaan',
                  child: _modernTextField(
                    controller: controller.pekerjaanCtrl,
                    hint: 'Pekerjaan saat ini',
                    icon: Icons.work_rounded,
                    enabled: true,
                  ),
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Nomor Telepon',
                  child: _modernTextField(
                    controller: controller.teleponCtrl,
                    hint: '08xxxxxxxxxx',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    enabled: true,
                  ),
                ),
                const SizedBox(height: 14),

                _LabeledField(
                  label: 'Alamat',
                  child: _modernTextField(
                    controller: controller.alamatCtrl,
                    hint: 'Alamat tempat tinggal',
                    icon: Icons.home_rounded,
                    maxLines: 3,
                    enabled: true,
                  ),
                ),

                const SizedBox(height: 32),
                Obx(() => GradientButton(
                      label: 'Simpan Perubahan',
                      icon: Icons.save_rounded,
                      isLoading: controller.isSubmitting.value,
                      onPressed: controller.simpan,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _modernTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool enabled = true,
    bool readOnly = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: enabled ? AppColors.onSurface : AppColors.outline,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.outline,
        ),
        prefixIcon: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.outline,
          size: 20,
        ),
        counterText: '',
        filled: true,
        fillColor: enabled
            ? AppColors.surfaceContainerLowest
            : AppColors.surfaceContainerLow.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _modernDropdown<T>({
    required T? value,
    required List<T> items,
    required String hint,
    required IconData icon,
    required bool enabled,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items
          .map(
            (e) => DropdownMenuItem<T>(
              value: e,
              child: Text(
                e.toString(),
                style: GoogleFonts.inter(fontSize: 14),
              ),
            ),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: enabled ? AppColors.primary : AppColors.outline,
      ),
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.outline,
        ),
        prefixIcon: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.outline,
          size: 20,
        ),
        filled: true,
        fillColor: enabled
            ? AppColors.surfaceContainerLowest
            : AppColors.surfaceContainerLow.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ─── Reusable widgets ───
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppColors.secondary,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool isLocked;

  const _LabeledField({
    required this.label,
    required this.child,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Row(
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              if (isLocked) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.lock_rounded,
                  size: 12,
                  color: AppColors.outline,
                ),
                const SizedBox(width: 4),
                Text(
                  'Hanya admin',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.outline,
                  ),
                ),
              ],
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _WargaInfoBanner extends StatelessWidget {
  const _WargaInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Beberapa data tidak dapat diubah',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'NIK, tempat & tanggal lahir, serta jenis kelamin '
                  'hanya dapat diubah oleh admin RT. Hubungi admin '
                  'jika ada kesalahan data.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.onSurface.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}