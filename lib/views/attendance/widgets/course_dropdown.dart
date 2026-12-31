import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../cubits/attendance/attendance_cubit.dart';
import '../../../cubits/attendance/attendance_state.dart';
import '../../shared/widgets/app_filter_chip.dart';

/// Inline dropdown chip listing the student's courses (plus "الكل") and
/// re-querying attendance with the chosen `courseId` (D8).
class CourseDropdown extends StatelessWidget {
  final AttendanceState state;

  const CourseDropdown({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final source = state.availableCourses.isNotEmpty ? state.availableCourses : state.courses;
    final options = <({String label, String? value})>[
      (label: AppStrings.allCourses, value: null),
      ...source.map((course) => (label: course.name, value: course.id)),
    ];

    return AppFilterDropdown<String?>(
      label: state.selectedCourseName ?? AppStrings.filterCourses,
      isSelected: state.selectedCourseId != null,
      options: options,
      onSelected: (selected) =>
          context.read<AttendanceCubit>().filterByCourse(selected),
    );
  }
}
