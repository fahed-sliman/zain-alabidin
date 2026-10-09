import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/recitation_model.dart';

class SummaryCard extends StatelessWidget {
  final RecitationSummary summary;
  final VoidCallback? onViewSurahsTap;

  const SummaryCard({super.key, required this.summary, this.onViewSurahsTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.p16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            AppStrings.achievementTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppDimensions.p16),
          Row(
            children: [
              _buildStatBox(
                '${summary.totalAyahs}',
                AppStrings.totalAyahsLabel,
              ),
              const SizedBox(width: AppDimensions.p8),
              _buildStatBox(
                '${summary.totalPages}',
                AppStrings.totalPagesLabel,
              ),
              const SizedBox(width: AppDimensions.p8),
              _buildStatBox(
                '${summary.totalSurahs}',
                AppStrings.totalSurahsLabel,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p16),
          ElevatedButton(
            onPressed: onViewSurahsTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.accentGold,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 0,
            ),
            child: const Text(
              AppStrings.viewSurahs,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.accentGold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.accentGold),
            ),
          ],
        ),
      ),
    );
  }
}
