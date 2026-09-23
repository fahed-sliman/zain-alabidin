import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/course_details_model.dart';

class CourseItemCard extends StatelessWidget {
  final CourseDetailsModel course;

  const CourseItemCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardBackground : AppColors.lightCardBackground;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Status & Bookmark Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: course.status == 'نشط'
                      ? AppColors.activeGreenBg
                      : (isDark ? Colors.white10 : Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  course.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: course.status == 'نشط'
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

          const SizedBox(height: 12),

          // Row 2: Course Title
          Center(
            child: Text(
              course.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Row 3: Description
          Center(
            child: Text(
              course.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Row 4: Schedule
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'التوقيت : ',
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
                  color: isDark ? Colors.white70 : AppColors.textMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Row 5: Registration Badge / Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: course.isRegistered
                  ? (isDark ? Colors.white10 : const Color(0xFFE8F5E9))
                  : (isDark ? Colors.red.shade900.withOpacity(0.3) : const Color(0xFFFFEBEE)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              course.isRegistered ? 'تم التسجيل' : 'غير مسجل',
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