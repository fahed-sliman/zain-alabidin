import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_teachers_repository.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminEditHalaqahScreen extends StatefulWidget {
  final AdminHalaqah halaqah;

  const AdminEditHalaqahScreen({
    super.key,
    required this.halaqah,
  });

  @override
  State<AdminEditHalaqahScreen> createState() => _AdminEditHalaqahScreenState();
}

class _AdminEditHalaqahScreenState extends State<AdminEditHalaqahScreen> {
  late final TextEditingController _nameController;
  String? _selectedTeacher;
  List<String> _teacherNames = const <String>[];
  bool _isSaving = false;
  late final String _initialName;
  String? _initialTeacher;

  @override
  void initState() {
    super.initState();
    _initialName = widget.halaqah.name.trim();
    _nameController = TextEditingController(text: widget.halaqah.name);
    _selectedTeacher = widget.halaqah.teacherName.trim().isEmpty
        ? null
        : widget.halaqah.teacherName.trim();
    _initialTeacher = _selectedTeacher;
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    try {
      final teachers = await getIt<AdminTeachersRepository>().fetchTeachers();
      if (!mounted) return;
      setState(() {
        final names = teachers.map((teacher) => teacher.name).toList();
        if (_selectedTeacher != null && !names.contains(_selectedTeacher)) {
          names.insert(0, _selectedTeacher!);
        }
        _teacherNames = names;
        _selectedTeacher ??= names.isEmpty ? null : names.first;
      });
    } on AppException catch (_) {
      // Keep the circle's existing teacher as the only selectable value.
    } finally {
      // Capture the loaded selection so an untouched form never calls the API.
      _initialTeacher = _selectedTeacher;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveHalaqah() async {
    if (!widget.halaqah.hasId) {
      AppSnackbar.showError(context, AppStrings.adminMissingId);
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminHalaqahNameRequired);
      return;
    }
    if (_selectedTeacher == null || _selectedTeacher!.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminHalaqahTeacherRequired);
      return;
    }
    final name = _nameController.text.trim();
    final teacher = _selectedTeacher!.trim();
    final changed = name != _initialName ||
        teacher != (_initialTeacher?.trim() ?? '');
    if (!changed) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateCircle(
        widget.halaqah.id,
        name: name,
        teacherName: teacher,
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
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
      title: AppStrings.adminEditHalaqah,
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
                label: AppStrings.adminActionSave,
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
