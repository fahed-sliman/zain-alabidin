import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/app_filter_chip.dart';

class AdminSelectField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const AdminSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = options.contains(value) ? value : options.firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.accentGold : AppColors.adminGreen,
          ),
        ),
        const SizedBox(height: AppDimensions.p8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: AppFilterDropdown<String>(
            label: selected ?? label,
            isSelected: selected != null,
            selectedValue: selected,
            options: [
              for (final option in options)
                (label: option, value: option),
            ],
            onSelected: onChanged,
          ),
        ),
        const SizedBox(height: AppDimensions.p12),
      ],
    );
  }
}
