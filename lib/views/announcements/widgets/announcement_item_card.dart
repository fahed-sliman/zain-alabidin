import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/dashboard_model.dart';
import '../../shared/widgets/app_card.dart';

/// Feed card: cover image on the leading side, title + date on the trailing
/// side. The full description lives on the detail page.
class AnnouncementItemCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final VoidCallback? onTap;

  const AnnouncementItemCard({
    super.key,
    required this.announcement,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p12),
      borderRadius: AppDimensions.radiusL,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _CoverImage(imagePath: announcement.imagePath),
          const SizedBox(width: AppDimensions.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  announcement.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppDimensions.p8),
                if (announcement.date.isNotEmpty)
                  Text(
                    announcement.date,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMuted,
                    ),
                  ),
                if (announcement.category.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.p8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.p10,
                      vertical: AppDimensions.p4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : AppColors.badgeChipBg,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusRound),
                    ),
                    child: Text(
                      announcement.category,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 12,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  final String imagePath;

  const _CoverImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      child: SizedBox(
        width: 84,
        height: 84,
        child: imagePath.isEmpty
            ? _placeholder(context)
            : Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(context),
              ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: AppColors.avatarBg,
      child: const Icon(
        Icons.campaign_rounded,
        size: 28,
        color: AppColors.primary,
      ),
    );
  }
}
