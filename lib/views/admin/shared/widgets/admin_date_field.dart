import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_ext.dart';
import '../../../shared/widgets/app_date_picker.dart';

/// Branded read-only date field backed by the shared Arabic calendar dialog.
class AdminDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? hint;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool enabled;

  const AdminDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.firstDate,
    this.lastDate,
    this.enabled = true,
  });

  Future<void> _pick(BuildContext context) async {
    if (!enabled) return;
    final picked = await showAppDatePicker(
      context,
      title: label,
      initialDate: value,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor = isDark ? Colors.white : AppColors.textDark;
    final iconColor = isDark ? AppColors.accentGold : AppColors.adminGreen;
    final display = value == null ? null : formatDisplayDate(value!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: iconColor,
          ),
        ),
        const SizedBox(height: AppDimensions.p8),
        Semantics(
          button: true,
          label: label,
          value: display ?? hint ?? AppStrings.adminSelectBirthDate,
          child: InkWell(
            onTap: enabled ? () => _pick(context) : null,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            child: Container(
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p12,
                vertical: AppDimensions.p14,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      display ?? hint ?? AppStrings.adminSelectBirthDate,
                      style: TextStyle(
                        fontSize: 13,
                        color: display == null
                            ? AppColors.textMuted
                            : valueColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.p8),
                  Icon(
                    Icons.calendar_month_outlined,
                    color: enabled
                        ? iconColor
                        : iconColor.withValues(alpha: 0.4),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.p12),
      ],
    );
  }
}
