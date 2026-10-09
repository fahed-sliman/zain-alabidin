import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/course_model.dart';
import '../../shared/widgets/app_card.dart';

class CourseItemCard extends StatelessWidget {
  final CourseModel course;

  const CourseItemCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Status & Bookmark Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: course.status == AppStrings.statusActive
                      ? AppColors.activeGreenBg
                      : (isDark ? Colors.white10 : Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                ),
                child: Text(
                  course.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: course.status == AppStrings.statusActive
                        ? AppColors.activeGreenText
                        : Colors.grey,
                  ),
                ),
              ),
              const Icon(
                Icons.bookmark_outline_rounded,
                color: AppColors.accentGold,
                size: 22,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.p12),

          // Row 2: Course Title
          Center(
            child: Text(
              course.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.p14),

          // Row 3: Description
          Center(
            child: Text(
              course.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.p14),

          // Row 4: Schedule
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${AppStrings.schedulePrefix} ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.primary,
                ),
              ),
              Text(
                course.schedule,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.p14),

          // Row 5: Registration Badge / Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: course.isRegistered
                  ? (isDark ? Colors.white10 : AppColors.activeGreenBg)
                  : (isDark
                        ? Colors.red.shade900.withValues(alpha: 0.3)
                        : AppColors.errorBgLight),
              borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
            ),
            child: Text(
              course.isRegistered
                  ? AppStrings.enrolledLabel
                  : AppStrings.notEnrolledLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: course.isRegistered
                    ? AppColors.activeGreenText
                    : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
