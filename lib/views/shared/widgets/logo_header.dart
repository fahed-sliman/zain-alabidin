import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class LogoHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final double titleFontSize;
  final double subtitleFontSize;

  const LogoHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleFontSize = 26,
    this.subtitleFontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppDimensions.logoHeaderSize,
          width: 260,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: -130,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCardBackground
                        : AppColors.circleBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        bottom: 15,
                        child: SizedBox(
                          width: AppDimensions.logoHeaderOuter,
                          height: AppDimensions.logoHeaderOuter,
                          child: Image.asset(
                            AppAssets.mosqueLogo,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.mosque,
                              size: 80,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Positioned(
                bottom: -6,
                child: CircleAvatar(
                  radius: 6,
                  backgroundColor: AppColors.goldDot,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.p32),
        // Title
        Text(
          title,
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimensions.p8),
        // Subtitle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p16),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: subtitleFontSize,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
