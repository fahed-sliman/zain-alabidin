import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failure.dart';
import 'app_button.dart';

/// Failure state with a retry action, used by every API-backed screen.
class AppErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  final Failure? failure;
  final bool showCloseApp;

  const AppErrorState({
    super.key,
    this.message,
    this.onRetry,
    this.failure,
    this.showCloseApp = true,
  });

  bool get _isNetwork {
    if (failure?.isNetwork == true) return true;
    final m = (failure?.message ?? message ?? '').trim();
    return m == AppStrings.errorNetwork ||
        m == AppStrings.errorTimeout ||
        m == AppStrings.noInternetMessage;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final network = _isNetwork;
    final title = network ? AppStrings.noInternetTitle : null;
    final bodyText = network
        ? AppStrings.noInternetMessage
        : (message ?? failure?.message ?? AppStrings.errorOccurred);
    final icon = network ? Icons.wifi_off_rounded : Icons.cloud_off_outlined;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 52,
              color: network
                  ? (isDark ? AppColors.primaryLight : AppColors.primary)
                  : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
            ),
            const SizedBox(height: AppDimensions.p12),
            if (title != null) ...[
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              bodyText,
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
        ),
      ),
    );
  }
}
