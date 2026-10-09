import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/attendance/attendance_cubit.dart';
import '../../../cubits/attendance/attendance_state.dart';
import '../../shared/widgets/app_filter_chip.dart';

/// Chip that opens a bottom sheet of the student's courses (plus "الكل") and
/// re-queries attendance with the chosen `courseId` (D8).
class CourseDropdown extends StatelessWidget {
  final AttendanceState state;

  const CourseDropdown({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppFilterChip(
      label: state.selectedCourseName ?? AppStrings.filterCourses,
      isSelected: state.selectedCourseId != null,
      onTap: () => _showOptions(context),
    );
  }

  Future<void> _showOptions(BuildContext context) async {
    final cubit = context.read<AttendanceCubit>();
    final options = <(String, String?)>[
      (AppStrings.allCourses, null),
      ...state.courses.map((course) => (course.name, course.id)),
    ];

    final selected = await showModalBottomSheet<String?>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options
                .map(
                  (option) => ListTile(
                    title: Text(
                      option.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, option.$2),
                  ),
                )
                .toList(),
          ),
        );
      },
    );

    await cubit.filterByCourse(selected);
  }
}
