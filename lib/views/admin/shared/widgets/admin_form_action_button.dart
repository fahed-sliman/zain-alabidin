import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';

/// Standard fixed-width primary action used by admin create/edit forms.
class AdminFormActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AdminFormActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: AppButton(
        label: label,
        icon: icon,
        onPressed: onPressed,
        isLoading: isLoading,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
      ),
    );
  }
}
