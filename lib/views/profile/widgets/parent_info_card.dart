import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/parent_model.dart';
import '../../shared/widgets/app_card.dart';

/// Card showing the signed-in parent: name, email and registration date.
class ParentInfoCard extends StatelessWidget {
  final ParentModel parent;

  const ParentInfoCard({super.key, required this.parent});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.p16), // Balanced padding
      borderRadius: AppDimensions.radius2XL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Text(
            "معلومات الحساب",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppDimensions.p14),

          // Parent Name Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "اسم ولي الأمر: ",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
              Text(
                parent.name,
                maxLines: 2, // Allows long names to wrap gracefully
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.p16),

          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),

          const SizedBox(height: AppDimensions.p14),

          // Info Rows
          _InfoRow(
            label: AppStrings.emailLabel,
            value: parent.email.isEmpty ? AppStrings.noData : parent.email,
          ),
          const SizedBox(height: AppDimensions.p10),
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          const SizedBox(
            height: AppDimensions.p14,
          ), // Consistent spacing between rows
          _InfoRow(
            label: AppStrings.registrationDate,
            value: parent.registrationDate.isEmpty
                ? AppStrings.noData
                : parent.registrationDate,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.textSecondary,
          ),
        ),

        // Added explicit space between label and value
        const SizedBox(width: AppDimensions.p8),

        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? Colors.white
                  : const Color.fromARGB(255, 124, 132, 148),
              height: 1.3, // Improves readability if the text wraps to 2 lines
            ),
          ),
        ),
      ],
    );
  }
}
