import 'package:flutter/material.dart';

import '../../../core/theme/app_semantic_colors.dart';

class AppSnackbar {
  const AppSnackbar._();

  static void showSuccess(BuildContext context, String message) {
    _show(context, message: message, type: _SnackbarType.success);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message: message, type: _SnackbarType.error);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message: message, type: _SnackbarType.info);
  }

  static void _show(
    BuildContext context, {
    required String message,
    required _SnackbarType type,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final colors = AppSemanticColors.of(context);
    final background = switch (type) {
      _SnackbarType.success => colors.success,
      _SnackbarType.error => colors.error,
      _SnackbarType.info => colors.info,
    };
    final foreground = switch (type) {
      _SnackbarType.success => colors.onSuccess,
      _SnackbarType.error => colors.onError,
      _SnackbarType.info => colors.onInfo,
    };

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

enum _SnackbarType { success, error, info }
