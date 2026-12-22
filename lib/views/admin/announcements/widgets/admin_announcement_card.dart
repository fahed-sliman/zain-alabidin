import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/audience.dart';
import '../../../../models/admin/admin_announcement.dart';
import '../../../announcements/widgets/hero_image.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_date_badge.dart';

/// Admin announcement list card matching parent app announcement card style.
class AdminAnnouncementCard extends StatelessWidget {
  final AdminAnnouncement announcement;
  final VoidCallback? onTap;

  const AdminAnnouncementCard({
    super.key,
    required this.announcement,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      padding: EdgeInsets.zero,
      borderRadius: AppDimensions.radiusXL,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover image with mosque fallback
          AnnouncementCoverImage(
            imageUrl: announcement.imageUrl,
            height: 160,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusXL),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: pinned badge / category on right, date on left (in RTL)
                Row(
                  children: [
                    if (announcement.isPinned) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.p8,
                          vertical: AppDimensions.p4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : AppColors.iconGoldBg,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusS,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.push_pin_rounded,
                              size: 12,
                              color: AppColors.accentGold,
                            ),
                            SizedBox(width: 4),
                            Text(
                              AppStrings.adminPinned,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p8),
                    ],
                    if (announcement.category.isNotEmpty)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.p8,
                            vertical: AppDimensions.p4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white10
                                : AppColors.adminGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusS,
                            ),
                          ),
                          child: Text(
                            Audience.displayLabel(announcement.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.adminGreen,
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (announcement.date.isNotEmpty)
                      AppDateBadge(date: announcement.date),
                  ],
                ),
                const SizedBox(height: AppDimensions.p12),
                Text(
                  announcement.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                if (announcement.content.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.p8),
                  Text(
                    announcement.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
