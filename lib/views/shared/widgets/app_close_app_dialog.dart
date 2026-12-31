import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_strings.dart';
import 'app_confirm_dialog.dart';

Future<void> showCloseAppConfirmDialog(BuildContext context) async {
  final shouldClose = await showAppConfirmDialog(
    context,
    title: AppStrings.closeAppConfirmTitle,
    message: AppStrings.closeAppConfirmMessage,
    confirmLabel: AppStrings.closeApp,
    icon: Icons.exit_to_app_rounded,
  );
  if (shouldClose) {
    await SystemNavigator.pop();
  }
}
