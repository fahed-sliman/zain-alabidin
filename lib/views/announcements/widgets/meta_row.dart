import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/audience.dart';
import '../../shared/widgets/app_date_badge.dart';

/// Date badge plus the optional category label shown under the announcement
/// title.
class AnnouncementMetaRow extends StatelessWidget {
  final String date;
  final String category;

  const AnnouncementMetaRow({
    super.key,
    required this.date,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        if (date.isNotEmpty) AppDateBadge(date: date),
        if (category.isNotEmpty) ...[
          const SizedBox(width: AppDimensions.p12),
          const Icon(
            Icons.label_rounded,
            size: 14,
            color: AppColors.accentGold,
          ),
          const SizedBox(width: AppDimensions.p4),
          Text(
            Audience.displayLabel(category),
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}
