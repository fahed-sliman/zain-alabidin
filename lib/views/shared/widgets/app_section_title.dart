import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

/// Section heading with an optional "view all" action.
///
/// Used by Home (progress / courses / announcements) and every screen that
/// introduces a list, so headings always share one visual treatment.
class AppSectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAllTap;
  final bool subtle;

  const AppSectionTitle({super.key, required this.title, this.onSeeAllTap})
    : subtle = false;

  /// Smaller, muted variant used for in-card groups (settings, children).
  const AppSectionTitle.subtle({
    super.key,
    required this.title,
    this.onSeeAllTap,
  }) : subtle = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: subtle ? 13 : 16,
              fontWeight: FontWeight.bold,
              color: subtle
                  ? (isDark ? AppColors.textMutedDark : AppColors.textMuted)
                  : (isDark ? Colors.white : AppColors.primary),
            ),
          ),
        ),
        if (onSeeAllTap != null)
          GestureDetector(
            onTap: onSeeAllTap,
            child: const Text(
              AppStrings.viewAll,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.accentGold,
              ),
            ),
          ),
      ],
    );
  }
}
