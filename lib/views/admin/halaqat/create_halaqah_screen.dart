import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_teachers_repository.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';
import 'admin_halaqah_manage_screen.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminCreateHalaqahScreen extends StatefulWidget {
  /// Trusted context from the previous page — never read from a circle row.
  final String courseId;
  final String courseName;

  const AdminCreateHalaqahScreen({
    super.key,
    required this.courseId,
    this.courseName = '',
  });

  @override
  State<AdminCreateHalaqahScreen> createState() =>
      _AdminCreateHalaqahScreenState();
}

class _AdminCreateHalaqahScreenState extends State<AdminCreateHalaqahScreen> {
  final _nameController = TextEditingController();
  String? _selectedTeacherId;
  List<String> _teacherIds = const <String>[];
  Map<String, String> _teacherLabels = const <String, String>{};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    try {
      final teachers = await getIt<AdminTeachersRepository>().fetchTeachers();
      if (!mounted) return;
      final active = teachers
          .where((teacher) => teacher.isActive && teacher.hasId)
          .toList();
      final nameCounts = <String, int>{};
      for (final teacher in active) {
        nameCounts[teacher.name] = (nameCounts[teacher.name] ?? 0) + 1;
      }
      setState(() {
        _teacherIds = active.map((teacher) => teacher.id).toList();
        _teacherLabels = {
          for (final teacher in active)
            teacher.id: (nameCounts[teacher.name] ?? 0) > 1 &&
                    teacher.email.trim().isNotEmpty
                ? '${teacher.name} — ${teacher.email}'
                : teacher.name,
        };
        if (_teacherIds.isNotEmpty) _selectedTeacherId = _teacherIds.first;
      });
    } on AppException catch (_) {
      // The form still renders; the teacher selector stays empty.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveHalaqah() async {
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminHalaqahNameRequired);
      return;
    }
    final teacherId = int.tryParse(_selectedTeacherId?.trim() ?? '');
    if (teacherId == null) {
      AppSnackbar.showError(context, AppStrings.adminHalaqahTeacherRequired);
      return;
    }
    if (widget.courseId.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminMissingCourseId);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final circle = await getIt<AdminWriteRepository>().createCircle(
        courseId: widget.courseId,
        name: _nameController.text.trim(),
        teacherId: teacherId,
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
      // The create response carries a trusted circle id, safe to use for
      // immediate navigation to management.
      if (circle.hasId) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => AdminHalaqahManageScreen(halaqah: circle),
          ),
        );
        return;
      }
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminCreateHalaqah,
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
                    AppStrings.adminHalaqahInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminHalaqahName,
                    hint: AppStrings.adminHalaqahNameHint,
                    controller: _nameController,
                  ),
                  AdminSelectField(
                    label: AppStrings.adminHalaqahTeacher,
                    value: _selectedTeacherId ?? '',
                    options: _teacherIds,
                    labels: _teacherLabels,
                    onChanged: (val) =>
                        setState(() => _selectedTeacherId = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            SizedBox(
              width: 200,
              child: AppButton(
                label: AppStrings.adminCreateHalaqah,
                icon: Icons.save_rounded,
                onPressed: _isSaving ? null : _saveHalaqah,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
