import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// Compact filter control reused by the recitation, attendance and
/// announcements screens.
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const AppFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isSelected
          ? AppColors.primary
          : (isDark ? AppColors.darkCardBackground : Colors.white),
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.p12,
            vertical: AppDimensions.p8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.textLight : AppColors.textDark),
                ),
              ),
              const SizedBox(width: AppDimensions.p4),
              Icon(
                Icons.arrow_drop_down_rounded,
                size: 16,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
