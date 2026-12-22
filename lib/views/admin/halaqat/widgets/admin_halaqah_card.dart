import 'package:flutter/material.dart';

import '../../../../app/injection.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../data/repositories/admin/admin_write_repository.dart';
import '../../../../models/admin/admin_halaqah.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/admin_action_button.dart';

class AdminHalaqahCard extends StatelessWidget {
  final AdminHalaqah halaqah;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AdminHalaqahCard({
    super.key,
    required this.halaqah,
    this.onView,
    this.onEdit,
    this.onDelete,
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
            children: [
              Expanded(
                child: Text(
                  halaqah.name,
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
                  Icons.menu_book_rounded,
                  color: isDark ? AppColors.accentGold : AppColors.adminGold,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p10),
          Row(
            children: [
              Text(
                '${AppStrings.adminHalaqahTeacher} ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                ),
              ),
              Expanded(
                child: Text(
                  halaqah.teacherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p12),
              Text(
                '${AppStrings.adminHalaqahStudentsCount} ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                ),
              ),
              Text(
                '${halaqah.studentsCount}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p14),
          Row(
            children: [
              AdminActionButton(
                label: AppStrings.adminActionDelete,
                backgroundColor: AppColors.adminRed,
                onTap: halaqah.hasId
                    ? (onDelete ?? () => _confirmDelete(context))
                    : null,
              ),
              const SizedBox(width: AppDimensions.p8),
              AdminActionButton(
                label: AppStrings.adminActionEdit,
                backgroundColor: AppColors.adminGold,
                onTap: halaqah.hasId ? onEdit : null,
              ),
              const SizedBox(width: AppDimensions.p8),
              AdminActionButton(
                label: AppStrings.adminActionView,
                backgroundColor: AppColors.adminGreen,
                onTap: halaqah.hasId ? onView : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showAppConfirmDialog(
      context,
      title: AppStrings.adminDeleteConfirmTitle,
      message: AppStrings.adminDeleteConfirmMessage,
      confirmLabel: AppStrings.adminActionDelete,
      cancelLabel: AppStrings.cancel,
      isDestructive: true,
    ).then((confirmed) async {
      if (!confirmed || !context.mounted) return;
      final onDelete = this.onDelete;
      if (onDelete != null) {
        onDelete();
        return;
      }
      try {
        await getIt<AdminWriteRepository>().deleteCircle(halaqah.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.adminDeletedSuccess)),
        );
      } on AppException catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.failure.message)),
        );
      }
    });
  }
}
