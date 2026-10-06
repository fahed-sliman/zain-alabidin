import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class GoldBottomBar extends StatelessWidget {
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const GoldBottomBar({
    super.key,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: AppDimensions.p8),
      width: width ?? AppDimensions.bottomBarWidth,
      height: height ?? AppDimensions.bottomBarHeight,
      decoration: BoxDecoration(
        color: AppColors.goldBar,
        borderRadius: BorderRadius.circular(AppDimensions.radiusRound),
      ),
    );
  }
}
