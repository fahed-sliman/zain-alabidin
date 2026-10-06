import 'package:flutter/material.dart';
import 'package:my_masjid/core/constants/app_colors.dart';
import 'package:my_masjid/core/constants/app_dimensions.dart';
import 'package:my_masjid/views/shared/widgets/app_header_bar.dart';
import 'package:my_masjid/views/shared/widgets/background_scaffold.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, dynamic>> _notifications = const [
    {
      'title': 'إعلان جديد',
      'desc': 'إدارة المسجد تنشر إعلاناً جديداً',
      'action': 'الانتقال إلى الإعلانات',
      'date': '9/9/2026',
      'icon': Icons.campaign_outlined,
      'iconColor': AppColors.accentGold,
      'iconBg': AppColors.iconGoldBg,
    },
    {
      'title': 'تسميع جديد',
      'desc': 'تم تسجيل تسميع جديد لأحمد',
      'action': 'عرض التسميع',
      'date': '9/9/2026',
      'icon': Icons.bookmark_rounded,
      'iconColor': AppColors.primary,
      'iconBg': AppColors.avatarBg,
    },
    {
      'title': 'تم تسجيل غياب',
      'desc': 'تم تسجيل غياب أحمد عن جلسة اليوم',
      'action': 'عرض سجل الحضور',
      'date': '9/9/2026',
      'icon': Icons.close_rounded,
      'iconColor': AppColors.errorText,
      'iconBg': AppColors.errorBgLight,
    },
    {
      'title': 'تم تسجيل تأخر',
      'desc': 'تم تسجيل تأخر أحمد عن جلسة اليوم',
      'action': 'عرض سجل الحضور',
      'date': '9/9/2026',
      'icon': Icons.run_circle_outlined,
      'iconColor': AppColors.accentGold,
      'iconBg': AppColors.iconGoldBg,
    },
    {
      'title': 'ملاحظة جديدة من المعلم',
      'desc': 'قام المعلم بتسجيل ملاحظة جديدة لأحمد',
      'action': 'عرض الملاحظة',
      'date': '9/9/2026',
      'icon': Icons.chat_bubble_outline,
      'iconColor': AppColors.textSecondary,
      'iconBg': AppColors.badgeChipBg,
    },
    {
      'title': 'دورة جديدة',
      'desc': 'قامت إدارة المسجد بافتتاح دورة جديدة',
      'action': 'عرض الدورة',
      'date': '9/9/2026',
      'icon': Icons.menu_book_outlined,
      'iconColor': AppColors.textSecondary,
      'iconBg': AppColors.badgeChipBg,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          AppHeaderBar(
            title: "الإشعارات",
            centerTitle: true,
            leading: HeaderCircleButton(
              icon: Icons.arrow_forward_ios_rounded,
              onTap: () => Navigator.pop(context),
              iconSize: 18,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.p16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                return _NotificationCard(data: _notifications[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _NotificationCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme-driven dynamic colors
    final cardBg = isDark
        ? AppColors.darkCardBackground
        : AppColors.lightCardBackground;
    final primaryTextColor = isDark ? AppColors.textLight : AppColors.textDark;
    final secondaryTextColor = isDark
        ? AppColors.textMutedDark
        : AppColors.textMuted;
    final actionColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final badgeBg = isDark
        ? AppColors.primary.withValues(alpha: 0.2)
        : AppColors.primary.withValues(alpha: 0.1);
    final badgeTextColor = isDark ? AppColors.primaryLight : AppColors.primary;

    // Adjust dark mode colors for badge backgrounds and borders
    final rawIconColor = data['iconColor'] as Color;
    final rawIconBg = data['iconBg'] as Color;

    final iconColor = isDark
        ? (rawIconColor == AppColors.textSecondary
              ? AppColors.textMutedDark
              : rawIconColor)
        : rawIconColor;

    final iconBg = isDark ? rawIconColor.withValues(alpha: 0.15) : rawIconBg;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // Vertically center icon
        children: [
          // Centered Icon Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: iconColor, width: 1.5),
              color: iconBg,
            ),
            child: Icon(data['icon'] as IconData, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppDimensions.p12),

          // Content Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Row: Title & Top-Aligned Date
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Notification Title
                    Expanded(
                      child: Text(
                        data['title'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.p8),

                    // Top-aligned Date Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        data['date'] as String,
                        style: TextStyle(
                          color: badgeTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Notification Description
                Text(
                  data['desc'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: secondaryTextColor,
                  ),
                ),

                // Optional Action Button
                if (data['action'] != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      // Handle action tap
                    },
                    child: Text(
                      data['action'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: actionColor,
                        decoration: TextDecoration.underline,
                        decorationColor: actionColor,
                      ),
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
