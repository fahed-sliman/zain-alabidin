import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_image_upload_area.dart';
import '../shared/widgets/admin_text_field.dart';

class AdminRegisterStudentScreen extends StatefulWidget {
  const AdminRegisterStudentScreen({super.key});

  @override
  State<AdminRegisterStudentScreen> createState() =>
      _AdminRegisterStudentScreenState();
}

class _AdminRegisterStudentScreenState
    extends State<AdminRegisterStudentScreen> {
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _guardianEmailController = TextEditingController();
  String? _imagePath;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _guardianNameController.dispose();
    _guardianEmailController.dispose();
    super.dispose();
  }

  String? _formatBirthDate() {
    final raw = _birthDateController.text.trim();
    if (raw.isEmpty) return null;
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso.toIso8601String();
    final parts = raw.split(RegExp(r'[/-]'));
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day).toIso8601String();
  }

  Future<void> _saveStudent() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminStudentNameRequired)),
      );
      return;
    }
    if (_guardianNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminGuardianInfo)),
      );
      return;
    }
    if (_guardianEmailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminTeacherEmailRequired)),
      );
      return;
    }
    final birthDate = _formatBirthDate();
    if (birthDate == null && _birthDateController.text.trim().isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminInvalidDate)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().createStudent(
        name: _nameController.text.trim(),
        dateOfBirth: birthDate,
        parentName: _guardianNameController.text.trim(),
        email: _guardianEmailController.text.trim(),
        imagePath: _imagePath,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminSavedSuccess)),
      );
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.failure.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminRegisterStudent,
      onBack: () => Navigator.of(context).pop(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminStudentInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminStudentFullName,
                    hint: 'أدخل اسم الطالب الكامل',
                    controller: _nameController,
                  ),
                  AdminTextField(
                    label: AppStrings.adminStudentBirthDate,
                    hint: 'مثال: 17/9/2010',
                    controller: _birthDateController,
                  ),
                  AdminImageUploadArea(
                    label: AppStrings.adminStudentPhoto,
                    selectedPath: _imagePath,
                    onChanged: (p) => setState(() => _imagePath = p),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminGuardianInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminGuardianName,
                    hint: 'أدخل اسم ولي الأمر',
                    controller: _guardianNameController,
                  ),
                  AdminTextField(
                    label: AppStrings.emailLabel,
                    hint: 'guardian@example.com',
                    controller: _guardianEmailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            SizedBox(
              width: 200,
              child: AppButton(
                label: AppStrings.adminActionSave,
                icon: Icons.save_rounded,
                onPressed: _isSaving ? null : _saveStudent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
