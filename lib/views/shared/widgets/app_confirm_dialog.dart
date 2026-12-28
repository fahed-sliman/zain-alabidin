import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

/// Brand-matched confirmation dialog shared by logout and destructive actions.
///
/// Uses the My Masjid dark-green + gold palette with Alexandria typography.
/// Returns `true` only when the user taps the confirm button.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = true,
  IconData? icon,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final cardBg = isDark ? AppColors.darkCardBackground : Colors.white;
  final headerBg = isDark ? AppColors.primaryDark : AppColors.primary;
  final borderColor = isDark
      ? AppColors.accentGold.withValues(alpha: 0.35)
      : AppColors.primary.withValues(alpha: 0.14);
  final confirmColor = isDestructive ? AppColors.adminRed : AppColors.primary;

  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: cardBg,
        clipBehavior: Clip.antiAlias,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radius2XL),
          side: BorderSide(color: borderColor, width: 1.2),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Branded green header band with gold-bordered icon badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p20,
                vertical: AppDimensions.p16,
              ),
              decoration: BoxDecoration(
                color: headerBg,
                border: const Border(
                  bottom: BorderSide(color: AppColors.accentGold, width: 2),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.14),
                      border: Border.all(
                        color: AppColors.accentGold,
                        width: 1.8,
                      ),
                    ),
                    child: Icon(
                      icon ??
                          (isDestructive
                              ? Icons.logout_rounded
                              : Icons.help_outline_rounded),
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Body + Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.p20,
                AppDimensions.p16,
                AppDimensions.p20,
                AppDimensions.p20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.primary.withValues(alpha: 0.35),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusL,
                              ),
                            ),
                          ),
                          child: Text(
                            cancelLabel ?? AppStrings.cancel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            backgroundColor: confirmColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusL,
                              ),
                            ),
                          ),
                          child: Text(
                            confirmLabel ?? AppStrings.confirm,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  return result ?? false;
}

/// Runs [action] while showing a brand-matched, non-dismissible loading card.
///
/// Captures the exact dialog context so closing is always safe even if [action]
/// navigates away via `pushNamedAndRemoveUntil`.
Future<void> runWithLoadingDialog(
  BuildContext context, {
  required Future<void> Function() action,
  String? message,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  BuildContext? dialogContext;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (ctx) {
      dialogContext = ctx;
      return PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.p24,
              vertical: AppDimensions.p16,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
              border: Border.all(
                color: AppColors.accentGold.withValues(alpha: 0.6),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.p14),
                Text(
                  message ?? AppStrings.loading,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textDark,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  try {
    await action();
  } finally {
    final ctx = dialogContext;
    if (ctx != null && ctx.mounted) {
      Navigator.of(ctx).pop();
    }
  }
}
