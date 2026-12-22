import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../shared/widgets/app_filter_chip.dart';
import '../../shared/widgets/app_filters_row.dart';

/// "Filter results" label plus inline surah-name and date dropdown chips for
/// the recitation log. The name chip filters the returned list client-side;
/// the date chip re-queries `?date=` (D14).
class RecitationFiltersRow extends StatelessWidget {
  final String? selectedCourse;
  final String? selectedDate;
  final List<({String label, String? value})> courseOptions;
  final List<({String label, String? value})> dateOptions;
  final ValueChanged<String?> onCourseSelected;
  final ValueChanged<String?> onDateSelected;

  const RecitationFiltersRow({
    super.key,
    this.selectedCourse,
    this.selectedDate,
    required this.courseOptions,
    required this.dateOptions,
    required this.onCourseSelected,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppFiltersRow(
      label: AppStrings.filterResults,
      chips: [
        AppFilterDropdown<String?>(
          label: selectedCourse ?? AppStrings.filterCourses,
          isSelected: selectedCourse != null,
          options: courseOptions,
          onSelected: onCourseSelected,
        ),
        AppFilterDropdown<String?>(
          label: selectedDate ?? AppStrings.filterDate,
          isSelected: selectedDate != null,
          options: dateOptions,
          onSelected: onDateSelected,
        ),
      ],
    );
  }
}
