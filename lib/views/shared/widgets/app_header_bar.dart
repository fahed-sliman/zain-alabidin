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
  final double iconSize;

  const HeaderCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.showBadge = false,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusRound),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.p8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: Colors.white, size: iconSize),
            if (showBadge)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
