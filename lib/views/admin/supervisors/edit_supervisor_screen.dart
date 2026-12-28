import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_supervisor.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminEditSupervisorScreen extends StatefulWidget {
  final AdminSupervisor supervisor;

  const AdminEditSupervisorScreen({
    super.key,
    required this.supervisor,
  });

  @override
  State<AdminEditSupervisorScreen> createState() =>
      _AdminEditSupervisorScreenState();
}

class _AdminEditSupervisorScreenState extends State<AdminEditSupervisorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isSaving = false;
  bool _isActive = true;
  late final String _initialName;
  late final String _initialEmail;
  late final bool _initialActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.supervisor.name);
    _emailController = TextEditingController(text: widget.supervisor.email);
    _isActive = widget.supervisor.isActive;
    _initialName = widget.supervisor.name.trim();
    _initialEmail = widget.supervisor.email.trim();
    _initialActive = widget.supervisor.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveSupervisor() async {
    if (!widget.supervisor.hasId) {
      AppSnackbar.showError(context, AppStrings.adminMissingId);
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminSupervisorNameRequired);
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherEmailRequired);
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final changed = name != _initialName ||
        email != _initialEmail ||
        _isActive != _initialActive;
    if (!changed) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateSupervisor(
        widget.supervisor.id,
        name: name,
        email: email,
        isActive: _isActive,
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
      Navigator.of(context).pop(true);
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
      title: AppStrings.adminEditSupervisor,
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
                    AppStrings.adminSupervisorDetails,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminSupervisorNameLabel,
                    controller: _nameController,
                  ),
                  AdminTextField(
                    label: AppStrings.adminEmailLabel,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.teacherActiveStatus,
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
            SizedBox(
              width: 200,
              child: AppButton(
                label: AppStrings.teacherSaveEdits,
                icon: Icons.save_rounded,
                onPressed: _isSaving ? null : _saveSupervisor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
