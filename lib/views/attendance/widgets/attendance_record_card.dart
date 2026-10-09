import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/attendance_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';

/// Log card: course name, schedule, session date and a present/absent/late
/// badge styled like the course registration badge.
class AttendanceRecordCard extends StatelessWidget {
  final AttendanceRecord record;

  const AttendanceRecordCard({super.key, required this.record});

  ({String label, Color foreground, Color background}) get _status {
    return switch (record.kind) {
      AttendanceKind.present => (
        label: AppStrings.present,
        foreground: AppColors.activeGreenText,
        background: AppColors.activeGreenBg,
      ),
      AttendanceKind.absent => (
        label: AppStrings.absent,
        foreground: AppColors.errorText,
        background: AppColors.errorBgLight,
      ),
      AttendanceKind.late => (
        label: AppStrings.late,
        foreground: AppColors.accentGold,
        background: AppColors.iconGoldBg,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = _status;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.courseName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              AppDateBadge(date: record.date),
            ],
          ),
          if (record.courseSchedule.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.p8),
            Text(
              record.courseSchedule,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.p12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.p10,
              vertical: AppDimensions.p8,
            ),
            decoration: BoxDecoration(
              color: status.background,
              borderRadius: BorderRadius.circular(AppDimensions.radiusRound),
            ),
            child: Text(
              status.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: status.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
