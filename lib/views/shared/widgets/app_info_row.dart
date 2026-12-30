import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// Shared label/value row for profile/account info cards.
/// Long values (e.g. emails) wrap instead of overflowing.
class AppInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const AppInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueText = value.trim().isEmpty ? '-' : value.trim();
    final labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: isDark ? Colors.white70 : AppColors.textSecondary,
    );
    final valueStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: isDark ? Colors.white : AppColors.textDark,
      height: 1.35,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // On very narrow widths, stack to avoid squeezing long emails.
        final narrow = constraints.maxWidth < 280;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: labelStyle),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: Text(
                  valueText,
                  textAlign: TextAlign.start,
                  softWrap: true,
                  style: valueStyle,
                ),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.42),
              child: Text(label, style: labelStyle, softWrap: true),
            ),
            const SizedBox(width: AppDimensions.p12),
            Expanded(
              child: Text(
                valueText,
                textAlign: TextAlign.end,
                softWrap: true,
                style: valueStyle,
              ),
            ),
          ],
        );
      },
    );
  }
}
