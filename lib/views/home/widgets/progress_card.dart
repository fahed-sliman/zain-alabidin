import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/student_dashboard.dart';
import '../../shared/widgets/app_card.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final RecitationBrief brief;

  const ProgressCard({super.key, required this.title, required this.brief});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      height: 170,
      padding: const EdgeInsets.all(AppDimensions.p14),
      borderRadius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
          const Spacer(),
          Text(
            AppStrings.reciteAyahs,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppDimensions.p10),
          Text(
            brief.ayatsRange,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppDimensions.p8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : AppColors.badgeChipBg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Text(
              brief.surahName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
