import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';

enum AdminStatusFilter { all, active, inactive }

class AdminStatusFilterSwitch extends StatelessWidget {
  final AdminStatusFilter selected;
  final ValueChanged<AdminStatusFilter> onChanged;

  const AdminStatusFilterSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.p8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Row(
        children: [
          _tab(context, AppStrings.allOption, AdminStatusFilter.all),
          _tab(context, AppStrings.statusActive, AdminStatusFilter.active),
          _tab(context, AppStrings.statusInactive, AdminStatusFilter.inactive),
        ],
      ),
    );
  }

  Expanded _tab(BuildContext context, String label, AdminStatusFilter value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTab = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selectedTab ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: selectedTab
                  ? Colors.white
                  : (isDark ? AppColors.textMutedDark : AppColors.textDark),
            ),
          ),
        ),
      ),
    );
  }
}
