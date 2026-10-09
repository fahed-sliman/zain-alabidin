import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PageIndicatorDots extends StatelessWidget {
  final int totalCount;
  final int activeIndex;
  final bool isDark;

  const PageIndicatorDots({
    super.key,
    required this.totalCount,
    required this.activeIndex,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalCount,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 6,
          width: activeIndex == index ? 22 : 6,
          decoration: BoxDecoration(
            color: activeIndex == index
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
