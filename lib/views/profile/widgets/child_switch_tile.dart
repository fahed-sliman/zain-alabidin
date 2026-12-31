import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/student_model.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../shared/widgets/app_card.dart';

/// Reusable row for a single child; tapping it switches the active child.
class ChildSwitchTile extends StatelessWidget {
  final StudentModel child;
  final bool isSelected;
  final VoidCallback? onTap;

  const ChildSwitchTile({
    super.key,
    required this.child,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p10),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.p16,
        vertical: AppDimensions.p12,
      ),
      borderRadius: AppDimensions.radiusL,
      onTap: onTap,
      customBorder: Border.all(
        color: isSelected ? AppColors.primary : Colors.transparent,
        width: 1.5,
      ),
      child: Row(
        children: [
          AdminAvatar(
            initials: child.initials,
            imageUrl: child.imageUrl,
            size: 40,
          ),
          const SizedBox(width: AppDimensions.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  child.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  child.isActive
                      ? AppStrings.statusActive
                      : AppStrings.statusInactive,
                  style: TextStyle(
                    fontSize: 11,
                    color: child.isActive
                        ? AppColors.primary
                        : (isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            const Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: AppColors.primary,
            )
          else
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
        ],
      ),
    );
  }
}
