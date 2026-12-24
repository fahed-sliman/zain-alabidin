import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/admin/admin_teacher.dart';
import '../../../shared/widgets/app_card.dart';
import '../../shared/widgets/admin_avatar.dart';

class AdminTeacherCard extends StatelessWidget {
  final AdminTeacher teacher;
  final VoidCallback? onView;
  final VoidCallback? onEdit;

  const AdminTeacherCard({
    super.key,
    required this.teacher,
    this.onView,
    this.onEdit,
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
              const AdminAvatar(icon: Icons.person_outline_rounded),
              const SizedBox(width: AppDimensions.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      teacher.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                    if (teacher.joinedAt.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        teacher.joinedAt,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              _StatusBadge(isActive: teacher.isActive),
            ],
          ),
          const SizedBox(height: AppDimensions.p12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.menu_book_outlined,
                size: 15,
                color: isDark ? AppColors.primaryLight : AppColors.adminGreen,
              ),
              const SizedBox(width: AppDimensions.p8),
              Expanded(
                child: Text(
                  teacher.assignmentSummary.isNotEmpty
                      ? '${AppStrings.adminAssignedHalaqat}: ${teacher.assignmentSummary}'
                      : AppStrings.adminNoAssignedHalaqat,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: onEdit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGold,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusL,
                        ),
                      ),
                    ),
                    child: const Text(
                      AppStrings.adminActionEdit,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p12),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: onView,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusL,
                        ),
                      ),
                    ),
                    child: const Text(
                      AppStrings.adminActionView,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isActive
        ? (isDark
              ? AppColors.primary.withValues(alpha: 0.20)
              : const Color(0xFFDCEFED))
        : (isDark ? Colors.white10 : AppColors.lightBorder);
    final fg = isActive
        ? (isDark ? AppColors.primaryLight : AppColors.adminGreen)
        : (isDark ? Colors.white70 : AppColors.textMuted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isActive ? AppStrings.statusActive : AppStrings.statusInactive,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
