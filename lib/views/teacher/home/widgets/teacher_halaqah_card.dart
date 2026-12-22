import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/teacher/teacher_halaqah.dart';
import '../../../shared/widgets/app_card.dart';

class TeacherHalaqahCard extends StatelessWidget {
  final TeacherHalaqah halaqah;
  final VoidCallback onView;

  const TeacherHalaqahCard({
    super.key,
    required this.halaqah,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.p16,
        vertical: AppDimensions.p20,
      ),
      borderRadius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                halaqah.isQuran
                    ? Icons.menu_book_rounded
                    : Icons.bookmark_rounded,
                color: AppColors.adminGreen,
                size: 38,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.p10,
                  vertical: AppDimensions.p4,
                ),
                decoration: BoxDecoration(
                  color: halaqah.isActive
                      ? (isDark
                            ? AppColors.adminGreen.withValues(alpha: 0.2)
                            : const Color(0xFFEDF5F3))
                      : (isDark
                            ? AppColors.darkInputBackground
                            : const Color(0xFFF7F8F6)),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Text(
                  halaqah.isActive
                      ? AppStrings.teacherActiveStatus
                      : AppStrings.teacherPreviousCourseStatus,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: halaqah.isActive
                        ? AppColors.primary
                        : (isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMuted),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p12),
          Text(
            halaqah.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: AppDimensions.p8),
          Text(
            halaqah.description,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.8,
              color: isDark ? AppColors.textMutedDark : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: AppDimensions.p10),
          _InfoLine(
            label: AppStrings.teacherStudentsCountLabel,
            value: ' ${halaqah.studentsCount}',
          ),
          const SizedBox(height: AppDimensions.p8),
          _InfoLine(
            label: AppStrings.teacherTimingLabel,
            value: ' ${halaqah.schedule}',
          ),
          const SizedBox(height: AppDimensions.p16),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: onView,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminGreen,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: Colors.black.withValues(alpha: 0.25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                AppStrings.teacherViewAction,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
        ),
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.adminNavActive,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
