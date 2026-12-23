import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/audience.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_announcement.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_form_action_button.dart';
import '../shared/widgets/admin_image_upload_area.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';

class AdminEditAnnouncementScreen extends StatefulWidget {
  final AdminAnnouncement announcement;

  const AdminEditAnnouncementScreen({super.key, required this.announcement});

  @override
  State<AdminEditAnnouncementScreen> createState() =>
      _AdminEditAnnouncementScreenState();
}

class _AdminEditAnnouncementScreenState
    extends State<AdminEditAnnouncementScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late String _selectedAudience;
  String? _imagePath;
  bool _clearImage = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.announcement.title);
    _contentController = TextEditingController(
      text: widget.announcement.content,
    );
    _selectedAudience = Audience.displayLabel(widget.announcement.category);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.adminAnnouncementTitleRequired),
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateAnnouncement(
        widget.announcement.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        audience: Audience.fromDisplayLabel(_selectedAudience),
        attachmentPaths: _imagePath == null ? const <String>[] : [_imagePath!],
        clearAttachments: _clearImage,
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

  Future<void> _delete() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.adminDeleteConfirmTitle,
      message: AppStrings.adminDeleteConfirmMessage,
      confirmLabel: AppStrings.adminActionDelete,
      cancelLabel: AppStrings.cancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().deleteAnnouncement(
        widget.announcement.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminDeletedSuccess)),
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
      title: AppStrings.adminEditAnnouncement,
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
                    AppStrings.adminAnnouncementDetails,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminAnnouncementTitle,
                    hint: 'أدخل عنوان الإعلان',
                    controller: _titleController,
                  ),
                  AdminTextField(
                    label: AppStrings.adminAnnouncementContent,
                    hint: 'أدخل نص الإعلان بالتفصيل...',
                    controller: _contentController,
                    maxLines: 4,
                  ),
                  AdminSelectField(
                    label: AppStrings.adminAnnouncementAudience,
                    value: _selectedAudience,
                    options: Audience.displayOptions,
                    onChanged: (val) => setState(() => _selectedAudience = val),
                  ),
                  AdminImageUploadArea(
                    label: AppStrings.adminAnnouncementImage,
                    selectedPath: _imagePath,
                    existingImageUrl: _clearImage
                        ? ''
                        : widget.announcement.imageUrl,
                    onChanged: (path) => setState(() {
                      _imagePath = path;
                      _clearImage = path == null;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            AdminFormActionButton(
              label: _isSaving
                  ? AppStrings.loading
                  : AppStrings.adminActionSave,
              icon: Icons.save_rounded,
              onPressed: _isSaving ? null : _save,
            ),
            const SizedBox(height: AppDimensions.p12),
            TextButton.icon(
              onPressed: _isSaving ? null : _delete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.adminRed,
              ),
              label: const Text(
                AppStrings.adminActionDelete,
                style: TextStyle(
                  color: AppColors.adminRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
