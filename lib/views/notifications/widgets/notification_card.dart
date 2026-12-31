import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/notification_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';

/// Single notification row: type icon, title, body and date.
class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
  });

  ({IconData icon, Color color, Color background}) get _style {
    final type = notification.type.toLowerCase();
    if (type.contains('announce')) {
      return (
        icon: Icons.campaign_outlined,
        color: AppColors.accentGold,
        background: AppColors.iconGoldBg,
      );
    }
    if (type.contains('recit') || type.contains('quran')) {
      return (
        icon: Icons.bookmark_rounded,
        color: AppColors.primary,
        background: AppColors.avatarBg,
      );
    }
    if (type.contains('absent')) {
      return (
        icon: Icons.close_rounded,
        color: AppColors.errorText,
        background: AppColors.errorBgLight,
      );
    }
    if (type.contains('attend') || type.contains('late')) {
      return (
        icon: Icons.run_circle_outlined,
        color: AppColors.accentGold,
        background: AppColors.iconGoldBg,
      );
    }
    if (type.contains('note')) {
      return (
        icon: Icons.chat_bubble_outline,
        color: AppColors.textSecondary,
        background: AppColors.badgeChipBg,
      );
    }
    if (type.contains('course')) {
      return (
        icon: Icons.menu_book_outlined,
        color: AppColors.textSecondary,
        background: AppColors.badgeChipBg,
      );
    }
    return (
      icon: Icons.notifications_none_rounded,
      color: AppColors.textSecondary,
      background: AppColors.badgeChipBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _style;
    final isUnread = !notification.isRead;

    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p12),
      borderRadius: AppDimensions.radiusL,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: style.color, width: 1.5),
              color: style.background,
            ),
            child: Icon(style.icon, color: style.color, size: 22),
          ),
          const SizedBox(width: AppDimensions.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isUnread) ...[
                      Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p8),
                    ],
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isUnread
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isDark
                              ? AppColors.textLight
                              : AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.p8),
                    AppDateBadge(date: notification.date, showWhenEmpty: false),
                  ],
                ),
                if (notification.body.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.p4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMuted,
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
