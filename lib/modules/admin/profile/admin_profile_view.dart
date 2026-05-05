import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import 'admin_profile_controller.dart';
import '../../../core/widgets/gradient_button.dart';

class AdminProfileView extends GetView<AdminProfileController> {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final penduduk = controller.penduduk;
    final tanggalLahir = penduduk?.tanggalLahir;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Profil Admin',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.surfaceContainerLowest.withOpacity(0.95),
        elevation: 0,
        automaticallyImplyLeading: true,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        isAdmin: true,
        onTap: AppRoutes.navigateAdminBottomNav,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // ── Avatar ─────────────────────────────
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.primaryFixed,
                    child: Icon(
                      Icons.manage_accounts_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    penduduk?.nama ?? 'Nama Tidak Diketahui',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    penduduk?.nik ?? '-',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildSectionTitle('Data Kependudukan'),
            const SizedBox(height: 12),

            _buildReadOnlyField('NIK', penduduk?.nik ?? '-'),
            _buildReadOnlyField('Nama', penduduk?.nama ?? '-'),
            _buildReadOnlyField('Tempat Lahir', penduduk?.tempatLahir ?? '-'),
            _buildReadOnlyField(
              'Tanggal Lahir',
              tanggalLahir != null
                  ? '${tanggalLahir.day.toString().padLeft(2, '0')}/${tanggalLahir.month.toString().padLeft(2, '0')}/${tanggalLahir.year}'
                  : '-',
            ),
            _buildReadOnlyField('Jenis Kelamin', penduduk?.jenisKelamin ?? '-'),
            _buildReadOnlyField(
              'Status Perkawinan',
              penduduk?.statusPerkawinan ?? '-',
            ),
            _buildReadOnlyField('Agama', penduduk?.agama ?? '-'),
            _buildReadOnlyField(
              'Golongan Darah',
              penduduk?.golonganDarah ?? '-',
            ),
            _buildReadOnlyField('Pekerjaan', penduduk?.pekerjaan ?? '-'),
            _buildReadOnlyField(
              'Password',
              penduduk?.password != null ? '••••••••' : '-',
            ),

            const SizedBox(height: 28),

            Center(
              child: Obx(
                () => GradientButton(
                  label: 'Ganti Password',
                  icon: Icons.lock_reset_rounded,
                  isLoading: controller.isSubmitting.value,
                  onPressed: () => _showChangePasswordDialog(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
      ),
    ),
  );

  Widget _buildReadOnlyField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          ),
          child: Text(
            value,
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
          ),
        ),
      ],
    ),
  );

  void _showChangePasswordDialog(BuildContext context) {
    final showOldPassword = false.obs;
    final showNewPassword = false.obs;
    final showConfirmPassword = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ganti Password',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              Obx(
                () => TextField(
                  controller: controller.newPasswordCtrl,
                  obscureText: !showNewPassword.value,
                  decoration: InputDecoration(
                    labelText: 'Password Baru',
                    suffixIcon: IconButton(
                      icon: Icon(
                        showNewPassword.value
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                      ),
                      onPressed: () {
                        showNewPassword.value = !showNewPassword.value;
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Obx(
                () => TextField(
                  controller: controller.confirmPasswordCtrl,
                  obscureText: !showConfirmPassword.value,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password Baru',
                    suffixIcon: IconButton(
                      icon: Icon(
                        showConfirmPassword.value
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                      ),
                      onPressed: () {
                        showConfirmPassword.value = !showConfirmPassword.value;
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: OutlinedButton(
                        onPressed: Get.back,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: GradientButton(
                        label: 'Simpan',
                        isLoading: controller.isSubmitting.value,
                        onPressed: controller.changePassword,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
