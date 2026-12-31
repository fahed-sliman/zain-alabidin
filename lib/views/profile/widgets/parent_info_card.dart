import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/parent_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_info_row.dart';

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
            AppStrings.accountInfo,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppDimensions.p14),

          // Parent Name Row
          AppInfoRow(
            label: AppStrings.parentNameLabel,
            value: parent.name.isEmpty ? AppStrings.noData : parent.name,
          ),

          const SizedBox(height: AppDimensions.p12),

          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),

          const SizedBox(height: AppDimensions.p12),

          // Info Rows
          AppInfoRow(
            label: AppStrings.emailLabel,
            value: parent.email.isEmpty ? AppStrings.noData : parent.email,
          ),
          const SizedBox(height: AppDimensions.p10),
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          const SizedBox(height: AppDimensions.p12),
          AppInfoRow(
            label: AppStrings.registrationDate,
            value: parent.dateOfJoin.isEmpty
                ? AppStrings.noData
                : parent.dateOfJoin,
          ),
        ],
      ),
    );
  }
}

