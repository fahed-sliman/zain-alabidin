import 'package:flutter/material.dart';

import '../../../core/theme/app_semantic_colors.dart';

class AppSnackbar {
  const AppSnackbar._();

  static void showSuccess(BuildContext context, String message) {
    _show(context, message: message, isError: false);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message: message, isError: true);
  }

  static void _show(
    BuildContext context, {
    required String message,
    required bool isError,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final colors = AppSemanticColors.of(context);
    final background = isError ? colors.error : colors.success;
    final foreground = isError ? colors.onError : colors.onSuccess;

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: foreground),
        ),
        backgroundColor: background,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
