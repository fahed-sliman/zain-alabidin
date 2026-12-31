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
  String? _selectedTeacherId;
  List<String> _teacherIds = const <String>[];
  Map<String, String> _teacherLabels = const <String, String>{};
  bool _isSaving = false;
  late final String _initialName;
  String? _initialTeacherId;

  @override
  void initState() {
    super.initState();
    _initialName = widget.halaqah.name.trim();
    _nameController = TextEditingController(text: widget.halaqah.name);
    _selectedTeacherId = widget.halaqah.teacherId.trim().isEmpty
        ? null
        : widget.halaqah.teacherId.trim();
    _initialTeacherId = _selectedTeacherId;
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    try {
      final teachers = await getIt<AdminTeachersRepository>().fetchTeachers();
      if (!mounted) return;
      final active = teachers
          .where((teacher) => teacher.isActive && teacher.hasId)
          .toList();
      final ids = active.map((teacher) => teacher.id).toList();
      final labels = <String, String>{
        for (final teacher in active) teacher.id: teacher.name,
      };
      final currentId = _selectedTeacherId;
      if (currentId != null && !ids.contains(currentId)) {
        ids.insert(0, currentId);
        labels[currentId] = widget.halaqah.teacherName.trim().isEmpty
            ? currentId
            : widget.halaqah.teacherName.trim();
      }
      setState(() {
        _teacherIds = ids;
        _teacherLabels = labels;
        _selectedTeacherId ??= ids.isEmpty ? null : ids.first;
      });
    } on AppException catch (_) {
      // Keep the circle's existing teacher as the only selectable value.
      if (widget.halaqah.hasTeacherId) {
        setState(() {
          _teacherIds = [widget.halaqah.teacherId.trim()];
          _teacherLabels = {
            widget.halaqah.teacherId.trim(): widget.halaqah.teacherName.trim(),
          };
        });
      }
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
    final teacherId = int.tryParse(_selectedTeacherId?.trim() ?? '');
    if (teacherId == null) {
      AppSnackbar.showError(context, AppStrings.adminHalaqahTeacherRequired);
      return;
    }
    final name = _nameController.text.trim();
    final nameChanged = name != _initialName;
    final teacherChanged = teacherId.toString() !=
        (_initialTeacherId?.trim() ?? '');
    if (!nameChanged && !teacherChanged) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateCircle(
        widget.halaqah.id,
        name: nameChanged ? name : null,
        teacherId: teacherChanged ? teacherId : null,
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
