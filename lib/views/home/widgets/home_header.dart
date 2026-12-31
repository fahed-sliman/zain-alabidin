import 'package:flutter/material.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/initials.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../shared/widgets/app_header_bar.dart';

class HomeHeader extends StatelessWidget {
  final String childName;
  final String avatarPath;
  final String imageUrl;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onNotesTap;
  final bool hasUnreadNotifications;
  final int unreadCount;

  const HomeHeader({
    super.key,
    required this.childName,
    this.avatarPath = '',
    this.imageUrl = '',
    this.onNotificationTap,
    this.onNotesTap,
    this.hasUnreadNotifications = false,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppHeaderBar(
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AdminAvatar(
            initials: nameInitials(childName),
            imageUrl: imageUrl,
            size: 44,
            backgroundColor: Colors.white24,
            foregroundColor: Colors.white,
          ),
          const SizedBox(width: AppDimensions.p12),
          Flexible(
            child: Text(
              childName,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
      actions: [
        HeaderCircleButton(
          icon: Icons.notifications_none_rounded,
          onTap: onNotificationTap,
          showBadge: hasUnreadNotifications,
          badgeCount: unreadCount,
        ),
        const SizedBox(width: AppDimensions.p8),
        HeaderCircleButton(icon: Icons.edit_note_rounded, onTap: onNotesTap),
      ],
    );
  }
}
