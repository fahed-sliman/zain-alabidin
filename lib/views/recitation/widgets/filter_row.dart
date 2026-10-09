import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../shared/widgets/app_filter_chip.dart';
import '../../shared/widgets/app_filters_row.dart';

/// "Filter results" label plus the surah-name and date chips for the
/// recitation log. The name chip filters the returned list client-side; the
/// date chip re-queries `?date=` (D14).
class RecitationFiltersRow extends StatelessWidget {
  final String? selectedCourse;
  final String? selectedDate;
  final VoidCallback? onCourseTap;
  final VoidCallback? onDateTap;

  const RecitationFiltersRow({
    super.key,
    this.selectedCourse,
    this.selectedDate,
    this.onCourseTap,
    this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppFiltersRow(
      label: AppStrings.filterResults,
      chips: [
        AppFilterChip(
          label: selectedCourse ?? AppStrings.filterCourses,
          isSelected: selectedCourse != null,
          onTap: onCourseTap,
        ),
        AppFilterChip(
          label: selectedDate ?? AppStrings.filterDate,
          isSelected: selectedDate != null,
          onTap: onDateTap,
        ),
      ],
    );
  }
}
