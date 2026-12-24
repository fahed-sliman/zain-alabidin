import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// Compact filter control reused by the recitation, attendance and
/// announcements screens.
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const AppFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isSelected
          ? AppColors.primary
          : (isDark ? AppColors.darkCardBackground : Colors.white),
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.p12,
            vertical: AppDimensions.p8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? AppColors.textLight : AppColors.textDark),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p4),
              Icon(
                Icons.arrow_drop_down_rounded,
                size: 16,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline dropdown filter anchored directly to its chip (no dialog/bottom sheet).
class AppFilterDropdown<T> extends StatelessWidget {
  final String label;
  final bool isSelected;
  final List<({String label, T value})> options;
  final ValueChanged<T> onSelected;

  const AppFilterDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.onSelected,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<int>(
      position: PopupMenuPosition.under,
      color: isDark ? AppColors.darkCardBackground : Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      onSelected: (index) {
        if (index >= 0 && index < options.length) {
          onSelected(options[index].value);
        }
      },
      itemBuilder: (context) => [
        for (var i = 0; i < options.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 40,
            child: Text(
              options[i].label,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Alexandria',
                fontWeight: options[i].label == label
                    ? FontWeight.bold
                    : FontWeight.w500,
                color: options[i].label == label
                    ? (isDark ? AppColors.primaryLight : AppColors.primary)
                    : (isDark ? AppColors.textLight : AppColors.textDark),
              ),
            ),
          ),
      ],
      child: AbsorbPointer(
        child: AppFilterChip(label: label, isSelected: isSelected),
      ),
    );
  }
}
