import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import 'page_indicator_dots.dart';

class OnboardingControls extends StatelessWidget {
  final bool isLastPage;
  final int currentPageIndex;
  final int totalItems;
  final bool isDark;
  final VoidCallback onActionPressed;

  const OnboardingControls({
    super.key,
    required this.isLastPage,
    required this.currentPageIndex,
    required this.totalItems,
    required this.isDark,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.p24,
        vertical: AppDimensions.p16,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Primary Action Button
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onActionPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isLastPage ? AppStrings.startNow : AppStrings.next,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.p8),
                  const Icon(
                    Icons.arrow_forward,
                    color: AppColors.textLight,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),

          // Page Counter
          Text(
            '$totalItems / ${currentPageIndex + 1}',
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.p8),

          // Dynamic Dots
          PageIndicatorDots(
            totalCount: totalItems,
            activeIndex: currentPageIndex,
            isDark: isDark,
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
