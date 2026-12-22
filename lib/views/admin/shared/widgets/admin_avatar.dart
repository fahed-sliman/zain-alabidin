import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';

class AdminAvatar extends StatelessWidget {
  final String? initials;
  final IconData? icon;
  final String? imageUrl;
  final double size;

  const AdminAvatar({
    super.key,
    this.initials,
    this.icon,
    this.imageUrl,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foregroundColor = isDark
        ? Theme.of(context).colorScheme.primary
        : AppColors.primary;
    final resolved = AppConfig.resolveUrl(imageUrl);
    final hasImage = resolved.isNotEmpty;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : AppColors.avatarBg,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Image.network(
              resolved,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _fallback(foregroundColor),
            )
          : _fallback(foregroundColor),
    );
  }

  Widget _fallback(Color foregroundColor) {
    if (icon != null) {
      return Icon(icon, color: foregroundColor, size: size * 0.48);
    }
    return Text(
      (initials == null || initials!.trim().isEmpty) ? '?' : initials!.trim(),
      style: TextStyle(
        fontSize: size * 0.3,
        fontWeight: FontWeight.bold,
        color: foregroundColor,
      ),
    );
  }
}
