import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_form_action_button.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';

class AdminCreateCourseScreen extends StatefulWidget {
  const AdminCreateCourseScreen({super.key});

  @override
  State<AdminCreateCourseScreen> createState() =>
      _AdminCreateCourseScreenState();
}

class _AdminCreateCourseScreenState extends State<AdminCreateCourseScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedType = AppStrings.adminCourseQuran;
  String _selectedDays = 'الأحد - الثلاثاء - الخميس';

  final List<String> _daysOptions = const [
    'الأحد - الثلاثاء - الخميس',
    'السبت - الإثنين - الأربعاء',
    'الجمعة والسبت',
    'يومياً',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminCourseNameRequired)),
      );
      return;
    }

    try {
      await getIt<AdminWriteRepository>().createCourse(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        type: _selectedType,
        scheduleType: _selectedDays,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminSavedSuccess)),
      );
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminCreateCourse,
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
                    AppStrings.adminCourseInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  Text(
                    AppStrings.adminCourseType,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.p4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkInputBackground
                          : AppColors.adminInputBg,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    ),
                    child: Row(
                      children: [
                        _buildTypeTab(
                          AppStrings.adminCourseQuran,
                          _selectedType == AppStrings.adminCourseQuran,
                        ),
                        _buildTypeTab(
                          AppStrings.adminCourseScientific,
                          _selectedType == AppStrings.adminCourseScientific,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminCourseName,
                    hint: 'أدخل اسم الدورة',
                    controller: _nameController,
                  ),
                  AdminTextField(
                    label: AppStrings.adminCourseDesc,
                    hint: 'أدخل وصف الدورة وملاحظاتها',
                    controller: _descController,
                    maxLines: 3,
                  ),
                  AdminSelectField(
                    label: AppStrings.adminCourseDays,
                    value: _selectedDays,
                    options: _daysOptions,
                    onChanged: (val) => setState(() => _selectedDays = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            AdminFormActionButton(
              label: AppStrings.adminCreateCourse,
              icon: Icons.save_rounded,
              onPressed: _saveCourse,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeTab(String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = label),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.adminGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
