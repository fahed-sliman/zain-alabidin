import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import 'app_button.dart';

/// Failure state with a retry action, used by every API-backed screen.
class AppErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;

  const AppErrorState({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.cloud_off_outlined,
          size: 48,
          color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
        ),
        const SizedBox(height: AppDimensions.p12),
        Text(
          message ?? AppStrings.errorOccurred,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: AppDimensions.p20),
          SizedBox(
            width: 180,
            child: AppButton(
              label: AppStrings.retry,
              onPressed: onRetry,
              height: 44,
              isOutlined: true,
            ),
          ),
        ],
      ],
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.p24),
        child: body,
      ),
    );
  }
}
