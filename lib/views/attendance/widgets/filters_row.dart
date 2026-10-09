import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../cubits/attendance/attendance_cubit.dart';
import '../../shared/widgets/app_filters_row.dart';
import 'course_dropdown.dart';
import 'status_dropdown.dart';

/// "Filter results" label + course and status dropdowns for the attendance
/// log. The session chip was removed (D8).
class AttendanceFiltersRow extends StatelessWidget {
  const AttendanceFiltersRow({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AttendanceCubit>().state;

    return AppFiltersRow(
      label: AppStrings.filterResults,
      chips: [
        CourseDropdown(state: state),
        StatusDropdown(state: state),
      ],
    );
  }
}
