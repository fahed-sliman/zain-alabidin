import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_course.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_form_action_button.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminEditCourseScreen extends StatefulWidget {
  final AdminCourse course;

  const AdminEditCourseScreen({super.key, required this.course});

  @override
  State<AdminEditCourseScreen> createState() => _AdminEditCourseScreenState();
}

class _AdminEditCourseScreenState extends State<AdminEditCourseScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late String _selectedType;
  late String _selectedDays;
  bool _isActive = true;
  late final String _initialName;
  late final String _initialDescription;
  late final String _initialType;
  late final String _initialDays;
  late final bool _initialActive;

  final List<String> _daysOptions = const [
    'الأحد - الثلاثاء - الخميس',
    'السبت - الإثنين - الأربعاء',
    'الجمعة والسبت',
    'يومياً',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.course.name);
    _descController = TextEditingController(text: widget.course.description);
    _isActive = widget.course.isActive;
    _selectedType = widget.course.isQuranCourse
        ? AppStrings.adminCourseQuran
        : AppStrings.adminCourseScientific;
    _selectedDays = widget.course.schedule.isNotEmpty
        ? widget.course.schedule
        : _daysOptions.first;
    if (!_daysOptions.contains(_selectedDays)) {
      _selectedDays = _daysOptions.first;
    }
    _initialName = widget.course.name.trim();
    _initialDescription = widget.course.description.trim();
    _initialType = _selectedType;
    _initialDays = _selectedDays;
    _initialActive = widget.course.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (!widget.course.hasId) {
      AppSnackbar.showError(context, AppStrings.adminMissingId);
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminCourseNameRequired);
      return;
    }
    final description = _descController.text.trim();
    final changed = name != _initialName ||
        description != _initialDescription ||
        _selectedType != _initialType ||
        _selectedDays != _initialDays ||
        _isActive != _initialActive;
    if (!changed) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    try {
      await getIt<AdminWriteRepository>().updateCourse(
        widget.course.id,
        name: name,
        description: description,
        type: _selectedType,
        scheduleType: _selectedDays,
        isActive: _isActive,
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminEditCourse,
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
                    controller: _nameController,
                  ),
                  AdminTextField(
                    label: AppStrings.adminCourseDesc,
                    controller: _descController,
                    maxLines: 3,
                  ),
                  AdminSelectField(
                    label: AppStrings.adminCourseDays,
                    value: _selectedDays,
                    options: _daysOptions,
                    onChanged: (val) => setState(() => _selectedDays = val),
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'نشطة',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                      ),
                      Switch(
                        value: _isActive,
                        activeTrackColor: AppColors.adminGreen,
                        onChanged: (val) => setState(() => _isActive = val),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            AdminFormActionButton(
              label: AppStrings.adminEditCourse,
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
