import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';

class AdminStatusChip extends StatelessWidget {
  final bool isActive;

  const AdminStatusChip({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? (isDark
                  ? AppColors.activeGreenText.withValues(alpha: 0.18)
                  : AppColors.activeGreenBg)
            : (isDark ? Colors.white10 : AppColors.badgeChipBg),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Text(
        isActive ? AppStrings.statusActive : AppStrings.statusInactive,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isActive
              ? (isDark ? AppColors.darkSuccessText : AppColors.activeGreenText)
              : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
        ),
      ),
    );
  }
}
