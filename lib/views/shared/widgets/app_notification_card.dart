import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/notification_model.dart';
import 'app_card.dart';
import 'app_date_badge.dart';

/// Shared notification card matching the Admin design across all 3 roles.
///
/// Features a circular bordered type icon, title, clamped body (3 lines),
/// underlined action link, and a formatted `d/M/yyyy` [AppDateBadge].
class AppNotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final String actionLabel;
  final VoidCallback? onActionTap;
  final bool showUnreadDot;

  const AppNotificationCard({
    super.key,
    required this.notification,
    required this.actionLabel,
    this.onActionTap,
    this.showUnreadDot = false,
  });

  ({IconData icon, Color color, Color background}) _styleFor(
    String type,
    bool isDark,
  ) {
    final normalized = type.toLowerCase();
    final primaryIcon = isDark ? AppColors.primaryLight : AppColors.primary;
    if (normalized.contains('announce') || normalized.contains('إعلان')) {
      return (
        icon: Icons.campaign_outlined,
        color: AppColors.accentGold,
        background: AppColors.iconGoldBg,
      );
    }
    if (normalized.contains('recit') ||
        normalized.contains('quran') ||
        normalized.contains('تسميع')) {
      return (
        icon: Icons.bookmark_rounded,
        color: primaryIcon,
        background: AppColors.avatarBg,
      );
    }
    if (normalized.contains('absent') || normalized.contains('غياب')) {
      return (
        icon: Icons.close_rounded,
        color: AppColors.errorText,
        background: AppColors.errorBgLight,
      );
    }
    if (normalized.contains('attend') ||
        normalized.contains('late') ||
        normalized.contains('حضور') ||
        normalized.contains('تأخر')) {
      return (
        icon: Icons.run_circle_outlined,
        color: AppColors.accentGold,
        background: AppColors.iconGoldBg,
      );
    }
    if (normalized.contains('note') || normalized.contains('ملاحظة')) {
      return (
        icon: Icons.chat_bubble_outline,
        color: primaryIcon,
        background: AppColors.avatarBg,
      );
    }
    if (normalized.contains('course') || normalized.contains('دورة')) {
      return (
        icon: Icons.menu_book_outlined,
        color: primaryIcon,
        background: AppColors.avatarBg,
      );
    }
    return (
      icon: Icons.notifications_none_rounded,
      color: primaryIcon,
      background: AppColors.avatarBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _styleFor(notification.type, isDark);
    final linkColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppCard(
      onTap: onActionTap,
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusXL,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? Colors.white10 : style.background,
              border: Border.all(
                color: style.color.withValues(alpha: 0.5),
                width: 1.5,
              ),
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
                    if (showUnreadDot && !notification.isRead) ...[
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                if (notification.body.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    notification.body.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onActionTap,
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: linkColor,
                      decoration: TextDecoration.underline,
                      decorationColor: linkColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (notification.date.isNotEmpty) ...[
            const SizedBox(width: AppDimensions.p8),
            AppDateBadge(date: notification.date, showWhenEmpty: false),
          ],
        ],
      ),
    );
  }
}
