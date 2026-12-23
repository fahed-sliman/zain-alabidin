import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/audience.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_form_action_button.dart';
import '../shared/widgets/admin_image_upload_area.dart';
import '../shared/widgets/admin_select_field.dart';
import '../shared/widgets/admin_text_field.dart';

class AdminCreateAnnouncementScreen extends StatefulWidget {
  const AdminCreateAnnouncementScreen({super.key});

  @override
  State<AdminCreateAnnouncementScreen> createState() =>
      _AdminCreateAnnouncementScreenState();
}

class _AdminCreateAnnouncementScreenState
    extends State<AdminCreateAnnouncementScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedAudience = Audience.displayOptions.first;
  String? _imagePath;
  bool _isSaving = false;

  List<String> get _audienceOptions => Audience.displayOptions;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _publishAnnouncement() async {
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
      await getIt<AdminWriteRepository>().createAnnouncement(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        audience: Audience.fromDisplayLabel(_selectedAudience),
        attachmentPaths: _imagePath == null ? const <String>[] : [_imagePath!],
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.adminAnnouncementPublished)),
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
      title: AppStrings.adminCreateAnnouncement,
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
                    options: _audienceOptions,
                    onChanged: (val) => setState(() => _selectedAudience = val),
                  ),
                  AdminImageUploadArea(
                    label: AppStrings.adminAnnouncementImage,
                    selectedPath: _imagePath,
                    onChanged: (path) => setState(() => _imagePath = path),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            AdminFormActionButton(
              label: _isSaving
                  ? AppStrings.loading
                  : AppStrings.adminActionPublish,
              icon: _isSaving
                  ? Icons.hourglass_top_rounded
                  : Icons.send_rounded,
              onPressed: _isSaving ? null : _publishAnnouncement,
            ),
          ],
        ),
      ),
    );
  }
}
