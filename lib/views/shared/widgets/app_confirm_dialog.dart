import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

/// Confirmation dialog shared by logout and any future destructive action.
///
/// Returns `true` only when the user taps the confirm button.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel ?? AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirmLabel ?? AppStrings.confirm,
              style: TextStyle(
                color: isDestructive ? AppColors.errorText : AppColors.primary,
              ),
            ),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
