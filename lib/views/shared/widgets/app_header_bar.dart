import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class AppHeaderBar extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  const AppHeaderBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.brightness == Brightness.dark
        ? AppColors.darkCardBackground
        : theme.colorScheme.primary;

    final titleContent =
        titleWidget ??
        (title != null
            ? Text(
                title!,
                textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              )
            : const SizedBox.shrink());

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.p16,
        AppDimensions.p12,
        AppDimensions.p16,
        AppDimensions.p20,
      ),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppDimensions.radius2XL),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 44,
          child: centerTitle
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    // Centered Title
                    Center(child: titleContent),

                    // Leading & Actions layer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (leading != null)
                          leading!
                        else
                          const SizedBox.shrink(),
                        if (actions != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: actions!,
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: AppDimensions.p12),
                    ],
                    Expanded(child: titleContent),
                    if (actions != null) ...actions!,
                  ],
                ),
        ),
      ),
    );
  }
}

class HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool showBadge;
  final int badgeCount;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;

  const HeaderCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.showBadge = false,
    this.badgeCount = 0,
    this.iconSize = 22,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        backgroundColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.14)
            : AppColors.circleBgColor);
    final fgColor = iconColor ?? AppColors.accentGold;
    final hasNumberBadge = badgeCount > 0;
    final badgeLabel = badgeCount > 99 ? '99+' : '$badgeCount';

    return Material(
      color: bgColor,
      shape: const CircleBorder(),
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: fgColor, size: iconSize),
              if (hasNumberBadge)
                Positioned(
                  top: -3,
                  right: -4,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.adminRed,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Text(
                      badgeLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                  ),
                )
              else if (showBadge)
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.adminRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
