import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// The single date pill used across every screen (recitation, attendance,
/// announcements, notifications, notes, announcement detail, profile).
///
/// Render nothing when [date] is empty so callers never need a null check.
class AppDateBadge extends StatelessWidget {
  final String date;
  final bool showWhenEmpty;

  const AppDateBadge({
    super.key,
    required this.date,
    this.showWhenEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    if (date.isEmpty && !showWhenEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: AppDimensions.p4,
      ),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : AppColors.badgeChipBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
      child: Text(
        date,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white70 : AppColors.primary,
        ),
      ),
    );
  }
}
