import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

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
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkInputBackground
                : AppColors.adminInputBg,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(
              color: isDark
                  ? AppColors.darkBorder
                  : AppColors.adminInputBorder.withValues(alpha: 0.5),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : options.firstOrNull,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: isDark ? Colors.white70 : AppColors.adminGreen,
              ),
              dropdownColor: isDark
                  ? AppColors.darkCardBackground
                  : Colors.white,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white : AppColors.textDark,
                fontFamily: 'Alexandria',
              ),
              items: options.map((option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.p12),
      ],
    );
  }
}
