import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

/// Footer shown at the end of paged lists. Displays a loading indicator while
/// the next page is in flight, or a "load more" button when more pages exist.
class AppLoadMore extends StatelessWidget {
  final bool hasMore;
  final bool isLoading;
  final VoidCallback onPressed;

  const AppLoadMore({
    super.key,
    required this.hasMore,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMore && !isLoading) return const SizedBox.shrink();
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppDimensions.p16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.p12),
      child: Center(
        child: TextButton(
          onPressed: onPressed,
          child: const Text(AppStrings.loadMore),
        ),
      ),
    );
  }
}
