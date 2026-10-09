import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/student_model.dart';
import '../../shared/widgets/app_card.dart';

class ChildCardItem extends StatelessWidget {
  final StudentModel child;
  final VoidCallback onTap;

  const ChildCardItem({super.key, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final statusColor = child.isActive
        ? AppColors.primary
        : AppColors.textMuted;
    final statusBorderColor = child.isActive
        ? AppColors.primary.withValues(alpha: 0.4)
        : AppColors.textMuted.withValues(alpha: 0.3);

    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      borderRadius: AppDimensions.radiusXL,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.p16,
        vertical: 14,
      ),
      child: Row(
        children: [
          // 1. Avatar
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.avatarBg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                child.avatarPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: AppColors.primary),
              ),
            ),
          ),

          const SizedBox(width: AppDimensions.p14),

          // 2. Child Name
          Text(
            child.displayName,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.primary,
            ),
          ),

          const Spacer(),

          // 3. Active / Inactive Badge Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              border: Border.all(color: statusBorderColor, width: 1.2),
            ),
            child: Text(
              child.isActive
                  ? AppStrings.statusActive
                  : AppStrings.statusInactive,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
