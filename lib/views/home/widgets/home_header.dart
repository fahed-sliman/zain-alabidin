import 'package:flutter/material.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../shared/widgets/app_header_bar.dart';

class HomeHeader extends StatelessWidget {
  final String childName;
  final String avatarPath;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onNotesTap;
  final bool hasUnreadNotifications;

  const HomeHeader({
    super.key,
    required this.childName,
    required this.avatarPath,
    this.onNotificationTap,
    this.onNotesTap,
    this.hasUnreadNotifications = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppHeaderBar(
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            child: ClipOval(
              child: Image.asset(
                avatarPath,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: Colors.white),
              ),
            ),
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
        ),
        const SizedBox(width: AppDimensions.p8),
        HeaderCircleButton(icon: Icons.edit_note_rounded, onTap: onNotesTap),
      ],
    );
  }
}
