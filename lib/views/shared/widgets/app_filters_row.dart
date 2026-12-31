import 'package:flutter/material.dart';

import '../../../core/constants/app_dimensions.dart';

/// Label + trailing chips row shared by the recitation and attendance filters.
///
/// Replaces the duplicated inline `Row` in `recitation_screen` and the private
/// `_FiltersRow` in `attendance_screen`.
class AppFiltersRow extends StatelessWidget {
  final String label;
  final List<Widget> chips;

  const AppFiltersRow({super.key, required this.label, required this.chips});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        const SizedBox(width: AppDimensions.p8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppDimensions.p8),
                  chips[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
