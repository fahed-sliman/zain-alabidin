import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';

class AdminAvatar extends StatelessWidget {
  final String? initials;
  final IconData? icon;
  final String? imageUrl;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AdminAvatar({
    super.key,
    this.initials,
    this.icon,
    this.imageUrl,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedForeground = foregroundColor ??
        (isDark ? Theme.of(context).colorScheme.primary : AppColors.primary);
    final resolvedBackground = backgroundColor ??
        (isDark ? Colors.white10 : AppColors.avatarBg);
    final resolved = AppConfig.resolveUrl(imageUrl);
    final hasImage = resolved.isNotEmpty;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final cachePx = (size * dpr).round().clamp(1, 512);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: resolvedBackground,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Image.network(
              resolved,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: cachePx,
              cacheHeight: cachePx,
              gaplessPlayback: true,
              errorBuilder: (context, error, stackTrace) =>
                  _fallback(resolvedForeground),
            )
          : _fallback(resolvedForeground),
    );
  }

  Widget _fallback(Color resolvedForeground) {
    if (icon != null) {
      return Icon(icon, color: resolvedForeground, size: size * 0.48);
    }
    return Text(
      (initials == null || initials!.trim().isEmpty) ? '?' : initials!.trim(),
      style: TextStyle(
        fontSize: size * 0.34,
        fontWeight: FontWeight.bold,
        color: resolvedForeground,
      ),
    );
  }
}
