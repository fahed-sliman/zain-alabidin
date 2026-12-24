import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/recitation_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';

class RecitationRecordCard extends StatelessWidget {
  final RecitationRecord record;

  const RecitationRecordCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.surahName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p10),
          Row(
            children: [
              Expanded(
                child: Text(
                  record.ayatsRange,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${AppStrings.gradePrefix} ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : AppColors.primary,
                      ),
                    ),
                    TextSpan(
                      text: record.rating,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: record.grade < 4
                            ? Colors.redAccent
                            : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (record.teacherNote != null) ...[
            const SizedBox(height: AppDimensions.p12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.p12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : AppColors.noteBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.teacherNoteLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.teacherNote!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: isDark ? Colors.white70 : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (record.date.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.p10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [AppDateBadge(date: record.date)],
            ),
          ],
        ],
      ),
    );
  }
}
