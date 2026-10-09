import 'package:flutter/material.dart';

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
    if (message == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(
            message!,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
