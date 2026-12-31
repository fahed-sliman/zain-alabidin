import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Full-screen indeterminate loading indicator.
///
/// Replaces the eight inline `Center(child: CircularProgressIndicator())`
/// occurrences so every screen shows loading the same way.
class AppLoading extends StatelessWidget {
  final String? message;

  const AppLoading({super.key, this.message});

  const AppLoading.center({super.key}) : message = null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final indicator = CircularProgressIndicator(
      color: isDark ? AppColors.primaryLight : AppColors.primary,
    );
    if (message == null) {
      return Center(child: indicator);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: 12),
          Text(
            message!,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen scaffold loading state (used by gates / route guards).
class AppLoadingScaffold extends StatelessWidget {
  final String? message;
  const AppLoadingScaffold({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: AppLoading(message: message)),
    );
  }
}
