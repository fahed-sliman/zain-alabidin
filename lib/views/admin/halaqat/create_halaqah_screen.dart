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
  String? _selectedTeacher;
  List<String> _teacherNames = const <String>[];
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
      setState(() {
        _teacherNames = teachers.map((teacher) => teacher.name).toList();
        if (_teacherNames.isNotEmpty) _selectedTeacher = _teacherNames.first;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminHalaqahNameRequired)),
      );
      return;
    }
    if (_selectedTeacher == null || _selectedTeacher!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminHalaqahTeacherRequired)),
      );
      return;
    }
    if (widget.courseId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminMissingCourseId)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final circle = await getIt<AdminWriteRepository>().createCircle(
        courseId: widget.courseId,
        name: _nameController.text.trim(),
        teacherName: _selectedTeacher!.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminSavedSuccess)),
      );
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
                    value: _selectedTeacher ?? '',
                    options: _teacherNames,
                    onChanged: (val) => setState(() => _selectedTeacher = val),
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
