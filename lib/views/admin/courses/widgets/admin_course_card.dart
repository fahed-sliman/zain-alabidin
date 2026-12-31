import 'package:flutter/material.dart';

import '../../../../app/injection.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../data/repositories/admin/admin_write_repository.dart';
import '../../../../models/admin/admin_course.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/admin_action_button.dart';
import '../../../shared/widgets/app_snackbar.dart';

class AdminCourseCard extends StatelessWidget {
  final AdminCourse course;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onCourseDeleted;

  const AdminCourseCard({
    super.key,
    required this.course,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.onCourseDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  course.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              Container(
                padding: const EdgeInsets.all(AppDimensions.p8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkInputBackground
                      : AppColors.iconGoldBg,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                ),
                child: Icon(
                  course.isQuranCourse
                      ? Icons.menu_book_rounded
                      : Icons.school_rounded,
                  color: isDark ? AppColors.accentGold : AppColors.adminGold,
                  size: 24,
                ),
              ),
            ],
          ),
          if (course.description.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.p8),
            Text(
              course.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
              ),
            ),
          ],
          if (course.schedule.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.p8),
            Row(
              children: [
                Text(
                  '${AppStrings.adminScheduleLabel} ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                  ),
                ),
                Expanded(
                  child: Text(
                    course.schedule,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppDimensions.p14),
          Row(
            children: [
              AdminActionButton(
                label: AppStrings.adminActionDelete,
                backgroundColor: AppColors.adminRed,
                onTap: course.hasId
                    ? (onDelete ?? () => _confirmDelete(context))
                    : null,
              ),
              const SizedBox(width: AppDimensions.p8),
              AdminActionButton(
                label: AppStrings.adminActionEdit,
                backgroundColor: AppColors.adminGold,
                onTap: course.hasId ? onEdit : null,
              ),
              const SizedBox(width: AppDimensions.p8),
              AdminActionButton(
                label: AppStrings.adminActionView,
                backgroundColor: AppColors.adminGreen,
                onTap: course.hasId ? onView : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    if (!course.hasId) return;
    final confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.adminDeleteConfirmTitle,
      message: AppStrings.adminDeleteConfirmMessage,
      confirmLabel: AppStrings.adminActionDelete,
      cancelLabel: AppStrings.cancel,
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await getIt<AdminWriteRepository>().deleteCourse(course.id);
      if (!context.mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminDeletedSuccess);
      onCourseDeleted?.call();
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    }
  }
}
