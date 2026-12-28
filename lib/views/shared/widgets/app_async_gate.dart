import 'package:flutter/material.dart';

import 'app_error_state.dart';
import 'app_loading.dart';

class AppAsyncGate extends StatelessWidget {
  final bool isLoading;
  final bool hasData;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Widget child;
  final Widget? loading;
  final bool showLoadingWhenEmpty;

  const AppAsyncGate({
    super.key,
    required this.isLoading,
    required this.hasData,
    required this.child,
    this.errorMessage,
    this.onRetry,
    this.loading,
    this.showLoadingWhenEmpty = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && (!hasData || showLoadingWhenEmpty) && !hasData) {
      return loading ?? const AppLoading();
    }
    if (!hasData && errorMessage != null) {
      return AppErrorState(message: errorMessage!, onRetry: onRetry);
    }
    if (!hasData && isLoading) {
      return loading ?? const AppLoading();
    }
    return child;
  }
}
